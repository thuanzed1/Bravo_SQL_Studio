# Thư mục Cơ sở dữ liệu

Cơ sở dữ liệu mẫu của sản phẩm gồm **81 bảng theo mô hình dữ liệu ERP BRAVO (Bravo10R2)**. Toàn bộ dữ liệu là **dữ liệu tổng hợp**, không chứa dữ liệu nội bộ. Hai dạng lưu trữ có cùng 81 bảng. File SQLite chứa dữ liệu đầy đủ (mục 1); bản SQL Server được rút gọn cột cho demo và chỉ có số dòng đầy đủ sau bước đồng bộ dữ liệu kho (mục 2):

| Dạng | Tên | Dùng để | Cách dùng |
|---|---|---|---|
| File SQLite | `Bravo10R2_Demo.db` | Demo nhanh, không cần cài SQL Server; nạp vào ChromaDB/FAISS | Backend (`server/sqliteEngine.js`) đọc trực tiếp, chuyển T-SQL sang SQLite |
| SQL Server | `Bravo10R2_Demo_SQL` | Chạy T-SQL thật, đo kế hoạch thực thi, logical reads, CPU | Tạo theo mục 2 |

> Tên CSDL SQL Server là `Bravo10R2_Demo_SQL` (không phải `Bravo10R2_Demo`) vì backend chọn engine theo tên: trùng tên file `.db` trong thư mục này thì chạy bằng SQLite.

## 1. Phần mua, bán và kho

Báo cáo kho và bán hàng dùng các bảng BRAVO sẵn có:

| Nội dung | Bảng | Số dòng |
|---|---|---|
| Đối tượng (khách hàng, nhà cung cấp) | `b20customer` | 220 |
| Vật tư | `b20item` | 401 |
| Kho | `b20warehouse` | 10 |
| Đầu phiếu mua / bán | `b30accdocpurchase` / `b30accdocsales` | 2.952 / 4.215 |
| Chi tiết mua / bán | `b30accdocpurchase1` / `b30accdocsales1` | 16.232 / 22.954 |
| Tồn đầu theo năm, kỳ (cột `period` được bổ sung) | `b30openinventory` | 25.740 |
| Sổ kho / tồn hiện tại | `b30stockledger` / `b30currentinventory` | 39.186 / 1.179 |

- Đầu phiếu nối với chi tiết bằng cột `stt` (không khai báo khóa ngoại). Chứng từ còn hiệu lực có `isactive = 1`; doanh thu là `amount2` ở bảng chi tiết bán.
- Vài chứng từ demo có sẵn có tổng tiền ở đầu phiếu không khớp tổng dòng chi tiết, nên báo cáo tính trên bảng chi tiết.
- Sáu bảng phân hệ kho cũ (`DMVT`, `DMKho`, `DMDT`, `Ton_Dau`, `CT`, `CTCT`) vẫn còn trong hai cơ sở dữ liệu làm nguồn nạp và đối chiếu, nhưng sản phẩm không hiển thị và không truy hồi tới chúng.

## 2. Dựng `Bravo10R2_Demo_SQL` (SQL Server)

Cần SQL Server cục bộ (Express, Developer hoặc Enterprise) và `sqlcmd` (hoặc SSMS). Script tự tạo CSDL `Bravo10R2_Demo_SQL` nếu chưa có. Chạy trong thư mục gốc của dự án:

```powershell
sqlcmd -S localhost -E -C -f 65001 -i database\Bravo10R2_Demo_SQL.sql
```

- Dùng SQL Server Authentication thì thay `-E` bằng `-U <tên đăng nhập> -P <mật khẩu>`. Cũng có thể mở file này trong SSMS rồi chạy toàn bộ. Cuối file có số dòng từng bảng kho và 7 câu kiểm tra (kỳ vọng = 0).
- Script tạo đủ 87 bảng cùng khóa chính, khóa ngoại và chỉ mục: 81 bảng BRAVO (bản rút gọn cột) kèm dữ liệu mẫu ban đầu, 6 bảng kho cũ kèm toàn bộ dữ liệu.
- Các bảng mua, bán và kho của BRAVO (`b30accdocsales1`, `b30stockledger`...) chỉ có số dòng như ở mục 1 sau bước đồng bộ dữ liệu từ sáu bảng kho. Script đồng bộ thuộc bộ công cụ đánh giá thực nghiệm của đề tài, không nằm trong kho mã này; muốn có đủ dữ liệu ngay, dùng file SQLite ở mục 3.
- Script `Bravo10R2_Demo_SQL.sql` khác file nguồn `Bravo10R2_Demo.sql`: cột chữ đổi `VARCHAR`/`CHAR`/`TEXT` thành `NVARCHAR`/`NCHAR`/`NVARCHAR(MAX)` để giữ dấu tiếng Việt; thêm `DEFAULT` theo file SQLite; mở rộng cột hẹp hơn dữ liệu (`b20tax.code`); `b20unit.id` là `IDENTITY`; khóa ngoại được thêm sau khi nạp dữ liệu (3 khóa ngoại có giá trị `0` = "không có" nên tạo `WITH NOCHECK`).
- **Bản rút gọn cho demo (mặc định):** giữ đủ 87 bảng và toàn bộ dữ liệu, nhưng 81 bảng BRAVO chỉ còn 1.720/3.730 cột (bảng lớn còn 20-30 cột, tối đa 28). Giữ khóa chính, khóa ngoại, mọi cột có dữ liệu mẫu, cột mà bước đồng bộ kho ghi, cột nối đầu phiếu - chi tiết của backend và cột mà SQL mẫu dùng; bỏ bản dịch đa ngôn ngữ, blob, chuỗi cấu hình `NVARCHAR(MAX)`, cột nội bộ và cột đánh số lặp. Thêm khóa chính cho `b30generalledger`, `b30stockledger` (trước là heap), cột `period` cho `b30openinventory` và 119 chỉ mục (nối `stt`, khóa ngoại, lọc theo ngày, tra theo mã). `b00fieldlist` bỏ 126 quan hệ trỏ tới cột đã lược. Bản đủ cột (3.730 cột) là file nguồn `Bravo10R2_Demo.sql`.

## 3. `Bravo10R2_Demo.db` (SQLite)

- 81 bảng, 3.731 cột, 68 khóa ngoại vật lý, thêm quan hệ từ điển `b00fieldlist`; mô tả từng bảng nằm trong `b00filelist` (81 dòng) để truy hồi lược đồ.
- Ngày lưu dạng chuỗi ISO `YYYY-MM-DD`. Bộ chuyển đổi tự đổi hằng ngày `'YYYYMMDD'` của T-SQL thành `'YYYY-MM-DD'` khi so sánh.
- Câu lệnh người dùng chạy không ghi vào file: các bảng tạm `#X` được tạo dạng `TEMP`. Ngoại lệ duy nhất: lần chạy đầu, backend thêm bảng `app_users` (tài khoản đăng nhập) vào file này.
- File được sinh từ CSDL SQL Server bằng script đồng bộ của bộ công cụ đánh giá thực nghiệm, không nằm trong kho mã này.

## 4. `Quan_Ly_Kho_Hang.sql`

Script gốc của cơ sở dữ liệu 6 bảng kho. Không còn dùng làm cơ sở dữ liệu chạy của sản phẩm; giữ làm nguồn đối chiếu.
