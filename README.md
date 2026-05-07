# Receipt Parser

A small web app that extracts structured data from receipt images using Gemini LLM. Built with Flutter (frontend) and Node.js/TypeScript (backend). Users can review, edit, and save corrected receipts locally.

## 📸 Screenshots

![Home](screenshots/screenshot-0.png)
![Edit](screenshots/screenshot-1.png)

*Low-confidence fields are highlighted in yellow for user review.*

## Environment Variables

Create a `.env` file inside the `backend/` folder with the following variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `GEMINI_API_KEY` | Your Google AI Studio API key (required) | — |
| `GEMINI_MODEL` | Gemini model to use | `gemini-3.1-flash-lite-preview` |
| `PORT` | Backend server port | `3000` |

Example `.env` file:

```env
GEMINI_API_KEY=your-api-key-here
GEMINI_MODEL=gemini-3.1-flash-lite-preview
PORT=3000
```

The backend runs on `http://localhost:3000` and stores corrected receipts in `backend/receipts.json`.


## Decisions & Trade-offs

### Question 1: What did you build?
I built a receipt parser web app. You upload a photo of a receipt, and the app extracts merchant, date, line items, and total using Gemini. Then you can edit any field inline — add or remove line items, correct mistakes — and save the corrected version. The backend is Node.js + TypeScript, frontend is Flutter web. All saved receipts are stored locally in a JSON file. Nothing fancy, but it works end‑to‑end.

### Question 2: What are the biggest tradeoffs you made, and why?
1. One confidence score for the whole receipt instead of per‑field.
Gemini doesn't return per‑field confidence natively. I could have added it to the prompt and restructured the entire response parser, but that would have taken 2–3 hours and broken half my UI. Instead, I return one confidence score. If it's low (<0.7), I highlight every field with a yellow background. The user knows the receipt was blurry or faded and should review everything. It's simpler, honest, and still solves the problem.

2. JSON file instead of a real database.
The spec said "persist somewhere — SQLite, JSON, anything reasonable." I chose JSON. It's zero config, easy to inspect, and good enough for local demos. If this were production, I'd use SQLite or PostgreSQL, but for a 4‑hour take‑home, JSON is fine.

3. Manual fallback form instead of retrying the LLM multiple times.
When Gemini returns malformed JSON, I retry once with a stricter prompt. If it still fails, I show a manual entry form. I could have retried 5–6 times, but that would make the user wait longer. Showing an empty form gives them control immediately. The correction UX is where the product lives — so I leaned into that early.

### Question 3: Where did you use an LLM, and for what?
I used Gemini 3.1 Flash‑Lite for the actual receipt extraction. I wrote the prompt myself — iterated on it by testing with 3‑4 different receipt images (blurry, clear, restaurant, grocery). I also wrote the entire API layer (Express, multer, image processing) and the JSON validation logic.

I used Free-Tier Codex, DeepSeek to help with the TypeScript setup and the Flutter drag‑and‑drop reorderable list, but I reviewed and fixed every line it generated because it had bugs (overlapping icons, duplicate drag handles).

I did not use Cursor or Copilot for the core business logic — the prompt engineering and error handling are mine.

### Question 4: What would you do with another week?
1. Per‑field confidence scoring. I'd update the prompt to return confidence for merchant, date, each line item, and total. Then the UI would only highlight the specific fields that are suspicious, not the whole form.

2. Receipt history page. Right now, you save receipts and they just sit in receipts.json. I'd add a list view showing all saved receipts with search and filter by date or merchant.

3. Export to CSV. One button to export all saved receipts to Excel/CSV. Real users would want this.

4. Unit tests for the receipt normalizer. The parsing logic has several edge cases — missing fields, malformed JSON, weird date formats. I'd write tests to lock those down.

5. Better error recovery. If the LLM fails completely, I'd add a "retry with different model" button (e.g. fallback from Gemini to GPT-5.4 Mini). Right now it just shows a manual form — which works, but an automatic retry would be smoother.

### Question 5: What's one thing in this spec you'd push back on?
Push back:
The spec says the user can review and correct extracted data, then save the corrected version. But it doesn't say what happens after save. Can they edit it again? View a list of saved receipts? There's no "edit again" flow.

What I'd ask my PM:
"After I save a corrected receipt, how do I find it again? Do I need a receipt history page? Should I be able to re‑edit a previously saved receipt? Without that, the user saves once and the data is basically gone - they can't fix a mistake or look up an old receipt. Is that intentional for this MVP?"

## Backend

```bash
cd backend
npm install
cp .env.example .env
# add your API key
npm run dev
```

## Frontend

```bash
flutter run -d chrome
```

The Flutter web app calls `http://localhost:3000/api`.


## LLM Choice

The backend defaults to `gemini-3.1-flash-lite-preview`, chosen as a strong cost/latency/vision balance for structured image extraction. Override with `GEMINI_MODEL` in `backend/.env`.

## Author

**Tanay Gautam**

- GitHub: [@Tanay610](https://github.com/Tanay610)
- Email: [shyphoton@gmail.com](mailto:shyphoton@gmail.com) — or reach out via GitHub
