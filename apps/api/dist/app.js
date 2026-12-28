import express from "express";
import helmet from "helmet";
import healthRoutes from "./routes/health.routes.js";
const app = express();
// Middleware
app.use(helmet());
app.use(express.json());
// Routes
app.use("/api/health", healthRoutes);
// Handle unknown routes
app.use((_req, res) => {
    res.status(404).json({
        error: "Route not found",
    });
});
export default app;
//# sourceMappingURL=app.js.map