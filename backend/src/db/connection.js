import pkg from "pg";
const { Pool } = pkg;

const pool = new Pool({
  user: process.env.DB_USER || "william",
  host: process.env.DB_HOST || "localhost",
  database: process.env.DB_NAME || "red_de_cuidado",
  password: process.env.DB_PASS || "12345",
  port: Number(process.env.DB_PORT) || 5432,
});

// Export named and default so any import style works
export { pool };
export default pool;
