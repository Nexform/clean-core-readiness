// What the server says about files it cannot use, about version 1, about the choice of an
// export, and about the configuration. The files are made here from the sample.
import assert from "node:assert/strict";
import { mkdirSync, utimesSync, writeFileSync } from "node:fs";
import { delimiter, join } from "node:path";
import { test } from "node:test";
import { VERSION_1 } from "../dist/basis.js";
import { readConfig } from "../dist/config.js";
import { ToolError } from "../dist/errors.js";
import { ExportSet } from "../dist/exports.js";
import { getObject } from "../dist/tools/getObject.js";
import { listObjects } from "../dist/tools/listObjects.js";
import { summary } from "../dist/tools/summary.js";
import { SAMPLE, contextOf, sample, tempFolder, writeExport } from "./helpers.mjs";

const folder = tempFolder();

/** The error of the one file that failed */
function loadError(path) {
  const set = ExportSet.load([path]);
  assert.equal(set.exports.length, 0);
  assert.equal(set.failures.length, 1);
  return set.failures[0].error;
}

test("a missing file: the reason, and every tool answers with it", () => {
  const missing = join(folder, "clean-core-missing.json");
  assert.equal(loadError(missing), `File not found: ${missing}`);
  const context = contextOf([missing]);
  assert.throws(
    () => summary(context, {}),
    (error) => error instanceof ToolError && error.message === `No export is loaded.\n- ${missing}: File not found: ${missing}`,
  );
});

test("invalid JSON, and JSON that is not an object", () => {
  assert.match(loadError(writeExport(folder, "broken.json", '{"schemaVersion": 2,')), /^Invalid JSON in broken\.json: /);
  assert.equal(
    loadError(writeExport(folder, "list.json", "[]")),
    "Not an export of Clean Core Readiness: the content of list.json is not a JSON object.",
  );
});

test("the schema check names the path of the failing member", () => {
  const data = sample();
  data.objects[17].usage = "MAYBE";
  delete data.objects[2].findings;
  data.summary.levels[0].level = "E";
  const message = loadError(writeExport(folder, "invalid.json", data));
  assert.equal(
    message,
    [
      "Schema check failed for invalid.json:",
      "  /summary/levels/0/level: must be one of A, B, C, D",
      "  /objects/2/findings: missing",
      "  /objects/17/usage: must be one of USED, DERIVED, UNKNOWN, NOT USED",
    ].join("\n"),
  );
});

test("the schema check shows ten lines at most", () => {
  const data = sample();
  for (const object of data.objects) {
    object.debtScore = -1;
  }
  const lines = loadError(writeExport(folder, "many.json", data)).split("\n");
  assert.equal(lines.length, 12);
  assert.equal(lines.at(-1), "  and 8 more");
});

test("a newer schema version is refused with the reason", () => {
  const data = sample();
  data.schemaVersion = 3;
  assert.equal(
    loadError(writeExport(folder, "version3.json", data)),
    "Unsupported schema version 3 in version3.json: this server reads schema versions 1 and 2. A newer release of the server reads it.",
  );
});

test("version 1: counts only, with the message", () => {
  // release 0.7 wrote no schemaVersion, packages, trend, weights or unused share, and per object
  // no package, author, procedures, findings, entry points or cluster
  const data = sample();
  for (const member of ["schemaVersion", "packages", "packageDepth", "trend"]) {
    delete data[member];
  }
  delete data.summary.debtWeights;
  delete data.summary.unusedShare;
  for (const object of data.objects) {
    for (const member of ["package", "author", "idleProcedures", "findings", "entryPoints", "retireCluster"]) {
      delete object[member];
    }
  }
  const context = contextOf([writeExport(folder, "clean-core-0.7.json", data)]);
  assert.deepEqual(context.exports.failures, []);
  const result = summary(context, {});
  assert.equal(result.basis.schemaVersion, 1);
  assert.deepEqual(result.warnings, [VERSION_1]);
  assert.deepEqual(result.levels.map((l) => [l.level, l.objects, l.used, l.notUsed, l.debtScore]), [
    ["A", 8, 6, 1, 0],
    ["B", 1, 1, 0, 1],
    ["C", 7, 4, 2, 25],
    ["D", 2, 1, 1, 23],
  ]);
  assert.deepEqual([result.cleanCoreShare, result.unusedShare, result.debtWeights, result.packageDepth], [50, 22.2, null, null]);
  assert.equal(result.totals.retireCandidates, 4);
  assert.throws(() => listObjects(context, {}), /schema version 1 \(release 0\.7\) and gives counts only: list_objects cannot read it/);
});

test("version 1 needs objects with type, name, level and usage", () => {
  assert.match(
    loadError(writeExport(folder, "other.json", { objects: [{ type: "CLAS", name: "X" }] })),
    /^Not an export of Clean Core Readiness: other\.json has no schemaVersion/,
  );
});

test("members the server does not know are ignored; a byte order mark is ignored", () => {
  const data = sample();
  data.futureMember = { added: "in a later release" };
  data.objects[0].futureMember = 1;
  const path = writeExport(folder, "future.json", `\uFEFF${JSON.stringify(data)}`);
  const context = contextOf([path]);
  assert.deepEqual(context.exports.failures, []);
  const object = getObject(context, { type: "BDEF", name: "ZC_SALESORDER" }).object;
  assert.equal("futureMember" in object, false);
});

