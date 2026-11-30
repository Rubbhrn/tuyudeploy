import type {
  MonthlyReportEmailClaimResult,
  MonthlyReportEmailRecord,
} from "./monthly_report_store.ts";
import type {
  BrevoSendResult,
  MonthlyReportEmailPayload,
} from "./brevo_email.ts";

const MAX_REQUEST_BYTES = 1024;
const CLAIM_STALE_AFTER_MS = 5 * 60 * 1000;
const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

export interface MonthlyReportEmailStore {
  findActiveTeacherId(
    authUserId: string,
  ): Promise<{ id: string } | null>;
  getEmailReport(
    teacherId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportEmailRecord | null>;
  claimEmail(
    authUserId: string,
    reportId: string,
    attemptToken: string,
  ): Promise<MonthlyReportEmailClaimResult>;
  markEmailSent(
    reportId: string,
    attemptToken: string,
    messageId: string | null,
    now: Date,
  ): Promise<boolean>;
  markEmailFailed(
    reportId: string,
    attemptToken: string,
    errorCode: string,
    now: Date,
  ): Promise<boolean>;
  markEmailUnknown(
    reportId: string,
    attemptToken: string,
    now: Date,
  ): Promise<boolean>;
}

export interface MonthlyReportEmailStorage {
  download(path: string): Promise<Uint8Array>;
}

export interface MonthlyReportEmailDependencies {
  authenticate(
    token: string,
  ): Promise<{ id: string; isAnonymous: boolean } | null>;
  store: MonthlyReportEmailStore;
  storage: MonthlyReportEmailStorage;
  brevoApiKey: string | null;
  brevoSenderEmail: string | null;
  brevoSenderName: string;
  sendEmail(payload: MonthlyReportEmailPayload): Promise<BrevoSendResult>;
  now(): Date;
}

export function createMonthlyReportEmailHandler(
  dependencies: MonthlyReportEmailDependencies,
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
    if (!user || user.isAnonymous) {
      return jsonResponse(401, { error: "unauthorized" });
    }

    const period = await parsePeriod(request, dependencies.now());
    if (!period) return jsonResponse(400, { error: "invalid_period" });

    try {
      const teacher = await dependencies.store.findActiveTeacherId(user.id);
      if (!teacher) return jsonResponse(403, { error: "forbidden" });
      const report = await dependencies.store.getEmailReport(
        teacher.id,
        period.year,
        period.month,
      );
      if (!report) return jsonResponse(404, { error: "report_not_found" });
      if (report.status === "sent" || report.email_status === "sent") {
        return jsonResponse(200, {
          sent: true,
          existing: true,
          reportId: report.id,
        });
      }
      if (report.status !== "generated") {
        return jsonResponse(409, { error: "report_not_generated" });
      }
      if (report.email_status === "send_unknown") {
        return jsonResponse(409, { error: "delivery_unknown" });
      }
      if (report.email_status === "sending") {
        const attemptedAt = report.email_attempted_at
          ? Date.parse(report.email_attempted_at)
          : Number.NaN;
        const staleBefore = dependencies.now().getTime() -
          CLAIM_STALE_AFTER_MS;
        if (
          report.email_attempt_token && Number.isFinite(attemptedAt) &&
          attemptedAt < staleBefore
        ) {
          try {
            await dependencies.store.markEmailUnknown(
              report.id,
              report.email_attempt_token,
              dependencies.now(),
            );
          } catch {
            // The existing sending state also prevents another attempt.
          }
          return jsonResponse(409, { error: "delivery_unknown" });
        }
        return jsonResponse(202, { status: "sending" }, {
          "Retry-After": "30",
        });
      }
      if (!dependencies.brevoApiKey || !dependencies.brevoSenderEmail) {
        return jsonResponse(503, { error: "email_not_configured" });
      }
      if (!report.storage_path) {
        return jsonResponse(503, { error: "report_unavailable" });
      }

      const attemptToken = crypto.randomUUID();
      const claim = await dependencies.store.claimEmail(
        user.id,
        report.id,
        attemptToken,
      );
      if (claim.outcome === "teacher_unavailable") {
        return jsonResponse(403, { error: "forbidden" });
      }
      if (claim.outcome === "report_unavailable") {
        return jsonResponse(404, { error: "report_not_found" });
      }
      if (claim.outcome === "invalid_request") {
        return jsonResponse(503, { error: "email_send_failed" });
      }
      if (claim.outcome !== "claimed") {
        return await respondToLostClaim(dependencies, teacher.id, period);
      }
      const claimed = claim.report;

      let pdfBytes: Uint8Array;
      try {
        pdfBytes = await dependencies.storage.download(claimed.storage_path);
        if (
          pdfBytes.byteLength < 5 || pdfBytes.byteLength > 8 * 1024 * 1024 ||
          new TextDecoder().decode(pdfBytes.subarray(0, 5)) !== "%PDF-"
        ) throw new Error("invalid_report_pdf");
      } catch {
        await safelyMarkFailed(
          dependencies.store,
          claimed.id,
          attemptToken,
          "attachment_unavailable",
          dependencies.now(),
        );
        return jsonResponse(503, { error: "report_unavailable" });
      }

      let result: BrevoSendResult;
      try {
        result = await dependencies.sendEmail({
          apiKey: dependencies.brevoApiKey,
          senderEmail: dependencies.brevoSenderEmail,
          senderName: dependencies.brevoSenderName,
          recipientEmail: claimed.recipient_email,
          idempotencyKey: claimed.email_idempotency_key,
          year: claimed.report_year,
          month: claimed.report_month,
          pdfBytes,
        });
      } catch {
        result = { kind: "ambiguous" };
      }

      if (result.kind === "accepted") {
        try {
          const finalized = await dependencies.store.markEmailSent(
            claimed.id,
            attemptToken,
            result.messageId,
            dependencies.now(),
          );
          if (finalized) {
            return jsonResponse(200, { sent: true, reportId: claimed.id });
          }
        } catch {
          // Brevo accepted the email; never repeat the send if persistence fails.
        }
        await safelyMarkUnknown(
          dependencies.store,
          claimed.id,
          attemptToken,
          dependencies.now(),
        );
        return jsonResponse(409, { error: "delivery_unknown" });
      }

      if (result.kind === "rejected") {
        await safelyMarkFailed(
          dependencies.store,
          claimed.id,
          attemptToken,
          "brevo_rejected",
          dependencies.now(),
        );
        return jsonResponse(502, { error: "email_send_failed" });
      }

      await safelyMarkUnknown(
        dependencies.store,
        claimed.id,
        attemptToken,
        dependencies.now(),
      );
      return jsonResponse(409, { error: "delivery_unknown" });
    } catch {
      console.error("send-monthly-report: request failed");
      return jsonResponse(503, { error: "email_send_failed" });
    }
  };
}

