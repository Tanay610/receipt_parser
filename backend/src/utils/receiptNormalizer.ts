import type { LineItem, Receipt } from "../types/receipt.types.js";

export function parseMaybeJson(raw: string): unknown {
  try {
    return JSON.parse(raw);
  } catch {
    const match = raw.match(/\{[\s\S]*\}/);
    if (!match) throw new Error("No JSON object found");
    return JSON.parse(match[0]);
  }
}

export function normalizeReceipt(input: unknown): Receipt | null {
  if (!input || typeof input !== "object") return null;
  const value = input as Record<string, unknown>;
  const merchant = value.merchant;
  const date = value.date;
  const total = value.total;
  const lineItems = value.lineItems;
  const confidence = value.confidence;

  if (!(merchant === null || typeof merchant === "string")) return null;
  if (!(date === null || (typeof date === "string" && /^\d{4}-\d{2}-\d{2}$/.test(date)))) return null;
  if (!(total === null || (typeof total === "number" && Number.isFinite(total)))) return null;
  if (!Array.isArray(lineItems)) return null;

  const normalizedItems: LineItem[] = [];
  for (const item of lineItems) {
    if (!item || typeof item !== "object") return null;
    const row = item as Record<string, unknown>;
    if (typeof row.name !== "string") return null;
    if (typeof row.amount !== "number" || !Number.isFinite(row.amount)) return null;
    normalizedItems.push({ name: row.name, amount: row.amount });
  }

  const normalized: Receipt = {
    merchant,
    date,
    lineItems: normalizedItems,
    total
  };

  if (typeof confidence === "number" && Number.isFinite(confidence)) {
    normalized.confidence = Math.max(0, Math.min(1, confidence));
  }

  return normalized;
}