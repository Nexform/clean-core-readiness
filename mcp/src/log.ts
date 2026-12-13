// stdout carries the MCP messages and nothing else: everything the server has to say for
// people goes to stderr, which MCP clients show in their logs.

/** Writes one line to stderr. */
export function log(message: string): void {
  process.stderr.write(`[clean-core-readiness-mcp] ${message}\n`);
}
