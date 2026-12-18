# BRAVO SQL Studio

Trợ lý AI hỗ trợ viết, tối ưu và chuyển đổi mã T-SQL (và PostgreSQL) theo quy tắc nghiệp vụ của ERP BRAVO. Ứng dụng truy hồi lược đồ bằng ChromaDB và FAISS, sinh SQL bằng mô hình AI, kiểm tra an toàn rồi chạy thử trên cơ sở dữ liệu mẫu 81 bảng.

## Công nghệ sử dụng

- **Giao diện**: React 19, TypeScript, Tailwind CSS v4, Vite, KaTeX, Lucide Icons
- **Máy chủ**: Node.js, Express 5, xác thực JWT (cookie HttpOnly), cổng gọi mô hình AI (Claude, Gemini, OpenAI, Ollama hoặc chế độ offline)
- **Dịch vụ Python**: FastAPI, ChromaDB, FAISS (truy hồi lược đồ) và so sánh hiệu năng trên SQL Server
- **Cơ sở dữ liệu**: 81 bảng theo mô hình BRAVO ERP, dữ liệu tổng hợp (file còn chứa thêm 6 bảng kho cũ, giao diện không hiển thị). Chạy bằng file SQLite `database/Bravo10R2_Demo.db` (mặc định, không cần cài gì) hoặc trên SQL Server với CSDL `Bravo10R2_Demo_SQL`
- **Kiểm tra mã nguồn**: Oxlint, TypeScript Compiler (`tsc`)

## Yêu cầu

| Thành phần | Phiên bản | Ghi chú |
|---|---|---|
| Node.js | 22.13 trở lên | Cho giao diện và máy chủ; máy chủ dùng `node:sqlite` có sẵn trong Node |
| Python | 3.10 trở lên | Cho dịch vụ RAG; máy chủ tự bật dịch vụ này khi khởi động |
| SQL Server | Tùy chọn | Chỉ cần khi chạy trên SQL Server thay cho file SQLite; cần thêm `sqlcmd` |
| Khóa API AI | Tùy chọn | Không có khóa vẫn dùng thử được ở chế độ **Offline Mock** |

Đã kiểm tra trên Windows 11 với Node.js 24 và Python 3.14. Các bước dưới đây áp dụng như nhau cho macOS và Linux (chưa kiểm tra hai hệ điều hành này); trên hai hệ điều hành đó gói `pyodbc` cần thêm thư viện hệ thống `unixodbc`.

## Cài đặt và chạy

### Tải mã nguồn

```bash
git clone https://github.com/thuanzed1/Bravo_SQL_Studio.git
cd Bravo_SQL_Studio
```

Hoặc bấm **Code → Download ZIP** trên trang GitHub, giải nén rồi mở thư mục vừa giải nén.

### Cách 1: Windows, một lần bấm

Bấm đúp `Start-App.bat`. Lần đầu, tệp này tự tạo `.env` từ `.env.example`, chạy `npm install`, cài thư viện Python trong `rag_service/requirements.txt`, rồi khởi động ứng dụng và mở trình duyệt tại http://localhost:5173.

### Cách 2: từng bước (mọi hệ điều hành)

Mở terminal trong thư mục dự án (thư mục chứa `package.json`).

**Bước 1.** Cài thư viện Node.js:

```bash
npm install
```

**Bước 2.** Tạo tệp cấu hình (mặc định dùng CSDL SQLite có sẵn, không cần SQL Server):

```powershell
copy .env.example .env
```

macOS và Linux: `cp .env.example .env`

**Bước 3.** Cài thư viện Python cho dịch vụ RAG:

```powershell
py -3 -m pip install -r rag_service/requirements.txt
```

macOS và Linux: `python3 -m pip install -r rag_service/requirements.txt`. Nếu dùng môi trường ảo, đặt `PYTHON_EXECUTABLE` trong `.env` trỏ tới python của môi trường đó.

**Bước 4.** Chạy ứng dụng:

```bash
npm run dev
```

