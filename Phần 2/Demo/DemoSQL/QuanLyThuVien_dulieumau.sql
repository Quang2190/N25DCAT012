-- =====================================================================
-- BAI TAP NHOM CO SO DU LIEU - PHAN 1: HE THONG QUAN LY THU VIEN
-- =====================================================================
USE master;
GO
IF DB_ID('QuanLyThuVien') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyThuVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyThuVien;
END
GO

CREATE DATABASE QuanLyThuVien;
GO
USE QuanLyThuVien;
GO

-- =====================================================================
-- 1. TAO CAU TRUC BANG (DDL - DAT CHUAN 3NF)
-- =====================================================================
CREATE TABLE THE_LOAI (
    MaTheLoai VARCHAR(10) PRIMARY KEY,
    TenTheLoai NVARCHAR(100) NOT NULL
);

CREATE TABLE NHA_XUAT_BAN (
    MaNXB VARCHAR(10) PRIMARY KEY,
    TenNXB NVARCHAR(150) NOT NULL,
    DiaChi NVARCHAR(200),
    SoDienThoai VARCHAR(15)
);

CREATE TABLE TAC_GIA (
    MaTacGia VARCHAR(10) PRIMARY KEY,
    TenTacGia NVARCHAR(100) NOT NULL,
    QuocTich NVARCHAR(50)
);

CREATE TABLE DOC_GIA (
    MaDocGia VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    Email VARCHAR(100) UNIQUE,
    SoDienThoai VARCHAR(15),
    NgayTaoThe DATE DEFAULT GETDATE(),
    HanThe DATE NOT NULL
);

CREATE TABLE DAU_SACH (
    MaDauSach VARCHAR(10) PRIMARY KEY,
    TenSach NVARCHAR(200) NOT NULL,
    NamXuatBan INT CHECK (NamXuatBan <= YEAR(GETDATE())),
    MaNXB VARCHAR(10) FOREIGN KEY REFERENCES NHA_XUAT_BAN(MaNXB),
    MaTheLoai VARCHAR(10) FOREIGN KEY REFERENCES THE_LOAI(MaTheLoai),
    SoLuongTong INT DEFAULT 0 CHECK (SoLuongTong >= 0),
    SoLuongKhaDung INT DEFAULT 0 CHECK (SoLuongKhaDung >= 0)
);

CREATE TABLE VIET_SACH (
    MaDauSach VARCHAR(10) FOREIGN KEY REFERENCES DAU_SACH(MaDauSach),
    MaTacGia VARCHAR(10) FOREIGN KEY REFERENCES TAC_GIA(MaTacGia),
    VaiTro NVARCHAR(50) DEFAULT N'Chủ biên',
    PRIMARY KEY (MaDauSach, MaTacGia)
);

CREATE TABLE CUON_SACH (
    MaCuonSach VARCHAR(15) PRIMARY KEY,
    MaDauSach VARCHAR(10) FOREIGN KEY REFERENCES DAU_SACH(MaDauSach),
    ViTriLuuTru NVARCHAR(50),
    TinhTrang NVARCHAR(50) DEFAULT N'KhaDung' CHECK (TinhTrang IN (N'KhaDung', N'DangMuon', N'Hong', N'Mat'))
);

CREATE TABLE PHIEU_MUON (
    MaPhieuMuon VARCHAR(15) PRIMARY KEY,
    MaDocGia VARCHAR(10) FOREIGN KEY REFERENCES DOC_GIA(MaDocGia),
    NgayMuon DATE DEFAULT GETDATE(),
    HanTra DATE NOT NULL,
    NguoiLap NVARCHAR(100)
);

CREATE TABLE CHI_TIET_MUON (
    MaPhieuMuon VARCHAR(15) FOREIGN KEY REFERENCES PHIEU_MUON(MaPhieuMuon),
    MaCuonSach VARCHAR(15) FOREIGN KEY REFERENCES CUON_SACH(MaCuonSach),
    NgayTraThucTe DATE NULL,
    TrangThaiTra NVARCHAR(50) DEFAULT N'DangMuon' CHECK (TrangThaiTra IN (N'DangMuon', N'DaTra', N'Mat')),
    TienPhat DECIMAL(10, 2) DEFAULT 0 CHECK (TienPhat >= 0),
    PRIMARY KEY (MaPhieuMuon, MaCuonSach)
);
GO

