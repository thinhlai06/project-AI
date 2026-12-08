# ADR-020: Giao diện web thay cho app di động

- **Trạng thái:** Đã chấp nhận
- **Ngày:** 2026-11-27
- **Người quyết:** người phụ trách dự án

## Bối cảnh

Đây là đồ án môn AI: phần được đánh giá là mô hình, số đo và bằng chứng. App Flutter tốn nhiều thời gian nhưng không phải phần đó; lúc dừng mới xong phần khung (ST-01).

## Quyết định

- Bỏ app Flutter. Làm **giao diện web** (HTML, CSS, JavaScript) do chính server FastAPI phục vụ.
- Phạm vi gồm **hai luồng**: đọc đơn thuốc (tải ảnh hoặc PDF, rồi xác nhận) và kiểm các viên của một buổi (tải hoặc chụp ảnh, nhận kết quả xanh, đỏ, vàng).
- Không tài khoản, không database, không nhắc giờ, không đọc thành tiếng.
- Đơn đã xác nhận chỉ nằm trong bộ nhớ của trang. Không lưu ảnh, họ tên, số BHYT ([ADR-012](privacy-no-images-stored.md) áp dụng lại).

## Phương án đã cân nhắc

| Phương án | Vì sao không chọn |
|---|---|
| Làm tiếp app Flutter | Tốn thời gian của phần AI |
| Web đầy đủ như app (tài khoản, lịch, lịch sử) | Thêm nhiều việc không được đánh giá |
| Chỉ dùng trang thử API `/docs` | Không đủ để trình bày kết quả cho người xem |

## Hệ quả

- ADR-002, ADR-015, ADR-016, ADR-018, ADR-019 hết hiệu lực; file đã xóa. Phần dữ liệu trên điện thoại của ADR-003 cũng vậy.
- Chữ "app" trong các ADR còn lại (ví dụ [ADR-001](server-side-inference.md), [ADR-009](result-states.md), [ADR-014](upload-2048-jpeg.md)) đọc là "giao diện web"; nội dung quyết định giữ nguyên, phần nói riêng về máy giả lập, Dart hay SQLite hết hiệu lực.
- Tài liệu và code của app đã xóa khỏi repo; cần xem lại thì lấy từ lịch sử git, commit `0c0dba8`.
- Các câu server trả về không còn chữ "App" (`infer.py`).
