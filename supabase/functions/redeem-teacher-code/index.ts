import { createClient } from "npm:@supabase/supabase-js@2";
import { maxTeacherLinkRequestBytes, parseTeacherLinkRequest } from "../_shared/teacher_link_request.ts";
import { recoverTeacherEmail } from "../_shared/teacher_code.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};
const genericFailure = () =>
  new Response(JSON.stringify({ linked: false, message: "No se pudo validar el código." }), {
    status: 200,
    headers: corsHeaders,
  });

async function handleRequest(request: Request): Promise<Response> {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return new Response("Method not allowed", { status: 405, headers: corsHeaders });
  }

  const authorization = request.headers.get("Authorization");
  const token = authorization?.match(/^Bearer\s+(.+)$/i)?.[1];
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!token || !supabaseUrl || !serviceRoleKey) {
    return new Response("Unauthorized", { status: 401, headers: corsHeaders });
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: authData, error: authError } = await admin.auth.getUser(token);
  const user = authData.user;
  if (authError || !user || user.is_anonymous !== true) {
    return new Response("Unauthorized", { status: 401, headers: corsHeaders });
  }

  // Count every authenticated call before looking at the supplied code. The
  // database function allows 10 attempts per anonymous UID in a rolling window.
  const { data: mayAttempt, error: limitError } = await admin.rpc(
    "consume_teacher_link_attempt",
    { p_user_id: user.id },
  );
  if (limitError) {
    return new Response("Temporarily unavailable", { status: 503, headers: corsHeaders });
  }
  if (mayAttempt !== true) {
    return new Response("Too many attempts", { status: 429, headers: corsHeaders });
  }

  let rawBody: string;
  try {
    const contentType = request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase();
    if (contentType !== "application/json") {
      return genericFailure();
    }
    const contentLength = request.headers.get("Content-Length");
    if (contentLength !== null && (!/^\d+$/.test(contentLength) || Number(contentLength) > maxTeacherLinkRequestBytes)) {
      return new Response("Invalid request", { status: 413, headers: corsHeaders });
    }
    const reader = request.body?.getReader();
    if (!reader) {
      return genericFailure();
    }
    const chunks: Uint8Array[] = [];
    let bodyBytes = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      bodyBytes += value.byteLength;
      if (bodyBytes > maxTeacherLinkRequestBytes) {
        await reader.cancel();
        return new Response("Invalid request", { status: 413, headers: corsHeaders });
      }
      chunks.push(value);
    }
    const bodyBuffer = new Uint8Array(bodyBytes);
    let offset = 0;
    for (const chunk of chunks) {
      bodyBuffer.set(chunk, offset);
      offset += chunk.byteLength;
    }
    rawBody = new TextDecoder("utf-8", { fatal: true }).decode(bodyBuffer);
  } catch {
    return genericFailure();
  }
  const linkRequest = parseTeacherLinkRequest(rawBody);
  if (!linkRequest) {
    return genericFailure();
  }
  const teacherEmail = recoverTeacherEmail(linkRequest.code);
  if (!teacherEmail) {
    return genericFailure();
  }

  const { data: linked, error: linkError } = await admin.rpc(
    "redeem_student_teacher_link",
    {
      p_user_id: user.id,
      p_teacher_email: teacherEmail,
      p_student_name: linkRequest.studentName,
      p_school_stage: linkRequest.schoolStage,
    },
  );
  if (linkError) {
    return new Response("Temporarily unavailable", { status: 503, headers: corsHeaders });
  }
  if (linked !== true) {
    return genericFailure();
  }

  return new Response(JSON.stringify({ linked: true }), {
    status: 200,
    headers: corsHeaders,
  });
}

Deno.serve(async (request: Request): Promise<Response> => {
  try {
    return await handleRequest(request);
  } catch {
    // Do not log request bodies, teacher codes, or child data.
    console.error("redeem-teacher-code: unexpected server error");
    return new Response("Temporarily unavailable", { status: 503, headers: corsHeaders });
  }
});
