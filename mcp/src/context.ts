import type { Authors } from "./authors.js";
import type { ExportSet } from "./exports.js";

/** What the tools read: the loaded exports and how authors are shown */
export interface Context {
  exports: ExportSet;
  authors: Authors;
}
