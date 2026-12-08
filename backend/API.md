# MediCheck AI – hướng dẫn API

Máy chủ FastAPI chạy các mô hình ONNX trên CPU (2 mô hình kiểm thuốc + 2 mô hình đọc đơn). **Giao diện không chạy mô hình**: chỉ gửi ảnh lên và hiển thị kết quả.

## Chạy máy chủ

```bash
# từ thư mục gốc repo (cần Python 3.10+)
pip install -r backend/requirements.txt
uvicorn backend.medicheck_server.app:app --host 0.0.0.0 --port 8000
```

- Giao diện web: `http://<ip-máy-chủ>:8000/` (mã ở `backend/web/`).
- Tài liệu tương tác (thử API ngay trên trình duyệt): `http://<ip-máy-chủ>:8000/docs`.
- Kiểm tra máy chủ sống: `GET /health` → `{"ok": true, "model_version": "final-2026-11-08"}`.
- Khởi động khoảng 5 giây (nạp 4 mô hình). Mỗi lần kiểm khoảng 1–2 giây cho 3–5 viên trên CPU laptop.
- Biến môi trường (không bắt buộc):
  - `MEDICHECK_MODEL_DIR`: mặc định `out/onnx_final`;
  - `MEDICHECK_LOOKUP`: mặc định `out/onnx_final/lookup_name_classes.csv`;
  - `MEDICHECK_THREADS`: mặc định 4.

## `POST /v1/pills/verify`

Kiểm các viên thuốc của **một cữ**. Body dạng `multipart/form-data` gồm 2 phần:

| Phần | Kiểu | Nội dung |
|---|---|---|
| `image` | file JPEG | Ảnh cữ thuốc. Cỡ đã đo: **cạnh dài 2048 px, JPEG chất lượng 85** (~290 KB). Máy chủ tự xoay theo EXIF và thu nhỏ ảnh lớn hơn |
| `payload` | chuỗi JSON | Thông tin cữ (bên dưới) |

### `payload`

```json
{
  "session": "sang",
  "session_lines": [
    {"line_id": "12", "name": "cardilopin 5mg", "count": 2},
    {"line_id": "13", "name": "hoạt huyết dưỡng não 150mg+20mg", "count": 2}
  ],
  "other_lines": [
    {"line_id": "14", "name": "cosyndo b 175mg+175mg+125mcg", "sessions": ["toi"]}
  ],
  "unchecked_count": 0,
  "frame": null
}
```

| Trường | Bắt buộc | Ý nghĩa |
|---|---|---|
| `session` | có | Cữ hiện tại: `sang` / `trua` / `chieu` / `toi` |
| `session_lines` | có (≥ 1) | Các thuốc **được chấm ảnh** của cữ này. Mỗi dòng gồm:<br>• `line_id`: mã dòng do phía gọi đặt, được trả lại trong kết quả;<br>• `name`: đúng chuỗi `name` mà `/v1/prescriptions/parse` trả (đã khớp từ điển);<br>• `count`: số viên của thuốc đó trong cữ |
| `other_lines` | nên có | **Mọi dòng thuốc khác của cùng đơn**, kèm các cữ của dòng đó. Dùng để: (1) báo đỏ "Viên này là thuốc buổi tối"; (2) biết thuốc nào thuộc đơn. Thiếu trường này thì ít báo đỏ hơn, nhưng **không** làm báo xanh sai |
| `unchecked_count` | không | Số viên trong cữ **không chấm được bằng ảnh**: thuốc "chỉ nhắc lịch", liều 1/2 viên. Máy chủ sẽ không báo đỏ oan các viên này |
| `frame` | không | Khung chụp trên màn hình, dạng `[x1, y1, x2, y2]` theo tỉ lệ 0–1 của ảnh. Viên có tâm nằm ngoài khung bị bỏ qua (ví dụ vỉ thuốc trên bàn) |