-- =====================================================================
-- 2. NHAP DU LIEU MAU CHO TOAN BO 9 BANG (DML - INSERT)
-- =====================================================================
INSERT INTO THE_LOAI (MaTheLoai, TenTheLoai) VALUES
('TL01', N'Công nghệ thông tin'),
('TL02', N'An toàn thông tin'),
('TL03', N'Toán học & Xác suất'),
('TL04', N'Triết học & Lý luận'),
('TL05', N'Kỹ năng mềm');

INSERT INTO NHA_XUAT_BAN (MaNXB, TenNXB, DiaChi, SoDienThoai) VALUES
('NXB01', N'NXB Thông tin và Truyền thông', N'Hà Nội', '02435772143'),
('NXB02', N'NXB Giáo dục Việt Nam', N'Hà Nội', '02438220801'),
('NXB03', N'NXB Đại học Quốc gia TP.HCM', N'TP. Hồ Chí Minh', '02837242160'),
('NXB04', N'Pearson Education', N'New York, USA', '012126413900'),
('NXB05', N'O''Reilly Media', N'California, USA', '017078277000');

INSERT INTO TAC_GIA (MaTacGia, TenTacGia, QuocTich) VALUES
('TG01', N'Ramez Elmasri', N'Mỹ'),
('TG02', N'Shamkant B. Navathe', N'Mỹ'),
('TG03', N'Nguyễn Văn A', N'Việt Nam'),
('TG04', N'Trần Thị B', N'Việt Nam'),
('TG05', N'William Stallings', N'Mỹ'),
('TG06', N'Lê Minh C', N'Việt Nam');

INSERT INTO DOC_GIA (MaDocGia, HoTen, NgaySinh, Email, SoDienThoai, NgayTaoThe, HanThe) VALUES
('DG01', N'Nguyễn Hoàng Nam', '2007-03-15', 'namnh@student.edu.vn', '0901111001', '2025-09-01', '2029-09-01'),
('DG02', N'Trần Minh Vũ', '2007-05-20', 'vutm@student.edu.vn', '0901111002', '2025-09-01', '2029-09-01'),
('DG03', N'Lê Quốc Tân', '2007-08-10', 'tanlq@student.edu.vn', '0901111003', '2025-09-02', '2029-09-02'),
('DG04', N'Phạm Đăng Quang', '2007-11-25', 'quangpd@student.edu.vn', '0901111004', '2025-09-02', '2029-09-02'),
('DG05', N'Võ Đức Thái', '2007-01-12', 'thaivd@student.edu.vn', '0901111005', '2025-09-03', '2029-09-03'),
('DG06', N'Đặng Thanh Thảo', '2007-10-28', 'thaodt@student.edu.vn', '0901111006', '2025-09-05', '2029-09-05');

INSERT INTO DAU_SACH (MaDauSach, TenSach, NamXuatBan, MaNXB, MaTheLoai, SoLuongTong, SoLuongKhaDung) VALUES
('DS01', N'Fundamentals of Database Systems (7th Ed)', 2016, 'NXB04', 'TL01', 3, 2),
('DS02', N'Cryptography and Network Security', 2020, 'NXB04', 'TL02', 2, 1),
('DS03', N'Cấu trúc dữ liệu và Giải thuật C++', 2022, 'NXB03', 'TL01', 2, 2),
('DS04', N'Giáo trình Triết học Mác - Lênin', 2021, 'NXB02', 'TL04', 2, 1),
('DS05', N'Xác suất thống kê ứng dụng', 2019, 'NXB03', 'TL03', 2, 1),
('DS06', N'Thực hành Pentest Web hiện đại', 2023, 'NXB01', 'TL02', 1, 1);

INSERT INTO VIET_SACH (MaDauSach, MaTacGia, VaiTro) VALUES
('DS01', 'TG01', N'Đồng chủ biên'),
('DS01', 'TG02', N'Đồng chủ biên'),
('DS02', 'TG05', N'Tác giả chính'),
('DS03', 'TG03', N'Chủ biên'),
('DS04', 'TG04', N'Chủ biên'),
('DS05', 'TG06', N'Tác giả chính'),
('DS06', 'TG03', N'Đồng tác giả');

