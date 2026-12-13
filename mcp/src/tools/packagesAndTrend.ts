import { basisOf, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { compareText } from "../model.js";
import type { PackagesInput, PackagesOutput } from "../schemas.js";
import { pageOf, version2 } from "./common.js";

/**
 * The packages of the export (rolled up to packageDepth by the report) with the highest debt
 * first, as the HTML summary orders them, and the trend over the runs of the ATC run series.
 */
export function packagesAndTrend(context: Context, input: PackagesInput): PackagesOutput {
  const loaded = version2(context.exports.choose(input.export), "packages_and_trend");
  const { data } = loaded;
  const packages = [...data.packages].sort(
    (a, b) => b.debtScore - a.debtScore || b.objects - a.objects || compareText(a.package, b.package),
  );
  const page = pageOf(packages, input.limit, input.offset, 50, 200);
  return {
    basis: basisOf(loaded),
    warnings: warningsOf(loaded),
    packageDepth: data.packageDepth ?? 0,
    total: page.total,
    offset: page.offset,
    limit: page.limit,
    packages: page.rows.map((line) => ({ ...line })),
    trend: data.trend.map((point) => ({ ...point })),
  };
}
