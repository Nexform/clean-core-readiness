// The built server as a client starts it: a process on stdio. stdout must carry JSON-RPC only;
// the log goes to stderr; the server ends when stdin closes.
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";
import { setTimeout as sleep } from "node:timers/promises";
import { Client } from "@modelcontextprotocol/client";
import { StdioClientTransport, getDefaultEnvironment } from "@modelcontextprotocol/client/stdio";
import { SAMPLE, SCHEMA_BUILT, SCHEMA_SOURCE, SERVER, tempFolder } from "./helpers.mjs";

// a server that writes anything but JSON-RPC to stdout can leave a client waiting: fail instead
const TIMEOUT = { timeout: 30_000 };

test("the build carries the schema of docs/schema", () => {
  assert.equal(readFileSync(SCHEMA_BUILT, "utf8"), readFileSync(SCHEMA_SOURCE, "utf8"));
});

test("stdio with a 2025 client: JSON-RPC on stdout, the log on stderr, the end with stdin", TIMEOUT, async (t) => {
  const child = spawn(process.execPath, [SERVER], {
    env: { ...process.env, CCR_FILES: SAMPLE, CCR_SHOW_AUTHORS: "" },
    stdio: ["pipe", "pipe", "pipe"],
  });
  t.after(() => child.kill());
  let stdout = "";
  let stderr = "";
  child.stdout.setEncoding("utf8").on("data", (chunk) => (stdout += chunk));
  child.stderr.setEncoding("utf8").on("data", (chunk) => (stderr += chunk));
  const exited = new Promise((resolve) => child.on("exit", (code) => resolve(code)));
  const send = (message) => child.stdin.write(`${JSON.stringify(message)}\n`);
  const lines = () => stdout.split("\n").filter((line) => line.trim() !== "");
  const answerTo = async (id) => {
    for (let wait = 0; wait < 400; wait += 1) {
      const found = lines()
        .map((line) => JSON.parse(line))
        .find((message) => message.id === id);
      if (found !== undefined) {
        return found;
      }
      await sleep(25);
    }
    throw new Error(`no answer to ${id}; stderr: ${stderr}`);
  };

  send({
    jsonrpc: "2.0",
    id: 1,
    method: "initialize",
    params: { protocolVersion: "2025-11-25", capabilities: {}, clientInfo: { name: "test", version: "0" } },
  });
  const initialized = await answerTo(1);
  send({ jsonrpc: "2.0", method: "notifications/initialized" });
  send({ jsonrpc: "2.0", id: 2, method: "tools/list" });
  send({ jsonrpc: "2.0", id: 3, method: "tools/call", params: { name: "summary", arguments: {} } });
  const list = await answerTo(2);
  const call = await answerTo(3);
  child.stdin.end();
  const code = await Promise.race([exited, sleep(10_000).then(() => "still running")]);

  assert.equal(code, 0);
  for (const line of lines()) {
    assert.equal(JSON.parse(line).jsonrpc, "2.0", line);
  }
  assert.equal(initialized.result.protocolVersion, "2025-11-25");
  assert.equal(initialized.result.serverInfo.name, "clean-core-readiness");
  assert.equal(list.result.tools.length, 9);
  assert.equal(call.result.structuredContent.objects, 18);
  assert.match(stderr, /\[clean-core-readiness-mcp\] loaded clean-core-sample\.json: schema version 2, 18 objects/);
  assert.match(stderr, /authors shown as AUTHOR-n/);
});

test("stdio with a 2026-07-28 client of the SDK", TIMEOUT, async (t) => {
  const transport = new StdioClientTransport({
    command: process.execPath,
    args: [SERVER],
    env: { ...getDefaultEnvironment(), CCR_FILES: SAMPLE },
    stderr: "pipe",
  });
  t.after(() => transport.close());
  const client = new Client({ name: "test", version: "0" }, { versionNegotiation: { mode: "auto" } });
  await client.connect(transport);
  const result = await client.callTool({ name: "quick_wins", arguments: {} });
  assert.equal(result.structuredContent.totals.useSuccessor, 2);
});

test("stdio: a file that does not load leaves the server running, and the tools say why", TIMEOUT, async (t) => {
  const missing = join(tempFolder(), "clean-core-missing.json");
  const transport = new StdioClientTransport({
    command: process.execPath,
    args: [SERVER],
    env: { ...getDefaultEnvironment(), CCR_FILES: missing },
    stderr: "pipe",
  });
  let stderr = "";
  transport.stderr.setEncoding("utf8").on("data", (chunk) => (stderr += chunk));
  t.after(() => transport.close());
  const client = new Client({ name: "test", version: "0" });
  await client.connect(transport);
  const result = await client.callTool({ name: "summary", arguments: {} });
  assert.equal(result.isError, true);
  assert.equal(result.content[0].text, `No export is loaded.\n- ${missing}: File not found: ${missing}`);
  const exports = await client.callTool({ name: "list_exports", arguments: {} });
  assert.deepEqual(exports.structuredContent.failed, [{ file: missing, error: `File not found: ${missing}` }]);
  assert.match(stderr, /not loaded: .*clean-core-missing\.json: File not found/);
});
