// Rules of the web client (backend/web/logic.js). Run: node backend/tests/test_web_logic.mjs
import assert from "node:assert/strict";
import { createRequire } from "node:module";

const MC = createRequire(import.meta.url)("../web/logic.js");
const line = (id, name, schedule, extra = {}) => ({ raw_name: id, name, schedule, dose_type: "regular", needs_review: false, ...extra });
const tests = {
  amounts() {
    assert.deepEqual(MC.parseAmount("2"), { pills: 2, whole: true });
    assert.deepEqual(MC.parseAmount("1/2"), { pills: 1, whole: false });
    assert.deepEqual(MC.parseAmount("1,5"), { pills: 2, whole: false });
    assert.deepEqual(MC.parseAmount(""), { pills: 0, whole: false });
    assert.equal(MC.parseAmount("20").whole, false);
  },
  dose_payload() {
    const lines = MC.fromParse({ lines: [
      line("A", "drug a", { sang: "2", toi: "1" }),
      line("B", "drug b", { toi: "1" }),
      line("C", null, { sang: "1" }), // not in the catalog
      line("D", "drug d", { sang: "1/2" }), // half pill
      line("E", "drug e", {}, { dose_type: "as_needed" }),
    ] });
    const dose = MC.buildDose(lines, "sang");
    assert.deepEqual(dose.payload.session_lines, [{ line_id: "L1", name: "drug a", count: 2 }]);
    // a drug of this dose that cannot be checked is counted, never listed as a drug of another dose
    assert.equal(dose.payload.unchecked_count, 2);
    assert.deepEqual(dose.payload.other_lines, [
      { line_id: "L2", name: "drug b", sessions: ["toi"] },
      { line_id: "L5", name: "drug e", sessions: [] },
    ]);
    assert.equal(dose.total, 4);
    assert.equal(MC.buildDose(lines, "trua").payload, null);
  },
  missing_schedule_blocks_confirmation() {
    const lines = MC.fromParse({ lines: [line("A", "drug a", {}, { dose_type: "missing_schedule" })] });
    assert.equal(MC.unresolved(lines).length, 1);
    lines[0].unscheduled = true;
    assert.equal(MC.unresolved(lines).length, 0);
    assert.equal(MC.buildDose(lines, "sang").total, 0); // never inferred
  },
  only_server_green_looks_confirmed() {
    const pill = (status) => ({ status, box: [0, 0, 1, 1], message: "m" });
    assert.equal(MC.tone({ status: "green", pills: [pill("green")] }), "ok");
    assert.equal(MC.tone({ status: "partial", pills: [pill("green")] }), "warn");
    assert.equal(MC.tone({ status: "not_green", pills: [pill("green")] }), "warn");
    assert.equal(MC.tone({ status: "not_green", pills: [pill("red")] }), "bad");
  },
  broken_answers_are_refused() {
    for (const bad of [null, {}, { status: "ok", summary: "x", pills: [], missing: [] }, { status: "green", pills: [], missing: [] },
      { status: "green", summary: "x", pills: [{ status: "blue", box: [0, 0, 1, 1], message: "" }], missing: [] }]) {
      assert.throws(() => MC.checkResult(bad));
    }
    assert.ok(MC.checkResult({ status: "not_green", summary: "x", pills: [], missing: [] }));
  },
};
for (const [name, test] of Object.entries(tests)) {
  test();
  console.log("ok", name);
}
