import type { TableSchema, TableRelationship, SlashCommand } from '../types';

export const TABLES_SCHEMA: TableSchema[] = [
  {
    name: 'b20item',
    fullName: 'dbo.b20item (Danh mục vật tư, hàng hóa)',
    rowCount: 401,
    description: 'Vật tư ngành thép, điện, nhựa, bao bì, hóa chất',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính' },
      { name: 'code', type: 'nvarchar(24)', description: 'Mã vật tư' },
      { name: 'name', type: 'nvarchar(192)', description: 'Tên vật tư' },
      { name: 'unit', type: 'nvarchar(8)', description: 'Đơn vị tính' },
      { name: 'itemtype', type: 'smallint', description: '1: Thép, 2: Điện, 3: Nhựa, 4: Bao bì, 5: Hóa chất' },
      { name: 'isactive', type: 'bit', description: '0: ngừng dùng; 1: đang dùng' }
    ]
  },
  {
    name: 'b20warehouse',
    fullName: 'dbo.b20warehouse (Danh mục kho)',
    rowCount: 10,
    description: 'Danh mục các kho vật tư, hàng hóa',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính' },
      { name: 'code', type: 'nvarchar(24)', description: 'Mã kho (K01 đến K10)' },
      { name: 'name', type: 'nvarchar(64)', description: 'Tên kho' },
      { name: 'isactive', type: 'bit', description: '0: ngừng dùng; 1: đang dùng' }
    ]
  },
  {
    name: 'b20customer',
    fullName: 'dbo.b20customer (Danh mục khách hàng, nhà cung cấp)',
    rowCount: 220,
    description: 'Đối tác kinh doanh gồm khách hàng và nhà cung cấp',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính' },
      { name: 'code', type: 'nvarchar(24)', description: 'Mã đối tượng' },
      { name: 'name', type: 'nvarchar(192)', description: 'Tên đối tượng' },
      { name: 'customertype', type: 'smallint', description: '1: Khách hàng; 2: Nhà cung cấp' },
      { name: 'iscustomer', type: 'bit', description: '1: là khách hàng' },
      { name: 'isactive', type: 'bit', description: '0: ngừng dùng; 1: đang dùng' }
    ]
  },
  {
    name: 'b30openinventory',
    fullName: 'dbo.b30openinventory (Tồn kho đầu kỳ)',
    rowCount: 25740,
    description: 'Số lượng và giá trị tồn đầu từng kỳ (tháng) theo kho và vật tư',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính (cùng branchcode, fiscalyear)' },
      { name: 'branchcode', type: 'nvarchar(3)', isPk: true, nullable: false, description: 'Mã đơn vị' },
      { name: 'fiscalyear', type: 'nvarchar(16)', isPk: true, nullable: false, description: 'Năm tài chính' },
      { name: 'period', type: 'int', description: 'Kỳ kế toán, ứng với tháng 1..12' },
      { name: 'warehouseid', type: 'int', isFk: true, fkRef: 'b20warehouse(id)', description: 'Kho' },
      { name: 'itemid', type: 'int', isFk: true, fkRef: 'b20item(id)', description: 'Vật tư' },
      { name: 'quantity', type: 'numeric(16,5)', description: 'Số lượng tồn đầu kỳ' },
      { name: 'amount', type: 'numeric(18,2)', description: 'Giá trị tồn đầu kỳ' }
    ]
  },
  {
    name: 'b30accdocpurchase',
    fullName: 'dbo.b30accdocpurchase (Chứng từ mua hàng (nhập kho))',
    rowCount: 2952,
    description: 'Thông tin chung của phiếu nhập mua',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính (cùng branchcode, docdate)' },
      { name: 'branchcode', type: 'nvarchar(3)', isPk: true, nullable: false, description: 'Mã đơn vị' },
      { name: 'docdate', type: 'date', isPk: true, nullable: false, description: 'Ngày chứng từ' },
      { name: 'stt', type: 'nvarchar(16)', description: 'Mã chứng từ, nối với bảng chi tiết' },
      { name: 'docno', type: 'nvarchar(20)', description: 'Số chứng từ' },
      { name: 'customerid', type: 'int', isFk: true, fkRef: 'b20customer(id)', description: 'Nhà cung cấp' },
      { name: 'warehouseid', type: 'int', isFk: true, fkRef: 'b20warehouse(id)', description: 'Kho phát sinh' },
      { name: 'description', type: 'nvarchar(256)', description: 'Diễn giải' },
      { name: 'totalamount', type: 'numeric(18,2)', description: 'Tổng tiền chứng từ' },
      { name: 'isactive', type: 'bit', description: '0: hủy; 1: có hiệu lực' }
    ]
  },
  {
    name: 'b30accdocpurchase1',
    fullName: 'dbo.b30accdocpurchase1 (Chi tiết chứng từ mua (dòng nhập))',
    rowCount: 16232,
    description: 'Từng mặt hàng trên phiếu nhập; đã có sẵn docdate, warehouseid, isactive',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính (cùng branchcode, docdate)' },
      { name: 'branchcode', type: 'nvarchar(3)', isPk: true, nullable: false, description: 'Mã đơn vị' },
      { name: 'docdate', type: 'date', isPk: true, nullable: false, description: 'Ngày chứng từ' },
      { name: 'stt', type: 'nvarchar(16)', description: 'Mã chứng từ cha' },
      { name: 'builtinorder', type: 'smallint', description: 'Số thứ tự dòng' },
      { name: 'itemid', type: 'int', isFk: true, fkRef: 'b20item(id)', description: 'Vật tư' },
      { name: 'warehouseid', type: 'int', isFk: true, fkRef: 'b20warehouse(id)', description: 'Kho phát sinh' },
      { name: 'customerid', type: 'int', isFk: true, fkRef: 'b20customer(id)', description: 'Đối tác' },
      { name: 'quantity', type: 'numeric(16,5)', description: 'Số lượng' },
      { name: 'unitcost', type: 'numeric(18,5)', description: 'Đơn giá' },
      { name: 'amount', type: 'numeric(18,2)', description: 'Thành tiền' },
      { name: 'isactive', type: 'bit', description: '0: chứng từ hủy; 1: có hiệu lực' }
    ]
  },
  {
    name: 'b30accdocsales',
    fullName: 'dbo.b30accdocsales (Chứng từ bán hàng (xuất kho))',
    rowCount: 4215,
    description: 'Thông tin chung của phiếu xuất bán',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính (cùng branchcode, docdate)' },
      { name: 'branchcode', type: 'nvarchar(3)', isPk: true, nullable: false, description: 'Mã đơn vị' },
      { name: 'docdate', type: 'date', isPk: true, nullable: false, description: 'Ngày chứng từ' },
      { name: 'stt', type: 'nvarchar(16)', description: 'Mã chứng từ, nối với bảng chi tiết' },
      { name: 'docno', type: 'nvarchar(20)', description: 'Số chứng từ' },
      { name: 'customerid', type: 'int', isFk: true, fkRef: 'b20customer(id)', description: 'Khách hàng' },
      { name: 'warehouseid', type: 'int', isFk: true, fkRef: 'b20warehouse(id)', description: 'Kho phát sinh' },
      { name: 'description', type: 'nvarchar(256)', description: 'Diễn giải' },
      { name: 'totalamount', type: 'numeric(18,2)', description: 'Tổng tiền chứng từ' },
      { name: 'isactive', type: 'bit', description: '0: hủy; 1: có hiệu lực' }
    ]
  },
  {
    name: 'b30accdocsales1',
    fullName: 'dbo.b30accdocsales1 (Chi tiết chứng từ bán (dòng xuất))',
    rowCount: 22954,
    description: 'Từng mặt hàng trên phiếu xuất; đã có sẵn docdate, warehouseid, isactive',
    columns: [
      { name: 'id', type: 'int', isPk: true, nullable: false, description: 'Khóa chính (cùng branchcode, docdate)' },
      { name: 'branchcode', type: 'nvarchar(3)', isPk: true, nullable: false, description: 'Mã đơn vị' },
      { name: 'docdate', type: 'date', isPk: true, nullable: false, description: 'Ngày chứng từ' },
      { name: 'stt', type: 'nvarchar(16)', description: 'Mã chứng từ cha' },
      { name: 'builtinorder', type: 'smallint', description: 'Số thứ tự dòng' },
      { name: 'itemid', type: 'int', isFk: true, fkRef: 'b20item(id)', description: 'Vật tư' },
      { name: 'warehouseid', type: 'int', isFk: true, fkRef: 'b20warehouse(id)', description: 'Kho phát sinh' },
      { name: 'customerid', type: 'int', isFk: true, fkRef: 'b20customer(id)', description: 'Đối tác' },
      { name: 'quantity', type: 'numeric(16,5)', description: 'Số lượng' },
      { name: 'unitcost', type: 'numeric(18,5)', description: 'Đơn giá' },
      { name: 'amount', type: 'numeric(18,2)', description: 'Thành tiền' },
      { name: 'unitprice', type: 'numeric(18,5)', description: 'Đơn giá bán' },
      { name: 'amount2', type: 'numeric(18,2)', description: 'Doanh thu' },
      { name: 'isactive', type: 'bit', description: '0: chứng từ hủy; 1: có hiệu lực' }
    ]
  }
];

