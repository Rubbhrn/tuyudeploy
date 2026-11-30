import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import {
  type MonthlyReportEmailPayload,
  sendMonthlyReportEmail,
} from "./brevo_email.ts";
import {
  createMonthlyReportEmailHandler,
  type MonthlyReportEmailStorage,
  type MonthlyReportEmailStore,
} from "./monthly_report_email_handler.ts";
import type { MonthlyReportEmailRecord } from "./monthly_report_store.ts";
import { MonthlyReportStore } from "./monthly_report_store.ts";

const PDF = new Uint8Array([37, 80, 68, 70, 45, 49]);
const EMAIL_REPORT: MonthlyReportEmailRecord = {
  id: "report-1",
  teacher_id: "teacher-1",
  report_year: 2026,
  report_month: 10,
  recipient_email: "old-address@example.test",
  status: "generated",
  storage_path: "teacher-1/2026/10/report-1/attempt.pdf",
  sent_at: null,
  brevo_message_id: null,
  email_status: "not_requested",
  email_idempotency_key: "33333333-3333-4333-8333-333333333333",
  email_attempt_token: null,
  email_attempted_at: null,
  email_error_code: null,
};

Deno.test("store calls the atomic RPC and parses only its claimed recipient", async () => {
  let rpcUrl = "";
  let rpcBody: unknown;
  const client = createClient("https://example.supabase.co", "test-key", {
    auth: { autoRefreshToken: false, persistSession: false },
    global: {
      fetch: async (input, init) => {
        rpcUrl = String(input);
        rpcBody = JSON.parse(String(init?.body));
        return new Response(
          JSON.stringify([{
            outcome: "claimed",
            report_id: EMAIL_REPORT.id,
            report_year: 2026,
            report_month: 10,
            recipient_email: "current-verified@example.test",
            storage_path: EMAIL_REPORT.storage_path!,
            email_idempotency_key: EMAIL_REPORT.email_idempotency_key,
            email_attempt_token: "attempt-1",
            email_attempted_at: "2026-11-20T12:00:00Z",
          }]),
          {
            status: 200,
            headers: { "Content-Type": "application/json" },
          },
        );
      },
    },
  });

  const result = await new MonthlyReportStore(client).claimEmail(
    "authenticated-user-id",
    EMAIL_REPORT.id,
    "attempt-1",
  );

  assertEquals(
    rpcUrl,
    "https://example.supabase.co/rest/v1/rpc/claim_monthly_report_email",
  );
  assertEquals(rpcBody, {
    p_auth_user_id: "authenticated-user-id",
    p_report_id: EMAIL_REPORT.id,
    p_attempt_token: "attempt-1",
  });
  assertEquals(result, {
    outcome: "claimed",
    report: {
      id: EMAIL_REPORT.id,
      report_year: 2026,
      report_month: 10,
      recipient_email: "current-verified@example.test",
      storage_path: EMAIL_REPORT.storage_path!,
      email_idempotency_key: EMAIL_REPORT.email_idempotency_key,
      email_attempt_token: "attempt-1",
      email_attempted_at: "2026-11-20T12:00:00Z",
    },
  });
});

Deno.test("Brevo request attaches the PDF and uses the configured sender and idempotency key", async () => {
  let requestUrl = "";
  let requestInit: RequestInit | undefined;
  const result = await sendMonthlyReportEmail({
    apiKey: "test-secret",
    senderEmail: "informes@tuyu.example",
    senderName: "TuYu Informes",
    recipientEmail: "teacher@example.test",
    idempotencyKey: EMAIL_REPORT.email_idempotency_key,
    year: 2026,
    month: 10,
    pdfBytes: PDF,
  }, async (input, init) => {
    requestUrl = String(input);
    requestInit = init;
    return new Response(JSON.stringify({ messageId: "brevo-message-1" }), {
      status: 201,
    });
  });

  assertEquals(result, { kind: "accepted", messageId: "brevo-message-1" });
  assertEquals(requestUrl, "https://api.brevo.com/v3/smtp/email");
  const headers = new Headers(requestInit?.headers);
  assertEquals(headers.get("api-key"), "test-secret");
  const body = JSON.parse(String(requestInit?.body));
  assertEquals(body.sender, {
    name: "TuYu Informes",
    email: "informes@tuyu.example",
  });
  assertEquals(body.to, [{ email: "teacher@example.test" }]);
  assertEquals(body.headers.IdempotencyKey, EMAIL_REPORT.email_idempotency_key);
  assertEquals(body.attachment[0].name, "TuYu-informe-2026-10.pdf");
  assertEquals(body.attachment[0].content, btoa(String.fromCharCode(...PDF)));
});