test("counts of summary.levels that differ from the objects give a warning", () => {
  const data = sample();
  data.summary.levels[0].objects = 9;
  const context = contextOf([writeExport(folder, "counts.json", data)]);
  assert.deepEqual(summary(context, {}).warnings, [
    "summary.levels of counts.json does not match its objects (level A objects: 9 in summary.levels, 8 in the objects). " +
      "The tools count from the objects; summary shows summary.levels as the file has it.",
  ]);
});

test("an object listed twice counts once, with a warning", () => {
  const data = sample();
  data.objects.push({ ...data.objects[0] });
  const context = contextOf([writeExport(folder, "twice.json", data)]);
  assert.equal(summary(context, {}).objects, 18);
  assert.equal(summary(context, {}).warnings[0], "twice.json lists an object twice; the first entry counts.");
});

test("warnings about the usage data: less than a year, the checked system itself", () => {
  const data = sample();
  data.usage.days = 200;
  data.usage.system = "DEV + PRD";
  const warnings = summary(contextOf([writeExport(folder, "weak.json", data)]), {}).warnings;
  assert.deepEqual(warnings, [
    "The usage data covers 200 days, less than a year: jobs that run once a year or at year end can be missing, so the Retire list is weak.",
    "The usage data comes from the checked system DEV itself. If DEV is not a production system, its usage says little about production, so the Retire list is weak.",
  ]);
});

test("the choice of an export: newest by default, by file or run ID, unknown, several, failed", () => {
  const sub = join(folder, "choice");
  mkdirSync(sub);
  const older = sample();
  older.createdOn = "2026-11-01";
  older.run.id = "AAAA0000000000000000000000000001";
  const sameDay1 = sample();
  sameDay1.run.id = "AAAA0000000000000000000000000002";
  const sameDay2 = sample();
  sameDay2.run.id = "AAAA0000000000000000000000000002";
  const paths = [
    writeExport(sub, "clean-core-older.json", older),
    writeExport(sub, "clean-core-day-1.json", sameDay1),
    writeExport(sub, "clean-core-day-2.json", sameDay2),
    writeExport(sub, "clean-core-bad.json", "{"),
  ];
  // the same createdOn: the file that changed last is the newest
  utimesSync(paths[1], new Date("2026-12-06T12:00:00Z"), new Date("2026-12-06T12:00:00Z"));
  utimesSync(paths[2], new Date("2026-12-06T10:00:00Z"), new Date("2026-12-06T10:00:00Z"));
  const set = ExportSet.load(paths);
  assert.deepEqual(set.exports.map((e) => e.file), ["clean-core-older.json", "clean-core-day-2.json", "clean-core-day-1.json"]);
  assert.equal(set.choose().file, "clean-core-day-1.json");
  assert.equal(set.choose("CLEAN-CORE-OLDER").file, "clean-core-older.json");
  assert.equal(set.choose("aaaa0000000000000000000000000001").file, "clean-core-older.json");
  assert.throws(() => set.choose("AAAA0000000000000000000000000002"), /fits 2 exports: clean-core-day-2\.json, clean-core-day-1\.json\. Name the file\./);
  assert.throws(() => set.choose("clean-core-bad"), /^Error: The export .*clean-core-bad\.json did not load\. Invalid JSON/);
  assert.throws(() => set.choose("nothing"), /^Error: Unknown export "nothing"\. Loaded: clean-core-older\.json \(run ID AAAA0000000000000000000000000001\)/);
});

test("configuration: files, folders, separators, quotes, authors", () => {
  const sub = join(folder, "config");
  mkdirSync(sub);
  writeFileSync(join(sub, "clean-core-b.json"), "{}");
  writeFileSync(join(sub, "clean-core-a.JSON"), "{}");
  writeFileSync(join(sub, "notes.json"), "{}");
  const empty = join(folder, "empty");
  mkdirSync(empty);

  const config = readConfig({ CCR_FILES: ` "${sub}" ${delimiter}${SAMPLE}${delimiter}${delimiter}${SAMPLE}${delimiter}${empty}` }, folder);
  assert.deepEqual(config.paths, [join(sub, "clean-core-a.JSON"), join(sub, "clean-core-b.json"), SAMPLE]);
  assert.deepEqual(config.failures, [{ file: empty, error: `No clean-core-*.json file in the folder ${empty}` }]);
  assert.equal(config.showAuthors, false);

  assert.deepEqual(readConfig({ CCR_FILES: "clean-core-x.json" }, folder).paths, [join(folder, "clean-core-x.json")]);
  const unset = readConfig({}, folder);
  assert.deepEqual(unset.paths, []);
  assert.match(unset.failures[0].error, /^CCR_FILES is not set/);
  assert.throws(() => new ExportSet([], unset.failures).choose(), /No export is loaded\.\n- CCR_FILES: CCR_FILES is not set/);
  for (const [value, shown] of [["true", true], ["TRUE", true], ["1", true], ["false", false], ["", false]]) {
    assert.equal(readConfig({ CCR_FILES: SAMPLE, CCR_SHOW_AUTHORS: value }).showAuthors, shown, value);
  }
});
