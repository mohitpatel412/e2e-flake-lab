import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { extname, join, normalize } from "node:path";

const port = Number(process.env.PORT || 4173);
const rootDir = normalize(join(process.cwd(), "web"));

const mimeTypes = {
  ".html": "text/html; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8"
};

function safePath(urlPath) {
  const cleanPath = urlPath.split("?")[0].replace(/^\/+/, "") || "index.html";
  const resolved = normalize(join(rootDir, cleanPath));
  return resolved.startsWith(rootDir) ? resolved : join(rootDir, "index.html");
}

const server = createServer(async (req, res) => {
  try {
    const filePath = safePath(req.url || "/");
    const data = await readFile(filePath);
    const mime = mimeTypes[extname(filePath)] || "application/octet-stream";
    res.writeHead(200, { "Content-Type": mime });
    res.end(data);
  } catch {
    try {
      const fallback = await readFile(join(rootDir, "index.html"));
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
      res.end(fallback);
    } catch {
      res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
      res.end("Not found");
    }
  }
});

server.listen(port, "127.0.0.1", () => {
  console.log(`Dummy app running at http://127.0.0.1:${port}`);
});
