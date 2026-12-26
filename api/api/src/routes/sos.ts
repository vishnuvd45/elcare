import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Trigger SOS alert
router.post("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({
    where: { firebaseUid },
    include: { emergencyContacts: true },
  });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { latitude, longitude } = req.body;
  const alert = await prisma.sOSAlert.create({
    data: { userId: user.id, latitude, longitude },
  });

  // TODO: Send push notifications to emergency contacts & linked caregivers
  // TODO: Send SMS via Twilio or similar service

  res.status(201).json({ alert, contacts: user.emergencyContacts });
});

// Get SOS history
router.get("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const alerts = await prisma.sOSAlert.findMany({
    where: { userId: user.id },
    orderBy: { createdAt: "desc" },
    take: 20,
  });
  res.json(alerts);
});

// Resolve an SOS alert
router.patch("/:id/resolve", async (req: Request, res: Response) => {
  const { id } = req.params;
  const { status } = req.body; // "resolved" or "false_alarm"
  const alert = await prisma.sOSAlert.update({
    where: { id },
    data: { status: status || "resolved", resolvedAt: new Date() },
  });
  res.json(alert);
});

export default router;
