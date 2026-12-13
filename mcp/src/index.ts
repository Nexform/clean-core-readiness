#!/usr/bin/env node
// Starts the server on stdio: reads CCR_FILES and CCR_SHOW_AUTHORS, loads the exports once,
// then serves MCP clients of the 2025 and of the 2026-07-28 protocol.
import { serveStdio } from "@modelcontextprotocol/server/stdio";
import { Authors } from "./authors.js";
import { readConfig } from "./config.js";
import { ExportSet } from "./exports.js";
import { log } from "./log.js";
import { VERSION, createServer } from "./server.js";

const config = readConfig(process.env);
const exports = ExportSet.load(config.paths, config.failures);
for (const failure of exports.failures) {
  log(`not loaded: ${failure.file}: ${failure.error.replace(/\n/g, " ")}`);
}
for (const loaded of exports.exports) {
  log(`loaded ${loaded.file}: schema version ${loaded.data.schemaVersion}, ${loaded.data.objects.length} objects`);
}
log(
  `version ${VERSION}: ${exports.exports.length} export(s) loaded, ${exports.failures.length} failed; authors shown as ` +
    (config.showAuthors ? "user names" : "AUTHOR-n"),
);

const context = { exports, authors: new Authors(exports.exports, config.showAuthors) };
serveStdio(() => createServer(context), { onerror: (error) => log(`error: ${error.message}`) });
