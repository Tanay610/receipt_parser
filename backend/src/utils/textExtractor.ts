export function extractTextFromResponse(response: unknown): string {
  const value = response as Record<string, unknown>;
  if (typeof value.output_text === "string") return value.output_text;
  const output = value.output;
  if (!Array.isArray(output)) return "";
  const chunks: string[] = [];
  for (const item of output) {
    const content = (item as Record<string, unknown>).content;
    if (!Array.isArray(content)) continue;
    for (const part of content) {
      const text = (part as Record<string, unknown>).text;
      if (typeof text === "string") chunks.push(text);
    }
  }
  return chunks.join("");
}