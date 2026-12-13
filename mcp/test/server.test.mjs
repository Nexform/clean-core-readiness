// The server through the MCP client of the SDK, in memory: the tool list, read-only
// annotations, answers as structured content and as text, errors as plain text, both protocol
// eras (2025 initialize, 2026-07-28 discover).
import assert from "node:assert/strict";
import { test } from "node:test";
import { Client } from "@modelcontextprotocol/client";
import { InMemoryTransport } from "@modelcontextprotocol/server";
import { INSTRUCTIONS, createServer } from "../dist/server.js";
import { PACKAGE, SAMPLE, contextOf } from "./helpers.mjs";

const TOOLS = [
  "compare",
  "get_object",
  "impact_by_sap_object",
  "list_exports",
  "list_objects",
  "packages_and_trend",
  "quick_wins",
  "retire_candidates",
  "summary",
];

async function connected(mode) {
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createServer(contextOf([SAMPLE])).connect(serverSide);
  const client = new Client({ name: "test", version: "0" }, mode === "auto" ? { versionNegotiation: { mode: "auto" } } : {});
  await client.connect(clientSide);
  return client;
}

for (const mode of ["legacy", "auto"]) {
  test(`${mode}: nine read-only tools with input and output schemas`, { timeout: 30_000 }, async (t) => {
    const client = await connected(mode);
    t.after(() => client.close());
    const { tools } = await client.listTools();
    assert.deepEqual(tools.map((tool) => tool.name).sort(), TOOLS);
    for (const tool of tools) {
      assert.deepEqual(tool.annotations, { readOnlyHint: true, idempotentHint: true, openWorldHint: false }, tool.name);
      assert.equal(tool.outputSchema?.type, "object", tool.name);
      assert.ok(tool.description.length > 80, tool.name);
    }
    // one type per schema node: some clients refuse a type array such as ["string", "null"]
    const typeArrays = [];
    const walk = (node, path) => {
      if (node !== null && typeof node === "object") {
        if (Array.isArray(node.type)) {
          typeArrays.push(path);
        }
        for (const [key, value] of Object.entries(node)) {
          walk(value, `${path}.${key}`);
        }
      }
    };
    for (const tool of tools) {
      walk(tool.inputSchema, `${tool.name}.input`);
      walk(tool.outputSchema, `${tool.name}.output`);
    }
    assert.deepEqual(typeArrays, []);
    assert.equal(client.getServerVersion().name, "clean-core-readiness");
    assert.equal(client.getServerVersion().version, PACKAGE.version);
    assert.equal(client.getInstructions(), INSTRUCTIONS);
    // the client is told to pass the notice on word for word and not to guess the kind of system
    assert.match(INSTRUCTIONS, /repeat it word for word/);
    assert.match(INSTRUCTIONS, /do not guess what kind of system/);
  });

  test(`${mode}: every tool answers with structured content and the same JSON as text`, { timeout: 30_000 }, async (t) => {
    const client = await connected(mode);
    t.after(() => client.close());
    const calls = [
      ["summary", {}],
      ["list_objects", { level: ["C"], limit: 3 }],
      ["get_object", { type: "CLAS", name: "ZCL_SALES_ORDER" }],
      ["retire_candidates", {}],
      ["quick_wins", {}],
      ["impact_by_sap_object", { sapObject: "VBAK" }],
      ["packages_and_trend", {}],
      ["list_exports", {}],
    ];
    for (const [name, args] of calls) {
      const result = await client.callTool({ name, arguments: args });
      assert.equal(result.isError, undefined, `${name}: ${JSON.stringify(result.content)}`);
      assert.deepEqual(JSON.parse(result.content[0].text), result.structuredContent, name);
    }
    const summary = (await client.callTool({ name: "summary", arguments: {} })).structuredContent;
    assert.equal(summary.basis.run.id, "5A4D504C450000000000000000000001");
    assert.equal(summary.totals.debtScore, 49);
  });

  test(`${mode}: errors come back as plain text`, { timeout: 30_000 }, async (t) => {
    const client = await connected(mode);
    t.after(() => client.close());
    const unknown = await client.callTool({ name: "get_object", arguments: { type: "CLAS", name: "ZCL_NONE" } });
    assert.equal(unknown.isError, true);
    assert.match(unknown.content[0].text, /^Unknown object CLAS ZCL_NONE in clean-core-sample\.json\./);
    const tooMany = await client.callTool({ name: "list_objects", arguments: { limit: 201 } });
    assert.equal(tooMany.isError, true);
    assert.match(tooMany.content[0].text, /limit/);
    const wrongLevel = await client.callTool({ name: "list_objects", arguments: { level: ["E"] } });
    assert.equal(wrongLevel.isError, true);
    const sameExport = await client.callTool({ name: "compare", arguments: { older: "clean-core-sample", newer: "clean-core-sample" } });
    assert.equal(sameExport.isError, true);
    assert.match(sameExport.content[0].text, /name the same export/);
  });
}
