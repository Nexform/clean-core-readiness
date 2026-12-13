// A synthetic export of 10,000 objects, made here and never committed: speed, paging, every
// filter and order, and the figures of the tools against counts made here independently.
import assert from "node:assert/strict";
import { test } from "node:test";
import { performance } from "node:perf_hooks";
import { compare } from "../dist/tools/compare.js";
import { impact } from "../dist/tools/impact.js";
import { listObjects } from "../dist/tools/listObjects.js";
import { quickWins } from "../dist/tools/quickWins.js";
import { retireCandidates } from "../dist/tools/retireCandidates.js";
import { summary } from "../dist/tools/summary.js";
import { contextOf, tempFolder, writeExport } from "./helpers.mjs";
import { syntheticExport } from "./synthetic.mjs";

const SIZE = 10_000;
// generous bounds: the test fails on a real slowdown, not on a slow CI machine
const LOAD_BOUND_MS = 15_000;
const CALL_BOUND_MS = 3_000;

const folder = tempFolder();
const data = syntheticExport(SIZE);
const path = writeExport(folder, "clean-core-synthetic.json", data);

const loadStart = performance.now();
const context = contextOf([path]);
const loadTime = performance.now() - loadStart;
console.log(`synthetic export: ${SIZE} objects loaded in ${loadTime.toFixed(0)} ms`);

const objects = data.objects;
const isRetire = (o) => o.proposal.startsWith("RETIRE") && o.usage === "NOT USED";
const inUse = (o) => o.usage === "USED" || o.usage === "DERIVED";

/** Runs a tool and fails above the bound */
function timed(name, run) {
  const start = performance.now();
  const result = run();
  const time = performance.now() - start;
  console.log(`  ${name}: ${time.toFixed(1)} ms`);
  assert.ok(time < CALL_BOUND_MS, `${name} took ${time} ms`);
  return result;
}

/** Every page of list_objects with the largest limit */
function allPages(input) {
  const rows = [];
  for (let offset = 0; ; offset += 200) {
    const page = listObjects(context, { ...input, limit: 200, offset });
    rows.push(...page.objects);
    if (page.objects.length < 200) {
      return { total: page.total, rows };
    }
  }
}

test("the synthetic export passes the schema and loads in time", () => {
  assert.deepEqual(context.exports.failures, []);
  assert.deepEqual(context.exports.exports[0].loadWarnings, []);
  assert.equal(context.exports.exports[0].data.objects.length, SIZE);
  assert.ok(loadTime < LOAD_BOUND_MS, `loading took ${loadTime} ms`);
});

test("summary: the totals of 10,000 objects", () => {
  const result = timed("summary", () => summary(context, {}));
  assert.equal(result.objects, SIZE);
  assert.equal(result.totals.inUse, objects.filter(inUse).length);
  assert.equal(result.totals.notUsed, objects.filter((o) => o.usage === "NOT USED").length);
  assert.equal(result.totals.retireCandidates, objects.filter(isRetire).length);
  assert.equal(result.totals.debtScore, objects.reduce((sum, o) => sum + o.debtScore, 0));
  assert.equal(result.nextSteps.reduce((sum, s) => sum + s.objects, 0), SIZE);
});

test("list_objects: every page together holds every object once, by debt score", () => {
  const { total, rows } = timed("list_objects, all pages", () => allPages({}));
  assert.equal(total, SIZE);
  assert.equal(rows.length, SIZE);
  assert.equal(new Set(rows.map((r) => `${r.type} ${r.name}`)).size, SIZE);
  for (let i = 1; i < rows.length; i += 1) {
    const [a, b] = [rows[i - 1], rows[i]];
    assert.ok(a.debtScore >= b.debtScore);
    // equal debt: by type, then name (the synthetic file is in the order it was made, not sorted)
    if (a.debtScore === b.debtScore) {
      assert.ok(a.type < b.type || (a.type === b.type && a.name < b.name), `${a.type} ${a.name} before ${b.type} ${b.name}`);
    }
  }
});

test("list_objects: limit, offset past the end", () => {
  assert.equal(listObjects(context, { limit: 500 }).objects.length, 200);
  assert.equal(listObjects(context, { limit: 500 }).limit, 200);
  const past = listObjects(context, { offset: SIZE + 5 });
  assert.deepEqual([past.total, past.objects.length], [SIZE, 0]);
});

test("list_objects: each filter gives the count made here", () => {
  const cases = [
    [{ level: ["D"] }, (o) => o.level === "D"],
    [{ usage: ["UNKNOWN"] }, (o) => o.usage === "UNKNOWN"],
    [{ level: ["C", "D"], usage: ["USED", "DERIVED"] }, (o) => ["C", "D"].includes(o.level) && inUse(o)],
    [{ proposal: ["RETIRE WITH BDEF"] }, (o) => o.proposal === "RETIRE WITH BDEF"],
    [{ nextStep: ["USE SUCCESSOR"] }, (o) => o.nextStep === "USE SUCCESSOR"],
    [{ type: ["FUGR", "prog"] }, (o) => o.type === "FUGR" || o.type === "PROG"],
    [{ package: "ZSYN_1?" }, (o) => /^ZSYN_1.$/.test(o.package)],
    [{ name: "*_SYN_00*" }, (o) => /_SYN_00/.test(o.name)],
    [{ upgradeRisk: true }, (o) => o.findingsUpgrade > 0],
    [{ upgradeRisk: false, level: ["B"] }, (o) => o.findingsUpgrade === 0 && o.level === "B"],
  ];
  for (const [input, expected] of cases) {
    const count = objects.filter(expected).length;
    assert.ok(count > 0, `no synthetic object for ${JSON.stringify(input)}`);
    assert.equal(listObjects(context, input).total, count, JSON.stringify(input));
  }
  // authors are numbered by first appearance in the file
  const firstAuthor = objects[0].author;
  assert.equal(listObjects(context, { author: "AUTHOR-1" }).total, objects.filter((o) => o.author === firstAuthor).length);
});

