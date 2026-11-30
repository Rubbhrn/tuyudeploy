import { createClient } from "npm:@supabase/supabase-js@2";
import {
  createMonthlyReportHandler,
  REPORT_BUCKET,
  type ReportObjectStorage,
} from "../_shared/monthly_report_handler.ts";
import { renderMonthlyReportPdf } from "../_shared/monthly_report_pdf.ts";
import { MonthlyReportStore } from "../_shared/monthly_report_store.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL");
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

if (!supabaseUrl || !serviceRoleKey) {
  console.error(
    "generate-monthly-report: required server configuration is missing",
  );
  Deno.serve(() => new Response("Service unavailable", { status: 503 }));
} else {
  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const storage: ReportObjectStorage = {
    async upload(path, bytes) {
      const { error } = await admin.storage.from(REPORT_BUCKET).upload(
        path,
        bytes,
        {
          contentType: "application/pdf",
          upsert: false,
          cacheControl: "300",
        },
      );
      if (error) throw new Error("storage_upload_failed");
    },
    async remove(path) {
      const { error } = await admin.storage.from(REPORT_BUCKET).remove([path]);
      if (error) throw new Error("storage_remove_failed");
    },
    async sign(path, expiresInSeconds) {
      const { data, error } = await admin.storage
        .from(REPORT_BUCKET)
        .createSignedUrl(path, expiresInSeconds);
      if (error || !data?.signedUrl) throw new Error("storage_sign_failed");
      return data.signedUrl;
    },
  };

  const handler = createMonthlyReportHandler({
    authenticate: async (token) => {
      const { data, error } = await admin.auth.getUser(token);
      if (error || !data.user) return null;
      return { id: data.user.id, isAnonymous: data.user.is_anonymous === true };
    },
    store: new MonthlyReportStore(admin),
    storage,
    renderPdf: renderMonthlyReportPdf,
    now: () => new Date(),
  });
  Deno.serve(handler);
}
