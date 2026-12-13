// The package as npm and the MCP Registry see it: the version of the report, the name in the
// registry, and the files that a published package needs.
import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

const read = (path) => readFileSync(fileURLToPath(new URL(path, import.meta.url)), "utf8");
const json = (path) => JSON.parse(read(path));
const PACKAGE = json("../package.json");

test("the version of the package is the version of the report", () => {
  const abap = read("../../src/core/zif_ccr_assessment.intf.abap");
  const report = /CONSTANTS tool_version TYPE string VALUE `([^`]+)`/.exec(abap);
  assert.ok(report, "tool_version not found in ZIF_CCR_ASSESSMENT");
  assert.equal(PACKAGE.version, report[1]);
  const lock = json("../package-lock.json");
  assert.equal(lock.version, PACKAGE.version);
  assert.equal(lock.packages[""].version, PACKAGE.version);
});

test("the package is public under the scope of the npm organization nexform", () => {
  assert.equal(PACKAGE.name, "@nexform/clean-core-readiness-mcp");
  // a scoped package is published as private unless its access is public
  assert.deepEqual(PACKAGE.publishConfig, { access: "public" });
  // the command stays without the scope
  assert.deepEqual(PACKAGE.bin, { "clean-core-readiness-mcp": "dist/index.js" });
  assert.equal(json("../package-lock.json").name, PACKAGE.name);
});

test("server.json names the npm package with the same name and version", () => {
  const server = json("../server.json");
  assert.equal(server.name, PACKAGE.mcpName);
  assert.equal(server.version, PACKAGE.version);
  assert.equal(server.packages.length, 1);
  const [npm] = server.packages;
  assert.equal(npm.registryType, "npm");
  assert.equal(npm.identifier, PACKAGE.name);
  assert.equal(npm.version, PACKAGE.version);
  assert.equal(npm.transport.type, "stdio");
  assert.deepEqual(
    npm.environmentVariables.map((variable) => variable.name),
    ["CCR_FILES", "CCR_SHOW_AUTHORS"],
  );
});

test("the build puts the LICENSE of the repository where npm packs it", () => {
  assert.ok(existsSync(fileURLToPath(new URL("../LICENSE", import.meta.url))));
  assert.equal(read("../LICENSE"), read("../../LICENSE"));
  assert.equal(PACKAGE.license, "MIT");
  assert.match(read("../../LICENSE"), /^MIT License/);
  assert.equal(PACKAGE.scripts.prepublishOnly, "npm run build && npm test");
});
