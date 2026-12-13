# Checklist Lab01 — Cá nhân

## Tự kiểm tra trước khi push

- [x] Đã tạo thư mục `1971020001_lab01/` và chép đủ 6 file mẫu vào đó (không tạo thư mục `Gxx_lab01/` ở gốc repo).
- [x] Đã chạy `00_create_database.sql` → `01_schema_constraints.sql` → `02_seed_core.sql` → `99_verify.sql` trên `EventPassDB_Core` (`HQTCSDL-Local`) và ghi vào `lab_log.md`.
- [x] Đã ghi dự đoán cá nhân và nhóm trước khi chạy `s01_1_setup_sandbox.sql` và `s01_2_incident_replay.sql`.
- [x] Đã hoàn thiện `s01_detective.md` (`Q1–Q8`), `s01_safe_dml.sql`, `s01_evidence.md`, `s01_constraints.md` và `group_transfer_card.md`.
- [x] Đã kiểm tra `SELECT @@TRANCOUNT;` bằng `0` trên mọi tab SQL đang mở.
- [ ] Đã đẩy toàn bộ thư mục `1971020001_lab01/` (cùng thay đổi ở `scripts/s01_1_setup_sandbox.sql`) lên nhánh `main` của repo cá nhân trên GitHub (chờ có repo cá nhân được cấp).

## Nhận diện và nhận bài

- [ ] Đã điền họ tên, MSSV, lớp, GitHub username và link repo cá nhân trong hồ sơ
- [ ] Đã dùng Git clone repo được cấp cho chính mình; `git remote -v` trỏ đúng repo trong Organization
- [ ] `GroupCode` đúng mã nhóm thảo luận; không dùng nó thay MSSV hoặc tên thư mục bài nộp
- [ ] Thư mục bài nộp là `MSSV_lab01/` ở gốc repo, đã thay `MSSV` bằng mã sinh viên của mình

## Thực hành của tôi

- [ ] Dùng đúng máy Windows x64 đã ENVIRONMENT READY ở Lab00
- [ ] `00_create_database.sql` → `EventPassDB_Core`, `FULL`, `ONLINE`
- [ ] `01` → `02` chạy không lỗi; `SessionSeats` = 5960
- [ ] `99_verify.sql` → **22/22 mục PASS**, ghi kết quả tự chạy vào nhật ký
- [ ] Tự chạy `s01_1_setup_sandbox.sql` trên máy mình với đúng mã nhóm
- [ ] Phiếu sự cố: tự ghi dự đoán và lý do trước thảo luận, sau đó ghi kết luận nhóm; hoàn tất trước khi chạy `s01_1`
- [ ] A: tự dự đoán → thảo luận nhóm → tự chạy `s01_2` → đối chiếu; giữ dự đoán ban đầu và tự giải thích ba bảng kết quả
- [ ] B: tự chạy 8 truy vấn, ghi kết quả và kết luận
- [ ] C: tự hoàn thiện/chạy DML, lưu số dòng và lý do COMMIT/ROLLBACK
- [ ] Self-check trên máy tôi: K1 = PASS, K2 = SAFE_COMMIT_OK hoặc BASELINE có lý do, K3 = PASS
- [ ] D: tự tra metadata, hoàn thành bảng 4 loại ràng buộc và kết luận
- [ ] E: safety card đủ 6 mục; ghi phần đóng góp và diễn giải cá nhân
- [ ] Nhật ký và minh chứng từ lần chạy của tôi; nếu chưa chạy thì ghi `UNVERIFIED`
- [ ] Ghi người kiểm tra chéo và nhận xét nếu có; chưa đối chiếu thì ghi rõ
- [ ] `SELECT @@TRANCOUNT;` = 0 trên mọi cửa sổ trước khi đóng VS Code

## Nộp bằng Git

- [ ] `MSSV_lab01/` đủ 6 file chính và minh chứng liên quan, không có dữ liệu nghiệp vụ thật hay thông tin kết nối riêng
- [ ] Đã `git add`, `git commit` và `git push origin main` thành công
- [ ] Đã mở repo **cá nhân** trên GitHub, chọn `main`, kiểm tra nội dung, ảnh và liên kết
- [ ] Commit mới nhất trên GitHub khớp `git log -1 --oneline` của bản đã nộp

Trạng thái: **HOÀN THÀNH** / **CẦN HỖ TRỢ** (ghi rõ bước và thông báo lỗi).
