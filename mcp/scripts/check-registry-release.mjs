// Checks a release before the workflow mcp-registry publishes server.json to the MCP Registry.
// Fails when server.json and package.json disagree, when the workflow runs on a tag that is not
// v<version>, or when npm does not have this version with the same mcpName (the registry reads
// mcpName from the published package, so npm goes first). Writes publish=false to
// GITHUB_OUTPUT when the registry already lists this version, else publish=true.
//
// node scripts/check-registry-release.mjs   (in mcp; GITHUB_REF_TYPE and GITHUB_REF_NAME as in
// GitHub Actions, both optional)
import { execFileSync } from "node:child_process";
import { appendFileSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const REGISTRY = "https://registry.modelcontextprotocol.io";

const json = (path) => JSON.parse(readFileSync(fileURLToPath(new URL(path, import.meta.url)), "utf8"));
const fail = (message) => {
  console.log(`::error::${message}`);
  process.exit(1);
};
const output = (name, value) => {
  console.log(`${name}=${value}`);
  if (process.env.GITHUB_OUTPUT) appendFileSync(process.env.GITHUB_OUTPUT, `${name}=${value}\n`);
};

const server = json("../server.json");
const pkg = json("../package.json");
const { name, version } = server;
const npm = server.packages?.[0];

if (name !== pkg.mcpName) fail(`server.json name ${name} differs from mcpName ${pkg.mcpName} of package.json.`);
if (version !== pkg.version) fail(`server.json version ${version} differs from package.json version ${pkg.version}.`);
if (npm?.identifier !== pkg.name || npm?.version !== version) {
  fail(`packages[0] of server.json must be ${pkg.name} ${version}.`);
}
if (process.env.GITHUB_REF_TYPE === "tag" && process.env.GITHUB_REF_NAME !== `v${version}`) {
  fail(`The tag ${process.env.GITHUB_REF_NAME} is not v${version}, the version in server.json.`);
}

let published = "";
try {
  published = execFileSync("npm", ["view", `${pkg.name}@${version}`, "mcpName"], {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
  }).trim();
} catch {
  // npm view fails or prints nothing when the version is not on npm
}
if (published === "") {
  fail(
    `${pkg.name}@${version} is not on npm. Publish it first (npm publish in mcp), ` +
      `then run this workflow by hand on the tag v${version}.`,
  );
}
if (published !== name) fail(`${pkg.name}@${version} on npm has mcpName ${published}, not ${name}.`);
console.log(`npm: ${pkg.name}@${version} with mcpName ${published}`);

const url = `${REGISTRY}/v0.1/servers/${encodeURIComponent(name)}/versions/${encodeURIComponent(version)}`;
let status = 0;
try {
  status = (await fetch(url)).status;
} catch (error) {
  console.log(`::warning::The registry did not answer (${error.message}); publishing anyway.`);
}
if (status === 200) {
  console.log(`::notice::${name} ${version} is already in the MCP Registry; nothing to publish.`);
  output("publish", "false");
} else {
  if (status !== 0 && status !== 404) console.log(`::warning::The registry answered ${status} for ${url}.`);
  output("publish", "true");
}
output("name", name);
output("version", version);