Lệnh này khởi động máy chủ API (cổng 5000), giao diện Vite (cổng 5173) và tự bật dịch vụ Python RAG (cổng 5001). Trình duyệt mở tại http://localhost:5173. Lần chạy đầu cần tải thư viện nên mất khoảng 6 phút (đo trên Windows 11, đường truyền thường); các lần sau ứng dụng sẵn sàng sau khoảng 15 giây. Muốn dừng, nhấn `Ctrl + C` trong terminal.

**Bước 5.** Đăng nhập bằng tài khoản quản trị `admin`, mật khẩu `Admin@123`. Tài khoản này được tạo ở lần chạy đầu; muốn đổi, đặt `ADMIN_INIT_USERNAME` và `ADMIN_INIT_PASSWORD` trong `.env` trước lần chạy đầu.

**Bước 6.** Chọn mô hình AI trong Cài đặt (biểu tượng bánh răng, góc dưới bên trái). Mặc định là Gemini nên cần khóa:

- Không có khóa: chọn **Offline Mock** để dùng thử.
- Có khóa: chọn nhà cung cấp (Gemini có bậc miễn phí tại Google AI Studio), dán khóa rồi bấm "Lưu khóa vào máy chủ". Khóa chỉ nằm ở máy chủ (`server/.ai_keys.json`, đã loại khỏi git), trình duyệt không đọc lại được. Có thể đặt khóa trong `.env` thay cho cách này.
- Ollama chạy tại máy: không cần khóa.

Cổng máy chủ đổi được bằng biến môi trường `BACKEND_PORT` đặt trong terminal trước khi chạy `npm run dev`.

## Chạy trên SQL Server (tùy chọn)

Mặc định ứng dụng dùng file SQLite nên không cần phần này. Để chạy T-SQL thật và dùng màn hình **So sánh hiệu năng** (biểu tượng đồng hồ ở thanh bên trái):

1. Cài SQL Server (Express hoặc Developer) và `sqlcmd`, đưa `sqlcmd` vào `PATH`.
2. Dựng CSDL `Bravo10R2_Demo_SQL` theo [database/README.md](database/README.md).
3. Trong `.env` đặt `SQL_DATABASE=Bravo10R2_Demo_SQL`. Dùng SQL Server Authentication thì thêm `SQL_AUTH_MODE=sql`, `SQL_USER`, `SQL_PASSWORD`. Sau đó chạy lại `npm run dev`.
4. Màn hình So sánh hiệu năng cần thêm ODBC Driver 17 hoặc 18 for SQL Server.

## Lệnh thường dùng

| Lệnh | Tác dụng |
|---|---|
| `npm run dev` | Chạy máy chủ và giao diện |
| `npm run build` | Kiểm tra kiểu (`tsc`) và build giao diện vào `dist/` |
| `npm run lint` | Kiểm tra mã nguồn bằng Oxlint |
| `npm run hash-password -- "<mật khẩu>"` | Sinh bcrypt hash để thêm người dùng vào bảng `app_users` |

## Cấu trúc thư mục

