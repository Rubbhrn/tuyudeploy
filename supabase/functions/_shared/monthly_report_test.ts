import {
  assert,
  assertEquals,
  assertMatch,
} from "https://deno.land/std@0.224.0/assert/mod.ts";
import {
  buildMonthlyReportData,
  comparableCategories,
  describeGameResult,
  type EmotionEventRecord,
  type GameEventRecord,
  hasCurrentActivity,
  type MonthlyReportData,
  monthRange,
  previousMonth,
  type StudentRecord,
  type TeacherRecord,
} from "./monthly_report_domain.ts";
import {
  createMonthlyReportHandler,
  REPORT_BUCKET,
  type ReportAuthUser,
  type ReportObjectStorage,
  type ReportStore,
} from "./monthly_report_handler.ts";
import { renderMonthlyReportPdf } from "./monthly_report_pdf.ts";
import {
  assertStudentPage,
  type MonthlyReportRecord,
  type MonthlyReportSnapshot,
  MonthlyReportStore,
  REPORT_LIMITS,
  ReportStoreError,
  validateEmotionRows,
  validateGameRows,
} from "./monthly_report_store.ts";

const TEACHER_A: TeacherRecord = {
  id: "teacher-a",
  name: "Docente de pruebas",
  email: "teacher-a@example.test",
};
const TEACHER_B: TeacherRecord = {
  id: "teacher-b",
  name: "Otro docente",
  email: "teacher-b@example.test",
};
const STUDENTS: StudentRecord[] = [
  { id: "student-a1", name: "Alex", school_stage: "lower" },
  { id: "student-a2", name: "Sam", school_stage: "upper" },
  { id: "student-b1", name: "Casey", school_stage: "lower" },
];
const EMOTIONS: EmotionEventRecord[] = [
  {
    id: "emotion-1",
    student_id: "student-a1",
    emotion_name: "Alegría",
    recorded_at: "2026-10-03T10:00:00.000Z",
    explanation:
      "¿Cómo te has sentido hoy? Me sentí alegre 😀 y con corazón ❤️.",
  },
  {
    id: "emotion-2",
    student_id: "student-a1",
    emotion_name: "Alegría",
    recorded_at: "2026-10-04T10:00:00.000Z",
    explanation: null,
  },
  {
    id: "emotion-3",
    student_id: "student-a1",
    emotion_name: "Calma",
    recorded_at: "2026-09-03T10:00:00.000Z",
    explanation: "Día tranquilo.",
  },
];
const GAMES: GameEventRecord[] = [
  {
    id: "game-1",
    student_id: "student-a1",
    game_name: "Tren de las emociones",
    completed_at: "2026-10-05T10:00:00.000Z",
    score: null,
    result_data: { kind: "correct_answers", correct: 4, total: 5 },
  },
  {
    id: "game-2",
    student_id: "student-a1",
    game_name: "Tres en raya",
    completed_at: "2026-10-06T10:00:00.000Z",
    score: null,
    result_data: { kind: "outcome", value: "draw" },
  },
  {
    id: "game-old",
    student_id: "student-a1",
    game_name: "Juego antiguo",
    completed_at: "2026-10-07T10:00:00.000Z",
    score: null,
    result_data: null,
  },
];

Deno.test("RPC snapshot accepts SQL response shape with teacher object and collections", async () => {
  const response = {
    teacher: { id: TEACHER_A.id, name: TEACHER_A.name },
    students: [STUDENTS[0]],
    current_emotions: [EMOTIONS[0]],
    current_games: [GAMES[0]],
    previous_emotions: [],
    previous_games: [],
  };
  const store = new MonthlyReportStore({
    rpc: async () => ({ data: response, error: null }),
  } as never);

  const snapshot = await store.captureReportSnapshot(
    TEACHER_A.id,
    "teacher-auth-a",
    2026,
    10,
  );
  assertEquals(snapshot, response);
});

