import http from "http";
import pg from "pg";

const PORT = Number(process.env.PORT || 3000);

const {
  DB_HOST = "db",
  DB_PORT = "5432",
  DB_USER = "app",
  DB_PASSWORD = "app123",
  DB_NAME = "appdb",
} = process.env;

const pool = new pg.Pool({
  host: DB_HOST,
  port: Number(DB_PORT),
  user: DB_USER,
  password: DB_PASSWORD,
  database: DB_NAME,
});

http
  .createServer(async (req, res) => {
    console.log(`Request: ${req.url}`);

    if (req.url === "/api") {
      res.setHeader("Content-Type", "application/json");

      try {
        const { rows } = await pool.query("SELECT role FROM users LIMIT 1");
        const isAdmin = rows?.[0]?.role === "admin";

        res.writeHead(200);
        res.end(JSON.stringify({ database: true, userAdmin: isAdmin }));
      } catch (err) {
        console.error("Database error:", err);
        res.writeHead(200);
        res.end(JSON.stringify({ database: false, userAdmin: false }));
      }

      return;
    }

    res.writeHead(404);
    res.end("Not Found");
  })
  .listen(PORT, "0.0.0.0", () => {
    console.log(`Server is listening on port ${PORT}`);
  });
