export interface TeacherRecord {
  id: string;
  name: string;
  email: string;
}

export interface StudentRecord {
  id: string;
  name: string;
  school_stage: "lower" | "upper";
}

export interface EmotionEventRecord {
  id: string;
  student_id: string;
  emotion_name: string;
  recorded_at: string;
  explanation: string | null;
  /** Database insertion time used to bound a report snapshot. */
  created_at?: string;
}

export interface GameEventRecord {
  id: string;
  student_id: string;
  game_name: string;
  completed_at: string;
  score: number | null;
  result_data: unknown | null;
  /** Database insertion time used to bound a report snapshot. */
  created_at?: string;
}

export interface StudentReportData {
  student: StudentRecord;
  emotionEvents: EmotionEventRecord[];
  gameEvents: GameEventRecord[];
  previousEmotionEvents: EmotionEventRecord[];
  previousGameEvents: GameEventRecord[];
  emotionDistribution: Array<{ emotion: string; count: number }>;
}

export interface MonthlyReportData {
  teacher: TeacherRecord;
  year: number;
  month: number;
  students: StudentReportData[];
  generatedAt: Date;
}

export interface MonthRange {
  from: string;
  to: string;
}

export function monthRange(year: number, month: number): MonthRange {
  if (!Number.isInteger(year) || year < 2000 || year > 9999) {
    throw new RangeError("invalid_report_year");
  }
  if (!Number.isInteger(month) || month < 1 || month > 12) {
    throw new RangeError("invalid_report_month");
  }
  return {
    from: madridMidnightUtc(year, month),
    to: month === 12
      ? madridMidnightUtc(year + 1, 1)
      : madridMidnightUtc(year, month + 1),
  };
}

function madridMidnightUtc(year: number, month: number): string {
  const target = Date.UTC(year, month - 1, 1);
  const formatter = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Europe/Madrid",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  });
  let candidate = target;
  // At month boundaries Europe/Madrid's offset is unambiguous. Iteratively
  // align the represented wall time to 00:00 without assuming a fixed offset.
  for (let attempt = 0; attempt < 4; attempt++) {
    const parts = Object.fromEntries(
      formatter.formatToParts(new Date(candidate))
        .map((part) => [part.type, part.value]),
    );
    const represented = Date.UTC(
      Number(parts.year),
      Number(parts.month) - 1,
      Number(parts.day),
      Number(parts.hour),
      Number(parts.minute),
      Number(parts.second),
    );
    candidate += target - represented;
  }
  return new Date(candidate).toISOString();
}

export function previousMonth(year: number, month: number): {
  year: number;
  month: number;
} | null {
  if (year === 2000 && month === 1) return null;
  return month === 1
    ? { year: year - 1, month: 12 }
    : { year, month: month - 1 };
}

export function buildMonthlyReportData(args: {
  teacher: TeacherRecord;
  students: StudentRecord[];
  currentEmotions: EmotionEventRecord[];
  currentGames: GameEventRecord[];
  previousEmotions: EmotionEventRecord[];
  previousGames: GameEventRecord[];
  year: number;
  month: number;
  generatedAt?: Date;
}): MonthlyReportData {
  const byStudent = (studentId: string) => ({
    emotionEvents: args.currentEmotions
      .filter((event) => event.student_id === studentId)
      .sort((a, b) => a.recorded_at.localeCompare(b.recorded_at)),
    gameEvents: args.currentGames
      .filter((event) => event.student_id === studentId)
      .sort((a, b) => a.completed_at.localeCompare(b.completed_at)),
    previousEmotionEvents: args.previousEmotions
      .filter((event) => event.student_id === studentId)
      .sort((a, b) => a.recorded_at.localeCompare(b.recorded_at)),
    previousGameEvents: args.previousGames
      .filter((event) => event.student_id === studentId)
      .sort((a, b) => a.completed_at.localeCompare(b.completed_at)),
  });

  const students = args.students.map((student): StudentReportData => {
    const events = byStudent(student.id);
    const counts = new Map<string, number>();
    for (const event of events.emotionEvents) {
      counts.set(event.emotion_name, (counts.get(event.emotion_name) ?? 0) + 1);
    }
    const emotionDistribution = [...counts.entries()]
      .map(([emotion, count]) => ({ emotion, count }))
      .sort((a, b) =>
        b.count - a.count || a.emotion.localeCompare(b.emotion, "es")
      );
    return { student, ...events, emotionDistribution };
  });

  return {
    teacher: args.teacher,
    year: args.year,
    month: args.month,
    students,
    generatedAt: args.generatedAt ?? new Date(),
  };
}

export function hasCurrentActivity(report: MonthlyReportData): boolean {
  return report.students.some(
    (student) =>
      student.emotionEvents.length > 0 || student.gameEvents.length > 0,
  );
}

export function comparableCategories(student: StudentReportData): {
  emotions: boolean;
  games: boolean;
} {
  return {
    emotions: student.emotionEvents.length > 0 &&
      student.previousEmotionEvents.length > 0,
    games: student.gameEvents.length > 0 &&
      student.previousGameEvents.length > 0,
  };
}

export function compareCounts(current: number, previous: number): string {
  const difference = current - previous;
  if (difference === 0) return "sin variación";
  return difference > 0 ? `+${difference}` : String(difference);
}

export function describeGameResult(event: GameEventRecord): string {
  const data = event.result_data;
  if (isRecord(data) && data.kind === "correct_answers") {
    const { correct, total } = data;
    if (
      isSafeNonnegativeInteger(correct) &&
      isSafePositiveInteger(total) &&
      correct <= total
    ) {
      return `${correct} de ${total} aciertos`;
    }
    return "Resultado no disponible";
  }
  if (isRecord(data) && data.kind === "outcome") {
    const labels: Record<string, string> = {
      win: "Victoria",
      loss: "Derrota",
      draw: "Empate",
    };
    return typeof data.value === "string" && Object.hasOwn(labels, data.value)
      ? labels[data.value]
      : "Resultado no disponible";
  }
  if (event.score !== null && Number.isSafeInteger(event.score)) {
    return `Puntuación: ${event.score}`;
  }
  return "Sin resultado registrado";
}

export function monthLabel(year: number, month: number): string {
  const value = new Date(Date.UTC(year, month - 1, 1));
  return new Intl.DateTimeFormat("es-ES", {
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(value);
}

export function formatReportDate(value: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "Fecha no disponible";
  return new Intl.DateTimeFormat("es-ES", {
    dateStyle: "medium",
    timeZone: "Europe/Madrid",
  }).format(date);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function isSafeNonnegativeInteger(value: unknown): value is number {
  return Number.isSafeInteger(value) && (value as number) >= 0;
}

function isSafePositiveInteger(value: unknown): value is number {
  return Number.isSafeInteger(value) && (value as number) > 0;
}
