import { SupabaseClient } from "npm:@supabase/supabase-js@2";
import type {
  EmotionEventRecord,
  GameEventRecord,
  StudentRecord,
  TeacherRecord,
} from "./monthly_report_domain.ts";

export interface MonthlyReportSnapshot {
  teacher: Pick<TeacherRecord, "id" | "name">;
  students: StudentRecord[];
  current_emotions: EmotionEventRecord[];
  current_games: GameEventRecord[];
  previous_emotions: EmotionEventRecord[];
  previous_games: GameEventRecord[];
}

export interface MonthlyReportRecord {
  id: string;
  teacher_id: string;
  report_year: number;
  report_month: number;
  recipient_email: string;
  generated_at: string | null;
  status: "pending" | "processing" | "generated" | "sent" | "failed";
  storage_path: string | null;
  error_code: string | null;
  updated_at: string;
}

export interface MonthlyReportEmailRecord {
  id: string;
  teacher_id: string;
  report_year: number;
  report_month: number;
  recipient_email: string;
  status: MonthlyReportRecord["status"];
  storage_path: string | null;
  sent_at: string | null;
  brevo_message_id: string | null;
  email_status:
    | "not_requested"
    | "sending"
    | "send_unknown"
    | "failed"
    | "sent";
  email_idempotency_key: string;
  email_attempt_token: string | null;
  email_attempted_at: string | null;
  email_error_code: string | null;
}

export interface ClaimedMonthlyReportEmail {
  id: string;
  report_year: number;
  report_month: number;
  recipient_email: string;
  storage_path: string;
  email_idempotency_key: string;
  email_attempt_token: string;
  email_attempted_at: string;
}

export type MonthlyReportEmailClaimResult =
  | { outcome: "claimed"; report: ClaimedMonthlyReportEmail }
  | {
    outcome:
      | "teacher_unavailable"
      | "report_unavailable"
      | "not_claimable"
      | "invalid_request";
  };

export class ReportStoreError extends Error {
  constructor(readonly code: string) {
    super(code);
  }
}

const REPORT_COLUMNS =
  "id,teacher_id,report_year,report_month,recipient_email,generated_at,status,storage_path,error_code,updated_at";
const EMAIL_REPORT_COLUMNS =
  "id,teacher_id,report_year,report_month,recipient_email,status,storage_path,sent_at,brevo_message_id,email_status,email_idempotency_key,email_attempt_token,email_attempted_at,email_error_code";
export const REPORT_LIMITS = {
  // Hard ceilings tuned to keep one report's payload bounded in Edge memory.
  maxStudents: 200,
  maxEventsPerKindAndPeriod: 1000,
  maxInputBytesPerKindAndPeriod: 256 * 1024,
  maxTeacherNameCodePoints: 120,
  maxStudentNameCodePoints: 120,
  maxEmotionNameCodePoints: 120,
  maxGameNameCodePoints: 120,
  maxExplanationCodePoints: 1000,
  maxInputBytesPerReport: 512 * 1024,
  maxPdfBytes: 8 * 1024 * 1024,
} as const;

export class MonthlyReportStore {
  constructor(private readonly admin: SupabaseClient) {}

  async findActiveTeacher(authUserId: string): Promise<TeacherRecord | null> {
    const { data, error } = await this.admin
      .from("teachers")
      .select("id,name,email")
      .eq("auth_user_id", authUserId)
      .eq("status", "active")
      .not("verified_at", "is", null)
      .maybeSingle();
    if (error) throw new ReportStoreError("teacher_lookup_failed");
    return data as TeacherRecord | null;
  }

  async findActiveTeacherId(
    authUserId: string,
  ): Promise<Pick<TeacherRecord, "id"> | null> {
    const { data, error } = await this.admin
      .from("teachers")
      .select("id")
      .eq("auth_user_id", authUserId)
      .eq("status", "active")
      .not("verified_at", "is", null)
      .maybeSingle();
    if (error) throw new ReportStoreError("teacher_lookup_failed");
    return data as Pick<TeacherRecord, "id"> | null;
  }

