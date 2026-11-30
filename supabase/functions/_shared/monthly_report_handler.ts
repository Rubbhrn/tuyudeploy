import {
  buildMonthlyReportData,
  hasCurrentActivity,
  type MonthlyReportData,
  type TeacherRecord,
} from "./monthly_report_domain.ts";
import {
  type MonthlyReportRecord,
  type MonthlyReportSnapshot,
  REPORT_LIMITS,
  ReportStoreError,
} from "./monthly_report_store.ts";

export const REPORT_BUCKET = "tuyu-monthly-reports";
const MAX_REQUEST_BYTES = 1024;
const CLAIM_STALE_AFTER_MS = 5 * 60 * 1000;
const SIGNED_URL_SECONDS = 5 * 60;
const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

export interface ReportStore {
  findActiveTeacher(authUserId: string): Promise<TeacherRecord | null>;
  captureReportSnapshot(
    teacherId: string,
    authUserId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportSnapshot>;
  getReport(
    teacherId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord | null>;
  getReportById(reportId: string): Promise<MonthlyReportRecord | null>;
  ensureReport(
    teacher: TeacherRecord,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord>;
  tryClaim(
    reportId: string,
    now: Date,
    staleBefore: Date,
  ): Promise<MonthlyReportRecord | null>;
  markGenerated(
    reportId: string,
    storagePath: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void>;
  markFailed(
    reportId: string,
    code: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void>;
}

export interface ReportObjectStorage {
  upload(path: string, bytes: Uint8Array): Promise<void>;
  remove(path: string): Promise<void>;
  sign(path: string, expiresInSeconds: number): Promise<string>;
}

export interface ReportAuthUser {
  id: string;
  isAnonymous: boolean;
}

export interface MonthlyReportHandlerDependencies {
  authenticate(token: string): Promise<ReportAuthUser | null>;
  store: ReportStore;
  storage: ReportObjectStorage;
  renderPdf(report: MonthlyReportData): Promise<Uint8Array>;
  now(): Date;
}

export function createMonthlyReportHandler(
  dependencies: MonthlyReportHandlerDependencies,
): (request: Request) => Promise<Response> {
  return async (request) => {
    if (request.method === "OPTIONS") {
      return new Response("ok", { headers: CORS_HEADERS });
    }
    if (request.method !== "POST") {
      return jsonResponse(405, { error: "method_not_allowed" });
    }

    const token = request.headers.get("Authorization")?.match(
      /^Bearer\s+(.+)$/i,
    )?.[1];
    if (!token) return jsonResponse(401, { error: "unauthorized" });

    let user: ReportAuthUser | null;
    try {
      user = await dependencies.authenticate(token);
    } catch {
      return jsonResponse(401, { error: "unauthorized" });
    }
    if (!user || user.isAnonymous) {
      return jsonResponse(401, { error: "unauthorized" });
    }

    const requestNow = dependencies.now();
    const period = await parsePeriod(request, requestNow);
    if (!period) return jsonResponse(400, { error: "invalid_period" });

    try {
      const teacher = await dependencies.store.findActiveTeacher(user.id);
      if (!teacher) return jsonResponse(403, { error: "forbidden" });
      if ([...teacher.name].length > REPORT_LIMITS.maxTeacherNameCodePoints) {
        return jsonResponse(413, {
          error: "report_too_large",
          message: "Los datos superan los límites admitidos para este informe.",
        });
      }

      let reportRow = await dependencies.store.getReport(
        teacher.id,
        period.year,
        period.month,
      );
      if (
        reportRow &&
        (reportRow.status === "generated" || reportRow.status === "sent")
      ) {
        return await respondWithExistingReport(dependencies.storage, reportRow);
      }

      const now = requestNow;
      const staleBefore = new Date(now.getTime() - CLAIM_STALE_AFTER_MS);
      if (
        reportRow?.status === "processing" &&
        new Date(reportRow.updated_at).getTime() >= staleBefore.getTime()
      ) {
        return jsonResponse(202, { status: "processing" }, {
          "Retry-After": "30",
        });
      }

      let reportData: MonthlyReportData;
      try {
        const snapshot = await dependencies.store.captureReportSnapshot(
          teacher.id,
          user.id,
          period.year,
          period.month,
        );
        reportData = monthlyReportFromSnapshot(
          { ...teacher, name: snapshot.teacher.name },
          snapshot,
          period.year,
          period.month,
          now,
        );
        const inputSize =
          new TextEncoder().encode(JSON.stringify(reportData)).byteLength;
        if (inputSize > REPORT_LIMITS.maxInputBytesPerReport) {
          throw new ReportStoreError("report_too_large");
        }
      } catch (error) {
        if (
          error instanceof ReportStoreError &&
          error.code === "report_too_large" &&
          reportRow?.status === "processing" &&
          new Date(reportRow.updated_at).getTime() < staleBefore.getTime()
        ) {
          await safeMarkFailed(
            dependencies.store,
            reportRow,
            "report_too_large",
            dependencies.now(),
          );
        }
        throw error;
      }
      if (!hasCurrentActivity(reportData)) {
        return jsonResponse(200, { generated: false, reason: "no_activity" });
      }

      reportRow ??= await dependencies.store.ensureReport(
        teacher,
        period.year,
        period.month,
      );
      if (reportRow.status === "generated" || reportRow.status === "sent") {
        return await respondWithExistingReport(dependencies.storage, reportRow);
      }

      const claimed = await dependencies.store.tryClaim(
        reportRow.id,
        now,
        staleBefore,
      );
      if (!claimed) {
        const latest = await dependencies.store.getReport(
          teacher.id,
          period.year,
          period.month,
        );
        if (latest?.status === "generated" || latest?.status === "sent") {
          return await respondWithExistingReport(dependencies.storage, latest);
        }
        if (latest?.status === "processing") {
          return jsonResponse(202, { status: "processing" }, {
            "Retry-After": "30",
          });
        }
        return jsonResponse(503, { error: "report_unavailable" });
      }

      const storagePath = reportStoragePath(
        teacher.id,
        period.year,
        period.month,
        claimed.id,
        crypto.randomUUID(),
      );
      let pdfBytes: Uint8Array;
      try {
        pdfBytes = await dependencies.renderPdf(reportData);
        if (pdfBytes.byteLength > REPORT_LIMITS.maxPdfBytes) {
          await safeMarkFailed(
            dependencies.store,
            claimed,
            "report_too_large",
            dependencies.now(),
          );
          return jsonResponse(413, {
            error: "report_too_large",
            message: "El informe supera el tamaño máximo permitido.",
          });
        }
      } catch {
        await safeMarkFailed(
          dependencies.store,
          claimed,
          "pdf_generation_failed",
          dependencies.now(),
        );
        return jsonResponse(503, { error: "report_generation_failed" });
      }

      try {
        await dependencies.storage.upload(storagePath, pdfBytes);
      } catch {
        await recoverFailedAttempt(dependencies, claimed, storagePath);
        return jsonResponse(503, { error: "report_generation_failed" });
      }

      try {
        await dependencies.store.markGenerated(
          claimed.id,
          storagePath,
          claimed.updated_at,
          dependencies.now(),
        );
      } catch {
        const latest = await safelyGetReport(dependencies.store, claimed.id);
        if (
          latest &&
          (latest.status === "generated" || latest.status === "sent") &&
          latest.storage_path === storagePath
        ) {
          return await respondWithExistingReport(dependencies.storage, latest);
        }
        if (latest && latest.storage_path !== storagePath) {
          await cleanupObject(dependencies.storage, storagePath);
        }
        if (stillOwnClaim(latest, claimed)) {
          await safeMarkFailed(
            dependencies.store,
            claimed,
            "report_finalize_failed",
            dependencies.now(),
          );
        } else {
          console.error(
            "generate-monthly-report: finalization recovery deferred",
          );
        }
        return jsonResponse(503, { error: "report_generation_failed" });
      }
      const signedUrl = await dependencies.storage.sign(
        storagePath,
        SIGNED_URL_SECONDS,
      );
      return jsonResponse(200, {
        generated: true,
        reportId: claimed.id,
        year: period.year,
        month: period.month,
        downloadUrl: signedUrl,
        expiresInSeconds: SIGNED_URL_SECONDS,
      });
    } catch (error) {
      if (
        error instanceof ReportStoreError &&
        error.code === "teacher_unavailable"
      ) return jsonResponse(403, { error: "forbidden" });
      if (
        error instanceof ReportStoreError && error.code === "report_too_large"
      ) {
        return jsonResponse(413, {
          error: "report_too_large",
          message: "Los datos superan los límites admitidos para este informe.",
        });
      }
      // Do not log teacher names, event content, authorization headers, or report data.
      console.error("generate-monthly-report: request failed");
      return jsonResponse(503, { error: "report_generation_failed" });
    }
  };
}

async function safelyGetReport(
  store: ReportStore,
  reportId: string,
): Promise<MonthlyReportRecord | null> {
  try {
    return await store.getReportById(reportId);
  } catch {
    return null;
  }
}

function stillOwnClaim(
  report: MonthlyReportRecord | null,
  claimed: MonthlyReportRecord,
): boolean {
  return report?.status === "processing" &&
    report.updated_at === claimed.updated_at;
}

async function cleanupObject(
  storage: ReportObjectStorage,
  path: string,
): Promise<void> {
  try {
    await storage.remove(path);
  } catch {
    console.error("generate-monthly-report: storage cleanup failed");
  }
}

async function safeMarkFailed(
  store: ReportStore,
  claimed: MonthlyReportRecord,
  code: string,
  now: Date,
): Promise<void> {
  try {
    await store.markFailed(claimed.id, code, claimed.updated_at, now);
  } catch {
    console.error("generate-monthly-report: failed-state update deferred");
  }
}

async function recoverFailedAttempt(
  dependencies: MonthlyReportHandlerDependencies,
  claimed: MonthlyReportRecord,
  path: string,
): Promise<void> {
  const latest = await safelyGetReport(dependencies.store, claimed.id);
  // Each attempt owns a unique key; deleting it cannot affect another PDF.
  await cleanupObject(dependencies.storage, path);
  if (!stillOwnClaim(latest, claimed)) {
    console.error("generate-monthly-report: upload recovery deferred");
    return;
  }
  await safeMarkFailed(
    dependencies.store,
    claimed,
    "pdf_or_storage_failed",
    dependencies.now(),
  );
}

function monthlyReportFromSnapshot(
  teacher: TeacherRecord,
  snapshot: MonthlyReportSnapshot,
  year: number,
  month: number,
  generatedAt: Date,
): MonthlyReportData {
  return buildMonthlyReportData({
    teacher,
    students: snapshot.students,
    currentEmotions: snapshot.current_emotions,
    currentGames: snapshot.current_games,
    previousEmotions: snapshot.previous_emotions,
    previousGames: snapshot.previous_games,
    year,
    month,
    generatedAt,
  });
}

async function respondWithExistingReport(
  storage: ReportObjectStorage,
  report: MonthlyReportRecord,
): Promise<Response> {
  if (!report.storage_path) {
    return jsonResponse(503, { error: "report_unavailable" });
  }
  try {
    const downloadUrl = await storage.sign(
      report.storage_path,
      SIGNED_URL_SECONDS,
    );
    return jsonResponse(200, {
      generated: true,
      existing: true,
      reportId: report.id,
      year: report.report_year,
      month: report.report_month,
      downloadUrl,
      expiresInSeconds: SIGNED_URL_SECONDS,
    });
  } catch {
    return jsonResponse(503, { error: "report_unavailable" });
  }
}

function reportStoragePath(
  teacherId: string,
  year: number,
  month: number,
  reportId: string,
  attemptId: string,
): string {
  return `${teacherId}/${year}/${
    String(month).padStart(2, "0")
  }/${reportId}/${attemptId}.pdf`;
}

async function parsePeriod(
  request: Request,
  now: Date,
): Promise<{ year: number; month: number } | null> {
  if (
    request.headers.get("Content-Type")?.split(";")[0].trim().toLowerCase() !==
      "application/json"
  ) {
    return null;
  }
  const contentLength = request.headers.get("Content-Length");
  if (
    contentLength &&
    (!/^\d+$/.test(contentLength) || Number(contentLength) > MAX_REQUEST_BYTES)
  ) {
    return null;
  }
  try {
    const reader = request.body?.getReader();
    if (!reader) return null;
    const chunks: Uint8Array[] = [];
    let size = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > MAX_REQUEST_BYTES) {
        await reader.cancel();
        return null;
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(size);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.byteLength;
    }
    const body = new TextDecoder("utf-8", { fatal: true }).decode(bytes);
    const value: unknown = JSON.parse(body);
    if (
      !isRecord(value) || Object.keys(value).sort().join(",") !== "month,year"
    ) return null;
    if (!Number.isInteger(value.year) || !Number.isInteger(value.month)) {
      return null;
    }
    const year = value.year as number;
    const month = value.month as number;
    if (year < 2000 || year > 9999 || month < 1 || month > 12) return null;
    const currentParts = Object.fromEntries(
      new Intl.DateTimeFormat("en-US", {
        timeZone: "Europe/Madrid",
        year: "numeric",
        month: "numeric",
      }).formatToParts(now).map((part) => [part.type, part.value]),
    );
    const currentYear = Number(currentParts.year);
    const currentMonth = Number(currentParts.month);
    if (year > currentYear || (year === currentYear && month > currentMonth)) {
      return null;
    }
    return { year, month };
  } catch {
    return null;
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function jsonResponse(
  status: number,
  body: unknown,
  extraHeaders: HeadersInit = {},
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...CORS_HEADERS,
      ...Object.fromEntries(new Headers(extraHeaders).entries()),
    },
  });
}