Deno.test("RPC snapshot rejects invalid teacher values", async () => {
  const invalidTeachers: unknown[] = [
    null,
    [],
    { id: 42, name: "Docente" },
    { id: TEACHER_A.id },
  ];

  for (const teacher of invalidTeachers) {
    const response = {
      teacher,
      students: [],
      current_emotions: [],
      current_games: [],
      previous_emotions: [],
      previous_games: [],
    };
    const store = new MonthlyReportStore({
      rpc: async () => ({ data: response, error: null }),
    } as never);

    try {
      await store.captureReportSnapshot(
        TEACHER_A.id,
        "teacher-auth-a",
        2026,
        10,
      );
      throw new Error("expected invalid teacher to be rejected");
    } catch (error) {
      assert(error instanceof ReportStoreError);
      assertEquals(error.code, "report_snapshot_failed");
    }
  }
});

Deno.test("monthly report aggregates several students and excludes other-teacher data", () => {
  const report = buildMonthlyReportData({
    teacher: TEACHER_A,
    students: STUDENTS.filter((student) => student.id.startsWith("student-a")),
    currentEmotions: EMOTIONS.filter((event) =>
      event.recorded_at.startsWith("2026-10")
    ),
    currentGames: GAMES,
    previousEmotions: EMOTIONS.filter((event) =>
      event.recorded_at.startsWith("2026-09")
    ),
    previousGames: [],
    year: 2026,
    month: 10,
    generatedAt: new Date("2026-11-20T12:00:00.000Z"),
  });

  assertEquals(report.students.length, 2);
  assertEquals(report.students[0].student.id, "student-a1");
  assertEquals(report.students[0].student.school_stage, "lower");
  assertEquals(report.students[1].student.id, "student-a2");
  assertEquals(report.students[1].student.school_stage, "upper");
  assertEquals(report.students[0].emotionDistribution, [{
    emotion: "Alegría",
    count: 2,
  }]);
  assertEquals(report.students[1].emotionEvents.length, 0);
  assertEquals(report.students[1].gameEvents.length, 0);
  assertEquals(describeGameResult(GAMES[0]), "4 de 5 aciertos");
  assertEquals(describeGameResult(GAMES[1]), "Empate");
  assertEquals(describeGameResult(GAMES[2]), "Sin resultado registrado");
  assertEquals(
    describeGameResult({
      ...GAMES[1],
      result_data: { kind: "outcome", value: "win" },
    }),
    "Victoria",
  );
  assertEquals(
    describeGameResult({
      ...GAMES[1],
      result_data: { kind: "outcome", value: "loss" },
    }),
    "Derrota",
  );
  assertEquals(report.students[0].previousEmotionEvents.length, 1);
  assertEquals(hasCurrentActivity(report), true);
});

Deno.test("month boundaries handle January 2000 without requesting an invalid prior year", () => {
  assertEquals(monthRange(2000, 1), {
    from: "1999-12-31T23:00:00.000Z",
    to: "2000-01-31T23:00:00.000Z",
  });
  assertEquals(previousMonth(2000, 1), null);
  assertEquals(previousMonth(2026, 1), { year: 2025, month: 12 });
});

Deno.test("Madrid month bounds account for DST and are half-open", () => {
  const range = monthRange(2026, 10);
  assertEquals(range, {
    from: "2026-09-30T22:00:00.000Z",
    to: "2026-10-31T23:00:00.000Z",
  });
  const instants = [
    "2026-09-30T21:59:59.999Z",
    "2026-09-30T22:00:00.000Z",
    "2026-10-31T22:59:59.999Z",
    "2026-10-31T23:00:00.000Z",
  ];
  assertEquals(
    instants.filter((value) => value >= range.from && value < range.to),
    [instants[1], instants[2]],
  );
});

Deno.test("handler requests one bounded snapshot for the authorized teacher and month", async () => {
  const setup = createHarness();
  const response = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(response.status, 200);
  assertEquals(setup.store.snapshotCalls, 1);
  assertEquals(setup.store.lastSnapshotRequest, {
    teacherId: TEACHER_A.id,
    authUserId: "teacher-auth-a",
    year: 2026,
    month: 10,
  });
  assertEquals(setup.store.lastStudentIds, ["student-a1", "student-a2"]);
});

