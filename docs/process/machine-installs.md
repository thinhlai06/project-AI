# Những gì đã cài hoặc tạo trên máy khi làm dự án

> **Trả lời câu hỏi:** khi làm app, các phiên AI (Claude Code, subagent, Qoder) đã cài hoặc tạo gì ngoài thư mục repo, vì sao cần, và gỡ thế nào khi không dùng nữa.
> Cập nhật: 2026-11-16 · Đường dẫn viết bằng `%USERPROFILE%`, `%LOCALAPPDATA%` và dấu `/`. File này là danh sách **chung** cho mọi máy; bản kiểm kê đầy đủ của từng máy (đường dẫn thật, dung lượng, việc đã dọn, đồ của các phiên AI trước) giữ cục bộ, không commit.

## 1. Cài hoặc tạo khi làm app Flutter

| Thứ | Ở đâu | Dung lượng | Vì sao cần | Còn cần? | Gỡ thế nào |
|---|---|---|---|---|---|
| Flutter SDK 3.50.0 (stable) | `D:/flutter` | 1,5 GB | Dựng và chạy app `mobile/` | Có | Xóa thư mục; bỏ `D:/flutter/bin` khỏi PATH người dùng |
| Pub cache | `D:/flutter_pub_cache` (biến `PUB_CACHE`) | 0,3 GB | Gói Dart của app | Có | Xóa thư mục và biến `PUB_CACHE` |
| Gradle home | `D:/gradle_home` (biến `GRADLE_USER_HOME`) | 3,5 GB, sẽ phình thêm | Gradle 9.5.0 và cache build | Có | Xóa thư mục (tải lại khi build); bỏ biến `GRADLE_USER_HOME`; kiểm không có `gradle.properties` hay `init.d` riêng của chủ máy trong đó, và chạy `gradlew --stop` trước |
| Android platform 35 | `%LOCALAPPDATA%/Android/Sdk/platforms/android-35` | 0,1 GB | Thư viện `jni`, `jni_flutter` (qua `path_provider`) và `flutter_timezone` biên dịch với compileSdk 35 | Có, khi còn các gói đó | Xóa thư mục hoặc `sdkmanager --uninstall "platforms;android-35"`; build sau tự cài lại |
| Android platform 36 | `Sdk/platforms/android-36` | 0,1 GB | `flutter_tts` biên dịch với compileSdk 36 | Có | như trên |
| Android platform 37 | `Sdk/platforms/android-37.0` | 0,1 GB | compileSdk của app (`flutter_local_notifications` 23 đòi 37) | Có | không gỡ |
| CMake 3.22.1 | `Sdk/cmake/3.22.1` | 0,04 GB | Biên dịch `libdartjni.so` của thư viện `jni` | Có, khi còn `path_provider` | như trên |
| NDK 28.2.13676358 | `Sdk/ndk/28.2.13676358` (có thể là junction sang ổ khác) | 2,1 GB | Biên dịch mã gốc `libdartjni.so` | Có, khi còn `path_provider` | Nếu là junction: **không** dùng SDK Manager và không dùng `Remove-Item -Recurse`. Kiểm bằng `dir` thấy `<JUNCTION>`, xóa liên kết bằng `cmd /c rmdir "<đường dẫn thư mục ndk/28.2.13676358>"` (không `/s`), rồi xóa riêng thư mục đích bằng đường dẫn đã xác nhận. Không phải junction: `sdkmanager --uninstall "ndk;28.2.13676358"`. Build sau tự tải lại 2 GB |
| Khóa ký debug | `%USERPROFILE%/.android/debug.keystore` | nhỏ | Ký APK debug | Có | **Không xóa**: file dùng chung cho mọi dự án Android và Android Studio trên máy; tạo lại sẽ đổi dấu vân tay, làm app debug khác không cập nhật đè được và hỏng SHA-1 đã đăng ký (Firebase, Google Sign-In). Chỉ xóa khi chắc máy không có dự án Android nào khác, và sao lưu trước |
| Kết quả build trong repo | `mobile/build`, `mobile/.dart_tool`, `mobile/android/.gradle` | ~1 GB | Đầu ra build | Không | `flutter clean`; không commit (đã bị `.gitignore` bỏ qua) |
| Image và container Docker của server AI | image `medicheck-server:latest` (~1,5 GB), container `projectai-medicheck-server-1`; dữ liệu nằm trong ổ ảo của Docker Desktop | ~1,5 GB | Chạy server AI (ADR-017) | Có, khi demo | `docker compose down` rồi `docker rmi medicheck-server:latest` (image có tag riêng nên `--rmi local` không gỡ); chạy từ thư mục gốc repo; chỉ khi chủ máy đồng ý vì server dùng chung; build cache của Docker không nằm trong số liệu này |

