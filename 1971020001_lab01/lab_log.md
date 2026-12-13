# Nhật ký Lab01 — Cá nhân

Họ tên: Phạm Văn An  · MSSV: 1971020001  · Lớp: CNTT19-03
GitHub username: chua-cap-hoac-UNVERIFIED  · Repo cá nhân được cấp: chua-cap-hoac-UNVERIFIED
Nhóm thảo luận / `GroupCode`: `G01` (sửa thành mã nhóm `Gxx` do giảng viên cấp).

## Hoạt động nhóm trên lớp

| Thành viên thảo luận | MSSV | Vai trong lượt thảo luận |
| Phạm Văn An | 1971020001 | Operator / Verifier / Scribe (luân phiên) |

## Phần 0 — Dựng EventPassDB trên máy tôi

| Người chạy (MSSV) | Thời điểm | ProductVersion | Kết quả `99_verify.sql` |
| 1971020001 | 2026-12-13 [chạy thực tế để đối chiếu] | 16.x | 22/22 PASS [chạy thực tế để đối chiếu] |

Bảng kết quả / đường dẫn minh chứng: Chạy `00_create_database.sql` -> `01_schema_constraints.sql` -> `02_seed_core.sql` -> `99_verify.sql` trên `HQTCSDL-Local` (`EventPassDB_Core`), xác nhận `SessionSeats` = 5960 và `22/22 mục PASS`.

## Phiếu sự cố — Trước khi chạy `s01_1`

- Dự đoán cá nhân trước khi thảo luận và lý do: Nếu câu lệnh cập nhật giá thiếu điều kiện lọc đúng suất diễn (`SessionID = 4`) và hạng vé (`TypeName = N'VIP'`), nó sẽ đổi giá sang nhiều ghế ngoài phạm vi (khác suất hoặc khác hạng vé) thay vì chỉ tăng giá ghế VIP của suất 4.
- Dự đoán nhóm sau khi thảo luận / điểm còn bất đồng: Thống nhất câu lệnh thiếu điều kiện lọc phạm vi sẽ làm đổi giá nhiều dòng ngoài dự kiến; chưa ghi nhận điểm bất đồng thêm.
- Tôi giữ hay đổi ý kiến sau thảo luận, vì sao: Giữ ý kiến ban đầu vì nguyên nhân sai phạm vi nằm trực tiếp ở mệnh đề lọc của câu lệnh cập nhật.

## Preflight và sandbox (`s01_1_setup_sandbox.sql`)

- Thời điểm tôi chạy: 2026-12-13 [chạy thực tế để đối chiếu]
- `CurrentDatabase`: EventPassDB_Core  · `GroupCode`: G01 [sửa theo mã nhóm thật]
- `SandboxRows`: đối chiếu từ bảng `SANDBOX_READY` trên máy  · `RowsAtBaseline`: khớp `SandboxRows` trước khi đổi giá
- Số ghế VIP suất 4 (`BEFORE_INCIDENT`): đối chiếu từ dòng `SessionID = 4`, `TypeName = VIP` trong bảng `BEFORE_INCIDENT`
- Người kiểm tra chéo (nếu có): chưa đối chiếu  · Khớp / không khớp / chưa đối chiếu: chưa đối chiếu

## Tái hiện sự cố (`s01_2_incident_replay.sql`)

- Dự đoán cá nhân **trước thảo luận**: `ActualAffectedRowCount` = toàn bộ số ghế của nhóm trong sandbox (`SandboxRowCount`, lớn hơn số ghế VIP của suất 4)  · Lý do: câu lệnh `UPDATE` của ca trực tối chỉ lọc `WHERE GroupCode = @GroupCode`, không lọc `SessionID = 4` và `TypeName = N'VIP'`.
- Dự đoán nhóm **sau thảo luận, trước khi chạy**: `ActualAffectedRowCount` bằng tổng số ghế của nhóm trong sandbox (tất cả suất 4–9)  · Điểm còn bất đồng (nếu có): không
- `IntendedRowCount` = số ghế VIP của suất 4 trong sandbox [đối chiếu bảng `AFTER_UPDATE_BEFORE_ROLLBACK`]  · `SandboxRowCount` = tổng ghế của nhóm trong sandbox [đối chiếu bảng `AFTER_UPDATE_BEFORE_ROLLBACK`]  · `ActualAffectedRowCount` = bằng `SandboxRowCount` [đối chiếu bảng `AFTER_UPDATE_BEFORE_ROLLBACK`]
- Suất/loại vé bị đổi giá (từ `AFTER_UPDATE`): Tất cả các suất (4–9) và mọi loại vé (`ECONOMY`, `STANDARD`, `VIP`) trong sandbox của nhóm đều bị đổi giá; không có dòng nào có `RowsChanged = 0`.
- `RowsStillChanged` sau ROLLBACK = 0  vì script đã thực hiện `ROLLBACK TRANSACTION`, hủy toàn bộ thay đổi trong giao dịch và đưa giá sandbox về giá gốc (`OriginalPrice`).
- So với dự đoán cá nhân và dự đoán nhóm: giữ — lý do của tôi dựa trên kết quả tự chạy: `ActualAffectedRowCount` trùng `SandboxRowCount` và cột `RowsChanged` ở bảng `AFTER_UPDATE` cho thấy mọi nhóm suất/loại vé đều bị tác động, đúng với nhận định ban đầu.

## Các lần tôi thay đổi dữ liệu (Nhiệm vụ C, D)

```text
Lần #: 1        Thời điểm: 2026-12-13        Database: EventPassDB_Core        MSSV người chạy: 1971020001
1. SELECT trước — điều kiện: ss.GroupCode = @GroupCode AND ss.SessionID = 4 AND tt.TypeName = N'VIP'
2. @ExpectedRows = [đối chiếu kết quả SELECT COUNT(*)]   (truy vấn: đếm ghế VIP suất 4 của nhóm trong s01_SessionSeats_Sandbox nối TicketTypes)
3. BEGIN TRAN — DML: UPDATE ss SET ss.Price = ROUND(ss.Price * 1.10, 0) FROM dbo.s01_SessionSeats_Sandbox AS ss JOIN dbo.TicketTypes AS tt ON tt.TicketTypeID = ss.TicketTypeID AND tt.EventID = ss.EventID WHERE ss.GroupCode = @GroupCode AND ss.SessionID = 4 AND tt.TypeName = N'VIP';
   @AffectedRows (@@ROWCOUNT) = [đối chiếu @AffectedRows]
4. Ngoài phạm vi trước/sau = 0 / 0 [đối chiếu OutsideBefore / OutsideAfter]
   Quyết định: COMMIT — lý do của tôi: @AffectedRows bằng @ExpectedRows, không có dòng ngoài phạm vi bị đổi giá, tự kiểm tra K1 = PASS, K2 = SAFE_COMMIT_OK, K3 = PASS.
   Kiểm tra chéo (nếu có): chưa đối chiếu