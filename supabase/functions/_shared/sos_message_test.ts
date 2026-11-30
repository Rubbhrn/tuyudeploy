import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import {
  createSosMessageHandler,
  type SosEmailPayload,
  type SosEmailResult,
  type SosMessageDependencies,
} from "./sos_message_handler.ts";

const REQUEST_ID = "8b2d8201-b0f8-4f6a-a1e9-ef1a8a6a0c37";
const REQUEST_ID_TWO = "8b2d8201-b0f8-4f6a-a1e9-ef1a8a6a0c38";
const REQUEST_ID_THREE = "8b2d8201-b0f8-4f6a-a1e9-ef1a8a6a0c39";
const LINKED_RECIPIENT = {
  studentName: "Alumno de prueba",
  teacherEmail: "linked-teacher@example.test",
};

type StoredRequest = {
  owner: string;
  requestHash: string;
  status: "processing" | "sent" | "rejected" | "ambiguous";
};

function makeHandler(options: {
  recipient?: typeof LINKED_RECIPIENT | null;
  user?: { id: string; isAnonymous: boolean } | null;
  sendResult?: SosEmailResult;
  sendEmail?: (payload: SosEmailPayload) => Promise<SosEmailResult>;
} = {}) {
  const sent: SosEmailPayload[] = [];
  const requests = new Map<string, StoredRequest>();
  let lookupCount = 0;
  const dependencies: SosMessageDependencies = {
    authenticate: async () =>
      options.user ?? { id: "student-auth", isAnonymous: true },
    findLinkedStudentTeacher: async () => {
      lookupCount++;
      return options.recipient === undefined
        ? LINKED_RECIPIENT
        : options.recipient;
    },
    claimRequest: async (requestId, authUserId, requestHash) => {
      const existing = requests.get(requestId);
      if (existing) {
        if (
          existing.owner !== authUserId || existing.requestHash !== requestHash
        ) {
          return { kind: "foreign" };
        }
        return { kind: "existing", status: existing.status };
      }
      requests.set(requestId, {
        owner: authUserId,
        requestHash,
        status: "processing",
      });
      return { kind: "claimed" };
    },
    completeRequest: async (requestId, authUserId, status) => {
      const request = requests.get(requestId);
      if (!request || request.owner !== authUserId) {
        throw new Error("request ownership mismatch");
      }
      request.status = status;
    },
    apiKey: "test-key",
    senderEmail: "sender@example.test",
    senderName: "TuYu test",
    sendEmail: async (payload) => {
      sent.push(payload);
      return options.sendEmail
        ? await options.sendEmail(payload)
        : options.sendResult ?? { kind: "accepted" };
    },
  };
  return {
    handler: createSosMessageHandler(dependencies),
    sent,
    lookupCount: () => lookupCount,
  };
}

function post(
  message: unknown,
  requestId = REQUEST_ID,
  authorization = "Bearer valid-token",
): Request {
  return new Request("https://example.test/send-sos-message", {
    method: "POST",
    headers: {
      authorization,
      "content-type": "application/json",
    },
    body: JSON.stringify({ message, requestId }),
  });
}

Deno.test("sends the exact message only to the authenticated student's linked teacher", async () => {
  const { handler, sent } = makeHandler();
  const message = "  Necesito hablar contigo.\nGracias.  ";
  const response = await handler(post(message));

  assertEquals(response.status, 200);
  assertEquals(await response.json(), { accepted: true });
  assertEquals(sent.length, 1);
  assertEquals(sent[0].studentName, LINKED_RECIPIENT.studentName);
  assertEquals(sent[0].teacherEmail, LINKED_RECIPIENT.teacherEmail);
  assertEquals(sent[0].message, message);
});

Deno.test("replaying a completed request returns success without sending twice", async () => {
  const { handler, sent } = makeHandler();
  assertEquals((await handler(post("Ayuda."))).status, 200);
  const replay = await handler(post("Ayuda."));
  assertEquals(replay.status, 200);
  assertEquals(await replay.json(), { accepted: true, duplicate: true });
  assertEquals(sent.length, 1);
});

Deno.test("rejects a request id already owned by another student", async () => {
  const { handler, sent } = makeHandler();
  await handler(post("Primer alumno."));
  const otherStudent = createSosMessageHandler({
    authenticate: async () => ({ id: "other-student-auth", isAnonymous: true }),
    findLinkedStudentTeacher: async () => LINKED_RECIPIENT,
    claimRequest: async (requestId, authUserId) => {
      assertEquals(requestId, REQUEST_ID);
      assertEquals(authUserId, "other-student-auth");
      return { kind: "foreign" };
    },
    completeRequest: async () => {},
    apiKey: "test-key",
    senderEmail: "sender@example.test",
    senderName: "TuYu test",
    sendEmail: async () => ({ kind: "accepted" }),
  });
  assertEquals((await otherStudent(post("Segundo alumno."))).status, 409);
  assertEquals(sent.length, 1);
});

