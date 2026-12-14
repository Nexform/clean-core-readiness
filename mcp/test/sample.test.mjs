// Every tool on docs/sample/clean-core-sample.json. The expected values are taken from the sample.
// When a change of the rules rebuilds the sample (npm run sample), this test fails until it is
// updated: server and report stay in step.
import assert from "node:assert/strict";
import { test } from "node:test";
import { RETIRE_NOTICE } from "../dist/basis.js";
import { ToolError } from "../dist/errors.js";
import { getObject } from "../dist/tools/getObject.js";
import { impact } from "../dist/tools/impact.js";
import { listExports } from "../dist/tools/listExports.js";
import { listObjects } from "../dist/tools/listObjects.js";
import { packagesAndTrend } from "../dist/tools/packagesAndTrend.js";
import { quickWins } from "../dist/tools/quickWins.js";
import { retireCandidates } from "../dist/tools/retireCandidates.js";
import { summary } from "../dist/tools/summary.js";
import { SAMPLE, contextOf, sample, tempFolder, writeExport } from "./helpers.mjs";

const context = contextOf([SAMPLE]);
const names = (rows) => rows.map((row) => `${row.type} ${row.name}`);

test("the sample loads without warnings", () => {
  assert.equal(context.exports.failures.length, 0);
  assert.equal(context.exports.exports.length, 1);
  assert.deepEqual(context.exports.exports[0].loadWarnings, []);
});

test("summary: basis, shares, weights and the lines per level of the sample", () => {
  const result = summary(context, {});
  assert.deepEqual(result.basis, {
    export: "clean-core-sample.json",
    schemaVersion: 2,
    toolVersion: "1.1.0",
    createdOn: "2026-12-06",
    run: { title: "Sample run (synthetic data)", id: "5A4D504C450000000000000000000001", checkedSystem: "DEV" },
    usage: { description: "Production, snapshot", system: "PRD", from: "2025-12-01", to: "2026-11-30", days: 365 },
  });
  assert.deepEqual(result.warnings, []);
  assert.equal(result.objects, 18);
  assert.equal(result.cleanCoreShare, 50);
  assert.equal(result.unusedShare, 22.2);
  assert.deepEqual(result.debtWeights, { b: 1, c: 3, d: 10 });
  assert.deepEqual(
    result.levels.map((l) => [l.level, l.objects, l.used, l.derived, l.unknown, l.notUsed, l.debtScore, l.potentialScore]),
    [
      ["A", 8, 6, 5, 1, 1, 0, 0],
      ["B", 1, 1, 0, 0, 0, 1, 0],
      ["C", 7, 4, 2, 1, 2, 25, 9],
      ["D", 2, 1, 0, 0, 1, 23, 0],
    ],
  );
  assert.deepEqual(result.totals, {
    inUse: 12,
    derived: 7,
    unknown: 2,
    notUsed: 4,
    debtScore: 49,
    potentialScore: 9,
    retireCandidates: 4,
  });
  assert.deepEqual(
    result.nextSteps.map((s) => [s.nextStep, s.objects]),
    [
      ["RETIRE", 4],
      ["DELETE PROCEDURE", 1],
      ["USE SUCCESSOR", 2],
      ["REMEDIATE", 3],
      ["NONE", 8],
    ],
  );
  assert.equal(result.packageDepth, 0);
});

test("list_objects: by debt score, ties by type and name", () => {
  const result = listObjects(context, { limit: 200 });
  assert.equal(result.total, 18);
  assert.deepEqual(names(result.objects).slice(0, 10), [
    "CLAS ZCL_SALES_PRICING",
    "CLAS ZCL_SALES_OLD_EXPORT",
    "CLAS ZCL_SALES_ORDER",
    "CLAS ZCL_SALES_LEGACY_API",
    "CLAS ZCL_SALES_TEST_HELPER",
    "CLAS ZCL_SALES_TOTALS_AMDP",
    "DDLS ZI_SALESARCHIVE",
    "DDLS ZR_SALESORDER",
    "PROG ZSALES_OLD_EXPORT",
    "FUGR ZSALES_RFC",
  ]);
  assert.equal(result.notice, RETIRE_NOTICE);
  assert.deepEqual(result.warnings, [RETIRE_NOTICE]);
  assert.deepEqual(result.objects[0], {
    type: "CLAS",
    name: "ZCL_SALES_PRICING",
    level: "D",
    findingsB: 0,
    findingsC: 1,
    findingsD: 1,
    findingsUpgrade: 0,
    debtScore: 13,
    potentialScore: 0,
    usage: "USED",
    executions: 12044,
    lastUsed: "2026-11-30",
    proposal: "REMEDIATE FIRST",
    nextStep: "REMEDIATE",
    relatedBy: "",
    relatedObject: "",
    package: "ZSALES",
    author: "AUTHOR-1",
  });
});

