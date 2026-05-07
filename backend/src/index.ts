
import dotenv from "dotenv";

dotenv.config();
console.log("🔑 GEMINI_API_KEY loaded?", !!process.env.GEMINI_API_KEY);
console.log("🔑 OPENAI_API_KEY loaded?", !!process.env.OPENAI_API_KEY);

import { createServer } from "./server.js";

const port = Number(process.env.PORT || 3000);
const app = createServer();

app.listen(port, () => {
  console.log(`Receipt parser API listening on http://localhost:${port}`);
});