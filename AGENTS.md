# AGENTS.md

Hướng dẫn cho AI coding agent (Claude Code, Cursor, Copilot, Codex…) và người mới làm việc trên repo này. Đọc hết file này trước khi sửa code.

## Dự án

MediCheck VN: đồ án môn AI. Hệ thống đọc đơn thuốc và kiểm các viên thuốc của một buổi qua ảnh. Giao diện là **web** ([ADR-020](docs/architecture/adr/web-instead-of-mobile-app.md)); app di động đã bỏ.

- `backend/`: server AI (FastAPI, ONNX Runtime CPU) – **đã xong, đã đo an toàn**;
- `out/onnx_final/`: mô hình đã chốt;
- `backend/web/`: giao diện web, HTML, CSS, JavaScript thuần, server phục vụ ở `/`; luật nghiệp vụ ở `logic.js` (không đụng DOM, có test);
- `docs/`: tài liệu, bắt đầu từ [docs/README.md](docs/README.md);
- code huấn luyện, đánh giá, vẽ hình và dữ liệu (`medicheck_ai/`, `kaggle/`, `scripts/`, `figures/`…) chỉ ở máy người phụ trách, không lên repo.

## Trước khi làm một việc

1. Gặp chỗ tài liệu không nói: **hỏi người phụ trách**, không tự quyết.
2. Đổi một quyết định đã chốt: viết ADR mới trước.
3. Không push thẳng `main`: mỗi việc một nhánh và một PR. Chỉ commit và push khi người phụ trách yêu cầu.

## Quy tắc không được phá

- Giao diện chỉ báo cả cữ xanh khi server trả `status = "green"`. Lỗi, timeout, mất mạng, JSON hỏng → không bao giờ xanh.
- Không sửa `out/onnx_final/` (`deploy_config.json`, bảng tra, file ONNX) và không đổi ngưỡng trong code.
- Không chạy đánh giá trên tập test (`--fold test`, `--unseal-test`): tập test đã dùng một lần ([ADR-008](docs/architecture/adr/safety-rule-and-sealed-test.md)).
- Không lưu ảnh đơn, ảnh thuốc, họ tên, số BHYT; không log nội dung đơn ([ADR-012](docs/architecture/adr/privacy-no-images-stored.md)).
- Không thêm câu chữ có "an toàn", "chắc chắn đúng", "có thể là thuốc…", hay tên màu viên ([ADR-009](docs/architecture/adr/result-states.md)).
- Gửi `name` cho `/v1/pills/verify` đúng chuỗi `name` mà `/v1/prescriptions/parse` trả, không gửi chữ OCR thô.
- Không thêm AI làm tác giả hay đồng tác giả trong commit (không có dòng `Co-Authored-By` của AI).

## Lệnh

```bash
# Server bằng Docker (cách chính, ADR-017): từ thư mục gốc repo
docker compose up --build -d                                                     # tắt: docker compose down

# Server bằng Python (dự phòng / khi sửa code backend; Python 3.10–3.13)
python -m pip install -r backend/requirements.txt
python -m uvicorn backend.medicheck_server.app:app --host 0.0.0.0 --port 8000   # thử: http://localhost:8000/docs
python backend/tests/test_decide.py                                              # test logic quyết định
node backend/tests/test_web_logic.mjs                                            # test luật của web
python -m backend.export_openapi                                                 # sinh lại docs/architecture/openapi.yaml sau khi sửa app.py
```

## Định nghĩa "xong"

- Đổi `backend/` thì hai test trên xanh và `openapi.yaml` đã sinh lại.
- Web không dùng thư viện, font hay CDN ngoài (demo chạy không cần Internet), không ghi gì vào bộ nhớ trình duyệt; chữ do người dùng hoặc OCR tạo ra chỉ chèn dạng văn bản, không dùng `innerHTML`.
- Tài liệu bị ảnh hưởng đã cập nhật trong cùng commit.

## Không đưa lên repo

Dữ liệu thô, ảnh người dùng, báo cáo `.docx`, log thí nghiệm, token (Kaggle hay bất kỳ dịch vụ nào). `.gitignore` chỉ cho phép một số đường dẫn; thêm thư mục mới thì phải mở trong `.gitignore`.
