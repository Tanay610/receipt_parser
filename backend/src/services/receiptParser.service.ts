import { LLMService } from "./llm/llm.interface.js";
import { processImageToDataUrl } from "../utils/imageProcessor.js";
import { basePrompt, stricterPrompt } from "../utils/promptBuilder.js";
import { normalizeReceipt, parseMaybeJson } from "../utils/receiptNormalizer.js";
import type { Receipt } from "../types/receipt.types.js";

export class ReceiptParserService {
  constructor(private llmService: LLMService) {}

  async parseReceiptFromImage(buffer: Buffer): Promise<{ data?: Receipt; raw?: string }> {
    const imageDataUrl = await processImageToDataUrl(buffer);

    let raw = await this.llmService.call(basePrompt, imageDataUrl);
    try {
      const parsed = normalizeReceipt(parseMaybeJson(raw));
      if (parsed) return { data: parsed, raw };
    } catch {
      // Retry below with stricter prompt
    }

    raw = await this.llmService.call(stricterPrompt, imageDataUrl);
    try {
      const parsed = normalizeReceipt(parseMaybeJson(raw));
      if (parsed) return { data: parsed, raw };
    } catch {
      return { raw };
    }

    return { raw };
  }
}