-- ============================================================================
-- BRAVO SQL Studio - Bảng người dùng & phân quyền (app_users)
-- Áp dụng cho CSDL SQL Server: Bravo10R2_Demo_SQL (bảng dbo.app_users)
-- Lưu ý: Mật khẩu lưu dạng bcrypt hash ($2b$10$...), KHÔNG lưu plaintext.
-- Backend cũng tự chạy migration & seed tài khoản admin ban đầu khi khởi động.
-- ============================================================================

IF OBJECT_ID('dbo.app_users', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.app_users (
        id            INT IDENTITY(1,1) PRIMARY KEY,
        username      NVARCHAR(100) NOT NULL,
        password_hash NVARCHAR(255) NOT NULL,
        role          NVARCHAR(20)  NOT NULL CONSTRAINT DF_app_users_role DEFAULT N'user',
        status        NVARCHAR(20)  NOT NULL CONSTRAINT DF_app_users_status DEFAULT N'active',
        created_at    DATETIME2     NOT NULL CONSTRAINT DF_app_users_created_at DEFAULT SYSDATETIME(),
        CONSTRAINT UQ_app_users_username UNIQUE (username),
        CONSTRAINT CK_app_users_role CHECK (role IN (N'admin', N'user')),
        CONSTRAINT CK_app_users_status CHECK (status IN (N'active', N'locked'))
    );
END
GO

-- Ví dụ thêm người dùng mới trực tiếp bằng SQL (chạy sau khi sinh bcrypt hash):
-- Sinh hash bằng lệnh trong thư mục dự án:
--   npm run hash-password -- "MatKhauMoi@2026"
--
-- INSERT INTO dbo.app_users (username, password_hash, role, status)
-- VALUES (
--     N'ketoan01',
--     N'$2b$10$THAY_CHUOI_BCRYPT_HASH_TAI_DAY',
--     N'user',      -- 'admin' hoặc 'user'
--     N'active'     -- 'active' hoặc 'locked'
-- );
GO
