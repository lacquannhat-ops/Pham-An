# Nhiệm vụ D — Ràng buộc — Cá nhân

Họ tên: Phạm Văn An  · MSSV: 1971020001  · Lớp: CNTT19-03
GitHub username: <lacquannhat-ops>  ·
Repo cá nhân được cấp: <https://github.com/lacquannhat-ops/Pham-An.git>
Đề bài: [docs/07-constraints.md](../docs/07-constraints.md).

## 1. Truy vấn metadata đã dùng

```sql
USE EventPassDB_Core;

-- PK và UNIQUE constraint trên dbo.SessionSeats và dbo.OrderItems
SELECT
    OBJECT_NAME(kc.parent_object_id) AS TableName,
    kc.name AS ConstraintName,
    kc.type_desc,
    STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS ColumnsList
FROM sys.key_constraints AS kc
JOIN sys.index_columns AS ic
    ON ic.object_id = kc.parent_object_id
   AND ic.index_id  = kc.unique_index_id
JOIN sys.columns AS c
    ON c.object_id = ic.object_id
   AND c.column_id = ic.column_id
WHERE kc.parent_object_id IN (OBJECT_ID(N'dbo.SessionSeats'), OBJECT_ID(N'dbo.OrderItems'))
GROUP BY OBJECT_NAME(kc.parent_object_id), kc.name, kc.type_desc
ORDER BY TableName, kc.type_desc, kc.name;

/* BẢNG TỔNG HỢP CÁC RÀNG BUỘC TRONG EVENTPASSDB

| Loại ràng buộc | Tên ràng buộc | Bảng / Cột áp dụng | Ý nghĩa vận hành |
|---|---|---|---|
| PRIMARY KEY | PK_SessionSeats (tra cứu qua sys.key_constraints) | dbo.SessionSeats (SessionSeatID) | Định danh duy nhất từng bản ghi ghế thuộc một suất diễn. |
| FOREIGN KEY | FK_SessionSeats_EventSessions / FK_SessionSeats_TicketTypes / FK_SessionSeats_Seats | dbo.SessionSeats → EventSessions, TicketTypes, Seats | Ngăn tham chiếu đến bản ghi không tồn tại và giữ tính nhất quán EventID, VenueID, TicketTypeID, SeatID. |
| CHECK | Ràng buộc CHECK trên Price và CK_SessionSeats_Hold (xác nhận tên qua sys.check_constraints) | dbo.SessionSeats (Price, Status, HoldByCustomerID, HoldUntil) | Chặn giá âm hoặc sai miền giá trị, đồng thời đảm bảo thông tin giữ chỗ chỉ tồn tại khi ghế ở trạng thái ON_HOLD. |
| UNIQUE | UX_OrderItems_ActiveSeat (và các ràng buộc/index UNIQUE tra qua sys.key_constraints / sys.indexes) | dbo.OrderItems / dbo.SessionSeats | Chặn trùng ghế theo quy tắc nghiệp vụ, chẳng hạn hai đơn đang hoạt động RESERVED/PAID cùng giữ một ghế. |*/

-- FOREIGN KEY trên dbo.SessionSeats
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ParentTable,
    STRING_AGG(pc.name, ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id) AS ParentColumns,
    OBJECT_NAME(fk.referenced_object_id) AS ReferencedTable,
    STRING_AGG(rc.name, ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id) AS ReferencedColumns
FROM sys.foreign_keys AS fk
JOIN sys.foreign_key_columns AS fkc
    ON fkc.constraint_object_id = fk.object_id
JOIN sys.columns AS pc
    ON pc.object_id = fkc.parent_object_id
   AND pc.column_id = fkc.parent_column_id
JOIN sys.columns AS rc
    ON rc.object_id = fkc.referenced_object_id
   AND rc.column_id = fkc.referenced_column_id
WHERE fk.parent_object_id = OBJECT_ID(N'dbo.SessionSeats')
GROUP BY fk.name, fk.parent_object_id, fk.referenced_object_id
ORDER BY fk.name;

-- CHECK constraint trên dbo.SessionSeats
SELECT
    name AS CheckConstraintName,
    definition
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID(N'dbo.SessionSeats')
ORDER BY name;

-- Index duy nhất / filtered index trên dbo.SessionSeats và dbo.OrderItems
SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc,
    i.is_unique,
    i.has_filter,
    i.filter_definition
FROM sys.indexes AS i
WHERE i.object_id IN (OBJECT_ID(N'dbo.SessionSeats'), OBJECT_ID(N'dbo.OrderItems'))
  AND i.name IS NOT NULL
ORDER BY TableName, i.name;

--3. Thử nghiệm có rollback 
SQL
USE EventPassDB_Core;
BEGIN TRANSACTION;
UPDATE dbo.SessionSeats
SET Price = -1
WHERE SessionSeatID = (SELECT TOP (1) SessionSeatID FROM dbo.SessionSeats ORDER BY SessionSeatID);
ROLLBACK TRANSACTION;
SELECT @@TRANCOUNT AS OpenTransactions;   -- phải bằng 0


--4. Kết luận
/* Các ràng buộc trên không ngăn được sự cố OPS-0412. Lý do: câu lệnh của ca trực tối tăng giá thêm 10% (ROUND(Price * 1.10, 0)) trên toàn bộ phạm vi lọc (WHERE GroupCode = @GroupCode), mà giá trị mới vẫn là số dương hợp lệ (>= 0), trạng thái ghế và các khóa ngoại không bị vi phạm—về mặt cấu trúc/miền dữ liệu thì hợp lệ, nhưng sai nghiệp vụ (đổi nhầm các suất và hạng vé ngoài yêu cầu).

Biện pháp thực sự ngăn được là nghi thức DML 4 bước: SELECT và đếm đúng số dòng kỳ vọng (@ExpectedRows) trước khi sửa, lọc chính xác điều kiện (SessionID = 4 và TypeName = N'VIP'), chạy trong BEGIN TRANSACTION, đối chiếu @@ROWCOUNT và kiểm tra ngoài phạm vi trước khi COMMIT (nếu lệch thì ROLLBACK)*/