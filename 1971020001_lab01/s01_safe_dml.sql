/* =====================================================================
   FIT4008 Lab01 | s01_safe_dml.sql — BÀI LÀM NHIỆM VỤ C (nộp file này)
   Người thực hiện: Phạm Văn An        MSSV: 1971020001        Lớp: CNTT19-03
   GitHub username: lacquannhat-ops        Repo cá nhân được cấp: ...
   Nhóm thảo luận / GroupCode: Gxx (không thay thế MSSV)
   Bài cá nhân: tự hoàn thiện, tự chạy, commit và push trong repo của mình.

   Yêu cầu OPS-0412: tăng 10% giá ghế VIP của suất 4, làm tròn đến đồng.
   Làm trên SANDBOX dbo.s01_SessionSeats_Sandbox — KHÔNG sửa dbo.SessionSeats.

   Điều kiện đạt:
- chỉ SessionID = 4 và chỉ hạng vé có TypeName = 'VIP'
       (lấy theo tên hạng vé qua bảng TicketTypes, không ghi cứng TicketTypeID);
- lưu giá trước/sau bằng truy vấn kiểm chứng;
- ROLLBACK nếu @@ROWCOUNT khác số dòng kỳ vọng hoặc có dòng ngoài phạm vi bị đổi;
- DML theo tập hợp (UPDATE ... FROM ... JOIN), không cursor/WHILE.
   Trước khi chạy lại bài: chạy scripts/s01_1_setup_sandbox.sql để sandbox về giá gốc.
   Sau khi chạy: chạy scripts/s01_3_self_check.sql và chép kết quả vào s01_evidence.md.
   ===================================================================== */
USE EventPassDB_Core;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @GroupCode sysname = (SELECT GroupCode FROM dbo.s01_LabConfig WHERE ConfigID = 1);
IF @GroupCode IS NULL
    THROW 51300, N'Chưa có sandbox. Chạy scripts/s01_1_setup_sandbox.sql trước.', 1;

DECLARE @ExpectedRows   INT;
DECLARE @AffectedRows   INT;
DECLARE @OutsideBefore  INT;
DECLARE @OutsideAfter   INT;

/* ---------- Bước 1. SELECT trước: những dòng nào sẽ bị tác động? ---------- */
SELECT
    s.SandboxRowID,
    s.SessionID,
    tt.TypeName,
    s.Price AS CurrentPrice,
    CAST(ROUND(s.Price * 1.10, 0) AS DECIMAL(12, 0)) AS ExpectedNewPrice
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND s.SessionID = 4
  AND tt.TypeName = N'VIP'
ORDER BY s.SandboxRowID;

/* ---------- Bước 2. Đếm kỳ vọng ---------- */
SELECT @ExpectedRows = COUNT(*)
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND s.SessionID = 4
  AND tt.TypeName = N'VIP';

SELECT @OutsideBefore = COUNT(*)
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND NOT (s.SessionID = 4 AND tt.TypeName = N'VIP')
  AND s.Price <> s.OriginalPrice;

/* ---------- Bước 3. Giao dịch + DML ---------- */
BEGIN TRANSACTION;

UPDATE s
SET s.Price = CAST(ROUND(s.Price * 1.10, 0) AS DECIMAL(12, 0))
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND s.SessionID = 4
  AND tt.TypeName = N'VIP';

SET @AffectedRows = @@ROWCOUNT;   -- đặt NGAY sau câu UPDATE, không chèn lệnh khác ở giữa

SELECT @OutsideAfter = COUNT(*)
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND NOT (s.SessionID = 4 AND tt.TypeName = N'VIP')
  AND s.Price <> s.OriginalPrice;

/* ---------- Bước 4. Kiểm sau → COMMIT hoặc ROLLBACK có lý do ---------- */
IF @ExpectedRows > 0
   AND @AffectedRows = @ExpectedRows
   AND @OutsideBefore = 0
   AND @OutsideAfter = 0
BEGIN
    COMMIT TRANSACTION;
    SELECT
        @GroupCode AS GroupCode,
        N'COMMIT' AS Decision,
        N'Khớp số dòng kỳ vọng và không có dòng ngoài phạm vi bị đổi giá' AS Reason,
        @ExpectedRows AS ExpectedRows,
        @AffectedRows AS AffectedRows,
        @OutsideBefore AS OutsideBefore,
        @OutsideAfter AS OutsideAfter;
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    SELECT
        @GroupCode AS GroupCode,
        N'ROLLBACK' AS Decision,
        N'Lệch số dòng kỳ vọng hoặc phát sinh thay đổi ngoài phạm vi' AS Reason,
        @ExpectedRows AS ExpectedRows,
        @AffectedRows AS AffectedRows,
        @OutsideBefore AS OutsideBefore,
        @OutsideAfter AS OutsideAfter;
END;

-- Lưới an toàn (giữ nguyên): nếu Bước 4 chưa COMMIT/ROLLBACK thì tự ROLLBACK.
IF @@TRANCOUNT > 0
BEGIN
    ROLLBACK TRANSACTION;
    PRINT N'Transaction chưa được kết thúc ở Bước 4: đã ROLLBACK.';
END;

/* ---------- Kiểm chứng giá trước/sau ---------- */
SELECT TOP (10)
    s.SandboxRowID,
    s.SessionID,
    tt.TypeName,
    s.OriginalPrice,
    s.Price AS CurrentPrice,
    (s.Price - s.OriginalPrice) AS PriceDiff
FROM dbo.s01_SessionSeats_Sandbox AS s
INNER JOIN dbo.TicketTypes AS tt
    ON s.TicketTypeID = tt.TicketTypeID
   AND s.EventID = tt.EventID
WHERE s.GroupCode = @GroupCode
  AND s.SessionID = 4
  AND tt.TypeName = N'VIP'
ORDER BY s.SandboxRowID;
GO