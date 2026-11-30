import { recoverTeacherEmail } from "./teacher_code.ts";

function assertEquals(actual: unknown, expected: unknown): void {
  if (actual !== expected) {
    throw new Error(`Expected ${String(expected)}, received ${String(actual)}`);
  }
}

Deno.test("decodes the legacy hex username and normalizes case", () => {
  assertEquals(recoverTeacherEmail("6162"), "ab@gmail.com");
  assertEquals(recoverTeacherEmail("4A4B"), "jk@gmail.com");
  assertEquals(
    recoverTeacherEmail("747579752e707275656261"),
    "tuyu.prueba@gmail.com",
  );
});

Deno.test("rejects empty, odd-length and non-hexadecimal codes", () => {
  assertEquals(recoverTeacherEmail(""), null);
  assertEquals(recoverTeacherEmail("616"), null);
  assertEquals(recoverTeacherEmail("61zz"), null);
});

Deno.test("rejects decoded whitespace and address separators", () => {
  assertEquals(recoverTeacherEmail("40"), null);
  assertEquals(recoverTeacherEmail("20"), null);
  assertEquals(recoverTeacherEmail("0041"), null);
  assertEquals(recoverTeacherEmail("7f"), null);
});

Deno.test("enforces the encoded size bound without changing legacy decoding", () => {
  assertEquals(
    recoverTeacherEmail("61".repeat(64)),
    `${"a".repeat(64)}@gmail.com`,
  );
  assertEquals(recoverTeacherEmail("61".repeat(65)), null);
});

Deno.test("rejects values that are not strings", () => {
  assertEquals(recoverTeacherEmail(null), null);
});
