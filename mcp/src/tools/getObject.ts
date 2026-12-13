import { basisOf, noticeFirst, retireNotice, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import { ToolError } from "../errors.js";
import { findingsCounted, findingsListed, objectKey } from "../model.js";
import type { GetObjectInput, GetObjectOutput } from "../schemas.js";
import { version2 } from "./common.js";

/** Every member of one object, as the file has it; the author as configured. */
export function getObject(context: Context, input: GetObjectInput): GetObjectOutput {
  const loaded = version2(context.exports.choose(input.export), "get_object");
  const object = loaded.objects.get(objectKey(input.type, input.name));
  if (object === undefined) {
    const type = input.type.trim().toUpperCase();
    const name = input.name.trim().toUpperCase();
    const sameName = loaded.data.objects.filter((o) => o.name.toUpperCase() === name).map((o) => `${o.type} ${o.name}`);
    throw new ToolError(
      `Unknown object ${type} ${name} in ${loaded.file}. ` +
        (sameName.length > 0
          ? `The export has ${sameName.join(", ")}.`
          : "list_objects with a name pattern (* and ?) finds objects."),
    );
  }

  const warnings = warningsOf(loaded);
  if (!findingsListed(object)) {
    warnings.push(
      `findings[] lists ${object.findings.length} of the findings that the counts of this object give ` +
        `(${findingsCounted(object)}).`,
    );
  }
  const notice = retireNotice([object]);
  return {
    basis: basisOf(loaded),
    warnings: noticeFirst(warnings, notice),
    ...notice,
    object: {
      type: object.type,
      name: object.name,
      level: object.level,
      findingsB: object.findingsB,
      findingsC: object.findingsC,
      findingsD: object.findingsD,
      findingsUpgrade: object.findingsUpgrade,
      findingsSuccessor: object.findingsSuccessor,
      findingsNeverRan: object.findingsNeverRan,
      debtScore: object.debtScore,
      potentialScore: object.potentialScore,
      usage: object.usage,
      executions: object.executions,
      lastUsed: object.lastUsed,
      proposal: object.proposal,
      nextStep: object.nextStep,
      relatedBy: object.relatedBy,
      relatedObject: object.relatedObject,
      retireCluster: object.retireCluster,
      package: object.package,
      author: context.authors.shown(object.author),
      idleProcedures: [...object.idleProcedures],
      findings: object.findings.map((finding) => ({ ...finding })),
      entryPoints: object.entryPoints.map((entryPoint) => ({ ...entryPoint })),
    },
  };
}
