// Name guard for the ABAP sources: two mistakes that abaplint and the transpiler accept, but
// that the ABAP compiler refuses, so the code does not activate in the system.
//
// 1. A class or interface with a type and a method (or an attribute and a method) of the same
//    name: ZIF_CCR_ATC_READER with type and method RUNS (#7), FINDING_DETAILS (#24).
// 2. A method that declares a name both as the variable of a FOR expression and as a data
//    object: ZCL_CCR_CLASSIFIER, "FOR object IN objects" and DATA(object) (#38, fixed in #39).
// 3. A class or interface whose description in the abapGit XML differs from the short text of
//    its ABAP Doc ("! <p class="shorttext synchronized" ...>): the system takes the short text,
//    and abapGit then shows a difference after every pull (#46, #47, fixed in #49).
// 4. A selection text longer than 22 characters: the selection screen cuts it ("Previous run
//    to compar", "HTML summary (download", #46, #47, fixed in #50).
// 5. An ALV column header longer than 10 characters without a short text: a narrow column
//    shows the first 10 characters: "Procedure " for both "Procedure class" and "Procedure
//    runs" (fixed in #51), "Related ob".
//    Read from the column lists of a program: ( name = 'X' text = TEXT-c01 short = TEXT-c02 )
//    and |X;{ TEXT-c01 };{ TEXT-c02 }|.
//
// Usage: node scripts/check-names.mjs [folder ...]   (default: src). Exit code 1 on a finding.
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const folders = process.argv.length > 2 ? process.argv.slice(2) : ["src"];

function abapFiles(folder) {
  return readdirSync(folder).flatMap((name) => {
    const path = join(folder, name);
    if (statSync(path).isDirectory()) return abapFiles(path);
    return path.endsWith(".abap") ? [path] : [];
  });
}