test("list_objects: the other orders", () => {
  for (const [sort, inOrder] of [
    ["potentialScore", (a, b) => a.potentialScore >= b.potentialScore],
    ["executions", (a, b) => a.executions >= b.executions],
    ["name", (a, b) => a.name <= b.name],
  ]) {
    const rows = listObjects(context, { sort, limit: 200 }).objects;
    for (let i = 1; i < rows.length; i += 1) {
      assert.ok(inOrder(rows[i - 1], rows[i]), `${sort} at ${i}`);
    }
  }
});

test("retire_candidates: every candidate once, clusters whole across packages", () => {
  const first = timed("retire_candidates", () => retireCandidates(context, {}));
  const packages = [];
  for (let offset = 0; offset < first.totals.packages; offset += 100) {
    packages.push(...retireCandidates(context, { limit: 100, offset }).packages);
  }
  assert.equal(packages.length, first.totals.packages);
  const listed = packages.flatMap((p) => [...p.clusters.flatMap((c) => c.objects), ...p.single]);
  const expected = objects.filter(isRetire);
  assert.equal(first.totals.objects, expected.length);
  assert.equal(listed.length, expected.length);
  assert.equal(new Set(listed.map((r) => r.name)).size, expected.length);

  const clusters = packages.flatMap((p) => p.clusters);
  assert.equal(new Set(clusters.map((c) => c.retireCluster)).size, clusters.length);
  for (const cluster of clusters) {
    const members = expected.filter((o) => o.retireCluster === cluster.retireCluster);
    assert.deepEqual(cluster.objects.map((r) => r.name).sort(), members.map((o) => o.name).sort());
  }
  assert.ok(
    clusters.some((c) => new Set(c.objects.map((r) => r.package)).size > 1),
    "the synthetic data has a cluster across packages",
  );
  assert.equal(first.packages.length, 20);
  assert.ok(first.packages.every((p, i) => i === 0 || first.packages[i - 1].candidates >= p.candidates));
});

test("quick_wins: in use only, delete procedure before use successor", () => {
  const result = timed("quick_wins", () => quickWins(context, { limit: 200 }));
  const wins = objects.filter((o) => inUse(o) && ["DELETE PROCEDURE", "USE SUCCESSOR"].includes(o.nextStep));
  assert.equal(result.total, wins.length);
  assert.equal(result.totals.deleteProcedure, wins.filter((o) => o.nextStep === "DELETE PROCEDURE").length);
  assert.ok(result.totals.deleteProcedure > 200, "the first page holds delete procedure only");
  assert.equal(result.useSuccessor.length, 0);
  const last = quickWins(context, { limit: 200, offset: result.totals.deleteProcedure - 1 });
  assert.equal(last.deleteProcedure.length, 1);
  assert.ok(last.useSuccessor.length > 0);
  assert.ok(last.useSuccessor.every((row) => row.successors.length > 0));
  assert.deepEqual(result.warnings, []);
});

test("impact_by_sap_object: every finding counted once, in use first", () => {
  const result = timed("impact_by_sap_object", () => impact(context, { limit: 200 }));
  const findings = objects.flatMap((o) => o.findings);
  const weights = { B: 1, C: 3, D: 10 };
  assert.equal(result.total, new Set(findings.map((f) => `${f.sapObjectType} ${f.sapObject}`)).size);
  assert.equal(result.rows.reduce((sum, r) => sum + r.findings, 0), findings.length);
  assert.equal(result.rows.reduce((sum, r) => sum + r.debtScore, 0), findings.reduce((sum, f) => sum + weights[f.level], 0));
  for (let i = 1; i < result.rows.length; i += 1) {
    const [a, b] = [result.rows[i - 1], result.rows[i]];
    assert.ok(a.objectsInUse > b.objectsInUse || (a.objectsInUse === b.objectsInUse && a.debtScore >= b.debtScore));
  }
  const byDebt = impact(context, { sort: "debtScore", limit: 200 }).rows;
  for (let i = 1; i < byDebt.length; i += 1) {
    assert.ok(byDebt[i - 1].debtScore >= byDebt[i].debtScore);
  }
  const noSapObject = result.rows.find((r) => r.sapObject === "");
  assert.ok(noSapObject !== undefined, "findings that name no SAP object form one row");
  const one = impact(context, { sapObject: "SAPTAB3" });
  const users = objects.filter((o) => o.findings.some((f) => f.sapObject === "SAPTAB3"));
  assert.equal(one.total, 1);
  assert.equal(one.users.length, users.length);
  assert.equal(one.rows[0].objectsInUse, users.filter(inUse).length);
  assert.equal(one.rows[0].successor, "I_SAPVIEW3");
  assert.deepEqual(result.warnings, []);
});

test("compare: an export with a copy of itself is the same everywhere", () => {
  const copy = { ...data, run: { ...data.run, id: "53594E5448455449430000000000000B" }, createdOn: "2026-12-11" };
  const copyPath = writeExport(folder, "clean-core-synthetic-copy.json", copy);
  const both = contextOf([path, copyPath]);
  const result = timed("compare", () => compare(both, { older: "clean-core-synthetic", newer: "clean-core-synthetic-copy" }));
  assert.deepEqual(
    [result.totals.compared, result.totals.same, result.totals.findingsNew, result.totals.findingsFixed, result.total],
    [SIZE, SIZE, 0, 0, 0],
  );
});
