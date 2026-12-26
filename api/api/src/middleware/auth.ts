import { Request, Response, NextFunction } from "express";

// Firebase Admin token verification middleware
// In production, use firebase-admin to verify ID tokens
// For now, we extract the Firebase UID from the Authorization header
export function authMiddleware(req: Request, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith("Bearer ")) {
    res.status(401).json({ error: "Missing or invalid authorization header" });
    return;
  }

  const token = authHeader.slice(7);

  // In production: verify with firebase-admin
  // const decoded = await admin.auth().verifyIdToken(token);
  // For development, we pass the Firebase UID directly
  (req as any).firebaseUid = token;
  next();
}
