/**
 * Esquemes de contingut (docs/PLAN.md §4) validats amb Zod.
 * El pipeline valida tot el que genera; la app Flutter consumeix el JSON resultant.
 */
import { z } from 'zod';

export const blockSchema = z.enum(['general', 'especific']);

export const sourceSchema = z.object({
  chunkId: z.string().min(1),
  heading: z.string().min(1),
});
export type Source = z.infer<typeof sourceSchema>;

export const normFlagSchema = z.object({
  norm: z.string().min(1),
  issue: z.enum(['derogada', 'modificada', 'anual', 'dudosa']),
  note: z.string(),
  verified: z.boolean(),
});
export type NormFlag = z.infer<typeof normFlagSchema>;

export const questionSchema = z.object({
  id: z.string().regex(/^[a-z]\d+-l\d+-q\d+$/),
  lessonId: z.string().min(1),
  stem: z.string().min(1),
  options: z.tuple([z.string(), z.string(), z.string(), z.string()]),
  correct: z.union([z.literal(0), z.literal(1), z.literal(2), z.literal(3)]),
  explanation: z.string().min(1),
  sourceChunkId: z.string().min(1),
  difficulty: z.union([z.literal(1), z.literal(2), z.literal(3)]),
  status: z.enum(['draft', 'verified', 'reviewed']),
});
export type Question = z.infer<typeof questionSchema>;

export const lessonSchema = z.object({
  id: z.string().regex(/^[a-z]\d+-l\d+$/),
  unitId: z.string().min(1),
  order: z.number().int().nonnegative(),
  title: z.string().min(1),
  minutes: z.number().int().positive(),
  summaryMd: z.string().optional(),
  cards: z.array(z.string()).min(1),
  keyPoints: z.array(z.string()).min(3).max(6),
  examTraps: z.array(z.string()),
  coversTopics: z.array(z.number().int().nonnegative()),
  sources: z.array(sourceSchema).min(1),
  normFlags: z.array(normFlagSchema),
  questionIds: z.array(z.string()),
  status: z.enum(['draft', 'verified', 'reviewed']),
});
export type Lesson = z.infer<typeof lessonSchema>;

export const unitSchema = z.object({
  id: z.string().regex(/^[a-z]\d+$/),
  block: blockSchema,
  title: z.string().min(1),
  officialTopics: z.array(z.string()),
  lessonIds: z.array(z.string()),
  reviewQuestionIds: z.array(z.string()),
});
export type Unit = z.infer<typeof unitSchema>;

/** Una pregunta és vàlida si té 4 opcions, una correcta i IDs coherents. */
export function checkQuestion(q: Question): string[] {
  const errors: string[] = [];
  if (new Set(q.options).size !== 4) errors.push(`${q.id}: opcions duplicades`);
  if (!q.id.startsWith(q.lessonId + '-')) errors.push(`${q.id}: id no coincideix amb lessonId`);
  if (q.options.some((o) => o.trim().length < 2)) errors.push(`${q.id}: opció buida`);
  return errors;
}