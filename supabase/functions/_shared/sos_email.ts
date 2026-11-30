import type { SosEmailPayload, SosEmailResult } from "./sos_message_handler.ts";

export async function sendSosEmail(
  payload: SosEmailPayload,
  fetcher: typeof fetch = fetch,
): Promise<SosEmailResult> {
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
        to: [{ email: payload.teacherEmail }],
        subject: "TuYu SOS: mensaje de un alumno",
        textContent: `Mensaje enviado desde el apartado SOS de TuYu.\n\n` +
          `Alumno: ${payload.studentName}\n\n` +
          `Mensaje:\n${payload.message}`,
      }),
    });
  } catch {
    return { kind: "ambiguous" };
  }

  if (response.ok) return { kind: "accepted" };
  if (
    response.status >= 300 && response.status < 400 ||
    response.status === 408 || response.status >= 500
  ) return { kind: "ambiguous" };
  return { kind: "rejected" };
}
