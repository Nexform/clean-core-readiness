// Shared by the tests. They run against the built server in dist/ (npm run build first).
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { after } from "node:test";
import { Authors } from "../dist/authors.js";
import { ExportSet } from "../dist/exports.js";

export const SAMPLE = fileURLToPath(new URL("../../docs/sample/clean-core-sample.json", import.meta.url));
export const SCHEMA_SOURCE = fileURLToPath(new URL("../../docs/schema/clean-core-readiness.schema.json", import.meta.url));
export const SCHEMA_BUILT = fileURLToPath(new URL("../dist/schema/clean-core-readiness.schema.json", import.meta.url));
export const SERVER = fileURLToPath(new URL("../dist/index.js", import.meta.url));
export const PACKAGE = JSON.parse(readFileSync(new URL("../package.json", import.meta.url), "utf8"));

/** A fresh copy of the sample export */
export function sample() {
  return JSON.parse(readFileSync(SAMPLE, "utf8"));
}

/** A folder for the files of one test file, removed after it */
export function tempFolder() {
  const folder = mkdtempSync(join(tmpdir(), "ccr-mcp-"));
  after(() => rmSync(folder, { recursive: true, force: true }));
  return folder;
}

/** Writes an export (an object, or text as it is) and returns its path */
export function writeExport(folder, name, data) {
  const path = join(folder, name);
  writeFileSync(path, typeof data === "string" ? data : JSON.stringify(data));
  return path;
}

/** What the tools read, for these files */
export function contextOf(paths, showAuthors = false) {
  const exports = ExportSet.load(paths);
  return { exports, authors: new Authors(exports.exports, showAuthors) };
}

/** summary.levels counted again from the objects, for exports a test has changed */
export function recountLevels(data) {
  data.summary.levels = ["A", "B", "C", "D"].map((level) => {
    const objects = data.objects.filter((o) => o.level === level);
    const count = (usage) => objects.filter((o) => o.usage === usage).length;
    return {
      level,
      objects: objects.length,
      used: count("USED") + count("DERIVED"),
      derived: count("DERIVED"),
      unknown: count("UNKNOWN"),
      notUsed: count("NOT USED"),
      debtScore: objects.reduce((sum, o) => sum + o.debtScore, 0),
      potentialScore: objects.reduce((sum, o) => sum + o.potentialScore, 0),
    };
  });
  return data;
}

/** The object of an export by type and name */
export function objectOf(data, type, name) {
  return data.objects.find((o) => o.type === type && o.name === name);
}
