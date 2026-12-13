// Builds the server into dist/: removes the old build, compiles src/ with tsc, and copies the
// JSON Schema of the export from docs/schema of this repository to dist/schema, so the built
// server (and a package published from it) carries the schema it checks the files against.
// It also copies the LICENSE of the repository into mcp/, where npm puts it into the package.
import { execFileSync } from "node:child_process";
import { copyFileSync, mkdirSync, rmSync } from "node:fs";
import { fileURLToPath } from "node:url";

const here = (path) => fileURLToPath(new URL(path, import.meta.url));

rmSync(here("../dist"), { recursive: true, force: true });
execFileSync(process.execPath, [here("../node_modules/typescript/bin/tsc"), "-p", here("../tsconfig.json")], {
  stdio: "inherit",
});
mkdirSync(here("../dist/schema"), { recursive: true });
copyFileSync(
  here("../../docs/schema/clean-core-readiness.schema.json"),
  here("../dist/schema/clean-core-readiness.schema.json"),
);
copyFileSync(here("../../LICENSE"), here("../LICENSE"));
