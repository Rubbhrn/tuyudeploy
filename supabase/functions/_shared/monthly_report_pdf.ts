import { PDFDocument, PDFFont, PDFPage, rgb } from "npm:pdf-lib@1.17.1";
import fontkit from "npm:@pdf-lib/fontkit@1.1.1";
import {
  comparableCategories,
  compareCounts,
  describeGameResult,
  formatReportDate,
  monthLabel,
  type MonthlyReportData,
  type StudentReportData,
} from "./monthly_report_domain.ts";

const PAGE_WIDTH = 595.28;
const PAGE_HEIGHT = 841.89;
const MARGIN = 42;
const CONTENT_WIDTH = PAGE_WIDTH - MARGIN * 2;
const COLORS = {
  ink: rgb(0.12, 0.14, 0.24),
  muted: rgb(0.38, 0.41, 0.5),
  purple: rgb(0.33, 0.25, 0.7),
  lightPurple: rgb(0.93, 0.91, 0.99),
  pale: rgb(0.96, 0.97, 0.99),
  rule: rgb(0.84, 0.85, 0.89),
  white: rgb(1, 1, 1),
};
const FONT_CHARSETS = new WeakMap<PDFFont, Set<number>>();

export async function renderMonthlyReportPdf(
  report: MonthlyReportData,
): Promise<Uint8Array> {
  const document = await PDFDocument.create();
  document.registerFontkit(fontkit);
  const base = new URL("../generate-monthly-report/fonts/", import.meta.url);
  const regularBytes = await Deno.readFile(
    new URL("NotoSans-Regular.ttf", base),
  );
  const boldBytes = await Deno.readFile(new URL("NotoSans-Bold.ttf", base));
  const emojiBytes = await Deno.readFile(
    new URL("NotoEmoji-Regular.ttf", base),
  );
  const regular = await document.embedFont(regularBytes, { subset: true });
  const bold = await document.embedFont(boldBytes, { subset: true });
  const emoji = await document.embedFont(emojiBytes, { subset: true });
  const layout = new PdfLayout(document, regular, bold, emoji);

  drawCover(layout, report);
  for (const student of report.students) drawStudent(layout, report, student);
  layout.addFooters();
  return await document.save();
}

class PdfLayout {
  readonly pages: PDFPage[] = [];
  page!: PDFPage;
  cursor = MARGIN;
  continuationTitle = "";

  constructor(
    private readonly document: PDFDocument,
    readonly regular: PDFFont,
    readonly bold: PDFFont,
    readonly emoji: PDFFont,
  ) {}

  newPage(title: string): void {
    this.page = this.document.addPage([PAGE_WIDTH, PAGE_HEIGHT]);
    this.pages.push(this.page);
    this.cursor = MARGIN;
    this.continuationTitle = title;
    this.page.drawRectangle({
      x: 0,
      y: PAGE_HEIGHT - 12,
      width: PAGE_WIDTH,
      height: 12,
      color: COLORS.purple,
    });
    if (title) {
      const height = this.drawFitText(
        title,
        MARGIN,
        this.cursor,
        this.bold,
        9,
        CONTENT_WIDTH,
        7,
        COLORS.muted,
      );
      this.cursor += height + 8;
    }
  }

  ensure(height: number): void {
    if (this.cursor + height > PAGE_HEIGHT - MARGIN) {
      this.newPage(this.continuationTitle);
    }
  }

  drawText(
    text: string,
    x: number,
    top: number,
    font: PDFFont,
    size: number,
    color = COLORS.ink,
  ): void {
    const y = PAGE_HEIGHT - top - size;
    let cursor = x;
    for (const run of textRuns(text, font, this)) {
      this.page.drawText(run.text, {
        x: cursor,
        y,
        font: run.font,
        size,
        color,
      });
      cursor += run.font.widthOfTextAtSize(run.text, size);
    }
  }