Deno.test("Brevo client errors are retryable rejections and server errors are ambiguous", async () => {
  const payload = brevoPayload();
  assertEquals(
    await sendMonthlyReportEmail(
      payload,
      async () => new Response("rejected", { status: 400 }),
    ),
    { kind: "rejected" },
  );
  assertEquals(
    await sendMonthlyReportEmail(
      payload,
      async () => new Response("server failure", { status: 500 }),
    ),
    { kind: "ambiguous" },
  );
  assertEquals(
    await sendMonthlyReportEmail(payload, async () => {
      throw new TypeError("network timeout");
    }),
    { kind: "ambiguous" },
  );
});

Deno.test("email handler sends the generated PDF to the active teacher and marks sent", async () => {
  const harness = createHarness();
  const response = await harness.handler(emailRequest());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    sent: true,
    reportId: EMAIL_REPORT.id,
  });
  assertEquals(harness.sendCalls, 1);
  assertEquals(harness.store.row.email_status, "sent");
  assertEquals(harness.store.row.status, "sent");
  assertEquals(
    harness.store.row.recipient_email,
    "verified-teacher@example.test",
  );
  assertEquals(harness.store.row.brevo_message_id, "mail-1");
  assertEquals(
    harness.payloads[0].recipientEmail,
    "verified-teacher@example.test",
  );
  assertEquals(harness.payloads[0].pdfBytes, PDF);
});

Deno.test("definite Brevo failure keeps the PDF and permits retry", async () => {
  const harness = createHarness({
    results: [
      { kind: "rejected" },
      { kind: "accepted", messageId: "mail-retry" },
    ],
  });
  assertEquals((await harness.handler(emailRequest())).status, 502);
  assertEquals(harness.store.row.status, "generated");
  assertEquals(harness.store.row.email_status, "failed");
  assertEquals(harness.store.row.storage_path, EMAIL_REPORT.storage_path);

  assertEquals((await harness.handler(emailRequest())).status, 200);
  assertEquals(harness.sendCalls, 2);
  assertEquals(harness.store.row.email_status, "sent");
  assertEquals(
    harness.payloads[0].idempotencyKey,
    harness.payloads[1].idempotencyKey,
  );
});

Deno.test("already sent reports are not sent again", async () => {
  const harness = createHarness({
    initial: {
      ...EMAIL_REPORT,
      status: "sent",
      email_status: "sent",
    },
  });
  const response = await harness.handler(emailRequest());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    sent: true,
    existing: true,
    reportId: EMAIL_REPORT.id,
  });
  assertEquals(harness.sendCalls, 0);
});

Deno.test("concurrent requests claim and send only once", async () => {
  const harness = createHarness({ delaySend: true });
  const first = harness.handler(emailRequest());
  await harness.sendStarted;
  const second = await harness.handler(emailRequest());
  assertEquals(second.status, 202);
  harness.releaseSend();
  assertEquals((await first).status, 200);
  assertEquals(harness.sendCalls, 1);
});

Deno.test("claim rejects a teacher suspended after lookup", async () => {
  const harness = createHarness({ teacherStateAtClaim: "suspended" });
  assertEquals((await harness.handler(emailRequest())).status, 403);
  assertEquals(harness.sendCalls, 0);
  assertEquals(harness.store.row.email_status, "not_requested");
});

Deno.test("claim rejects a teacher whose verification was revoked", async () => {
  const harness = createHarness({ teacherStateAtClaim: "unverified" });
  assertEquals((await harness.handler(emailRequest())).status, 403);
  assertEquals(harness.sendCalls, 0);
  assertEquals(harness.store.row.email_status, "not_requested");
});

Deno.test("claim does not expose a report belonging to another teacher", async () => {
  const harness = createHarness({ reportOwnedByAnotherTeacher: true });
  assertEquals((await harness.handler(emailRequest())).status, 404);
  assertEquals(harness.sendCalls, 0);
});

Deno.test("competing atomic claims allow only one owner", async () => {
  const harness = createHarness();
  const [first, second] = await Promise.all([
    harness.store.claimEmail("teacher-auth", EMAIL_REPORT.id, "attempt-a"),
    harness.store.claimEmail("teacher-auth", EMAIL_REPORT.id, "attempt-b"),
  ]);
  assertEquals(
    [first.outcome, second.outcome].filter((x) => x === "claimed").length,
    1,
  );
  assertEquals(harness.store.row.email_status, "sending");
  assertEquals(
    harness.store.row.email_attempt_token,
    first.outcome === "claimed" ? "attempt-a" : "attempt-b",
  );
});

