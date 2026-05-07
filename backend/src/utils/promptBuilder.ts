export const basePrompt = [
  "Extract receipt information from the image.",
  "Return ONLY valid JSON matching the schema.",
  "Line items are distinct products or services with prices.",
  "Ignore subtotal, tax, tip, discount, change, payment method, balance, and loyalty lines.",
  "If a field is missing or unreadable, use null.",
  "Use YYYY-MM-DD for date.",
  "Use numbers for all amounts and infer the currency decimal separator when obvious.",
  "Include confidence from 0 to 1 when you can estimate it."
].join(" ");

export const stricterPrompt = `${basePrompt}

Example:
{
  "merchant": "Cafe Example",
  "date": "2026-05-06",
  "lineItems": [{"name": "Latte", "amount": 4.5}],
  "total": 4.5,
  "confidence": 0.86
}

No markdown. No prose. No code fences. JSON only.`;