INSERT INTO CUON_SACH (MaCuonSach, MaDauSach, ViTriLuuTru, TinhTrang) VALUES
('CS001', 'DS01', N'Kệ A1 - Ngăn 1', N'DangMuon'),
('CS002', 'DS01', N'Kệ A1 - Ngăn 1', N'KhaDung'),
('CS003', 'DS01', N'Kệ A1 - Ngăn 1', N'KhaDung'),
('CS004', 'DS02', N'Kệ B2 - Ngăn 3', N'DangMuon'),
('CS005', 'DS02', N'Kệ B2 - Ngăn 3', N'KhaDung'),
('CS006', 'DS03', N'Kệ A2 - Ngăn 2', N'KhaDung'),
('CS007', 'DS03', N'Kệ A2 - Ngăn 2', N'KhaDung'),
('CS008', 'DS04', N'Kệ C1 - Ngăn 1', N'DangMuon'),
('CS009', 'DS04', N'Kệ C1 - Ngăn 1', N'KhaDung'),
('CS010', 'DS05', N'Kệ C2 - Ngăn 4', N'KhaDung'),
('CS011', 'DS05', N'Kệ C2 - Ngăn 4', N'Hong'),
('CS012', 'DS06', N'Kệ B1 - Ngăn 2', N'KhaDung');

INSERT INTO PHIEU_MUON (MaPhieuMuon, MaDocGia, NgayMuon, HanTra, NguoiLap) VALUES
('PM001', 'DG01', '2026-10-01', '2026-10-15', N'Thủ thư Lan'),
('PM002', 'DG02', '2026-10-25', '2026-11-10', N'Thủ thư Lan'), -- Qua han
('PM003', 'DG03', '2026-11-01', '2026-11-15', N'Thủ thư Hùng'), -- Qua han
('PM004', 'DG04', '2026-11-20', '2026-12-10', N'Thủ thư Hùng'), -- Con han
('PM005', 'DG06', '2026-11-01', '2026-11-15', N'Thủ thư Lan');  -- Da tra tre va nop phat

INSERT INTO CHI_TIET_MUON (MaPhieuMuon, MaCuonSach, NgayTraThucTe, TrangThaiTra, TienPhat) VALUES
('PM001', 'CS002', '2026-10-12', N'DaTra', 0),
('PM001', 'CS006', '2026-10-12', N'DaTra', 0),
('PM002', 'CS001', NULL, N'DangMuon', 0),
('PM003', 'CS004', NULL, N'DangMuon', 0),
('PM004', 'CS008', NULL, N'DangMuon', 0),
('PM005', 'CS010', '2026-11-20', N'DaTra', 25000);
GO

-- =====================================================================
-- 3. TAO TRIGGER TU DONG CAP NHAT SO LUONG KHA DUNG KHI MUON SACH
-- =====================================================================
CREATE TRIGGER trg_CapNhatKhaDung_Muon
ON CHI_TIET_MUON
AFTER INSERT
AS
BEGIN
    UPDATE DAU_SACH
    SET SoLuongKhaDung = SoLuongKhaDung - 1
    FROM DAU_SACH ds
    JOIN CUON_SACH cs ON ds.MaDauSach = cs.MaDauSach
    JOIN inserted i ON cs.MaCuonSach = i.MaCuonSach;

    UPDATE CUON_SACH
    SET TinhTrang = N'DangMuon'
    FROM CUON_SACH cs
    JOIN inserted i ON cs.MaCuonSach = i.MaCuonSach;
END;
GO

-- =====================================================================
-- 4. CAC THAO TAC THEM, SUA, XOA & TRUY VAN TU CO BAN DEN NANG CAO
-- =====================================================================

-- [DML 1] INSERT: Them doc gia moi va xoa thu nghiem (DELETE)
INSERT INTO DOC_GIA (MaDocGia, HoTen, NgaySinh, Email, SoDienThoai, HanThe)
VALUES ('DG99', N'Tài khoản Test', '2007-01-01', 'test99@student.edu.vn', '0999999999', '2028-01-01');

-- [DML 2] UPDATE: Gia han the cho doc gia DG99 them 1 nam
UPDATE DOC_GIA
SET HanThe = DATEADD(YEAR, 1, HanThe)
WHERE MaDocGia = 'DG99';

-- [DML 3] DELETE: Xoa doc gia test sau khi kiem tra
DELETE FROM DOC_GIA WHERE MaDocGia = 'DG99';

-- [QUERY 1] Liet ke thong tin dau sach kem Ten The loai, Ten NXB va Danh sach Tac gia
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    tl.TenTheLoai,
    nxb.TenNXB,
    STRING_AGG(tg.TenTacGia, ', ') AS CacTacGia,
    ds.SoLuongKhaDung