**Lưu ý:**
- `name` phải là tên **đã khớp với từ điển**, không phải chữ OCR thô. Bảng tra triển khai có 138 tên (`out/onnx_final/lookup_name_classes.csv`).
- Dòng có tên không nằm trong từ điển được máy chủ tự coi là "chỉ nhắc lịch".
- Thuốc "khi cần" không gửi vào `session_lines`.
- Khi **chụp lại** sau lần vàng/đỏ: bỏ các viên đã xanh ra khỏi tay, và chỉ gửi các dòng chưa xong với `count` còn lại.

### Kết quả trả về

```json
{
  "status": "not_green",
  "summary": "Có 2 viên không đúng, hãy bỏ ra.",
  "pills": [
    {"box": [0.236, 0.440, 0.431, 0.743], "detector_conf": 0.946, "status": "green", "reason": "match",
     "line_id": "12", "name": "cardilopin 5mg", "message": "Viên này khớp cardilopin 5mg."},
    {"box": [0.396, 0.699, 0.571, 0.797], "detector_conf": 0.939, "status": "red", "reason": "other_dose",
     "line_id": "14", "name": "cosyndo b 175mg+175mg+125mcg",
     "message": "Viên này là thuốc buổi tối (cosyndo b 175mg+175mg+125mcg). Đừng uống viên này trong cữ này."}
  ],
  "missing": [{"line_id": "13", "name": "hoạt huyết dưỡng não 150mg+20mg", "count": 1}],
  "n_expected": 4,
  "n_detected": 3,
  "quality": {"ok": true, "issue": null, "brightness": 136.0, "sharpness": 36.0},
  "timing_ms": {"decode": 51, "detect": 147, "recognize": 1001, "total": 1228},
  "model_version": "final-2026-11-08"
}
```

| Trường | Ý nghĩa và cách hiển thị |
|---|---|
| `status` | `green`: **đủ viên và mọi viên khớp** → "Đúng hết".<br>`partial`: mọi viên chấm được đều khớp, nhưng còn viên chỉ kiểm bằng vỏ hộp.<br>`not_green`: còn viên đỏ/vàng hoặc thiếu/thừa viên |
| `summary` | **Câu tóm tắt**, hiển thị trước tiên |
| `pills[]` | Từng viên phát hiện được:<br>• `box`: vị trí theo tỉ lệ 0–1 của ảnh đã gửi, dùng để khoanh;<br>• `status`: `green` / `red` / `yellow`;<br>• `message`: câu hiển thị khi chọn viên |
| `pills[].reason` | `match`: khớp.<br>`other_dose`: thuốc của cữ khác.<br>`not_in_prescription`: không thuộc đơn.<br>`uncertain`: chưa chắc.<br>`unmeasurable_class`: loại viên chưa đủ dữ liệu để báo xanh.<br>`extra`: viên dư.<br>`not_checkable`: có thể là thuốc chỉ nhắc lịch |
| `missing[]` | Thuốc còn thiếu viên → "Còn thiếu 1 viên …" |
| `quality` | `issue` = `dark` / `blurry` khi ảnh tối/mờ. **Không bao giờ làm cữ xanh thành vàng**: chỉ thêm lời khuyên chụp lại vào `summary` khi cữ chưa xanh |

Khung khoanh gợi ý: xanh = nét liền, vàng = nét đứt, đỏ = nét dày. Luôn kèm biểu tượng ✓ ? ✗, không chỉ dùng màu.

### Lỗi

| Mã | Khi nào |
|---|---|
| 422 | `payload` sai định dạng (ví dụ thiếu `session_lines`, `session` không hợp lệ) |
| 400 | Ảnh rỗng hoặc không đọc được |

### Ví dụ gọi bằng curl

`payload` phải gửi dạng **UTF-8**. Trên Windows (Git Bash/PowerShell), gõ tên thuốc có dấu thẳng trên dòng lệnh có thể làm hỏng dấu. Khi đó máy chủ không nhận ra tên thuốc và coi là "chỉ nhắc lịch". Cách an toàn: ghi payload ra file UTF-8 rồi gửi bằng `-F "payload=<payload.json"`.

