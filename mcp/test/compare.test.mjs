// compare on two exports made from the sample: one object better, one worse, one finding that
// only moved line, one object added to the scope and one removed.
import assert from "node:assert/strict";
import { test } from "node:test";
import { ToolError } from "../dist/errors.js";
import { compare } from "../dist/tools/compare.js";
import { contextOf, objectOf, recountLevels, sample, tempFolder, writeExport } from "./helpers.mjs";

const folder = tempFolder();

// the sample lists two of the three findings of ZCL_SALES_ORDER; both files get the third one
const levelB = {
  check: "CL_YCM_CC_CHECK_API_USAGE",
  code: "CLASSIC",
  level: "B",
  include: "ZCL_SALES_ORDER===============CM004",
  line: 40,
  message: "Usage of function module BAPI_SALESORDER_GETLIST",
  sapObjectType: "FUNC",
  sapObject: "BAPI_SALESORDER_GETLIST",
  successor: "",
};

function olderExport() {
  const data = sample();
  data.run.title = "Run, November";
  objectOf(data, "CLAS", "ZCL_SALES_ORDER").findings.push({ ...levelB });
  return data;
}

function newerExport() {
  const data = olderExport();
  data.createdOn = "2026-12-13";
  data.run.id = "5A4D504C450000000000000000000002";
  data.run.title = "Run, December";

  // better: the only finding is gone, the object is level A
  Object.assign(objectOf(data, "CLAS", "ZCL_SALES_LEGACY_API"), {
    level: "A",
    findingsC: 0,
    findingsNeverRan: 0,
    debtScore: 0,
    proposal: "KEEP",
    nextStep: "NONE",
    idleProcedures: [],
    findings: [],
  });

  // worse: a new finding at level D; the VBAK finding only moved, from line 14 to 20
  const order = objectOf(data, "CLAS", "ZCL_SALES_ORDER");
  order.findings[0].line = 20;
  order.findings.push({
    check: "CL_CI_TEST_CRITICAL_STATEMENTS",
    code: "NATIVE_SQL",
    level: "D",
    include: "ZCL_SALES_ORDER===============CM005",
    line: 12,
    message: "Native SQL",
    sapObjectType: "",
    sapObject: "",
    successor: "",
  });
  Object.assign(order, { level: "D", findingsD: 1, debtScore: 17, proposal: "REMEDIATE FIRST" });

  // the scope: one object added, one removed
  data.objects = data.objects.filter((o) => o.name !== "ZSALES_CLEANUP_2019");
  data.objects.push({
    ...objectOf(data, "PROG", "ZSALES_OLD_EXPORT"),
    name: "ZSALES_NEW_REPORT",
    level: "A",
    findingsC: 0,
    debtScore: 0,
    usage: "USED",
    executions: 5,
    lastUsed: "2026-12-01",
    proposal: "KEEP",
    nextStep: "NONE",
    retireCluster: 0,
    findings: [],
  });
  return data;
}

const older = writeExport(folder, "clean-core-november.json", recountLevels(olderExport()));
const newer = writeExport(folder, "clean-core-december.json", recountLevels(newerExport()));
const context = contextOf([older, newer]);

test("the two exports load without warnings", () => {
  assert.deepEqual(context.exports.failures, []);
  assert.deepEqual(context.exports.exports.map((e) => e.loadWarnings), [[], []]);
});

test("compare: better, worse, new and fixed findings, matched by check and code", () => {
  const result = compare(context, { older: "clean-core-november.json", newer: "clean-core-december" });
  assert.equal(result.basis.older.run.title, "Run, November");
  assert.equal(result.basis.newer.run.title, "Run, December");
  assert.deepEqual(result.totals, {
    compared: 17,
    better: 1,
    worse: 1,
    same: 15,
    findingsNew: 1,
    findingsFixed: 1,
    // objects whose findings the sample does not list in full
    findingsNotListed: 8,
    entered: 1,
    left: 1,
    debtScore: { older: 49, newer: 56 },
    cleanCoreShare: { older: 50, newer: 50 },
  });
  assert.deepEqual(result.objects, [
    {
      type: "CLAS",
      name: "ZCL_SALES_ORDER",
      levelBefore: "C",
      levelAfter: "D",
      change: "WORSE",
      findingsFixed: 0,
      findingsNew: 1,
      debtScoreBefore: 7,
      debtScoreAfter: 17,
    },
    {
      type: "CLAS",
      name: "ZCL_SALES_LEGACY_API",
      levelBefore: "C",
      levelAfter: "A",
      change: "BETTER",
      findingsFixed: 1,
      findingsNew: 0,
      debtScoreBefore: 3,
      debtScoreAfter: 0,
    },
  ]);
  assert.deepEqual(result.entered, [{ type: "PROG", name: "ZSALES_NEW_REPORT", level: "A", usage: "USED" }]);
  assert.deepEqual(result.left, [{ type: "PROG", name: "ZSALES_CLEANUP_2019", level: "A", usage: "NOT USED" }]);
  assert.deepEqual(result.warnings, [
    "Objects whose findings[] is not complete in one of the files: 8. Their findingsNew and findingsFixed are null.",
  ]);
});

test("compare: by run ID, the filter on the change, paging", () => {
  const same = compare(context, {
    older: "5A4D504C450000000000000000000001",
    newer: "5a4d504c450000000000000000000002",
    change: ["SAME"],
    limit: 10,
  });
  assert.equal(same.total, 15);
  assert.equal(same.objects.length, 10);
  assert.ok(same.objects.every((o) => o.change === "SAME"));
  const pricing = compare(context, { older: "clean-core-november", newer: "clean-core-december", change: ["SAME"], limit: 200 }).objects.find(
    (o) => o.name === "ZCL_SALES_PRICING",
  );
  assert.deepEqual([pricing.findingsNew, pricing.findingsFixed], [null, null]);
});

test("compare: the wrong order gives a warning and the changes the other way round", () => {
  const result = compare(context, { older: "clean-core-december", newer: "clean-core-november" });
  assert.deepEqual(result.objects.map((o) => [o.name, o.change]), [
    ["ZCL_SALES_LEGACY_API", "WORSE"],
    ["ZCL_SALES_ORDER", "BETTER"],
  ]);
  assert.ok(result.warnings.some((w) => w.includes("is later than newer")));
});

test("compare: other debt weights give a warning", () => {
  const data = recountLevels(newerExport());
  data.summary.debtWeights = { b: 1, c: 5, d: 10 };
  const path = writeExport(folder, "clean-core-weights.json", data);
  const result = compare(contextOf([older, path]), { older: "clean-core-november", newer: "clean-core-weights" });
  assert.ok(result.warnings.some((w) => w.startsWith("The debt weights differ (B 1, C 3, D 10 in clean-core-november.json")));
});

test("compare: refuses two checked systems and the same export twice", () => {
  const data = recountLevels(newerExport());
  data.run.checkedSystem = "QAS";
  const path = writeExport(folder, "clean-core-qas.json", data);
  assert.throws(
    () => compare(contextOf([older, path]), { older: "clean-core-november", newer: "clean-core-qas" }),
    (error) => error instanceof ToolError && /checked different systems: clean-core-november.json checked DEV, clean-core-qas.json checked QAS/.test(error.message),
  );
  assert.throws(() => compare(context, { older: "clean-core-november", newer: "clean-core-november.json" }), /name the same export/);
});
