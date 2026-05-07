import cors from "cors";
import express from "express";
import receiptRoutes from "./routes/receipt.routes.js";

export function createServer() {
  const app = express();
  app.use(cors({ origin: true }));
  app.use(express.json({ limit: "1mb" }));
  app.use("/api", receiptRoutes);
  return app;
}