  paragraph(
    text: string,
    options: { size?: number; indent?: number; color?: typeof COLORS.ink } = {},
  ): void {
    const size = options.size ?? 9;
    const indent = options.indent ?? 0;
    const lines = wrapText(
      text,
      this.regular,
      size,
      CONTENT_WIDTH - indent,
      this,
    );
    for (const line of lines) {
      this.ensure(size * 1.45);
      this.drawText(
        line,
        MARGIN + indent,
        this.cursor,
        this.regular,
        size,
        options.color,
      );
      this.cursor += size * 1.45;
    }
  }

  drawFitText(
    text: string,
    x: number,
    top: number,
    font: PDFFont,
    initialSize: number,
    maxWidth: number,
    minSize = 7,
    color = COLORS.ink,
  ): number {
    let size = initialSize;
    while (size > minSize && measureText(text, font, size, this) > maxWidth) {
      size = Math.max(minSize, size - 0.5);
    }
    const lines = wrapText(text, font, size, maxWidth, this);
    const lineHeight = size * 1.35;
    lines.forEach((line, index) => {
      this.drawText(line, x, top + index * lineHeight, font, size, color);
    });
    return lines.length * lineHeight;
  }

  heading(text: string, size = 13): void {
    this.ensure(size * 3 + 13);
    const headingHeight = this.drawFitText(
      text,
      MARGIN,
      this.cursor,
      this.bold,
      size,
      CONTENT_WIDTH,
      9,
      COLORS.purple,
    );
    this.cursor += headingHeight + 3;
    this.page.drawLine({
      start: { x: MARGIN, y: PAGE_HEIGHT - this.cursor },
      end: { x: PAGE_WIDTH - MARGIN, y: PAGE_HEIGHT - this.cursor },
      thickness: 0.7,
      color: COLORS.rule,
    });
    this.cursor += 8;
  }

  addFooters(): void {
    this.pages.forEach((page, index) => {
      this.page = page;
      this.drawText(
        `TuYu · ${index + 1} / ${this.pages.length}`,
        PAGE_WIDTH - MARGIN - 82,
        PAGE_HEIGHT - 28,
        this.regular,
        8,
        COLORS.muted,
      );
    });
  }
}

function drawCover(layout: PdfLayout, report: MonthlyReportData): void {
  layout.newPage("");
  layout.drawText(
    "INFORME EDUCATIVO MENSUAL",
    MARGIN,
    58,
    layout.bold,
    10,
    COLORS.purple,
  );
  layout.drawText(
    monthLabel(report.year, report.month),
    MARGIN,
    82,
    layout.bold,
    27,
  );
  const teacherHeight = layout.drawFitText(
    `Profesor/a: ${report.teacher.name}`,
    MARGIN,
    128,
    layout.regular,
    12,
    CONTENT_WIDTH,
    8,
  );
  const generatedTop = Math.max(149, 128 + teacherHeight + 4);
  layout.drawText(
    `Generado el ${formatReportDate(report.generatedAt.toISOString())}`,
    MARGIN,
    generatedTop,
    layout.regular,
    9,
    COLORS.muted,
  );

  const activeStudents = report.students.filter(isActive).length;
  const emotionCount = report.students.reduce(
    (n, s) => n + s.emotionEvents.length,
    0,
  );
  const gameCount = report.students.reduce(
    (n, s) => n + s.gameEvents.length,
    0,
  );
  const cards = [
    [`${report.students.length}`, "alumnos vinculados"],
    [`${activeStudents}`, "con actividad"],
    [`${emotionCount}`, "registros emocionales"],
    [`${gameCount}`, "partidas completadas"],
  ];
  const cardGap = 10;
  const cardWidth = (CONTENT_WIDTH - cardGap * 3) / 4;
  const cardTop = Math.max(166, generatedTop + 17);
  cards.forEach(([value, label], index) => {
    const x = MARGIN + index * (cardWidth + cardGap);
    layout.page.drawRectangle({
      x,
      y: PAGE_HEIGHT - cardTop - 58,
      width: cardWidth,
      height: 58,
      color: COLORS.pale,
      borderColor: COLORS.rule,
      borderWidth: 0.5,
    });
    layout.drawFitText(
      value,
      x + 10,
      cardTop + 10,
      layout.bold,
      20,
      cardWidth - 20,
      10,
      COLORS.purple,
    );
    layout.drawFitText(
      label,
      x + 10,
      cardTop + 37,
      layout.regular,
      7.2,
      cardWidth - 20,
      6.5,
      COLORS.muted,
    );
  });
  layout.cursor = cardTop + 91;
  layout.heading("Alumnos incluidos");
  for (const student of report.students) {
    layout.paragraph(
      `${student.student.name} · ${
        stageLabel(student.student.school_stage)
      } · ${
        isActive(student) ? "con actividad" : "sin actividad durante el periodo"
      }`,
      { size: 10 },
    );
  }
  layout.cursor += 10;
  layout.paragraph(
    "El informe resume los registros disponibles. Las comparaciones son recuentos descriptivos y no constituyen una valoración psicológica.",
    { size: 8, color: COLORS.muted },
  );
}

