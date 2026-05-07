import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const dataFile = path.resolve(__dirname, "../../receipts.json");

export async function readReceipts(): Promise<unknown[]> {
  const raw = await fs.readFile(dataFile, "utf8").catch(() => "[]");
  return JSON.parse(raw);
}

export async function appendReceipt(receipt: any): Promise<void> {
  const existing = await readReceipts();
  existing.push({ ...receipt, savedAt: new Date().toISOString() });
  await fs.writeFile(dataFile, `${JSON.stringify(existing, null, 2)}\n`, "utf8");
}