async function respondToLostClaim(
  dependencies: MonthlyReportEmailDependencies,
  teacherId: string,
  period: { year: number; month: number },
): Promise<Response> {
  const latest = await dependencies.store.getEmailReport(
    teacherId,
    period.year,
    period.month,
  );
  if (latest?.status === "sent" || latest?.email_status === "sent") {
    return jsonResponse(200, {
      sent: true,
      existing: true,
      reportId: latest.id,
    });
  }
  if (latest?.email_status === "send_unknown") {
    return jsonResponse(409, { error: "delivery_unknown" });
  }
  return jsonResponse(202, { status: "sending" }, { "Retry-After": "30" });
}

async function safelyMarkFailed(
  store: MonthlyReportEmailStore,
  reportId: string,
  token: string,
  code: string,
  now: Date,
): Promise<void> {
  try {
    await store.markEmailFailed(reportId, token, code, now);
  } catch {
    console.error("send-monthly-report: failure state update deferred");
  }
}

async function safelyMarkUnknown(
  store: MonthlyReportEmailStore,
  reportId: string,
  token: string,
  now: Date,
): Promise<void> {
  try {
    await store.markEmailUnknown(reportId, token, now);
  } catch {
    console.error("send-monthly-report: delivery state update deferred");
  }
}

async function parsePeriod(
  request: Request,
  now: Date,
): Promise<{ year: number; month: number } | null> {
  if (
    request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase() !==
      "application/json"
  ) return null;
  const contentLength = request.headers.get("Content-Length");
  if (
    contentLength &&
    (!/^\d+$/.test(contentLength) || Number(contentLength) > MAX_REQUEST_BYTES)
  ) return null;
  try {
    const reader = request.body?.getReader();
    if (!reader) return null;
    const chunks: Uint8Array[] = [];
    let size = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > MAX_REQUEST_BYTES) {
        await reader.cancel();
        return null;
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(size);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.byteLength;
    }
    const body: unknown = JSON.parse(
      new TextDecoder("utf-8", { fatal: true }).decode(bytes),
    );
    if (
      !isRecord(body) || Object.keys(body).sort().join(",") !== "month,year"
    ) {
      return null;
    }
    if (!Number.isInteger(body.year) || !Number.isInteger(body.month)) {
      return null;
    }
    const year = body.year as number;
    const month = body.month as number;
    if (year < 2000 || year > 9999 || month < 1 || month > 12) return null;
    const parts = Object.fromEntries(
      new Intl.DateTimeFormat("en-US", {
        timeZone: "Europe/Madrid",
        year: "numeric",
        month: "numeric",
      }).formatToParts(now).map((part) => [part.type, part.value]),
    );
    const currentYear = Number(parts.year);
    const currentMonth = Number(parts.month);
    if (year > currentYear || year === currentYear && month > currentMonth) {
      return null;
    }
    return { year, month };
  } catch {
    return null;
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function jsonResponse(
  status: number,
  body: unknown,
  extraHeaders: HeadersInit = {},
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...CORS_HEADERS,
      ...Object.fromEntries(new Headers(extraHeaders).entries()),
    },
  });
}