function drawStudent(
  layout: PdfLayout,
  report: MonthlyReportData,
  data: StudentReportData,
): void {
  const title = `${data.student.name} · ${
    monthLabel(report.year, report.month)
  }`;
  layout.newPage(title);
  layout.drawText(
    stageLabel(data.student.school_stage),
    MARGIN,
    layout.cursor,
    layout.regular,
    9,
    COLORS.muted,
  );
  layout.cursor += 20;

  if (!isActive(data)) {
    layout.page.drawRectangle({
      x: MARGIN,
      y: PAGE_HEIGHT - layout.cursor - 45,
      width: CONTENT_WIDTH,
      height: 45,
      color: COLORS.lightPurple,
    });
    layout.drawText(
      "Sin actividad durante este periodo.",
      MARGIN + 12,
      layout.cursor + 14,
      layout.bold,
      11,
      COLORS.purple,
    );
    layout.cursor += 62;
  } else {
    layout.paragraph(
      `${data.emotionEvents.length} registros emocionales · ${data.gameEvents.length} partidas completadas`,
      { size: 10 },
    );
    drawComparison(layout, report, data);
    drawEmotionChart(layout, data);
    drawEmotionEntries(layout, data);
    drawGameTable(layout, data);
  }
}

function drawComparison(
  layout: PdfLayout,
  report: MonthlyReportData,
  data: StudentReportData,
): void {
  layout.heading("Comparación con el mes anterior", 11);
  const comparable = comparableCategories(data);
  if (!comparable.emotions && !comparable.games) {
    layout.paragraph(
      "No hay actividad en ambos periodos para realizar una comparación.",
      {
        size: 8,
        color: COLORS.muted,
      },
    );
    return;
  }
  const previous = report.month === 1
    ? monthLabel(report.year - 1, 12)
    : monthLabel(report.year, report.month - 1);
  if (comparable.emotions) {
    layout.paragraph(
      `Registros emocionales: ${data.emotionEvents.length} este mes; ${data.previousEmotionEvents.length} en ${previous} (${
        compareCounts(
          data.emotionEvents.length,
          data.previousEmotionEvents.length,
        )
      }).`,
      { size: 8 },
    );
  }
  if (comparable.games) {
    layout.paragraph(
      `Partidas: ${data.gameEvents.length} este mes; ${data.previousGameEvents.length} en ${previous} (${
        compareCounts(data.gameEvents.length, data.previousGameEvents.length)
      }).`,
      { size: 8 },
    );
  }
}

