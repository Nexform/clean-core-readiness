// The author of an object is the user who created it (TADIR): personal data. Tool results go to
// the provider of the model, so by default the server shows AUTHOR-1, AUTHOR-2, ... instead, in
// the order the authors first appear in the loaded files (files by createdOn, oldest first, then
// by file name; objects in the order of the file). CCR_SHOW_AUTHORS=true shows the user names.
import type { LoadedExport } from "./load.js";
import { compareText } from "./model.js";

export class Authors {
  readonly showNames: boolean;
  private readonly pseudonyms = new Map<string, string>();

  constructor(exports: readonly LoadedExport[], showNames: boolean) {
    this.showNames = showNames;
    const files = [...exports].sort(
      (a, b) => compareText(a.data.createdOn ?? "", b.data.createdOn ?? "") || compareText(a.file, b.file),
    );
    for (const loaded of files) {
      for (const object of loaded.data.objects) {
        if (object.author !== "" && !this.pseudonyms.has(object.author)) {
          this.pseudonyms.set(object.author, `AUTHOR-${this.pseudonyms.size + 1}`);
        }
      }
    }
  }

  /** The author as the answers show it */
  shown(author: string): string {
    return this.showNames || author === "" ? author : (this.pseudonyms.get(author) ?? author);
  }

  /** The author is the one named, as the answers show it; case does not matter */
  is(author: string, named: string): boolean {
    return this.shown(author).toUpperCase() === named.trim().toUpperCase();
  }
}
