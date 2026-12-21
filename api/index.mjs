// Serve the existing Express routes behind the public /api prefix.
let app;

export default async function handler(req, res) {
  if (req.url === "/api" || req.url.startsWith("/api/") || req.url.startsWith("/api?")) {
    req.url = req.url.slice(4) || "/";
  }
  const url = new URL(req.url, "http://localhost");
  if (url.pathname === "/" && url.searchParams.has("path")) {
    url.pathname = "/" + url.searchParams.get("path");
    url.searchParams.delete("path");
    req.url = url.pathname + url.search;
  }
  if (!process.env.DATABASE_URL || !process.env.JWT_SECRET) {
    return res.status(503).json({ error: { message: "API configuration missing" } });
  }
  if (!app) {
    process.env.API_BASE_PATH = "/api";
    const host = process.env.VERCEL_ENV === "production"
      ? process.env.VERCEL_PROJECT_PRODUCTION_URL : process.env.VERCEL_URL;
    if (!process.env.WEB_ORIGIN && host) process.env.WEB_ORIGIN = "https://" + host;
    if (process.env.S3_REGION) process.env.AWS_REGION = process.env.S3_REGION;
    if (process.env.S3_ACCESS_KEY_ID && process.env.S3_SECRET_ACCESS_KEY) {
      process.env.AWS_ACCESS_KEY_ID = process.env.S3_ACCESS_KEY_ID;
      process.env.AWS_SECRET_ACCESS_KEY = process.env.S3_SECRET_ACCESS_KEY;
    }
    const { createApp } = await import("../apps/web/api/dist/app.js");
    app = createApp();
  }
  if (url.pathname === "/health") return res.status(200).json({ status: "ok" });
  return app(req, res);
}