Deno.test("old attempt cannot finalize after a newer claim", async () => {
  const harness = createHarness();
  const first = await harness.store.claimEmail(
    "teacher-auth",
    EMAIL_REPORT.id,
    "attempt-old",
  );
  assertEquals(first.outcome, "claimed");
  harness.store.row.email_status = "failed";
  harness.store.row.email_attempt_token = null;
  const next = await harness.store.claimEmail(
    "teacher-auth",
    EMAIL_REPORT.id,
    "attempt-new",
  );
  assertEquals(next.outcome, "claimed");
  assertEquals(
    await harness.store.markEmailSent(
      EMAIL_REPORT.id,
      "attempt-old",
      "stale-message",
      new Date(),
    ),
    false,
  );
  assertEquals(harness.store.row.email_status, "sending");
  assertEquals(harness.store.row.email_attempt_token, "attempt-new");
});

Deno.test("missing Brevo configuration does not claim the report", async () => {
  const harness = createHarness({ brevoApiKey: null });
  const response = await harness.handler(emailRequest());
  assertEquals(response.status, 503);
  assertEquals(await response.json(), { error: "email_not_configured" });
  assertEquals(harness.store.row.email_status, "not_requested");
  assertEquals(harness.sendCalls, 0);
});

Deno.test("missing sender email does not call Brevo or claim the report", async () => {
  const harness = createHarness({ brevoSenderEmail: null });
  const response = await harness.handler(emailRequest());
  assertEquals(response.status, 503);
  assertEquals(await response.json(), { error: "email_not_configured" });
  assertEquals(harness.store.row.email_status, "not_requested");
  assertEquals(harness.sendCalls, 0);
});

Deno.test("ambiguous delivery cannot be retried automatically", async () => {
  const harness = createHarness({
    results: [
      { kind: "ambiguous" },
      { kind: "accepted", messageId: "must-not-send" },
    ],
  });
  assertEquals((await harness.handler(emailRequest())).status, 409);
  assertEquals(harness.store.row.email_status, "send_unknown");
  assertEquals((await harness.handler(emailRequest())).status, 409);
  assertEquals(harness.sendCalls, 1);
});

function brevoPayload(): MonthlyReportEmailPayload {
  return {
    apiKey: "test-secret",
    senderEmail: "reports@tuyu.example",
    senderName: "TuYu",
    recipientEmail: "teacher@example.test",
    idempotencyKey: EMAIL_REPORT.email_idempotency_key,
    year: 2026,
    month: 10,
    pdfBytes: PDF,
  };
}

function emailRequest(): Request {
  return new Request("https://edge.example.test/send-monthly-report", {
    method: "POST",
    headers: {
      Authorization: "Bearer teacher-token",
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ year: 2026, month: 10 }),
  });
}

function createHarness(options: {
  initial?: MonthlyReportEmailRecord;
  results?: Array<
    { kind: "accepted"; messageId: string | null } | {
      kind: "rejected";
    } | { kind: "ambiguous" }
  >;
  brevoApiKey?: string | null;
  brevoSenderEmail?: string | null;
  brevoSenderName?: string;
  delaySend?: boolean;
  teacherStateAtClaim?: "active" | "suspended" | "unverified";
  reportOwnedByAnotherTeacher?: boolean;
} = {}) {
  const store = new FakeEmailStore(
    options.initial ?? EMAIL_REPORT,
    options.teacherStateAtClaim ?? "active",
    options.reportOwnedByAnotherTeacher ?? false,
  );
  let resultIndex = 0;
  let sendCalls = 0;
  const payloads: MonthlyReportEmailPayload[] = [];
  let releaseSend!: () => void;
  let notifySendStarted!: () => void;
  const sendStarted = new Promise<void>((resolve) =>
    notifySendStarted = resolve
  );
  const handler = createMonthlyReportEmailHandler({
    authenticate: async (token) =>
      token === "teacher-token"
        ? { id: "teacher-auth", isAnonymous: false }
        : null,
    store,
    storage: new FakeEmailStorage(),
    brevoApiKey: options.brevoApiKey === undefined
      ? "configured-test-key"
      : options.brevoApiKey,
    brevoSenderEmail: options.brevoSenderEmail === undefined
      ? "reports@tuyu.example"
      : options.brevoSenderEmail,
    brevoSenderName: options.brevoSenderName ?? "TuYu",
    sendEmail: async (payload) => {
      sendCalls++;
      payloads.push(payload);
      notifySendStarted();
      if (options.delaySend) {
        await new Promise<void>((resolve) => releaseSend = resolve);
      }
      return options.results?.[resultIndex++] ?? {
        kind: "accepted",
        messageId: "mail-1",
      };
    },
    now: () => new Date("2026-11-20T12:00:00.000Z"),
  });
  return {
    handler,
    store,
    payloads,
    sendStarted,
    releaseSend: () => releaseSend(),
    get sendCalls() {
      return sendCalls;
    },
  };
}