Deno.test("data limits reject overlong names, explanations, and event pages", () => {
  assertStudentPage([STUDENTS[0]], 0);
  try {
    assertStudentPage([{
      ...STUDENTS[0],
      name: "x".repeat(REPORT_LIMITS.maxStudentNameCodePoints + 1),
    }], 0);
    throw new Error("expected student limit");
  } catch (error) {
    assert(error instanceof ReportStoreError);
  }
  try {
    assertStudentPage(
      Array.from({ length: REPORT_LIMITS.maxStudents + 1 }, (_, index) => ({
        ...STUDENTS[0],
        id: `student-limit-${index}`,
      })),
      0,
    );
    throw new Error("expected student-count limit");
  } catch (error) {
    assert(error instanceof ReportStoreError);
  }
  try {
    validateEmotionRows([{
      ...EMOTIONS[0],
      explanation: "x".repeat(REPORT_LIMITS.maxExplanationCodePoints + 1),
    }], 0);
    throw new Error("expected explanation limit");
  } catch (error) {
    assert(error instanceof ReportStoreError);
  }
  try {
    validateEmotionRows(
      Array.from(
        { length: REPORT_LIMITS.maxEventsPerKindAndPeriod + 1 },
        (_, index) => ({
          ...EMOTIONS[0],
          id: `limit-${index}`,
          explanation: null,
        }),
      ),
      0,
    );
    throw new Error("expected event-count limit");
  } catch (error) {
    assert(error instanceof ReportStoreError);
  }
});

Deno.test("per-kind input byte limits accumulate across student batches", () => {
  const emotionBatch = Array.from({ length: 200 }, (_, index) => ({
    ...EMOTIONS[0],
    id: `bytes-${index}`,
    explanation: "x".repeat(1000),
  }));
  const firstBytes = validateEmotionRows(emotionBatch, 0);
  assert(firstBytes < REPORT_LIMITS.maxInputBytesPerKindAndPeriod);
  try {
    validateEmotionRows(emotionBatch.slice(0, 100), firstBytes);
    throw new Error("expected accumulated emotion-byte limit");
  } catch (error) {
    assert(error instanceof ReportStoreError);
  }
  const gameBatch = Array.from({ length: 100 }, (_, index) => ({
    ...GAMES[0],
    id: `game-bytes-${index}`,
  }));
  assert(validateGameRows(gameBatch, 0) > 0);
});

Deno.test("comparison is reported only for categories with records in both months", () => {
  const report = buildMonthlyReportData({
    teacher: TEACHER_A,
    students: [STUDENTS[0]],
    currentEmotions: EMOTIONS.slice(0, 1),
    currentGames: GAMES.slice(0, 1),
    previousEmotions: EMOTIONS.slice(2),
    previousGames: [],
    year: 2026,
    month: 10,
  });
  assertEquals(comparableCategories(report.students[0]), {
    emotions: true,
    games: false,
  });

  const noPrior = buildMonthlyReportData({
    teacher: TEACHER_A,
    students: [STUDENTS[0]],
    currentEmotions: EMOTIONS.slice(0, 1),
    currentGames: GAMES.slice(0, 1),
    previousEmotions: [],
    previousGames: [],
    year: 2026,
    month: 10,
  });
  assertEquals(comparableCategories(noPrior.students[0]), {
    emotions: false,
    games: false,
  });
});

