import { parseTeacherLinkRequest } from "./teacher_link_request.ts";

function assertEquals(actual: unknown, expected: unknown): void {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`Expected ${JSON.stringify(expected)}, received ${JSON.stringify(actual)}`);
  }
}

Deno.test("accepts and normalizes the supported teacher-link payload", () => {
  assertEquals(
    parseTeacherLinkRequest('{"code":"6162","studentName":"  Alex  ","schoolStage":"lower"}'),
    { code: "6162", studentName: "Alex", schoolStage: "lower" },
  );
});

Deno.test("rejects malformed, empty, oversized, or non-object payloads", () => {
  assertEquals(parseTeacherLinkRequest("{"), null);
  assertEquals(parseTeacherLinkRequest("[]"), null);
  assertEquals(parseTeacherLinkRequest('{"code":"6162","studentName":" ","schoolStage":"lower"}'), null);
  assertEquals(parseTeacherLinkRequest(`{"x":"${"a".repeat(4096)}"}`), null);
});

Deno.test("rejects unsupported fields so a client cannot supply teacher assignment", () => {
  assertEquals(
    parseTeacherLinkRequest('{"code":"6162","studentName":"Alex","schoolStage":"lower","teacher_id":"arbitrary"}'),
    null,
  );
});

Deno.test("rejects unsupported school stages", () => {
  assertEquals(
    parseTeacherLinkRequest('{"code":"6162","studentName":"Alex","schoolStage":"middle"}'),
    null,
  );
});
