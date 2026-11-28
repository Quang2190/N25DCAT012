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
    TinhTrang NVARCHAR(50) DEFAULT N'KhaDung'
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
    TrangThaiTra NVARCHAR(50) DEFAULT N'DangMuon',
    TienPhat DECIMAL(10, 2) DEFAULT 0,
    PRIMARY KEY (MaPhieuMuon, MaCuonSach)
);
GO

INSERT INTO THE_LOAI (MaTheLoai, TenTheLoai) VALUES
('TL01', N'Công nghệ thông tin'),
('TL02', N'An toàn thông tin'),
('TL03', N'Kinh tế - Quản trị'),
('TL04', N'Văn học Việt Nam'),
('TL05', N'Kỹ năng sống');

INSERT INTO NHA_XUAT_BAN (MaNXB, TenNXB, DiaChi, SoDienThoai) VALUES
('NXB01', N'NXB Thông tin và Truyền thông', N'Hà Nội', '02435772143'),
('NXB02', N'NXB Khoa học và Kỹ thuật', N'Hà Nội', '02438220686'),
('NXB03', N'NXB Trẻ', N'TP. Hồ Chí Minh', '02839316289'),
('NXB04', N'NXB Đại học Quốc gia', N'Hà Nội', '02437547936');

INSERT INTO TAC_GIA (MaTacGia, TenTacGia, QuocTich) VALUES
('TG01', N'Ramez Elmasri', N'Mỹ'),
('TG02', N'Shamkant B. Navathe', N'Mỹ'),
('TG03', N'Nguyễn Nhật Ánh', N'Việt Nam'),
('TG04', N'Andrew S. Tanenbaum', N'Mỹ'),
('TG05', N'Lê Minh Hoàng', N'Việt Nam');

INSERT INTO DOC_GIA (MaDocGia, HoTen, NgaySinh, Email, SoDienThoai, NgayTaoThe, HanThe) VALUES
('DG01', N'Nguyễn Văn An', '2005-03-15', 'an.nv@ptit.edu.vn', '0912345671', '2025-09-01', '2029-09-01'),
('DG02', N'Trần Thị Bình', '2006-07-22', 'binh.tt@ptit.edu.vn', '0912345672', '2025-09-01', '2029-09-01'),
('DG03', N'Lê Hoàng Cường', '2007-11-01', 'cuong.lh@ptit.edu.vn', '0912345673', '2025-09-05', '2029-09-05'),
('DG04', N'Phạm Minh Đức', '2006-01-10', 'duc.pm@ptit.edu.vn', '0912345674', '2025-09-10', '2029-09-10'),
('DG05', N'Vũ Thu Hà', '2005-12-05', 'ha.vt@ptit.edu.vn', '0912345675', '2025-09-15', '2029-09-15'),
('DG06', N'Hoàng Gia Bảo', '2007-04-18', 'bao.hg@ptit.edu.vn', '0912345676', '2026-01-10', '2030-01-10');

INSERT INTO DAU_SACH (MaDauSach, TenSach, NamXuatBan, MaNXB, MaTheLoai, SoLuongTong, SoLuongKhaDung) VALUES
('DS01', N'Fundamentals of Database Systems', 2016, 'NXB01', 'TL01', 3, 1),
('DS02', N'Mạng máy tính (Computer Networks)', 2021, 'NXB02', 'TL02', 2, 1),
('DS03', N'Giải thuật và Lập trình', 2019, 'NXB04', 'TL01', 2, 1),
('DS04', N'Mắt Biếc', 2018, 'NXB03', 'TL04', 2, 2),
('DS05', N'Nhập môn An toàn thông tin', 2023, 'NXB01', 'TL02', 2, 1),
('DS06', N'Kỹ năng quản lý thời gian', 2022, 'NXB03', 'TL05', 1, 1);

INSERT INTO VIET_SACH (MaDauSach, MaTacGia, VaiTro) VALUES
('DS01', 'TG01', N'Đồng tác giả'),
('DS01', 'TG02', N'Đồng tác giả'),
('DS02', 'TG04', N'Chủ biên'),
('DS03', 'TG05', N'Tác giả'),
('DS04', 'TG03', N'Tác giả'),
('DS05', 'TG04', N'Biên soạn');

INSERT INTO CUON_SACH (MaCuonSach, MaDauSach, ViTriLuuTru, TinhTrang) VALUES
('CS01_01', 'DS01', N'Kệ A1 - Ngăn 1', N'DangMuon'),
('CS01_02', 'DS01', N'Kệ A1 - Ngăn 1', N'DangMuon'),
('CS01_03', 'DS01', N'Kệ A1 - Ngăn 1', N'KhaDung'),
('CS02_01', 'DS02', N'Kệ A2 - Ngăn 2', N'DangMuon'),
('CS02_02', 'DS02', N'Kệ A2 - Ngăn 2', N'KhaDung'),
('CS03_01', 'DS03', N'Kệ A1 - Ngăn 3', N'DangMuon'),
('CS03_02', 'DS03', N'Kệ A1 - Ngăn 3', N'KhaDung'),
('CS04_01', 'DS04', N'Kệ B1 - Ngăn 1', N'KhaDung'),
('CS04_02', 'DS04', N'Kệ B1 - Ngăn 1', N'KhaDung'),
('CS05_01', 'DS05', N'Kệ A2 - Ngăn 4', N'DangMuon'),
('CS05_02', 'DS05', N'Kệ A2 - Ngăn 4', N'KhaDung'),
('CS06_01', 'DS06', N'Kệ C1 - Ngăn 1', N'KhaDung');