Deno.test("PDF embeds Unicode and preserves Spanish, emoji, and long text", {
  permissions: { read: ["./supabase/functions/generate-monthly-report/fonts"] },
}, async () => {
  const report = buildMonthlyReportData({
    teacher: { ...TEACHER_A },
    students: STUDENTS.slice(0, 2).map((student) => ({ ...student })),
    currentEmotions: EMOTIONS.slice(0, 2).map((event) => ({ ...event })),
    currentGames: GAMES.map((event) => ({ ...event })),
    previousEmotions: EMOTIONS.slice(2).map((event) => ({ ...event })),
    previousGames: [],
    year: 2026,
    month: 10,
  });
  report.students[0].emotionEvents[0].explanation = `${
    "¿Cómo te has sentido hoy? Vergüenza, Alegría y Tristeza 😀 😢 ❤️ 🥰. "
      .repeat(90)
  }`;
  report.students[0].gameEvents = Array.from({ length: 55 }, (_, index) => ({
    ...GAMES[0],
    id: `table-${index}`,
    game_name: `Juego largo ${index}`,
  }));
  const longLabel = "Wá😀".repeat(40);
  report.teacher.name = longLabel;
  report.students[0].student.name = longLabel;
  report.students[0].emotionDistribution = [{ emotion: longLabel, count: 1 }];
  report.students[0].gameEvents[0].game_name = longLabel;
  const bytes = await renderMonthlyReportPdf(report);
  assertMatch(new TextDecoder().decode(bytes.slice(0, 5)), /^%PDF-/);
  assert(bytes.length > 1000);
  const pdfjs = await import("npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs");
  const parsed = await pdfjs.getDocument({
    data: bytes,
    disableFontFace: true,
    isEvalSupported: false,
  }).promise;
  assert(parsed.numPages > 2);
  let extracted = "";
  for (let pageNumber = 1; pageNumber <= parsed.numPages; pageNumber++) {
    const page = await parsed.getPage(pageNumber);
    const content = await page.getTextContent();
    for (const item of content.items) {
      if (!("str" in item)) continue;
      extracted += `${item.str} `;
      assert(
        item.transform[4] + item.width <= 575,
        "PDF text exceeds page width",
      );
      assert(
        item.transform[5] >= 15 && item.transform[5] + item.height <= 827,
        "PDF text exceeds page height",
      );
    }
  }
  assert(extracted.includes("Alegría"));
  assert(extracted.includes("Vergüenza"));
  assert(extracted.includes("¿Cómo te has sentido hoy?"));
  assert(extracted.includes("😀"));
  assert(extracted.includes("[U+1F970]"));
  assert((extracted.match(/Fecha/g) ?? []).length >= 2);
  assert(extracted.includes("Wá"));
});

Deno.test("oversized input recovers only a stale processing report", async () => {
  const oversized = Array.from({ length: 500 }, (_, index) => ({
    ...EMOTIONS[0],
    id: `large-stale-${index}`,
    explanation: "x".repeat(1000),
  }));
  const now = () => new Date("2026-11-20T12:00:00.000Z");

  const absent = createHarness({ currentEmotions: oversized, clock: now });
  assertEquals(
    (await absent.handler(postRequest("teacher-a-token"))).status,
    413,
  );
  assertEquals(absent.store.rows.size, 0);

  const failed = createHarness({
    currentEmotions: oversized,
    existingReport: "failed",
    clock: now,
  });
  assertEquals(
    (await failed.handler(postRequest("teacher-a-token"))).status,
    413,
  );
  assertEquals([...failed.store.rows.values()][0].status, "failed");

  const fresh = createHarness({
    currentEmotions: oversized,
    existingReport: "fresh_processing",
    clock: now,
  });
  assertEquals(
    (await fresh.handler(postRequest("teacher-a-token"))).status,
    202,
  );
  assertEquals([...fresh.store.rows.values()][0].status, "processing");

  const stale = createHarness({
    currentEmotions: oversized,
    existingReport: "stale_processing",
    clock: now,
  });
  assertEquals(
    (await stale.handler(postRequest("teacher-a-token"))).status,
    413,
  );
  assertEquals([...stale.store.rows.values()][0].status, "failed");
  assertEquals(stale.storage.uploadCalls, 0);
});

Deno.test("oversized input is rejected before a report row is created", async () => {
  const oversized = Array.from({ length: 2100 }, (_, index) => ({
    ...EMOTIONS[0],
    id: `large-${index}`,
    explanation: "x".repeat(2000),
  }));
  const setup = createHarness({ currentEmotions: oversized });
  const response = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(response.status, 413);
  assertEquals(setup.store.rows.size, 0);
  assertEquals(setup.storage.uploadCalls, 0);
});

Deno.test("PDF over the configured maximum is rejected and its claim is failed", async () => {
  const setup = createHarness({ oversizedPdf: true });
  const response = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(response.status, 413);
  assertEquals(setup.storage.uploadCalls, 0);
  assertEquals([...setup.store.rows.values()][0].status, "failed");
});

Deno.test("missing, invalid, and anonymous tokens are rejected before report access", async () => {
  const setup = createHarness();
  const missing = await setup.handler(postRequest(null));
  const invalid = await setup.handler(postRequest("invalid"));
  const anonymous = await setup.handler(postRequest("anonymous"));
  assertEquals([missing.status, invalid.status, anonymous.status], [
    401,
    401,
    401,
  ]);
  assertEquals(setup.store.teacherLookups, 0);
  assertEquals(setup.storage.signCalls, 0);
});

