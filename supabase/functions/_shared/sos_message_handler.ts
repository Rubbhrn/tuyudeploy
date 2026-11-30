export const MAX_SOS_MESSAGE_CODE_POINTS = 300;
const MAX_REQUEST_BYTES = 2048;
const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

export type SosTeacherRecipient = {
  studentName: string;
  teacherEmail: string;
};

export type SosEmailPayload = SosTeacherRecipient & {
  message: string;
  senderEmail: string;
  senderName: string;
  apiKey: string;
};

export type SosEmailResult =
  | { kind: "accepted" }
  | { kind: "rejected" }
  | { kind: "ambiguous" };

export interface SosMessageDependencies {
  authenticate(
    token: string,
  ): Promise<{ id: string; isAnonymous: boolean } | null>;
  findLinkedStudentTeacher(
    authUserId: string,
  ): Promise<SosTeacherRecipient | null>;
  claimRequest(
    requestId: string,
    authUserId: string,
    requestHash: string,
  ): Promise<SosRequestClaim>;
  completeRequest(
    requestId: string,
    authUserId: string,
    status: "sent" | "rejected" | "ambiguous",
  ): Promise<void>;
  apiKey: string | null;
  senderEmail: string | null;
  senderName: string;
  sendEmail(payload: SosEmailPayload): Promise<SosEmailResult>;
}

export type SosRequestClaim =
  | { kind: "claimed" }
  | { kind: "foreign" }
  | {
    kind: "existing";
    status: "processing" | "sent" | "rejected" | "ambiguous";
  };

export function createSosMessageHandler(
  dependencies: SosMessageDependencies,
): (request: Request) => Promise<Response> {
  return async (request) => {
    if (request.method === "OPTIONS") {
      return new Response("ok", { headers: CORS_HEADERS });
    }
    if (request.method !== "POST") {
      return jsonResponse(405, { error: "method_not_allowed" });
    }

    const token = request.headers.get("Authorization")?.match(
      /^Bearer\s+(.+)$/i,
    )?.[1];
    if (!token) return jsonResponse(401, { error: "unauthorized" });

    let user: { id: string; isAnonymous: boolean } | null;
    try {
      user = await dependencies.authenticate(token);
    } catch {
      return jsonResponse(401, { error: "unauthorized" });
    }
    if (!user || !user.isAnonymous) {
      return jsonResponse(401, { error: "unauthorized" });
    }

    const parsed = await parseMessage(request);
    if (parsed === "invalid") {
      return jsonResponse(400, { error: "invalid_message" });
    }
    if (parsed === "too_long") {
      return jsonResponse(413, { error: "message_too_long" });
    }
    if (parsed === null) {
      return jsonResponse(400, { error: "invalid_request" });
    }
    const { message, requestId } = parsed;
    if (!dependencies.apiKey || !dependencies.senderEmail) {
      return jsonResponse(503, { error: "email_not_configured" });
    }

    let recipient: SosTeacherRecipient | null;
    try {
      recipient = await dependencies.findLinkedStudentTeacher(user.id);
    } catch {
      return jsonResponse(503, { error: "service_unavailable" });
    }
    if (!recipient) {
      return jsonResponse(403, { error: "linked_teacher_unavailable" });
    }

    let requestHash: string;
    try {
      const digest = await crypto.subtle.digest(
        "SHA-256",
        new TextEncoder().encode(message),
      );
      requestHash = Array.from(
        new Uint8Array(digest),
        (byte) => byte.toString(16).padStart(2, "0"),
      ).join("");
    } catch {
      return jsonResponse(503, { error: "service_unavailable" });
    }

    let claim: SosRequestClaim;
    try {
      claim = await dependencies.claimRequest(requestId, user.id, requestHash);
    } catch {
      return jsonResponse(503, { error: "service_unavailable" });
    }
    if (claim.kind === "foreign") {
      return jsonResponse(409, { error: "request_id_conflict" });
    }
    if (claim.kind === "existing") {
      if (claim.status === "sent") {
        return jsonResponse(200, { accepted: true, duplicate: true });
      }
      if (claim.status === "rejected") {
        return jsonResponse(502, { error: "email_rejected" });
      }
      return jsonResponse(503, { error: "delivery_unknown" });
    }

    let result: SosEmailResult;
    try {
      result = await dependencies.sendEmail({
        ...recipient,
        message,
        apiKey: dependencies.apiKey,
        senderEmail: dependencies.senderEmail,
        senderName: dependencies.senderName,
      });
    } catch {
      await finishAmbiguous(dependencies, requestId, user.id);
      return jsonResponse(503, { error: "delivery_unknown" });
    }
    if (result.kind === "accepted") {
      try {
        await dependencies.completeRequest(requestId, user.id, "sent");
      } catch {
        // The email may already have been accepted. Keep the request claimed;
        // a retry must never call the provider a second time.
        return jsonResponse(503, { error: "delivery_unknown" });
      }
      return jsonResponse(200, { accepted: true });
    }
    if (result.kind === "ambiguous") {
      await finishAmbiguous(dependencies, requestId, user.id);
      return jsonResponse(503, { error: "delivery_unknown" });
    }
    try {
      await dependencies.completeRequest(requestId, user.id, "rejected");
    } catch {
      return jsonResponse(503, { error: "delivery_unknown" });
    }
    return jsonResponse(502, { error: "email_rejected" });
  };
}

async function parseMessage(
  request: Request,
): Promise<
  { message: string; requestId: string } | "invalid" | "too_long" | null
> {
  const contentType = request.headers.get("Content-Type")?.split(";")[0]
    .trim().toLowerCase();
  if (contentType !== "application/json") return null;

  const contentLength = request.headers.get("Content-Length");
  if (
    contentLength !== null &&
    (!/^\d+$/.test(contentLength) || Number(contentLength) > MAX_REQUEST_BYTES)
  ) return "too_long";

  const reader = request.body?.getReader();
  if (!reader) return null;
  const chunks: Uint8Array[] = [];
  let byteLength = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      byteLength += value.byteLength;
      if (byteLength > MAX_REQUEST_BYTES) {
        await reader.cancel();
        return "too_long";
      }
      chunks.push(value);
    }
  } catch {
    return null;
  }

  const bytes = new Uint8Array(byteLength);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }

  let payload: unknown;
  try {
    payload = JSON.parse(
      new TextDecoder("utf-8", { fatal: true }).decode(bytes),
    );
  } catch {
    return null;
  }
  if (
    !payload || typeof payload !== "object" || Array.isArray(payload)
  ) return null;

  const body = payload as Record<string, unknown>;
  if (
    Object.keys(body).length !== 2 || !Object.hasOwn(body, "message") ||
    !Object.hasOwn(body, "requestId")
  ) {
    return null;
  }
  const requestId = body.requestId;
  if (typeof requestId !== "string" || !UUID_PATTERN.test(requestId)) {
    return null;
  }
  const message = body.message;
  if (typeof message !== "string" || message.trim().length === 0) {
    return "invalid";
  }
  if (Array.from(message).length > MAX_SOS_MESSAGE_CODE_POINTS) {
    return "too_long";
  }
  return { message, requestId };
}

async function finishAmbiguous(
  dependencies: SosMessageDependencies,
  requestId: string,
  authUserId: string,
): Promise<void> {
  try {
    await dependencies.completeRequest(requestId, authUserId, "ambiguous");
  } catch {
    // A still-processing claim is also terminal for retries, preserving
    // at-most-once delivery if persistence itself is unavailable.
  }
}

function jsonResponse(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: CORS_HEADERS });
}
