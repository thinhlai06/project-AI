/* MediCheck web client: two flows (read a prescription, check the pills of one dose). Everything stays in the memory of
   this page; nothing is written to storage. */
(function () {
  "use strict";
  const { SESSIONS, parseAmount, fromParse, unresolved, buildDose, tone, checkResult } = window.MC;
  const UPLOAD_SIDE = 2048; // size of the photograph measured in the evaluation (ADR-014)
  const UPLOAD_QUALITY = 0.85;
  const AMOUNTS = ["", "1/2", "1", "1.5", "2", "3", "4"];
  const STEPS = ["Đơn thuốc", "Xác nhận", "Chọn buổi", "Chụp thuốc", "Kết quả"];
  const PILL = {
    green: { label: "Khớp đơn", icon: "check" },
    yellow: { label: "Chưa xác nhận", icon: "question" },
    red: { label: "Không đúng", icon: "cross" },
  };

  const view = document.getElementById("view");
  let catalog = [];
  let state;
  let ticket = 0; // answers of requests made before the user left a page are ignored

  function reset() {
    if (state && state.photo) URL.revokeObjectURL(state.photo.url);
    ticket += 1;
    state = { view: "home", lines: [], diagnosis: null, date: null, session: null, photo: null, result: null, error: null };
  }

  // ---------------------------------------------------------------- DOM helpers (text is never parsed as HTML)
  function h(tag, attrs, ...children) {
    const node = tag.startsWith("svg:") ? document.createElementNS("http://www.w3.org/2000/svg", tag.slice(4)) : document.createElement(tag);
    for (const [key, value] of Object.entries(attrs || {})) {
      if (value === null || value === undefined || value === false) continue;
      if (key.startsWith("on")) node.addEventListener(key.slice(2), value);
      else node.setAttribute(key, value === true ? "" : value);
    }
    for (const child of children.flat(Infinity)) {
      if (child === null || child === undefined || child === false) continue;
      node.append(child instanceof Node ? child : document.createTextNode(String(child)));
    }
    return node;
  }

  const ICONS = {
    check: "M5 13l4.5 4.5L19 7",
    cross: "M7 7l10 10M17 7L7 17",
    question: "M9 9a3 3 0 1 1 4.2 2.75c-.8.35-1.2 1-1.2 1.85V14M12 18v.2",
    upload: "M12 16V4m0 0L7.5 8.500M12 4l4.5 4.500M5 15v3a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-3",
    camera: "M4 8h3l1.5-2.500h7L17 8h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1zm8 8.500a3.500 3.500 0 1 0 0-7 3.500 3.500 0 0 0 0 7z",
    arrow: "M5 12h14m0 0l-5-5m5 5l-5 5",
    back: "M19 12H5m0 0l5-5m-5 5l5 5",
    sun: "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.500M17.500 17.500L19 19M19 5l-1.500 1.500M6.500 17.500L5 19",
    noon: "M12 6.500a5.500 5.500 0 1 0 0 11 5.500 5.500 0 0 0 0-11zM12 1.500v2.500m0 16v2.500M1.500 12H4m16 0h2.500M4.500 4.500l1.800 1.800m11.400 11.400l1.800 1.800M19.500 4.500l-1.800 1.800M6.300 17.700l-1.800 1.800",
    dusk: "M4 17h16M7 17a5 5 0 0 1 10 0M12 5v4m-6.500.500L7 11m11.500-1.500L17 11M7 21h10",
    moon: "M19 14.500A8 8 0 0 1 9.500 5a8 8 0 1 0 9.500 9.500z",
    info: "M12 11v6m0-9.800V7M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z",
  };
  const SESSION_ICON = { sang: "sun", trua: "noon", chieu: "dusk", toi: "moon" };

  function icon(name, cls) {
    return h("svg:svg", { viewBox: "0 0 24 24", class: "icon " + (cls || ""), "aria-hidden": "true" }, h("svg:path", { d: ICONS[name] }));
  }

  const button = (label, onclick, opts = {}) =>
    h("button", { type: "button", class: opts.kind || "primary", onclick, disabled: opts.disabled, id: opts.id },
      opts.icon && icon(opts.icon), h("span", null, label));

  function go(name, extra) {
    ticket += 1;
    Object.assign(state, { error: null }, extra, { view: name });
    render(true);
  }

  function fileInput(id, accept, onfile, capture) {
    return h("input", {
      type: "file", id, accept, capture, class: "hidden", tabindex: "-1",
      onchange: (e) => { const f = e.target.files[0]; e.target.value = ""; if (f) onfile(f); },
    });
  }

  const pick = (id) => () => document.getElementById(id).click();
  const errorBox = () => state.error && h("div", { class: "notice bad", role: "alert" }, icon("cross"), h("p", null, state.error));
  const sessionLabel = (key) => SESSIONS.find((s) => s.key === key).label;

  // ---------------------------------------------------------------- server calls
  async function call(url, options, timeoutMs) {
    const abort = new AbortController();
    const timer = setTimeout(() => abort.abort(), timeoutMs);
    try {
      const response = await fetch(url, { ...options, signal: abort.signal });
      if (!response.ok) {
        const error = new Error("http " + response.status);
        error.status = response.status;
        throw error;
      }
      return await response.json();
    } finally {
      clearTimeout(timer);
    }
  }

  async function readPrescription(file) {
    go("reading");
    const mine = ticket;
    try {
      const form = new FormData();
      form.append("file", file, file.name || "don_thuoc");
      const answer = await call("/v1/prescriptions/parse", { method: "POST", body: form }, 90000);
      if (mine !== ticket) return;
      const lines = fromParse(answer);
      if (!lines.length) return go("home", { error: "Không đọc được dòng thuốc nào. Hãy chọn ảnh rõ hơn hoặc file PDF của đơn." });
      go("confirm", { lines, diagnosis: answer.diagnosis, date: answer.issued_date, result: null });
    } catch (e) {
      if (mine !== ticket) return;
      go("home", { error: e.status === 400 ? "Không đọc được file này. Hãy chọn ảnh JPG, PNG hoặc PDF của đơn." : "Không kết nối được máy chủ. Hãy thử lại." });
    }
  }

  /** Rotate by the EXIF tag and reduce the photograph to the size used in the evaluation. */
  async function preparePhoto(file) {
    const bitmap = await createImageBitmap(file, { imageOrientation: "from-image" });
    const scale = Math.min(1, UPLOAD_SIDE / Math.max(bitmap.width, bitmap.height));
    const canvas = document.createElement("canvas");
    canvas.width = Math.round(bitmap.width * scale);
    canvas.height = Math.round(bitmap.height * scale);
    const context = canvas.getContext("2d");
    context.imageSmoothingQuality = "high";
    context.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
    bitmap.close();
    const blob = await new Promise((resolve, reject) =>
      canvas.toBlob((b) => (b ? resolve(b) : reject(new Error("encode"))), "image/jpeg", UPLOAD_QUALITY));
    return { blob, width: canvas.width, height: canvas.height, url: URL.createObjectURL(blob) };
  }

  async function checkDose(file) {
    const dose = buildDose(state.lines, state.session);
    go("checking");
    const mine = ticket;
    let photo;
    try {
      photo = await preparePhoto(file);
    } catch (e) {
      if (mine === ticket) go("capture", { error: "Không mở được ảnh này. Hãy chụp lại hoặc chọn ảnh JPG, PNG." });
      return;
    }
    if (mine !== ticket) return URL.revokeObjectURL(photo.url);
    if (state.photo) URL.revokeObjectURL(state.photo.url);
    state.photo = photo;
    render(false);
    try {
      const form = new FormData();
      form.append("image", photo.blob, "lieu_thuoc.jpg");
      form.append("payload", JSON.stringify(dose.payload));
      const answer = checkResult(await call("/v1/pills/verify", { method: "POST", body: form }, 30000));
      if (mine === ticket) go("result", { result: answer });
    } catch (e) {
      if (mine !== ticket) return;
      const what = e.status === 400 ? "Máy chủ không đọc được ảnh."
        : e.status ? "Máy chủ đang gặp lỗi."
        : e.name === "TypeError" || e.name === "AbortError" ? "Không kết nối được máy chủ."
        : "Máy chủ trả về kết quả không đọc được.";
      go("capture", { error: what + " Chưa kiểm được thuốc: hãy chụp lại, hoặc kiểm theo vỏ hộp." });
    }
  }

  // ---------------------------------------------------------------- pages
  const pages = {
    home() {
      return [
        h("section", { class: "hero" },
          h("div", null,
            h("h1", null, "Kiểm thuốc theo đơn bằng ảnh"),
            h("p", { class: "lead" }, "Tải đơn thuốc lên, xem lại các dòng đã đọc, rồi chụp những viên sắp uống để đối chiếu."),
            h("ol", { class: "how" },
              h("li", null, h("b", null, "1"), "Tải ảnh hoặc PDF đơn thuốc"),
              h("li", null, h("b", null, "2"), "Xác nhận tên thuốc và buổi uống"),
              h("li", null, h("b", null, "3"), "Chụp các viên trên lòng bàn tay"))),
          h("div", { class: "card drop", id: "drop",
              ondragover: (e) => { e.preventDefault(); e.currentTarget.classList.add("over"); },
              ondragleave: (e) => e.currentTarget.classList.remove("over"),
              ondrop: (e) => { e.preventDefault(); const f = e.dataTransfer.files[0]; if (f) readPrescription(f); } },
            h("div", { class: "drop-mark" }, icon("upload")),
            h("h2", null, "Đơn thuốc của bạn"),
            h("p", { class: "muted" }, "Kéo file vào đây, hoặc bấm nút bên dưới. Nhận JPG, PNG, PDF."),
            button("Chọn đơn thuốc", pick("rx-file"), { icon: "upload", id: "choose-rx" }),
            button("Chụp đơn giấy", pick("rx-camera"), { kind: "link", icon: "camera" }),
            fileInput("rx-file", "image/*,application/pdf", readPrescription),
            fileInput("rx-camera", "image/*", readPrescription, "environment"),
            errorBox())),
      ];
    },

    reading: () => [busy("Đang đọc đơn thuốc…", "Thường mất khoảng 5 đến 10 giây.")],

    confirm() {
      const waiting = unresolved(state.lines);
      const date = state.date && state.date.split("-").reverse().join("/");
      return [
        heading("Xem lại đơn thuốc", "So từng dòng với đơn của bạn. Sửa chỗ sai bằng cách chọn."),
        (state.diagnosis || date) && h("p", { class: "meta" },
          date && h("span", null, h("b", null, "Ngày kê: "), date),
          state.diagnosis && h("span", null, h("b", null, "Chẩn đoán: "), state.diagnosis)),
        h("div", { class: "lines" }, state.lines.map(lineCard)),
        h("div", { class: "actions" },
          waiting.length > 0 && h("p", { class: "notice warn", role: "status" }, icon("question"),
            h("span", null, `Còn ${waiting.length} dòng chưa có buổi uống. Hãy chọn buổi theo lời dặn của bác sĩ, hoặc đánh dấu không kiểm.`)),
          button("Đúng rồi, dùng đơn này", () => go("sessions"), { disabled: waiting.length > 0, icon: "check", id: "confirm-rx" }),
          button("Chọn đơn khác", () => { reset(); render(true); }, { kind: "link", icon: "back" })),
      ];
    },

    sessions() {
      const asNeeded = state.lines.filter((l) => l.asNeeded);
      const unscheduled = state.lines.filter((l) => !l.asNeeded && l.unscheduled);
      return [
        heading("Bạn sắp uống thuốc buổi nào?", "Chọn một buổi để xem thuốc và kiểm bằng ảnh."),
        h("div", { class: "sessions" }, SESSIONS.map((s) => {
          const dose = buildDose(state.lines, s.key);
          return h("button", { type: "button", class: "session", disabled: dose.total === 0, "data-session": s.key,
              onclick: () => go("capture", { session: s.key, result: null }) },
            icon(SESSION_ICON[s.key]),
            h("b", null, s.label),
            h("span", null, dose.total === 0 ? "Không có thuốc" : `${dose.items.length} thuốc · ${dose.total} viên`));
        })),
        asNeeded.length > 0 && extraList("Thuốc dùng khi cần (không thuộc buổi nào)", asNeeded),
        unscheduled.length > 0 && extraList("Thuốc chưa rõ buổi uống (không kiểm)", unscheduled),
        h("div", { class: "actions" }, button("Xem lại đơn", () => go("confirm"), { kind: "link", icon: "back" })),
      ];
    },

    capture() {
      const dose = buildDose(state.lines, state.session);
      const label = sessionLabel(state.session).toLowerCase();
      return [
        heading(`Thuốc buổi ${label}`, `Lấy đúng ${dose.total} viên dưới đây.`),
        errorBox(),
        h("div", { class: "split" },
          h("ul", { class: "card dose" }, dose.items.map((item) =>
            h("li", null,
              h("span", { class: "count" }, item.amount, h("small", null, "viên")),
              h("span", { class: "grow" }, h("b", null, item.title), item.note && h("em", null, item.note),
                !item.checkable && h("span", { class: "tag warn" }, `${item.why}: kiểm theo vỏ hộp`))))),
          h("div", { class: "card shoot" },
            h("ul", { class: "tips" },
              h("li", null, "Đặt các viên lên lòng bàn tay hoặc mặt phẳng, không chồng lên nhau."),
              h("li", null, "Chụp đủ sáng, giữ máy chắc tay."),
              h("li", null, "Trong ảnh chỉ có thuốc của buổi này.")),
            dose.payload
              ? [button("Chụp ảnh thuốc", pick("pill-camera"), { icon: "camera", id: "shoot" }),
                 button("Chọn ảnh có sẵn", pick("pill-file"), { kind: "link", icon: "upload" }),
                 fileInput("pill-camera", "image/*", checkDose, "environment"),
                 fileInput("pill-file", "image/*", checkDose)]
              : h("p", { class: "notice warn" }, icon("question"), h("span", null, "Buổi này không có thuốc nào kiểm được bằng hình. Hãy kiểm theo vỏ hộp.")))),
        h("div", { class: "actions" }, button("Chọn buổi khác", () => go("sessions"), { kind: "link", icon: "back" })),
      ];
    },

    checking: () => [
      busy("Đang kiểm thuốc…", "Thường mất vài giây."),
      state.photo && h("img", { class: "preview", src: state.photo.url, alt: "Ảnh đang được kiểm" }),
    ],

    result() {
      const r = state.result;
      const t = tone(r);
      const dose = buildDose(state.lines, state.session);
      const byHand = dose.items.filter((item) => !item.checkable);
      const confirmed = r.status === "green";
      return [
        h("section", { class: "banner " + t, role: "status", "aria-live": "assertive" },
          h("span", { class: "badge" }, icon(t === "ok" ? "check" : t === "bad" ? "cross" : "question")),
          h("div", null,
            h("p", { class: "kicker" }, `Buổi ${sessionLabel(state.session).toLowerCase()} · ${confirmed ? "Khớp đơn" : "Chưa khớp đơn"}`),
            h("h1", null, r.summary))),
        h("div", { class: "split result" },
          h("figure", { class: "card photo" },
            markedPhoto(r),
            h("figcaption", { class: "legend" },
              Object.entries(PILL).map(([key, p]) => h("span", { class: "key " + key }, h("i"), p.label)))),
          h("div", null,
            h("ol", { class: "pills" }, r.pills.map((p, i) =>
              h("li", { class: "card " + p.status, tabindex: "0", "data-pill": i,
                  onmouseenter: () => highlight(i), onmouseleave: () => highlight(null), onfocus: () => highlight(i), onblur: () => highlight(null) },
                h("span", { class: "num" }, i + 1),
                h("span", { class: "grow" }, h("b", null, icon(PILL[p.status].icon), PILL[p.status].label), h("span", null, p.message))))),
            r.missing.length > 0 && h("div", { class: "card missing" }, h("h2", null, "Còn thiếu"),
              h("ul", null, r.missing.map((m) => h("li", null, `${m.count} viên ${m.name}`)))),
            byHand.length > 0 && h("div", { class: "card missing" }, h("h2", null, "Kiểm theo vỏ hộp"),
              h("ul", null, byHand.map((item) => h("li", null, `${item.amount} viên ${item.title}`)))))),
        h("div", { class: "actions" },
          confirmed
            ? button("Kiểm buổi khác", () => go("sessions"), { icon: "arrow", id: "next" })
            : button("Chụp lại", () => go("capture", { result: null }), { icon: "camera", id: "retake" }),
          !confirmed && button("Chọn buổi khác", () => go("sessions"), { kind: "link", icon: "back" })),
      ];
    },
  };

  // ---------------------------------------------------------------- parts of pages
  function heading(title, text) {
    return h("header", { class: "title" }, h("h1", null, title), text && h("p", { class: "lead" }, text));
  }

  function busy(title, text) {
    return h("section", { class: "busy", role: "status" }, h("div", { class: "spinner", "aria-hidden": "true" }), h("h1", null, title), h("p", { class: "muted" }, text));
  }

  function extraList(title, lines) {
    return h("div", { class: "card missing" }, h("h2", null, title),
      h("ul", null, lines.map((l) => h("li", null, l.rawName, l.usage && h("em", null, " – " + l.usage)))));
  }

  function lineCard(line, index) {
    const change = (fn) => (e) => { fn(e.target); render(false, e.target.id); };
    const nameId = `name-${line.id}`;
    const review = line.needsReview;
    return h("article", { class: "card line" + (review ? " review" : "") },
      h("div", { class: "line-head" },
        h("span", { class: "num" }, index + 1),
        h("div", { class: "grow" }, h("h2", null, line.rawName),
          h("p", { class: "muted" }, [line.quantity != null && `Số lượng: ${line.quantity}`, line.note].filter(Boolean).join(" · "))),
        review && h("span", { class: "tag warn" }, "Cần xem lại")),
      h("label", { class: "field", for: nameId }, "Tên trong danh mục",
        h("select", { id: nameId, onchange: change((t) => { line.name = t.value || null; }) },
          h("option", { value: "", selected: !line.name }, "Không có trong danh mục – kiểm theo vỏ hộp"),
          catalog.concat(line.name && !catalog.includes(line.name) ? [line.name] : [])
            .map((name) => h("option", { value: name, selected: name === line.name }, name)))),
      line.asNeeded
        ? h("p", { class: "notice info" }, icon("info"), h("span", null, `Thuốc dùng khi cần, không xếp vào buổi. ${line.usage || ""}`))
        : [
          h("fieldset", { class: "amounts", disabled: line.unscheduled },
            h("legend", null, "Số viên mỗi buổi"),
            SESSIONS.map((s) => {
              const id = `${line.id}-${s.key}`;
              const value = line.amounts[s.key];
              const options = AMOUNTS.includes(value) ? AMOUNTS : AMOUNTS.concat(value);
              return h("label", { for: id, class: parseAmount(value).pills ? "on" : "" }, s.label,
                h("select", { id, onchange: change((t) => { line.amounts[s.key] = t.value; }) },
                  options.map((a) => h("option", { value: a, selected: a === value }, a || "–"))));
            })),
          (line.unscheduled || !SESSIONS.some((s) => parseAmount(line.amounts[s.key]).pills)) &&
            h("label", { class: "check" },
              h("input", { type: "checkbox", id: `${line.id}-skip`, checked: line.unscheduled, onchange: change((t) => { line.unscheduled = t.checked; }) }),
              "Chưa rõ buổi uống – không kiểm thuốc này"),
        ]);
  }

  /** The photograph with one frame per pill: solid = matches, dashed = not confirmed, thick = wrong. */
  function markedPhoto(r) {
    const { width, height, url } = state.photo;
    const unit = Math.max(width, height) / 100;
    const radius = unit * 2.4;
    const marks = r.pills.map((p, i) => ({ i, status: p.status, x1: p.box[0] * width, y1: p.box[1] * height, x2: p.box[2] * width, y2: p.box[3] * height }));
    const group = (m, ...shapes) => h("svg:g", { class: "mark " + m.status, "data-mark": m.i }, shapes);
    const placed = [];
    // the number sits on the first corner of its box that no other number covers
    for (const m of marks) {
      const corners = [[m.x1, m.y1], [m.x2, m.y1], [m.x1, m.y2], [m.x2, m.y2]];
      const free = corners.find(([x, y]) => placed.every(([px, py]) => Math.hypot(px - x, py - y) > radius * 2));
      const [x, y] = free || corners[0];
      m.badge = [Math.min(Math.max(x, radius), width - radius), Math.min(Math.max(y, radius), height - radius)];
      placed.push(m.badge);
    }
    return h("svg:svg", { viewBox: `0 0 ${width} ${height}`, class: "marked", role: "img", "aria-label": `Ảnh thuốc, ${marks.length} viên được đánh số` },
      h("svg:image", { href: url, width, height }),
      // all frames first, then all numbers, so that no frame hides a number
      marks.map((m) => group(m, h("svg:rect", { x: m.x1, y: m.y1, width: m.x2 - m.x1, height: m.y2 - m.y1, rx: unit * 0.8,
        "stroke-width": unit * (m.status === "red" ? 1.1 : 0.6), "stroke-dasharray": m.status === "yellow" ? `${unit * 1.6} ${unit}` : null }))),
      marks.map((m) => group(m, h("svg:circle", { cx: m.badge[0], cy: m.badge[1], r: radius }),
        h("svg:text", { x: m.badge[0], y: m.badge[1], "font-size": radius * 1.25 }, m.i + 1))));
  }

  function highlight(index) {
    view.querySelectorAll("[data-mark]").forEach((g) => g.classList.toggle("dim", index !== null && g.dataset.mark !== String(index)));
  }

  function render(moveFocus, keepId) {
    const y = window.scrollY;
    view.dataset.view = state.view;
    view.replaceChildren(...pages[state.view]().flat(Infinity).filter(Boolean));
    const current = { home: 0, reading: 0, confirm: 1, sessions: 2, capture: 3, checking: 3, result: 4 }[state.view];
    document.getElementById("steps").replaceChildren(...STEPS.map((label, i) =>
      h("li", { class: i < current ? "done" : i === current ? "now" : "", "aria-current": i === current ? "step" : null },
        h("b", null, i < current ? icon("check") : i + 1), h("span", null, label))));
    if (moveFocus) {
      window.scrollTo(0, 0);
      view.focus({ preventScroll: true });
    } else {
      window.scrollTo(0, y);
      if (keepId && document.getElementById(keepId)) document.getElementById(keepId).focus({ preventScroll: true });
    }
  }

  document.getElementById("home").addEventListener("click", () => {
    if (state.lines.length && !window.confirm("Bỏ đơn đang xem và bắt đầu lại?")) return;
    reset();
    render(true);
  });

  reset();
  render(false);
  call("/v1/catalog", {}, 15000).then((answer) => {
    catalog = answer.names;
    document.getElementById("catalog-size").textContent = catalog.length;
    if (state.view === "confirm") render(false);
  }).catch(() => {
    if (state.view === "home") go("home", { error: "Không kết nối được máy chủ. Hãy kiểm máy chủ rồi tải lại trang." });
  });
})();