test("list_objects: filters", () => {
  const filtered = (input) => names(listObjects(context, { limit: 200, ...input }).objects);
  assert.deepEqual(filtered({ usage: ["NOT USED"] }), [
    "CLAS ZCL_SALES_OLD_EXPORT",
    "CLAS ZCL_SALES_TEST_HELPER",
    "PROG ZSALES_OLD_EXPORT",
    "PROG ZSALES_CLEANUP_2019",
  ]);
  assert.deepEqual(filtered({ usage: ["UNKNOWN"] }), ["DDLS ZI_SALESARCHIVE", "DDLS ZI_SALESCUSTOMER"]);
  assert.deepEqual(filtered({ level: ["C", "D"], usage: ["USED", "DERIVED"] }), [
    "CLAS ZCL_SALES_PRICING",
    "CLAS ZCL_SALES_ORDER",
    "CLAS ZCL_SALES_LEGACY_API",
    "CLAS ZCL_SALES_TOTALS_AMDP",
    "DDLS ZR_SALESORDER",
  ]);
  assert.equal(filtered({ package: "zsales_leg*" }).length, 4);
  assert.deepEqual(filtered({ name: "ZI_*", sort: "name" }), ["DDLS ZI_SALESARCHIVE", "DDLS ZI_SALESCUSTOMER", "DDLS ZI_SALESORDER"]);
  assert.equal(filtered({ type: ["ddls"] }).length, 6);
  assert.deepEqual(filtered({ nextStep: ["DELETE PROCEDURE"] }), ["CLAS ZCL_SALES_LEGACY_API"]);
  assert.deepEqual(filtered({ proposal: ["REMEDIATE FIRST"] }), ["CLAS ZCL_SALES_PRICING"]);
  assert.equal(filtered({ author: "AUTHOR-2" }).length, 4);
  assert.equal(filtered({ author: "author-1" }).length, 14);
  assert.equal(filtered({ upgradeRisk: true }).length, 0);
  assert.equal(filtered({ upgradeRisk: false }).length, 18);
  // an empty list filters nothing
  assert.equal(filtered({ level: [] }).length, 18);
});

test("list_objects: the other orders", () => {
  const order = (sort) => names(listObjects(context, { sort, limit: 5 }).objects);
  assert.deepEqual(order("executions"), [
    "CLAS ZCL_SALES_ORDER",
    "CLAS ZCL_SALES_PRICING",
    "CLAS ZBP_C_SALESORDER",
    "FUGR ZSALES_RFC",
    "CLAS ZCL_SALES_LEGACY_API",
  ]);
  assert.deepEqual(order("potentialScore").slice(0, 2), ["CLAS ZCL_SALES_ORDER", "DDLS ZR_SALESORDER"]);
  // character order as ABAP sorts: "L" comes before "_"; the same name sorts by type
  const byName = names(listObjects(context, { sort: "name", limit: 200 }).objects);
  assert.deepEqual(byName.slice(0, 2), ["CLAS ZBP_C_SALESORDER", "CLAS ZCL_SALES_LEGACY_API"]);
  assert.ok(byName.indexOf("BDEF ZC_SALESORDER") + 1 === byName.indexOf("DDLS ZC_SALESORDER"));
});

test("list_objects: paging", () => {
  const page = listObjects(context, { limit: 5, offset: 15 });
  assert.deepEqual([page.total, page.offset, page.limit, page.objects.length], [18, 15, 5, 3]);
  assert.equal(listObjects(context, { offset: 30 }).objects.length, 0);
  assert.equal(listObjects(context, {}).limit, 50);
  // a page without a Retire proposal carries no notice
  const noRetire = listObjects(context, { level: ["A"], usage: ["USED"] });
  assert.equal(noRetire.notice, undefined);
  assert.deepEqual(noRetire.warnings, []);
});