  async captureReportSnapshot(
    teacherId: string,
    authUserId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportSnapshot> {
    const { data, error } = await this.admin.rpc(
      "capture_monthly_report_snapshot",
      {
        p_teacher_id: teacherId,
        p_auth_user_id: authUserId,
        p_report_year: year,
        p_report_month: month,
      },
    );
    if (error) throw new ReportStoreError("report_snapshot_failed");
    if (!isRecord(data)) throw new ReportStoreError("report_snapshot_failed");
    if (data.error === "report_too_large") {
      throw new ReportStoreError("report_too_large");
    }
    if (data.error === "teacher_unavailable") {
      throw new ReportStoreError("teacher_unavailable");
    }
    if (data.error === "invalid_period") {
      throw new ReportStoreError("invalid_period");
    }
    if (data.error === "forbidden") {
      throw new ReportStoreError("snapshot_forbidden");
    }
    const expected = [
      "current_emotions",
      "current_games",
      "previous_emotions",
      "previous_games",
      "students",
      "teacher",
    ];
    const collectionKeys = [
      "current_emotions",
      "current_games",
      "previous_emotions",
      "previous_games",
      "students",
    ];
    if (
      Object.keys(data).sort().join(",") !== expected.sort().join(",") ||
      !collectionKeys.every((key) => Array.isArray(data[key]))
    ) throw new ReportStoreError("report_snapshot_failed");

    const snapshot = data as unknown as MonthlyReportSnapshot;
    if (
      !isRecord(snapshot.teacher) ||
      Object.keys(snapshot.teacher).sort().join(",") !== "id,name" ||
      typeof snapshot.teacher.id !== "string" ||
      snapshot.teacher.id !== teacherId ||
      typeof snapshot.teacher.name !== "string"
    ) throw new ReportStoreError("report_snapshot_failed");
    assertStudentPage(snapshot.students, 0);
    if (
      codePointLength(snapshot.teacher.name) >
        REPORT_LIMITS.maxTeacherNameCodePoints
    ) throw new ReportStoreError("report_too_large");
    validateEmotionRows(snapshot.current_emotions, 0);
    validateEmotionRows(snapshot.previous_emotions, 0);
    validateGameRows(snapshot.current_games, 0);
    validateGameRows(snapshot.previous_games, 0);
    if (
      new TextEncoder().encode(JSON.stringify(snapshot)).byteLength >
        REPORT_LIMITS.maxInputBytesPerReport
    ) throw new ReportStoreError("report_too_large");
    return snapshot;
  }

  async getReport(
    teacherId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord | null> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .select(REPORT_COLUMNS)
      .eq("teacher_id", teacherId)
      .eq("report_year", year)
      .eq("report_month", month)
      .maybeSingle();
    if (error) throw new ReportStoreError("report_lookup_failed");
    return data as MonthlyReportRecord | null;
  }

  async getReportById(reportId: string): Promise<MonthlyReportRecord | null> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .select(REPORT_COLUMNS)
      .eq("id", reportId)
      .maybeSingle();
    if (error) throw new ReportStoreError("report_lookup_failed");
    return data as MonthlyReportRecord | null;
  }

  async getEmailReport(
    teacherId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportEmailRecord | null> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .select(EMAIL_REPORT_COLUMNS)
      .eq("teacher_id", teacherId)
      .eq("report_year", year)
      .eq("report_month", month)
      .maybeSingle();
    if (error) throw new ReportStoreError("report_lookup_failed");
    return data as MonthlyReportEmailRecord | null;
  }

