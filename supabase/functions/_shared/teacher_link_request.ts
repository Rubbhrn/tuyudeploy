export const maxTeacherLinkRequestBytes = 4096;

export type TeacherLinkRequest = {
  code: unknown;
  studentName: string;
  schoolStage: "lower" | "upper";
};

export function parseTeacherLinkRequest(rawBody: string): TeacherLinkRequest | null {
  if (new TextEncoder().encode(rawBody).byteLength > maxTeacherLinkRequestBytes) {
    return null;
  }

  let payload: unknown;
  try {
    payload = JSON.parse(rawBody);
  } catch {
    return null;
  }
  if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
    return null;
  }

  const body = payload as Record<string, unknown>;
  if (Object.keys(body).some((key) => !["code", "studentName", "schoolStage"].includes(key))) {
    return null;
  }
  if (typeof body.studentName !== "string" || body.studentName.trim().length === 0) {
    return null;
  }
  if (body.schoolStage !== "lower" && body.schoolStage !== "upper") {
    return null;
  }

  return {
    code: body.code,
    studentName: body.studentName.trim(),
    schoolStage: body.schoolStage,
  };
}
