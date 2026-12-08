# MediCheck VN

AI giúp đối chiếu thuốc với đơn qua ảnh:

1. **Đọc đơn thuốc:** nhận ảnh hoặc PDF đơn BHYT, đọc ra tên thuốc, số lượng và buổi uống.
2. **Kiểm thuốc theo buổi:** chụp các viên sắp uống; hệ thống khoanh từng viên **xanh** (khớp đơn), **đỏ** (sai buổi hoặc ngoài đơn) hoặc **vàng** (chưa chắc, hãy kiểm vỏ hộp).

Công cụ hỗ trợ đối chiếu với đơn, **không thay thế dược sĩ**. Đồ án môn AI, nhóm 3 người, hạn cuối 31/12/2026.

## Trạng thái

| Phần | Trạng thái |
|---|---|
| Mô hình AI kiểm thuốc (YOLO26s + DINOv3, ONNX) | ✅ Chốt 08/11/2026, đã chạy tập test một lần |
| OCR đơn thuốc (PP-OCRv5 + VietOCR, ONNX) | ✅ Xong |
| Server AI (`backend/`, FastAPI, CPU) | ✅ Xong, có test |
| Giao diện web (`backend/web/`, [ADR-020](docs/architecture/adr/web-instead-of-mobile-app.md)) | ✅ Hai luồng chạy được trên ảnh demo |

## Kết quả (tập test, chạy một lần)

| Chỉ số | Kết quả | Chuẩn |
|---|---|---|
| Cữ thuốc đúng được báo xanh (cả chuỗi, qua server thật) | **90,2%** | ≥ 70% |
| Báo xanh nhầm khi có viên ngoài đơn (cận trên 95%) | **≤ 1,09%** | ≤ 2% |
| Báo xanh nhầm khi có viên lạ đã biết (cận trên 95%) | **≤ 1,31%** | ≤ 2% |
| Detector đếm đúng số viên | 98,5% | – |
| OCR: dòng thuốc đúng hoàn toàn (ảnh gốc / mô phỏng chụp giấy) | 99,85% / 98,93% | – |

Cữ không được báo xanh sẽ báo vàng hoặc đỏ, kèm lời khuyên kiểm vỏ hộp. Chi tiết: [docs/ai/model-card.md](docs/ai/model-card.md).

## Kiến trúc

Server AI chạy trên laptop, chỉ CPU, không lưu gì: `POST /v1/prescriptions/parse`, `POST /v1/pills/verify`, `GET /v1/catalog`, `GET /health`. Giao diện web do chính server phục vụ ở `/`; nó không chạy mô hình, chỉ gửi ảnh và hiển thị kết quả.

## Chạy server

**Bằng Docker (khuyên dùng, cần Docker Desktop):**

```bash
docker compose up --build -d     # lần đầu build ~1 GB; tắt: docker compose down
```

**Bằng Python** (dự phòng, Python 3.10–3.13), chạy từ thư mục gốc repo:

```bash
python -m venv .venv
.venv\Scripts\activate              # Windows; macOS/Linux: source .venv/bin/activate
python -m pip install -r backend/requirements.txt
python -m uvicorn backend.medicheck_server.app:app --host 0.0.0.0 --port 8000
```

Cả hai cách đều phục vụ ở cổng 8000. Mở <http://localhost:8000> để dùng web, <http://localhost:8000/docs> để thử API. Cài đặt cho buổi demo và xử lý sự cố: [docs/architecture/deployment.md](docs/architecture/deployment.md). Hướng dẫn API có ví dụ: [backend/API.md](backend/API.md).

Kiểm thử: `python backend/tests/test_decide.py` (logic quyết định) và `node backend/tests/test_web_logic.mjs` (luật của web).

## Cấu trúc repo

| Đường dẫn | Nội dung |
|---|---|
| [AGENTS.md](AGENTS.md) | Luật cho AI agent và người mới: đọc trước khi sửa code |
| [docs/](docs/README.md) | Tài liệu: mô hình, dữ liệu, API, ADR, triển khai |
| `Dockerfile`, `docker-compose.yml` | Đóng gói server ([ADR-017](docs/architecture/adr/docker-server.md)) |
| [backend/](backend/) | Server AI: `medicheck_server/` (suy luận, FastAPI), `web/` (HTML, CSS, JavaScript), `tests/`, `export_openapi.py` |
| `out/onnx_final/` | Mô hình triển khai: ONNX, `deploy_config.json`, bảng tra tên → lớp. **Không sửa tay** |
| `out/s2/`, `out/s3/` | Trọng số PyTorch của bản cuối (để xuất lại ONNX) |
| `anh_demo/` | Ảnh đơn và ảnh thuốc mẫu cho buổi trình bày |
| [LICENSE-DINOv3.md](LICENSE-DINOv3.md) | Giấy phép DINOv3, bắt buộc kèm trọng số |

Code train, dữ liệu và log thí nghiệm giữ ở máy người phụ trách AI, không đưa lên repo.

## Dữ liệu

- **VAIPE_PILL** (AI4VN 2022, Hugging Face `Elfsong/VAIPE_PILL`): 9.502 ảnh viên thuốc, 107 lớp, 1.173 đơn, 141 tên thuốc.
- **Bộ bổ trợ** Kaggle `alexanderyyy/pills-detection-dataset` (CC BY-NC-SA 4.0): chỉ dùng cho detector.
- Chia train/val/test theo nhóm đơn gần trùng; tập test khóa suốt quá trình chọn mô hình. Chi tiết: [docs/ai/dataset.md](docs/ai/dataset.md).

## Giới hạn

- Danh mục đóng 138 tên thuốc của một hệ thống bệnh viện; thuốc ngoài danh mục không kiểm được bằng hình. Không kiểm hàm lượng.
- Chưa thử với ảnh chụp đơn giấy thật và người dùng thật, nên bước xác nhận đơn là bắt buộc.
- Số an toàn đo bằng viên lạ cùng nguồn dữ liệu; có thể lạc quan với thuốc hoàn toàn mới.

## Giấy phép

- YOLO26 / Ultralytics: **AGPL-3.0**; phát hành dịch vụ ra ngoài phải công bố mã nguồn backend.
- DINOv3: **DINOv3 License** của Meta ([LICENSE-DINOv3.md](LICENSE-DINOv3.md)); công bố phải ghi nhận DINOv3.
- Bộ dữ liệu bổ trợ: CC BY-NC-SA 4.0, không thương mại.
- PP-OCRv5 (Apache-2.0) và VietOCR: giấy phép cần kiểm lại trước khi nộp ([docs/ai/model-card.md](docs/ai/model-card.md)).