export const RELATIONSHIPS: TableRelationship[] = [
  { fromTable: 'b30openinventory', fromColumn: 'warehouseid', toTable: 'b20warehouse', toColumn: 'id', description: 'Tồn đầu trỏ tới danh mục kho' },
  { fromTable: 'b30openinventory', fromColumn: 'itemid', toTable: 'b20item', toColumn: 'id', description: 'Tồn đầu trỏ tới danh mục vật tư' },
  { fromTable: 'b30accdocpurchase', fromColumn: 'customerid', toTable: 'b20customer', toColumn: 'id', description: 'Chứng từ mua trỏ tới nhà cung cấp' },
  { fromTable: 'b30accdocpurchase', fromColumn: 'warehouseid', toTable: 'b20warehouse', toColumn: 'id', description: 'Chứng từ mua trỏ tới kho' },
  { fromTable: 'b30accdocsales', fromColumn: 'customerid', toTable: 'b20customer', toColumn: 'id', description: 'Chứng từ bán trỏ tới khách hàng' },
  { fromTable: 'b30accdocsales', fromColumn: 'warehouseid', toTable: 'b20warehouse', toColumn: 'id', description: 'Chứng từ bán trỏ tới kho' },
  { fromTable: 'b30accdocpurchase1', fromColumn: 'itemid', toTable: 'b20item', toColumn: 'id', description: 'Dòng nhập trỏ tới vật tư' },
  { fromTable: 'b30accdocsales1', fromColumn: 'itemid', toTable: 'b20item', toColumn: 'id', description: 'Dòng xuất trỏ tới vật tư' },
  { fromTable: 'b30accdocpurchase1', fromColumn: 'stt', toTable: 'b30accdocpurchase', toColumn: 'stt', description: 'Dòng nhập gắn với chứng từ cha' },
  { fromTable: 'b30accdocsales1', fromColumn: 'stt', toTable: 'b30accdocsales', toColumn: 'stt', description: 'Dòng xuất gắn với chứng từ cha' }
];

