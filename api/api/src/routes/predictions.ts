import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Generate health predictions from recent readings
router.post("/generate", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const types = ["heartRate", "bloodPressure", "glucose", "oxygenSat"];
  const predictions: any[] = [];

  for (const type of types) {
    const readings = await prisma.healthReading.findMany({
      where: { userId: user.id, type },
      orderBy: { timestamp: "desc" },
      take: 30,
    });

    if (readings.length < 5) continue;

    const values = readings.map((r) => r.value).reverse();
    const analysis = analyzetrend(values);

    const prediction = await prisma.healthPrediction.create({
      data: {
        userId: user.id,
        metric: type,
        severity: analysis.severity as any,
        message: analysis.message,
        recommendation: analysis.recommendation,
        confidence: analysis.confidence,
        forecast: analysis.forecast,
      },
    });
    predictions.push(prediction);
  }

  res.json(predictions);
});

// Get latest predictions
router.get("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const predictions = await prisma.healthPrediction.findMany({
    where: { userId: user.id },
    orderBy: { generatedAt: "desc" },
    take: 10,
  });
  res.json(predictions);
});

function analyzetrend(values: number[]) {
  const n = values.length;
  const mean = values.reduce((a, b) => a + b, 0) / n;
  const stdev = Math.sqrt(values.reduce((s, v) => s + (v - mean) ** 2, 0) / n);

  // Simple linear regression for trend
  const xMean = (n - 1) / 2;
  let num = 0, den = 0;
  for (let i = 0; i < n; i++) {
    num += (i - xMean) * (values[i] - mean);
    den += (i - xMean) ** 2;
  }
  const slope = den !== 0 ? num / den : 0;

  // Forecast next 5 values
  const forecast = Array.from({ length: 5 }, (_, i) => +(mean + slope * (n + i)).toFixed(1));

  const isRising = slope > stdev * 0.1;
  const isFalling = slope < -stdev * 0.1;
  const latest = values[n - 1];
  const zScore = stdev > 0 ? Math.abs(latest - mean) / stdev : 0;

  let severity = "info";
  let message = "Values are stable and within normal range.";
  let recommendation = "Continue monitoring. Keep up your current routine.";

  if (zScore > 2) {
    severity = "critical";
    message = `Recent reading significantly deviates from your average (${mean.toFixed(0)} ± ${stdev.toFixed(0)}).`;
    recommendation = "Contact your healthcare provider for a check-up.";
  } else if (isRising) {
    severity = "warning";
    message = `Values show an upward trend over recent readings.`;
    recommendation = "Monitor more frequently and discuss with your care team.";
  } else if (isFalling) {
    severity = "warning";
    message = `Values show a downward trend over recent readings.`;
    recommendation = "Review your medications and lifestyle with your provider.";
  }

  return { severity, message, recommendation, confidence: Math.min(0.95, 0.5 + n * 0.015), forecast };
}

export default router;