FROM DAU_SACH ds
JOIN THE_LOAI tl ON ds.MaTheLoai = tl.MaTheLoai
JOIN NHA_XUAT_BAN nxb ON ds.MaNXB = nxb.MaNXB
JOIN VIET_SACH vs ON ds.MaDauSach = vs.MaDauSach
JOIN TAC_GIA tg ON vs.MaTacGia = tg.MaTacGia
GROUP BY ds.MaDauSach, ds.TenSach, tl.TenTheLoai, nxb.TenNXB, ds.SoLuongKhaDung;

-- [QUERY 2] Danh sach doc gia dang muon sach QUA HAN tinh den hien tai
SELECT 
    dg.MaDocGia,
    dg.HoTen,
    dg.SoDienThoai,
    pm.MaPhieuMuon,
    ds.TenSach,
    pm.HanTra,
    DATEDIFF(DAY, pm.HanTra, GETDATE()) AS SoNgayQuaHan,
    DATEDIFF(DAY, pm.HanTra, GETDATE()) * 5000 AS TienPhatDuKien
FROM DOC_GIA dg
JOIN PHIEU_MUON pm ON dg.MaDocGia = pm.MaDocGia
JOIN CHI_TIET_MUON ctm ON pm.MaPhieuMuon = ctm.MaPhieuMuon
JOIN CUON_SACH cs ON ctm.MaCuonSach = cs.MaCuonSach
JOIN DAU_SACH ds ON cs.MaDauSach = ds.MaDauSach
WHERE ctm.TrangThaiTra = N'DangMuon'
  AND pm.HanTra < GETDATE();

-- [QUERY 3] Thong ke so dau sach va tong so ban in theo tung the loai (GROUP BY + HAVING)
SELECT 
    tl.MaTheLoai,
    tl.TenTheLoai,
    COUNT(DISTINCT ds.MaDauSach) AS SoDauSach,
    ISNULL(SUM(ds.SoLuongTong), 0) AS TongSoCuon
FROM THE_LOAI tl
LEFT JOIN DAU_SACH ds ON tl.MaTheLoai = ds.MaTheLoai
GROUP BY tl.MaTheLoai, tl.TenTheLoai
HAVING COUNT(DISTINCT ds.MaDauSach) >= 1
ORDER BY TongSoCuon DESC;

-- [QUERY 4] Subquery: Tim cac dau sach CHUA TUNG duoc doc gia nao muon
SELECT MaDauSach, TenSach, NamXuatBan
FROM DAU_SACH
WHERE MaDauSach NOT IN (
    SELECT DISTINCT cs.MaDauSach
    FROM CUON_SACH cs
    JOIN CHI_TIET_MUON ctm ON cs.MaCuonSach = ctm.MaCuonSach
);

-- [QUERY 5] Top 3 dau sach duoc muon nhieu nhat
SELECT TOP 3
    ds.MaDauSach,
    ds.TenSach,
    COUNT(ctm.MaCuonSach) AS SoLuotMuon
FROM DAU_SACH ds
JOIN CUON_SACH cs ON ds.MaDauSach = cs.MaDauSach
JOIN CHI_TIET_MUON ctm ON cs.MaCuonSach = ctm.MaCuonSach
GROUP BY ds.MaDauSach, ds.TenSach
ORDER BY SoLuotMuon DESC;

-- [QUERY 6] Thong ke tong tien phat thu duoc theo tung thu thu lap phieu
SELECT 
    pm.NguoiLap,
    COUNT(DISTINCT pm.MaPhieuMuon) AS SoPhieuDaLap,
    SUM(ctm.TienPhat) AS TongTienPhatThuDuoc
FROM PHIEU_MUON pm
JOIN CHI_TIET_MUON ctm ON pm.MaPhieuMuon = ctm.MaPhieuMuon
GROUP BY pm.NguoiLap;
GO

-- [QUERY 7] Tao VIEW theo doi tinh trang kho sach hien tai
CREATE VIEW vw_TinhTrangKhoSach AS
SELECT 
    ds.MaDauSach,
    ds.TenSach,
    ds.SoLuongTong,
    ds.SoLuongKhaDung,
    (ds.SoLuongTong - ds.SoLuongKhaDung) AS DangMuonHoacHong
FROM DAU_SACH ds;
GO

SELECT * FROM vw_TinhTrangKhoSach;
GO