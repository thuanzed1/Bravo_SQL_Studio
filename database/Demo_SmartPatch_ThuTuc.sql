-- File thu tuc gia lap phuc vu demo Smart Patch (BRAVO SQL Agent)
-- Gom 3 thu tuc co ten + 1 cau SELECT roi o cuoi file (de test ca khop ten lan Jaccard >= 0.65)
-- Tat ca ten bang/cot bam sat schema Bravo10R2_Demo_SQL

-- 1. Thu tuc dung de demo toi uu & Smart Patch (co y viet chua toi uu: subquery trong SELECT)
CREATE OR ALTER PROCEDURE dbo.sp_Demo_BaoCaoTonKho
    @Nam INT = 2026,
    @Ky INT = 1,
    @Ma_Kho NVARCHAR(24) = N'K01'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @warehouseid INT = (
        SELECT id FROM dbo.b20warehouse WHERE code = @Ma_Kho
    );
    DECLARE @Tu_Ngay DATE = DATEFROMPARTS(@Nam, @Ky, 1);
    DECLARE @Den_Ngay_Sau DATE = DATEADD(MONTH, 1, @Tu_Ngay);

    SELECT v.code AS Ma_Vt, v.name AS Ten_vt, v.unit AS Dvt,
        (
            SELECT ISNULL(SUM(o.quantity), 0)
            FROM dbo.b30openinventory o
            WHERE o.itemid = v.id AND o.warehouseid = @warehouseid
                AND o.fiscalyear = CAST(@Nam AS NVARCHAR(16)) AND o.period = @Ky
                AND o.isactive = 1
        ) AS SL_Dau,
        (
            SELECT ISNULL(SUM(p.quantity), 0)
            FROM dbo.b30accdocpurchase1 p
            WHERE p.itemid = v.id AND p.warehouseid = @warehouseid
                AND p.docdate >= @Tu_Ngay AND p.docdate < @Den_Ngay_Sau
                AND p.isactive = 1
        ) AS SL_Nhap,
        (
            SELECT ISNULL(SUM(s.quantity), 0)
            FROM dbo.b30accdocsales1 s
            WHERE s.itemid = v.id AND s.warehouseid = @warehouseid
                AND s.docdate >= @Tu_Ngay AND s.docdate < @Den_Ngay_Sau
                AND s.isactive = 1
        ) AS SL_Xuat
    FROM dbo.b20item v
    WHERE v.isactive = 1
    ORDER BY v.code;
END
GO

-- 2. Thu tuc doanh thu ban hang (de nguyen khi demo de chung minh khong bi sua nham)
CREATE OR ALTER PROCEDURE dbo.sp_Demo_DoanhThuKhachHang
    @Tu_Ngay DATE = '2026-01-01',
    @Den_Ngay_Sau DATE = '2026-02-01'
AS
BEGIN
    SET NOCOUNT ON;

    SELECT c.code AS Ma_Kh, MAX(c.name) AS Ten_Kh,
        SUM(s.quantity) AS Tong_SL,
        SUM(s.amount2) AS Doanh_Thu
    FROM dbo.b30accdocsales1 s
        LEFT JOIN dbo.b20customer c ON s.customerid = c.id
    WHERE s.isactive = 1
        AND s.docdate >= @Tu_Ngay AND s.docdate < @Den_Ngay_Sau
    GROUP BY c.code
    ORDER BY Doanh_Thu DESC;
END
GO

-- 3. Thu tuc cong no phai thu (de nguyen khi demo de chung minh khong bi sua nham)
CREATE OR ALTER PROCEDURE dbo.sp_Demo_CongNoPhaiThu
AS
BEGIN
    SET NOCOUNT ON;

    SELECT c.code AS Ma_Kh, MAX(c.name) AS Ten_Kh,
        SUM(d.dueamount) AS Phai_Thu,
        SUM(d.paidamount) AS Da_Thu,
        SUM(d.openpaidamount) AS Con_No
    FROM dbo.b30duedocsales d
        LEFT JOIN dbo.b20customer c ON d.customerid = c.id
    WHERE d.isactive = 1 AND d.openpaidamount > 0
    GROUP BY c.code
    ORDER BY Con_No DESC;
END
GO

-- 4. Cau lenh SELECT roi (khong co ten thu tuc) de demo nhanh so khop Jaccard
SELECT v.code AS Ma_Vt, v.name AS Ten_vt, v.unit AS Dvt,
    SUM(s.quantity) AS Tong_SL_Ban, SUM(s.amount2) AS Doanh_Thu
FROM dbo.b30accdocsales1 s
    LEFT JOIN dbo.b20item v ON s.itemid = v.id
WHERE s.isactive = 1
    AND s.docdate >= '2026-01-01' AND s.docdate < '2026-02-01'
GROUP BY v.code, v.name, v.unit
ORDER BY Doanh_Thu DESC;
GO
