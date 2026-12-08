# Architecture Decision Records (ADR)

Mỗi ADR ghi **một** quyết định quan trọng: bối cảnh, lựa chọn, phương án đã loại và hệ quả. ADR giúp người mới (và AI agent) biết *vì sao* hệ thống như hiện tại, để không vô tình làm ngược quyết định cũ.

## Quy ước

- **Tên file** đặt theo nội dung (kebab-case, không đánh số). **Mã** `ADR-NNN` nằm trong file và trong bảng dưới; mã không bao giờ dùng lại.
- **Trạng thái:** `Đề xuất` → `Đã chấp nhận` → (`Bị thay thế bởi ADR-xxx` | `Hủy`). Không sửa nội dung một ADR đã chấp nhận; muốn đổi thì viết ADR mới và đánh dấu ADR cũ bị thay thế.
- **Khuôn:** chép [template.md](template.md).
- Bằng chứng số liệu chi tiết nằm ở `docs/archive/MediCheck_decisions.md` (sổ quyết định cũ, mục 12–15).

## Danh sách

| Mã | Quyết định | Trạng thái | Ngày |
|---|---|---|---|
| ADR-001 | [Suy luận trên server, app không chạy mô hình](server-side-inference.md) | Đã chấp nhận | 2026-11-08 |
| ADR-002 | (bỏ) Flutter, Android trước | Bị thay thế bởi ADR-020 | 2026-11-15 |
| ADR-003 | [Dữ liệu cục bộ, không tài khoản, server không database](local-first-no-accounts.md) | Bị thay thế một phần bởi ADR-020 | 2026-11-03 |
| ADR-004 | [Laptop làm server khi demo, không cloud](laptop-demo-server.md) | Bị thay thế một phần bởi ADR-017 | 2026-11-15 |
| ADR-005 | [Danh mục đóng + bộ nhận dạng embedding](closed-catalog-embedding-recognizer.md) | Đã chấp nhận | 2026-11-03 |
| ADR-006 | [Detector YOLO26s nhánh NMS](yolo26s-detector.md) | Đã chấp nhận | 2026-11-08 |
| ADR-007 | [Bộ nhận dạng DINOv3 ViT-S/16](dinov3-recognizer.md) | Đã chấp nhận | 2026-11-08 |
| ADR-008 | [Chuẩn an toàn ≤ 2% và tập test dùng một lần](safety-rule-and-sealed-test.md) | Đã chấp nhận | 2026-11-06 |
| ADR-009 | [Ba trạng thái xanh/đỏ/vàng, không mô tả màu, không đoán](result-states.md) | Đã chấp nhận | 2026-11-08 |
| ADR-010 | [OCR bằng PP-OCRv5 + VietOCR (ONNX) + luật tách trường](ocr-onnx-rule-parser.md) | Đã chấp nhận | 2026-11-09 |
| ADR-011 | [Kiểm cả cữ trong một ảnh (chế độ B)](dose-check-mode-b.md) | Đã chấp nhận | 2026-10-22 |
| ADR-012 | [Không lưu ảnh và thông tin định danh](privacy-no-images-stored.md) | Đã chấp nhận (áp dụng lại theo ADR-020) | 2026-11-03 |
| ADR-013 | [Bảng tra tên → lớp chỉ lập từ tập train](train-only-lookup.md) | Đã chấp nhận | 2026-11-08 |
| ADR-014 | [App gửi ảnh 2048 px JPEG q85](upload-2048-jpeg.md) | Đã chấp nhận | 2026-11-08 |
| ADR-015 | (bỏ) Bộ thư viện app Flutter | Bị thay thế bởi ADR-020 | 2026-11-15 |
| ADR-016 | (bỏ) Lưu ảnh đơn gốc trên điện thoại | Bị thay thế bởi ADR-020 | 2026-11-15 |
| ADR-017 | [Đóng gói server bằng Docker Compose](docker-server.md) | Đã chấp nhận | 2026-11-15 |
| ADR-018 | (bỏ) Ảnh viên cắt chỉ trong bộ nhớ của app | Bị thay thế bởi ADR-020 | 2026-11-15 |
| ADR-019 | (bỏ) Gói material_ui của Flutter | Bị thay thế bởi ADR-020 | 2026-11-15 |
| ADR-020 | [Giao diện web thay cho app di động](web-instead-of-mobile-app.md) | Đã chấp nhận | 2026-11-27 |