test("list_objects and the other tools show user names only when asked", () => {
  const named = contextOf([SAMPLE], true);
  const rows = listObjects(named, { author: "dev_ben", limit: 200 }).objects;
  assert.equal(rows.length, 4);
  assert.ok(rows.every((row) => row.author === "DEV_BEN"));
  assert.equal(listObjects(context, { author: "DEV_BEN" }).total, 0);
  assert.equal(listExports(named).authors, "user names");
  assert.equal(listExports(context).authors, "pseudonyms");
});

test("pseudonyms follow the files from the oldest, then the order of the objects", () => {
  const folder = tempFolder();
  const older = sample();
  older.createdOn = "2026-11-01";
  older.run.id = "5A4D504C450000000000000000000000";
  older.objects[0].author = "DEV_CARL";
  const paths = [SAMPLE, writeExport(folder, "clean-core-older.json", older)];
  const both = contextOf(paths);
  assert.equal(both.authors.shown("DEV_CARL"), "AUTHOR-1");
  assert.equal(both.authors.shown("DEV_ANNA"), "AUTHOR-2");
  assert.equal(both.authors.shown("DEV_BEN"), "AUTHOR-3");
  assert.equal(contextOf([...paths].reverse()).authors.shown("DEV_BEN"), "AUTHOR-3");
  assert.equal(context.authors.shown("DEV_ANNA"), "AUTHOR-1");
  assert.equal(context.authors.shown("DEV_BEN"), "AUTHOR-2");
});

test("get_object: every member, case of type and name does not matter", () => {
  const result = getObject(context, { type: "clas", name: "zcl_sales_order" });
  const object = result.object;
  assert.equal(object.name, "ZCL_SALES_ORDER");
  assert.equal(object.author, "AUTHOR-1");
  assert.equal(object.findingsSuccessor, 2);
  assert.equal(object.retireCluster, 0);
  assert.deepEqual(
    object.findings.map((f) => [f.code, f.line, f.sapObjectType, f.sapObject, f.successor]),
    [
      ["INTRNL_SUC", 14, "TABL", "VBAK", "I_SALESDOCUMENT"],
      ["INTRNL_SUC", 31, "TABL", "VBAP", "I_SALESDOCUMENTITEM"],
    ],
  );
  assert.deepEqual(
    object.entryPoints.map((e) => [e.type, e.name, e.executions]),
    [
      ["4", "/SAP/OPU/ODATA4/SAP/ZUI_SALESORDER_O4/SRVD", 31200],
      ["T", "ZSALES_MONITOR", 14010],
      ["S", "ZSALES_RECALCULATE", 600],
    ],
  );
  // the sample lists two of its three findings: the counts give one at level B as well
  assert.deepEqual(result.warnings, ["findings[] lists 2 of the findings that the counts of this object give (3)."]);
  assert.equal(result.notice, undefined);
  assert.equal(Object.keys(object).length, 24);
});

test("get_object: procedures that never ran, a Retire notice, unknown objects", () => {
  const legacy = getObject(context, { type: "CLAS", name: "ZCL_SALES_LEGACY_API" });
  assert.deepEqual(legacy.object.idleProcedures, ["ZCL_SALES_LEGACY_API=>EXPORT_TO_FILE"]);
  assert.deepEqual(legacy.warnings, []);
  const retire = getObject(context, { type: "PROG", name: "ZSALES_OLD_EXPORT" });
  assert.equal(retire.notice, RETIRE_NOTICE);
  assert.deepEqual(retire.warnings, [
    RETIRE_NOTICE,
    "findings[] lists 0 of the findings that the counts of this object give (1).",
  ]);
  assert.throws(
    () => getObject(context, { type: "PROG", name: "ZC_SALESORDER" }),
    (error) =>
      error instanceof ToolError &&
      error.message === "Unknown object PROG ZC_SALESORDER in clean-core-sample.json. The export has BDEF ZC_SALESORDER, DDLS ZC_SALESORDER.",
  );
  assert.throws(() => getObject(context, { type: "CLAS", name: "ZCL_NONE" }), /list_objects with a name pattern/);
});

test("retire_candidates: the notice also when no object is a candidate", () => {
  const result = retireCandidates(context, { package: "ZNONE*" });
  assert.equal(result.totals.objects, 0);
  assert.equal(result.notice, RETIRE_NOTICE);
  // clients pass warnings on: the notice is the first one
  assert.deepEqual(result.warnings, [RETIRE_NOTICE]);
});