Deno.test("active teacher gets one report covering own students and a short-lived private link", async () => {
  const setup = createHarness();
  const response = await setup.handler(postRequest("teacher-a-token"));
  const body = await response.json();
  assertEquals(response.status, 200);
  assertEquals(body.generated, true);
  assertEquals(setup.store.rows.size, 1);
  assertEquals(setup.store.lastStudentIds, ["student-a1", "student-a2"]);
  assertEquals(setup.storage.uploadCalls, 1);
  assertEquals(setup.storage.bucket, REPORT_BUCKET);
  assertEquals(setup.storage.lastExpiry, 300);
  assertEquals(
    setup.renderedReports[0].students[0].previousEmotionEvents.length,
    1,
  );
  assertEquals(
    setup.renderedReports[0].students[0].previousGameEvents.length,
    0,
  );
  assertMatch(body.downloadUrl, /^https:\/\/private\.signed\.example\//);
});

Deno.test("no activity creates neither a report row nor a PDF", async () => {
  const setup = createHarness({ currentEmotions: [], currentGames: [] });
  const response = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    generated: false,
    reason: "no_activity",
  });
  assertEquals(setup.store.rows.size, 0);
  assertEquals(setup.storage.uploadCalls, 0);
});

Deno.test("request cannot select another teacher and invalid periods are rejected", async () => {
  const setup = createHarness();
  const otherTeacher = await setup.handler(
    postRequest("teacher-a-token", {
      year: 2026,
      month: 10,
      teacher_id: "teacher-b",
    }),
  );
  const malformed = await setup.handler(
    postRequest("teacher-a-token", { year: 2026, month: 10.5 }),
  );
  assertEquals([otherTeacher.status, malformed.status], [400, 400]);
  assertEquals(setup.store.rows.size, 0);
});

Deno.test("retry returns the existing report and does not duplicate rows or PDF uploads", async () => {
  const setup = createHarness();
  const first = await setup.handler(postRequest("teacher-a-token"));
  const firstBody = await first.json();
  const second = await setup.handler(postRequest("teacher-a-token"));
  const secondBody = await second.json();
  assertEquals(first.status, 200);
  assertEquals(second.status, 200);
  assertEquals(secondBody.existing, true);
  assertEquals(secondBody.reportId, firstBody.reportId);
  assertEquals(setup.store.rows.size, 1);
  assertEquals(setup.storage.uploadCalls, 1);
  assertEquals(setup.storage.signCalls, 2);
});

Deno.test("generation failure marks the row failed and a retry safely completes it", async () => {
  const setup = createHarness();
  setup.storage.failFirstUpload = true;
  const first = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(first.status, 503);
  assertEquals([...setup.store.rows.values()][0].status, "failed");
  const second = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(second.status, 200);
  assertEquals([...setup.store.rows.values()][0].status, "generated");
  assertEquals(setup.store.rows.size, 1);
  assertEquals(setup.storage.uploadCalls, 2);
});

Deno.test("uncertain upload is cleaned up, marked failed, and retry reuses one row", async () => {
  const setup = createHarness();
  setup.storage.writeThenFailFirstUpload = true;
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    503,
  );
  assertEquals(setup.storage.objects.size, 0);
  assertEquals([...setup.store.rows.values()][0].status, "failed");
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    200,
  );
  assertEquals(setup.store.rows.size, 1);
});

Deno.test("cleanup failure leaves the report retryable", async () => {
  const setup = createHarness();
  setup.storage.writeThenFailFirstUpload = true;
  setup.storage.failRemove = true;
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    503,
  );
  assertEquals(setup.storage.objects.size, 1);
  assertEquals([...setup.store.rows.values()][0].status, "failed");
  setup.storage.failRemove = false;
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    200,
  );
  assertEquals(setup.storage.objects.size, 2);
  assertEquals(setup.store.rows.size, 1);
});

