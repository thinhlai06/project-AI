/* Rules of the web client without any DOM: reading the server answer, building the request for one dose.
   Used by app.js in the browser and by backend/tests/test_web_logic.mjs in Node. */
(function (root) {
  "use strict";

  const SESSIONS = [
    { key: "sang", label: "Sáng" },
    { key: "trua", label: "Trưa" },
    { key: "chieu", label: "Chiều" },
    { key: "toi", label: "Tối" },
  ];
  const MAX_COUNT = 10; // limit of the API for one line

  /** "2" -> 2 whole pills; "1/2" or "1.5" -> pills that cannot be checked by image; "" or "0" -> nothing. */
  function parseAmount(text) {
    const s = String(text == null ? "" : text).replace(/\s/g, "").replace(",", ".");
    if (!s) return { pills: 0, whole: false };
    let value;
    const fraction = s.match(/^(\d+)\/(\d+)$/);
    if (fraction) value = Number(fraction[2]) ? Number(fraction[1]) / Number(fraction[2]) : NaN;
    else value = Number(s);
    if (!Number.isFinite(value)) return { pills: 1, whole: false }; // unreadable: check by hand
    if (value <= 0) return { pills: 0, whole: false };
    const whole = !fraction && Number.isInteger(value) && value <= MAX_COUNT;
    return { pills: Math.ceil(value), whole };
  }

  /** Editable lines of the confirmation page from the answer of /v1/prescriptions/parse. */
  function fromParse(answer) {
    return (answer.lines || []).map((line, i) => {
      const amounts = {};
      for (const s of SESSIONS) amounts[s.key] = (line.schedule && line.schedule[s.key]) || "";
      return {
        id: "L" + (i + 1),
        rawName: line.raw_name,
        name: line.name || null,
        quantity: line.quantity,
        note: line.note || null,
        usage: line.usage_text || null,
        asNeeded: line.dose_type === "as_needed",
        unscheduled: false, // set by the user: schedule unknown, do not check by session
        needsReview: Boolean(line.needs_review),
        amounts,
      };
    });
  }

  function hasSchedule(line) {
    return SESSIONS.some((s) => parseAmount(line.amounts[s.key]).pills > 0);
  }

  /** Lines that block the confirmation: no schedule, not as needed, and the user has not decided yet. */
  function unresolved(lines) {
    return lines.filter((l) => !l.asNeeded && !l.unscheduled && !hasSchedule(l));
  }

  /** What one dose contains and the payload of /v1/pills/verify (see backend/API.md). */
  function buildDose(lines, session) {
    const sessionLines = [];
    const otherLines = [];
    const items = [];
    let unchecked = 0;
    for (const line of lines) {
      const scheduled = !line.asNeeded && !line.unscheduled;
      const amount = scheduled ? parseAmount(line.amounts[session]) : { pills: 0, whole: false };
      if (amount.pills > 0) {
        const checkable = Boolean(line.name) && amount.whole;
        items.push({
          id: line.id,
          title: line.rawName,
          amount: line.amounts[session],
          pills: amount.pills,
          note: line.note,
          checkable,
          why: checkable ? null : !line.name ? "Thuốc ngoài danh mục" : "Liều không phải viên nguyên",
        });
        if (checkable) sessionLines.push({ line_id: line.id, name: line.name, count: amount.pills });
        else unchecked += amount.pills; // part of this dose, so it is not listed as a drug of another dose
      } else if (line.name) {
        const sessions = scheduled ? SESSIONS.filter((s) => parseAmount(line.amounts[s.key]).pills > 0).map((s) => s.key) : [];
        otherLines.push({ line_id: line.id, name: line.name, sessions });
      }
    }
    const total = items.reduce((sum, item) => sum + item.pills, 0);
    const payload = sessionLines.length
      ? { session, session_lines: sessionLines, other_lines: otherLines, unchecked_count: unchecked, frame: null }
      : null;
    return { session, items, total, unchecked, payload };
  }

  /** Tone of the result banner. Only the status "green" of the server may look like a confirmed dose. */
  function tone(result) {
    if (result.status === "green") return "ok";
    if (result.pills.some((p) => p.status === "red")) return "bad";
    return "warn";
  }

  /** Refuse an answer that does not have the expected shape: it must never be shown as a result. */
  function checkResult(r) {
    const ok = r && ["green", "partial", "not_green"].includes(r.status) && typeof r.summary === "string" &&
      Array.isArray(r.pills) && Array.isArray(r.missing) &&
      r.pills.every((p) => ["green", "yellow", "red"].includes(p.status) && Array.isArray(p.box) && p.box.length === 4 &&
        typeof p.message === "string");
    if (!ok) throw new Error("unexpected answer");
    return r;
  }

  const api = { SESSIONS, parseAmount, fromParse, hasSchedule, unresolved, buildDose, tone, checkResult };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else root.MC = api;
})(typeof window !== "undefined" ? window : globalThis);