INSERT INTO PHIEU_MUON (MaPhieuMuon, MaDocGia, NgayMuon, HanTra, NguoiLap) VALUES
('PM01', 'DG01', '2026-10-01', '2026-10-15', N'Thủ thư Lan'),
('PM02', 'DG02', '2026-10-10', '2026-10-24', N'Thủ thư Lan'),
('PM03', 'DG03', '2026-10-25', '2026-11-08', N'Thủ thư Minh'),
('PM04', 'DG04', '2026-11-01', '2026-11-15', N'Thủ thư Minh'),
('PM05', 'DG05', '2026-11-18', '2026-12-02', N'Thủ thư Lan'),
('PM06', 'DG01', '2026-11-20', '2026-12-04', N'Thủ thư Lan');

INSERT INTO CHI_TIET_MUON (MaPhieuMuon, MaCuonSach, NgayTraThucTe, TrangThaiTra, TienPhat) VALUES
('PM01', 'CS01_03', '2026-10-12', N'DaTra', 0),
('PM01', 'CS04_01', '2026-10-12', N'DaTra', 0),
('PM02', 'CS02_02', '2026-10-29', N'DaTra', 25000),
('PM03', 'CS01_01', NULL, N'DangMuon', 0),
('PM03', 'CS03_01', NULL, N'DangMuon', 0),
('PM04', 'CS02_01', NULL, N'DangMuon', 0),
('PM05', 'CS01_02', NULL, N'DangMuon', 0),
('PM06', 'CS05_01', NULL, N'DangMuon', 0);
GO

CREATE TRIGGER trg_CapNhatKhiTraSach
ON CHI_TIET_MUON
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(TrangThaiTra)
    BEGIN

        UPDATE cs
        SET cs.TinhTrang = N'KhaDung'
        FROM CUON_SACH cs
        JOIN inserted i ON cs.MaCuonSach = i.MaCuonSach
        JOIN deleted d ON i.MaPhieuMuon = d.MaPhieuMuon AND i.MaCuonSach = d.MaCuonSach
        WHERE i.TrangThaiTra = N'DaTra' AND d.TrangThaiTra <> N'DaTra';

        UPDATE ds
        SET ds.SoLuongKhaDung = ds.SoLuongKhaDung + 1
        FROM DAU_SACH ds
        JOIN CUON_SACH cs ON ds.MaDauSach = cs.MaDauSach
        JOIN inserted i ON cs.MaCuonSach = i.MaCuonSach
        JOIN deleted d ON i.MaPhieuMuon = d.MaPhieuMuon AND i.MaCuonSach = d.MaCuonSach
        WHERE i.TrangThaiTra = N'DaTra' AND d.TrangThaiTra <> N'DaTra';

        UPDATE ctm
        SET ctm.TienPhat = CASE
            WHEN i.NgayTraThucTe > pm.HanTra
            THEN DATEDIFF(DAY, pm.HanTra, i.NgayTraThucTe) * 5000
            ELSE 0
        END
        FROM CHI_TIET_MUON ctm
        JOIN inserted i ON ctm.MaPhieuMuon = i.MaPhieuMuon AND ctm.MaCuonSach = i.MaCuonSach
        JOIN PHIEU_MUON pm ON ctm.MaPhieuMuon = pm.MaPhieuMuon
        WHERE i.TrangThaiTra = N'DaTra';
    END
END;
GO

CREATE VIEW vw_DanhSachQuaHan AS
SELECT
    dg.MaDocGia,
    dg.HoTen,
    dg.SoDienThoai,
    pm.MaPhieuMuon,
    cs.MaCuonSach,
    ds.TenSach,
    pm.NgayMuon,
    pm.HanTra,
    DATEDIFF(DAY, pm.HanTra, GETDATE()) AS SoNgayTreHan,
    DATEDIFF(DAY, pm.HanTra, GETDATE()) * 5000 AS TienPhatTamTinh
FROM DOC_GIA dg
JOIN PHIEU_MUON pm ON dg.MaDocGia = pm.MaDocGia
JOIN CHI_TIET_MUON ctm ON pm.MaPhieuMuon = ctm.MaPhieuMuon
JOIN CUON_SACH cs ON ctm.MaCuonSach = cs.MaCuonSach
JOIN DAU_SACH ds ON cs.MaDauSach = ds.MaDauSach
WHERE ctm.TrangThaiTra = N'DangMuon'
  AND pm.HanTra < GETDATE();
