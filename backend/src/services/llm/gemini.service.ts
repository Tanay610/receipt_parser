import dotenv from "dotenv";
dotenv.config();

import { LLMService } from "./llm.interface.js";

export class GeminiService implements LLMService {
  private apiKey: string;
  private model: string;

  constructor() {
    this.apiKey = process.env.GEMINI_API_KEY || "";
    this.model = process.env.GEMINI_MODEL || "gemini-3.1-flash-lite-preview";
    
    if (!this.apiKey) {
      console.warn("⚠️ GEMINI_API_KEY not set. Gemini service will fail.");
    }
    console.log(`🤖 GeminiService initialized with model: ${this.model}`);
  }

  async call(prompt: string, imageDataUrl: string): Promise<string> {
    if (!this.apiKey) {
      const error = new Error("Missing GEMINI_API_KEY");
      error.name = "ApiKeyError";
      throw error;
    }

    // Extract base64 data from data URL
    const base64Image = imageDataUrl.split(",")[1];
    if (!base64Image) {
      throw new Error("Invalid image data URL");
    }

    const url = `https://generativelanguage.googleapis.com/v1beta/models/${this.model}:generateContent?key=${this.apiKey}`;
    
    console.log(`📡 Calling Gemini API: ${this.model}`);

    const requestBody = {
      contents: [
        {
          parts: [
            { text: prompt },
            {
              inline_data: {
                mime_type: "image/jpeg",
                data: base64Image
              }
            }
          ]
        }
      ],
    };

    try {
      const response = await fetch(url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify(requestBody)
      });

      const responseText = await response.text();

      if (!response.ok) {
        console.error("Gemini error response:", responseText);
        let errorName = "GeminiError";
        if (response.status === 401 || response.status === 403) {
          errorName = "ApiKeyError";
        }
        const error = new Error(responseText || `Gemini request failed with ${response.status}`);
        error.name = errorName;
        throw error;
      }

      const data = JSON.parse(responseText);
      
      // Extract text from Gemini response
      const extractedText = data.candidates?.[0]?.content?.parts?.[0]?.text;
      
      if (!extractedText) {
        console.error("Unexpected Gemini response structure:", JSON.stringify(data, null, 2));
        throw new Error("No text extracted from Gemini response");
      }

      console.log(`✅ Gemini response received (${extractedText.length} chars)`);
      return extractedText;
    } catch (error) {
      if (error instanceof Error && error.name === "ApiKeyError") {
        throw error;
      }
      console.error("Gemini API error:", error);
      throw new Error("Failed to call Gemini API");
    }
  }
}