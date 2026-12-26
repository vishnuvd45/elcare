import express from "express";
import cors from "cors";
import helmet from "helmet";
import dotenv from "dotenv";
import { authMiddleware } from "./middleware/auth.js";
import usersRouter from "./routes/users.js";
import healthRouter from "./routes/health.js";
import medicationsRouter from "./routes/medications.js";
import remindersRouter from "./routes/reminders.js";
import sosRouter from "./routes/sos.js";
import chatRouter from "./routes/chat.js";
import contactsRouter from "./routes/contacts.js";
import predictionsRouter from "./routes/predictions.js";

dotenv.config();

const app = express();

// Middleware
app.use(helmet());
app.use(cors({ origin: true, credentials: true }));
app.use(express.json({ limit: "10mb" }));

// Public routes
app.get("/health", (_req, res) => res.json({ ok: true, ts: new Date().toISOString(), version: "1.0.0" }));

// Protected routes
app.use("/api/users", authMiddleware, usersRouter);
app.use("/api/health", authMiddleware, healthRouter);
app.use("/api/medications", authMiddleware, medicationsRouter);
app.use("/api/reminders", authMiddleware, remindersRouter);
app.use("/api/sos", authMiddleware, sosRouter);
app.use("/api/chat", authMiddleware, chatRouter);
app.use("/api/contacts", authMiddleware, contactsRouter);
app.use("/api/predictions", authMiddleware, predictionsRouter);

// Error handler
app.use((err: Error, _req: express.Request, res: express.Response, _next: express.NextFunction) => {
  console.error("Unhandled error:", err.message);
  res.status(500).json({ error: "Internal server error" });
});

const port = process.env.PORT || 4000;
app.listen(port, () => console.log(`ElCare API v1.0.0 listening on :${port}`));