export const SLASH_COMMANDS: SlashCommand[] = [
  {
    command: '/query',
    label: '/query',
    description: 'Luồng 1: Viết & chạy câu truy vấn SQL mới từ mô tả tiếng Việt',
    shortcut: 'Ctrl+Q',
    iconType: 'query',
    flows: ['generate'],
    example: '/query Top 5 khách hàng mua nhiều hàng nhất năm 2025'
  },
  {
    command: '/tonkho',
    label: '/tonkho',
    description: 'Luồng 1: Sinh bảng cân đối Nhập - Xuất - Tồn chuẩn BRAVO ngay từ đầu',
    shortcut: 'Ctrl+T',
    iconType: 'tonkho',
    flows: ['generate'],
    example: '/tonkho tháng 1/2025 cho Kho tổng Hà Nội (K01)'
  },
  {
    command: '/optimize',
    label: '/optimize',
    description: 'Luồng 2: Nhận code SQL thô của coder (dán trực tiếp hoặc file .sql) để tối ưu',
    shortcut: 'Ctrl+O',
    iconType: 'optimize',
    flows: ['optimize'],
    example: '/optimize SELECT o.itemid, (SELECT name FROM b20item WHERE id = o.itemid) AS name FROM b30openinventory o'
  },
  {
    command: '/debug',
    label: '/debug',
    description: 'Luồng 2: Chẩn đoán lỗi trong code SQL thô (vi phạm FK, CHECK, NULL, Truncate...)',
    shortcut: 'Ctrl+D',
    iconType: 'debug',
    flows: ['optimize'],
    example: '/debug Lỗi Foreign Key khi thêm dòng chi tiết có itemid chưa có trong b20item'
  },
  {
    command: '/diff',
    label: '/diff',
    description: 'Luồng 2: So sánh khác biệt giữa code thô ban đầu và bản tối ưu BRAVO',
    iconType: 'diff',
    flows: ['optimize'],
    example: '/diff query ban đầu vs query đã tối ưu'
  },
  {
    command: '/explain',
    label: '/explain',
    description: 'Giải thích logic query, CHECK constraint, hoặc execution plan',
    shortcut: 'Ctrl+E',
    iconType: 'explain',
    flows: ['generate', 'optimize'],
    example: '/explain Ý nghĩa itemtype của b20item và customertype của b20customer'
  },
  {
    command: '/schema',
    label: '/schema',
    description: 'Tra cứu cấu trúc bảng, kiểu dữ liệu, ràng buộc khoá chính/khoá ngoại',
    iconType: 'schema',
    flows: ['generate', 'optimize'],
    example: '/schema Cấu trúc bảng b30accdocsales, b30accdocsales1 và b30openinventory'
  },
  {
    command: '/convert',
    label: '/convert',
    description: 'Chuyển đổi T-SQL ↔ PostgreSQL (giữ nguyên logic, chỉ đổi cú pháp)',
    iconType: 'convert',
    flows: ['generate', 'optimize'],
    example: '/convert SELECT TOP 10 code, name FROM dbo.b20item WHERE ISNULL(unit, \'\') <> \'\''
  },
  {
    command: '/learn',
    label: '/learn',
    description: 'Nạp tri thức mới cho hệ thống (gõ quy tắc, kèm file .sql mẫu)',
    iconType: 'learn',
    flows: ['generate', 'optimize'],
    example: '/learn Bảng b20item luôn lọc isactive = 1 để loại vật tư ngừng sử dụng'
  }
];

