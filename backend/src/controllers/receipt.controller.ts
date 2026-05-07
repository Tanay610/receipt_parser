import type { Request, Response } from "express";
import { ReceiptParserService } from "../services/receiptParser.service.js";
import { normalizeReceipt } from "../utils/receiptNormalizer.js";
import { appendReceipt } from "../storage/fileStorage.js";

export function createReceiptController(parserService: ReceiptParserService) {
  return {
    health: (_req: Request, res: Response) => {
      res.json({ success: true });
    },

    parse: async (req: Request, res: Response) => {
      if (!req.file) {
        res.status(400).json({ success: false, error: "Image file is required" });
        return;
      }

      try {
        const result = await parserService.parseReceiptFromImage(req.file.buffer);
        if (!result.data) {
          res.json({ success: false, error: "malformed", raw: result.raw ?? "" });
          return;
        }
        res.json({ success: true, data: result.data });
      } catch (error) {
        const name = error instanceof Error ? error.name : "";
        if (name === "ApiKeyError" || name === "OpenAIError") {
          res.status(500).json({ success: false, error: error instanceof Error ? error.message : "LLM service error" });
          return;
        }
        res.status(500).json({ success: false, error: "Could not parse receipt" });
      }
    },

    save: async (req: Request, res: Response) => {
      const receipt = normalizeReceipt(req.body);
      if (!receipt) {
        res.status(400).json({ success: false, error: "Invalid receipt shape" });
        return;
      }
      await appendReceipt(receipt);
      res.json({ success: true });
    }
  };
}