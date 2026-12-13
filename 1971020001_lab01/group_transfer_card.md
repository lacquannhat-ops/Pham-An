# Phiếu chuyển giao sang CSDL đồ án nhóm — Nhiệm vụ E

Họ tên: Phạm Văn An  · MSSV: 1971020001  · Lớp: CNTT19-03
GitHub username: <lacquannhat-ops>  ·
Repo cá nhân được cấp: <https://github.com/lacquannhat-ops/Pham-An.git>

Trạng thái: `UNVERIFIED` — chỉ mới thiết kế mẫu theo quy tắc của Lab01, chưa chạy trực tiếp trên dữ liệu thật của CSDL đồ án nhóm.

## 1. Bảng 6 mục Safety Card cho CSDL đồ án nhóm

| Mục Safety Card | Nội dung áp dụng cho CSDL đồ án nhóm |
| --- | --- |
| 1. Mục tiêu thay đổi & phạm vi dữ liệu | Cập nhật có kiểm soát trên bảng nghiệp vụ của CSDL đồ án (ví dụ điều chỉnh giá/trạng thái theo đúng mã bản ghi/điều kiện nghiệp vụ), chỉ tác động đúng tập dòng mục tiêu. |
| 2. Truy vấn xem trước (`SELECT`) & đếm kỳ vọng (`@ExpectedRows`) | Chạy `SELECT` liệt kê các dòng sẽ bị đổi trước khi sửa và đếm `@ExpectedRows = COUNT(*)` đúng điều kiện `WHERE` (dùng `JOIN` theo khóa/tên danh mục thay vì ghi cứng mã phụ thuộc nếu cần). |
| 3. Điều kiện lọc bắt buộc (`WHERE`) & kiểm tra ngoài phạm vi | Mệnh đề `WHERE` phải đủ điều kiện giới hạn phạm vi; đo số dòng ngoài phạm vi bị lệch giá/trạng thái trước và sau câu lệnh DML (`@OutsideBefore`, `@OutsideAfter`). |
| 4. Giao dịch & ngưỡng `COMMIT` / `ROLLBACK` | Bọc thao tác sửa trong `BEGIN TRANSACTION`, lưu `@AffectedRows = @@ROWCOUNT` ngay sau câu lệnh DML; chỉ `COMMIT` khi `@AffectedRows = @ExpectedRows`, không vi phạm ràng buộc và không lệch ngoài phạm vi, ngược lại `ROLLBACK`. |
| 5. Kiểm chứng sau thực thi & `@@TRANCOUNT` | Chạy `SELECT` kiểm tra giá trị trước/sau trên các dòng mục tiêu và kiểm tra `SELECT @@TRANCOUNT;` phải bằng `0` để không treo giao dịch mở. |
| 6. Xử lý sự cố & khôi phục (`Rollback` / `Backup`) | Nếu phát hiện sai phạm vi hoặc lỗi ngoài ý muốn, `ROLLBACK` ngay lập tức; nếu đã `COMMIT` nhầm thì dùng bản sao lưu/điểm khôi phục hoặc câu lệnh hoàn tác có kiểm soát để đưa dữ liệu về trạng thái đúng. | */

## 2. Ghi nhận đóng góp và kiểm chứng

- Phần cá nhân soạn thảo: Soạn khung Safety Card 6 mục cho CSDL đồ án nhóm theo nghi thức DML an toàn của Lab01.
- Phần còn `UNVERIFIED`: Chưa ánh xạ tên bảng/cột cụ thể của CSDL đồ án nhóm và chưa chạy kiểm thử trên môi trường dữ liệu của nhóm.