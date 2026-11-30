export interface MonthlyReportEmailPayload {
  apiKey: string;
  senderEmail: string;
  senderName: string;
  recipientEmail: string;
  idempotencyKey: string;
  year: number;
  month: number;
  pdfBytes: Uint8Array;
}

export type BrevoSendResult =
  | { kind: "accepted"; messageId: string | null }
  | { kind: "rejected" }
  | { kind: "ambiguous" };

export async function sendMonthlyReportEmail(
  payload: MonthlyReportEmailPayload,
  fetcher: typeof fetch = fetch,
): Promise<BrevoSendResult> {
  let response: Response;
  try {
    response = await fetcher("https://api.brevo.com/v3/smtp/email", {
      method: "POST",
      redirect: "manual",
      signal: AbortSignal.timeout(20_000),
      headers: {
        "api-key": payload.apiKey,
        "content-type": "application/json",
        accept: "application/json",
      },
      body: JSON.stringify({
        sender: { name: payload.senderName, email: payload.senderEmail },
        to: [{ email: payload.recipientEmail }],
        subject: `TuYu: informe mensual ${payload.year}-${
          String(payload.month).padStart(2, "0")
        }`,
        textContent:
          `Adjuntamos el informe mensual de TuYu correspondiente a ${payload.year}-${
            String(payload.month).padStart(2, "0")
          }.`,
        htmlContent:
          `<p>Adjuntamos el informe mensual de TuYu correspondiente a ${payload.year}-${
            String(payload.month).padStart(2, "0")
          }.</p>`,
        attachment: [{
          name: `TuYu-informe-${payload.year}-${
            String(payload.month).padStart(2, "0")
          }.pdf`,
          content: encodeBase64(payload.pdfBytes),
        }],
        headers: { IdempotencyKey: payload.idempotencyKey },
      }),
    });
  } catch {
    // A timeout/network failure does not tell us whether Brevo accepted it.
    return { kind: "ambiguous" };
  }

  if (!response.ok) {
    // A redirect or server error may follow acceptance; a 4xx is an explicit
    // rejection and can be retried after correcting the underlying problem.
    return response.status >= 300 && response.status < 400 ||
        response.status === 408 || response.status >= 500
      ? { kind: "ambiguous" }
      : { kind: "rejected" };
  }

  try {
    const result: unknown = await response.json();
    const messageId = isRecord(result) && typeof result.messageId === "string"
      ? result.messageId
      : null;
    return { kind: "accepted", messageId };
  } catch {
    // A 2xx means accepted even if the response body cannot be decoded.
    return { kind: "accepted", messageId: null };
  }
}

function encodeBase64(bytes: Uint8Array): string {
  const chunks: string[] = [];
  const chunkSize = 0x8000;
  for (let offset = 0; offset < bytes.length; offset += chunkSize) {
    chunks.push(
      String.fromCharCode(...bytes.subarray(offset, offset + chunkSize)),
    );
  }
  return btoa(chunks.join(""));
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}
