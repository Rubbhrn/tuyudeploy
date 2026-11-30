import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { sendSosEmail } from "./sos_email.ts";
import type { SosEmailPayload } from "./sos_message_handler.ts";

const payload: SosEmailPayload = {
  studentName: "Nombre de alumno de prueba",
  teacherEmail: "teacher@example.test",
  message: "Necesito hablar contigo.",
  senderEmail: "sos@example.test",
  senderName: "TuYu",
  apiKey: "fake-test-key",
};

Deno.test("builds the SOS email with the server-selected teacher and student name", async () => {
  let url = "";
  let options: RequestInit | undefined;
  const result = await sendSosEmail(payload, async (input, init) => {
    url = String(input);
    options = init;
    return new Response(JSON.stringify({ messageId: "test-message" }), {
      status: 201,
    });
  });

  assertEquals(result, { kind: "accepted" });
  assertEquals(url, "https://api.brevo.com/v3/smtp/email");
  assertEquals(options?.method, "POST");
  const headers = options?.headers as Record<string, string>;
  assertEquals(headers.accept, "application/json");
  assertEquals(headers["api-key"], payload.apiKey);
  assertEquals(options?.redirect, "manual");
  const body = JSON.parse(String(options?.body));
  assertEquals(body.sender, { name: "TuYu", email: "sos@example.test" });
  assertEquals(body.to, [{ email: "teacher@example.test" }]);
  assertEquals(body.subject, "TuYu SOS: mensaje de un alumno");
  assertEquals(
    body.textContent,
    "Mensaje enviado desde el apartado SOS de TuYu.\n\n" +
      "Alumno: Nombre de alumno de prueba\n\nMensaje:\nNecesito hablar contigo.",
  );
});

Deno.test("classifies provider 4xx responses as definite rejection", async () => {
  for (const status of [400, 401, 429]) {
    assertEquals(
      await sendSosEmail(payload, async () => new Response(null, { status })),
      { kind: "rejected" },
    );
  }
});

Deno.test("classifies redirects, timeouts, and server errors as ambiguous", async () => {
  for (const status of [302, 408, 500, 503]) {
    assertEquals(
      await sendSosEmail(payload, async () => new Response(null, { status })),
      { kind: "ambiguous" },
    );
  }
  assertEquals(
    await sendSosEmail(payload, async () => {
      throw new DOMException("request timed out", "TimeoutError");
    }),
    { kind: "ambiguous" },
  );
  assertEquals(
    await sendSosEmail(payload, async () => {
      throw new TypeError("network error");
    }),
    { kind: "ambiguous" },
  );
});