GO

SELECT * FROM vw_DanhSachQuaHan ORDER BY SoNgayTreHan DESC;
GO

SELECT
    dg.MaDocGia,
    dg.HoTen,
    dg.Email,
    COUNT(ctm.MaCuonSach) AS TongSoCuonDaMuon,
    SUM(ctm.TienPhat) AS TongTienPhat
FROM DOC_GIA dg
JOIN PHIEU_MUON pm ON dg.MaDocGia = pm.MaDocGia
JOIN CHI_TIET_MUON ctm ON pm.MaPhieuMuon = ctm.MaPhieuMuon
GROUP BY dg.MaDocGia, dg.HoTen, dg.Email
HAVING COUNT(ctm.MaCuonSach) >= 3
ORDER BY TongSoCuonDaMuon DESC;

SELECT
    tl.MaTheLoai,
    tl.TenTheLoai,
    COUNT(DISTINCT ds.MaDauSach) AS SoDauSach,
    COUNT(ctm.MaCuonSach) AS TongLuotMuon,
    ISNULL(SUM(ctm.TienPhat), 0) AS TongTienPhatThuDuoc
FROM THE_LOAI tl
LEFT JOIN DAU_SACH ds ON tl.MaTheLoai = ds.MaTheLoai
LEFT JOIN CUON_SACH cs ON ds.MaDauSach = cs.MaDauSach
LEFT JOIN CHI_TIET_MUON ctm ON cs.MaCuonSach = ctm.MaCuonSach
GROUP BY tl.MaTheLoai, tl.TenTheLoai
ORDER BY TongLuotMuon DESC;

SELECT
    ds.MaDauSach,
    ds.TenSach,
    nxb.TenNXB,
    ds.SoLuongTong
FROM DAU_SACH ds
JOIN NHA_XUAT_BAN nxb ON ds.MaNXB = nxb.MaNXB
WHERE ds.MaDauSach NOT IN (
    SELECT DISTINCT cs.MaDauSach
    FROM CUON_SACH cs
    JOIN CHI_TIET_MUON ctm ON cs.MaCuonSach = ctm.MaCuonSach
);

SELECT
    nxb.TenNXB,
    ds1.TenSach,
    ds1.SoLuongTong
FROM DAU_SACH ds1
JOIN NHA_XUAT_BAN nxb ON ds1.MaNXB = nxb.MaNXB
WHERE ds1.SoLuongTong = (
    SELECT MAX(ds2.SoLuongTong)
    FROM DAU_SACH ds2
    WHERE ds2.MaNXB = ds1.MaNXB
);

SELECT
    ds.MaDauSach,
    ds.TenSach,
    tl.TenTheLoai,
    STRING_AGG(tg.TenTacGia, ', ') AS DanhSachTacGia,
    ds.SoLuongKhaDung
FROM DAU_SACH ds
JOIN THE_LOAI tl ON ds.MaTheLoai = tl.MaTheLoai
JOIN VIET_SACH vs ON ds.MaDauSach = vs.MaDauSach
JOIN TAC_GIA tg ON vs.MaTacGia = tg.MaTacGia
GROUP BY ds.MaDauSach, ds.TenSach, tl.TenTheLoai, ds.SoLuongKhaDung;
GO

UPDATE DOC_GIA
SET HanThe = DATEADD(YEAR, 1, HanThe)
WHERE MaDocGia = 'DG01';

UPDATE CHI_TIET_MUON
SET NgayTraThucTe = GETDATE(),
    TrangThaiTra = N'DaTra'
WHERE MaPhieuMuon = 'PM03' AND MaCuonSach = 'CS01_01';

SELECT ctm.MaPhieuMuon, ctm.MaCuonSach, ctm.TrangThaiTra, ctm.TienPhat, cs.TinhTrang, ds.SoLuongKhaDung
FROM CHI_TIET_MUON ctm
JOIN CUON_SACH cs ON ctm.MaCuonSach = cs.MaCuonSach
JOIN DAU_SACH ds ON cs.MaDauSach = ds.MaDauSach
WHERE ctm.MaPhieuMuon = 'PM03' AND ctm.MaCuonSach = 'CS01_01';

UPDATE cs
SET cs.ViTriLuuTru = N'Kệ A2 - Tầng 2'
FROM CUON_SACH cs
JOIN DAU_SACH ds ON cs.MaDauSach = ds.MaDauSach
JOIN THE_LOAI tl ON ds.MaTheLoai = tl.MaTheLoai
WHERE tl.TenTheLoai = N'Công nghệ thông tin';

DELETE FROM CUON_SACH
WHERE TinhTrang = N'Hong'
  AND MaCuonSach NOT IN (SELECT DISTINCT MaCuonSach FROM CHI_TIET_MUON);

DELETE FROM CHI_TIET_MUON WHERE MaPhieuMuon = 'PM_TEST';
DELETE FROM PHIEU_MUON WHERE MaPhieuMuon = 'PM_TEST';
GO