Deno.test("finalization failure cleans uploaded object and allows retry", async () => {
  const setup = createHarness();
  setup.store.failNextFinalize = true;
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    503,
  );
  assertEquals(setup.storage.objects.size, 0);
  assertEquals([...setup.store.rows.values()][0].status, "failed");
  assertEquals(
    (await setup.handler(postRequest("teacher-a-token"))).status,
    200,
  );
  assertEquals(setup.store.rows.size, 1);
});

Deno.test("concurrent requests claim and upload only once", async () => {
  const setup = createHarness();
  const responses = await Promise.all([
    setup.handler(postRequest("teacher-a-token")),
    setup.handler(postRequest("teacher-a-token")),
  ]);
  assertEquals(responses.map((response) => response.status).sort(), [200, 202]);
  assertEquals(setup.storage.uploadCalls, 1);
  assertEquals(setup.store.rows.size, 1);
});

Deno.test("late cleanup from a slow attempt cannot remove the winning PDF", async () => {
  let now = new Date("2026-11-20T12:00:00.000Z");
  const setup = createHarness({ clock: () => now });
  setup.storage.delayFirstUpload = true;
  const firstRequest = setup.handler(postRequest("teacher-a-token"));
  await setup.storage.firstUploadStarted;

  now = new Date("2026-11-20T12:06:00.000Z");
  const secondResponse = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(secondResponse.status, 200);
  const row = [...setup.store.rows.values()][0];
  const winningPath = row.storage_path!;
  const winningPdf = setup.storage.objects.get(winningPath);
  assert(winningPdf);

  setup.storage.releaseFirstUpload();
  assertEquals((await firstRequest).status, 503);
  assertEquals(row.storage_path, winningPath);
  assertEquals(setup.storage.objects.get(winningPath), winningPdf);
  assertEquals(setup.storage.objects.size, 1);
});

Deno.test("a teacher with no linked students receives no empty report", async () => {
  const setup = createHarness({ students: [] });
  const response = await setup.handler(postRequest("teacher-a-token"));
  assertEquals(response.status, 200);
  assertEquals((await response.json()).reason, "no_activity");
  assertEquals(setup.store.rows.size, 0);
  assertEquals(setup.storage.uploadCalls, 0);
});

Deno.test("teacher B cannot receive or query teacher A's students", async () => {
  const setup = createHarness();
  const response = await setup.handler(postRequest("teacher-b-token"));
  assertEquals(response.status, 200);
  assertEquals((await response.json()).reason, "no_activity");
  assertEquals(setup.store.lastStudentIds, []);
  assertEquals(setup.store.rows.size, 0);
  assertEquals(setup.storage.signCalls, 0);
});

function postRequest(
  token: string | null,
  body: Record<string, unknown> = { year: 2026, month: 10 },
): Request {
  const headers = new Headers({ "Content-Type": "application/json" });
  if (token) headers.set("Authorization", `Bearer ${token}`);
  return new Request("https://edge.example.test/generate-monthly-report", {
    method: "POST",
    headers,
    body: JSON.stringify(body),
  });
}

function createHarness(options: {
  students?: StudentRecord[];
  currentEmotions?: EmotionEventRecord[];
  currentGames?: GameEventRecord[];
  oversizedPdf?: boolean;
  existingReport?: "failed" | "fresh_processing" | "stale_processing";
  clock?: () => Date;
} = {}) {
  const store = new FakeStore(options);
  const storage = new FakeStorage();
  const renderedReports: MonthlyReportData[] = [];
  let generatedAt = 0;
  const handler = createMonthlyReportHandler({
    authenticate: async (token): Promise<ReportAuthUser | null> => {
      if (token === "invalid") return null;
      if (token === "anonymous") return { id: "anon-user", isAnonymous: true };
      if (token === "teacher-a-token") {
        return { id: "teacher-auth-a", isAnonymous: false };
      }
      if (token === "teacher-b-token") {
        return { id: "teacher-auth-b", isAnonymous: false };
      }
      return null;
    },
    store,
    storage,
    renderPdf: async (report) => {
      renderedReports.push(report);
      if (options.oversizedPdf) {
        return new Uint8Array(REPORT_LIMITS.maxPdfBytes + 1);
      }
      return new Uint8Array([37, 80, 68, 70, 45, 49]);
    },
    now: options.clock ??
      (() => new Date(`2026-11-20T12:00:0${generatedAt++}.000Z`)),
  });
  return { handler, store, storage, renderedReports };
}

