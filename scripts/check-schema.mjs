// Checks JSON exports of the report against docs/schema/clean-core-readiness.schema.json
// (schema version 2, draft 2020-12).
//
// Usage:
//   npm run schema                            the sample, and three broken copies of it that must fail
//   node scripts/check-schema.mjs FILE ...    your own exports; nothing is written
//
// Exit code 1 when a file fails or a broken copy passes.
import { readFileSync } from "node:fs";
import Ajv2020Module from "ajv/dist/2020.js";

const Ajv2020 = Ajv2020Module.default ?? Ajv2020Module;
const schemaPath = new URL("../docs/schema/clean-core-readiness.schema.json", import.meta.url);
const samplePath = new URL("../docs/sample/clean-core-sample.json", import.meta.url);

const ajv = new Ajv2020({ allErrors: true, allowUnionTypes: true });
const validate = ajv.compile(JSON.parse(readFileSync(schemaPath, "utf8")));

// The report saves UTF-8; a byte order mark in front is not part of the JSON.
function readExport(path) {
  return JSON.parse(readFileSync(path, "utf8").replace(/^\uFEFF/, ""));
}

// "/objects/17/usage: must be equal to one of the allowed values", at most 20 lines
function errorsOf(errors) {
  const lines = errors.map((error) => `  ${error.instancePath || "/"}: ${error.message}`);
  return lines.length > 20 ? [...lines.slice(0, 20), `  and ${lines.length - 20} more`] : lines;
}

function check(name, data) {
  if (validate(data)) {
    console.log(`ok      ${name}`);
    return true;
  }
  console.log(`failed  ${name}`);
  console.log(errorsOf(validate.errors).join("\n"));
  return false;
}

let failed = false;
const files = process.argv.slice(2);

if (files.length > 0) {
  for (const file of files) {
    let data;
    try {
      data = readExport(file);
    } catch (error) {
      console.log(`failed  ${file}\n  ${error.message}`);
      failed = true;
      continue;
    }
    failed = !check(file, data) || failed;
  }
} else {
  const sample = readExport(samplePath);
  failed = !check("docs/sample/clean-core-sample.json", sample);

  // Each copy breaks one rule of the schema; each must fail, so the schema is known to catch it.
  const broken = [
    ["an object without usage", (data) => delete data.objects[0].usage],
    ["a level E", (data) => (data.objects[0].level = "E")],
    ["schemaVersion 3", (data) => (data.schemaVersion = 3)],
  ];
  for (const [name, breakIt] of broken) {
    const copy = structuredClone(sample);
    breakIt(copy);
    if (validate(copy)) {
      console.log(`passed  broken copy: ${name} - the schema must refuse it`);
      failed = true;
    } else {
      console.log(`refused broken copy: ${name}`);
    }
  }
}

process.exitCode = failed ? 1 : 0;
