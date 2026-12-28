import { Router } from "express";
import type { Request, Response } from "express";

const router = Router();

router.get("/", (_req: Request, res: Response) => {
  res.status(200).json({
    status: "ok",
    service: "ungatekept-api",
    message: "Ungatekept API is running!",
    timestamp: new Date().toISOString(),
  });
});

export default router;