| Qoder CLI 1.1.106 (npm global, 2026-12-07, máy `c:/Code/project-AI`) | thư mục npm global (`npm root -g`; máy này: `C:/nodejs/node_modules/@qoder-ai/qodercli`); cấu hình và phiên đăng nhập ở `%USERPROFILE%/.qoder` | nhỏ (10 gói npm) | Luồng ai-workflow giao code cho Qoder | Chưa dùng được: tài khoản không có gói (403) | `npm uninstall -g @qoder-ai/qodercli`; xóa `%USERPROFILE%/.qoder` |
| Phím tắt VS Code do Qoder thêm khi chạy lần đầu | `%APPDATA%/Code/User/keybindings.json` (shift+enter, ctrl+enter, alt+z…) | – | Qoder tự thêm, không do dự án cần | Không | Mở file, xóa các mục Qoder đã thêm |

`sdkmanager` nằm ở `<Sdk>/cmdline-tools/latest/bin/sdkmanager.bat`, không có trong PATH.

Ghi chú: ba biến môi trường người dùng `PATH` (có `D:/flutter/bin`), `PUB_CACHE`, `GRADLE_USER_HOME` đặt ở mức User. Một phiên Claude Code đang chạy không thấy biến mới đặt: phải mở phiên mới, hoặc đặt biến cho từng tiến trình (nếu thiếu `GRADLE_USER_HOME`, Gradle tạo thư mục trùng ở ổ C).


## 2. Vì sao lần dựng thử đã cài thêm (câu hỏi của chủ dự án)

Lần build đầu của app cần một số thành phần Android mà máy chưa có, nên Gradle tự tải và cài (giấy phép đã chấp nhận từ trước nên không hỏi): platform 35 và 36, CMake 3.22.1 và NDK 28.2. Chúng **cần thật**: thư viện `jni` (đi kèm `path_provider`) phải biên dịch mã gốc bằng NDK và CMake, và vài thư viện biên dịch với compileSdk 35 hoặc 36. Chúng nhỏ (trừ NDK 2,1 GB, đã chuyển sang ổ D). Phần **lãng phí thật** là bản Gradle thứ hai ở ổ C (6,3 GB) và các thư mục thử build: đã xóa dự án thử 2,6 GB và clone tạm 0,7 GB; còn thư mục thử nhỏ `D:/project AI_tmp/` (2 file) chờ chủ máy xóa, vì cơ chế an toàn của công cụ chặn lệnh xóa. Nếu sau này bỏ `path_provider` thì NDK, CMake và platform 35 không còn cần.


## 3. Luật từ nay (đã áp dụng ở ai-workflow mục 3b)

- Mọi thứ cài hoặc tải ngoài thư mục repo phải được ghi vào file này trong cùng PR.
- Subagent và Qoder phải đặt `GRADLE_USER_HOME=D:/gradle_home` và `PUB_CACHE=D:/flutter_pub_cache` cho tiến trình khi chạy `flutter` hoặc `gradle`; thư mục thử nghiệm (dự án thử, clone tạm) phải nằm ở ổ D (`D:/project AI_tmp/`) và xóa ngay khi xong nếu được; nếu cơ chế an toàn chặn lệnh xóa thì báo chủ máy tự xóa.
- Không dựng thử bằng cách cài thêm vào hệ thống khi không cần; nếu bắt buộc, ghi lại ở đây.
- Thiết bị ảo (AVD) có sẵn của chủ máy chỉ được chạy ở chế độ `-no-snapshot -read-only` và phải gỡ app sau khi thử.
