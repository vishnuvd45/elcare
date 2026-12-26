import { Router, Request, Response } from "express";
import { prisma } from "../lib/prisma.js";

const router = Router();

// Send message and get AI response (SSE streaming)
router.post("/", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { message } = req.body;

  // Save user message
  await prisma.chatMessage.create({
    data: { userId: user.id, text: message, role: "user" },
  });

  // Get recent conversation context
  const history = await prisma.chatMessage.findMany({
    where: { userId: user.id },
    orderBy: { createdAt: "desc" },
    take: 20,
  });

  // Build system prompt with health context
  const latestReadings = await prisma.healthReading.findMany({
    where: { userId: user.id },
    orderBy: { timestamp: "desc" },
    take: 10,
  });

  const medications = await prisma.medication.findMany({
    where: { userId: user.id, active: true },
  });

  const systemPrompt = buildHealthContext(user, latestReadings, medications);

  // Set up SSE
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Connection", "keep-alive");

  // Stream AI response
  // In production, this calls OpenAI/Anthropic API with streaming
  // For now, we build a contextual response
  const response = generateHealthResponse(message, systemPrompt, history.reverse());

  // Stream response word by word
  const words = response.split(" ");
  let fullResponse = "";
  for (const word of words) {
    fullResponse += (fullResponse ? " " : "") + word;
    res.write(`data: ${JSON.stringify({ text: word + " " })}\n\n`);
  }
  res.write(`data: [DONE]\n\n`);

  // Save assistant response
  await prisma.chatMessage.create({
    data: { userId: user.id, text: fullResponse, role: "assistant" },
  });

  res.end();
});

// Get chat history
router.get("/history", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  const { limit } = req.query;
  const messages = await prisma.chatMessage.findMany({
    where: { userId: user.id },
    orderBy: { createdAt: "desc" },
    take: Number(limit) || 50,
  });
  res.json(messages.reverse());
});

// Clear chat history
router.delete("/history", async (req: Request, res: Response) => {
  const firebaseUid = (req as any).firebaseUid;
  const user = await prisma.user.findUnique({ where: { firebaseUid } });
  if (!user) { res.status(404).json({ error: "User not found" }); return; }

  await prisma.chatMessage.deleteMany({ where: { userId: user.id } });
  res.json({ ok: true });
});

function buildHealthContext(user: any, readings: any[], medications: any[]): string {
  let ctx = `Patient: ${user.fullName}, Role: ${user.role}.\n`;
  if (readings.length > 0) {
    ctx += "Recent readings: " +
      readings.map((r: any) => `${r.type}: ${r.value}${r.secondaryValue ? "/" + r.secondaryValue : ""} ${r.unit} (${r.status})`).join(", ") + ".\n";
  }
  if (medications.length > 0) {
    ctx += "Active medications: " + medications.map((m: any) => `${m.name} ${m.dosage}`).join(", ") + ".\n";
  }
  return ctx;
}

function generateHealthResponse(message: string, context: string, _history: any[]): string {
  const lower = message.toLowerCase();
  if (lower.includes("emergency") || lower.includes("help") || lower.includes("pain")) {
    return "I understand you may need urgent help. Please use the SOS button to alert your emergency contacts. If this is a medical emergency, call 911 immediately.";
  }
  if (lower.includes("medication") || lower.includes("medicine")) {
    return "I can help you manage your medications. You can view your current medications in the Health tab, and I can remind you when it's time to take them. Would you like to set up a medication reminder?";
  }
  if (lower.includes("heart") || lower.includes("blood pressure") || lower.includes("glucose")) {
    return "Your health vitals are being tracked continuously. Check the Health dashboard for your latest readings and trends. If you notice any concerning changes, please consult your healthcare provider.";
  }
  return "I'm your ElCare health assistant. I can help you with medication reminders, health tracking, connecting with caregivers, and answering general wellness questions. How can I assist you today?";
}

export default router;
