# Clean Core Readiness: MCP server

A read-only MCP server for the JSON exports of the report `Z_CCR_READINESS` ([Clean Core Readiness](https://github.com/Nexform/clean-core-readiness)). An agent asks it about thousands of objects without loading the whole file, and the server computes every figure.

The server reads export files only. It does not connect to SAP and changes nothing.

Installation in VS Code, Claude Desktop, Claude Code and Eclipse, the privacy note and the check with the MCP Inspector: [docs/mcp.md](https://github.com/Nexform/clean-core-readiness/blob/main/docs/mcp.md).

## Start

Node.js 20 or higher. An MCP client starts the server from npm with `npx -y @nexform/clean-core-readiness-mcp` and this environment:

| Variable | Value |
|---|---|
| `CCR_FILES` | One or more JSON exports (any file name), or a folder with `clean-core-*.json` files. Separate several with `;` on Windows and `:` elsewhere. Use absolute paths. |
| `CCR_SHOW_AUTHORS` | `true` shows the user names of the authors. By default they are `AUTHOR-1`, `AUTHOR-2`, ..., in the order they first appear: tool results go to the provider of the model, and the author is personal data. |

In VS Code with GitHub Copilot, `.mcp.json` at the root of the folder you open:

```json
{
  "mcpServers": {
    "clean-core-readiness": {
      "command": "npx",
      "args": ["-y", "@nexform/clean-core-readiness-mcp"],
      "env": { "CCR_FILES": "C:\\exports\\clean-core-2026-12.json" }
    }
  }
}
```

Then open the chat in **Agent** mode and ask; the server starts with the first message.

The files are loaded once, at start: restart the server after a new export. Each file is checked against the JSON Schema of schema version 2 ([`docs/schema`](https://github.com/Nexform/clean-core-readiness/blob/main/docs/schema/clean-core-readiness.schema.json)). A file that fails is listed by `list_exports` with the reason; the others load. A file of release 0.7 (no `schemaVersion`) gives counts only.

## Tools

| Tool | Answers |
|---|---|
| `summary` | The basis, the warnings, clean core share, unused share, debt weights, and per level the objects, debt score and potential score |
| `list_objects` | Objects by level, usage, proposal, next step, type, package, author, upgrade risk or name; by debt score, potential score, executions or name; a page at a time |
| `get_object` | Every member of one object: findings, procedures that never ran, entry points, related object, retire cluster |
| `retire_candidates` | The objects proposed for retirement, by package, each retire cluster together |
| `quick_wins` | Objects in use with the next step *Delete procedure*, then *Use successor* |
| `impact_by_sap_object` | One row per SAP object that custom code uses, as the report's *Impact by SAP object* |
| `packages_and_trend` | The packages by debt score, and the trend over the ATC run series |
| `compare` | Two exports of the same checked system: level before and after, findings fixed and new |
| `list_exports` | The loaded files, the one used by default, and the files that failed |

Every tool except `compare` and `list_exports` takes `export`: a file name or a run ID. Without it, the tools use the newest export by `createdOn`.

Every answer names its basis (ATC run, checked system, usage data) and its warnings, for example usage data of less than a year or of the checked system itself. An object with usage `UNKNOWN` is never reported as unused. An answer that lists Retire candidates says that the owner of the code decides.

## Build and test

From a clone of the repository:

```sh
cd mcp
npm ci
npm run build
npm test
```

A client then starts the build with `node <repository>/mcp/dist/index.js` in place of `npx`.

The tests run every tool on [`docs/sample`](https://github.com/Nexform/clean-core-readiness/blob/main/docs/sample/clean-core-sample.json), on a synthetic export of 10,000 objects made in the test, and on broken files; they start the built server over stdio. CI runs them on Node.js 22 and 24 (workflow `mcp`).

To try the server by hand, the [MCP Inspector](https://github.com/modelcontextprotocol/inspector) needs Node.js 22.23 or higher:

```sh
npx @modelcontextprotocol/inspector -e CCR_FILES=<path to an export> node dist/index.js
```

## Release

The version of this package is the version of the report: `version` in `package.json` equals `tool_version` of `ZIF_CCR_ASSESSMENT`, and a test fails when they differ. For a release:

1. Set the new version in `src/core/zif_ccr_assessment.intf.abap`, in `mcp/package.json` (`npm version <version> --no-git-tag-version` in `mcp`, which also sets `package-lock.json`) and twice in `mcp/server.json` (`version` and `packages[0].version`).
2. `npm publish` in `mcp`. `prepublishOnly` builds the server and runs the tests first; the build copies the schema and the `LICENSE` of the repository into the package.
3. For the [MCP Registry](https://registry.modelcontextprotocol.io): `mcp-publisher login github` with an account that is an owner of the organization `Nexform`, then `mcp-publisher publish` in `mcp`. The registry checks that `mcpName` in the published `package.json` equals `name` in `server.json`, so the npm version goes first.