  async claimEmail(
    authUserId: string,
    reportId: string,
    attemptToken: string,
  ): Promise<MonthlyReportEmailClaimResult> {
    const { data, error } = await this.admin.rpc(
      "claim_monthly_report_email",
      {
        p_auth_user_id: authUserId,
        p_report_id: reportId,
        p_attempt_token: attemptToken,
      },
    );
    if (error) throw new ReportStoreError("email_claim_failed");
    if (!Array.isArray(data) || data.length !== 1 || !isRecord(data[0])) {
      throw new ReportStoreError("email_claim_failed");
    }
    const row = data[0];
    if (
      row.outcome === "teacher_unavailable" ||
      row.outcome === "report_unavailable" ||
      row.outcome === "not_claimable" ||
      row.outcome === "invalid_request"
    ) return { outcome: row.outcome };
    if (
      row.outcome !== "claimed" ||
      typeof row.report_id !== "string" ||
      !Number.isInteger(row.report_year) ||
      !Number.isInteger(row.report_month) ||
      typeof row.recipient_email !== "string" ||
      typeof row.storage_path !== "string" ||
      typeof row.email_idempotency_key !== "string" ||
      typeof row.email_attempt_token !== "string" ||
      typeof row.email_attempted_at !== "string"
    ) throw new ReportStoreError("email_claim_failed");
    return {
      outcome: "claimed",
      report: {
        id: row.report_id,
        report_year: row.report_year as number,
        report_month: row.report_month as number,
        recipient_email: row.recipient_email,
        storage_path: row.storage_path,
        email_idempotency_key: row.email_idempotency_key,
        email_attempt_token: row.email_attempt_token,
        email_attempted_at: row.email_attempted_at,
      },
    };
  }

  async markEmailSent(
    reportId: string,
    attemptToken: string,
    messageId: string | null,
    now: Date,
  ): Promise<boolean> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .update({
        status: "sent",
        email_status: "sent",
        sent_at: now.toISOString(),
        brevo_message_id: messageId,
        email_attempt_token: null,
        email_error_code: null,
        updated_at: now.toISOString(),
      })
      .eq("id", reportId)
      .eq("status", "generated")
      .eq("email_status", "sending")
      .eq("email_attempt_token", attemptToken)
      .select("id")
      .maybeSingle();
    if (error) throw new ReportStoreError("email_finalize_failed");
    return data !== null;
  }

  async markEmailFailed(
    reportId: string,
    attemptToken: string,
    errorCode: string,
    now: Date,
  ): Promise<boolean> {
    return await this.finishEmailAttempt(
      reportId,
      attemptToken,
      "failed",
      errorCode,
      now,
    );
  }

  async markEmailUnknown(
    reportId: string,
    attemptToken: string,
    now: Date,
  ): Promise<boolean> {
    return await this.finishEmailAttempt(
      reportId,
      attemptToken,
      "send_unknown",
      "delivery_unknown",
      now,
    );
  }

  private async finishEmailAttempt(
    reportId: string,
    attemptToken: string,
    emailStatus: "failed" | "send_unknown",
    errorCode: string,
    now: Date,
  ): Promise<boolean> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .update({
        email_status: emailStatus,
        email_error_code: errorCode,
        email_attempt_token: null,
        updated_at: now.toISOString(),
      })
      .eq("id", reportId)
      .eq("status", "generated")
      .eq("email_status", "sending")
      .eq("email_attempt_token", attemptToken)
      .select("id")
      .maybeSingle();
    if (error) throw new ReportStoreError("email_state_update_failed");
    return data !== null;
  }

  async ensureReport(
    teacher: TeacherRecord,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .insert({
        teacher_id: teacher.id,
        report_year: year,
        report_month: month,
        recipient_email: teacher.email,
        status: "pending",
      })
      .select(REPORT_COLUMNS)
      .maybeSingle();
    if (!error && data) return data as MonthlyReportRecord;
    if (error?.code === "23505") {
      const existing = await this.getReport(teacher.id, year, month);
      if (existing) return existing;
    }
    throw new ReportStoreError("report_create_failed");
  }

  async tryClaim(
    reportId: string,
    now: Date,
    staleBefore: Date,
  ): Promise<MonthlyReportRecord | null> {
    const patch = {
      status: "processing",
      error_code: null,
      updated_at: now.toISOString(),
    };
    const available = await this.admin
      .from("monthly_reports")
      .update(patch)
      .eq("id", reportId)
      .in("status", ["pending", "failed"])
      .select(REPORT_COLUMNS)
      .maybeSingle();
    if (available.error) throw new ReportStoreError("report_claim_failed");
    if (available.data) return available.data as MonthlyReportRecord;

    const stale = await this.admin
      .from("monthly_reports")
      .update(patch)
      .eq("id", reportId)
      .eq("status", "processing")
      .lt("updated_at", staleBefore.toISOString())
      .select(REPORT_COLUMNS)
      .maybeSingle();
    if (stale.error) throw new ReportStoreError("report_claim_failed");
    return stale.data as MonthlyReportRecord | null;
  }

  async markGenerated(
    reportId: string,
    storagePath: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .update({
        status: "generated",
        storage_path: storagePath,
        generated_at: now.toISOString(),
        error_code: null,
        updated_at: now.toISOString(),
      })
      .eq("id", reportId)
      .eq("status", "processing")
      .eq("updated_at", claimUpdatedAt)
      .select("id")
      .maybeSingle();
    if (error || !data) throw new ReportStoreError("report_finalize_failed");
  }

  async markFailed(
    reportId: string,
    code: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void> {
    const { data, error } = await this.admin
      .from("monthly_reports")
      .update({
        status: "failed",
        error_code: code,
        updated_at: now.toISOString(),
      })
      .eq("id", reportId)
      .eq("status", "processing")
      .eq("updated_at", claimUpdatedAt)
      .select("id")
      .maybeSingle();
    if (error) throw new ReportStoreError("report_failure_update_failed");
    if (!data) throw new ReportStoreError("report_claim_lost");
  }
}

