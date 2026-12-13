import { basisOf, warningsOf } from "../basis.js";
import type { Context } from "../context.js";
import type { ListExportsOutput } from "../schemas.js";

/** The loaded files, oldest first, the one used when no export is named, and the files that failed. */
export function listExports(context: Context): ListExportsOutput {
  const newest = context.exports.newest;
  return {
    authors: context.authors.showNames ? "user names" : "pseudonyms",
    exports: context.exports.exports.map((loaded) => {
      const basis = basisOf(loaded);
      return {
        file: loaded.file,
        default: loaded === newest,
        schemaVersion: basis.schemaVersion,
        toolVersion: basis.toolVersion,
        createdOn: basis.createdOn,
        run: basis.run,
        usage: basis.usage,
        objects: loaded.data.objects.length,
        warnings: warningsOf(loaded),
      };
    }),
    failed: context.exports.failures.map((failure) => ({ file: failure.file, error: failure.error })),
  };
}
