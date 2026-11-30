import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import type { SosTeacherRecipient } from "./sos_message_handler.ts";
import type { SosRequestClaim } from "./sos_message_handler.ts";

export class SosMessageStore {
  constructor(private readonly admin: SupabaseClient) {}

  async findLinkedStudentTeacher(
    authUserId: string,
  ): Promise<SosTeacherRecipient | null> {
    const { data: student, error: studentError } = await this.admin
      .from("students")
      .select("name,teacher_id")
      .eq("auth_user_id", authUserId)
      .maybeSingle();
    if (studentError) throw new Error("student_lookup_failed");
    if (!student || typeof student.teacher_id !== "string") return null;

    const { data: teacher, error: teacherError } = await this.admin
      .from("teachers")
      .select("email,status,auth_user_id,verified_at")
      .eq("id", student.teacher_id)
      .maybeSingle();
    if (teacherError) throw new Error("teacher_lookup_failed");
    if (
      !teacher || teacher.status !== "active" ||
      typeof teacher.auth_user_id !== "string" ||
      typeof teacher.verified_at !== "string" ||
      typeof teacher.email !== "string" ||
      typeof student.name !== "string"
    ) return null;

    return { studentName: student.name, teacherEmail: teacher.email };
  }

  async claimRequest(
    requestId: string,
    authUserId: string,
    requestHash: string,
  ): Promise<SosRequestClaim> {
    const { data, error } = await this.admin.rpc("claim_sos_message_request", {
      p_request_id: requestId,
      p_auth_user_id: authUserId,
      p_request_hash: requestHash,
    });
    if (error) throw new Error("sos_request_claim_failed");
    const row = Array.isArray(data) ? data[0] : data;
    if (!row || typeof row !== "object") {
      throw new Error("sos_request_claim_invalid");
    }
    const result = row as Record<string, unknown>;
    if (result.owner_matches === false || result.payload_matches === false) {
      return { kind: "foreign" };
    }
    if (result.claimed === true) return { kind: "claimed" };
    const status = result.status;
    if (
      status !== "processing" && status !== "sent" && status !== "rejected" &&
      status !== "ambiguous"
    ) throw new Error("sos_request_claim_invalid");
    return { kind: "existing", status };
  }

  async completeRequest(
    requestId: string,
    authUserId: string,
    status: "sent" | "rejected" | "ambiguous",
  ): Promise<void> {
    const { data, error } = await this.admin.rpc(
      "complete_sos_message_request",
      {
        p_request_id: requestId,
        p_auth_user_id: authUserId,
        p_status: status,
      },
    );
    if (error || data !== true) {
      throw new Error("sos_request_completion_failed");
    }
  }
}
