# Tài liệu MediCheck

Mục lục. Mỗi file trả lời **một** câu hỏi.

| Câu hỏi | File |
|---|---|
| Mô hình AI: làm được gì, giỏi đến đâu, giới hạn | [ai/model-card.md](ai/model-card.md) |
| Dữ liệu huấn luyện và cách tạo lại | [ai/dataset.md](ai/dataset.md) |
| Vì sao chọn như vậy (ADR-xxx) | [architecture/adr/README.md](architecture/adr/README.md) |
| Hợp đồng API (máy đọc được, sinh từ code) | [architecture/openapi.yaml](architecture/openapi.yaml) |
| Hướng dẫn API có ví dụ | [../backend/API.md](../backend/API.md) |
| Chạy server và demo trên laptop | [architecture/deployment.md](architecture/deployment.md) |
| Những gì đã cài trên máy khi làm dự án, cách gỡ | [process/machine-installs.md](process/machine-installs.md) |
| Tài liệu cũ về phần AI (tham khảo, không cập nhật nữa) | [archive/](archive/README.md) |

## Khi hai file mâu thuẫn

ADR "Đã chấp nhận" đứng trước, rồi đến `openapi.yaml` (hình dạng API), rồi các file còn lại; `archive/` đứng cuối. File sai phải được sửa ngay.

## Thứ tự đọc

| Vai trò | Đọc |
|---|---|
| AI agent viết code | [../AGENTS.md](../AGENTS.md) → [ADR](architecture/adr/README.md) → [backend/API.md](../backend/API.md) → openapi.yaml |
| Người chạy demo | [deployment](architecture/deployment.md) |
| Người chuẩn bị bảo vệ | model-card → dataset → ADR-005 … ADR-010 → [archive/MediCheck_AI_tong_hop.md](archive/MediCheck_AI_tong_hop.md) |

## Quy ước

- **Tên file:** kebab-case tiếng Anh. Nội dung tiếng Việt; tên trong code và API bằng tiếng Anh.
- **Đổi quyết định:** viết ADR mới trước, rồi sửa các file bị ảnh hưởng trong cùng commit. Mã ADR không dùng lại; xóa thì ghi "(bỏ)".
- **Đổi API:** sửa `backend/medicheck_server/app.py`, chạy `python -m backend.export_openapi`, cập nhật `backend/API.md` nếu cần.
