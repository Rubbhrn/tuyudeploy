import { createClient } from "npm:@supabase/supabase-js@2";
import { sendSosEmail } from "../_shared/sos_email.ts";
import { createSosMessageHandler } from "../_shared/sos_message_handler.ts";
import { SosMessageStore } from "../_shared/sos_message_store.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL");
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const brevoApiKey = Deno.env.get("BREVO_API_KEY") ?? null;
const brevoSenderEmail = Deno.env.get("BREVO_SENDER_EMAIL") ?? null;
const brevoSenderName = Deno.env.get("BREVO_SENDER_NAME") || "TuYu";

if (!supabaseUrl || !serviceRoleKey) {
  console.error("send-sos-message: server configuration is missing");
  Deno.serve(() => new Response("Service unavailable", { status: 503 }));
} else {
  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const store = new SosMessageStore(admin);
  const handler = createSosMessageHandler({
    authenticate: async (token) => {
      const { data, error } = await admin.auth.getUser(token);
      if (error || !data.user) return null;
      return { id: data.user.id, isAnonymous: data.user.is_anonymous === true };
    },
    findLinkedStudentTeacher: (authUserId) =>
      store.findLinkedStudentTeacher(authUserId),
    claimRequest: (requestId, authUserId, requestHash) =>
      store.claimRequest(requestId, authUserId, requestHash),
    completeRequest: (requestId, authUserId, status) =>
      store.completeRequest(requestId, authUserId, status),
    apiKey: brevoApiKey,
    senderEmail: brevoSenderEmail,
    senderName: brevoSenderName,
    sendEmail: sendSosEmail,
  });
  Deno.serve(handler);
}
