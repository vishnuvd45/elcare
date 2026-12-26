import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Create medication
router.post("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { name, dosage, frequency, timeSlots, startDate, endDate, notes } = req.body;
  const med = await prisma.medication.create({
    data: {
      userId: user.id, name, dosage, frequency,
      timeSlots: timeSlots || [],
      startDate: new Date(startDate),
      endDate: endDate ? new Date(endDate) : null,
      notes,
    },
  });
  res.status(201).json(med);
});

// List active medications
router.get("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const meds = await prisma.medication.findMany({
    where: { userId: user.id, active: true },
    orderBy: { createdAt: "desc" },
  });
  res.json(meds);
});

// Update medication
router.patch("/:id", async (req: Request, res: Response) => {
  const { id } = req.params;
  const data = req.body;
  if (data.startDate) data.startDate = new Date(data.startDate);
  if (data.endDate) data.endDate = new Date(data.endDate);
  const med = await prisma.medication.update({ where: { id }, data });
  res.json(med);
});

// Deactivate medication
router.delete("/:id", async (req: Request, res: Response) => {
  const { id } = req.params;
  await prisma.medication.update({ where: { id }, data: { active: false } });
  res.json({ ok: true });
});

export default router;
