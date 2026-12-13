import { RETIRE_NOTICE, basisOf, noticeFirst, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { RETIRE_PROPOSALS, byTypeAndName, compareText, isRetireCandidate, type ExportObject } from "../model.js";
import { nameMatcher } from "../pattern.js";
import type { RetireCandidatesInput, RetireCandidatesOutput, RetireRow } from "../schemas.js";
import { pageOf, version2 } from "./common.js";

interface PackageGroup {
  package: string;
  clusters: Map<number, ExportObject[]>;
  single: ExportObject[];
}

const SHOWN = 5;

/**
 * The objects proposed for retirement that did not run, grouped by package. The objects of one
 * retire cluster refer to each other and go together or not at all: a cluster is listed whole,
 * under the package of its first object, even when its objects lie in several packages.
 */
export function retireCandidates(context: Context, input: RetireCandidatesInput): RetireCandidatesOutput {
  const loaded = version2(context.exports.choose(input.export), "retire_candidates");
  const { authors } = context;
  const warnings = warningsOf(loaded);

  const proposed = loaded.data.objects.filter((o) => RETIRE_PROPOSALS.includes(o.proposal));
  const otherUsage = proposed.filter((o) => !isRetireCandidate(o));
  if (otherUsage.length > 0) {
    // the report proposes Retire for objects that did not run only; usage UNKNOWN is never unused
    warnings.push(
      `Retire proposals left out because the usage is not NOT USED (${otherUsage.length}): ` +
        otherUsage
          .slice(0, SHOWN)
          .map((o) => `${o.type} ${o.name} (${o.usage})`)
          .join(", ") +
        (otherUsage.length > SHOWN ? ", ..." : "."),
    );
  }

  const candidates = proposed.filter(isRetireCandidate).sort(byTypeAndName);
  const inPackage = nameMatcher(input.package);
  const groups = new Map<string, PackageGroup>();
  const groupOf = (name: string): PackageGroup => {
    let group = groups.get(name);
    if (group === undefined) {
      group = { package: name, clusters: new Map(), single: [] };
      groups.set(name, group);
    }
    return group;
  };

  const clusters = new Map<number, ExportObject[]>();
  for (const object of candidates) {
    if (object.retireCluster > 0) {
      clusters.set(object.retireCluster, [...(clusters.get(object.retireCluster) ?? []), object]);
    }
  }
  for (const [cluster, objects] of clusters) {
    const first = objects.find((o) => inPackage(o.package));
    if (first !== undefined) {
      groupOf(first.package).clusters.set(cluster, objects);
    }
  }
  for (const object of candidates) {
    if (object.retireCluster === 0 && inPackage(object.package)) {
      groupOf(object.package).single.push(object);
    }
  }

  const row = (o: ExportObject): RetireRow => ({
    type: o.type,
    name: o.name,
    proposal: o.proposal,
    level: o.level,
    debtScore: o.debtScore,
    relatedBy: o.relatedBy,
    relatedObject: o.relatedObject,
    retireCluster: o.retireCluster,
    package: o.package,
    author: authors.shown(o.author),
  });
  const packages = [...groups.values()]
    .map((group) => {
      const clusterRows = [...group.clusters]
        .sort(([a], [b]) => a - b)
        .map(([retireCluster, objects]) => ({ retireCluster, objects: objects.map(row) }));
      const single = group.single.map(row);
      const candidateCount = single.length + clusterRows.reduce((sum, cluster) => sum + cluster.objects.length, 0);
      return { package: group.package, candidates: candidateCount, clusters: clusterRows, single };
    })
    .sort((a, b) => b.candidates - a.candidates || compareText(a.package, b.package));

  const listed = packages.flatMap((p) => [...p.clusters.flatMap((cluster) => cluster.objects), ...p.single]);
  const page = pageOf(packages, input.limit, input.offset, 20, 100);
  return {
    basis: basisOf(loaded),
    warnings: noticeFirst(warnings, { notice: RETIRE_NOTICE }),
    notice: RETIRE_NOTICE,
    totals: {
      objects: listed.length,
      packages: packages.length,
      clusters: packages.reduce((sum, p) => sum + p.clusters.length, 0),
      proposals: RETIRE_PROPOSALS.map((proposal) => ({
        proposal,
        objects: listed.filter((r) => r.proposal === proposal).length,
      })),
    },
    offset: page.offset,
    limit: page.limit,
    packages: page.rows,
  };
}