export function assertStudentPage(
  rows: StudentRecord[],
  previousCount: number,
): void {
  if (previousCount + rows.length > REPORT_LIMITS.maxStudents) {
    throw new ReportStoreError("report_too_large");
  }
  for (const student of rows) {
    if (
      codePointLength(student.name) > REPORT_LIMITS.maxStudentNameCodePoints
    ) {
      throw new ReportStoreError("report_too_large");
    }
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

export function validateEmotionRows(
  rows: EmotionEventRecord[],
  previousBytes: number,
): number {
  if (rows.length > REPORT_LIMITS.maxEventsPerKindAndPeriod) {
    throw new ReportStoreError("report_too_large");
  }
  let bytes = 0;
  for (const event of rows) {
    if (
      codePointLength(event.emotion_name) >
        REPORT_LIMITS.maxEmotionNameCodePoints ||
      (event.explanation !== null &&
        codePointLength(event.explanation) >
          REPORT_LIMITS.maxExplanationCodePoints)
    ) throw new ReportStoreError("report_too_large");
    bytes += serializedBytes(event);
    if (previousBytes + bytes > REPORT_LIMITS.maxInputBytesPerKindAndPeriod) {
      throw new ReportStoreError("report_too_large");
    }
  }
  return bytes;
}

export function validateGameRows(
  rows: GameEventRecord[],
  previousBytes: number,
): number {
  if (rows.length > REPORT_LIMITS.maxEventsPerKindAndPeriod) {
    throw new ReportStoreError("report_too_large");
  }
  let bytes = 0;
  for (const event of rows) {
    if (
      codePointLength(event.game_name) > REPORT_LIMITS.maxGameNameCodePoints
    ) {
      throw new ReportStoreError("report_too_large");
    }
    bytes += serializedBytes(event);
    if (previousBytes + bytes > REPORT_LIMITS.maxInputBytesPerKindAndPeriod) {
      throw new ReportStoreError("report_too_large");
    }
  }
  return bytes;
}

function serializedBytes(value: unknown): number {
  return new TextEncoder().encode(JSON.stringify(value)).byteLength;
}

function codePointLength(value: string): number {
  let count = 0;
  for (const _character of value) count++;
  return count;
}