```text
├── Start-App.bat          Chạy một lần bấm trên Windows
├── package.json           Khai báo gói và các lệnh npm
├── vite.config.ts         Cấu hình Vite, proxy /api tới máy chủ (cổng 5000)
├── .env.example           Mẫu cấu hình, sao chép thành .env
├── database/              CSDL mẫu
│   ├── Bravo10R2_Demo.db            File SQLite 81 bảng (mặc định)
│   ├── Bravo10R2_Demo_SQL.sql       Script dựng CSDL SQL Server
│   ├── Bravo10R2_Demo.sql           Script nguồn 81 bảng, đủ cột
│   ├── Quan_Ly_Kho_Hang.sql         Script CSDL 6 bảng kho cũ (nguồn đối chiếu)
│   ├── Demo_SmartPatch_ThuTuc.sql   Tệp mẫu cho chức năng chèn mã SQL vào tệp
│   ├── 001_create_app_users.sql     Tạo thủ công bảng người dùng (máy chủ tự tạo khi chạy)
│   └── README.md                    Cách dựng CSDL
├── docs/
│   └── huong-dan-su-dung.md         Hướng dẫn sử dụng chi tiết
├── public/                Tài nguyên tĩnh (favicon)
├── rag_service/           Dịch vụ Python (FastAPI) cho truy hồi lược đồ và so sánh hiệu năng
│   ├── server.py                    Điểm vào của dịch vụ (cổng 5001)
│   ├── vector_store.py, vectorizer.py   Chỉ mục ChromaDB và FAISS, vector 384 chiều song ngữ Việt-ERP
│   ├── sqlite_loader.py             Nạp lược đồ từ file SQLite
│   ├── benchmark_rag.py             Đo chất lượng truy hồi (nút Benchmark của quản trị viên)
│   ├── perf_compare.py              So sánh hiệu năng hai câu lệnh trên SQL Server
│   └── requirements.txt             Thư viện Python
├── server/                Máy chủ Node.js + Express
│   ├── index.js                     Điểm vào: khởi tạo REST API và định tuyến
│   ├── authService.js, authStore.js Đăng nhập JWT, phân quyền, bảng app_users
│   ├── aiGateway.js                 Cổng gọi mô hình AI, khóa API chỉ nằm ở máy chủ
│   ├── sqlEngine.js, sqliteEngine.js  Thực thi T-SQL trên SQL Server (sqlcmd) hoặc file SQLite
│   ├── schemaService.js             Lấy cấu trúc bảng và quan hệ
│   ├── queryGuard.js, sqlCheck.js   Chặn lệnh nguy hiểm, kiểm tra câu lệnh mà không thực thi
│   ├── ragBridge.js                 Khởi động và gọi dịch vụ Python RAG
│   └── hashPassword.js              Sinh bcrypt hash
└── src/                   Giao diện React
    ├── components/        Thành phần giao diện (CommandBar, ConversationArea, SqlBlock, Sidebar...)
    ├── data/              Kho quy tắc BRAVO (knowledgeBase.ts), lược đồ mẫu, tài liệu quy tắc (sqlStyleGuide.ts)
    ├── services/          Gọi AI, gọi máy chủ, định dạng SQL, chèn mã vào tệp
    ├── utils/             Hàm tiện ích (tách SQL, tô màu cú pháp)
    ├── App.tsx            Thành phần chính
    ├── main.tsx           Điểm khởi tạo ứng dụng React
    ├── index.css          Giao diện và Tailwind CSS
    ├── types.ts           Kiểu dữ liệu dùng chung
    └── usePersistentState.ts  Lưu trạng thái vào localStorage
```

## Tài liệu

- [Hướng dẫn sử dụng](docs/huong-dan-su-dung.md)
- [Cơ sở dữ liệu mẫu và cách dựng SQL Server](database/README.md)

## Xử lý sự cố nhanh

| Biểu hiện | Cách xử lý |
|---|---|
| `bad option: --env-file-if-exists` hoặc `No such built-in module: node:sqlite` | Node.js quá cũ, cài Node.js 22.13 trở lên |
| Console báo `ModuleNotFoundError` hoặc "Không tìm thấy Python 3" | Làm lại Bước 3; dùng môi trường ảo thì đặt `PYTHON_EXECUTABLE` trong `.env` |
| Đăng nhập báo "Nguồn ... không được phép" hoặc không gọi được API | Cổng 5173 đang bị chương trình khác dùng nên Vite nhảy sang cổng khác; tắt chương trình đó rồi chạy lại |
| `EADDRINUSE` ở cổng 5000 (hay gặp trên macOS vì AirPlay Receiver chiếm cổng này) | Đổi cổng: PowerShell `$env:BACKEND_PORT=5050; npm run dev`; macOS và Linux `BACKEND_PORT=5050 npm run dev` |
| AI báo thiếu khóa | Chọn **Offline Mock** hoặc nhập khóa ở Cài đặt (Bước 6) |
| Lần chạy đầu Git báo `Bravo10R2_Demo.db` đã thay đổi | Bình thường: máy chủ thêm bảng `app_users` (tài khoản đăng nhập) vào file này |