Deno.test("rejects reuse of a request id with a different message", async () => {
  const { handler, sent } = makeHandler();
  assertEquals((await handler(post("Mensaje original."))).status, 200);
  const changedMessage = await handler(post("Mensaje distinto."));
  assertEquals(changedMessage.status, 409);
  assertEquals(sent.length, 1);
});

Deno.test("a simultaneous replay does not call the email provider twice", async () => {
  let release!: (result: SosEmailResult) => void;
  let markStarted!: () => void;
  const started = new Promise<void>((resolve) => markStarted = resolve);
  const waiting = new Promise<SosEmailResult>((resolve) => release = resolve);
  const { handler, sent } = makeHandler({
    sendEmail: async () => {
      markStarted();
      return await waiting;
    },
  });
  const first = handler(post("Necesito hablar."));
  await started;
  const second = await handler(post("Necesito hablar."));
  assertEquals(second.status, 503);
  assertEquals(await second.json(), { error: "delivery_unknown" });
  release({ kind: "accepted" });
  assertEquals((await first).status, 200);
  assertEquals(sent.length, 1);
});

Deno.test("does not mark rejected messages sent and does not resend their request id", async () => {
  const { handler, sent } = makeHandler({ sendResult: { kind: "rejected" } });
  assertEquals((await handler(post("Necesito hablar."))).status, 502);
  assertEquals((await handler(post("Necesito hablar."))).status, 502);
  assertEquals(sent.length, 1);
});

Deno.test("keeps ambiguous requests terminal for retries", async () => {
  const { handler, sent } = makeHandler({ sendResult: { kind: "ambiguous" } });
  assertEquals((await handler(post("Necesito hablar."))).status, 503);
  assertEquals((await handler(post("Necesito hablar."))).status, 503);
  assertEquals(sent.length, 1);
});

Deno.test("rejects students without an active linked teacher", async () => {
  const { handler, sent } = makeHandler({ recipient: null });
  const response = await handler(post("Necesito hablar."));
  assertEquals(response.status, 403);
  assertEquals(sent.length, 0);
});

Deno.test("rejects empty messages and enforces the code point limit", async () => {
  const { handler, sent } = makeHandler();
  assertEquals((await handler(post("  \n "))).status, 400);
  assertEquals((await handler(post("á".repeat(300), REQUEST_ID))).status, 200);
  assertEquals((await handler(post("á".repeat(301)))).status, 413);
  assertEquals(
    (await handler(post("e\u0301".repeat(150), REQUEST_ID_TWO))).status,
    200,
  );
  assertEquals((await handler(post("e\u0301".repeat(151)))).status, 413);
  assertEquals(
    (await handler(post("👨‍👩‍👧‍👦".repeat(42), REQUEST_ID_THREE))).status,
    200,
  );
  assertEquals((await handler(post("👨‍👩‍👧‍👦".repeat(43)))).status, 413);
  assertEquals(sent.length, 3);
});

Deno.test("rejects requests without a valid id and refuses a client recipient", async () => {
  const { handler, sent, lookupCount } = makeHandler();
  assertEquals((await handler(post("Ayuda.", "not-a-uuid"))).status, 400);
  assertEquals(
    (await handler(
      new Request(
        "https://example.test/send-sos-message",
        {
          method: "POST",
          headers: {
            authorization: "Bearer valid-token",
            "content-type": "application/json",
          },
          body: JSON.stringify({
            message: "Ayuda.",
            requestId: REQUEST_ID,
            teacherEmail: "other@example.test",
          }),
        },
      ),
    )).status,
    400,
  );
  assertEquals(lookupCount(), 0);
  assertEquals(sent.length, 0);
});

Deno.test("rejects missing and non-anonymous authentication", async () => {
  const missing = makeHandler();
  assertEquals(
    (await missing.handler(post("Ayuda.", REQUEST_ID, ""))).status,
    401,
  );
  assertEquals(missing.lookupCount(), 0);

  const teacher = makeHandler({
    user: { id: "teacher-auth", isAnonymous: false },
  });
  assertEquals((await teacher.handler(post("Ayuda."))).status, 401);
  assertEquals(teacher.lookupCount(), 0);
});
