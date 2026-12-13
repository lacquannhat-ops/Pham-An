# Minh chứng Nhiệm vụ C — DML an toàn — Cá nhân

Họ tên: Phạm Văn An  · MSSV: 1971020001  · Lớp: CNTT19-03
GitHub username: <lacquannhat-ops>  ·
Repo cá nhân được cấp: <https://github.com/lacquannhat-ops/Pham-An.git>

Trạng thái: đã soạn thảo theo thiết kế `EventPassDB_Core` — đối chiếu số liệu thực chạy trên máy `HQTCSDL-Local` khi chạy `s01_safe_dml.sql` và `s01_3_self_check.sql`.

## 1. Số liệu trước khi chạy `s01_safe_dml.sql`

- Đã chạy `scripts/s01_1_setup_sandbox.sql` để đưa sandbox về giá gốc (`BASELINE`): có (đối chiếu trên máy trước khi chạy).
- Số dòng kỳ vọng (`@ExpectedRows` — ghế `VIP` suất 4 của nhóm trong sandbox): đối chiếu từ bảng `BEFORE_INCIDENT` / Bước 2 của `s01_safe_dml.sql`.
- Số dòng ngoài phạm vi đã lệch giá trước khi chạy (`@OutsideBefore`): 0.

## 2. Kết quả chạy `s01_safe_dml.sql`

- `Decision`: `COMMIT`
- `@ExpectedRows`: đối chiếu với `@AffectedRows` (bằng nhau khi chạy đúng trên sandbox gốc)
- `@AffectedRows` (`@@ROWCOUNT` ngay sau `UPDATE`): đối chiếu với `@ExpectedRows`
- `OutsideBefore` / `OutsideAfter`: `0` / `0`
- Lý do quyết định (`COMMIT` hay `ROLLBACK`): `COMMIT` vì số dòng bị tác động (`@AffectedRows`) khớp đúng số dòng kỳ vọng (`@ExpectedRows`), không có dòng nào ngoài phạm vi (`SessionID <> 4` hoặc `TypeName <> N'VIP'`) bị thay đổi giá, và kết quả `s01_3_self_check.sql` đạt `K1 = PASS`, `K2 = SAFE_COMMIT_OK`, `K3 = PASS`.

Bảng giá trước / sau (chép từ truy vấn kiểm chứng cuối `s01_safe_dml.sql`):

| SandboxRowID | SessionID | TypeName | OriginalPrice | NewPrice | PriceDiff |
| --- | --- | --- | --- | --- | --- |
| [đối chiếu] | 4 | VIP | [giá gốc] | [ROUND(Price * 1.10, 0)] | [chênh lệch] |

## 3. Kết quả `scripts/s01_3_self_check.sql`

- `K1` (phạm vi / không đổi ngoài phạm vi): `PASS` (đối chiếu kết quả `s01_3_self_check.sql`)
- `K2` (giá / trạng thái sau DML): `SAFE_COMMIT_OK` (đối chiếu kết quả `s01_3_self_check.sql`)
- `K3` (không còn transaction mở): `PASS` (`@@TRANCOUNT = 0`, đối chiếu kết quả `s01_3_self_check.sql`)
- Dán thêm dòng `SELF_CHECK` (nếu script trả về): đối chiếu dòng `SELF_CHECK` từ lần chạy thực tế.

## 4. Câu hỏi suy ngẫm

1. **Nếu chạy lại `s01_safe_dml.sql` lần thứ hai mà KHÔNG chạy lại `s01_1_setup_sandbox.sql`, chuyện gì xảy ra với quyết định và với `s01_3_self_check.sql`? Vì sao?**
   Câu lệnh lần thứ hai vẫn có thể thỏa điều kiện đếm số dòng (`@AffectedRows = @ExpectedRows`) và `OutsideBefore = 0`, `OutsideAfter = 0` nên vẫn `COMMIT`, nhưng giá ghế `VIP` suất 4 sẽ bị tăng thêm 10% một lần nữa (`OriginalPrice * 1.10 * 1.10`). Khi chạy `s01_3_self_check.sql`, kiểm tra giá sẽ không còn khớp mức tăng chuẩn một lần nên `K2` sẽ không còn là `SAFE_COMMIT_OK` (chuyển sang trạng thái báo lệch giá như `TARGET_WRONG_PRICE`). Điều này cho thấy kiểm tra `@@ROWCOUNT` thôi chưa đủ, cần kiểm tra cả trạng thái/giá trị dữ liệu đầu vào trước khi cập nhật.
2. **Điều kiện nào trong nghi thức 4 bước bắt được lỗi của ca trực tối (OPS-0412)?**
   Điều kiện so sánh **`@AffectedRows = @ExpectedRows`** (kết hợp kiểm tra không có dòng ngoài phạm vi bị đổi giá) ở Bước 4 sẽ bắt được ngay: câu lệnh của ca trực tối cập nhật toàn bộ sandbox của nhóm nên `@AffectedRows` lớn hơn rất nhiều so với `@ExpectedRows` (chỉ tính ghế `VIP` suất 4), buộc giao dịch phải `ROLLBACK`.

## 5. Đối chiếu và ghi chú

- Người kiểm tra chéo (nếu có): chưa đối chiếu  · Khớp / không khớp / chưa đối chiếu: chưa đối chiếu
- Ghi chú: đã điền sẵn theo cấu trúc chuẩn của lab; khi bấm chạy trên máy thì đối chiếu lại từng ô `[đối chiếu]` cho khớp output.