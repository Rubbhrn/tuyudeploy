/**
 * Decode TuYu's legacy hexadecimal Gmail username code. This is reversible
 * compatibility logic, not authentication. The resulting address must only be
 * used for a server-side lookup of an active, verified teacher.
 */
export function recoverTeacherEmail(code: unknown): string | null {
  if (typeof code !== "string" || code.length < 2 || code.length > 128) {
    return null;
  }
  if (code.length % 2 !== 0 || !/^[0-9a-fA-F]+$/.test(code)) {
    return null;
  }

  let username = "";
  for (let offset = 0; offset < code.length; offset += 2) {
    username += String.fromCharCode(Number.parseInt(code.slice(offset, offset + 2), 16));
  }

  // Gmail usernames cannot contain whitespace, control characters or another
  // address separator. Invalid decoded values never reach the database lookup.
  if (!username || /[@\s\x00-\x1F\x7F]/.test(username)) {
    return null;
  }
  return `${username.toLowerCase()}@gmail.com`;
}
