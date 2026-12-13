// A synthetic export of schema version 2, made in the test and never committed: objects with
// findings, usage, proposals, next steps, retire clusters across packages and entry points, by
// the rules of the report (README: "How the proposal is made", "next step"). The same seed gives
// the same export.

const WEIGHTS = { b: 1, c: 3, d: 10 };
const TYPES = [
  ["CLAS", 40],
  ["PROG", 15],
  ["FUGR", 10],
  ["INTF", 8],
  ["DDLS", 20],
  ["BDEF", 4],
  ["ENHO", 3],
];
const MEASURED = ["CLAS", "PROG", "FUGR"];
const PACKAGE_COUNT = 40;
const AUTHOR_COUNT = 7;
const ENTRY_TYPES = [
  ["T", "transaction"],
  ["S", "report"],
  ["B", "batch job"],
  ["C", "remote function call"],
  ["4", "OData V4 service"],
];

/** Pseudo-random numbers from 0 to 1, repeatable by seed (mulberry32) */
function randomFrom(seed) {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function share(part, whole) {
  return whole === 0 ? 0 : Math.round((part * 1000) / whole) / 10;
}

export function syntheticExport(count = 10_000, seed = 7) {
  const random = randomFrom(seed);
  const pick = (list) => list[Math.floor(random() * list.length)];
  const weighted = (pairs) => {
    const total = pairs.reduce((sum, [, weight]) => sum + weight, 0);
    let at = random() * total;
    for (const [value, weight] of pairs) {
      at -= weight;
      if (at < 0) {
        return value;
      }
    }
    return pairs.at(-1)[0];
  };
  const day = () => `2026-11-${String(1 + Math.floor(random() * 30)).padStart(2, "0")}`;

  const sapObjects = [
    ...Array.from({ length: 25 }, (_, i) => ({ type: "TABL", name: `SAPTAB${i}`, successor: i % 3 === 0 ? `I_SAPVIEW${i}` : "" })),
    ...Array.from({ length: 20 }, (_, i) => ({ type: "FUNC", name: `SAP_FUNC_${i}`, successor: i % 4 === 0 ? `CL_SAP_API_${i}` : "" })),
    ...Array.from({ length: 15 }, (_, i) => ({ type: "CLAS", name: `CL_SAP_INTERNAL_${i}`, successor: "" })),
    // findings of the other checks name no SAP object
    { type: "", name: "", successor: "" },
  ];

  const objects = [];
  for (let i = 0; i < count; i += 1) {
    const type = weighted(TYPES);
    const name = `Z${type}_SYN_${String(i).padStart(5, "0")}`;
    const findings = [];
    const findingCount = random() < 0.4 ? 1 + Math.floor(random() * 4) : 0;
    for (let k = 0; k < findingCount; k += 1) {
      const sap = pick(sapObjects);
      const level = sap.name === "" ? pick(["C", "D"]) : pick(["B", "C", "C", "D"]);
      const code = sap.successor !== "" ? "INTRNL_SUC" : level === "B" ? "CLASSIC" : level === "C" ? "INTRNL" : "NOAPI";
      findings.push({
        check: sap.name === "" ? "CL_CI_TEST_CRITICAL_STATEMENTS" : "CL_YCM_CC_CHECK_API_USAGE",
        code: sap.name === "" ? "NATIVE_SQL" : code,
        level,
        include: `${name.padEnd(30, "=")}CM00${k + 1}`,
        line: 10 + k * 7,
        message: sap.name === "" ? "Native SQL" : `Usage of ${sap.name}`,
        sapObjectType: sap.type,
        sapObject: sap.name,
        successor: sap.successor,
      });
    }
    const levelOf = findings.reduce((worst, f) => (f.level > worst ? f.level : worst), "A");
    const byLevel = (level) => findings.filter((f) => f.level === level).length;
    const weight = (level) => WEIGHTS[level.toLowerCase()];
    const withSuccessor = findings.filter((f) => f.successor !== "");

    const usage = MEASURED.includes(type)
      ? weighted([["USED", 60], ["NOT USED", 20], ["UNKNOWN", 20]])
      : weighted([["DERIVED", 50], ["UNKNOWN", 50]]);
    const inUse = usage === "USED" || usage === "DERIVED";
    const neverRan = usage === "USED" && findings.length > 0 && random() < 0.3 ? 1 + Math.floor(random() * findings.length) : 0;

    let proposal;
    if (usage === "NOT USED") {
      proposal = type === "CLAS" ? weighted([["RETIRE", 70], ["RETIRE WITH BDEF", 20], ["RETIRE WITH ENHO", 10]]) : "RETIRE";
    } else {
      proposal = levelOf === "C" ? "REMEDIATE" : levelOf === "D" ? "REMEDIATE FIRST" : "KEEP";
    }
    let nextStep;
    if (usage === "NOT USED") {
      nextStep = "RETIRE";
    } else if (levelOf === "A") {
      nextStep = "NONE";
    } else if (neverRan > 0) {
      nextStep = "DELETE PROCEDURE";
    } else if (withSuccessor.length > 0) {
      nextStep = "USE SUCCESSOR";
    } else if (levelOf === "C" || levelOf === "D") {
      nextStep = "REMEDIATE";
    } else {
      nextStep = "NONE";
    }
    let relatedBy = "";
    let relatedObject = "";
    if (usage === "UNKNOWN") {
      relatedBy = pick(["NO CONSUMER", "ASSOCIATION", "REFERRER", ""]);
      relatedObject = relatedBy === "NO CONSUMER" || relatedBy === "" ? "" : `ZDDLS_SYN_${String(Math.floor(random() * count)).padStart(5, "0")}`;
    } else if (usage === "DERIVED") {
      relatedBy = "CDS";
      relatedObject = `ZDDLS_SYN_${String(Math.floor(random() * count)).padStart(5, "0")}`;
    } else if (usage === "NOT USED" && random() < 0.1) {
      relatedBy = "LOCAL REFERRER";
      relatedObject = `ZTEST_SYN_${i}`;
    }

    const entryPoints = [];
    if (usage === "USED") {
      for (let k = 0, n = 1 + Math.floor(random() * 3); k < n; k += 1) {
        const [entryType, kind] = pick(ENTRY_TYPES);
        entryPoints.push({ type: entryType, kind, name: `ZENTRY_${entryType}_${k}`, executions: 1 + Math.floor(random() * 5000), lastUsed: day() });
      }
      entryPoints.sort((a, b) => b.executions - a.executions);
    }

    objects.push({
      type,
      name,
      level: levelOf,
      findingsB: byLevel("B"),
      findingsC: byLevel("C"),
      findingsD: byLevel("D"),
      findingsUpgrade: findings.length > 0 && random() < 0.05 ? 1 : 0,
      findingsSuccessor: withSuccessor.length,
      findingsNeverRan: neverRan,
      debtScore: findings.reduce((sum, f) => sum + weight(f.level), 0),
      potentialScore: withSuccessor.reduce((sum, f) => sum + weight(f.level), 0),
      usage,
      executions: usage === "USED" ? 1 + Math.floor(random() * 100_000) : 0,
      lastUsed: inUse ? day() : null,
      proposal,
      nextStep,
      relatedBy,
      relatedObject,
      retireCluster: 0,
      package: `ZSYN_${String(Math.floor(random() * PACKAGE_COUNT)).padStart(2, "0")}`,
      author: `SYN_USER_${1 + Math.floor(random() * AUTHOR_COUNT)}`,
      idleProcedures: Array.from({ length: neverRan }, (_, k) => `${name}=>METHOD_${k + 1}`),
      findings,
      entryPoints,
    });
  }

  // retire clusters: runs of two or three objects that did not run; their packages differ often
  const notUsed = objects.filter((o) => o.usage === "NOT USED");
  let cluster = 0;
  for (let i = 0; i + 2 < notUsed.length; i += 10) {
    cluster += 1;
    const size = 2 + (cluster % 2);
    for (const object of notUsed.slice(i, i + size)) {
      object.retireCluster = cluster;
    }
  }

  const data = {
    schemaVersion: 2,
    tool: "clean-core-readiness",
    version: "1.0.0",
    createdOn: "2026-12-10",
    run: { title: "Synthetic run", id: "53594E5448455449430000000000000A", checkedSystem: "DEV" },
    usage: { description: "Synthetic usage data", system: "PRD", from: "2025-12-01", to: "2026-11-30", days: 365 },
    summary: { cleanCoreShare: 0, unusedShare: 0, debtWeights: { ...WEIGHTS }, levels: [] },
    packageDepth: 0,
    packages: [],
    trend: [
      { date: "2026-10-10", run: "Synthetic run, October", cleanCoreShare: 70.5, debtScore: 9000 },
      { date: "2026-11-10", run: "Synthetic run, November", cleanCoreShare: 71.2, debtScore: 8800 },
    ],
    objects,
  };
  const levels = ["A", "B", "C", "D"].map((level) => {
    const at = objects.filter((o) => o.level === level);
    const usageCount = (usage) => at.filter((o) => o.usage === usage).length;
    return {
      level,
      objects: at.length,
      used: usageCount("USED") + usageCount("DERIVED"),
      derived: usageCount("DERIVED"),
      unknown: usageCount("UNKNOWN"),
      notUsed: usageCount("NOT USED"),
      debtScore: at.reduce((sum, o) => sum + o.debtScore, 0),
      potentialScore: at.reduce((sum, o) => sum + o.potentialScore, 0),
    };
  });
  data.summary.levels = levels;
  data.summary.cleanCoreShare = share(levels[0].objects + levels[1].objects, objects.length);
  data.summary.unusedShare = share(objects.filter((o) => o.usage === "NOT USED").length, objects.length);
  const packageNames = [...new Set(objects.map((o) => o.package))].sort();
  data.packages = packageNames.map((name) => {
    const at = objects.filter((o) => o.package === name);
    return {
      package: name,
      objects: at.length,
      cleanCoreShare: share(at.filter((o) => o.level === "A" || o.level === "B").length, at.length),
      debtScore: at.reduce((sum, o) => sum + o.debtScore, 0),
      potentialScore: at.reduce((sum, o) => sum + o.potentialScore, 0),
      used: at.filter((o) => o.usage === "USED" || o.usage === "DERIVED").length,
      unknown: at.filter((o) => o.usage === "UNKNOWN").length,
      notUsed: at.filter((o) => o.usage === "NOT USED").length,
    };
  });
  data.trend.push({ date: "2026-12-10", run: "Synthetic run", cleanCoreShare: data.summary.cleanCoreShare, debtScore: levels.reduce((sum, l) => sum + l.debtScore, 0) });
  return data;
}