class FakeStore implements ReportStore {
  readonly rows = new Map<string, MonthlyReportRecord>();
  teacherLookups = 0;
  failNextFinalize = false;
  lastStudentIds: string[] = [];
  snapshotCalls = 0;
  lastSnapshotRequest:
    | { teacherId: string; authUserId: string; year: number; month: number }
    | null = null;
  private readonly students: StudentRecord[];
  private readonly currentEmotions: EmotionEventRecord[];
  private readonly currentGames: GameEventRecord[];

  constructor(options: {
    students?: StudentRecord[];
    currentEmotions?: EmotionEventRecord[];
    currentGames?: GameEventRecord[];
    existingReport?: "failed" | "fresh_processing" | "stale_processing";
  }) {
    this.students = options.students ?? STUDENTS.slice(0, 2);
    this.currentEmotions = options.currentEmotions ?? EMOTIONS;
    this.currentGames = options.currentGames ?? GAMES;
    if (options.existingReport) {
      const isStale = options.existingReport === "stale_processing";
      const status = options.existingReport === "failed"
        ? "failed"
        : "processing";
      this.rows.set("report-teacher-a-2026-10", {
        id: "report-teacher-a-2026-10",
        teacher_id: TEACHER_A.id,
        report_year: 2026,
        report_month: 10,
        recipient_email: TEACHER_A.email,
        generated_at: null,
        status,
        storage_path: null,
        error_code: null,
        updated_at: isStale
          ? "2026-11-20T11:50:00.000Z"
          : "2026-11-20T11:59:00.000Z",
      });
    }
  }

  async findActiveTeacher(authUserId: string): Promise<TeacherRecord | null> {
    this.teacherLookups++;
    if (authUserId === "teacher-auth-a") return TEACHER_A;
    if (authUserId === "teacher-auth-b") return TEACHER_B;
    return null;
  }

