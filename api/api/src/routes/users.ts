import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Create or update user profile (called after Firebase Auth)
router.post("/sync", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const { email, fullName, role, phone } = req.body;

  const user = await prisma.user.upsert({
    where: { firebaseUid },
    update: { fullName, phone, updatedAt: new Date() },
    create: { firebaseUid, email, fullName, role: role || "elderly", phone },
  });
  res.json(user);
});

// Get current user profile
router.get("/me", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({
    where: { firebaseUid },
    include: { emergencyContacts: true },
  });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }
  res.json(user);
});

// Update FCM token for push notifications
router.patch("/fcm-token", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const { fcmToken } = req.body;
  const user = await prisma.user.update({
    where: { firebaseUid },
    data: { fcmToken },
  });
  res.json({ ok: true });
});

// Link caregiver/family to elderly user
router.post("/link", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const { elderlyEmail } = req.body;
  const elderly = await prisma.user.findUnique({ where: { email: elderlyEmail } });
  if (!elderly) { res.status(404).json({ error: "Elderly user not found" }); return; }
  const user = await prisma.user.update({
    where: { firebaseUid },
    data: { linkedElderlyId: elderly.id },
  });
  res.json(user);
});

export default router;
