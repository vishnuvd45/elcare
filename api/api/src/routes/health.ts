import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Record a health reading
router.post("/readings", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { type, value, secondaryValue, unit, source } = req.body;

  // Auto-determine status based on reading type and value
  let status = "normal";
  if (type === "heartRate") {
    if (value < 50 || value > 120) status = "critical";
    else if (value < 60 || value > 100) status = "warning";
  } else if (type === "glucose") {
    if (value < 54 || value > 250) status = "critical";
    else if (value < 70 || value > 180) status = "warning";
  } else if (type === "oxygenSat") {
    if (value < 90) status = "critical";
    else if (value < 95) status = "warning";
  }

  const reading = await prisma.healthReading.create({
    data: { userId: user.id, type, value, secondaryValue, unit, source: source || "manual", status },
  });
  res.status(201).json(reading);
});

// Get readings (with optional type filter and date range)
router.get("/readings", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { type, from, to, limit } = req.query;
  const where: any = { userId: user.id };
  if (type) where.type = type;
  if (from || to) {
    where.timestamp = {};
    if (from) where.timestamp.gte = new Date(from as string);
    if (to) where.timestamp.lte = new Date(to as string);
  }

  const readings = await prisma.healthReading.findMany({
    where,
    orderBy: { timestamp: "desc" },
    take: Number(limit) || 50,
  });
  res.json(readings);
});

// Get latest reading per type
router.get("/readings/latest", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const types = ["heartRate", "bloodPressure", "glucose", "oxygenSat", "steps", "sleep"];
  const latest: Record<string, any> = {};

  for (const t of types) {
    const reading = await prisma.healthReading.findFirst({
      where: { userId: user.id, type: t },
      orderBy: { timestamp: "desc" },
    });
    if (reading) latest[t] = reading;
  }
  res.json(latest);
});

// Batch upload readings (from wearables sync)
router.post("/readings/batch", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { readings } = req.body;
  if (!Array.isArray(readings)) { res.status(400).json({ error: "readings must be an array" }); return; }

  const created = await prisma.healthReading.createMany({
    data: readings.map((r: any) => ({
      userId: user.id,
      type: r.type,
      value: r.value,
      secondaryValue: r.secondaryValue,
      unit: r.unit,
      source: r.source || "wearable",
      status: r.status || "normal",
      timestamp: r.timestamp ? new Date(r.timestamp) : new Date(),
    })),
  });
  res.status(201).json({ count: created.count });
});

export default router;
