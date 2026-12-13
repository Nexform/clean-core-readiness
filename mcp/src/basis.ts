// What every answer carries: the basis (the ATC run and the usage data the figures rest on), the
// warnings about that basis, and the notice for answers that list Retire candidates.
import type { LoadedExport } from "./load.js";
import { RETIRE_PROPOSALS, findingsCounted, findingsListed, type ExportObject } from "./model.js";

export interface Basis {
  export: string;
  schemaVersion: number;
  toolVersion: string;
  createdOn: string | null;
  run: { title: string; id: string; checkedSystem: string };
  usage: { description: string; system: string; from: string | null; to: string | null; days: number };
}

export const RETIRE_NOTICE = "Retire is a candidate, not a decision. The owner of the code decides.";

export const VERSION_1 =
  "This export has schema version 1 (release 0.7) and gives counts only. Export again with release 1.0 " +
  "for findings, packages, authors and the other tools.";

const YEAR = 365;

export function basisOf(loaded: LoadedExport): Basis {
  const { data } = loaded;
  return {
    export: loaded.file,
    schemaVersion: data.schemaVersion,
    toolVersion: data.version,
    createdOn: data.createdOn,
    run: { ...data.run },
    usage: { ...data.usage },
  };
}

/** The warnings about the basis of an export, for every answer that uses it */
export function warningsOf(loaded: LoadedExport): string[] {
  const { data } = loaded;
  const warnings: string[] = [];
  if (data.schemaVersion === 1) {
    warnings.push(VERSION_1);
  }
  const hasUsage = data.usage.to !== null || data.usage.days > 0;
  if (hasUsage && data.usage.days < YEAR) {
    warnings.push(
      `The usage data covers ${data.usage.days} days, less than a year: jobs that run once a year or ` +
        "at year end can be missing, so the Retire list is weak.",
    );
  }
  const checked = data.run.checkedSystem.trim().toUpperCase();
  const usageSystems = data.usage.system.split(" + ").map((system) => system.trim().toUpperCase());
  if (checked !== "" && usageSystems.includes(checked)) {
    warnings.push(
      // the file does not say what kind of system it is: name the case, not the kind
      `The usage data comes from the checked system ${data.run.checkedSystem} itself. If ` +
        `${data.run.checkedSystem} is not a production system, its usage says little about production, ` +
        "so the Retire list is weak.",
    );
  }
  return [...warnings, ...loaded.loadWarnings];
}

/**
 * A warning when findings[] does not list every finding of the objects that the counts give;
 * figures built from findings[] then miss some. A file of release 1.0 lists all of them.
 */
export function findingsWarning(objects: readonly ExportObject[]): string | undefined {
  const counted = objects.filter((object) => findingsCounted(object) > 0);
  const complete = counted.filter(findingsListed).length;
  if (complete === counted.length) {
    return undefined;
  }
  return (
    `Objects with findings: ${counted.length}; findings[] lists every finding for ${complete} of them. ` +
    "Figures built from findings[] miss the findings of the others."
  );
}

/** The notice, when the rows include a Retire proposal */
export function retireNotice(objects: readonly { proposal: string }[]): { notice?: string } {
  return objects.some((object) => RETIRE_PROPOSALS.includes(object.proposal as never)) ? { notice: RETIRE_NOTICE } : {};
}

/**
 * The warnings with the notice as the first one. Clients pass warnings on more reliably than other members
 * or the server instructions, which some clients do not give to the model.
 */
export function noticeFirst(warnings: readonly string[], notice: { notice?: string }): string[] {
  return notice.notice === undefined ? [...warnings] : [notice.notice, ...warnings];
}