class FakeEmailStore implements MonthlyReportEmailStore {
  row: MonthlyReportEmailRecord;
  private claimTeacherState: "active" | "suspended" | "unverified";
  private reportOwnedByAnotherTeacher: boolean;

  constructor(
    row: MonthlyReportEmailRecord,
    claimTeacherState: "active" | "suspended" | "unverified",
    reportOwnedByAnotherTeacher: boolean,
  ) {
    this.row = { ...row };
    this.claimTeacherState = claimTeacherState;
    this.reportOwnedByAnotherTeacher = reportOwnedByAnotherTeacher;
  }

  async findActiveTeacherId(authUserId: string) {
    return authUserId === "teacher-auth" ? { id: "teacher-1" } : null;
  }

  async getEmailReport(teacherId: string, year: number, month: number) {
    if (this.reportOwnedByAnotherTeacher) return null;
    return this.row.teacher_id === teacherId &&
        this.row.report_year === year && this.row.report_month === month
      ? { ...this.row }
      : null;
  }

  async claimEmail(authUserId: string, reportId: string, attemptToken: string) {
    if (authUserId !== "teacher-auth") {
      return { outcome: "teacher_unavailable" as const };
    }
    if (this.claimTeacherState !== "active") {
      return { outcome: "teacher_unavailable" as const };
    }
    if (
      this.row.id !== reportId || this.row.teacher_id !== "teacher-1" ||
      this.row.status !== "generated" ||
      !["not_requested", "failed"].includes(this.row.email_status)
    ) return { outcome: "not_claimable" as const };
    this.row.recipient_email = "verified-teacher@example.test";
    this.row.email_status = "sending";
    this.row.email_attempt_token = attemptToken;
    this.row.email_attempted_at = "2026-11-20T12:00:00.000Z";
    return {
      outcome: "claimed" as const,
      report: {
        id: this.row.id,
        report_year: this.row.report_year,
        report_month: this.row.report_month,
        recipient_email: this.row.recipient_email,
        storage_path: this.row.storage_path!,
        email_idempotency_key: this.row.email_idempotency_key,
        email_attempt_token: attemptToken,
        email_attempted_at: this.row.email_attempted_at,
      },
    };
  }

  async markEmailSent(
    reportId: string,
    attemptToken: string,
    messageId: string | null,
    now: Date,
  ) {
    if (!this.ownsAttempt(reportId, attemptToken)) return false;
    this.row.status = "sent";
    this.row.email_status = "sent";
    this.row.sent_at = now.toISOString();
    this.row.brevo_message_id = messageId;
    this.row.email_attempt_token = null;
    return true;
  }

  async markEmailFailed(
    reportId: string,
    attemptToken: string,
    errorCode: string,
    _now: Date,
  ) {
    if (!this.ownsAttempt(reportId, attemptToken)) return false;
    this.row.email_status = "failed";
    this.row.email_error_code = errorCode;
    this.row.email_attempt_token = null;
    return true;
  }

  async markEmailUnknown(
    reportId: string,
    attemptToken: string,
    _now: Date,
  ) {
    if (!this.ownsAttempt(reportId, attemptToken)) return false;
    this.row.email_status = "send_unknown";
    this.row.email_error_code = "delivery_unknown";
    this.row.email_attempt_token = null;
    return true;
  }

  private ownsAttempt(reportId: string, attemptToken: string): boolean {
    return this.row.id === reportId && this.row.status === "generated" &&
      this.row.email_status === "sending" &&
      this.row.email_attempt_token === attemptToken;
  }
}

class FakeEmailStorage implements MonthlyReportEmailStorage {
  async download(_path: string): Promise<Uint8Array> {
    return PDF;
  }
}
