# Triển khai và chạy demo

> **Trả lời câu hỏi:** chạy server ở đâu, trước buổi trình bày cần kiểm gì.
> Quyết định: [ADR-004](adr/laptop-demo-server.md) (laptop làm server, không cloud), [ADR-017](adr/docker-server.md) (đóng gói bằng Docker), [ADR-020](adr/web-instead-of-mobile-app.md) (giao diện web).
> Cập nhật: 2026-11-28 · Trạng thái: server đã chốt; web đã chạy thử D1–D4 ngày 28/11/2026 (chạy bằng Python, chưa thử trong Docker).

## 1. Bố trí

Server AI chạy trên laptop trình bày, cổng 8000. Trình duyệt trên chính laptop mở `http://localhost:8000`.

| Cách | Địa chỉ | Khi nào dùng |
|---|---|---|
| **A. Trình duyệt trên chính laptop** (chính) | `http://localhost:8000` | Luôn chạy được, không cần mạng |
| B. Điện thoại cùng mạng | `http://<IP-laptop>:8000` | Muốn chụp ảnh bằng điện thoại; lấy IP bằng `ipconfig`, nên phát hotspot từ điện thoại |
| C. Tunnel HTTPS | `cloudflared tunnel --url http://localhost:8000` | Mạng chặn các máy nhìn thấy nhau. **Ảnh đi qua máy chủ Cloudflare**: chỉ dùng với dữ liệu mẫu VAIPE |

## 2. Chạy server

### 2a. Bằng Docker (cách chính, [ADR-017](adr/docker-server.md))

Một lần, trước buổi trình bày (cần Internet để tải image nền và thư viện, khoảng 1 GB):

1. Cài **Docker Desktop** (Windows: bật ảo hóa trong BIOS; Docker Desktop tự cài WSL2). Mở Docker Desktop, đợi biểu tượng cá voi báo "running".
2. `git clone https://github.com/thinhlai06/project-AI.git`, vào thư mục repo (đường dẫn ngắn như `D:\MediCheck` cho đỡ rắc rối).
3. Build và chạy:
   ```powershell
   docker compose up --build -d
   ```
4. Kiểm: mở `http://localhost:8000/health` → `{"ok": true, "model_version": "final-2026-11-08"}`; `docker ps` phải ghi `(healthy)`.
5. Lần đầu Windows hỏi tường lửa: chọn **Private networks**.

Hằng ngày: `docker compose up -d` (bật), `docker compose down` (tắt), `docker compose logs -f` (xem log). `restart: unless-stopped` nên mở Docker Desktop là server tự lên.

Đổi số luồng CPU: sửa `MEDICHECK_THREADS` trong `docker-compose.yml` (bằng số nhân thật của laptop), rồi `docker compose up -d`.

Không cần GPU. Sau khi build xong, chạy **không cần Internet**.

### 2b. Bằng Python venv (dự phòng khi Docker không chạy được)

1. Cài Python 64-bit 3.10–3.13 (khuyên 3.12), tick "Add python.exe to PATH". Python 3.14 chưa dùng được.
2. Repo ở đường dẫn ngắn (Windows giới hạn độ dài đường dẫn, `pip` lỗi nếu lồng sâu).
3. ```powershell
   py -3.12 -m venv .venv
   .venv\Scripts\python.exe -m pip install -r backend\requirements.txt
   .venv\Scripts\python.exe -m uvicorn backend.medicheck_server.app:app --host 0.0.0.0 --port 8000
   ```

## 3. Kịch bản demo (đơn và ảnh thuộc tập test VAIPE, mô hình chưa từng học)

Ảnh nằm ở [../../anh_demo/](../../anh_demo/). Kết quả D1–D4 đã chạy thử ngày 15/11/2026 trên server Docker (khoảng 1 giây mỗi lần kiểm).

| Cảnh | Đơn | Buổi | Ảnh thuốc | Mong đợi |
|---|---|---|---|---|
| D1 – Xanh | `don_thuoc_582.png` | Sáng | `anh_thuoc_A1_582_2.jpg` | Xanh: "Đúng hết. 3 viên khớp cữ sáng." |
| D2 – Xanh | `don_thuoc_979.png` | Chiều | `anh_thuoc_A2_979_3.jpg` | Xanh: 4 viên khớp cữ chiều |
| D3 – Thiếu viên | `don_thuoc_979.png` | Sáng | `anh_thuoc_A2_979_3.jpg` | Không xanh: "Còn thiếu 1 viên kavasdin 5 5mg." |
| D4 – Thừa viên | `don_thuoc_582.png` | Sáng | `anh_thuoc_A2_979_3.jpg` | Không xanh: "Có 1 viên chưa xác nhận được." |

## 4. Checklist trước buổi trình bày

- [ ] `docker compose up --build` chạy được trên **chính laptop trình bày**, `docker ps` báo `healthy` (làm ở nhà, không để đến ngày trình bày).
- [ ] Đo trên chính laptop đó: `/health` OK; đọc đơn mẫu ≤ 10 giây; kiểm 4 viên ≤ 3 giây.
- [ ] Chạy trọn kịch bản demo ở mục 3.
- [ ] Sạc đầy laptop; tắt cập nhật Windows và chế độ ngủ.
- [ ] Có bản quay màn hình kịch bản demo làm phương án cuối.

## 5. Sự cố hay gặp

| Triệu chứng | Cách xử lý |
|---|---|
| `port 8000` đang dùng | Tắt server cũ (`docker compose down`, hoặc cửa sổ uvicorn), hoặc đổi `"8001:8000"` trong `docker-compose.yml` |
| `docker compose` báo không kết nối được daemon | Mở Docker Desktop, đợi "running"; nếu vẫn lỗi, bật ảo hóa trong BIOS hoặc dùng cách 2b |
| Thiết bị khác không mở được | Mở `http://<địa chỉ>/health` trên thiết bị đó; kiểm tường lửa; dùng hotspot |
| Tên thuốc có dấu bị hỏng | Payload phải là UTF-8 (xem `backend/API.md`, ví dụ curl) |
| `pip` lỗi "No such file" | Đường dẫn quá dài: chuyển repo về `D:\MediCheck` |
| Kiểm thuốc chậm | Đặt `MEDICHECK_THREADS` bằng số nhân CPU thật; đóng ứng dụng nặng khác |
