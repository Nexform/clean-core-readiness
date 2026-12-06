// Writes docs/sample/clean-core-sample.json, .html and .txt (the console output): the real export of the real assessment,
// run off-stack on the synthetic data of test/sample/zcl_ccr_sample.clas.abap.
// Usage: npm run sample   (transpiles first). The JSON is indented for reading; the tool
// writes it on one line.
import { mkdirSync, writeFileSync } from "node:fs";
import "../output/init.mjs";

const { zcl_ccr_sample: Sample } = await import("../output/project/zcl_ccr_sample.clas.mjs");
const sample = await new Sample().constructor_();
const json = (await sample.json()).get();
const html = (await sample.html()).get();
const text = (await sample.text()).get();

mkdirSync("docs/sample", { recursive: true });
writeFileSync("docs/sample/clean-core-sample.json", JSON.stringify(JSON.parse(json), null, 2) + "\n");
writeFileSync("docs/sample/clean-core-sample.html", html + "\n");
writeFileSync("docs/sample/clean-core-sample.txt", text);
console.log(`sample: ${JSON.parse(json).objects.length} objects written to docs/sample`);