```bash
curl -X POST http://localhost:8000/v1/pills/verify \
  -F "image=@cu_sang.jpg;type=image/jpeg" \
  -F 'payload={"session":"sang","session_lines":[{"line_id":"12","name":"cardilopin 5mg","count":2}],"other_lines":[]}'
```

**Thời gian chờ** phía gọi: tối thiểu 20 giây cho kiểm thuốc. Bình thường mỗi lần mất 1–2 giây; lần đầu sau khi khởi động có thể chậm hơn.

## `POST /v1/prescriptions/parse`

Đọc đơn thuốc (OCR: PP-OCRv5 tìm dòng chữ + VietOCR đọc chữ + bộ luật tách trường). Body `multipart/form-data` có 1 phần:

| Phần | Kiểu | Nội dung |
|---|---|---|
| `file` | PNG / JPEG / PDF | Ảnh đơn hoặc file PDF (đọc trang đầu). Nhập file là luồng chính; chụp giấy là luồng phụ |

Kết quả (rút gọn, đơn mẫu trong tập test VAIPE):

```json
{
  "lines": [
    {
      "index": 2,
      "raw_name": "PANACTOL 500mg",
      "name": "panactol 500mg",
      "name_score": 1.0,
      "quantity": 10,
      "schedule": {"sang": "1", "toi": "1"},
      "dose_type": "regular",
      "note": null,
      "usage_text": "Uống Sáng 1 Viên Tối 1 Viên",
      "ocr_confidence": 0.9,
      "needs_review": false
    }
  ],
  "diagnosis": "H81 - Rối loạn chức năng tiền đình; (R51) Đau đầu",
  "issued_date": "2020-07-07",
  "needs_review": true,
  "n_text_boxes": 42,
  "deskew_angle": 0.0,
  "timing_ms": 4800
}
```

| Trường | Ý nghĩa |
|---|---|
| `name` | Tên trong danh mục; gửi đúng chuỗi này làm `name` cho `/v1/pills/verify`. `null` = thuốc ngoài danh mục → **không kiểm được bằng hình** |
| `raw_name` | Tên đọc được, hiển thị cho người dùng |
| `schedule` | Số viên mỗi cữ (`sang`/`trua`/`chieu`/`toi`); `"1/2"` = nửa viên |
| `dose_type` | `regular`; `half_pill` (không chấm ảnh); `as_needed` (khi cần); `missing_schedule` (khoá dòng, người dùng phải chọn lịch) |
| `needs_review` | `true` → tô nổi dòng đó trên màn xác nhận |
| `diagnosis` | Chỉ hiển thị, AI không dùng |

- Giao diện **luôn** có bước xác nhận cho mọi đơn; sửa tên bằng cách chọn, không gõ tự do.
- Mỗi đơn đọc mất khoảng 5 giây trên CPU laptop; đặt thời gian chờ tối thiểu 30 giây.
- Lỗi: `400` file rỗng hoặc không đọc được.

## `GET /v1/catalog`

Trả về `{"names": [...138 tên...], "model_version": "..."}`: danh sách tên thuốc mô hình kiểm được, dùng cho ô **chọn tên** khi người dùng sửa một dòng trên màn xác nhận.

## An toàn: vì sao tin được màu xanh

- Ngưỡng báo xanh được chọn sao cho khi có viên ngoài đơn hoặc viên lạ, khả năng vẫn báo xanh có **cận trên 95% ≤ 2%** (đo trên dữ liệu chưa dùng để chọn).
- Màu đỏ và lời khuyên về ảnh chỉ là hướng dẫn: chúng **không bao giờ** biến một cữ thành xanh.
- Số đo chi tiết: `docs/archive/MediCheck_decisions.md` mục 0 và 13.
