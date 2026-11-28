IF DB_ID('QuanLyThuVien') IS NULL
    CREATE DATABASE QuanLyThuVien;
GO
USE QuanLyThuVien;
GO

-- =====================================================================
-- PHAN A: TAO BANG VA NAP 50.000 DONG DU LIEU (CHAY TRUOC 1 LAN)
-- =====================================================================
IF OBJECT_ID('SACH_HEAP', 'U') IS NOT NULL DROP TABLE SACH_HEAP;
CREATE TABLE SACH_HEAP (
    MaSach INT NOT NULL,
    TenSach NVARCHAR(100),
    TacGia NVARCHAR(100),
    MoTa CHAR(200) -- Do dai co dinh (Fixed-length record - Muc 16.4)
);

IF OBJECT_ID('SACH_ORDERED', 'U') IS NOT NULL DROP TABLE SACH_ORDERED;
CREATE TABLE SACH_ORDERED (
    MaSach INT NOT NULL PRIMARY KEY CLUSTERED, -- Sap xep vat ly theo khoa (Muc 16.7)
    TenSach NVARCHAR(100),
    TacGia NVARCHAR(100),
    MoTa CHAR(200)
);
GO

SET NOCOUNT ON;
WITH Numbers AS (
    SELECT TOP 50000 ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO SACH_HEAP (MaSach, TenSach, TacGia, MoTa)
SELECT 
    n, 
    N'Cơ sở dữ liệu Tập ' + CAST(n AS NVARCHAR(10)), 
    N'Elmasri & Navathe', 
    'Du lieu mo phong ban ghi co dinh tren khoi dia 8KB'
FROM Numbers;

INSERT INTO SACH_ORDERED (MaSach, TenSach, TacGia, MoTa)
SELECT MaSach, TenSach, TacGia, MoTa FROM SACH_HEAP;
GO

-- =====================================================================
-- PHAN B: DO SO LUONG BLOCK DIA PHAI DOC (CHAY KHI THUYET TRINH)
-- Boi den tu day xuong cuoi -> Bam F5 -> Xem tab "Messages"
-- =====================================================================
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

PRINT N'=== 1. TRUY VAN TREN HEAP FILE (TIM KIEM TUYEN TINH - MUC 16.6) ===';
SELECT * FROM SACH_HEAP WHERE MaSach = 45678;

PRINT N'=== 2. TRUY VAN TREN ORDERED FILE (TIM KIEM CO THU TU - MUC 16.7) ===';
SELECT * FROM SACH_ORDERED WHERE MaSach = 45678;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO