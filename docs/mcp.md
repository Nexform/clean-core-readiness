# MCP server

The folder [`mcp`](../mcp) holds a read-only MCP server for the JSON exports of the report `Z_CCR_READINESS`. An agent in VS Code, Claude Desktop, Claude Code, Eclipse or another MCP client asks it about thousands of objects without loading the whole file. The server computes every figure; the agent quotes them.

The server reads export files and nothing else. It does not connect to SAP, and it changes nothing.

## Requirements

- Node.js 20 or higher.
- JSON exports of release 1.0 or later (*Output: JSON file* of the report, schema version 2). A file of release 0.7 gives counts only.
- An MCP client.

## Installation

The server is on npm as [`@nexform/clean-core-readiness-mcp`](https://www.npmjs.com/package/@nexform/clean-core-readiness-mcp). A client starts it with `npx -y @nexform/clean-core-readiness-mcp`: the first start downloads it (the computer needs the internet once; SAP does not), later starts use the copy npm keeps and take a newer version when there is one. Its version is the version of the report.

From a clone of this repository or its ZIP (Code, Download ZIP) instead, for a computer without npm access or to try a change:

```sh
cd mcp
npm ci
npm run build
```

Then the command is `node` with the argument `<repository>/mcp/dist/index.js` in place of `npx` and its arguments, with the same environment.

## First time in VS Code

1. Install [Node.js](https://nodejs.org) 20 or higher (`node --version`) and VS Code with GitHub Copilot.
2. Run the report in SAP and save the JSON export (*Output: JSON file*) on your computer.
3. Open a folder in VS Code (File, Open Folder) and create `.mcp.json` at its root:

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

   `CCR_FILES` is the path of the export (any file name) or of a folder with `clean-core-*.json` files.
4. Trust the folder when VS Code asks, then reload the window (`Developer: Reload Window`).
5. Open the chat, choose **Agent**, and ask, for example, "What is the clean core share and what is it based on?". The server starts with this first message. Allow it when VS Code asks.

After a new export, restart the server: `MCP: List Servers`, `clean-core-readiness`, Restart Server.

## Configuration

The client passes two environment variables:

| Variable | Value |
|---|---|
| `CCR_FILES` | One or more JSON exports, or a folder with `clean-core-*.json` files (not its subfolders). Separate several with `;` on Windows and `:` on macOS and Linux. Use absolute paths. |
| `CCR_SHOW_AUTHORS` | `true` shows the user names of the authors. Without it they are `AUTHOR-1`, `AUTHOR-2`, ...; see [Privacy](#privacy). |

The simplest setup is one folder for the exports: save each new export there, and set `CCR_FILES` to the folder. The server loads the files once, at start: restart it after a new export.

In the JSON of a client configuration, a Windows path needs double backslashes (`C:\\exports`) or forward slashes (`C:/exports`).

## Clients

The examples start the server from npm and use `C:\dev\clean-core-exports` for the exports. On macOS and Linux, use the paths of your system. To start a build of the repository instead, replace `npx` and its arguments with `node` and the path of `mcp/dist/index.js`.

### VS Code with GitHub Copilot

`.mcp.json` at the root of your workspace:

```json
{
  "mcpServers": {
    "clean-core-readiness": {
      "command": "npx",
      "args": ["-y", "@nexform/clean-core-readiness-mcp"],
      "env": { "CCR_FILES": "C:\\dev\\clean-core-exports" }
    }
  }
}
```

1. Save the file and reload the window (`Developer: Reload Window`). The workspace must be trusted (`Workspaces: Manage Workspace Trust`).
2. Open the chat and choose **Agent**. **Ask** does not call tools, and a custom agent calls only the tools in its own list.
3. Ask a question. The server starts with the first message of the chat session; VS Code may ask whether you trust the server and, with manual permissions, before each tool call. All tools of the server only read.

The log of the server is under `MCP: List Servers` → `clean-core-readiness` → `Show Output`. It shows `Server 'clean-core-readiness' is running` once the server started, and, depending on how VS Code starts the server, the lines the server writes (`[server stderr] ... loaded <file>: schema version 2, <n> objects`).

Older versions of VS Code read `.vscode/mcp.json`, with the same entry under `servers` instead of `mcpServers` and `"type": "stdio"` added. If a server in `.vscode/mcp.json` fails with `has no installed config to restart`, move the entry to `.mcp.json` as above, and keep only one of the two files, so that the server is not listed twice.

### Claude Desktop

1. Quit Claude Desktop: it can overwrite changes made to the file while it runs.
2. Open `claude_desktop_config.json`: in the app, Settings, Developer, Edit config (or Settings, Desktop app, Manage next to Extensions, Edit config under Local MCP servers). The file is `%APPDATA%\Claude\claude_desktop_config.json` on Windows and `~/Library/Application Support/Claude/claude_desktop_config.json` on macOS.
3. Add the server under `mcpServers`:

   ```json
   {
     "mcpServers": {
       "clean-core-readiness": {
         "command": "npx",
         "args": ["-y", "@nexform/clean-core-readiness-mcp"],
         "env": { "CCR_FILES": "C:\\dev\\clean-core-exports" }
       }
     }
   }
   ```

4. Start Claude Desktop again.

On Windows, if Claude Desktop cannot start `npx`, use `"command": "cmd"` with `"args": ["/c", "npx", "-y", "@nexform/clean-core-readiness-mcp"]`.

An organization can turn local MCP servers off for Claude Desktop; then the server does not start.

### Claude Code

```sh
claude mcp add --env CCR_FILES=C:\dev\clean-core-exports --transport stdio clean-core-readiness -- npx -y @nexform/clean-core-readiness-mcp
```

On native Windows (not WSL), Claude Code starts `npx` through `cmd`: put `cmd /c` before `npx` in the command above.

By default the server is yours, in the current project only. `--scope user` adds it to all your projects; `--scope project` writes it into `.mcp.json` at the root of the project, for everyone who works there, and Claude Code asks for approval the first time it starts there:

```json
{
  "mcpServers": {
    "clean-core-readiness": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@nexform/clean-core-readiness-mcp"],
      "env": { "CCR_FILES": "C:\\dev\\clean-core-exports" }
    }
  }
}
```

`claude mcp list` shows whether the server is connected; `/mcp` shows it inside Claude Code.

### Eclipse with GitHub Copilot

Needs Eclipse 2024-09 or higher with the GitHub Copilot plugin. With Copilot Business or Enterprise, the policy "MCP servers in Copilot" of the organization must be on.

1. Click the Copilot icon in the status bar, then Edit preferences.
2. Expand GitHub Copilot and choose MCP.
3. Under Server Configurations, add:

   ```json
   {
     "servers": {
       "clean-core-readiness": {
         "type": "stdio",
         "command": "npx",
         "args": ["-y", "@nexform/clean-core-readiness-mcp"],
         "env": { "CCR_FILES": "C:\\dev\\clean-core-exports" }
       }
     }
   }
   ```

4. Apply. The tools icon of the Copilot Chat window lists the tools of the server.

### Other clients

Any MCP client that starts a local server over stdio works: the command is `npx` with the arguments `-y @nexform/clean-core-readiness-mcp` (or `node` with the path of `mcp/dist/index.js`), and the environment `CCR_FILES`.

## Tools

| Tool | Answers |
|---|---|
| `summary` | The basis, the warnings, clean core share, unused share, debt weights, per level A–D the objects, their usage, debt score and potential score, and the objects per next step. The place to start. |
| `list_objects` | The objects that pass the filters: level, usage, proposal, next step, type, package, author, upgrade risk (`findingsUpgrade` above 0), name. Sorted by debt score (default), potential score, executions or name. |
| `get_object` | Every member of one object: findings with the SAP object each uses and its successor, procedures that never ran, entry points, related object, retire cluster. |
| `retire_candidates` | The objects proposed for retirement that did not run, by package; the objects of one retire cluster together, also when they lie in several packages. |
| `quick_wins` | Objects in use with the next step *Delete procedure*, then *Use successor*, each by debt score, then potential score. |
| `impact_by_sap_object` | One row per SAP object that custom code uses: successor, worst level, debt, custom objects that use it and how many of them are in use, in the order of the report's *Impact by SAP object*. One SAP object named: its users. |
| `packages_and_trend` | The packages by debt score, and the trend over the runs of the ATC run series. |
| `compare` | Two exports of the same checked system: per object the level before and after (`BETTER`, `WORSE`, `SAME`) and the findings fixed and new, matched by check and message code as in *Compare with run*. Objects that entered or left the scope are listed apart. |
| `list_exports` | The loaded files, the one the tools use by default, and the files that failed, with the reason. |

With more than one file, every tool except `compare` and `list_exports` takes `export`: a file name (with or without `.json`) or a run ID. Without it, the tools use the newest export by `createdOn`. Names take `*` and `?` as wildcards; case does not matter. Lists come a page at a time (`limit`, `offset`), and `total` counts every match.

## What every answer carries

- **Basis:** the file, the ATC run (title, ID, checked system) and the usage data (description, system, period, days).
- **Warnings:** usage data of less than a year; usage data of the checked system itself; counts of the summary that differ from the objects of the file; findings that the file does not list. The agent passes them on.
- **Notice:** an answer that lists a Retire proposal, and every answer of `retire_candidates`, even with no candidates, says "Retire is a candidate, not a decision. The owner of the code decides." The notice is also the first warning, because some clients pass warnings on but drop other members and do not give the server instructions to the model.

An object with usage `UNKNOWN` is never reported as unused: its usage cannot be measured. An error comes back as plain text with the reason, for example `Unknown object CLAS ZCL_X in clean-core-sample.json.` or the path of a member that fails the schema check.

## Privacy

The answers of the tools go to the provider of the model that your client uses. Use exports you may share with that provider.

- **Authors:** the user who created an object is personal data. By default the server shows `AUTHOR-1`, `AUTHOR-2`, ... in the order the authors first appear: files by `createdOn`, oldest first, then by file name; objects in the order of the file. The numbers stay the same while the set of files stays the same. `CCR_SHOW_AUTHORS=true` shows the user names.
- **Not replaced:** names of objects and packages, the title of the ATC run, the description of the usage data, the message texts of ATC, and the names of entry points (transactions, reports, batch jobs, services). The export holds no source code.
- **Files:** the server reads only the files of `CCR_FILES`; an agent cannot make it read another file. It writes no file and opens no connection.

## Check by hand

The [MCP Inspector](https://github.com/modelcontextprotocol/inspector) calls the tools without an agent. It needs Node.js 22.23 or higher.

```sh
npx @modelcontextprotocol/inspector -e CCR_FILES=<path to an export> npx -y @nexform/clean-core-readiness-mcp
```

The browser opens. Connect, then Tools, List Tools: nine tools. Call `summary` and compare it with the header of the report for the same run: clean core share, objects per level and usage, debt and potential score.

Without the browser:

```sh
npx @modelcontextprotocol/inspector --cli -e CCR_FILES=<path to an export> npx -y @nexform/clean-core-readiness-mcp --method tools/call --tool-name summary
```

## When it does not work

- **Where the reasons are:** the server writes what it loaded and what failed to its error output (stderr), which most clients show in the log of the server. Some do not, or not always. `list_exports` lists the loaded files and those that failed, with the reason, in every client.
- **Schema check failed:** the message names the members that fail, for example `/objects/17/usage: must be one of USED, DERIVED, UNKNOWN, NOT USED`. An export of release 1.0 passes. In the root of the repository, `npm ci` and then `node scripts/check-schema.mjs <file>` show the same lines.
- **Schema version 1:** the file comes from release 0.7 and gives counts only. Export again with release 1.0 or later.
- **A new export is missing:** the server loads the files at start; restart it.
- **The server does not start:** check `node --version` (20 or higher). With `npx`: the first start needs access to the npm registry (behind a proxy, `npm config set proxy` and `https-proxy`). With a build of the repository: check the path of `dist/index.js`, and run `npm run build` in `mcp` after every pull.
- **An export is not loaded:** `CCR_FILES` points to a folder, and the file name does not start with `clean-core-` and end with `.json`. Rename the file, or point `CCR_FILES` to the file itself.
- **VS Code: `Cannot start an MCP server before the session runtime has been created`:** Start was pressed before the chat had a session. Send a message in the chat in **Agent** mode; the server starts with it.
- **VS Code: `has no installed config to restart`:** the server is in `.vscode/mcp.json`. Move it to `.mcp.json` at the root of the workspace (see [VS Code with GitHub Copilot](#vs-code-with-github-copilot)).
- **PowerShell: `npm.ps1 cannot be loaded because running scripts is disabled`:** the execution policy blocks the npm script. Use `npm.cmd` and `npx.cmd` in place of `npm` and `npx`, or run the commands in `cmd`.

## Limits

- The server knows what the export holds, and nothing more: no source code, no where-used list, no ATC run.
- `compare` needs two exports of the same checked system. An object whose findings a file does not list in full gets no new and fixed findings (`null`).
- A file of release 0.7 gives counts only.

## Development

The code is in [`mcp/src`](../mcp/src), the tests in [`mcp/test`](../mcp/test): every tool on [`docs/sample`](sample/clean-core-sample.json), a synthetic export of 10,000 objects made in the test, broken files, the MCP client of the SDK, and the built server over stdio. `npm run build`, then `npm test`. CI runs them on Node.js 22 and 24 (workflow `mcp`). The build copies the [JSON Schema](schema/clean-core-readiness.schema.json) into `mcp/dist` and the `LICENSE` into `mcp`. Release and publishing: [`mcp/README.md`](../mcp/README.md#release).
