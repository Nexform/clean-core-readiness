// The exports loaded at start, and the choice of one of them by file name or run ID.
import { basename } from "node:path";
import type { LoadFailure } from "./config.js";
import { ToolError } from "./errors.js";
import { LoadError, loadExport, type LoadedExport } from "./load.js";
import { compareText } from "./model.js";

export class ExportSet {
  /** Oldest first: by createdOn, then by the time the file changed, then by file name */
  readonly exports: readonly LoadedExport[];
  readonly failures: readonly LoadFailure[];

  constructor(exports: LoadedExport[], failures: LoadFailure[]) {
    this.exports = [...exports].sort(
      (a, b) =>
        compareText(a.data.createdOn ?? "", b.data.createdOn ?? "") ||
        a.modified - b.modified ||
        compareText(a.file, b.file),
    );
    this.failures = failures;
  }

  /** Loads every path; a file that fails is kept with its reason and the others load. */
  static load(paths: readonly string[], failures: readonly LoadFailure[] = []): ExportSet {
    const loaded: LoadedExport[] = [];
    const failed = [...failures];
    for (const path of paths) {
      try {
        loaded.push(loadExport(path));
      } catch (error) {
        if (!(error instanceof LoadError)) {
          throw error;
        }
        failed.push({ file: path, error: error.message });
      }
    }
    return new ExportSet(loaded, failed);
  }

  /** The export a tool uses when none is named: the newest */
  get newest(): LoadedExport | undefined {
    return this.exports.at(-1);
  }

  /** The export with this file name or run ID; without one, the newest. Throws ToolError. */
  choose(name?: string): LoadedExport {
    const newest = this.newest;
    if (newest === undefined) {
      throw new ToolError(this.nothingLoaded());
    }
    const wanted = (name ?? "").trim().toLowerCase();
    if (wanted === "") {
      return newest;
    }
    const matches = this.exports.filter(
      (e) =>
        e.file.toLowerCase() === wanted ||
        e.file.toLowerCase() === `${wanted}.json` ||
        e.path.toLowerCase() === wanted ||
        e.data.run.id.toLowerCase() === wanted,
    );
    if (matches.length === 1) {
      return matches[0];
    }
    if (matches.length > 1) {
      throw new ToolError(
        `"${name}" fits ${matches.length} exports: ${matches.map((e) => e.file).join(", ")}. Name the file.`,
      );
    }
    const failed = this.failures.find((f) => {
      const file = basename(f.file).toLowerCase();
      return file === wanted || file === `${wanted}.json` || f.file.toLowerCase() === wanted;
    });
    if (failed !== undefined) {
      throw new ToolError(`The export ${failed.file} did not load. ${failed.error}`);
    }
    throw new ToolError(
      `Unknown export "${name}". Loaded: ${this.exports.map((e) => `${e.file} (run ID ${e.data.run.id})`).join(", ")}. ` +
        "Name a file or a run ID; list_exports lists them.",
    );
  }

  private nothingLoaded(): string {
    if (this.failures.length === 0) {
      return "No export is loaded: CCR_FILES names no file.";
    }
    return ["No export is loaded.", ...this.failures.map((f) => `- ${f.file}: ${f.error}`)].join("\n");
  }
}
