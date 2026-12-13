// Configuration from the environment of the server process:
//   CCR_FILES         one or more JSON exports, or a folder with clean-core-*.json files.
//                     Several entries are separated like PATH: ";" on Windows, ":" elsewhere.
//   CCR_SHOW_AUTHORS  "true" shows the user names of the authors; by default they are replaced
//                     by AUTHOR-1, AUTHOR-2, ... (tool results go to the provider of the model).
import { readdirSync, statSync } from "node:fs";
import { delimiter, join, resolve } from "node:path";
import { compareText } from "./model.js";

/** A file or folder of CCR_FILES that gives no export; the message says why. */
export interface LoadFailure {
  file: string;
  error: string;
}

export interface Config {
  /** The files to load, as absolute paths, each once */
  paths: string[];
  /** Entries of CCR_FILES that name no file to load */
  failures: LoadFailure[];
  showAuthors: boolean;
}

const EXPORT_FILE = /^clean-core-.*\.json$/i;

export function readConfig(env: NodeJS.ProcessEnv, cwd: string = process.cwd()): Config {
  const showAuthors = /^(true|1|yes)$/i.test((env.CCR_SHOW_AUTHORS ?? "").trim());
  const entries = (env.CCR_FILES ?? "")
    .split(delimiter)
    .map((entry) => entry.trim().replace(/^"(.*)"$/, "$1").trim())
    .filter((entry) => entry !== "");
  if (entries.length === 0) {
    return {
      paths: [],
      failures: [
        {
          file: "CCR_FILES",
          error:
            "CCR_FILES is not set. Set it to one or more JSON exports of the report, or to a folder " +
            "with clean-core-*.json files.",
        },
      ],
      showAuthors,
    };
  }

  const paths: string[] = [];
  const failures: LoadFailure[] = [];
  const add = (path: string) => {
    if (!paths.includes(path)) {
      paths.push(path);
    }
  };
  for (const entry of entries) {
    const path = resolve(cwd, entry);
    if (!isFolder(path)) {
      // a file, or a path that does not exist: the loader says which
      add(path);
      continue;
    }
    const files = readdirSync(path)
      .filter((name) => EXPORT_FILE.test(name))
      .sort(compareText);
    if (files.length === 0) {
      failures.push({ file: entry, error: `No clean-core-*.json file in the folder ${path}` });
    }
    for (const name of files) {
      add(join(path, name));
    }
  }
  return { paths, failures, showAuthors };
}

function isFolder(path: string): boolean {
  try {
    return statSync(path).isDirectory();
  } catch {
    return false;
  }
}
