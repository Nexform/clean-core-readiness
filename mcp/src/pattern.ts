/**
 * A test for names: * stands for any characters, ? for one, case does not matter, and the
 * pattern covers the whole name. Without a pattern every name passes.
 */
export function nameMatcher(pattern: string | undefined): (name: string) => boolean {
  const trimmed = (pattern ?? "").trim();
  if (trimmed === "") {
    return () => true;
  }
  const source = [...trimmed]
    .map((char) => (char === "*" ? ".*" : char === "?" ? "." : char.replace(/[.+^${}()|[\]\\]/g, "\\$&")))
    .join("");
  const expression = new RegExp(`^${source}$`, "i");
  return (name) => expression.test(name);
}