function drawEmotionChart(layout: PdfLayout, data: StudentReportData): void {
  layout.heading("Distribución de emociones", 11);
  if (data.emotionDistribution.length === 0) {
    layout.paragraph("No hay registros emocionales este mes.", {
      size: 8,
      color: COLORS.muted,
    });
    return;
  }
  const max = Math.max(...data.emotionDistribution.map((item) => item.count));
  const labelWidth = 118;
  const chartWidth = CONTENT_WIDTH - labelWidth - 35;
  for (const item of data.emotionDistribution) {
    const labelLines = wrapText(
      item.emotion,
      layout.regular,
      8,
      labelWidth - 6,
      layout,
    );
    const rowHeight = Math.max(22, labelLines.length * 11 + 6);
    layout.ensure(rowHeight);
    labelLines.forEach((line, index) => {
      layout.drawText(
        line,
        MARGIN,
        layout.cursor + 2 + index * 11,
        layout.regular,
        8,
      );
    });
    const barWidth = Math.max(3, (item.count / max) * chartWidth);
    const barTop = layout.cursor + (rowHeight - 9) / 2;
    layout.page.drawRectangle({
      x: MARGIN + labelWidth,
      y: PAGE_HEIGHT - barTop - 9,
      width: barWidth,
      height: 9,
      color: COLORS.purple,
    });
    layout.drawText(
      String(item.count),
      MARGIN + labelWidth + chartWidth + 8,
      barTop,
      layout.bold,
      8,
    );
    layout.cursor += rowHeight;
  }
  layout.cursor += 4;
}

function drawEmotionEntries(layout: PdfLayout, data: StudentReportData): void {
  layout.heading("Registros emocionales", 11);
  if (data.emotionEvents.length === 0) {
    layout.paragraph("No hay explicaciones emocionales registradas este mes.", {
      size: 8,
      color: COLORS.muted,
    });
    return;
  }
  for (const event of data.emotionEvents) {
    const titleHeight = layout.drawFitText(
      `${formatReportDate(event.recorded_at)} · ${event.emotion_name}`,
      MARGIN,
      layout.cursor,
      layout.bold,
      9,
      CONTENT_WIDTH,
      7,
    );
    layout.cursor += titleHeight + 4;
    layout.paragraph(
      `Explicación: ${event.explanation?.trim() || "Sin explicación escrita."}`,
      {
        size: 8,
        indent: 8,
      },
    );
    layout.cursor += 5;
  }
}

function drawGameTable(layout: PdfLayout, data: StudentReportData): void {
  layout.heading("Juegos completados", 11);
  if (data.gameEvents.length === 0) {
    layout.paragraph("No hay partidas registradas este mes.", {
      size: 8,
      color: COLORS.muted,
    });
    return;
  }
  const columns = [
    { label: "Fecha", width: 92 },
    { label: "Juego", width: 218 },
    { label: "Resultado", width: CONTENT_WIDTH - 310 },
  ];
  drawTableRow(
    layout,
    columns.map((column) => column.label),
    columns.map((column) => column.width),
    true,
  );
  for (const event of data.gameEvents) {
    drawTableRow(
      layout,
      [
        formatReportDate(event.completed_at),
        event.game_name,
        describeGameResult(event),
      ],
      columns.map((column) => column.width),
      false,
    );
  }
}

function drawTableRow(
  layout: PdfLayout,
  values: string[],
  widths: number[],
  isHeader: boolean,
): void {
  const size = isHeader ? 7.5 : 8;
  const font = isHeader ? layout.bold : layout.regular;
  const lines = values.map((value, index) =>
    wrapText(value, font, size, widths[index] - 10, layout)
  );
  const rowHeight = Math.max(
    21,
    Math.max(...lines.map((value) => value.length)) * size * 1.35 + 8,
  );
  const pageCount = layout.pages.length;
  layout.ensure(rowHeight);
  if (!isHeader && layout.pages.length > pageCount) {
    drawTableRow(layout, ["Fecha", "Juego", "Resultado"], widths, true);
    layout.ensure(rowHeight);
  }
  if (isHeader) {
    layout.page.drawRectangle({
      x: MARGIN,
      y: PAGE_HEIGHT - layout.cursor - rowHeight,
      width: CONTENT_WIDTH,
      height: rowHeight,
      color: COLORS.lightPurple,
    });
  }
  let x = MARGIN;
  for (let column = 0; column < values.length; column++) {
    lines[column].forEach((line, lineIndex) => {
      layout.drawText(
        line,
        x + 5,
        layout.cursor + 5 + lineIndex * size * 1.35,
        font,
        size,
      );
    });
    x += widths[column];
  }
  layout.page.drawLine({
    start: { x: MARGIN, y: PAGE_HEIGHT - layout.cursor - rowHeight },
    end: { x: PAGE_WIDTH - MARGIN, y: PAGE_HEIGHT - layout.cursor - rowHeight },
    thickness: 0.4,
    color: COLORS.rule,
  });
  layout.cursor += rowHeight;
}