  async captureReportSnapshot(
    teacherId: string,
    authUserId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportSnapshot> {
    this.snapshotCalls++;
    this.lastSnapshotRequest = { teacherId, authUserId, year, month };
    const students = teacherId === TEACHER_A.id ? this.students : [];
    const studentIds = students.map((student) => student.id);
    this.lastStudentIds = studentIds;
    const currentRange = monthRange(year, month);
    const previous = previousMonth(year, month);
    const previousRange = previous
      ? monthRange(previous.year, previous.month)
      : null;
    const belongsTo = (id: string, at: string) =>
      studentIds.includes(id) &&
      at >= (previousRange?.from ?? currentRange.from) && at < currentRange.to;
    const current_emotions = this.currentEmotions.filter((event) =>
      studentIds.includes(event.student_id) &&
      event.recorded_at >= currentRange.from &&
      event.recorded_at < currentRange.to
    );
    const previous_emotions = previousRange
      ? this.currentEmotions.filter((event) =>
        belongsTo(event.student_id, event.recorded_at) &&
        event.recorded_at < currentRange.from
      )
      : [];
    const current_games = this.currentGames.filter((event) =>
      studentIds.includes(event.student_id) &&
      event.completed_at >= currentRange.from &&
      event.completed_at < currentRange.to
    );
    const previous_games = previousRange
      ? this.currentGames.filter((event) =>
        belongsTo(event.student_id, event.completed_at) &&
        event.completed_at < currentRange.from
      )
      : [];
    assertStudentPage(students, 0);
    validateEmotionRows(current_emotions, 0);
    validateEmotionRows(previous_emotions, 0);
    validateGameRows(current_games, 0);
    validateGameRows(previous_games, 0);
    const snapshot: MonthlyReportSnapshot = {
      teacher: {
        id: teacherId,
        name: teacherId === TEACHER_A.id ? TEACHER_A.name : TEACHER_B.name,
      },
      students,
      current_emotions,
      current_games,
      previous_emotions,
      previous_games,
    };
    if (
      new TextEncoder().encode(JSON.stringify(snapshot)).byteLength >
        REPORT_LIMITS.maxInputBytesPerReport
    ) {
      throw new ReportStoreError("report_too_large");
    }
    return snapshot;
  }

  async getReport(
    teacherId: string,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord | null> {
    return [...this.rows.values()].find((row) =>
      row.teacher_id === teacherId && row.report_year === year &&
      row.report_month === month
    ) ?? null;
  }

  async getReportById(reportId: string): Promise<MonthlyReportRecord | null> {
    return this.rows.get(reportId) ?? null;
  }

  async ensureReport(
    teacher: TeacherRecord,
    year: number,
    month: number,
  ): Promise<MonthlyReportRecord> {
    const existing = await this.getReport(teacher.id, year, month);
    if (existing) return existing;
    const row: MonthlyReportRecord = {
      id: `report-${teacher.id}-${year}-${month}`,
      teacher_id: teacher.id,
      report_year: year,
      report_month: month,
      recipient_email: teacher.email,
      generated_at: null,
      status: "pending",
      storage_path: null,
      error_code: null,
      updated_at: "2026-11-20T12:00:00.000Z",
    };
    this.rows.set(row.id, row);
    return row;
  }

  async tryClaim(
    reportId: string,
    now: Date,
    staleBefore: Date,
  ): Promise<MonthlyReportRecord | null> {
    const row = [...this.rows.values()].find((item) => item.id === reportId);
    if (!row) return null;
    const stale = row.status === "processing" &&
      new Date(row.updated_at) < staleBefore;
    if (row.status !== "pending" && row.status !== "failed" && !stale) {
      return null;
    }
    row.status = "processing";
    row.error_code = null;
    row.updated_at = now.toISOString();
    return row;
  }

  async markGenerated(
    reportId: string,
    storagePath: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void> {
    if (this.failNextFinalize) {
      this.failNextFinalize = false;
      throw new ReportStoreError("report_finalize_failed");
    }
    const row = this.getRow(reportId, claimUpdatedAt);
    row.status = "generated";
    row.storage_path = storagePath;
    row.generated_at = now.toISOString();
    row.error_code = null;
    row.updated_at = now.toISOString();
  }

  async markFailed(
    reportId: string,
    code: string,
    claimUpdatedAt: string,
    now: Date,
  ): Promise<void> {
    const row = this.getRow(reportId, claimUpdatedAt);
    row.status = "failed";
    row.error_code = code;
    row.updated_at = now.toISOString();
  }

  private getRow(
    reportId: string,
    claimUpdatedAt: string,
  ): MonthlyReportRecord {
    const row = [...this.rows.values()].find((item) => item.id === reportId);
    if (
      !row || row.status !== "processing" || row.updated_at !== claimUpdatedAt
    ) {
      throw new ReportStoreError("report_claim_lost");
    }
    return row;
  }
}

class FakeStorage implements ReportObjectStorage {
  bucket = REPORT_BUCKET;
  uploadCalls = 0;
  signCalls = 0;
  lastExpiry = 0;
  failFirstUpload = false;
  writeThenFailFirstUpload = false;
  failRemove = false;
  delayFirstUpload = false;
  firstUploadStarted: Promise<void>;
  releaseFirstUpload!: () => void;
  private signalFirstUpload!: () => void;
  readonly objects = new Map<string, Uint8Array>();

  constructor() {
    this.firstUploadStarted = new Promise((resolve) => {
      this.signalFirstUpload = resolve;
    });
  }

  async upload(path: string, bytes: Uint8Array): Promise<void> {
    this.uploadCalls++;
    this.objects.set(path, bytes);
    if (this.uploadCalls === 1) {
      this.signalFirstUpload();
      if (this.delayFirstUpload) {
        await new Promise<void>((resolve) => this.releaseFirstUpload = resolve);
      }
    }
    if (this.writeThenFailFirstUpload && this.uploadCalls === 1) {
      throw new Error("uncertain network result");
    }
    if (this.failFirstUpload && this.uploadCalls === 1) {
      throw new Error("network failure");
    }
  }

  async remove(path: string): Promise<void> {
    if (this.failRemove) throw new Error("storage remove failed");
    this.objects.delete(path);
  }

  async sign(path: string, expiresInSeconds: number): Promise<string> {
    this.signCalls++;
    this.lastExpiry = expiresInSeconds;
    return `https://private.signed.example/${
      encodeURIComponent(path)
    }?expires=${expiresInSeconds}`;
  }
}
