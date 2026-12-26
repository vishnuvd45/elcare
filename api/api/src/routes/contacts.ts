import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Add emergency contact
router.post("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { name, relationship, phone, email, isPrimary } = req.body;
  const contact = await prisma.emergencyContact.create({
    data: { userId: user.id, name, relationship, phone, email, isPrimary: isPrimary || false },
  });
  res.status(201).json(contact);
});

// List emergency contacts
router.get("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const contacts = await prisma.emergencyContact.findMany({
    where: { userId: user.id },
    orderBy: [{ isPrimary: "desc" }, { createdAt: "asc" }],
  });
  res.json(contacts);
});

// Update contact
router.patch("/:id", async (req: Request, res: Response) => {
  const { id } = req.params;
  const contact = await prisma.emergencyContact.update({ where: { id }, data: req.body });
  res.json(contact);
});

// Delete contact
router.delete("/:id", async (req: Request, res: Response) => {
  const { id } = req.params;
  await prisma.emergencyContact.delete({ where: { id } });
  res.json({ ok: true });
});

export default router;
