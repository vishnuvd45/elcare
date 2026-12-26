import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Create reminder
router.post("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { title, description, type, scheduledAt, recurring, recurrence } = req.body;
  const reminder = await prisma.reminder.create({
    data: {
      userId: user.id, title, description, type: type || "custom",
      scheduledAt: new Date(scheduledAt),
      recurring: recurring || false,
      recurrence,
    },
  });
  res.status(201).json(reminder);
});

// List reminders (pending or all)
router.get("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { status, from, to } = req.query;
  const where: any = { userId: user.id };
  if (status === "pending") where.completedAt = null;
  if (status === "done") where.completedAt = { not: null };
  if (from || to) {
    where.scheduledAt = {};
    if (from) where.scheduledAt.gte = new Date(from as string);
    if (to) where.scheduledAt.lte = new Date(to as string);
  }

  const reminders = await prisma.reminder.findMany({
    where,
    orderBy: { scheduledAt: "asc" },
  });
  res.json(reminders);
});

// Mark reminder as completed
router.patch("/:id/complete", async (req: Request, res: Response) => {
  const { id } = req.params;
  const reminder = await prisma.reminder.update({
    where: { id },
    data: { completedAt: new Date() },
  });
  res.json(reminder);
});

// Delete reminder
router.delete("/:id", async (req: Request, res: Response) => {
  const { id } = req.params;
  await prisma.reminder.delete({ where: { id } });
  res.json({ ok: true });
});

export default router;