export const SAMPLE_PROMPTS = [
  'Tính tồn kho cuối kỳ T1/2025 cho Kho tổng Hà Nội K01 (Tồn đầu + Nhập - Xuất)',
  '/query Top 5 khách hàng có doanh thu xuất kho lớn nhất năm 2025',
  `/optimize SELECT o.itemid, (SELECT name FROM b20item WHERE id = o.itemid) AS Ten_vt, o.quantity AS Ton_Dau, ISNULL(nhap.SL, 0) AS Nhap
FROM b30openinventory o
LEFT JOIN (SELECT d.itemid, SUM(d.quantity) AS SL FROM b30accdocpurchase1 d WHERE d.warehouseid = 1 GROUP BY d.itemid) nhap ON o.itemid = nhap.itemid
WHERE o.fiscalyear = 2025 AND o.period = 1 AND o.warehouseid = 1`,
  '/explain Ý nghĩa các giá trị itemtype (1: Thép, 2: Điện, 3: Nhựa, 4: Bao bì, 5: Hóa chất)',
  '/schema Cấu trúc bảng b30accdocsales1 và các quan hệ Foreign Key'
];

export const BRAVO_ERP_SAMPLE_PROMPTS = [
  'Thống kê Top 5 khách hàng có doanh thu bán hàng cao nhất năm 2026',
  'Báo cáo công nợ phải thu khách hàng còn nợ chưa thu (OpenPaidAmount > 0)',
  'Xem báo cáo tồn kho hiện tại số lượng và giá trị tồn theo từng kho và mã vật tư',
  'Tổng hợp bảng lương tháng 10/2026 theo phòng ban (ngày công, tăng ca, lương Net)',
  'Thống kê phiếu đề nghị cấp phát văn phòng phẩm theo phòng ban và chi tiết mặt hàng',
  `/optimize SELECT s.DocNo, (SELECT Name FROM dbo.b20customer WHERE Id = s.CustomerId) AS Ten_KH, s.TotalAmount
FROM dbo.b30accdocsales s WHERE YEAR(s.DocDate) = 2026 ORDER BY s.TotalAmount DESC`
];
