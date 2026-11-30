import { createClient } from "npm:@supabase/supabase-js@2";
import { sendMonthlyReportEmail } from "../_shared/brevo_email.ts";
import { createMonthlyReportEmailHandler } from "../_shared/monthly_report_email_handler.ts";
import { MonthlyReportStore } from "../_shared/monthly_report_store.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL");
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
const brevoApiKey = Deno.env.get("BREVO_API_KEY") ?? null;
const brevoSenderEmail = Deno.env.get("BREVO_SENDER_EMAIL") ?? null;
const brevoSenderName = Deno.env.get("BREVO_SENDER_NAME") || "TuYu";

if (!supabaseUrl || !serviceRoleKey) {
  console.error("send-monthly-report: server configuration is missing");
  Deno.serve(() => new Response("Service unavailable", { status: 503 }));
} else {
  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const handler = createMonthlyReportEmailHandler({
    authenticate: async (token) => {
      const { data, error } = await admin.auth.getUser(token);
      if (error || !data.user) return null;
      return { id: data.user.id, isAnonymous: data.user.is_anonymous === true };
    },
    store: new MonthlyReportStore(admin),
    storage: {
      async download(path) {
        const { data, error } = await admin.storage
          .from("tuyu-monthly-reports")
          .download(path);
        if (error || !data) throw new Error("report_download_failed");
        return new Uint8Array(await data.arrayBuffer());
      },
    },
    brevoApiKey,
    brevoSenderEmail,
    brevoSenderName,
    sendEmail: sendMonthlyReportEmail,
    now: () => new Date(),
  });
  Deno.serve(handler);
}
