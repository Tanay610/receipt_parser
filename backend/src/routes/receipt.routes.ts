import { Router } from "express";
import multer from "multer";
import { createReceiptController } from "../controllers/receipt.controller.js";
import { ReceiptParserService } from "../services/receiptParser.service.js";
// import { OpenAIService } from "../services/llm/openai.service.js";
import { GeminiService } from "../services/llm/gemini.service.js";

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 8 * 1024 * 1024 }
});


const llmService = new GeminiService();
const parserService = new ReceiptParserService(llmService);
const receiptController = createReceiptController(parserService);

const router = Router();
router.get("/health", receiptController.health);
router.post("/parse", upload.single("image"), receiptController.parse);
router.post("/save", receiptController.save);

export default router;