function wrapText(
  text: string,
  font: PDFFont,
  size: number,
  maxWidth: number,
  layout: PdfLayout,
): string[] {
  const normalized = printableText(text, layout).replace(/[\t\r\n]+/g, " ")
    .trim();
  if (!normalized) return [""];
  const lines: string[] = [];
  let line = "";
  for (const word of normalized.split(/\s+/)) {
    const candidate = line ? `${line} ${word}` : word;
    if (measureText(candidate, font, size, layout) <= maxWidth) {
      line = candidate;
      continue;
    }
    if (line) lines.push(line);
    line = "";
    for (const character of graphemes(word)) {
      const next = line + character;
      if (line && measureText(next, font, size, layout) > maxWidth) {
        lines.push(line);
        line = character;
      } else {
        line = next;
      }
    }
  }
  if (line) lines.push(line);
  return lines;
}

function textRuns(
  text: string,
  preferred: PDFFont,
  layout: PdfLayout,
): Array<{ text: string; font: PDFFont }> {
  const output: Array<{ text: string; font: PDFFont }> = [];
  for (const grapheme of graphemes(printableText(text, layout))) {
    const chosen = supports(preferred, grapheme)
      ? preferred
      : supports(layout.emoji, grapheme)
      ? layout.emoji
      : layout.regular;
    const previous = output.at(-1);
    if (previous?.font === chosen) previous.text += grapheme;
    else output.push({ text: grapheme, font: chosen });
  }
  return output;
}

function measureText(
  text: string,
  preferred: PDFFont,
  size: number,
  layout: PdfLayout,
): number {
  return textRuns(text, preferred, layout).reduce(
    (width, run) => width + run.font.widthOfTextAtSize(run.text, size),
    0,
  );
}

function printableText(text: string, layout: PdfLayout): string {
  return graphemes(text).map((grapheme) => {
    if (
      supports(layout.regular, grapheme) || supports(layout.bold, grapheme) ||
      supports(layout.emoji, grapheme)
    ) return grapheme;
    const points = [...grapheme].map((character) =>
      character.codePointAt(0)!.toString(16).toUpperCase().padStart(4, "0")
    );
    return `[U+${points.join("+U+")}]`;
  }).join("");
}

function supports(font: PDFFont, grapheme: string): boolean {
  let characterSet = FONT_CHARSETS.get(font);
  if (!characterSet) {
    characterSet = new Set(font.getCharacterSet());
    FONT_CHARSETS.set(font, characterSet);
  }
  return [...grapheme].every((character) => {
    const point = character.codePointAt(0)!;
    return point === 0x200d || point === 0xfe0f || characterSet.has(point);
  });
}

function graphemes(text: string): string[] {
  if (typeof Intl.Segmenter === "function") {
    return [
      ...new Intl.Segmenter("es", { granularity: "grapheme" }).segment(text),
    ].map((part) => part.segment);
  }
  return [...text];
}

function stageLabel(
  stage: StudentReportData["student"]["school_stage"],
): string {
  return stage === "lower" ? "Etapa inicial" : "Etapa avanzada";
}

function isActive(student: StudentReportData): boolean {
  return student.emotionEvents.length > 0 || student.gameEvents.length > 0;
}