test("retire_candidates: by package, the cluster together, the notice", () => {
  const result = retireCandidates(context, {});
  assert.equal(result.notice, RETIRE_NOTICE);
  assert.deepEqual(result.totals, {
    objects: 4,
    packages: 2,
    clusters: 1,
    proposals: [
      { proposal: "RETIRE", objects: 4 },
      { proposal: "RETIRE WITH BDEF", objects: 0 },
      { proposal: "RETIRE WITH ENHO", objects: 0 },
    ],
  });
  const [legacy, sales] = result.packages;
  assert.equal(legacy.package, "ZSALES_LEGACY");
  assert.equal(legacy.candidates, 3);
  assert.deepEqual(legacy.clusters.map((c) => [c.retireCluster, names(c.objects)]), [
    [1, ["CLAS ZCL_SALES_OLD_EXPORT", "PROG ZSALES_OLD_EXPORT"]],
  ]);
  assert.deepEqual(names(legacy.single), ["PROG ZSALES_CLEANUP_2019"]);
  assert.ok([...legacy.clusters[0].objects, ...legacy.single].every((row) => row.author === "AUTHOR-2"));
  assert.equal(sales.package, "ZSALES");
  assert.deepEqual(sales.single.map((row) => [row.name, row.relatedBy, row.relatedObject]), [
    ["ZCL_SALES_TEST_HELPER", "LOCAL REFERRER", "ZTEST_SALES_HELPER"],
  ]);
  const filtered = retireCandidates(context, { package: "ZSALES" });
  assert.deepEqual(filtered.packages.map((p) => p.package), ["ZSALES"]);
  assert.equal(filtered.totals.objects, 1);
});

test("quick_wins: delete procedure first, then use successor", () => {
  const result = quickWins(context, {});
  assert.deepEqual(result.totals, { deleteProcedure: 1, useSuccessor: 2 });
  assert.equal(result.total, 3);
  assert.deepEqual(result.deleteProcedure, [
    {
      type: "CLAS",
      name: "ZCL_SALES_LEGACY_API",
      level: "C",
      usage: "USED",
      executions: 96,
      debtScore: 3,
      findingsNeverRan: 1,
      idleProcedures: ["ZCL_SALES_LEGACY_API=>EXPORT_TO_FILE"],
      package: "ZSALES_LEGACY",
    },
  ]);
  assert.deepEqual(
    result.useSuccessor.map((row) => [row.name, row.usage, row.debtScore, row.potentialScore, row.successors.map((s) => `${s.sapObject}>${s.successor}`)]),
    [
      ["ZCL_SALES_ORDER", "USED", 7, 6, ["VBAK>I_SALESDOCUMENT", "VBAP>I_SALESDOCUMENTITEM"]],
      ["ZR_SALESORDER", "DERIVED", 3, 3, []],
    ],
  );
  // the sample lists no finding of ZR_SALESORDER
  assert.equal(result.warnings.length, 1);
  assert.match(result.warnings[0], /for 1 of the objects with USE SUCCESSOR/);
  const second = quickWins(context, { limit: 1, offset: 1 });
  assert.deepEqual([second.deleteProcedure.length, names(second.useSuccessor)], [0, ["CLAS ZCL_SALES_ORDER"]]);
});

test("impact_by_sap_object: one row per SAP object, from the findings that the sample lists", () => {
  const result = impact(context, {});
  assert.equal(result.sort, "inUse");
  assert.deepEqual(result.rows, [
    { sapObjectType: "FUNC", sapObject: "WS_DOWNLOAD", successor: "", worstLevel: "C", findings: 1, debtScore: 3, objects: 1, objectsInUse: 1 },
    { sapObjectType: "TABL", sapObject: "VBAK", successor: "I_SALESDOCUMENT", worstLevel: "C", findings: 1, debtScore: 3, objects: 1, objectsInUse: 1 },
    { sapObjectType: "TABL", sapObject: "VBAP", successor: "I_SALESDOCUMENTITEM", worstLevel: "C", findings: 1, debtScore: 3, objects: 1, objectsInUse: 1 },
  ]);
  assert.equal(result.users, undefined);
  assert.deepEqual(result.warnings, [
    "Objects with findings: 10; findings[] lists every finding for 1 of them. Figures built from findings[] miss the findings of the others.",
  ]);
  const vbak = impact(context, { sapObject: "vbak" });
  assert.equal(vbak.total, 1);
  assert.deepEqual(vbak.users, [
    { type: "CLAS", name: "ZCL_SALES_ORDER", level: "C", usage: "USED", nextStep: "USE SUCCESSOR", findings: 1, debtScore: 3 },
  ]);
  assert.equal(impact(context, { sapObject: "VBA?" }).total, 2);
  assert.equal(impact(context, { level: ["D"] }).total, 0);
});