// Source lines without comments and literals, in lower case, with their line numbers.
function codeLines(text) {
  return text.split(/\r?\n/).map((raw, index) => {
    let line = raw.startsWith("*") ? "" : raw;
    line = line.replace(/`[^`]*`/g, "``").replace(/'[^']*'/g, "''").replace(/\|[^|]*\|/g, "||");
    const comment = line.indexOf('"');
    if (comment >= 0) line = line.slice(0, comment);
    return { number: index + 1, text: line.toLowerCase() };
  });
}

// Blocks between a start and an end statement, e.g. the definition part of each class.
function blocks(lines, start, end) {
  const result = [];
  let current = null;
  for (const line of lines) {
    if (!current) {
      const match = line.text.match(start);
      if (match) current = { name: match[1], lines: [] };
    } else if (end.test(line.text)) {
      result.push(current);
      current = null;
    } else {
      current.lines.push(line);
    }
  }
  return result;
}

function collect(lines, pattern) {
  const names = new Map();
  for (const line of lines) {
    for (const match of line.text.matchAll(pattern)) {
      if (!names.has(match[1])) names.set(match[1], line.number);
    }
  }
  return names;
}

const findings = [];

for (const file of folders.flatMap(abapFiles)) {
  const lines = codeLines(readFileSync(file, "utf8"));

  // 1. components of one class or interface definition share one namespace
  const definitions = [
    ...blocks(lines, /^\s*class\s+(\S+)\s+definition\b/, /^\s*endclass\./),
    ...blocks(lines, /^\s*interface\s+(\S+?)\.?\s/, /^\s*endinterface\./),
  ];
  for (const definition of definitions) {
    const methods = collect(definition.lines, /^\s*(?:class-)?methods:?\s+(\w+)/g);
    const others = new Map([
      ...collect(definition.lines, /^\s*types:?\s+(?:begin of\s+)?(\w+)/g),
      ...collect(definition.lines, /^\s*(?:class-)?data:?\s+(\w+)/g),
      ...collect(definition.lines, /^\s*constants:?\s+(?:begin of\s+)?(\w+)/g),
    ]);
    for (const [name, number] of methods) {
      if (others.has(name)) {
        findings.push(`${file}:${number}: ${definition.name} has a method and a type, attribute or constant ` +
          `named ${name.toUpperCase()} (line ${others.get(name)}): the class does not activate`);
      }
    }
  }

  // 2. a FOR variable must not be declared again as a data object of the same method
  for (const method of blocks(lines, /^\s*method\s+([\w~]+)\s*\./, /^\s*endmethod\./)) {
    const forVariables = collect(method.lines, /\bfor\s+(\w+)\s+(?:in|=)\s/g);
    const dataObjects = new Map([
      ...collect(method.lines, /\bdata\((\w+)\)/g),
      ...collect(method.lines, /^\s*data:?\s+(\w+)/g),
    ]);
    for (const [name, number] of forVariables) {
      if (dataObjects.has(name)) {
        findings.push(`${file}:${dataObjects.get(name)}: method ${method.name.toUpperCase()} declares ` +
          `${name.toUpperCase()} as a data object and as a FOR variable (line ${number}): it does not activate`);
      }
    }
  }
}

for (const folder of folders) {
  for (const file of abapFiles(folder).filter((path) => /\.(clas|intf)\.abap$/.test(path))) {
    const shortText = readFileSync(file, "utf8").match(/shorttext synchronized[^>]*>([^<]*)</);
    if (!shortText) continue;
    const xml = readFileSync(file.replace(/\.abap$/, ".xml"), "utf8").match(/<DESCRIPT>([^<]*)</);
    if (xml && xml[1] !== shortText[1]) {
      findings.push(`${file}: the short text "${shortText[1]}" differs from the description "${xml[1]}" ` +
                    `of the XML: abapGit would show a difference after every pull`);
    }
  }
}
const selectionTextLength = 22;
for (const folder of folders) {
  for (const file of readdirSync(folder).filter((name) => name.endsWith(".prog.xml")).map((name) => join(folder, name))) {
    const items = readFileSync(file, "utf8").matchAll(/<ID>S<\/ID>\s*<KEY>([^<]*)<\/KEY>\s*<ENTRY>([^<]*)<\/ENTRY>/g);
    for (const [, key, entry] of items) {
      const text = entry.trimStart();
      if (text.length > selectionTextLength) {
        findings.push(`${file}: selection text of ${key} "${text}" has ${text.length} characters; ` +
                      `the screen shows ${selectionTextLength}`);
      }
    }
  }
}
const shortTextLength = 10;
const columnPatterns = [
  /\(\s*name\s*=\s*'(\w+)'\s+text\s*=\s*text-(\w+)(?:\s+short\s*=\s*text-(\w+))?\s*\)/gi,
  /\|(\w+);\{\s*text-(\w+)\s*\}(?:;\{\s*text-(\w+)\s*\})?\|/gi,
];
for (const folder of folders) {
  for (const file of readdirSync(folder).filter((name) => name.endsWith(".prog.abap")).map((name) => join(folder, name))) {
    const pool = new Map();
    const xml = readFileSync(file.replace(/\.abap$/, ".xml"), "utf8");
    for (const [, key, entry] of xml.matchAll(/<ID>I<\/ID>\s*<KEY>([^<]*)<\/KEY>\s*<ENTRY>([^<]*)<\/ENTRY>/g)) {
      pool.set(key.toLowerCase(), entry);
    }
    const source = readFileSync(file, "utf8");
    for (const pattern of columnPatterns) {
      for (const [, column, textKey, shortKey] of source.matchAll(pattern)) {
        const text = pool.get(textKey.toLowerCase()) ?? "";
        const short = shortKey ? pool.get(shortKey.toLowerCase()) ?? "" : "";
        if (!shortKey && text.length > shortTextLength) {
          findings.push(`${file}: column ${column.toUpperCase()} "${text}" has ${text.length} characters and no ` +
                        `short text; a narrow column shows "${text.slice(0, shortTextLength)}"`);
        } else if (short.length > shortTextLength) {
          findings.push(`${file}: short text "${short}" of column ${column.toUpperCase()} has ${short.length} ` +
                        `characters; a short text holds ${shortTextLength}`);
        }
      }
    }
  }
}
for (const finding of findings) console.error(finding);
console.log(`check-names: ${findings.length} finding(s)`);
process.exit(findings.length > 0 ? 1 : 0);
