# Nhiệm vụ B — Thám tử dữ liệu — Cá nhân

Họ tên: Phạm Văn An  · MSSV: 1971020001  · Lớp: CNTT19-03
GitHub username: <lacquannhat-ops>  ·
Repo cá nhân được cấp: <https://github.com/lacquannhat-ops/Pham-An.git>

Tự chạy từng truy vấn trên máy mình và ghi kết quả của mình. Mỗi câu: **câu hỏi → truy vấn → kết quả quan sát → kết luận một câu**. Chỉ dùng `SELECT`. Đề bài đầy đủ: [docs/05-detective.md](../docs/05-detective.md).

## Q1. Suất 4–9: tên sự kiện và trạng thái

```sql
USE EventPassDB_Core;
SELECT
    es.SessionID,
    es.EventID,
    e.EventName,
    es.VenueID,
    es.StartAt,
    es.Status AS SessionStatus,
    e.Status  AS EventStatus
FROM dbo.EventSessions AS es
JOIN dbo.Events AS e
    ON e.EventID = es.EventID
WHERE es.SessionID BETWEEN 4 AND 9
ORDER BY es.SessionID;

##Q2. Số ghế theo suất và trạng thái (suất 4–9) 
USE EventPassDB_Core;
SELECT
    ss.SessionID,
    ss.Status,
    COUNT(*) AS SeatCount
FROM dbo.SessionSeats AS ss
WHERE ss.SessionID BETWEEN 4 AND 9
GROUP BY ss.SessionID, ss.Status
ORDER BY ss.SessionID, ss.Status;

##Q3. Hạng vé và giá gốc của sự kiện gắn với suất 4
USE EventPassDB_Core;
SELECT
    es.SessionID,
    e.EventID,
    e.EventName,
    tt.TicketTypeID,
    tt.TypeName,
    tt.BasePrice
FROM dbo.EventSessions AS es
JOIN dbo.Events AS e
    ON e.EventID = es.EventID
JOIN dbo.TicketTypes AS tt
    ON tt.EventID = es.EventID
WHERE es.SessionID = 4
ORDER BY tt.TicketTypeID;


##Q4. Số ghế VIP suất 4 trong sandbox của nhóm (số dòng kỳ vọng)
USE EventPassDB_Core;
DECLARE @GroupCode sysname = (SELECT GroupCode FROM dbo.s01_LabConfig WHERE ConfigID = 1);

SELECT
    @GroupCode AS GroupCode,
    COUNT(*)   AS ExpectedVipSession4Rows
FROM dbo.s01_SessionSeats_Sandbox AS ss
JOIN dbo.TicketTypes AS tt
    ON tt.TicketTypeID = ss.TicketTypeID
   AND tt.EventID      = ss.EventID
WHERE ss.GroupCode = @GroupCode
  AND ss.SessionID = 4
  AND tt.TypeName  = N'VIP';


##Q5. Số dòng mục tiêu so với tổng sandbox của nhóm
  USE EventPassDB_Core;
DECLARE @GroupCode sysname = (SELECT GroupCode FROM dbo.s01_LabConfig WHERE ConfigID = 1);

SELECT
    @GroupCode AS GroupCode,
    COUNT(*)   AS TotalSandboxRows,
    SUM(CASE WHEN ss.SessionID = 4 AND tt.TypeName = N'VIP' THEN 1 ELSE 0 END) AS TargetRows,
    SUM(CASE WHEN NOT (ss.SessionID = 4 AND tt.TypeName = N'VIP') THEN 1 ELSE 0 END) AS OutsideTargetRows
FROM dbo.s01_SessionSeats_Sandbox AS ss
JOIN dbo.TicketTypes AS tt
    ON tt.TicketTypeID = ss.TicketTypeID
   AND tt.EventID      = ss.EventID
WHERE ss.GroupCode = @GroupCode;


##Q6. Phân bố St ghế suất 4 trong sandbox.
USE EventPassDB_Core;
DECLARE @GroupCode sysname = (SELECT GroupCode FROM dbo.s01_LabConfig WHERE ConfigID = 1);

SELECT
    ss.Status,
    tt.TypeName,
    COUNT(*)      AS SeatCount,
    MIN(ss.Price) AS MinPrice,
    MAX(ss.Price) AS MaxPrice
FROM dbo.s01_SessionSeats_Sandbox AS ss
JOIN dbo.TicketTypes AS tt
    ON tt.TicketTypeID = ss.TicketTypeID
   AND tt.EventID      = ss.EventID
WHERE ss.GroupCode = @GroupCode
  AND ss.SessionID = 4
GROUP BY ss.Status, tt.TypeName
ORDER BY ss.Status, tt.TypeName;


##Q7. Ghế suất 4–9 không có hạng vé tương ứng
USE EventPassDB_Core;
SELECT
    ss.SessionSeatID,
    ss.SessionID,
    ss.EventID,
    ss.TicketTypeID,
    tt.TicketTypeID AS MatchedTicketTypeID
FROM dbo.SessionSeats AS ss
LEFT JOIN dbo.TicketTypes AS tt
    ON tt.TicketTypeID = ss.TicketTypeID
   AND tt.EventID      = ss.EventID
WHERE ss.SessionID BETWEEN 4 AND 9
  AND tt.TicketTypeID IS NULL;


##Q8. Ghế có VenueID không khớp với suất diễn
  USE EventPassDB_Core;
SELECT
    ss.SessionSeatID,
    ss.SessionID,
    ss.EventID,
    ss.VenueID AS SeatVenueID,
    es.VenueID AS SessionVenueID
FROM dbo.SessionSeats AS ss
JOIN dbo.EventSessions AS es
    ON es.SessionID = ss.SessionID
WHERE ss.SessionID BETWEEN 4 AND 9
  AND ss.VenueID <> es.VenueID;