test("impact_by_sap_object: the first successor named, the worst level, each user once", () => {
  // VBAK used by three objects: without a successor, with one, with another one at level D
  const data = sample();
  const vbak = (level, successor, line) => ({
    check: "CL_YCM_CC_CHECK_API_USAGE",
    code: successor === "" ? "INTRNL" : "INTRNL_SUC",
    level,
    include: "",
    line,
    message: "Usage of table VBAK",
    sapObjectType: "TABL",
    sapObject: "VBAK",
    successor,
  });
  data.objects.find((o) => o.name === "ZCL_SALES_LEGACY_API").findings.push(vbak("C", "", 9));
  data.objects.find((o) => o.name === "ZCL_SALES_PRICING").findings.push(vbak("D", "I_OTHER", 5), vbak("C", "I_OTHER", 7));
  const changed = contextOf([writeExport(tempFolder(), "clean-core-vbak.json", data)]);
  const result = impact(changed, { sapObject: "VBAK" });
  // objects in the order of type and name: LEGACY_API (none), ORDER (I_SALESDOCUMENT), PRICING
  assert.deepEqual(result.rows, [
    { sapObjectType: "TABL", sapObject: "VBAK", successor: "I_SALESDOCUMENT", worstLevel: "D", findings: 4, debtScore: 19, objects: 3, objectsInUse: 3 },
  ]);
  assert.deepEqual(result.users.map((u) => [u.name, u.findings, u.debtScore]), [
    ["ZCL_SALES_PRICING", 2, 13],
    ["ZCL_SALES_LEGACY_API", 1, 3],
    ["ZCL_SALES_ORDER", 1, 3],
  ]);
});

test("packages_and_trend: the highest debt first, the trend as the file has it", () => {
  const result = packagesAndTrend(context, {});
  assert.equal(result.packageDepth, 0);
  assert.deepEqual(result.packages.map((p) => [p.package, p.objects, p.cleanCoreShare, p.debtScore, p.potentialScore]), [
    ["ZSALES", 14, 57.1, 33, 9],
    ["ZSALES_LEGACY", 4, 25, 16, 0],
  ]);
  assert.deepEqual(result.trend.map((t) => [t.date, t.cleanCoreShare, t.debtScore]), [
    ["2026-09-30", 38.9, 65],
    ["2026-10-31", 44.4, 62],
    ["2026-11-30", 50, 49],
  ]);
});

test("list_exports: the file, the default, nothing failed", () => {
  const result = listExports(context);
  assert.equal(result.exports.length, 1);
  assert.equal(result.exports[0].file, "clean-core-sample.json");
  assert.equal(result.exports[0].default, true);
  assert.equal(result.exports[0].objects, 18);
  assert.deepEqual(result.failed, []);
});

test("a Retire proposal on an UNKNOWN object is left out, with a warning", () => {
  // the report never writes this; a hand-made or broken file could
  const data = sample();
  data.objects.find((o) => o.name === "ZI_SALESARCHIVE").proposal = "RETIRE";
  const changed = contextOf([writeExport(tempFolder(), "clean-core-changed.json", data)]);
  const result = retireCandidates(changed, {});
  assert.equal(result.totals.objects, 4);
  assert.deepEqual(result.warnings, [
    RETIRE_NOTICE,
    "Retire proposals left out because the usage is not NOT USED (1): DDLS ZI_SALESARCHIVE (UNKNOWN).",
  ]);
  assert.equal(summary(changed, {}).totals.retireCandidates, 4);
});

test("an UNKNOWN object is never reported as unused", () => {
  const unknown = ["DDLS ZI_SALESARCHIVE", "DDLS ZI_SALESCUSTOMER"];
  const retire = retireCandidates(context, {}).packages.flatMap((p) => [...p.clusters.flatMap((c) => c.objects), ...p.single]);
  assert.ok(names(retire).every((name) => !unknown.includes(name)));
  assert.ok(names(listObjects(context, { usage: ["NOT USED"] }).objects).every((name) => !unknown.includes(name)));
  assert.equal(summary(context, {}).totals.notUsed, 4);
});
