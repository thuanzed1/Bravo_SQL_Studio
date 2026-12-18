-- =============================================================================
-- BRAVO10R2_DEMO - Cloned Presentation ERP Database (81 Tables)
-- Source Schema Architecture: Bravo10R2 (81 core tables across 6 ERP modules)
-- Data: 100% Synthetic Vietnamese Enterprise Demo Data (No Internal Data)
-- =============================================================================

-- [Hệ thống] b00branch: Danh mục Đơn vị cơ sở / Chi nhánh hạch toán (A01, A02...)
CREATE TABLE dbo.b00branch (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    branchname VARCHAR(128) NOT NULL,
    branchname_english VARCHAR(128),
    branchname_french VARCHAR(128),
    branchname_japanese VARCHAR(128),
    branchname_chinese VARCHAR(128),
    branchname_korean VARCHAR(128),
    branchname_custom VARCHAR(128),
    addr VARCHAR(128) NOT NULL,
    addr_english VARCHAR(128) NOT NULL,
    addr_french VARCHAR(128) NOT NULL,
    addr_japanese VARCHAR(128) NOT NULL,
    addr_chinese VARCHAR(128) NOT NULL,
    addr_korean VARCHAR(128) NOT NULL,
    addr_custom VARCHAR(128) NOT NULL,
    upperline VARCHAR(64),
    upperline_english VARCHAR(64),
    upperline_french VARCHAR(64),
    upperline_japanese VARCHAR(64),
    upperline_chinese VARCHAR(64),
    upperline_korean VARCHAR(64),
    upperline_custom VARCHAR(64),
    title VARCHAR(128),
    taxcode VARCHAR(18) NOT NULL,
    tel VARCHAR(48) NOT NULL,
    fax VARCHAR(48) NOT NULL,
    email VARCHAR(48) NOT NULL,
    website VARCHAR(48) NOT NULL,
    bankacc VARCHAR(64) NOT NULL,
    bankname VARCHAR(64) NOT NULL,
    insuranceno VARCHAR(64) NOT NULL,
    ws_id VARCHAR(3) NOT NULL,
    segmentaccount1 VARCHAR(24) NOT NULL,
    segmentaccount2 VARCHAR(24) NOT NULL,
    segmentaccount3 VARCHAR(24) NOT NULL,
    datacode VARCHAR(8) NOT NULL,
    usingselfprintvoucher SMALLINT NOT NULL,
    publicblob VARBINARY(MAX),
    privateblob VARBINARY(MAX),
    md5hash VARBINARY(MAX),
    isactive BIT NOT NULL,
    logo VARBINARY(MAX),
    grantedcommandlist TEXT,
    revokedcommandlist TEXT,
    grantedcategoryflags BIGINT,
    revokedcategoryflags BIGINT,
    checksumtablelist VARCHAR(256),
    checksumvalue INT,
    grantedinventorycosting SMALLINT,
    shortname VARCHAR(48),
    PRIMARY KEY (id)
);

-- [Hệ thống] b00fiscalyear: Danh mục Năm tài chính và ngày khóa sổ kế toán
CREATE TABLE dbo.b00fiscalyear (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    name VARCHAR(24) NOT NULL,
    startdate DATE,
    firstusingdate DATE,
    enddate DATE,
    lockdate DATE,
    startmonth SMALLINT NOT NULL,
    firstusingyear VARCHAR(24) NOT NULL,
    firstusingmonth SMALLINT NOT NULL,
    timekeepingdatelock DATETIME,
    salarydatelock DATETIME,
    insurancedatelock DATETIME,
    recruitdatelock DATETIME,
    trainingdatelock DATETIME,
    otherhrmdatelock DATETIME,
    datacode VARCHAR(16) NOT NULL,
    dbpartitioned BIT NOT NULL,
    dbnamepartitioned VARCHAR(64) NOT NULL,
    hashpartitioned VARBINARY(MAX),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    qcdatelock DATE,
    factorylockdate DATE,
    statslockdate DATETIME,
    PRIMARY KEY (id)
);

-- [Hệ thống] b00module: Danh mục Phân hệ chức năng trong BRAVO ERP
CREATE TABLE dbo.b00module (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    modulekey VARCHAR(24) NOT NULL,
    text VARCHAR(96) NOT NULL,
    text_english VARCHAR(96),
    categoryflags NVARCHAR(255),
    isactive BIT NOT NULL,
    createdby INT,
    createdat DATETIME,
    modifiedby INT,
    modifiedat DATETIME,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [Hệ thống] b00command: Danh mục Lệnh màn hình Explorer / Editor / Báo cáo
CREATE TABLE dbo.b00command (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    commandkey VARCHAR(24) NOT NULL,
    text VARCHAR(96) NOT NULL,
    text_english VARCHAR(96),
    text_french VARCHAR(96),
    text_japanese VARCHAR(96),
    text_chinese VARCHAR(96),
    text_korean VARCHAR(96),
    text_custom VARCHAR(96),
    dllname VARCHAR(64) NOT NULL,
    classname VARCHAR(64) NOT NULL,
    ctorargs VARCHAR(512) NOT NULL,
    methodname VARCHAR(64) NOT NULL,
    invokeargs VARCHAR(64) NOT NULL,
    commandtype VARCHAR(24) NOT NULL,
    defaultenabledstate BIT NOT NULL,
    shortkeytext VARCHAR(16),
    shortkeyvalue INT,
    image VARCHAR(48) NOT NULL,
    commandclass VARCHAR(128) NOT NULL,
    altercommandclass VARCHAR(128) NOT NULL,
    customflags INT,
    categoryflags NVARCHAR(255),
    isactive BIT NOT NULL,
    createdby INT,
    createdat DATETIME,
    modifiedby INT,
    modifiedat DATETIME,
    PRIMARY KEY (commandkey)
);

-- [Hệ thống] b00dmct: Danh mục Loại chứng từ hệ thống (PN, PX, HD, PT, PC, PO, SO, VP...)
CREATE TABLE dbo.b00dmct (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    ma_ct VARCHAR(4) NOT NULL,
    ma_nvu CHAR(1) NOT NULL,
    nh_ct CHAR(1) NOT NULL,
    ten_ct VARCHAR(48) NOT NULL,
    ten_ct_english VARCHAR(48),
    ten_ct_french VARCHAR(48),
    ten_ct_japanese VARCHAR(48),
    ten_ct_chinese VARCHAR(48),
    ten_ct_korean VARCHAR(48),
    ten_ct_custom VARCHAR(48),
    tableheader VARCHAR(254),
    ct0_tablename VARCHAR(36) NOT NULL,
    tabledetail VARCHAR(254) NOT NULL,
    viewstockdetail VARCHAR(254) NOT NULL,
    notificationbodysource VARCHAR(254) NOT NULL,
    transtypecode VARCHAR(24) NOT NULL,
    ct_hd SMALLINT NOT NULL,
    ct_lr SMALLINT NOT NULL,
    ct_adj SMALLINT NOT NULL,
    ct_it SMALLINT NOT NULL,
    ct_hd_tl SMALLINT NOT NULL,
    ma_gd_ct VARCHAR(24),
    tk_no_ct VARCHAR(24),
    tk_co_ct VARCHAR(24),
    taxtype_ct SMALLINT,
    docstatus_ct SMALLINT,
    exchangeratetype_ct SMALLINT,
    stt_ntxt CHAR(2),
    usingdeptid SMALLINT NOT NULL,
    usingcustomerid SMALLINT NOT NULL,
    usingexpensecatgid SMALLINT NOT NULL,
    usingproductid SMALLINT NOT NULL,
    usingbizdocid_lc SMALLINT NOT NULL,
    usingbizdocid_po SMALLINT NOT NULL,
    usingbizdocid_so SMALLINT NOT NULL,
    usingstatsdocid_wo SMALLINT NOT NULL,
    usingwarehouseid SMALLINT NOT NULL,
    usingtranscode SMALLINT NOT NULL,
    usingaccount SMALLINT NOT NULL,
    usingcrspaccount SMALLINT NOT NULL,
    usingitemlotcode SMALLINT NOT NULL,
    usingremitinfo SMALLINT NOT NULL,
    usinguniformnormid SMALLINT NOT NULL,
    usingemployeeid SMALLINT NOT NULL,
    usingestimatedtimedelivery SMALLINT NOT NULL,
    usingcashflowid SMALLINT NOT NULL,
    usingcustomfieldid1 SMALLINT NOT NULL,
    usingcustomfieldid2 SMALLINT NOT NULL,
    usingcustomfieldid3 SMALLINT NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    docnoformatstyle VARCHAR(32) NOT NULL,
    bankdocument SMALLINT NOT NULL,
    doccodenumbering VARCHAR(4),
    usingcheckinvwhennotenough SMALLINT NOT NULL,
    autoprintvoucher SMALLINT NOT NULL,
    autonumbering SMALLINT NOT NULL,
    usingbizdocid_da SMALLINT NOT NULL,
    usingbizdocid_g2 SMALLINT NOT NULL,
    usingbizdocid_g3 SMALLINT NOT NULL,
    usingbizdocid_pa SMALLINT NOT NULL,
    usingbizdocid_ar SMALLINT NOT NULL,
    usingrowid_atchpurchase SMALLINT NOT NULL,
    keycolumnname VARCHAR(16) NOT NULL,
    docdatecolumnname VARCHAR(16) NOT NULL,
    docnocolumnname VARCHAR(16) NOT NULL,
    processtablename VARCHAR(32) NOT NULL,
    explorercommandkey VARCHAR(24),
    editorcommandkey VARCHAR(24),
    viewercommandkey VARCHAR(24),
    restrictpurchase SMALLINT NOT NULL,
    restrictsales SMALLINT NOT NULL,
    restrictinventory SMALLINT NOT NULL,
    usingrelation SMALLINT NOT NULL,
    relationtable VARCHAR(64) NOT NULL,
    relationsourcecolumn VARCHAR(32) NOT NULL,
    relationtablesstorevalue VARCHAR(254) NOT NULL,
    relationcolumns VARCHAR(254) NOT NULL,
    relationtypes VARCHAR(254) NOT NULL,
    relationchecktypes VARCHAR(254),
    relationrefreshtable VARCHAR(254) NOT NULL,
    relationrefreshkeycolumn VARCHAR(254) NOT NULL,
    relationchecktable VARCHAR(254) NOT NULL,
    relationcheckcolumn VARCHAR(254) NOT NULL,
    relationcheckfilter VARCHAR(512) NOT NULL,
    relationcomma SMALLINT NOT NULL,
    usingjobid INT,
    usingshiftid INT,
    usingfactoryid SMALLINT NOT NULL,
    usingmachineid SMALLINT NOT NULL,
    usingcostcentreid INT,
    usingworkprocessid INT,
    checklocktype VARCHAR(24) NOT NULL,
    usingnotefactorid SMALLINT NOT NULL,
    usingproductionprocessid SMALLINT NOT NULL,
    usingproductionlineid SMALLINT NOT NULL,
    usingreceiptwarehouseid SMALLINT NOT NULL,
    usingsaleschannelid SMALLINT NOT NULL,
    usingterritoryid SMALLINT NOT NULL,
    usingbizdocid_c2 SMALLINT NOT NULL,
    approvalgroupmob VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    generalname VARCHAR(128),
    generalview VARCHAR(512),
    stockname VARCHAR(128),
    stockview VARCHAR(512),
    ledgername VARCHAR(64),
    gldetailname VARCHAR(254),
    sldetailname VARCHAR(254),
    slphysdetailname VARCHAR(254),
    usingreceiptfactoryid SMALLINT NOT NULL,
    daterangefilterexpr VARCHAR(24),
    PRIMARY KEY (id)
);

-- [Hệ thống] b00docstatus: Danh mục Trạng thái xử lý chứng từ (0: Lập phiếu, 1: Chờ duyệt, 2: Đã duyệt, 4: Hoàn thiện, 5: Khóa, 9: Hủy)
CREATE TABLE dbo.b00docstatus (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docstatuskey SMALLINT NOT NULL,
    docstatusname VARCHAR(48) NOT NULL,
    docstatusname_english VARCHAR(48),
    docstatusname_french VARCHAR(48),
    docstatusname_japanese VARCHAR(48),
    docstatusname_chinese VARCHAR(48),
    docstatusname_korean VARCHAR(48),
    docstatusname_custom VARCHAR(48),
    ma_nvu VARCHAR(1),
    nh_ct VARCHAR(1),
    ma_ct VARCHAR(4),
    postgl SMALLINT NOT NULL,
    postsl SMALLINT NOT NULL,
    iscancelled SMALLINT NOT NULL,
    lock SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    PRIMARY KEY (id)
);

-- [Hệ thống] b00filelist: Danh mục Quản lý bảng dữ liệu, Sequence và cấu hình Audit Log
CREATE TABLE dbo.b00filelist (
    tablename VARCHAR(48) NOT NULL,
    createlogname_ VARCHAR(48),
    createlognum_ SMALLINT,
    createlogcollist_ VARCHAR(512),
    xmllogcollist_ VARCHAR(512),
    logbypass_ CHAR(256),
    suggestcodemethod SMALLINT,
    verticallypartitioned BIT NOT NULL,
    lastupdated_ DATETIME,
    ndelaytime INT,
    datacopy SMALLINT,
    sequencename VARCHAR(64) NOT NULL,
    verticallypartitiontype CHAR(2),
    PRIMARY KEY (tablename)
);

-- [Hệ thống] b00fieldlist: Khai báo quan hệ liên kết giữa bảng danh mục và bảng chứng từ phát sinh
CREATE TABLE dbo.b00fieldlist (
    mastertable VARCHAR(48) NOT NULL,
    masterfield VARCHAR(32) NOT NULL,
    table_name VARCHAR(48) NOT NULL,
    field_name VARCHAR(32) NOT NULL,
    comma_separated BIT NOT NULL,
    parenttable_ VARCHAR(48) NOT NULL,
    parentkey_ VARCHAR(32) NOT NULL,
    childkey_ VARCHAR(32) NOT NULL,
    id INT NOT NULL,
    PRIMARY KEY (mastertable, masterfield, table_name, field_name)
);

-- [Hệ thống] b00lookup: Cấu hình danh mục tra cứu (Lookup) dùng chung trên các form
CREATE TABLE dbo.b00lookup (
    lookupkey VARCHAR(24) NOT NULL,
    lookuptable VARCHAR(64) NOT NULL,
    lookupmode SMALLINT NOT NULL,
    valuemember VARCHAR(36) NOT NULL,
    displaymember VARCHAR(36) NOT NULL,
    hiddenvaluemember VARCHAR(36) NOT NULL,
    extramemberlist VARCHAR(128),
    sort VARCHAR(64),
    filterkey VARCHAR(512),
    selectkey VARCHAR(512),
    displaybylanguage BIT NOT NULL,
    displaytextformat VARCHAR(24),
    linkcommand VARCHAR(128),
    newcommand VARCHAR(128),
    lookupextramembers BIT NOT NULL,
    connectionname VARCHAR(64),
    isactive BIT NOT NULL,
    id INT NOT NULL,
    layoutsource VARCHAR(64),
    createdat DATETIME,
    modifiedat DATETIME,
    PRIMARY KEY (lookupkey)
);

-- [Hệ thống] b00userlist: Danh sách tài khoản người dùng hệ thống ERP
CREATE TABLE dbo.b00userlist (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    username VARCHAR(24) NOT NULL,
    fullname VARCHAR(48) NOT NULL,
    ma_cbnv VARCHAR(24) NOT NULL,
    checksum VARBINARY(MAX),
    checksumdate DATETIME NOT NULL,
    expire SMALLINT NOT NULL,
    md5hash VARBINARY(MAX),
    branchcode VARCHAR(3),
    costcentrecode VARCHAR(24) NOT NULL,
    usinglockdate SMALLINT NOT NULL,
    lockdate DATE,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    employeeid INT,
    customerid INT,
    costcentreid INT,
    lastloginat DATETIME,
    is2fa BIT NOT NULL,
    secretcode2fa VARCHAR(100),
    platform INT NOT NULL,
    mobile VARCHAR(48) NOT NULL,
    email VARCHAR(48) NOT NULL,
    login2fatype INT NOT NULL,
    lastlogin2fatype INT NOT NULL,
    filename VARCHAR(512),
    usertype SMALLINT NOT NULL,
    portalid INT NOT NULL,
    securehash VARBINARY(MAX),
    hashseed VARBINARY(MAX),
    securedate DATETIME,
    PRIMARY KEY (id)
);

-- [Hệ thống] b00rolelist: Danh mục vai trò / nhóm quyền người dùng
CREATE TABLE dbo.b00rolelist (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    rolename VARCHAR(48) NOT NULL,
    roletype SMALLINT NOT NULL,
    roledesc VARCHAR(192),
    roledesc_english VARCHAR(192),
    roledesc_french VARCHAR(192),
    roledesc_japanese VARCHAR(192),
    roledesc_chinese VARCHAR(192),
    roledesc_korean VARCHAR(192),
    roledesc_custom VARCHAR(48),
    md5hash VARBINARY(MAX),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [Hệ thống] b00userrole: Bảng gán vai trò phân quyền cho từng người dùng
CREATE TABLE dbo.b00userrole (
    id INT NOT NULL,
    userid INT NOT NULL,
    roleid INT NOT NULL,
    md5hash VARBINARY(MAX),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (userid) REFERENCES dbo.b00userlist(id),
    FOREIGN KEY (roleid) REFERENCES dbo.b00rolelist(id)
);

-- [Kế toán & Tài chính] b20chartofaccount: Hệ thống Tài khoản kế toán theo Thông tư 200 (111, 112, 131, 152, 156, 331, 511, 632...)
CREATE TABLE dbo.b20chartofaccount (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name_english VARCHAR(64),
    name_french VARCHAR(64),
    name_japanese VARCHAR(64),
    name_chinese VARCHAR(64),
    name_korean VARCHAR(64),
    name_custom VARCHAR(64),
    foreigncurraccount SMALLINT NOT NULL,
    customeraccount SMALLINT NOT NULL,
    productaccount SMALLINT NOT NULL,
    glaccount SMALLINT NOT NULL,
    outsideaccount SMALLINT NOT NULL,
    bankaccount SMALLINT NOT NULL,
    bankaccountno VARCHAR(48) NOT NULL,
    bankname VARCHAR(128) NOT NULL,
    bankcity VARCHAR(48) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    accounttypecode VARCHAR(24) NOT NULL,
    longtermaccount SMALLINT NOT NULL,
    cashequivalentaccount SMALLINT NOT NULL,
    isparentaccount SMALLINT NOT NULL,
    duesideaccount VARCHAR(16) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20currency: Danh mục Loại tiền tệ hạch toán (VND, USD, EUR...)
CREATE TABLE dbo.b20currency (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code CHAR(3) NOT NULL,
    name VARCHAR(20) NOT NULL,
    name_english VARCHAR(20),
    name_japanese VARCHAR(20),
    name_chinese VARCHAR(20),
    name_korean VARCHAR(20),
    name_custom VARCHAR(20),
    subunit VARCHAR(20),
    subunit_english VARCHAR(20),
    subunit_japanese VARCHAR(20),
    subunit_chinese VARCHAR(20),
    subunit_korean VARCHAR(20),
    subunit_custom VARCHAR(20),
    symbol CHAR(1) NOT NULL,
    segmentaccount1 VARCHAR(24) NOT NULL,
    segmentaccount2 VARCHAR(24) NOT NULL,
    segmentaccount3 VARCHAR(24) NOT NULL,
    format VARCHAR(11),
    decimalround SMALLINT NOT NULL,
    exchangerateoperator SMALLINT NOT NULL,
    moneydiffvalue NUMERIC(18,2) NOT NULL,
    vatdiffvalue NUMERIC(18,2) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 CHAR(6),
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20currencydetail: Bảng tỷ giá quy đổi ngoại tệ theo ngày
CREATE TABLE dbo.b20currencydetail (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    builtinorder SMALLINT,
    code CHAR(3) NOT NULL,
    buyingexchangerate NUMERIC(15,5) NOT NULL,
    sellingexchangerate NUMERIC(15,5) NOT NULL,
    startdate DATE NOT NULL,
    description VARCHAR(192) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20bank: Danh mục Ngân hàng giao dịch
CREATE TABLE dbo.b20bank (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(192) NOT NULL,
    name2 VARCHAR(192) NOT NULL,
    shortname VARCHAR(192) NOT NULL,
    unsignedname VARCHAR(192) NOT NULL,
    bankbranchname VARCHAR(192) NOT NULL,
    province VARCHAR(48) NOT NULL,
    napascode VARCHAR(24) NOT NULL,
    napasname VARCHAR(192) NOT NULL,
    logo VARBINARY(MAX),
    logothumbnail VARBINARY(MAX),
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    othercode VARCHAR(24) NOT NULL,
    filename VARCHAR(512),
    bidvcode VARCHAR(24) NOT NULL,
    bidvname VARCHAR(512) NOT NULL,
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20bankaccount: Danh mục Tài khoản ngân hàng của doanh nghiệp
CREATE TABLE dbo.b20bankaccount (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    bankaccountno VARCHAR(48) NOT NULL,
    glaccount VARCHAR(24) NOT NULL,
    description VARCHAR(192) NOT NULL,
    layoutname VARCHAR(64) NOT NULL,
    bankaccounttype SMALLINT NOT NULL,
    customerid INT,
    bankid INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentid0 INT,
    builtinorder SMALLINT NOT NULL,
    payloadformatindicator VARCHAR(6),
    pointinitiationmethod VARCHAR(6),
    consumeraccountinfor TEXT,
    transactioncurrency VARCHAR(7),
    transactionamount VARCHAR(16),
    countrycode VARCHAR(6),
    adddatafieldtemp VARCHAR(2),
    adddatafieldtemp1 TEXT,
    crc VARCHAR(8),
    PRIMARY KEY (id),
    FOREIGN KEY (bankid) REFERENCES dbo.b20bank(id)
);

-- [Kế toán & Tài chính] b20cashflow: Danh mục Khoản mục lưu chuyển tiền tệ (Cash Flow)
CREATE TABLE dbo.b20cashflow (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20expensecatg: Danh mục Khoản mục chi phí quản lý / bán hàng / sản xuất
CREATE TABLE dbo.b20expensecatg (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    shortname VARCHAR(48),
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b20tax: Danh mục Biểu thuế GTGT (VAT 0%, 5%, 8%, 10%)
CREATE TABLE dbo.b20tax (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code VARCHAR(4) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    rate NUMERIC(8,4) NOT NULL,
    type SMALLINT NOT NULL,
    deduction SMALLINT NOT NULL,
    priceincludetax SMALLINT NOT NULL,
    account VARCHAR(24) NOT NULL,
    actualrate VARCHAR(24) NOT NULL,
    relativetax VARCHAR(24) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(8),
    PRIMARY KEY (id)
);

-- [Kế toán & Tài chính] b30accdoc: Bảng Header Chứng từ kế toán tổng hợp, thu chi tiền mặt & ngân hàng (PT, PC, BC, BN, PK)
CREATE TABLE dbo.b30accdoc (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    ma_nvu CHAR(1) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(20) NOT NULL,
    docbookingno VARCHAR(20) NOT NULL,
    docserialno VARCHAR(20) NOT NULL,
    person VARCHAR(192) NOT NULL,
    address VARCHAR(192) NOT NULL,
    description VARCHAR(192) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    docstatus SMALLINT NOT NULL,
    posted SMALLINT NOT NULL,
    postgl SMALLINT NOT NULL,
    postsl SMALLINT NOT NULL,
    loai_ps VARCHAR(24),
    ws_id0 VARCHAR(3),
    rowid_voucherregister VARCHAR(16) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount4 NUMERIC(18,2) NOT NULL,
    totalamount4 NUMERIC(18,2) NOT NULL,
    totaloriginalamount5 NUMERIC(18,2) NOT NULL,
    totalamount5 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    rowid_docprocess VARCHAR(16) NOT NULL,
    docprocessid VARCHAR(16) NOT NULL,
    bankaccountno VARCHAR(24) NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    statsdocid_wo VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    taxcode VARCHAR(24),
    bankid INT,
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    attacheddoc VARCHAR(128),
    companynamea VARCHAR(192),
    bankaccountnoa VARCHAR(24),
    banknamea VARCHAR(192),
    citya VARCHAR(48),
    companynameb VARCHAR(192),
    bankaccountnob VARCHAR(24),
    banknameb VARCHAR(196),
    bankbranchnameb VARCHAR(192),
    bankaddressb VARCHAR(70),
    bankcountryb VARCHAR(35),
    cityb VARCHAR(48),
    countryb VARCHAR(48),
    swiftcodeb VARCHAR(11),
    messagetob VARCHAR(140),
    forwardcontractnumber VARCHAR(15),
    paymenttype VARCHAR(1),
    bankcharge VARCHAR(24),
    purposeofremittance VARCHAR(22),
    chargesaccountnumber VARCHAR(24),
    docbookingid INT,
    bankaccid INT,
    beneficiarybankaccid INT,
    beneficiarybankid INT,
    vndexchangerate NUMERIC(15,5),
    cashflowid INT,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    isaddtax SMALLINT,
    customflags INT,
    invoiceid VARCHAR(64) NOT NULL,
    notefactorid INT,
    ebankingid VARCHAR(128) NOT NULL,
    ebankingstatus INT,
    ebankingdate DATETIME,
    ebankingstate VARCHAR(16) NOT NULL,
    requestid VARCHAR(64) NOT NULL,
    ebankingstatename VARCHAR(192) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME,
    timestamp VARBINARY(MAX) NOT NULL,
    isdraftdata SMALLINT NOT NULL,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    idcardtype VARCHAR(24) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    PRIMARY KEY (id, branchcode, docdate)
);

-- [Kế toán & Tài chính] b30accdoccashreceipt: Chi tiết Phiếu thu tiền mặt / Báo có ngân hàng (PT, BC)
CREATE TABLE dbo.b30accdoccashreceipt (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    description VARCHAR(192),
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_lc VARCHAR(16),
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    bizdocid_da VARCHAR(16),
    expensecatgid INT,
    productid INT,
    deptid INT,
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    debitaccount7 VARCHAR(24) NOT NULL,
    creditaccount7 VARCHAR(24) NOT NULL,
    amount7 NUMERIC(18,2) NOT NULL,
    duedate SMALLINT NOT NULL,
    seqno VARCHAR(16),
    runningexchangerate NUMERIC(15,5) NOT NULL,
    runningbalance NUMERIC(18,2) NOT NULL,
    runningoriginalbalance NUMERIC(18,2) NOT NULL,
    reservationcode VARCHAR(50) NOT NULL,
    cashflowid INT,
    isprepayment SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    bizdocid_pa VARCHAR(16) NOT NULL,
    bizdocid_ar VARCHAR(16),
    ebankreservationid INT,
    notefactorid INT,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id)
);

-- [Kế toán & Tài chính] b30accdoccashpayment: Chi tiết Phiếu chi tiền mặt / Báo nợ UNC ngân hàng (PC, BN)
CREATE TABLE dbo.b30accdoccashpayment (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    description VARCHAR(192),
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_lc VARCHAR(16),
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    bizdocid_da VARCHAR(16),
    bizdocid_pa VARCHAR(16),
    bizdocid_g2 VARCHAR(16),
    bizdocid_g3 VARCHAR(16),
    rowid_atchpurchase VARCHAR(16),
    expensecatgid INT,
    productid INT,
    deptid INT,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    debitaccount7 VARCHAR(24) NOT NULL,
    creditaccount7 VARCHAR(24) NOT NULL,
    amount7 NUMERIC(18,2) NOT NULL,
    debitaccount8 VARCHAR(24) NOT NULL,
    creditaccount8 VARCHAR(24) NOT NULL,
    amount8 NUMERIC(18,2) NOT NULL,
    duedate SMALLINT NOT NULL,
    seqno VARCHAR(16),
    runningexchangerate NUMERIC(15,5) NOT NULL,
    runningbalance NUMERIC(18,2) NOT NULL,
    runningoriginalbalance NUMERIC(18,2) NOT NULL,
    customerid INT,
    employeeid INT,
    cashflowid INT,
    assetid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    vndamount7 NUMERIC(18,2),
    vndamount8 NUMERIC(18,2),
    isprepayment SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    bizdocid_ar VARCHAR(16),
    notefactorid INT,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id)
);

-- [Kế toán & Tài chính] b30accdocjournalentry: Chi tiết Phiếu kế toán tổng hợp / Bút toán hạch toán khác
CREATE TABLE dbo.b30accdocjournalentry (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    description VARCHAR(192),
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_lc VARCHAR(16),
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    bizdocid_g2 VARCHAR(16),
    bizdocid_g3 VARCHAR(16),
    expensecatgid INT,
    productid INT,
    deptid INT,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    debitaccount7 VARCHAR(24) NOT NULL,
    creditaccount7 VARCHAR(24) NOT NULL,
    amount7 NUMERIC(18,2) NOT NULL,
    duedate SMALLINT NOT NULL,
    customerid INT,
    employeeid INT,
    assetid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    bankaccid INT,
    cashflowid INT,
    isprepayment SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    bizdocid_pa VARCHAR(16) NOT NULL,
    bizdocid_ar VARCHAR(16),
    notefactorid INT,
    PRIMARY KEY (id, branchcode, docdate)
);

-- [Kế toán & Tài chính] b30accdocother: Chi tiết Bút toán bù trừ công nợ / Kết chuyển cuối kỳ
CREATE TABLE dbo.b30accdocother (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    description VARCHAR(192),
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    debitbizdocid_lc VARCHAR(16),
    debitexpensecatgid INT,
    debitproductid INT,
    debitdeptid INT,
    debitduedate SMALLINT NOT NULL,
    stt_cd_htt_no VARCHAR(16),
    debitcurrencycode CHAR(3) NOT NULL,
    debitexchangerate NUMERIC(15,5) NOT NULL,
    debitbookingexchangerate NUMERIC(15,5) NOT NULL,
    debitoriginalamount NUMERIC(18,2) NOT NULL,
    debitoriginalamount9 NUMERIC(18,2) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    creditbizdocid_lc VARCHAR(16),
    creditexpensecatgid INT,
    creditproductid INT,
    creditdeptid INT,
    creditduedate SMALLINT NOT NULL,
    stt_cd_htt_co VARCHAR(16),
    creditcurrencycode CHAR(3),
    creditexchangerate NUMERIC(15,5) NOT NULL,
    creditbookingexchangerate NUMERIC(15,5) NOT NULL,
    creditoriginalamount NUMERIC(18,2) NOT NULL,
    creditoriginalamount9 NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    debitaccount7 VARCHAR(24) NOT NULL,
    creditaccount7 VARCHAR(24) NOT NULL,
    amount7 NUMERIC(18,2) NOT NULL,
    creditcustomerid INT,
    debitcustomerid INT,
    debitbizdocid_po VARCHAR(16),
    debitbizdocid_so VARCHAR(16),
    creditbizdocid_po VARCHAR(16),
    creditbizdocid_so VARCHAR(16),
    debitbizdocid_g2 VARCHAR(16),
    creditbizdocid_g2 VARCHAR(16),
    debitbizdocid_g3 VARCHAR(16),
    debitrowid_g3 VARCHAR(16),
    creditbizdocid_g3 VARCHAR(16),
    creditrowid_g3 VARCHAR(16),
    creditemployeeid INT,
    debitemployeeid INT,
    creditcustomfieldid1 INT,
    debitcustomfieldid1 INT,
    creditcustomfieldid2 INT,
    debitcustomfieldid2 INT,
    creditcustomfieldid3 INT,
    debitcustomfieldid3 INT,
    ismulticurrency INT NOT NULL,
    isprepayment SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    creditjobid INT,
    debitjobid INT,
    creditcostcentreid INT,
    debitcostcentreid INT,
    creditworkprocessid INT,
    debitworkprocessid INT,
    bizdocid_pa VARCHAR(16) NOT NULL,
    debitbizdocid_pa VARCHAR(16) NOT NULL,
    creditbizdocid_pa VARCHAR(16) NOT NULL,
    creditbizdocid_ar VARCHAR(16),
    debitbizdocid_ar VARCHAR(16),
    rowid_applyprepay VARCHAR(16) NOT NULL,
    debitnotefactorid INT,
    creditnotefactorid INT,
    PRIMARY KEY (id, branchcode, docdate)
);

-- [Kế toán & Tài chính] b30openbalance: Số dư đầu kỳ tài khoản kế toán và công nợ đối tượng theo năm tài chính
CREATE TABLE dbo.b30openbalance (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    year VARCHAR(24) NOT NULL,
    account VARCHAR(24) NOT NULL,
    bizdocid_contract VARCHAR(16) NOT NULL,
    productid INT,
    expensecatgid INT,
    deptid INT,
    currencycode VARCHAR(3),
    exchangerate NUMERIC(15,5) NOT NULL,
    originaldebitamount NUMERIC(18,2) NOT NULL,
    debitamount NUMERIC(18,2) NOT NULL,
    originalcreditamount NUMERIC(18,2) NOT NULL,
    creditamount NUMERIC(18,2) NOT NULL,
    originaldebityearbal NUMERIC(18,2) NOT NULL,
    debityearbal NUMERIC(18,2) NOT NULL,
    originalcredityearbal NUMERIC(18,2) NOT NULL,
    credityearbal NUMERIC(18,2) NOT NULL,
    seqno VARCHAR(16),
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    bankaccid INT,
    jobid INT,
    notefactorid INT,
    PRIMARY KEY (id, branchcode, year)
);

-- [Kế toán & Tài chính] b30generalledger: Sổ cái kế toán tổng hợp (phát sinh Nợ / Có chi tiết theo chứng từ, tài khoản, đối tượng)
CREATE TABLE dbo.b30generalledger (
    datatype VARCHAR(16) NOT NULL,
    entryno VARCHAR(8),
    id INT,
    branchcode VARCHAR(3),
    fiscalyear VARCHAR(24),
    stt VARCHAR(24),
    rowid VARCHAR(24),
    ma_nvu CHAR(1),
    docgroup CHAR(1),
    doccode CHAR(4),
    currencycode CHAR(3),
    exchangerate NUMERIC(15,5),
    docno VARCHAR(20),
    docdate DATE,
    description VARCHAR(192),
    account VARCHAR(24),
    crspaccount VARCHAR(24),
    amount NUMERIC(18,2),
    originalamount NUMERIC(18,2),
    crsporiginalamount NUMERIC(18,2),
    customerid INT,
    crspcustomerid INT,
    productid INT,
    crspproductid INT,
    bankaccid INT,
    crspbankaccid INT,
    transcode VARCHAR(24),
    deptid INT,
    employeeid INT,
    workprocessid INT,
    expensecatgid INT,
    costcentreid INT,
    jobid INT,
    assetid INT,
    notefactorid INT,
    bizdocid_po VARCHAR,
    bizdocid_so VARCHAR,
    bizdocid_da VARCHAR,
    bizdocid_ar VARCHAR,
    cashflowid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    duedate SMALLINT,
    loai_ps VARCHAR(24),
    customerid0 INT,
    originalamount0 NUMERIC(18,2),
    debitaccount VARCHAR(24),
    creditaccount VARCHAR(24),
    debitamount NUMERIC(18,2),
    docbookingid INT,
    creditamount NUMERIC(18,2),
    originaldebitamount NUMERIC(18,2),
    originalcreditamount NUMERIC(18,2),
    territoryid INT,
    saleschannelid INT,
    itemid INT,
    warehouseid INT,
    quantity NUMERIC(16,5),
    quantity9 NUMERIC(16,5),
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4),
    bizdocid_g2 VARCHAR(24),
    bizdocid_g3 VARCHAR(24),
    bizdocid_pa VARCHAR(24),
    bizdocid_lc VARCHAR(24),
    bookingexchangerate NUMERIC(15,5),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Kho & Vật tư] b20unit: Danh mục Đơn vị tính vật tư hàng hóa
CREATE TABLE dbo.b20unit (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(8) NOT NULL,
    description VARCHAR(128),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    unittype VARCHAR(8),
    PRIMARY KEY (id)
);

-- [Kho & Vật tư] b20itemgroup: Danh mục Nhóm vật tư hàng hóa và tài khoản kho/giá vốn/doanh thu mặc định
CREATE TABLE dbo.b20itemgroup (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(128) NOT NULL,
    name2 VARCHAR(128) NOT NULL,
    itemaccount VARCHAR(24) NOT NULL,
    cogsaccount VARCHAR(24) NOT NULL,
    salesaccount VARCHAR(24) NOT NULL,
    salesreturnaccount VARCHAR(24) NOT NULL,
    salesdiscountaccount VARCHAR(24) NOT NULL,
    itemaccount1 VARCHAR(24) NOT NULL,
    cogsaccount1 VARCHAR(24) NOT NULL,
    salesaccount1 VARCHAR(24) NOT NULL,
    salesreturnaccount1 VARCHAR(24) NOT NULL,
    salesdiscountaccount1 VARCHAR(24) NOT NULL,
    itemaccount2 VARCHAR(24) NOT NULL,
    cogsaccount2 VARCHAR(24) NOT NULL,
    salesaccount2 VARCHAR(24) NOT NULL,
    salesreturnaccount2 VARCHAR(24) NOT NULL,
    salesdiscountaccount2 VARCHAR(24) NOT NULL,
    itemaccount3 VARCHAR(24) NOT NULL,
    cogsaccount3 VARCHAR(24) NOT NULL,
    salesaccount3 VARCHAR(24) NOT NULL,
    salesreturnaccount3 VARCHAR(24) NOT NULL,
    salesdiscountaccount3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    itemcatgid INT,
    PRIMARY KEY (id)
);

-- [Kho & Vật tư] b20itemcatg: Phân loại nhóm hàng hóa dịch vụ
CREATE TABLE dbo.b20itemcatg (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(128) NOT NULL,
    name2 VARCHAR(128) NOT NULL,
    shortname VARCHAR(48) NOT NULL,
    isconsumeritemcatg SMALLINT NOT NULL,
    iselectricalitemcatg SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [Kho & Vật tư] b20item: Danh mục Vật tư, Nguyên vật liệu, Hàng hóa, Thành phẩm
CREATE TABLE dbo.b20item (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    barcode VARCHAR(24),
    name VARCHAR(192) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    itemtype SMALLINT NOT NULL,
    shortcode VARCHAR(6),
    itemorder INT NOT NULL,
    itemgroupid INT,
    itemclasspurchaseid INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    qcitemgroupid INT,
    itemcatgid INT,
    filename VARCHAR(512),
    einvoicename VARCHAR(512) NOT NULL,
    shortname VARCHAR(48),
    issyncchannel BIT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (itemgroupid) REFERENCES dbo.b20itemgroup(id),
    FOREIGN KEY (itemcatgid) REFERENCES dbo.b20itemcatg(id)
);

-- [Kho & Vật tư] b20itemunit: Bảng quy đổi đơn vị tính phụ sang đơn vị tính chuẩn của vật tư
CREATE TABLE dbo.b20itemunit (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    convertrate NUMERIC(15,5) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    builtinorder INT,
    PRIMARY KEY (id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b20itemlot: Danh mục Lô hàng và hạn sử dụng vật tư
CREATE TABLE dbo.b20itemlot (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(128) NOT NULL,
    name2 VARCHAR(128) NOT NULL,
    receiptdate DATE,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    shortname VARCHAR(48),
    PRIMARY KEY (id)
);

-- [Kho & Vật tư] b20itemprice: Bảng giá bán vật tư hàng hóa theo khu vực và thời điểm hiệu lực
CREATE TABLE dbo.b20itemprice (
    id INT NOT NULL,
    itemid INT,
    variantcode VARCHAR(4) NOT NULL,
    unitprice NUMERIC(18,2) NOT NULL,
    bizdocid_sp VARCHAR(16) NOT NULL,
    effectivedate DATETIME,
    bizdocid_seq VARCHAR(16),
    validuntildate DATETIME,
    territoryid INT,
    PRIMARY KEY (id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id),
    FOREIGN KEY (territoryid) REFERENCES dbo.b20territory(id)
);

-- [Kho & Vật tư] b20warehouse: Danh mục Kho hàng lưu trữ vật tư và thành phẩm
CREATE TABLE dbo.b20warehouse (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    address VARCHAR(128) NOT NULL,
    stt_kk CHAR(4) NOT NULL,
    floorarea INT,
    totalarea INT,
    numberofemployees INT,
    allowissuewhennotenough SMALLINT NOT NULL,
    isitemwithlocation SMALLINT NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    ownerid INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    isonlinewarehouse SMALLINT NOT NULL,
    istransitwarehouse SMALLINT NOT NULL,
    shortname VARCHAR(48),
    inboundlocid INT,
    outboundlocid INT,
    defaultlocationid INT,
    PRIMARY KEY (id)
);

-- [Kho & Vật tư] b20location: Danh mục Vị trí / Kệ lưu trữ chi tiết trong từng kho hàng
CREATE TABLE dbo.b20location (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    warehouseid INT,
    rackno VARCHAR(16) NOT NULL,
    floorno VARCHAR(16) NOT NULL,
    columnno VARCHAR(16) NOT NULL,
    description VARCHAR(64) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    capacity NUMERIC(16,5),
    shortname VARCHAR(48),
    PRIMARY KEY (id),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id)
);

-- [Kho & Vật tư] b30accdocitem: Bảng Header Chứng từ Nhập kho / Xuất kho / Điều chuyển kho nội bộ (PN, PX, DC)
CREATE TABLE dbo.b30accdocitem (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    ma_nvu CHAR(1) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(20) NOT NULL,
    docbookingno VARCHAR(20),
    docserialno VARCHAR(20),
    person VARCHAR(192) NOT NULL,
    address VARCHAR(192) NOT NULL,
    description VARCHAR(192) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    docstatus SMALLINT NOT NULL,
    posted SMALLINT NOT NULL,
    postgl SMALLINT NOT NULL,
    postsl SMALLINT NOT NULL,
    loai_ps VARCHAR(24),
    ws_id0 VARCHAR(3),
    rowid_voucherregister VARCHAR(16) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    receiptbranchcode VARCHAR(3),
    receiptwarehouseid INT,
    receiptitemid INT,
    receiptquantity NUMERIC(16,5) NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    employeeid INT,
    warehouseid INT,
    taxcode VARCHAR(24),
    rowid_docprocess VARCHAR(16),
    docprocessid VARCHAR(16),
    ismultibills SMALLINT NOT NULL,
    einvoicestatus SMALLINT NOT NULL,
    einvoicedate DATE,
    einvoiceno VARCHAR(20),
    transactionid VARCHAR(128),
    reservationcode VARCHAR(50),
    einvoice_stt VARCHAR(16),
    einvoicecustomfield VARCHAR(128),
    einvoice_taxauthoritycode VARCHAR(128),
    customerid INT,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    taxregno VARCHAR(18),
    taxregname VARCHAR(192),
    atchdocdate DATE,
    atchdocno VARCHAR(20),
    atchdocformno VARCHAR(16),
    atchdocserialno VARCHAR(20),
    totalquantity NUMERIC(16,5) NOT NULL,
    isreturnmaterialcalc SMALLINT NOT NULL,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    customflags INT,
    docbookingid INT,
    vndexchangerate NUMERIC(15,5),
    vndtotalamount0 NUMERIC(18,2),
    vndtotalamount3 NUMERIC(18,2),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME,
    timestamp VARBINARY(MAX) NOT NULL,
    isolddatavat INT,
    einvoicecustomfield1 VARCHAR(128),
    transporterid INT,
    contractdate DATE,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    priorworkprocessid INT,
    workprocessid INT,
    notefactorid INT,
    bizdocid_itr VARCHAR(16) NOT NULL,
    shipvia VARCHAR(192) NOT NULL,
    tel VARCHAR(48) NOT NULL,
    approvalstatus VARCHAR(16),
    stt_ito VARCHAR(16) NOT NULL,
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    saleschannelid INT,
    internalcommandno VARCHAR(50) NOT NULL,
    internalcommandsubject VARCHAR(128) NOT NULL,
    transportcontractcode VARCHAR(50) NOT NULL,
    transport VARCHAR(50),
    esignlayoutname VARCHAR(64) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    idcardtype VARCHAR(24) NOT NULL,
    einvoicebatchid INT,
    buyerbudgetcode VARCHAR(7),
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Kho & Vật tư] b30accdocitem1: Chi tiết Phiếu nhập kho vật tư, thành phẩm
CREATE TABLE dbo.b30accdocitem1 (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    rowid_rc VARCHAR(16) NOT NULL,
    bizdocid_rc VARCHAR(16),
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    statsdocid_rm VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    warehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    outsideaccount VARCHAR(24) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    description VARCHAR(192),
    rowtype VARCHAR(24) NOT NULL,
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    rowid_itr VARCHAR(16) NOT NULL,
    rowid_rm VARCHAR(16) NOT NULL,
    rowid_wo VARCHAR(16) NOT NULL,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b30accdocitem2: Chi tiết Phiếu xuất kho vật tư, xuất sản xuất
CREATE TABLE dbo.b30accdocitem2 (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    statsdocid_md VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    warehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    outsideaccount VARCHAR(24) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    description VARCHAR(192),
    rowtype VARCHAR(24) NOT NULL,
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    rowid_io VARCHAR(16) NOT NULL,
    rowid_md VARCHAR(16) NOT NULL,
    bizdocid_io VARCHAR(16),
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    stt_ita VARCHAR(16) NOT NULL,
    rowid_wo VARCHAR(16) NOT NULL,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b30accdocitem3: Chi tiết Phiếu điều chuyển kho nội bộ
CREATE TABLE dbo.b30accdocitem3 (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    warehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    customerid INT,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    requestquantity NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    outsideaccount VARCHAR(24) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    description VARCHAR(192),
    rowtype VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    priorworkprocessid INT,
    workprocessid INT,
    notefactorid INT,
    rowid_itr VARCHAR(16) NOT NULL,
    spec VARCHAR(192) NOT NULL,
    receiptwarehouseid INT,
    receiptbranchcode VARCHAR(3),
    rowid_ito VARCHAR(16) NOT NULL,
    statsdocid_md VARCHAR(16),
    rowid_md VARCHAR(16),
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b30openinventory: Số dư Tồn kho đầu kỳ theo năm tài chính, kho hàng và vật tư
CREATE TABLE dbo.b30openinventory (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    inventoryid VARCHAR(16) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(16) NOT NULL,
    warehouseid INT,
    itemid INT NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id, branchcode, fiscalyear),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b30stockledger: Sổ chi tiết Nhập - Xuất - Tồn kho (ghi nhận từng dòng phát sinh nhập/xuất theo chứng từ)
CREATE TABLE dbo.b30stockledger (
    datatype VARCHAR(8) NOT NULL,
    id INT NOT NULL,
    branchcode CHAR(3) NOT NULL,
    fiscalyear VARCHAR(16) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    currencycode VARCHAR(3),
    exchangerate NUMERIC(15,5) NOT NULL,
    docno VARCHAR(20) NOT NULL,
    description VARCHAR(192),
    transcode VARCHAR(24) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    warehouseid INT,
    receiptwarehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitprice NUMERIC(18,5) NOT NULL,
    originalunitprice NUMERIC(18,5) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount2 NUMERIC(18,2) NOT NULL,
    originalamount2 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount4 NUMERIC(18,2) NOT NULL,
    originalamount4 NUMERIC(18,2) NOT NULL,
    amount5 NUMERIC(18,2) NOT NULL,
    originalamount5 NUMERIC(18,2) NOT NULL,
    amount6 NUMERIC(18,2) NOT NULL,
    originalamount6 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount10 NUMERIC(18,2) NOT NULL,
    originalamount10 NUMERIC(18,2) NOT NULL,
    amount11 NUMERIC(18,2) NOT NULL,
    originalamount11 NUMERIC(18,2) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    debitaccount2 VARCHAR(24) NOT NULL,
    creditaccount2 VARCHAR(24) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    debitaccount4 VARCHAR(24),
    creditaccount4 VARCHAR(24),
    debitaccount5 VARCHAR(24),
    creditaccount5 VARCHAR(24),
    debitaccount6 VARCHAR(24),
    creditaccount6 VARCHAR(24),
    debitaccount10 VARCHAR(24),
    creditaccount10 VARCHAR(24),
    debitaccount11 VARCHAR(24),
    creditaccount11 VARCHAR(24),
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4),
    excisetaxrate NUMERIC(8,4) NOT NULL,
    envtaxlevel NUMERIC(18,2) NOT NULL,
    customerid INT,
    deptid INT,
    expensecatgid INT,
    productid INT,
    workprocessid INT,
    costcentreid INT,
    employeeid INT,
    jobid INT,
    territoryid INT,
    saleschannelid INT,
    bizdocid_po VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    statsdocid_wo VARCHAR(16),
    rowid_po VARCHAR(16) NOT NULL,
    rowid_so VARCHAR(16) NOT NULL,
    rowid_ito VARCHAR(16) NOT NULL,
    rowid_itr VARCHAR(16) NOT NULL,
    rowid_md VARCHAR(16) NOT NULL,
    rowid_pricetable VARCHAR(16) NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    stt_hbtl VARCHAR(16) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    loai_ps VARCHAR(24),
    receiptbranchcode VARCHAR(3),
    builtinorder INT NOT NULL,
    docstatus SMALLINT,
    unitcost0 NUMERIC(18,5),
    originalunitcost0 NUMERIC(18,5),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Kho & Vật tư] b30currentinventory: Bảng Tồn kho tức thời hiện tại theo từng kho và vật tư
CREATE TABLE dbo.b30currentinventory (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    inventoryid VARCHAR(44) NOT NULL,
    branchcode CHAR(3) NOT NULL,
    fiscalyear VARCHAR(16) NOT NULL,
    warehouseid INT,
    itemid INT,
    quantity NUMERIC(16,5) NOT NULL,
    averageunitcost NUMERIC(18,5),
    amount NUMERIC(18,2),
    PRIMARY KEY (id, branchcode, fiscalyear),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Mua hàng & Bán hàng] b20customerclass: Phân nhóm khách hàng / nhà cung cấp
CREATE TABLE dbo.b20customerclass (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(192) NOT NULL,
    name2 VARCHAR(192) NOT NULL,
    isclassofallcustomer BIT NOT NULL,
    comment VARCHAR(254) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    modifiedby INT NOT NULL,
    createdat DATETIME,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [Mua hàng & Bán hàng] b20customer: Danh mục Đối tượng (Khách hàng, Nhà cung cấp, Đối tác)
CREATE TABLE dbo.b20customer (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(192) NOT NULL,
    name2 VARCHAR(192) NOT NULL,
    address VARCHAR(192) NOT NULL,
    billingaddress VARCHAR(192) NOT NULL,
    person VARCHAR(64) NOT NULL,
    persontel VARCHAR(48) NOT NULL,
    tel VARCHAR(48) NOT NULL,
    fax VARCHAR(48) NOT NULL,
    email VARCHAR(48) NOT NULL,
    bankaccountno VARCHAR(48) NOT NULL,
    bankname VARCHAR(192) NOT NULL,
    taxregno VARCHAR(18) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    idcarddate DATE,
    idcardplace VARCHAR(24) NOT NULL,
    birthday DATE,
    customertype SMALLINT NOT NULL,
    customerfileno VARCHAR(10),
    shortname VARCHAR(48) NOT NULL,
    becomeleaddate DATE,
    sourceleadcode VARCHAR(24) NOT NULL,
    becomecustomerdate DATE,
    iscustomer BIT NOT NULL,
    notes VARCHAR(128) NOT NULL,
    country VARCHAR(64) NOT NULL,
    mobile VARCHAR(50) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    mailchimp_issync SMALLINT NOT NULL,
    employeeid_salesman INT,
    customerstatusid INT,
    duedatedefault INT NOT NULL,
    sourcedata VARCHAR(24) NOT NULL,
    sourceid VARCHAR(24) NOT NULL,
    cuscurrencycode VARCHAR(3) NOT NULL,
    isdebtbycontract SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _p_checksum VARBINARY(MAX),
    _p_checksumdate DATETIME,
    _p_md5hash VARBINARY(MAX),
    _parentid0 INT,
    passportal VARCHAR(50),
    territoryid INT,
    periodpaymentid INT,
    customerlevelid INT,
    itemcatgid INT,
    isusingduepayment SMALLINT NOT NULL,
    saleschannelid INT,
    ownername VARCHAR(64) NOT NULL,
    ownertitle VARCHAR(64) NOT NULL,
    buyerbudgetcode VARCHAR(7),
    issyncchannel BIT NOT NULL,
    issyncfromchannel BIT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (territoryid) REFERENCES dbo.b20territory(id),
    FOREIGN KEY (saleschannelid) REFERENCES dbo.b20saleschannel(id)
);

-- [Mua hàng & Bán hàng] b20contact: Danh bạ Người liên hệ tại khách hàng / nhà cung cấp
CREATE TABLE dbo.b20contact (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    gender VARCHAR(24) NOT NULL,
    address VARCHAR(126) NOT NULL,
    tel VARCHAR(64) NOT NULL,
    fax VARCHAR(64) NOT NULL,
    email VARCHAR(64) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    idcarddate DATE,
    idcardplace VARCHAR(24) NOT NULL,
    birthday DATE,
    comment VARCHAR(640) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    mailchimp_issync SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    modifiedby INT NOT NULL,
    createdat DATETIME,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [Mua hàng & Bán hàng] b20territory: Danh mục Khu vực địa lý / Thị trường tiêu thụ
CREATE TABLE dbo.b20territory (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    shortname VARCHAR(48) NOT NULL,
    range SMALLINT NOT NULL,
    currencycode VARCHAR(24) NOT NULL,
    acceptedcurrencylist VARCHAR(128) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    PRIMARY KEY (id)
);

-- [Mua hàng & Bán hàng] b20saleschannel: Danh mục Kênh bán hàng (B2B, Đại lý, Bán lẻ, Online)
CREATE TABLE dbo.b20saleschannel (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64),
    name2 VARCHAR(64),
    shortname VARCHAR(48),
    description VARCHAR(192),
    isactive BIT NOT NULL,
    createdby INT,
    createdat DATETIME,
    modifiedby INT,
    modifiedat DATETIME,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [Mua hàng & Bán hàng] b20ordertype: Danh mục Loại đơn hàng / Hợp đồng
CREATE TABLE dbo.b20ordertype (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(128) NOT NULL,
    name2 VARCHAR(128),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [Mua hàng & Bán hàng] b30bizdocpo: Bảng Header Đơn đặt hàng mua (Purchase Order - PO)
CREATE TABLE dbo.b30bizdocpo (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    bizdocid VARCHAR(16) NOT NULL,
    parentbizdocid VARCHAR(16) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(32) NOT NULL,
    description VARCHAR(254) NOT NULL,
    contactperson VARCHAR(128) NOT NULL,
    address VARCHAR(192) NOT NULL,
    deptid INT,
    transcode VARCHAR(24) NOT NULL,
    multiplefile VARBINARY(MAX),
    currencycode VARCHAR(3),
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    freighttermscode VARCHAR(96) NOT NULL,
    paymenttermscode VARCHAR(24) NOT NULL,
    shipviacode VARCHAR(24) NOT NULL,
    portofloading VARCHAR(96) NOT NULL,
    fobpointcode VARCHAR(24) NOT NULL,
    docstatus SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    handoverdate DATE,
    finisheddate DATETIME,
    confirmeddate DATE,
    estimatedcompletiondate DATE,
    effectivedate DATETIME,
    issinglerowindetail SMALLINT NOT NULL,
    loanamount NUMERIC(18,2) NOT NULL,
    loanoriginalamount NUMERIC(18,2) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    bizdocid_lc VARCHAR(16) NOT NULL,
    bizdocid_cr VARCHAR(16) NOT NULL,
    bizdocid_pq VARCHAR(16) NOT NULL,
    bizdocid_prs VARCHAR(16) NOT NULL,
    loancontracttype VARCHAR(1) NOT NULL,
    transtype VARCHAR(24) NOT NULL,
    discountrate NUMERIC(8,4) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    conditionpayment VARCHAR(196) NOT NULL,
    conditionwarranty VARCHAR(196) NOT NULL,
    conditionother VARCHAR(196) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    closed SMALLINT NOT NULL,
    finished SMALLINT NOT NULL,
    ws_id0 CHAR(3),
    rowid_docprocess VARCHAR(16),
    docprocessid VARCHAR(16),
    discounttypecode VARCHAR(24) NOT NULL,
    discountpromocode VARCHAR(24) NOT NULL,
    isgoldenhour INT NOT NULL,
    isweekly INT NOT NULL,
    daysofyear INT NOT NULL,
    rowid_mobile VARCHAR(16),
    ordertypeid INT,
    isdataimported SMALLINT,
    customerid INT,
    employeeid INT,
    employeeid2 INT,
    warehouseid INT,
    discountpolicy VARCHAR(192),
    businessterm VARCHAR(192),
    employeeid_purchase INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    contactid INT,
    territoryid INT,
    itemcatgid INT,
    costcentreid INT,
    bizdocid_rpa VARCHAR(16) NOT NULL,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    iswpsend SMALLINT NOT NULL,
    wpstatus SMALLINT NOT NULL,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Mua hàng & Bán hàng] b30bizdocdetailpo: Chi tiết mặt hàng trên Đơn đặt hàng mua (PO Detail)
CREATE TABLE dbo.b30bizdocdetailpo (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    bizdocid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docdate DATE NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    parentrowid VARCHAR(16),
    itemid INT,
    description VARCHAR(254) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    spec VARCHAR(192),
    estimatedtimedelivery DATETIME,
    quantity NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    equivalentquantity VARCHAR(24) NOT NULL,
    transferedquantity NUMERIC(16,5) NOT NULL,
    remark VARCHAR(1000) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    warehouseid INT,
    bizdocid_so VARCHAR(16) NOT NULL,
    statsdocid_wo VARCHAR(16),
    rowid_ap VARCHAR(16),
    rowid_rpa VARCHAR(16) NOT NULL,
    bizdocid_prs VARCHAR(16) NOT NULL,
    customerid INT,
    jobid INT,
    costcentreid INT,
    allocationitemid INT,
    allocationcoeff NUMERIC(18,2) NOT NULL,
    allocationquantity NUMERIC(16,5) NOT NULL,
    closed SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Mua hàng & Bán hàng] b30bizdocso: Bảng Header Đơn đặt hàng bán (Sales Order - SO)
CREATE TABLE dbo.b30bizdocso (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    bizdocid VARCHAR(16) NOT NULL,
    parentbizdocid VARCHAR(16) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(32) NOT NULL,
    description VARCHAR(254) NOT NULL,
    contactperson VARCHAR(128) NOT NULL,
    address VARCHAR(192) NOT NULL,
    deptid INT,
    transcode VARCHAR(24) NOT NULL,
    multiplefile VARBINARY(MAX),
    currencycode VARCHAR(3),
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    freighttermscode VARCHAR(96) NOT NULL,
    paymenttermscode VARCHAR(24) NOT NULL,
    shipviacode VARCHAR(24) NOT NULL,
    portofloading VARCHAR(96) NOT NULL,
    fobpointcode VARCHAR(24) NOT NULL,
    docstatus SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    handoverdate DATE,
    finisheddate DATETIME,
    confirmeddate DATE,
    estimatedcompletiondate DATE,
    effectivedate DATETIME,
    issinglerowindetail SMALLINT NOT NULL,
    loanamount NUMERIC(18,2) NOT NULL,
    loanoriginalamount NUMERIC(18,2) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    bizdocid_lc VARCHAR(16) NOT NULL,
    bizdocid_cr VARCHAR(16) NOT NULL,
    bizdocid_c2 VARCHAR(16) NOT NULL,
    loancontracttype VARCHAR(1) NOT NULL,
    transtype VARCHAR(24) NOT NULL,
    discountrate NUMERIC(8,4) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    conditionpayment VARCHAR(196) NOT NULL,
    conditionwarranty VARCHAR(196) NOT NULL,
    conditionother VARCHAR(196) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    closed SMALLINT NOT NULL,
    finished SMALLINT NOT NULL,
    ws_id0 CHAR(3),
    rowid_docprocess VARCHAR(16),
    docprocessid VARCHAR(16),
    discounttypecode VARCHAR(24) NOT NULL,
    discountpromocode VARCHAR(24) NOT NULL,
    isgoldenhour INT NOT NULL,
    isweekly INT NOT NULL,
    daysofyear INT NOT NULL,
    rowid_mobile VARCHAR(16),
    ordertypeid INT,
    isdataimported SMALLINT,
    customerid INT,
    employeeid INT,
    employeeid2 INT,
    warehouseid INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    contactid INT,
    territoryid INT,
    itemcatgid INT,
    costcentreid INT,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    ismobiledoc SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    tradeterms VARCHAR(512) NOT NULL,
    saleschannelid INT,
    businessterm VARCHAR(512),
    discountpolicy VARCHAR(512),
    ishold SMALLINT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    channelorderid BIGINT,
    channelordercode VARCHAR(64),
    channelsource VARCHAR(64),
    shippingcarrier VARCHAR(128),
    trackingnumber VARCHAR(128),
    issyncfromchannel BIT,
    issynctochannel BIT,
    shippingfee NUMERIC,
    ifrstranstypecode VARCHAR(24) NOT NULL,
    discountdate DATE,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Mua hàng & Bán hàng] b30bizdocdetailso: Chi tiết mặt hàng trên Đơn đặt hàng bán (SO Detail)
CREATE TABLE dbo.b30bizdocdetailso (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    bizdocid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docdate DATE NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    parentrowid VARCHAR(16),
    itemid INT,
    description VARCHAR(254) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    estimatedtimedelivery DATETIME,
    quantity NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    equivalentquantity VARCHAR(24) NOT NULL,
    transferedquantity NUMERIC(16,5) NOT NULL,
    remark VARCHAR(1000) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    warehouseid INT,
    bizdocid_so VARCHAR(16) NOT NULL,
    statsdocid_wo VARCHAR(16),
    rowid_price VARCHAR(16) NOT NULL,
    mfgleadtime SMALLINT NOT NULL,
    customerid INT,
    closed SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    crmtransid VARCHAR(16) NOT NULL,
    jobid INT,
    costcentreid INT,
    branchcode VARCHAR(3) NOT NULL,
    periodquantity SMALLINT NOT NULL,
    periodtype VARCHAR(24) NOT NULL,
    invoiceissuetype VARCHAR(24) NOT NULL,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Mua hàng & Bán hàng] b30accdocpurchase: Bảng Header Hóa đơn / Chứng từ Mua hàng nhập kho (PM, PN)
CREATE TABLE dbo.b30accdocpurchase (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    ma_nvu CHAR(1) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(20) NOT NULL,
    docbookingno VARCHAR(20),
    docserialno VARCHAR(20),
    person VARCHAR(192) NOT NULL,
    address VARCHAR(192) NOT NULL,
    description VARCHAR(192) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    docstatus SMALLINT NOT NULL,
    posted SMALLINT NOT NULL,
    postgl SMALLINT NOT NULL,
    postsl SMALLINT NOT NULL,
    loai_ps VARCHAR(24),
    ws_id0 VARCHAR(3),
    rowid_voucherregister VARCHAR(16) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount4 NUMERIC(18,2) NOT NULL,
    totalamount4 NUMERIC(18,2) NOT NULL,
    totaloriginalamount5 NUMERIC(18,2) NOT NULL,
    totalamount5 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    discountrate NUMERIC(8,4) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    employeeid INT,
    warehouseid INT,
    taxcode VARCHAR(24),
    rowid_docprocess VARCHAR(16),
    docprocessid VARCHAR(16),
    ismultibills SMALLINT NOT NULL,
    costallocmethod SMALLINT,
    einvoicestatus SMALLINT NOT NULL,
    einvoicedate DATE,
    einvoiceno VARCHAR(20),
    transactionid VARCHAR(128),
    reservationcode VARCHAR(50),
    einvoice_stt VARCHAR(16),
    einvoicecustomfield VARCHAR(128),
    einvoicecustomfield1 VARCHAR(128),
    customflags INT,
    customerid INT,
    totalquantity NUMERIC(16,5) NOT NULL,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    docbookingid INT,
    vndexchangerate NUMERIC(15,5),
    vndtotalamount0 NUMERIC(18,2),
    vndtotalamount3 NUMERIC(18,2),
    einvoice_taxauthoritycode VARCHAR(128),
    invoiceid VARCHAR(64) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    isolddatavat INT,
    einvoicedescription VARCHAR(512),
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    contactperson VARCHAR(128) NOT NULL,
    contactperson1 VARCHAR(128) NOT NULL,
    attacheddoc VARCHAR(128),
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    einvoiceemail VARCHAR(256),
    idcardno VARCHAR(24) NOT NULL,
    idcardtype VARCHAR(24) NOT NULL,
    einvoicebatchid INT,
    buyerbudgetcode VARCHAR(7),
    paymentmethod VARCHAR(16),
    taxregaddress VARCHAR(192),
    invoicetype SMALLINT,
    voucherregister VARCHAR(20),
    bookingcustomsamount NUMERIC(18,2) NOT NULL,
    taxablecustomsamount NUMERIC(18,2) NOT NULL,
    customsallocmethod SMALLINT,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Mua hàng & Bán hàng] b30accdocpurchase1: Chi tiết mặt hàng trên Hóa đơn / Phiếu nhập mua hàng
CREATE TABLE dbo.b30accdocpurchase1 (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    productid INT,
    rowid_pricetable VARCHAR(16) NOT NULL,
    expensecatgid INT,
    deptid INT,
    warehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    debitaccount4 VARCHAR(24) NOT NULL,
    creditaccount4 VARCHAR(24) NOT NULL,
    originalamount4 NUMERIC(18,2) NOT NULL,
    amount4 NUMERIC(18,2) NOT NULL,
    discountrate NUMERIC(8,4) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    debitaccount5 VARCHAR(24) NOT NULL,
    creditaccount5 VARCHAR(24) NOT NULL,
    originalamount5 NUMERIC(18,2) NOT NULL,
    amount5 NUMERIC(18,2) NOT NULL,
    excisetaxrate NUMERIC(8,4) NOT NULL,
    debitaccount6 VARCHAR(24) NOT NULL,
    creditaccount6 VARCHAR(24) NOT NULL,
    originalamount6 NUMERIC(18,2) NOT NULL,
    amount6 NUMERIC(18,2) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    envtaxlevel NUMERIC(18,2) NOT NULL,
    debitaccount10 VARCHAR(24) NOT NULL,
    creditaccount10 VARCHAR(24) NOT NULL,
    originalamount10 NUMERIC(18,2) NOT NULL,
    amount10 NUMERIC(18,2) NOT NULL,
    costallocamount NUMERIC(18,2),
    costallocquantity NUMERIC(16,5),
    costallocweight NUMERIC(18,4),
    outsideaccount VARCHAR(24) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    description VARCHAR(512),
    rowtype VARCHAR(24) NOT NULL,
    statsdocid_wo VARCHAR(16),
    customerid INT,
    deliveryaccount VARCHAR(24) NOT NULL,
    rowid_po VARCHAR(16),
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    atchinvoiceno VARCHAR(20) NOT NULL,
    atchtaxcode VARCHAR(4) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    bizdocid_rc VARCHAR(16),
    rowid_rc VARCHAR(16),
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    envtaxrate NUMERIC(8,4) NOT NULL,
    isnotdeduction INT NOT NULL,
    notefactorid INT,
    atchdocorder SMALLINT,
    atchdocitemname VARCHAR(192) NOT NULL,
    importtaxrate NUMERIC(8,4) NOT NULL,
    originaltaxableamount NUMERIC(18,2) NOT NULL,
    taxableamount NUMERIC(18,2) NOT NULL,
    customsexchangerate NUMERIC(15,5) NOT NULL,
    isedit SMALLINT,
    atchdocdate DATE,
    atchdocno VARCHAR(20) NOT NULL,
    atchdocformno VARCHAR(16) NOT NULL,
    atchdocserialno VARCHAR(20) NOT NULL,
    taxregname VARCHAR(192) NOT NULL,
    taxregno VARCHAR(18) NOT NULL,
    einvoicelink VARCHAR(256),
    einvoicekey VARCHAR(64),
    duedate SMALLINT NOT NULL,
    originaltaxableamount0 NUMERIC(18,2),
    taxableamount0 NUMERIC(18,2),
    originalbookingcustomsamount NUMERIC(18,2),
    bookingcustomsamount NUMERIC(18,2),
    originaltaxablecustomsamount NUMERIC(18,2),
    taxablecustomsamount NUMERIC(18,2),
    originaldeductionamount5 NUMERIC(18,2),
    deductionamount5 NUMERIC(18,2),
    originalamount50 NUMERIC(18,2),
    amount50 NUMERIC(18,2),
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Mua hàng & Bán hàng] b30accdocsales: Bảng Header Hóa đơn Bán hàng / Doanh thu (HD)
CREATE TABLE dbo.b30accdocsales (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    ma_nvu CHAR(1) NOT NULL,
    docdate DATE NOT NULL,
    docno VARCHAR(20) NOT NULL,
    docbookingno VARCHAR(20),
    docserialno VARCHAR(20),
    person VARCHAR(192) NOT NULL,
    address VARCHAR(192) NOT NULL,
    description VARCHAR(192) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    exchangeratetype SMALLINT NOT NULL,
    duedate SMALLINT NOT NULL,
    docstatus SMALLINT NOT NULL,
    posted SMALLINT NOT NULL,
    postgl SMALLINT NOT NULL,
    postsl SMALLINT NOT NULL,
    loai_ps VARCHAR(24),
    ws_id0 VARCHAR(3),
    rowid_voucherregister VARCHAR(16) NOT NULL,
    totaloriginalamount0 NUMERIC(18,2) NOT NULL,
    totalamount0 NUMERIC(18,2) NOT NULL,
    totaloriginalamount3 NUMERIC(18,2) NOT NULL,
    totalamount3 NUMERIC(18,2) NOT NULL,
    totaloriginalamount4 NUMERIC(18,2) NOT NULL,
    totalamount4 NUMERIC(18,2) NOT NULL,
    totaloriginalamount NUMERIC(18,2) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16),
    statsdocid_wo VARCHAR(16),
    productid INT,
    expensecatgid INT,
    deptid INT,
    employeeid INT,
    warehouseid INT,
    taxcode VARCHAR(24),
    rowid_docprocess VARCHAR(16),
    docprocessid VARCHAR(16),
    ismultibills SMALLINT NOT NULL,
    discountrate NUMERIC(15,5) NOT NULL,
    portofloading VARCHAR(96) NOT NULL,
    portofdischarge VARCHAR(96) NOT NULL,
    billofladingno VARCHAR(48) NOT NULL,
    containerno VARCHAR(48) NOT NULL,
    carriercompanyname VARCHAR(96) NOT NULL,
    platenumber VARCHAR(16) NOT NULL,
    einvoicestatus SMALLINT NOT NULL,
    einvoicedate DATE,
    einvoiceno VARCHAR(20),
    transactionid VARCHAR(128),
    reservationcode VARCHAR(50),
    einvoice_stt VARCHAR(16),
    einvoicecustomfield VARCHAR(128),
    einvoicecustomfield1 VARCHAR(128),
    customflags INT,
    customerid INT,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    taxregno VARCHAR(18),
    taxregname VARCHAR(192),
    atchdocdate DATE,
    atchdocno VARCHAR(20),
    atchdocformno VARCHAR(16),
    totalquantity NUMERIC(16,5) NOT NULL,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    docbookingid INT,
    vndexchangerate NUMERIC(15,5),
    vndtotalamount0 NUMERIC(18,2),
    vndtotalamount3 NUMERIC(18,2),
    einvoice_taxauthoritycode VARCHAR(128),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    isolddatavat INT,
    totaloriginalamount11 NUMERIC(18,2) NOT NULL,
    totalamount11 NUMERIC(18,2) NOT NULL,
    einvoicedescription VARCHAR(512),
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    saleschannelid INT,
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    einvoiceemail VARCHAR(256),
    esignlayoutname VARCHAR(64) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    idcardtype VARCHAR(24) NOT NULL,
    taxregaddress VARCHAR(192),
    einvoicelink VARCHAR(256),
    einvoicekey VARCHAR(64),
    buyerbudgetcode VARCHAR(7),
    paymentmethod VARCHAR(16),
    discountamount NUMERIC(18,2) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    costallocmethod VARCHAR(24) NOT NULL,
    einvoicebatchid INT,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Mua hàng & Bán hàng] b30accdocsales1: Chi tiết mặt hàng bán ra trên Hóa đơn bán hàng (số lượng, đơn giá, giá vốn, doanh thu, thuế)
CREATE TABLE dbo.b30accdocsales1 (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    stt VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT,
    docgroup CHAR(1) NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(24) NOT NULL,
    creditaccount VARCHAR(24) NOT NULL,
    debitaccount2 VARCHAR(24) NOT NULL,
    creditaccount2 VARCHAR(24) NOT NULL,
    bizdocid_po VARCHAR(16),
    bizdocid_so VARCHAR(16) NOT NULL,
    productid INT,
    rowid_pricetable VARCHAR(16) NOT NULL,
    expensecatgid INT,
    deptid INT,
    warehouseid INT,
    itemid INT,
    unit VARCHAR(8) NOT NULL,
    bookingexchangerate NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    originalunitcost NUMERIC(18,5) NOT NULL,
    unitcost NUMERIC(18,5) NOT NULL,
    originalunitprice NUMERIC(18,5) NOT NULL,
    unitprice NUMERIC(18,5) NOT NULL,
    originalamount NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    originalamount2 NUMERIC(18,2) NOT NULL,
    amount2 NUMERIC(18,2) NOT NULL,
    taxcode VARCHAR(24),
    taxrate NUMERIC(8,4) NOT NULL,
    debitaccount3 VARCHAR(24) NOT NULL,
    creditaccount3 VARCHAR(24) NOT NULL,
    originalamount3 NUMERIC(18,2) NOT NULL,
    amount3 NUMERIC(18,2) NOT NULL,
    debitaccount4 VARCHAR(24) NOT NULL,
    creditaccount4 VARCHAR(24) NOT NULL,
    originalamount4 NUMERIC(18,2) NOT NULL,
    amount4 NUMERIC(18,2) NOT NULL,
    excisetaxrate NUMERIC(8,4) NOT NULL,
    excisetaxrate2 NUMERIC(8,4) NOT NULL,
    debitaccount6 VARCHAR(24) NOT NULL,
    creditaccount6 VARCHAR(24) NOT NULL,
    originalamount6 NUMERIC(18,2) NOT NULL,
    amount6 NUMERIC(18,2) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    originalamount9 NUMERIC(18,2) NOT NULL,
    amount9 NUMERIC(18,2) NOT NULL,
    envtaxlevel NUMERIC(18,2) NOT NULL,
    debitaccount10 VARCHAR(24) NOT NULL,
    creditaccount10 VARCHAR(24) NOT NULL,
    originalamount10 NUMERIC(18,2) NOT NULL,
    amount10 NUMERIC(18,2) NOT NULL,
    debitaccount11 VARCHAR(24) NOT NULL,
    creditaccount11 VARCHAR(24) NOT NULL,
    originalamount11 NUMERIC(18,2) NOT NULL,
    amount11 NUMERIC(18,2) NOT NULL,
    outsideaccount VARCHAR(24) NOT NULL,
    discountrate NUMERIC(8,4) NOT NULL,
    originaldiscountamount NUMERIC(18,2) NOT NULL,
    discountamount NUMERIC(18,2) NOT NULL,
    gia_tb_tt SMALLINT NOT NULL,
    rowid_so VARCHAR(16) NOT NULL,
    stt_lo_vt VARCHAR(16) NOT NULL,
    description VARCHAR(512),
    rowtype VARCHAR(24) NOT NULL,
    customerid INT,
    stt_hbtl VARCHAR(16) NOT NULL,
    employeeid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    vndamount2 NUMERIC(18,2),
    vndamount3 NUMERIC(18,2),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    rowid_io VARCHAR(16) NOT NULL,
    bizdocid_io VARCHAR(16),
    itemkind VARCHAR(24) NOT NULL,
    jobid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    envtaxrate NUMERIC(8,4) NOT NULL,
    notefactorid INT,
    saleschannelid INT,
    PRIMARY KEY (id, branchcode, docdate),
    FOREIGN KEY (warehouseid) REFERENCES dbo.b20warehouse(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [Mua hàng & Bán hàng] b30duedocpurchase: Sổ theo dõi Công nợ Phải trả nhà cung cấp theo từng hóa đơn và hạn thanh toán
CREATE TABLE dbo.b30duedocpurchase (
    id INT NOT NULL,
    stt VARCHAR(16) NOT NULL,
    stt_cd_htt VARCHAR(16) NOT NULL,
    rowid_sourcedoc VARCHAR(16) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docdate DATE,
    docno VARCHAR(32) NOT NULL,
    docdate0 DATE,
    docno0 VARCHAR(32) NOT NULL,
    atchdocdate DATE,
    atchdocno VARCHAR(20) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    description VARCHAR(512),
    account VARCHAR(24) NOT NULL,
    customerid INT,
    duedate INT NOT NULL,
    originaldueamount NUMERIC(18,2) NOT NULL,
    dueamount NUMERIC(18,2) NOT NULL,
    originalpaidamount NUMERIC(18,2) NOT NULL,
    paidamount NUMERIC(18,2) NOT NULL,
    originalopenpaidamount NUMERIC(18,2) NOT NULL,
    openpaidamount NUMERIC(18,2) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    isopendue SMALLINT NOT NULL,
    isreverse SMALLINT NOT NULL,
    employeeid INT,
    productid INT,
    bizdocid_lc VARCHAR(16) NOT NULL,
    bizdocid_po VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    deptid INT,
    expensecatgid INT,
    cashflowid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    jobid INT,
    loai_ps VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id, branchcode),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id)
);

-- [Mua hàng & Bán hàng] b30duedocsales: Sổ theo dõi Công nợ Phải thu khách hàng theo từng hóa đơn và hạn thanh toán
CREATE TABLE dbo.b30duedocsales (
    id INT NOT NULL,
    stt VARCHAR(16) NOT NULL,
    stt_cd_htt VARCHAR(16) NOT NULL,
    rowid_sourcedoc VARCHAR(16) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docdate DATE,
    docno VARCHAR(32) NOT NULL,
    docdate0 DATE,
    docno0 VARCHAR(32) NOT NULL,
    atchdocdate DATE,
    atchdocno VARCHAR(20) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    description VARCHAR(512),
    account VARCHAR(24) NOT NULL,
    customerid INT,
    duedate INT NOT NULL,
    originaldueamount NUMERIC(18,2) NOT NULL,
    dueamount NUMERIC(18,2) NOT NULL,
    originalpaidamount NUMERIC(18,2) NOT NULL,
    paidamount NUMERIC(18,2) NOT NULL,
    originalopenpaidamount NUMERIC(18,2) NOT NULL,
    openpaidamount NUMERIC(18,2) NOT NULL,
    currencycode VARCHAR(3) NOT NULL,
    exchangerate NUMERIC(15,5) NOT NULL,
    isopendue SMALLINT NOT NULL,
    isreverse SMALLINT NOT NULL,
    employeeid INT,
    productid INT,
    bizdocid_lc VARCHAR(16) NOT NULL,
    bizdocid_po VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    deptid INT,
    expensecatgid INT,
    cashflowid INT,
    territoryid INT,
    costcentreid INT,
    workprocessid INT,
    notefactorid INT,
    jobid INT,
    loai_ps VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id, branchcode),
    FOREIGN KEY (customerid) REFERENCES dbo.b20customer(id)
);

-- [TSCĐ & Sản xuất] b20asset: Danh mục Tài sản cố định và Công cụ dụng cụ
CREATE TABLE dbo.b20asset (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode CHAR(3) NOT NULL,
    code VARCHAR(24),
    name VARCHAR(192) NOT NULL,
    name2 VARCHAR(192) NOT NULL,
    type SMALLINT NOT NULL,
    deprmethod SMALLINT NOT NULL,
    cardno VARCHAR(24) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    madein VARCHAR(64) NOT NULL,
    madeyear SMALLINT NOT NULL,
    capacity VARCHAR(64) NOT NULL,
    firstdeprdate DATE,
    firstuseddate DATE,
    suspenddate DATE,
    suspendid INT,
    usefulyear SMALLINT NOT NULL,
    usefulmonth INT NOT NULL,
    assetfuncid INT,
    assetaccount VARCHAR(24) NOT NULL,
    comment VARCHAR(192) NOT NULL,
    standbyfordisposal DATE,
    allocatebycapacity SMALLINT NOT NULL,
    startwarrantydate DATE,
    endwarrantydate DATE,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b20assettranstype: Danh mục Loại nghiệp vụ tăng/giảm/khấu hao tài sản
CREATE TABLE dbo.b20assettranstype (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name_english VARCHAR(64),
    name_japanese VARCHAR(64),
    name_chinese VARCHAR(64),
    name_korean VARCHAR(64),
    name_custom VARCHAR(64),
    assettransid INT,
    usingdeptid SMALLINT NOT NULL,
    usingemployeeid SMALLINT NOT NULL,
    usingequityid SMALLINT NOT NULL,
    usingdeprdebitaccount SMALLINT NOT NULL,
    usingdeprcreditaccount SMALLINT NOT NULL,
    usingexpensecatgid SMALLINT NOT NULL,
    usingproductid SMALLINT NOT NULL,
    usingquantity SMALLINT NOT NULL,
    usingoriginalcost SMALLINT NOT NULL,
    usingdepreciation SMALLINT NOT NULL,
    usingusefulmonth SMALLINT NOT NULL,
    usingdeprallocationrate SMALLINT NOT NULL,
    chkdeptid BIT NOT NULL,
    chkemployeeid BIT NOT NULL,
    chkequityid BIT NOT NULL,
    chkdeprdebitaccount BIT NOT NULL,
    chkdeprcreditaccount BIT NOT NULL,
    chkexpensecatgid BIT NOT NULL,
    chkproductid BIT NOT NULL,
    chkquantity BIT NOT NULL,
    chkoriginalcost BIT NOT NULL,
    chkdepreciation BIT NOT NULL,
    chkusefulmonth BIT NOT NULL,
    chkdeprallocationrate BIT NOT NULL,
    chkcostcentreid INT,
    usingcostcentreid INT,
    chkworkprocessid INT,
    usingworkprocessid INT,
    chkcustomfieldid1 SMALLINT NOT NULL,
    usingcustomfieldid1 SMALLINT NOT NULL,
    chkcustomfieldid2 SMALLINT NOT NULL,
    usingcustomfieldid2 SMALLINT NOT NULL,
    chkcustomfieldid3 SMALLINT NOT NULL,
    usingcustomfieldid3 SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    _parentcode0 VARCHAR(24),
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b30assetdoc: Chứng từ biến động và khấu hao Tài sản cố định
CREATE TABLE dbo.b30assetdoc (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    builtinorder INT NOT NULL,
    docgroup CHAR(1) NOT NULL,
    docdate DATE,
    docno VARCHAR(20) NOT NULL,
    description VARCHAR(254) NOT NULL,
    equityid INT,
    originalcost NUMERIC(18,2) NOT NULL,
    depreciation NUMERIC(18,2) NOT NULL,
    amountfordepr NUMERIC(18,2) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    isdepradjusted SMALLINT NOT NULL,
    deprdebitaccount VARCHAR(24) NOT NULL,
    deprcreditaccount VARCHAR(24) NOT NULL,
    expensecatgid INT,
    productid INT,
    olddeptid INT,
    deptid INT,
    assettranstype VARCHAR(24) NOT NULL,
    assettransid INT,
    depramountbeginofyear NUMERIC(18,2) NOT NULL,
    usefulmonth INT NOT NULL,
    deprallocationrate NUMERIC(15,5) NOT NULL,
    rowid_sourcedoc VARCHAR(16) NOT NULL,
    customflag INT,
    employeeid INT,
    assetid INT,
    customfieldid1 INT,
    customfieldid2 INT,
    customfieldid3 INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    productioncapacity NUMERIC(18,2) NOT NULL,
    depreciation0 NUMERIC(18,2) NOT NULL,
    costcentreid INT,
    workprocessid INT,
    assetcode VARCHAR(24) NOT NULL,
    loai_ps VARCHAR(24),
    notefactorid INT,
    customerid INT,
    disposalaccount VARCHAR(24),
    PRIMARY KEY (id),
    FOREIGN KEY (assetid) REFERENCES dbo.b20asset(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [TSCĐ & Sản xuất] b20bom: Bảng Header Định mức nguyên vật liệu sản xuất (BOM)
CREATE TABLE dbo.b20bom (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docdate DATE NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    docstatus SMALLINT NOT NULL,
    docprocessid VARCHAR(16) NOT NULL,
    rowid_docprocess VARCHAR(16) NOT NULL,
    productionprocessid INT,
    code VARCHAR(24) NOT NULL,
    itemid0 INT,
    productid INT,
    version VARCHAR(32) NOT NULL,
    drawingnumber VARCHAR(64) NOT NULL,
    description VARCHAR(254) NOT NULL,
    effectivedate DATE,
    finisheddate DATE,
    bomtype VARCHAR(16) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    employeeid INT,
    workprocessid INT,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b20bomdetail: Chi tiết nguyên vật liệu cấu thành sản phẩm trong BOM
CREATE TABLE dbo.b20bomdetail (
    id INT NOT NULL,
    parentid INT NOT NULL,
    branchcode CHAR(3) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    bomid INT,
    effectivedate DATE,
    finisheddate DATE,
    productid INT,
    itemid INT,
    productid0 INT,
    id_bom INT,
    type VARCHAR(16) NOT NULL,
    specification VARCHAR(64) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    scraprate NUMERIC(15,5) NOT NULL,
    productquantity NUMERIC(16,5) NOT NULL,
    productionprocessid INT,
    remark VARCHAR(254) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (bomid) REFERENCES dbo.b20bom(id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id)
);

-- [TSCĐ & Sản xuất] b20costcentre: Danh mục Trung tâm chi phí / Phân xưởng tập hợp giá thành
CREATE TABLE dbo.b20costcentre (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b20costfactor: Danh mục Yếu tố chi phí cấu thành giá thành (NVL trực tiếp, Nhân công, SXC)
CREATE TABLE dbo.b20costfactor (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    itemid INT,
    expenseaccount VARCHAR(24) NOT NULL,
    debitaccount VARCHAR(64) NOT NULL,
    creditaccount VARCHAR(64) NOT NULL,
    expensecatgid VARCHAR(64) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b20pmproject: Danh mục Dự án / Hợp đồng / Vụ việc theo dõi doanh thu - chi phí
CREATE TABLE dbo.b20pmproject (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(192) NOT NULL,
    address VARCHAR(512) NOT NULL,
    beneficiaryid INT,
    customerid INT,
    managerid INT,
    investmentamount NUMERIC(18,2) NOT NULL,
    actualamount NUMERIC(18,2) NOT NULL,
    scopedescription VARCHAR(512) NOT NULL,
    estimatestartdate DATE,
    estimateenddate DATE,
    startdate DATE,
    enddate DATE,
    suspenddate DATE,
    resumedate DATE,
    closedate DATE,
    projectstatus VARCHAR(24) NOT NULL,
    description VARCHAR(512) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b30statsdoc: Bảng Header Lệnh sản xuất / Phiếu thống kê sản lượng
CREATE TABLE dbo.b30statsdoc (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    statsdocid VARCHAR(16) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    plantype CHAR(1) NOT NULL,
    docdate DATE NOT NULL,
    startdate DATE,
    enddate DATE,
    starttime DATETIME,
    endtime DATETIME,
    docno VARCHAR(20) NOT NULL,
    factoryid INT,
    machineid INT,
    deptid INT,
    customerid INT,
    description VARCHAR(192) NOT NULL,
    docstatus SMALLINT NOT NULL,
    ws_id0 VARCHAR(3),
    totalquantity NUMERIC(16,5) NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    rowid_docprocess VARCHAR(16) NOT NULL,
    docprocessid VARCHAR(16) NOT NULL,
    statsdocid_pp VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    statsdocid_wo VARCHAR(16),
    isconverthrm SMALLINT NOT NULL,
    adjustreason VARCHAR(400) NOT NULL,
    employeeid INT,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    shiftid INT,
    workprocessid INT,
    managerid INT,
    productionlineid INT,
    isadjust SMALLINT,
    productionprocessid INT,
    bomid INT,
    closedate DATE,
    warehouseid INT,
    requesttype VARCHAR(24),
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    approvalstatus VARCHAR(16),
    employeeid0 INT,
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    ismobiledoc SMALLINT NOT NULL,
    finishedmd SMALLINT NOT NULL,
    finished SMALLINT NOT NULL,
    wostatus VARCHAR(24) NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    PRIMARY KEY (id)
);

-- [TSCĐ & Sản xuất] b30statsdocdetail: Chi tiết Lệnh sản xuất và sản lượng thực hiện theo BOM
CREATE TABLE dbo.b30statsdocdetail (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    doccode VARCHAR(4),
    docdate DATE,
    statsdocid VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    transcode VARCHAR(24) NOT NULL,
    customerid INT,
    factoryid INT,
    machineid INT,
    itemid INT,
    description VARCHAR(254) NOT NULL,
    unit VARCHAR(8) NOT NULL,
    quantity9 NUMERIC(16,5) NOT NULL,
    convertrate9 NUMERIC(15,5) NOT NULL,
    quantity NUMERIC(16,5) NOT NULL,
    priority INT NOT NULL,
    remark VARCHAR(400) NOT NULL,
    rowid_pp VARCHAR(16) NOT NULL,
    statsdocid_pp VARCHAR(16) NOT NULL,
    rowid_so VARCHAR(16) NOT NULL,
    bizdocid_so VARCHAR(16) NOT NULL,
    rowtype VARCHAR(2) NOT NULL,
    shiftid INT,
    workprocessid INT,
    bomid INT,
    starttime DATETIME,
    endtime DATETIME,
    productionprocessid INT,
    productionlineid INT,
    productid INT,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    transferedquantity NUMERIC(16,5) NOT NULL,
    itemserialno VARCHAR(24) NOT NULL,
    itemlotcode VARCHAR(24) NOT NULL,
    locationid INT,
    warehouseid INT,
    closed SMALLINT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (itemid) REFERENCES dbo.b20item(id),
    FOREIGN KEY (bomid) REFERENCES dbo.b20bom(id)
);

-- [Nhân sự & Hành chính] b20dept: Danh mục Bộ phận / Phòng ban trong doanh nghiệp
CREATE TABLE dbo.b20dept (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(64) NOT NULL,
    name2 VARCHAR(64) NOT NULL,
    shortname VARCHAR(48) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    ishrm SMALLINT NOT NULL,
    isorgdetail SMALLINT NOT NULL,
    superiordeptid INT,
    deptrank INT,
    isassistants SMALLINT NOT NULL,
    PRIMARY KEY (id)
);

-- [Nhân sự & Hành chính] b20employee: Danh mục Hồ sơ Nhân viên
CREATE TABLE dbo.b20employee (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    fileno VARCHAR(32) NOT NULL,
    deptid INT,
    rowid_jobposition VARCHAR(16) NOT NULL,
    name VARCHAR(64),
    name2 VARCHAR(64) NOT NULL,
    shortname VARCHAR(48) NOT NULL,
    birthdate DATE,
    gender SMALLINT NOT NULL,
    tel VARCHAR(48) NOT NULL,
    mobile VARCHAR(48) NOT NULL,
    agencytel VARCHAR(48) NOT NULL,
    marriagestatus VARCHAR(24) NOT NULL,
    idcardno VARCHAR(24) NOT NULL,
    idcarddate DATE,
    idcardissueplace VARCHAR(24) NOT NULL,
    idcardexpirationdate DATE,
    cardissueplace VARCHAR(64) NOT NULL,
    idcardno1 VARCHAR(24) NOT NULL,
    idcarddate1 DATE,
    idcardissueplace1 VARCHAR(24) NOT NULL,
    idcardexpirationdate1 DATE,
    cardissueplace1 VARCHAR(64) NOT NULL,
    idpassportno VARCHAR(24) NOT NULL,
    idpassportdate DATE,
    idpassportissueplace VARCHAR(24) NOT NULL,
    idpassportexpirationdate DATE,
    passportissueplace VARCHAR(64) NOT NULL,
    idworkpermitno VARCHAR(24) NOT NULL,
    idworkpermitdate DATE,
    idworkpermitissueplace VARCHAR(24) NOT NULL,
    idworkpermitexpirationdate DATE,
    workpermitissueplace VARCHAR(64) NOT NULL,
    ethnicity VARCHAR(32) NOT NULL,
    religion VARCHAR(24) NOT NULL,
    nationality VARCHAR(24) NOT NULL,
    birthplace VARCHAR(192) NOT NULL,
    homecountry VARCHAR(64) NOT NULL,
    address VARCHAR(192) NOT NULL,
    residence VARCHAR(64) NOT NULL,
    domicile VARCHAR(64) NOT NULL,
    origin VARCHAR(24) NOT NULL,
    lastjob VARCHAR(64) NOT NULL,
    job VARCHAR(64) NOT NULL,
    joinarmydate DATE,
    dischargearmydate DATE,
    rankarmy VARCHAR(24) NOT NULL,
    joinpartydate DATE,
    officaljoinpartydate DATE,
    partycardno VARCHAR(24) NOT NULL,
    skill VARCHAR(96) NOT NULL,
    socialsecurityno VARCHAR(24) NOT NULL,
    socialsecuritydate DATE,
    health VARCHAR(24) NOT NULL,
    bloodtype VARCHAR(8) NOT NULL,
    longestjob VARCHAR(64) NOT NULL,
    award VARCHAR(64) NOT NULL,
    discipline VARCHAR(64) NOT NULL,
    policybeneficiaries VARCHAR(24) NOT NULL,
    area VARCHAR(24) NOT NULL,
    email VARCHAR(48) NOT NULL,
    bankname VARCHAR(192) NOT NULL,
    bankaccount VARCHAR(24) NOT NULL,
    bankbranchname VARCHAR(192) NOT NULL,
    personaltaxcode VARCHAR(24) NOT NULL,
    ct_lookup SMALLINT NOT NULL,
    rowid_culturallevel VARCHAR(16) NOT NULL,
    rowid_hrmrp VARCHAR(16) NOT NULL,
    firstworkingdate DATE,
    signeddate DATE,
    resigndate DATE,
    sabbaticaldate DATE,
    insuranceno VARCHAR(24) NOT NULL,
    bookstype VARCHAR(24) NOT NULL,
    paidstartdate DATE,
    paidenddate DATE,
    receivedbooksnodate DATE,
    receivedbooksdate DATE,
    closingdate DATE,
    receivedreturnbooksdate DATE,
    sendingbooksdate DATE,
    traineddate DATE,
    workarea VARCHAR(24) NOT NULL,
    sabbaticaltype VARCHAR(24) NOT NULL,
    homecountrysi VARCHAR(196) NOT NULL,
    domicilesi VARCHAR(196) NOT NULL,
    addresssi VARCHAR(192) NOT NULL,
    rowid_hospital VARCHAR(16) NOT NULL,
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isuinsurance INT,
    salariesuinsurance NUMERIC(18,2),
    monthsuinsurance INT,
    healthinsuranceno VARCHAR(24) NOT NULL,
    hcaddress VARCHAR(192) NOT NULL,
    rowid_hccommune VARCHAR(16) NOT NULL,
    rowid_hcdistrict VARCHAR(16) NOT NULL,
    rowid_hcprovince VARCHAR(16) NOT NULL,
    dcaddress VARCHAR(192) NOT NULL,
    rowid_dccommune VARCHAR(16) NOT NULL,
    rowid_dcdistrict VARCHAR(16) NOT NULL,
    rowid_dcprovince VARCHAR(16) NOT NULL,
    adaddress VARCHAR(192) NOT NULL,
    rowid_adcommune VARCHAR(16) NOT NULL,
    rowid_addistrict VARCHAR(16) NOT NULL,
    rowid_adprovince VARCHAR(16) NOT NULL,
    rowid_ethnicity VARCHAR(16) NOT NULL,
    rowid_nationality VARCHAR(16) NOT NULL,
    rowid_idcardissueplace VARCHAR(16) NOT NULL,
    rowid_idcardissueplace1 VARCHAR(16) NOT NULL,
    rowid_idpassportissueplace VARCHAR(16) NOT NULL,
    rowid_idworkpermitissueplace VARCHAR(16) NOT NULL,
    customerid INT,
    isforeign SMALLINT NOT NULL,
    rowid_cvc VARCHAR(16) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    _parentid0 INT,
    _p_checksum VARBINARY(MAX),
    _p_checksumdate DATETIME,
    _p_md5hash VARBINARY(MAX),
    managerid INT,
    agencyemail VARCHAR(48) NOT NULL,
    sur_middlename VARCHAR(64),
    lastname VARCHAR(64),
    maritalstatus VARCHAR(64),
    qualifications VARCHAR(48) NOT NULL,
    jobskilllevel INT,
    traininginstitution VARCHAR(64),
    faculty VARCHAR(64),
    major VARCHAR(64),
    specialization VARCHAR(64),
    graduationyyear INT,
    classification INT,
    skype VARCHAR(64),
    facebook VARCHAR(64),
    zalo VARCHAR(64),
    schoolid INT,
    academicmajorid INT,
    householdno VARCHAR(24),
    householdcode VARCHAR(24),
    householdstreet VARCHAR(192),
    householdnational VARCHAR(24),
    rowid_householdnational VARCHAR(16) NOT NULL,
    houseno VARCHAR(24),
    addressnational VARCHAR(24),
    rowid_addressnational VARCHAR(16) NOT NULL,
    houseaddressno VARCHAR(24),
    houseaddressstreet VARCHAR(192),
    urgentname VARCHAR(64),
    relationship VARCHAR(24),
    urgenttel VARCHAR(48) NOT NULL,
    urgentmobile VARCHAR(48) NOT NULL,
    urgentemail VARCHAR(48) NOT NULL,
    urgentaddress VARCHAR(512) NOT NULL,
    resignworkreasonid INT,
    resigndescription VARCHAR(512) NOT NULL,
    ownerbankaccount VARCHAR(64),
    filename TEXT,
    rowid_jobposition0 VARCHAR(16),
    deptid0 INT,
    PRIMARY KEY (id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b20hrmshift: Danh mục Ca làm việc và khung giờ chấm công
CREATE TABLE dbo.b20hrmshift (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    code VARCHAR(24) NOT NULL,
    name VARCHAR(96) NOT NULL,
    name2 VARCHAR(96) NOT NULL,
    starttime DATETIME NOT NULL,
    startcheck BIT NOT NULL,
    starttimevalid1 DATETIME,
    starttimevalid1adddays SMALLINT,
    starttimevalid2 DATETIME,
    starttimevalid2adddays SMALLINT,
    endtime DATETIME NOT NULL,
    endtimeadddays SMALLINT,
    endcheck BIT NOT NULL,
    endtimevalid1 DATETIME,
    endtimevalid1adddays SMALLINT,
    endtimevalid2 DATETIME,
    endtimevalid2adddays SMALLINT,
    breakcheck BIT NOT NULL,
    startshiftbreak DATETIME,
    startshiftbreakadddays SMALLINT,
    startshiftbreakcheck BIT NOT NULL,
    startshiftbreakvalid1 DATETIME,
    startshiftbreakvalid1adddays SMALLINT,
    startshiftbreakvalid2 DATETIME,
    startshiftbreakvalid2adddays SMALLINT,
    endshiftbreak DATETIME,
    endshiftbreakadddays SMALLINT,
    endshiftbreakcheck BIT NOT NULL,
    endshiftbreakvalid1 DATETIME,
    endshiftbreakvalid1adddays SMALLINT,
    endshiftbreakvalid2 DATETIME,
    endshiftbreakvalid2adddays SMALLINT,
    workday NUMERIC(8,2) NOT NULL,
    workinghours NUMERIC(8,2) NOT NULL,
    shiftbreakmins INT NOT NULL,
    rowid_tst VARCHAR(16) NOT NULL,
    halfdayoffstarttime DATETIME,
    halfdayoffstarttimeadddays SMALLINT,
    halfdayoffstartcheck BIT NOT NULL,
    halfdayoffstarttimevalid1 DATETIME,
    halfdayoffstarttimevalid1adddays SMALLINT,
    halfdayoffstarttimevalid2 DATETIME,
    halfdayoffstarttimevalid2adddays SMALLINT,
    halfdayoffendtime DATETIME,
    halfdayoffendtimeadddays SMALLINT,
    halfdayoffendcheck BIT NOT NULL,
    halfdayoffendtimevalid1 DATETIME,
    halfdayoffendtimevalid1adddays SMALLINT,
    halfdayoffendtimevalid2 DATETIME,
    halfdayoffendtimevalid2adddays SMALLINT,
    halfdayoffrowid_tst VARCHAR(16) NOT NULL,
    halfdayoffworkday NUMERIC(8,2) NOT NULL,
    halfdayoffworkinghours NUMERIC(8,2) NOT NULL,
    isdefaultworknight BIT NOT NULL,
    startworknighttime DATETIME,
    startworknighttimeadddays SMALLINT,
    endworknighttime DATETIME,
    endworknighttimeadddays SMALLINT,
    isdefaultworknightrate BIT NOT NULL,
    worknightrate NUMERIC(18,4) NOT NULL,
    nightshift BIT NOT NULL,
    ovtshift BIT NOT NULL,
    ovtbefshiftcheck BIT NOT NULL,
    ovtbefstarttime DATETIME,
    ovtbefstarttimeadddays SMALLINT,
    ovtbefstartchk BIT NOT NULL,
    ovtbefstarttimevalid1 DATETIME,
    ovtbefstarttimevalid1adddays SMALLINT,
    ovtbefendtime DATETIME,
    ovtbefendtimeadddays SMALLINT,
    ovtbefendchk BIT NOT NULL,
    ovtbefendtimevalid2 DATETIME,
    ovtbefendtimevalid2adddays SMALLINT,
    ovtbefminusstarttime DATETIME,
    ovtbefminusstarttimeadddays SMALLINT,
    ovtbefminusendtime DATETIME,
    ovtbefminusendtimeadddays SMALLINT,
    ovtbefmaxworkingtime INT,
    ovtbefminustime INT,
    ovtaftshiftcheck BIT NOT NULL,
    ovtaftstarttime DATETIME,
    ovtaftstarttimeadddays SMALLINT,
    ovtaftstartchk BIT NOT NULL,
    ovtaftstarttimevalid1 DATETIME,
    ovtaftstarttimevalid1adddays SMALLINT,
    ovtaftendtime DATETIME,
    ovtaftendtimeadddays SMALLINT,
    ovtaftendchk BIT NOT NULL,
    ovtaftendtimevalid2 DATETIME,
    ovtaftendtimevalid2adddays SMALLINT,
    ovtaftminusstarttime DATETIME,
    ovtaftminusstarttimeadddays SMALLINT,
    ovtaftminusendtime DATETIME,
    ovtaftminusendtimeadddays SMALLINT,
    ovtaftmaxworkingtime INT,
    ovtaftminustime INT,
    ovtallowwithoutreg BIT NOT NULL,
    ovtnormalrate NUMERIC(18,4) NOT NULL,
    ovtweekendrate NUMERIC(18,4) NOT NULL,
    ovtholidayrate NUMERIC(18,4) NOT NULL,
    ovtworknightrate NUMERIC(18,4) NOT NULL,
    ovtaftisweekend BIT NOT NULL,
    ovtbefisweekend BIT NOT NULL,
    ovtmaxworkingtime INT,
    ovtminustime INT,
    ovtisweekend BIT NOT NULL,
    blockroundup BIT NOT NULL,
    blocktime INT NOT NULL,
    minminutes INT NOT NULL,
    description VARCHAR(96) NOT NULL,
    offsettype SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    shiftmeal INT NOT NULL,
    minhourmeal NUMERIC(18,4) NOT NULL,
    PRIMARY KEY (id)
);

-- [Nhân sự & Hành chính] b20hrmsalarytype: Danh mục Khoản mục thu nhập / Phụ cấp / Khấu trừ lương
CREATE TABLE dbo.b20hrmsalarytype (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode CHAR(3) NOT NULL,
    salarytypeorder INT NOT NULL,
    code VARCHAR(64) NOT NULL,
    refercode VARCHAR(64) NOT NULL,
    name VARCHAR(128) NOT NULL,
    name2 VARCHAR(128) NOT NULL,
    salarytype SMALLINT NOT NULL,
    type SMALLINT NOT NULL,
    paytype SMALLINT NOT NULL,
    fixedcode SMALLINT NOT NULL,
    ispayrollcol SMALLINT NOT NULL,
    description VARCHAR(128) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    _parentcode0 VARCHAR(24),
    shortname VARCHAR(48),
    PRIMARY KEY (id)
);

-- [Nhân sự & Hành chính] b30hrmdoc: Bảng Header Hồ sơ / Quyết định nhân sự (Thuyên chuyển, Bổ nhiệm, Nghỉ phép)
CREATE TABLE dbo.b30hrmdoc (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    hrmdocid VARCHAR(16) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    docdate DATETIME NOT NULL,
    docno VARCHAR(32) NOT NULL,
    description VARCHAR(192) NOT NULL,
    deptid INT,
    startdate DATETIME,
    enddate DATETIME,
    employeeid INT,
    vehicleid INT,
    meetingid INT,
    doctype VARCHAR(24) NOT NULL,
    signerid INT,
    rowid_jobpositionsigner VARCHAR(16) NOT NULL,
    managerid INT,
    note VARCHAR(192),
    rowid_jobposition VARCHAR(16) NOT NULL,
    isextended SMALLINT NOT NULL,
    documentviewstyle SMALLINT NOT NULL,
    rowid_docprocess VARCHAR(16) NOT NULL,
    docprocessid VARCHAR(16) NOT NULL,
    docstatus SMALLINT NOT NULL,
    loai_ps VARCHAR(24),
    ws_id0 VARCHAR(3),
    posted SMALLINT NOT NULL,
    postgl SMALLINT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b30hrmdocdetail: Chi tiết quyết định nhân sự theo từng nhân viên
CREATE TABLE dbo.b30hrmdocdetail (
    id INT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    hrmdocid VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    doccode VARCHAR(4),
    docdate DATE NOT NULL,
    docno VARCHAR(20) NOT NULL,
    startdate DATETIME,
    enddate DATETIME,
    deptid INT,
    deptid0 INT,
    workarea VARCHAR(24) NOT NULL,
    rowid_dip VARCHAR(16) NOT NULL,
    rowid_jobposition VARCHAR(16) NOT NULL,
    rowid_jobposition0 VARCHAR(16) NOT NULL,
    managerid INT,
    managerid0 INT,
    description VARCHAR(192) NOT NULL,
    description1 VARCHAR(192) NOT NULL,
    employeeid INT,
    rowid_tst VARCHAR(16) NOT NULL,
    workinghours NUMERIC(26,6) NOT NULL,
    workday NUMERIC(26,6) NOT NULL,
    timesheettype SMALLINT NOT NULL,
    date DATE,
    resignworkreasonid INT,
    quantity INT,
    amount NUMERIC(18,2) NOT NULL,
    recruitprocessid INT,
    rowid_awardreprimand VARCHAR(16) NOT NULL,
    hrmdocid_hpa VARCHAR(16) NOT NULL,
    hrmdocid_par VARCHAR(16) NOT NULL,
    hrmdocid_rl VARCHAR(16) NOT NULL,
    hrmdocid_la VARCHAR(16) NOT NULL,
    rowid_lhd0 VARCHAR(16) NOT NULL,
    startdate0 DATE,
    enddate0 DATE,
    rowid_lhd VARCHAR(16) NOT NULL,
    points NUMERIC(18,2) NOT NULL,
    decision SMALLINT,
    extensionday INT,
    hrmdocid_contract VARCHAR(16) NOT NULL,
    isextended SMALLINT NOT NULL,
    postgl INT NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b30hrmlabourcontract: Danh sách Hợp đồng lao động nhân viên
CREATE TABLE dbo.b30hrmlabourcontract (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    fiscalyear VARCHAR(24) NOT NULL,
    doccode VARCHAR(4) NOT NULL,
    docgroup CHAR(1) NOT NULL,
    builtinorder SMALLINT NOT NULL,
    contracttype VARCHAR(24) NOT NULL,
    hrmdocid VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    branchcode VARCHAR(3),
    contractno VARCHAR(32) NOT NULL,
    contractdate DATE NOT NULL,
    effectivedate DATE,
    rowid_lhd VARCHAR(16) NOT NULL,
    netcalc SMALLINT NOT NULL,
    startdate DATE,
    enddate DATE,
    probationarystartdate DATE,
    probationaryenddate DATE,
    probationaryrate NUMERIC(8,4) NOT NULL,
    workplace VARCHAR(196) NOT NULL,
    rowid_jobtitle VARCHAR(16) NOT NULL,
    rowid_jobposition VARCHAR(16) NOT NULL,
    rowid_pltd VARCHAR(16) NOT NULL,
    job VARCHAR(196) NOT NULL,
    workingtime VARCHAR(96) NOT NULL,
    workingtools VARCHAR(196) NOT NULL,
    transport VARCHAR(196) NOT NULL,
    basesalarypermonth NUMERIC(18,2) NOT NULL,
    basesalary NUMERIC(18,2) NOT NULL,
    totalallowance NUMERIC(18,2) NOT NULL,
    salariesinsurance NUMERIC(18,2) NOT NULL,
    inecozones SMALLINT NOT NULL,
    excludereductionyourself SMALLINT NOT NULL,
    isfulltax SMALLINT NOT NULL,
    signerid INT,
    rowid_jobpositionsigner VARCHAR(16) NOT NULL,
    rowid_sld VARCHAR(16) NOT NULL,
    rowid_payroll VARCHAR(16) NOT NULL,
    salarytype VARCHAR(24) NOT NULL,
    salarylevel SMALLINT NOT NULL,
    rate NUMERIC(8,4) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    provisionalpit SMALLINT,
    provisionalpitrate NUMERIC(8,4) NOT NULL,
    hrmdocid_sourcedoc VARCHAR(16) NOT NULL,
    employeeid INT,
    docstatus SMALLINT NOT NULL,
    rowid_docprocess VARCHAR(16) NOT NULL,
    docprocessid VARCHAR(16) NOT NULL,
    postgl SMALLINT NOT NULL,
    ws_id0 VARCHAR(3),
    classcode1 VARCHAR(24) NOT NULL,
    classcode2 VARCHAR(24) NOT NULL,
    classcode3 VARCHAR(24) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    approvalstatus VARCHAR(16),
    approveduseridlist VARCHAR(128),
    useridlist VARCHAR(128),
    isdraftdata SMALLINT NOT NULL,
    datadeclarationid INT,
    rawdatasign TEXT NOT NULL,
    esignlayoutname VARCHAR(64) NOT NULL,
    isremoved SMALLINT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id)
);

-- [Nhân sự & Hành chính] b30hrmattendance: Bảng chấm công tổng hợp theo ngày / nhân viên / bộ phận
CREATE TABLE dbo.b30hrmattendance (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    manualinput BIT NOT NULL,
    date DATE NOT NULL,
    employeeid INT,
    deptid INT,
    rowid_tst_weekend VARCHAR(16) NOT NULL,
    weekenddaybonus NUMERIC(14,6),
    rowid_tst_holiday VARCHAR(16) NOT NULL,
    holidaydaybonus NUMERIC(14,6),
    isconfirm SMALLINT NOT NULL,
    confirmdate DATE,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b30hrmpayroll: Bảng tính lương, công chuẩn, tăng ca, bảo hiểm và thực lĩnh hàng tháng
CREATE TABLE dbo.b30hrmpayroll (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    branchcode VARCHAR(3) NOT NULL,
    rowidpayperiod VARCHAR(16) NOT NULL,
    rowid VARCHAR(16) NOT NULL,
    builtinorder INT NOT NULL,
    date DATE,
    employeeid INT,
    deptid INT,
    workarea VARCHAR(24) NOT NULL,
    trained SMALLINT NOT NULL,
    netcalc SMALLINT NOT NULL,
    grosssalary NUMERIC(18,2) NOT NULL,
    probationary SMALLINT NOT NULL,
    probationaryrate NUMERIC(8,4) NOT NULL,
    work_day_std NUMERIC(18,4),
    work_hour_std NUMERIC(18,4),
    work_day NUMERIC(18,4),
    work_hour NUMERIC(18,4),
    work_night NUMERIC(18,4),
    work_night_convert NUMERIC(18,4),
    worknighttime NUMERIC(18,4),
    worknighttime_convert NUMERIC(18,4),
    weekenddaybonus NUMERIC(18,4),
    holidaydaybonus NUMERIC(18,4),
    totalworkday NUMERIC(18,4),
    totalworkdayconv NUMERIC(18,4),
    lateearlymin NUMERIC(18,4),
    contdaybonus NUMERIC(18,4),
    contnightbonus NUMERIC(18,4),
    contnightbonusconv NUMERIC(18,4),
    contdaybonussalary NUMERIC(18,4) NOT NULL,
    salaryunit NUMERIC(18,6),
    salaryotunit NUMERIC(18,6),
    shift_day NUMERIC(18,4),
    shiftmeal NUMERIC(18,4),
    submeal NUMERIC(18,4),
    worknightsalary NUMERIC(18,2) NOT NULL,
    normal_ovt NUMERIC(18,4),
    normal_ovt_convert NUMERIC(18,4),
    weekends_ovt NUMERIC(18,4),
    weekends_ovt_convert NUMERIC(18,4),
    holiday_ovt NUMERIC(18,4),
    holiday_ovt_convert NUMERIC(18,4),
    worknight_normal_ot NUMERIC(18,4),
    worknight_normal_ot_convert NUMERIC(18,4),
    worknight_normal_ot2 NUMERIC(18,4),
    worknight_normal_ot2_convert NUMERIC(18,4),
    worknight_weekends_ot NUMERIC(18,4),
    worknight_weekends_ot_convert NUMERIC(18,4),
    worknight_holiday_ot NUMERIC(18,4),
    worknight_holiday_ot_convert NUMERIC(18,4),
    salary_ovt NUMERIC(18,2) NOT NULL,
    taxablesalary_ovt NUMERIC(18,2) NOT NULL,
    salariesinsurance NUMERIC(18,2) NOT NULL,
    basesalary NUMERIC(18,2) NOT NULL,
    basenetsalary NUMERIC(18,2) NOT NULL,
    netsalary NUMERIC(18,2) NOT NULL,
    mainsalary0 NUMERIC(18,2) NOT NULL,
    mainsalary NUMERIC(18,2) NOT NULL,
    allowancetotal0 NUMERIC(18,2) NOT NULL,
    allowancetotal NUMERIC(18,2) NOT NULL,
    productsalary NUMERIC(18,2) NOT NULL,
    prdtaxableincome NUMERIC(18,2) NOT NULL,
    overtimesalary NUMERIC(18,2) NOT NULL,
    offsetsalary NUMERIC(18,2) NOT NULL,
    ovttaxableincome NUMERIC(18,2) NOT NULL,
    bonussalary NUMERIC(18,2) NOT NULL,
    salessalary NUMERIC(18,2) NOT NULL,
    salesbonus NUMERIC(18,2) NOT NULL,
    othersalary NUMERIC(18,2) NOT NULL,
    subtractsalary NUMERIC(18,2) NOT NULL,
    socialinspay NUMERIC(18,2) NOT NULL,
    socialinsemplpay NUMERIC(18,2) NOT NULL,
    healthinspay NUMERIC(18,2) NOT NULL,
    healthinsemplpay NUMERIC(18,2) NOT NULL,
    tradeunioninspay NUMERIC(18,2) NOT NULL,
    tradeunioninsemplpay NUMERIC(18,2) NOT NULL,
    unemployedinspay NUMERIC(18,2) NOT NULL,
    unemployedinsemplpay NUMERIC(18,2) NOT NULL,
    accidentinspay NUMERIC(18,2) NOT NULL,
    accidentinsemplpay NUMERIC(18,2) NOT NULL,
    advancesamount NUMERIC(18,2) NOT NULL,
    taxableincome NUMERIC(18,2) NOT NULL,
    excludereductionyourself SMALLINT NOT NULL,
    reductionbasedonyourself NUMERIC(18,2) NOT NULL,
    dependquantity INT NOT NULL,
    reductionbasedondepend NUMERIC(18,2) NOT NULL,
    charityamount NUMERIC(18,2) NOT NULL,
    otherdeductionsamount NUMERIC(18,2) NOT NULL,
    assessableincome NUMERIC(18,2) NOT NULL,
    personalincometaxamount NUMERIC(18,2) NOT NULL,
    postlgcode VARCHAR(24) NOT NULL,
    paracode VARCHAR(24) NOT NULL,
    adjinsurance SMALLINT NOT NULL,
    socialinsurance SMALLINT NOT NULL,
    healthinsurance SMALLINT NOT NULL,
    tradeunioninsurance SMALLINT NOT NULL,
    unemployedinsurance SMALLINT NOT NULL,
    accidentinsurance SMALLINT NOT NULL,
    personalincometax SMALLINT NOT NULL,
    inecozones SMALLINT NOT NULL,
    deductionpitaxamount NUMERIC(18,2) NOT NULL,
    worknightproductsalary NUMERIC(18,2) NOT NULL,
    ovtproductsalary NUMERIC(18,2) NOT NULL,
    ovttaxableproductsalary NUMERIC(18,2) NOT NULL,
    isfulltax SMALLINT NOT NULL,
    provisionalpitrate NUMERIC(18,5),
    provisionalpit SMALLINT NOT NULL,
    sabbaticalday NUMERIC(18,2),
    sabbaticalsalary NUMERIC(18,2) NOT NULL,
    description VARCHAR(192) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    timestamp VARBINARY(MAX) NOT NULL,
    isconfirm SMALLINT NOT NULL,
    confirmdate DATE,
    subtracttotal NUMERIC(18,6) NOT NULL,
    totalother NUMERIC(18,6) NOT NULL,
    netincome NUMERIC(18,6) NOT NULL,
    daysalary NUMERIC(18,6) NOT NULL,
    nightsalary NUMERIC(18,6) NOT NULL,
    weekendbonussalary NUMERIC(18,6) NOT NULL,
    holidaybonussalary NUMERIC(18,6) NOT NULL,
    contdaysalary NUMERIC(18,6) NOT NULL,
    contnightsalary NUMERIC(18,6) NOT NULL,
    normalotsalary NUMERIC(18,6) NOT NULL,
    normalotnightsalary NUMERIC(18,6) NOT NULL,
    normalotnight2salary NUMERIC(18,6) NOT NULL,
    weekendotsalary NUMERIC(18,6) NOT NULL,
    weekendotnightsalary NUMERIC(18,6) NOT NULL,
    holidayotsalary NUMERIC(18,6) NOT NULL,
    holidayotnightsalary NUMERIC(18,6) NOT NULL,
    totalsalary0 NUMERIC(18,6) NOT NULL,
    socialinscoll NUMERIC(18,2) NOT NULL,
    socialinsemplcoll NUMERIC(18,2) NOT NULL,
    healthinscoll NUMERIC(18,2) NOT NULL,
    healthinsemplcoll NUMERIC(18,2) NOT NULL,
    tradeunioninscoll NUMERIC(18,2) NOT NULL,
    tradeunioninsemplcoll NUMERIC(18,2) NOT NULL,
    unemployedinscoll NUMERIC(18,2) NOT NULL,
    unemployedinsemplcoll NUMERIC(18,2) NOT NULL,
    accidentinscoll NUMERIC(18,2) NOT NULL,
    accidentinsemplcoll NUMERIC(18,2) NOT NULL,
    issalariesinsurance SMALLINT NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b20stationery: Danh mục Văn phòng phẩm định mức
CREATE TABLE dbo.b20stationery (
    id INT NOT NULL,
    parentid INT NOT NULL,
    isgroup BIT NOT NULL,
    isactive BIT NOT NULL,
    branchcode VARCHAR(16) NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    code VARCHAR(32) NOT NULL,
    name VARCHAR(256) NOT NULL,
    unit VARCHAR(32) NOT NULL,
    unitprice NUMERIC(18,2) NOT NULL,
    minqty NUMERIC(18,4) NOT NULL,
    note VARCHAR(512) NOT NULL,
    timestamp VARBINARY(MAX),
    origin VARCHAR(64) NOT NULL,
    PRIMARY KEY (id)
);

-- [Nhân sự & Hành chính] b30stationeryreq: Bảng Header Phiếu đề nghị cấp phát Văn phòng phẩm (VP)
CREATE TABLE dbo.b30stationeryreq (
    id INT NOT NULL,
    branchcode VARCHAR(16) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    doccode VARCHAR(16) NOT NULL,
    docno VARCHAR(32) NOT NULL,
    docdate DATE NOT NULL,
    employeeid INT NOT NULL,
    deptid INT NOT NULL,
    description VARCHAR(512) NOT NULL,
    totalamount NUMERIC(18,2) NOT NULL,
    docstatus INT NOT NULL,
    docprocessid VARCHAR(64) NOT NULL,
    rowid_docprocess VARCHAR(64) NOT NULL,
    approvalstatus VARCHAR(64),
    isdraftdata SMALLINT NOT NULL,
    stt VARCHAR(16) NOT NULL,
    timestamp VARBINARY(MAX),
    PRIMARY KEY (id),
    FOREIGN KEY (employeeid) REFERENCES dbo.b20employee(id),
    FOREIGN KEY (deptid) REFERENCES dbo.b20dept(id)
);

-- [Nhân sự & Hành chính] b30stationeryreqdetail: Chi tiết danh sách Văn phòng phẩm trên Phiếu đề nghị cấp phát
CREATE TABLE dbo.b30stationeryreqdetail (
    id INT NOT NULL,
    stationeryreqid INT NOT NULL,
    builtinorder INT NOT NULL,
    branchcode VARCHAR(16) NOT NULL,
    isactive BIT NOT NULL,
    createdby INT NOT NULL,
    createdat DATETIME NOT NULL,
    modifiedby INT NOT NULL,
    modifiedat DATETIME NOT NULL,
    stationeryid INT NOT NULL,
    unit VARCHAR(32) NOT NULL,
    quantity NUMERIC(18,4) NOT NULL,
    unitprice NUMERIC(18,2) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    note VARCHAR(512) NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (stationeryreqid) REFERENCES dbo.b30stationeryreq(id),
    FOREIGN KEY (stationeryid) REFERENCES dbo.b20stationery(id)
);

-- =============================================================================
-- SEED DATA (SYNTHETIC VIETNAMESE ERP DEMO DATASET)
-- =============================================================================
INSERT INTO dbo.b00branch (id, parentid, isgroup, branchcode, branchname, isactive) VALUES (1, -1, 0, N'A01', N'Trụ sở chính Hà Nội', 1);
INSERT INTO dbo.b00branch (id, parentid, isgroup, branchcode, branchname, isactive) VALUES (2, -1, 0, N'A02', N'Chi nhánh TP. Hồ Chí Minh', 1);
INSERT INTO dbo.b00fiscalyear (id, branchcode, name, startdate, enddate, isactive) VALUES (1, N'A01', N'2025', N'2025-01-01', N'2025-12-31', 1);
INSERT INTO dbo.b00fiscalyear (id, branchcode, name, startdate, enddate, isactive) VALUES (2, N'A01', N'2026', N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (1, N'ACCOUNTING', N'Kế toán tổng hợp & Tài chính', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (2, N'WAREHOUSE', N'Quản lý kho hàng & Vật tư', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (3, N'PURCHASE', N'Quản lý mua hàng & Phải trả', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (4, N'SALES', N'Quản lý bán hàng & Phải thu', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (5, N'ASSET', N'Quản lý tài sản cố định', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (6, N'PRODUCTION', N'Quản lý sản xuất & Giá thành', 1);
INSERT INTO dbo.b00module (id, modulekey, text, isactive) VALUES (7, N'HRM', N'Quản lý nhân sự, chấm công & tiền lương', 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (1, 1, N'Chờ duyệt', 0, 0, 0, 0, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (2, 2, N'Đã duyệt, chờ hoàn thiện', 0, 0, 0, 0, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (3, 3, N'Hoàn thiện vật tư', 0, 1, 0, 0, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (4, 4, N'Đã hoàn thiện', 1, 1, 0, 0, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (5, 5, N'Đã khóa', 1, 1, 0, 1, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (6, 9, N'Đã hủy', 0, 0, 1, 0, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (7, 6, N'Đối tác đã xác nhận', 1, 1, 0, 1, 1);
INSERT INTO dbo.b00docstatus (id, docstatuskey, docstatusname, postgl, postsl, iscancelled, lock, isactive) VALUES (8, 0, N'Lập phiếu', 0, 0, 0, 0, 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (1, N'PT', N'K', N'Phiếu thu tiền mặt', N'b30accdoc', N'b30accdoccashreceipt', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (2, N'PC', N'K', N'Phiếu chi tiền mặt', N'b30accdoc', N'b30accdoccashpayment', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (3, N'BC', N'K', N'Báo có ngân hàng', N'b30accdoc', N'b30accdoccashreceipt', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (4, N'BN', N'K', N'Báo nợ / Ủy nhiệm chi', N'b30accdoc', N'b30accdoccashpayment', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (5, N'PK', N'K', N'Phiếu kế toán tổng hợp', N'b30accdoc', N'b30accdocjournalentry', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (6, N'PN', N'V', N'Phiếu nhập kho', N'b30accdocitem', N'b30accdocitem1', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (7, N'PX', N'V', N'Phiếu xuất kho', N'b30accdocitem', N'b30accdocitem2', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (8, N'DC', N'V', N'Phiếu điều chuyển kho', N'b30accdocitem', N'b30accdocitem3', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (9, N'PM', N'V', N'Hóa đơn mua hàng nhập kho', N'b30accdocpurchase', N'b30accdocpurchase1', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (10, N'HD', N'V', N'Hóa đơn bán hàng', N'b30accdocsales', N'b30accdocsales1', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (11, N'PO', N'C', N'Đơn đặt hàng mua', N'b30bizdocpo', N'b30bizdocdetailpo', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (12, N'SO', N'C', N'Đơn đặt hàng bán', N'b30bizdocso', N'b30bizdocdetailso', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (13, N'VP', N'H', N'Phiếu đề nghị cấp phát VPP', N'b30stationeryreq', N'b30stationeryreqdetail', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (14, N'HA', N'H', N'Quyết định nhân sự', N'b30hrmdoc', N'b30hrmdocdetail', 1);
INSERT INTO dbo.b00dmct (id, ma_ct, ma_nvu, ten_ct, tableheader, ct0_tablename, isactive) VALUES (15, N'LSX', N'T', N'Lệnh sản xuất', N'b30statsdoc', N'b30statsdocdetail', 1);
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00branch', N'b00branch_id_seq', N'[Hệ thống] Danh mục Đơn vị cơ sở / Chi nhánh hạch toán (A01, A02...)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00fiscalyear', N'b00fiscalyear_id_seq', N'[Hệ thống] Danh mục Năm tài chính và ngày khóa sổ kế toán', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00module', N'b00module_id_seq', N'[Hệ thống] Danh mục Phân hệ chức năng trong BRAVO ERP', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00command', N'b00command_id_seq', N'[Hệ thống] Danh mục Lệnh màn hình Explorer / Editor / Báo cáo', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00dmct', N'b00dmct_id_seq', N'[Hệ thống] Danh mục Loại chứng từ hệ thống (PN, PX, HD, PT, PC, PO, SO, VP...)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00docstatus', N'b00docstatus_id_seq', N'[Hệ thống] Danh mục Trạng thái xử lý chứng từ (0: Lập phiếu, 1: Chờ duyệt, 2: Đã duyệt, 4: Hoàn thiện, 5: Khóa, 9: Hủy)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00filelist', N'b00filelist_id_seq', N'[Hệ thống] Danh mục Quản lý bảng dữ liệu, Sequence và cấu hình Audit Log', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00fieldlist', N'b00fieldlist_id_seq', N'[Hệ thống] Khai báo quan hệ liên kết giữa bảng danh mục và bảng chứng từ phát sinh', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00lookup', N'b00lookup_id_seq', N'[Hệ thống] Cấu hình danh mục tra cứu (Lookup) dùng chung trên các form', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00userlist', N'b00userlist_id_seq', N'[Hệ thống] Danh sách tài khoản người dùng hệ thống ERP', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00rolelist', N'b00rolelist_id_seq', N'[Hệ thống] Danh mục vai trò / nhóm quyền người dùng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b00userrole', N'b00userrole_id_seq', N'[Hệ thống] Bảng gán vai trò phân quyền cho từng người dùng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20chartofaccount', N'b20chartofaccount_id_seq', N'[Kế toán & Tài chính] Hệ thống Tài khoản kế toán theo Thông tư 200 (111, 112, 131, 152, 156, 331, 511, 632...)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20currency', N'b20currency_id_seq', N'[Kế toán & Tài chính] Danh mục Loại tiền tệ hạch toán (VND, USD, EUR...)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20currencydetail', N'b20currencydetail_id_seq', N'[Kế toán & Tài chính] Bảng tỷ giá quy đổi ngoại tệ theo ngày', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20bank', N'b20bank_id_seq', N'[Kế toán & Tài chính] Danh mục Ngân hàng giao dịch', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20bankaccount', N'b20bankaccount_id_seq', N'[Kế toán & Tài chính] Danh mục Tài khoản ngân hàng của doanh nghiệp', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20cashflow', N'b20cashflow_id_seq', N'[Kế toán & Tài chính] Danh mục Khoản mục lưu chuyển tiền tệ (Cash Flow)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20expensecatg', N'b20expensecatg_id_seq', N'[Kế toán & Tài chính] Danh mục Khoản mục chi phí quản lý / bán hàng / sản xuất', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20tax', N'b20tax_id_seq', N'[Kế toán & Tài chính] Danh mục Biểu thuế GTGT (VAT 0%, 5%, 8%, 10%)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdoc', N'b30accdoc_id_seq', N'[Kế toán & Tài chính] Bảng Header Chứng từ kế toán tổng hợp, thu chi tiền mặt & ngân hàng (PT, PC, BC, BN, PK)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdoccashreceipt', N'b30accdoccashreceipt_id_seq', N'[Kế toán & Tài chính] Chi tiết Phiếu thu tiền mặt / Báo có ngân hàng (PT, BC)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdoccashpayment', N'b30accdoccashpayment_id_seq', N'[Kế toán & Tài chính] Chi tiết Phiếu chi tiền mặt / Báo nợ UNC ngân hàng (PC, BN)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocjournalentry', N'b30accdocjournalentry_id_seq', N'[Kế toán & Tài chính] Chi tiết Phiếu kế toán tổng hợp / Bút toán hạch toán khác', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocother', N'b30accdocother_id_seq', N'[Kế toán & Tài chính] Chi tiết Bút toán bù trừ công nợ / Kết chuyển cuối kỳ', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30openbalance', N'b30openbalance_id_seq', N'[Kế toán & Tài chính] Số dư đầu kỳ tài khoản kế toán và công nợ đối tượng theo năm tài chính', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30generalledger', N'b30generalledger_id_seq', N'[Kế toán & Tài chính] Sổ cái kế toán tổng hợp (phát sinh Nợ / Có chi tiết theo chứng từ, tài khoản, đối tượng)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20unit', N'b20unit_id_seq', N'[Kho & Vật tư] Danh mục Đơn vị tính vật tư hàng hóa', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20itemgroup', N'b20itemgroup_id_seq', N'[Kho & Vật tư] Danh mục Nhóm vật tư hàng hóa và tài khoản kho/giá vốn/doanh thu mặc định', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20itemcatg', N'b20itemcatg_id_seq', N'[Kho & Vật tư] Phân loại nhóm hàng hóa dịch vụ', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20item', N'b20item_id_seq', N'[Kho & Vật tư] Danh mục Vật tư, Nguyên vật liệu, Hàng hóa, Thành phẩm', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20itemunit', N'b20itemunit_id_seq', N'[Kho & Vật tư] Bảng quy đổi đơn vị tính phụ sang đơn vị tính chuẩn của vật tư', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20itemlot', N'b20itemlot_id_seq', N'[Kho & Vật tư] Danh mục Lô hàng và hạn sử dụng vật tư', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20itemprice', N'b20itemprice_id_seq', N'[Kho & Vật tư] Bảng giá bán vật tư hàng hóa theo khu vực và thời điểm hiệu lực', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20warehouse', N'b20warehouse_id_seq', N'[Kho & Vật tư] Danh mục Kho hàng lưu trữ vật tư và thành phẩm', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20location', N'b20location_id_seq', N'[Kho & Vật tư] Danh mục Vị trí / Kệ lưu trữ chi tiết trong từng kho hàng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocitem', N'b30accdocitem_id_seq', N'[Kho & Vật tư] Bảng Header Chứng từ Nhập kho / Xuất kho / Điều chuyển kho nội bộ (PN, PX, DC)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocitem1', N'b30accdocitem1_id_seq', N'[Kho & Vật tư] Chi tiết Phiếu nhập kho vật tư, thành phẩm', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocitem2', N'b30accdocitem2_id_seq', N'[Kho & Vật tư] Chi tiết Phiếu xuất kho vật tư, xuất sản xuất', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocitem3', N'b30accdocitem3_id_seq', N'[Kho & Vật tư] Chi tiết Phiếu điều chuyển kho nội bộ', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30openinventory', N'b30openinventory_id_seq', N'[Kho & Vật tư] Số dư Tồn kho đầu kỳ theo năm tài chính, kho hàng và vật tư', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30stockledger', N'b30stockledger_id_seq', N'[Kho & Vật tư] Sổ chi tiết Nhập - Xuất - Tồn kho (ghi nhận từng dòng phát sinh nhập/xuất theo chứng từ)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30currentinventory', N'b30currentinventory_id_seq', N'[Kho & Vật tư] Bảng Tồn kho tức thời hiện tại theo từng kho và vật tư', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20customerclass', N'b20customerclass_id_seq', N'[Mua hàng & Bán hàng] Phân nhóm khách hàng / nhà cung cấp', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20customer', N'b20customer_id_seq', N'[Mua hàng & Bán hàng] Danh mục Đối tượng (Khách hàng, Nhà cung cấp, Đối tác)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20contact', N'b20contact_id_seq', N'[Mua hàng & Bán hàng] Danh bạ Người liên hệ tại khách hàng / nhà cung cấp', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20territory', N'b20territory_id_seq', N'[Mua hàng & Bán hàng] Danh mục Khu vực địa lý / Thị trường tiêu thụ', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20saleschannel', N'b20saleschannel_id_seq', N'[Mua hàng & Bán hàng] Danh mục Kênh bán hàng (B2B, Đại lý, Bán lẻ, Online)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20ordertype', N'b20ordertype_id_seq', N'[Mua hàng & Bán hàng] Danh mục Loại đơn hàng / Hợp đồng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30bizdocpo', N'b30bizdocpo_id_seq', N'[Mua hàng & Bán hàng] Bảng Header Đơn đặt hàng mua (Purchase Order - PO)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30bizdocdetailpo', N'b30bizdocdetailpo_id_seq', N'[Mua hàng & Bán hàng] Chi tiết mặt hàng trên Đơn đặt hàng mua (PO Detail)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30bizdocso', N'b30bizdocso_id_seq', N'[Mua hàng & Bán hàng] Bảng Header Đơn đặt hàng bán (Sales Order - SO)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30bizdocdetailso', N'b30bizdocdetailso_id_seq', N'[Mua hàng & Bán hàng] Chi tiết mặt hàng trên Đơn đặt hàng bán (SO Detail)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocpurchase', N'b30accdocpurchase_id_seq', N'[Mua hàng & Bán hàng] Bảng Header Hóa đơn / Chứng từ Mua hàng nhập kho (PM, PN)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocpurchase1', N'b30accdocpurchase1_id_seq', N'[Mua hàng & Bán hàng] Chi tiết mặt hàng trên Hóa đơn / Phiếu nhập mua hàng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocsales', N'b30accdocsales_id_seq', N'[Mua hàng & Bán hàng] Bảng Header Hóa đơn Bán hàng / Doanh thu (HD)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30accdocsales1', N'b30accdocsales1_id_seq', N'[Mua hàng & Bán hàng] Chi tiết mặt hàng bán ra trên Hóa đơn bán hàng (số lượng, đơn giá, giá vốn, doanh thu, thuế)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30duedocpurchase', N'b30duedocpurchase_id_seq', N'[Mua hàng & Bán hàng] Sổ theo dõi Công nợ Phải trả nhà cung cấp theo từng hóa đơn và hạn thanh toán', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30duedocsales', N'b30duedocsales_id_seq', N'[Mua hàng & Bán hàng] Sổ theo dõi Công nợ Phải thu khách hàng theo từng hóa đơn và hạn thanh toán', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20asset', N'b20asset_id_seq', N'[TSCĐ & Sản xuất] Danh mục Tài sản cố định và Công cụ dụng cụ', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20assettranstype', N'b20assettranstype_id_seq', N'[TSCĐ & Sản xuất] Danh mục Loại nghiệp vụ tăng/giảm/khấu hao tài sản', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30assetdoc', N'b30assetdoc_id_seq', N'[TSCĐ & Sản xuất] Chứng từ biến động và khấu hao Tài sản cố định', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20bom', N'b20bom_id_seq', N'[TSCĐ & Sản xuất] Bảng Header Định mức nguyên vật liệu sản xuất (BOM)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20bomdetail', N'b20bomdetail_id_seq', N'[TSCĐ & Sản xuất] Chi tiết nguyên vật liệu cấu thành sản phẩm trong BOM', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20costcentre', N'b20costcentre_id_seq', N'[TSCĐ & Sản xuất] Danh mục Trung tâm chi phí / Phân xưởng tập hợp giá thành', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20costfactor', N'b20costfactor_id_seq', N'[TSCĐ & Sản xuất] Danh mục Yếu tố chi phí cấu thành giá thành (NVL trực tiếp, Nhân công, SXC)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20pmproject', N'b20pmproject_id_seq', N'[TSCĐ & Sản xuất] Danh mục Dự án / Hợp đồng / Vụ việc theo dõi doanh thu - chi phí', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30statsdoc', N'b30statsdoc_id_seq', N'[TSCĐ & Sản xuất] Bảng Header Lệnh sản xuất / Phiếu thống kê sản lượng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30statsdocdetail', N'b30statsdocdetail_id_seq', N'[TSCĐ & Sản xuất] Chi tiết Lệnh sản xuất và sản lượng thực hiện theo BOM', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20dept', N'b20dept_id_seq', N'[Nhân sự & Hành chính] Danh mục Bộ phận / Phòng ban trong doanh nghiệp', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20employee', N'b20employee_id_seq', N'[Nhân sự & Hành chính] Danh mục Hồ sơ Nhân viên', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20hrmshift', N'b20hrmshift_id_seq', N'[Nhân sự & Hành chính] Danh mục Ca làm việc và khung giờ chấm công', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20hrmsalarytype', N'b20hrmsalarytype_id_seq', N'[Nhân sự & Hành chính] Danh mục Khoản mục thu nhập / Phụ cấp / Khấu trừ lương', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30hrmdoc', N'b30hrmdoc_id_seq', N'[Nhân sự & Hành chính] Bảng Header Hồ sơ / Quyết định nhân sự (Thuyên chuyển, Bổ nhiệm, Nghỉ phép)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30hrmdocdetail', N'b30hrmdocdetail_id_seq', N'[Nhân sự & Hành chính] Chi tiết quyết định nhân sự theo từng nhân viên', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30hrmlabourcontract', N'b30hrmlabourcontract_id_seq', N'[Nhân sự & Hành chính] Danh sách Hợp đồng lao động nhân viên', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30hrmattendance', N'b30hrmattendance_id_seq', N'[Nhân sự & Hành chính] Bảng chấm công tổng hợp theo ngày / nhân viên / bộ phận', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30hrmpayroll', N'b30hrmpayroll_id_seq', N'[Nhân sự & Hành chính] Bảng tính lương, công chuẩn, tăng ca, bảo hiểm và thực lĩnh hàng tháng', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b20stationery', N'b20stationery_id_seq', N'[Nhân sự & Hành chính] Danh mục Văn phòng phẩm định mức', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30stationeryreq', N'b30stationeryreq_id_seq', N'[Nhân sự & Hành chính] Bảng Header Phiếu đề nghị cấp phát Văn phòng phẩm (VP)', N'*');
INSERT INTO dbo.b00filelist (tablename, sequencename, createlogcollist_, xmllogcollist_) VALUES (N'b30stationeryreqdetail', N'b30stationeryreqdetail_id_seq', N'[Nhân sự & Hành chính] Chi tiết danh sách Văn phòng phẩm trên Phiếu đề nghị cấp phát', N'*');
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Asset', N'Id', N'B30AccDocCashPayment', N'AssetId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Asset', N'Id', N'B30AccDocJournalEntry', N'AssetId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20AssetTransType', N'Code', N'B30AssetDoc', N'AssetTransType', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Bank', N'Id', N'B20BankAccount', N'BankId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20BankAccount', N'Id', N'B30AccDoc', N'BankAccId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20BankAccount', N'Id', N'B30AccDoc', N'BeneficiaryBankAccId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20BankAccount', N'Id', N'B30AccDocJournalEntry', N'BankAccId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20BankAccount', N'Id', N'B30OpenBalance', N'BankAccId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20BOM', N'Id', N'B30StatsDocDetail', N'BOMId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CashFlow', N'Id', N'B30AccDoc', N'CashFlowId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CashFlow', N'Id', N'B30AccDocCashPayment', N'CashFlowId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CashFlow', N'Id', N'B30AccDocCashReceipt', N'CashFlowId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CashFlow', N'Id', N'B30AccDocJournalEntry', N'CashFlowId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B00DmCt', N'Tk_Co_Ct', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B00DmCt', N'Tk_No_Ct', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20Asset', N'AssetAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ChartOfAccount', N'ClassCode3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20CostFactor', N'CreditAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20CostFactor', N'DebitAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20CostFactor', N'ExpenseAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'COGSAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'COGSAccount1', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'COGSAccount2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'COGSAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'ItemAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'ItemAccount1', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'ItemAccount2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'ItemAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesAccount1', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesAccount2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesDiscountAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesDiscountAccount1', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesDiscountAccount2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesDiscountAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesReturnAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesReturnAccount1', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesReturnAccount2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20ItemGroup', N'SalesReturnAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B20Tax', N'Account', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'CreditAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'CreditAccount8', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'DebitAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashPayment', N'DebitAccount8', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashReceipt', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashReceipt', N'CreditAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashReceipt', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocCashReceipt', N'DebitAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem', N'CreditAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem', N'DebitAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem1', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem1', N'CreditAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem1', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem1', N'DebitAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem2', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem2', N'CreditAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem2', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem2', N'DebitAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem3', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem3', N'CreditAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem3', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocItem3', N'DebitAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocJournalEntry', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocJournalEntry', N'CreditAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocJournalEntry', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocJournalEntry', N'DebitAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocOther', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocOther', N'CreditAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocOther', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocOther', N'DebitAccount7', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'CreditAccount10', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'CreditAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'CreditAccount5', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'CreditAccount6', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DebitAccount10', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DebitAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DebitAccount5', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DebitAccount6', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'DeliveryAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocPurchase1', N'OutsideAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales', N'CreditAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales', N'DebitAccount3', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount10', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount11', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount2', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount4', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'CreditAccount6', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount10', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount11', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount2', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount3', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount4', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'DebitAccount6', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AccDocSales1', N'OutsideAccount', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AssetDoc', N'DeprCreditAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AssetDoc', N'DeprDebitAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30AssetDoc', N'DisposalAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30DueDocPurchase', N'Account', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30DueDocSales', N'Account', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30OpenBalance', N'Account', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30StockLedger', N'CreditAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ChartOfAccount', N'Code', N'B30StockLedger', N'DebitAccount', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Contact', N'Id', N'B30BizDocPO', N'ContactId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Contact', N'Id', N'B30BizDocSO', N'ContactId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDoc', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocCashPayment', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocCashReceipt', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocItem', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocItem1', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocItem2', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocItem3', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocJournalEntry', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocOther', N'CreditCostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocOther', N'DebitCostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocPurchase', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocPurchase1', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocSales', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AccDocSales1', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30AssetDoc', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30BizDocDetailPO', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30BizDocDetailSO', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30BizDocPO', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30BizDocSO', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20CostCentre', N'Id', N'B30StockLedger', N'CostCentreId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B20Customer', N'CusCurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B20Territory', N'AcceptedCurrencyList', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B20Territory', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30AccDocItem', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30AccDocOther', N'CreditCurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30AccDocOther', N'DebitCurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30BizDocPO', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30BizDocSO', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30DueDocPurchase', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30DueDocSales', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Currency', N'Code', N'B30OpenBalance', N'CurrencyCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B00UserList', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B20BankAccount', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B20Employee', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B20PmProject', N'BeneficiaryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B20PmProject', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B20Warehouse', N'OwnerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDoc', N'BankId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDoc', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocCashPayment', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocCashReceipt', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocItem', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocItem1', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocItem2', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocItem3', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocJournalEntry', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocOther', N'CreditCustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocOther', N'DebitCustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocPurchase', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocPurchase1', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocSales', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocSales1', N'CustomerId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AssetDoc', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30BizDocDetailPO', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30BizDocDetailSO', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30BizDocPO', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30BizDocSO', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30DueDocPurchase', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30DueDocSales', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30OpenBalance', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30StatsDoc', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30StockLedger', N'CustomerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B20Dept', N'SuperiorDeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B20Employee', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDoc', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocCashPayment', N'DeptId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocCashReceipt', N'DeptId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocItem', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocItem1', N'DeptId', N'B30AccDocItemHdr', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocItem2', N'DeptId', N'B30AccDocItemHdr', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocItem3', N'DeptId', N'B30AccDocItemHdr', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocJournalEntry', N'DeptId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocOther', N'CreditDeptId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocOther', N'DebitDeptId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocPurchase', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocPurchase1', N'DeptId', N'B30AccDocPurchaseHdr', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocSales', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AccDocSales1', N'DeptId', N'B30AccDocSalesHdr', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AssetDoc', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30AssetDoc', N'OldDeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30BizDocPO', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30BizDocSO', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30HrmAttendance', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30HrmDoc', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30HrmDocDetail', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30HrmDocDetail', N'DeptId0', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30HrmPayroll', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30OpenBalance', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30StatsDoc', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Dept', N'Id', N'B30StockLedger', N'DeptId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B00UserList', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B20BOM', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B20Customer', N'EmployeeId_Salesman', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B20Employee', N'ManagerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B20PmProject', N'ManagerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDoc', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocCashPayment', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocCashReceipt', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocItem', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocItem', N'TransporterId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocItem1', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocItem2', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocItem3', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocJournalEntry', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocOther', N'CreditEmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocOther', N'DebitEmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocPurchase', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocPurchase1', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocSales', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AccDocSales1', N'EmployeeId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30AssetDoc', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30BizDocPO', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30BizDocPO', N'EmployeeId2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30BizDocSO', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30BizDocSO', N'EmployeeId2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30DueDocPurchase', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30DueDocSales', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmAttendance', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmDoc', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmDoc', N'SignerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmDocDetail', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmDocDetail', N'ManagerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmDocDetail', N'ManagerId0', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmLabourContract', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmLabourContract', N'SignerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30HrmPayroll', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30OpenBalance', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30StatsDoc', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30StatsDoc', N'EmployeeId0', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30StatsDoc', N'ManagerId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Employee', N'Id', N'B30StockLedger', N'EmployeeId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B20CostFactor', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDoc', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocCashPayment', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocCashReceipt', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocItem', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocItem1', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocItem2', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocItem3', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocJournalEntry', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocOther', N'CreditExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocOther', N'DebitExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocPurchase', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocPurchase1', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocSales', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AccDocSales1', N'ExpenseCatgId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30AssetDoc', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30OpenBalance', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ExpenseCatg', N'Id', N'B30StockLedger', N'ExpenseCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20HrmSalaryType', N'Code', N'B30HrmLabourContract', N'SalaryType', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20HrmShift', N'Id', N'B30StatsDoc', N'ShiftId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20HrmShift', N'Id', N'B30StatsDocDetail', N'ShiftId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B20BOM', N'ItemId0', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B20BOMDetail', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B20CostFactor', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B20ItemPrice', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocItem', N'ReceiptItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocItem1', N'ItemId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocItem2', N'ItemId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocItem3', N'ItemId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocPurchase1', N'ItemId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30AccDocSales1', N'ItemId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30BizDocDetailPO', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30BizDocDetailSO', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30CurrentInventory', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30OpenInventory', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30StatsDocDetail', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Item', N'Id', N'B30StockLedger', N'ItemId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ItemCatg', N'Id', N'B20Customer', N'ItemCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ItemCatg', N'Id', N'B20ItemGroup', N'ItemCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ItemGroup', N'Id', N'B20Item', N'ItemGroupId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ItemLot', N'Code', N'B30StatsDocDetail', N'ItemLotCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Location', N'Id', N'B30StatsDocDetail', N'LocationId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocPurchase1', N'TaxCode', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20SalesChannel', N'Id', N'B20Customer', N'SalesChannelId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20SalesChannel', N'Id', N'B30AccDocItem', N'SalesChannelId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20SalesChannel', N'Id', N'B30AccDocSales', N'SalesChannelId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20SalesChannel', N'Id', N'B30AccDocSales1', N'SalesChannelId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B20Tax', N'ClassCode2', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDoc', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocItem', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocItem1', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocItem2', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocItem3', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocPurchase', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocPurchase1', N'AtchTaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocSales', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30AccDocSales1', N'TaxCode', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30BizDocDetailPO', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Tax', N'Code', N'B30BizDocDetailSO', N'TaxCode', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B20Customer', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B20ItemPrice', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDoc', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocCashPayment', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocCashReceipt', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocItem', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocItem1', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocItem2', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocItem3', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocJournalEntry', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocPurchase', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocPurchase1', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocSales', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30AccDocSales1', N'TerritoryId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30BizDocPO', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30BizDocSO', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Territory', N'Id', N'B30StockLedger', N'TerritoryId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B20Location', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocItem', N'ReceiptWarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocItem', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocItem1', N'WarehouseId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocItem2', N'WarehouseId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocItem3', N'WarehouseId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocPurchase', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocPurchase1', N'WarehouseId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocSales', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30AccDocSales1', N'WarehouseId', N'B30AccDoc', N'Stt', N'Stt', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30BizDocDetailPO', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30BizDocDetailSO', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30CurrentInventory', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30OpenInventory', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30StatsDocDetail', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30StockLedger', N'ReceiptWarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Warehouse', N'Id', N'B30StockLedger', N'WarehouseId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20Customer', N'Id', N'B30AccDocItem', N'TransporterId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20ItemCatg', N'Id', N'B20Item', N'ItemCatgId', N'', N'', N'', 0);
INSERT INTO dbo.b00fieldlist (mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_, comma_separated) VALUES (N'B20stationery', N'Id', N'B30stationeryreqdetail', N'StationeryId', N'B30stationeryreq', N'Id', N'StationeryReqId', 0);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'ITEM', N'Danh mục vật tư hàng hóa', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'WAREHOUSE', N'Danh mục kho hàng', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'CUSTOMER', N'Danh mục khách hàng & NCC', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'EMPLOYEE', N'Danh mục nhân viên', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'HD', N'Hóa đơn bán hàng', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'PN', N'Phiếu nhập kho', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'PX', N'Phiếu xuất kho', 1);
INSERT INTO dbo.b00command (commandkey, text, isactive) VALUES (N'VP', N'Phiếu cấp phát VPP', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Item', N'b20item', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Warehouse', N'b20warehouse', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Customer', N'b20customer', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Employee', N'b20employee', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Dept', N'b20dept', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Account', N'b20chartofaccount', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00lookup (lookupkey, lookuptable, valuemember, displaymember, hiddenvaluemember, isactive) VALUES (N'Stationery', N'b20stationery', N'Code', N'Name', N'Id', 1);
INSERT INTO dbo.b00rolelist (id, rolename, roledesc, isactive) VALUES (1, N'Admin', N'Quản trị hệ thống', 1);
INSERT INTO dbo.b00rolelist (id, rolename, roledesc, isactive) VALUES (2, N'Accountant', N'Kế toán viên', 1);
INSERT INTO dbo.b00rolelist (id, rolename, roledesc, isactive) VALUES (3, N'WarehouseKeeper', N'Thủ kho', 1);
INSERT INTO dbo.b00userlist (id, username, fullname, isactive) VALUES (1, N'admin_demo', N'Quản trị viên Demo', 1);
INSERT INTO dbo.b00userlist (id, username, fullname, isactive) VALUES (2, N'ketoan_demo', N'Nguyễn Thu Hà', 1);
INSERT INTO dbo.b00userlist (id, username, fullname, isactive) VALUES (3, N'thukho_demo', N'Trần Minh Đức', 1);
INSERT INTO dbo.b00userrole (id, userid, roleid, isactive) VALUES (1, 1, 1, 1);
INSERT INTO dbo.b00userrole (id, userid, roleid, isactive) VALUES (2, 2, 2, 1);
INSERT INTO dbo.b00userrole (id, userid, roleid, isactive) VALUES (3, 3, 3, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (1, -1, 0, N'A01', N'1111', N'Tiền Việt Nam', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (2, -1, 0, N'A01', N'1121', N'Tiền gửi ngân hàng VND', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (3, -1, 0, N'A01', N'131', N'Phải thu của khách hàng', 1, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (4, -1, 0, N'A01', N'152', N'Nguyên liệu, vật liệu', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (5, -1, 0, N'A01', N'155', N'Thành phẩm', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (6, -1, 0, N'A01', N'1561', N'Giá mua hàng hóa', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (7, -1, 0, N'A01', N'211', N'Tài sản cố định hữu hình', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (8, -1, 0, N'A01', N'214', N'Hao mòn tài sản cố định', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (9, -1, 0, N'A01', N'331', N'Phải trả cho người bán', 1, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (10, -1, 0, N'A01', N'33311', N'Thuế GTGT đầu ra phải nộp', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (11, -1, 0, N'A01', N'1331', N'Thuế GTGT được khấu trừ', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (12, -1, 0, N'A01', N'334', N'Phải trả người lao động', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (13, -1, 0, N'A01', N'5111', N'Doanh thu bán hàng hóa', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (14, -1, 0, N'A01', N'632', N'Giá vốn hàng bán', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (15, -1, 0, N'A01', N'641', N'Chi phí bán hàng', 0, 1);
INSERT INTO dbo.b20chartofaccount (id, parentid, isgroup, branchcode, code, name, customeraccount, isactive) VALUES (16, -1, 0, N'A01', N'642', N'Chi phí quản lý doanh nghiệp', 0, 1);
INSERT INTO dbo.b20currency (id, code, name, isactive) VALUES (1, N'VND', N'Việt Nam Đồng', 1);
INSERT INTO dbo.b20currency (id, code, name, isactive) VALUES (2, N'USD', N'Đô la Mỹ', 1);
INSERT INTO dbo.b20currency (id, code, name, isactive) VALUES (3, N'EUR', N'Euro', 1);
INSERT INTO dbo.b20currencydetail (id, code, buyingexchangerate, sellingexchangerate, startdate, isactive) VALUES (1, N'USD', 25250, 25450, N'2026-01-01', 1);
INSERT INTO dbo.b20currencydetail (id, code, buyingexchangerate, sellingexchangerate, startdate, isactive) VALUES (2, N'EUR', 27100, 27400, N'2026-01-01', 1);
INSERT INTO dbo.b20bank (id, branchcode, code, name, shortname, isactive) VALUES (1, N'A01', N'VCB', N'Ngân hàng TMCP Ngoại thương Việt Nam (Vietcombank)', N'VCB', 1);
INSERT INTO dbo.b20bank (id, branchcode, code, name, shortname, isactive) VALUES (2, N'A01', N'BIDV', N'Ngân hàng TMCP Đầu tư và Phát triển Việt Nam', N'BIDV', 1);
INSERT INTO dbo.b20bank (id, branchcode, code, name, shortname, isactive) VALUES (3, N'A01', N'TCB', N'Ngân hàng TMCP Kỹ thương Việt Nam (Techcombank)', N'TCB', 1);
INSERT INTO dbo.b20bankaccount (id, branchcode, bankid, bankaccountno, glaccount, description, isactive) VALUES (1, N'A01', 1, N'0011009988776', N'1121', N'TK VCB VND - Hội sở Hà Nội', 1);
INSERT INTO dbo.b20bankaccount (id, branchcode, bankid, bankaccountno, glaccount, description, isactive) VALUES (2, N'A02', 2, N'3101000889911', N'1121', N'TK BIDV VND - Chi nhánh HCM', 1);
INSERT INTO dbo.b20cashflow (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'CF01', N'Tiền thu từ bán hàng và cung cấp dịch vụ', 1);
INSERT INTO dbo.b20cashflow (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'CF02', N'Tiền chi trả cho người cung cấp hàng hóa', 1);
INSERT INTO dbo.b20expensecatg (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'CP01', N'Chi phí vận chuyển & kho bãi', 1);
INSERT INTO dbo.b20expensecatg (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'CP02', N'Chi phí hành chính văn phòng', 1);
INSERT INTO dbo.b20tax (id, code, name, rate, isactive) VALUES (1, N'VAT08', N'Thuế GTGT 8%', 8.0, 1);
INSERT INTO dbo.b20tax (id, code, name, rate, isactive) VALUES (2, N'VAT10', N'Thuế GTGT 10%', 10.0, 1);
INSERT INTO dbo.b20tax (id, code, name, rate, isactive) VALUES (3, N'VAT00', N'Thuế GTGT 0%', 0.0, 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Kg', N'Kilogram', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Cuộn', N'Cuộn dây/thép', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Cây', N'Cây ống/thép', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Thùng', N'Thùng đóng gói', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Cái', N'Chiếc/Cái', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Bộ', N'Bộ sản phẩm', 1);
INSERT INTO dbo.b20unit (branchcode, code, description, isactive) VALUES (N'A01', N'Ram', N'Ram giấy A4', 1);
INSERT INTO dbo.b20itemgroup (id, parentid, isgroup, branchcode, code, name, itemaccount, cogsaccount, salesaccount, isactive) VALUES (1, -1, 1, N'A01', N'GRP-THEP', N'Thép xây dựng & công nghiệp', N'1561', N'632', N'5111', 1);
INSERT INTO dbo.b20itemgroup (id, parentid, isgroup, branchcode, code, name, itemaccount, cogsaccount, salesaccount, isactive) VALUES (2, -1, 1, N'A01', N'GRP-DIEN', N'Thiết bị & Dây cáp điện', N'1561', N'632', N'5111', 1);
INSERT INTO dbo.b20itemgroup (id, parentid, isgroup, branchcode, code, name, itemaccount, cogsaccount, salesaccount, isactive) VALUES (3, -1, 1, N'A01', N'GRP-NHUA', N'Ống nhựa & Phụ kiện', N'1561', N'632', N'5111', 1);
INSERT INTO dbo.b20itemgroup (id, parentid, isgroup, branchcode, code, name, itemaccount, cogsaccount, salesaccount, isactive) VALUES (4, -1, 1, N'A01', N'GRP-BAOBI', N'Bao bì & Đóng gói', N'152', N'632', N'5111', 1);
INSERT INTO dbo.b20itemgroup (id, parentid, isgroup, branchcode, code, name, itemaccount, cogsaccount, salesaccount, isactive) VALUES (5, -1, 1, N'A01', N'GRP-HOACHAT', N'Hóa chất & Sơn công nghiệp', N'152', N'632', N'5111', 1);
INSERT INTO dbo.b20itemcatg (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'HANGHOA', N'Hàng hóa thương mại', 1);
INSERT INTO dbo.b20itemcatg (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'NGUYENLIEU', N'Nguyên vật liệu', 1);
INSERT INTO dbo.b20itemcatg (id, branchcode, code, name, isactive) VALUES (3, N'A01', N'THANHPHAM', N'Thành phẩm sản xuất', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (1, -1, 0, N'A01', N'THEP-001', N'8930000000001', N'Thép cuộn D6 - Hòa Phát', N'Kg', 1, 1, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (1, N'A01', 1, N'Kg', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (1, 1, N'STD', 19500, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (1, N'LOT2026-001', N'Lô nhập 01/2026 - THEP-001', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (2, -1, 0, N'A01', N'THEP-002', N'8930000000002', N'Thép cuộn D8 - Pomina', N'Kg', 1, 1, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (2, N'A01', 2, N'Kg', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (2, 2, N'STD', 19800, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (2, N'LOT2026-002', N'Lô nhập 01/2026 - THEP-002', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (3, -1, 0, N'A01', N'THEP-003', N'8930000000003', N'Thép thanh vằn D12 - Việt Nhật', N'Cây', 1, 1, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (3, N'A01', 3, N'Cây', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (3, 3, N'STD', 172000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (3, N'LOT2026-003', N'Lô nhập 01/2026 - THEP-003', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (4, -1, 0, N'A01', N'THEP-TP01', N'8930000000004', N'Khung giàn thép gia công hoàn thiện', N'Bộ', 1, 1, 3, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (4, N'A01', 4, N'Bộ', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (4, 4, N'STD', 3150000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (4, N'LOT2026-004', N'Lô nhập 01/2026 - THEP-TP01', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (5, -1, 0, N'A01', N'DIEN-001', N'8930000000005', N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 1, 2, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (5, N'A01', 5, N'Cuộn', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (5, 5, N'STD', 510000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (5, N'LOT2026-005', N'Lô nhập 01/2026 - DIEN-001', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (6, -1, 0, N'A01', N'DIEN-002', N'8930000000006', N'Dây cáp điện Trần Phú 2x2.5', N'Cuộn', 1, 2, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (6, N'A01', 6, N'Cuộn', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (6, 6, N'STD', 1080000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (6, N'LOT2026-006', N'Lô nhập 01/2026 - DIEN-002', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (7, -1, 0, N'A01', N'DIEN-003', N'8930000000007', N'Aptomat MCB Schneider 2P 32A', N'Cái', 1, 2, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (7, N'A01', 7, N'Cái', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (7, 7, N'STD', 240000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (7, N'LOT2026-007', N'Lô nhập 01/2026 - DIEN-003', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (8, -1, 0, N'A01', N'DIEN-004', N'8930000000008', N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 1, 2, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (8, N'A01', 8, N'Cái', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (8, 8, N'STD', 1450000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (8, N'LOT2026-008', N'Lô nhập 01/2026 - DIEN-004', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (9, -1, 0, N'A01', N'NHUA-001', N'8930000000009', N'Ống nhựa uPVC Tiền Phong D21', N'Cây', 1, 3, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (9, N'A01', 9, N'Cây', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (9, 9, N'STD', 62000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (9, N'LOT2026-009', N'Lô nhập 01/2026 - NHUA-001', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (10, -1, 0, N'A01', N'NHUA-002', N'8930000000010', N'Ống nhựa PPR Bình Minh D27', N'Cây', 1, 3, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (10, N'A01', 10, N'Cây', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (10, 10, N'STD', 95000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (10, N'LOT2026-010', N'Lô nhập 01/2026 - NHUA-002', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (11, -1, 0, N'A01', N'NHUA-003', N'8930000000011', N'Van bi nhựa Hoa Sen D34', N'Cái', 1, 3, 1, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (11, N'A01', 11, N'Cái', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (11, 11, N'STD', 70000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (11, N'LOT2026-011', N'Lô nhập 01/2026 - NHUA-003', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (12, -1, 0, N'A01', N'BB-001', N'8930000000012', N'Thùng carton 3 lớp 40x30x20', N'Thùng', 1, 4, 2, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (12, N'A01', 12, N'Thùng', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (12, 12, N'STD', 16000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (12, N'LOT2026-012', N'Lô nhập 01/2026 - BB-001', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (13, -1, 0, N'A01', N'BB-002', N'8930000000013', N'Thùng carton 5 lớp 50x40x40', N'Thùng', 1, 4, 2, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (13, N'A01', 13, N'Thùng', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (13, 13, N'STD', 26000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (13, N'LOT2026-013', N'Lô nhập 01/2026 - BB-002', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (14, -1, 0, N'A01', N'BB-003', N'8930000000014', N'Màng PE quấn pallet 50cm', N'Cuộn', 1, 4, 2, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (14, N'A01', 14, N'Cuộn', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (14, 14, N'STD', 130000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (14, N'LOT2026-014', N'Lô nhập 01/2026 - BB-003', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (15, -1, 0, N'A01', N'HC-001', N'8930000000015', N'Sơn lót Epoxy 2 thành phần', N'Thùng', 1, 5, 2, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (15, N'A01', 15, N'Thùng', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (15, 15, N'STD', 1850000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (15, N'LOT2026-015', N'Lô nhập 01/2026 - HC-001', N'2026-01-05', 1);
INSERT INTO dbo.b20item (id, parentid, isgroup, branchcode, code, barcode, name, unit, itemtype, itemgroupid, itemcatgid, isactive) VALUES (16, -1, 0, N'A01', N'HC-002', N'8930000000016', N'Dung môi pha sơn công nghiệp', N'Thùng', 1, 5, 2, 1);
INSERT INTO dbo.b20itemunit (id, branchcode, itemid, unit, convertrate, isactive) VALUES (16, N'A01', 16, N'Thùng', 1.0, 1);
INSERT INTO dbo.b20itemprice (id, itemid, variantcode, unitprice, effectivedate, validuntildate, territoryid) VALUES (16, 16, N'STD', 890000, N'2026-01-01', N'2026-12-31', 1);
INSERT INTO dbo.b20itemlot (id, code, name, receiptdate, isactive) VALUES (16, N'LOT2026-016', N'Lô nhập 01/2026 - HC-002', N'2026-01-05', 1);
INSERT INTO dbo.b20warehouse (id, parentid, isgroup, branchcode, code, name, address, isactive) VALUES (1, -1, 0, N'A01', N'K01', N'Kho tổng Hà Nội', N'KCN Thăng Long, Đông Anh, Hà Nội', 1);
INSERT INTO dbo.b20warehouse (id, parentid, isgroup, branchcode, code, name, address, isactive) VALUES (2, -1, 0, N'A01', N'K02', N'Kho Hải Phòng', N'KCN VSIP, Thủy Nguyên, Hải Phòng', 1);
INSERT INTO dbo.b20warehouse (id, parentid, isgroup, branchcode, code, name, address, isactive) VALUES (3, -1, 0, N'A01', N'K03', N'Kho Đà Nẵng', N'KCN Hòa Khánh, Liên Chiểu, Đà Nẵng', 1);
INSERT INTO dbo.b20warehouse (id, parentid, isgroup, branchcode, code, name, address, isactive) VALUES (4, -1, 0, N'A02', N'K04', N'Kho TP. Hồ Chí Minh', N'KCN Tân Bình, TP. Hồ Chí Minh', 1);
INSERT INTO dbo.b20warehouse (id, parentid, isgroup, branchcode, code, name, address, isactive) VALUES (5, -1, 0, N'A02', N'K05', N'Kho Bình Dương', N'KCN Sóng Thần, Dĩ An, Bình Dương', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (1, N'A01', 1, N'K01-A1', N'Kệ A1 tại K01', N'A1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (2, N'A01', 1, N'K01-B1', N'Kệ B1 tại K01', N'B1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (3, N'A01', 2, N'K02-A1', N'Kệ A1 tại K02', N'A1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (4, N'A01', 2, N'K02-B1', N'Kệ B1 tại K02', N'B1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (5, N'A01', 3, N'K03-A1', N'Kệ A1 tại K03', N'A1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (6, N'A01', 3, N'K03-B1', N'Kệ B1 tại K03', N'B1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (7, N'A02', 4, N'K04-A1', N'Kệ A1 tại K04', N'A1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (8, N'A02', 4, N'K04-B1', N'Kệ B1 tại K04', N'B1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (9, N'A02', 5, N'K05-A1', N'Kệ A1 tại K05', N'A1', 1);
INSERT INTO dbo.b20location (id, branchcode, warehouseid, code, name, rackno, isactive) VALUES (10, N'A02', 5, N'K05-B1', N'Kệ B1 tại K05', N'B1', 1);
INSERT INTO dbo.b20territory (id, branchcode, code, name, currencycode, isactive) VALUES (1, N'A01', N'MB', N'Miền Bắc', N'VND', 1);
INSERT INTO dbo.b20territory (id, branchcode, code, name, currencycode, isactive) VALUES (2, N'A01', N'MT', N'Miền Trung', N'VND', 1);
INSERT INTO dbo.b20territory (id, branchcode, code, name, currencycode, isactive) VALUES (3, N'A01', N'MN', N'Miền Nam', N'VND', 1);
INSERT INTO dbo.b20saleschannel (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'B2B', N'Kênh dự án & Doanh nghiệp', 1);
INSERT INTO dbo.b20saleschannel (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'DEALER', N'Kênh đại lý phân phối', 1);
INSERT INTO dbo.b20saleschannel (id, branchcode, code, name, isactive) VALUES (3, N'A01', N'ONLINE', N'Kênh thương mại điện tử', 1);
INSERT INTO dbo.b20customerclass (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'KH_VIP', N'Khách hàng chiến lược', 1);
INSERT INTO dbo.b20customerclass (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'KH_THUONG', N'Khách hàng phổ thông', 1);
INSERT INTO dbo.b20customerclass (id, branchcode, code, name, isactive) VALUES (3, N'A01', N'NCC_CHINH', N'Nhà cung cấp chính', 1);
INSERT INTO dbo.b20ordertype (id, code, name, isactive) VALUES (1, N'STD', N'Đơn hàng tiêu chuẩn', 1);
INSERT INTO dbo.b20ordertype (id, code, name, isactive) VALUES (2, N'CONTRACT', N'Đơn hàng theo hợp đồng nguyên tắc', 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (1, N'A01', N'BGD', N'Ban Giám đốc', 1, 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (2, N'A01', N'PKT', N'Phòng Kế toán - Tài chính', 1, 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (3, N'A01', N'PKD', N'Phòng Kinh doanh', 1, 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (4, N'A01', N'PKV', N'Phòng Kho vận & Mua hàng', 1, 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (5, N'A01', N'PSX', N'Phòng Sản xuất & Kỹ thuật', 1, 1);
INSERT INTO dbo.b20dept (id, branchcode, code, name, ishrm, isactive) VALUES (6, N'A01', N'PNS', N'Phòng Hành chính Nhân sự', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (1, N'A01', 1, N'NV001', N'Nguyễn Hoàng Long', N'Giám đốc điều hành', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (2, N'A01', 2, N'NV002', N'Trần Thị Minh Anh', N'Kế toán trưởng', 0, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (3, N'A01', 2, N'NV003', N'Lê Thị Thu Hương', N'Kế toán công nợ', 0, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (4, N'A01', 3, N'NV004', N'Phạm Quốc Bảo', N'Trưởng phòng Kinh doanh', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (5, N'A01', 3, N'NV005', N'Vũ Ngọc Lan', N'Chuyên viên Kinh doanh B2B', 0, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (6, N'A01', 3, N'NV006', N'Đỗ Tuấn Kiệt', N'Chuyên viên Kinh doanh', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (7, N'A01', 4, N'NV007', N'Hoàng Văn Nam', N'Trưởng bộ phận Kho vận', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (8, N'A01', 4, N'NV008', N'Bùi Đức Thắng', N'Thủ kho K01', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (9, N'A01', 5, N'NV009', N'Ngô Quang Vinh', N'Kỹ sư sản xuất', 1, 1);
INSERT INTO dbo.b20employee (id, branchcode, deptid, code, name, job, gender, isactive) VALUES (10, N'A01', 6, N'NV010', N'Đặng Mai Phương', N'Chuyên viên Hành chính Nhân sự', 0, 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (1, N'A01', N'KH001', N'Công ty Cổ phần Xây dựng Hưng Thịnh', N'Hà Nội', 1, 1, 1, 1, 5, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (1, N'A01', N'LH-KH001', N'Đại diện KH001', N'0900000001', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (2, N'A01', N'KH002', N'Công ty TNHH Đầu tư Hạ tầng Đại Dương', N'Hải Phòng', 1, 1, 1, 1, 5, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (2, N'A01', N'LH-KH002', N'Đại diện KH002', N'0900000002', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (3, N'A01', N'KH003', N'Công ty Cổ phần Cơ điện Hải Long', N'Đà Nẵng', 1, 1, 2, 2, 6, 45, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (3, N'A01', N'LH-KH003', N'Đại diện KH003', N'0900000003', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (4, N'A01', N'KH004', N'Tổng Công ty Xây lắp Thành Công', N'TP. Hồ Chí Minh', 1, 1, 3, 1, 5, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (4, N'A01', N'LH-KH004', N'Đại diện KH004', N'0900000004', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (5, N'A01', N'KH005', N'Công ty TNHH Thương mại Vật tư Phương Đông', N'Bình Dương', 1, 1, 3, 2, 6, 15, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (5, N'A01', N'LH-KH005', N'Đại diện KH005', N'0900000005', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (6, N'A01', N'KH006', N'Công ty Cổ phần Nội thất An Gia', N'Hà Nội', 1, 1, 1, 2, 4, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (6, N'A01', N'LH-KH006', N'Đại diện KH006', N'0900000006', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (7, N'A01', N'NCC001', N'Tập đoàn Thép Hòa Phát - Phân phối Miền Bắc', N'Hưng Yên', 2, 0, 1, 1, 7, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (7, N'A01', N'LH-NCC001', N'Đại diện NCC001', N'0900000007', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (8, N'A01', N'NCC002', N'Công ty Cổ phần Dây cáp điện Cadivi', N'TP. Hồ Chí Minh', 2, 0, 3, 1, 7, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (8, N'A01', N'LH-NCC002', N'Đại diện NCC002', N'0900000008', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (9, N'A01', N'NCC003', N'Công ty Cổ phần Nhựa Thiếu niên Tiền Phong', N'Hải Phòng', 2, 0, 1, 1, 7, 30, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (9, N'A01', N'LH-NCC003', N'Đại diện NCC003', N'0900000009', 1);
INSERT INTO dbo.b20customer (id, branchcode, code, name, address, customertype, iscustomer, territoryid, saleschannelid, employeeid_salesman, duedatedefault, cuscurrencycode, isactive) VALUES (10, N'A01', N'NCC004', N'Công ty TNHH Bao bì & Hóa chất Á Châu', N'Bắc Ninh', 2, 0, 1, 1, 7, 15, N'VND', 1);
INSERT INTO dbo.b20contact (id, branchcode, code, name, tel, isactive) VALUES (10, N'A01', N'LH-NCC004', N'Đại diện NCC004', N'0900000010', 1);
INSERT INTO dbo.b20assettranstype (id, code, name, isactive) VALUES (1, N'TANG', N'Ghi tăng tài sản cố định mua mới', 1);
INSERT INTO dbo.b20assettranstype (id, code, name, isactive) VALUES (2, N'KHAUHAO', N'Trích khấu hao định kỳ tháng', 1);
INSERT INTO dbo.b20asset (id, branchcode, code, name, type, deprmethod, assetaccount, usefulmonth, comment, isactive) VALUES (1, N'A01', N'TSCD-001', N'Xe nâng hàng Toyota 2.5 tấn (Kho K01)', 1, 1, N'211', 60, N'Xe nâng hàng Toyota 2.5 tấn (Kho K01)', 1);
INSERT INTO dbo.b30assetdoc (id, branchcode, docdate, docno, description, assetid, assetcode, assettranstype, deprdebitaccount, deprcreditaccount, deptid, originalcost, depreciation, usefulmonth, isactive) VALUES (1, N'A01', N'2026-01-10', N'TS-2026-001', N'Ghi tăng Xe nâng hàng Toyota 2.5 tấn (Kho K01)', 1, N'TSCD-001', N'TANG', N'642', N'214', 4, 650000000, 10833333.33, 60, 1);
INSERT INTO dbo.b20asset (id, branchcode, code, name, type, deprmethod, assetaccount, usefulmonth, comment, isactive) VALUES (2, N'A01', N'TSCD-002', N'Máy cắt CNC Plasma công nghiệp', 1, 1, N'211', 60, N'Máy cắt CNC Plasma công nghiệp', 1);
INSERT INTO dbo.b30assetdoc (id, branchcode, docdate, docno, description, assetid, assetcode, assettranstype, deprdebitaccount, deprcreditaccount, deptid, originalcost, depreciation, usefulmonth, isactive) VALUES (2, N'A01', N'2026-01-10', N'TS-2026-002', N'Ghi tăng Máy cắt CNC Plasma công nghiệp', 2, N'TSCD-002', N'TANG', N'642', N'214', 5, 1200000000, 20000000.0, 60, 1);
INSERT INTO dbo.b20asset (id, branchcode, code, name, type, deprmethod, assetaccount, usefulmonth, comment, isactive) VALUES (3, N'A01', N'TSCD-003', N'Hệ thống máy chủ & hạ tầng mạng ERP', 1, 1, N'211', 60, N'Hệ thống máy chủ & hạ tầng mạng ERP', 1);
INSERT INTO dbo.b30assetdoc (id, branchcode, docdate, docno, description, assetid, assetcode, assettranstype, deprdebitaccount, deprcreditaccount, deptid, originalcost, depreciation, usefulmonth, isactive) VALUES (3, N'A01', N'2026-01-10', N'TS-2026-003', N'Ghi tăng Hệ thống máy chủ & hạ tầng mạng ERP', 3, N'TSCD-003', N'TANG', N'642', N'214', 2, 320000000, 5333333.33, 60, 1);
INSERT INTO dbo.b20costcentre (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'TTCP-SX1', N'Phân xưởng Gia công Thép', 1);
INSERT INTO dbo.b20costcentre (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'TTCP-KHO', N'Trung tâm Logistics & Kho vận', 1);
INSERT INTO dbo.b20costfactor (id, code, name, expenseaccount, isactive) VALUES (1, N'YT-NVL', N'Chi phí Nguyên vật liệu trực tiếp', N'621', 1);
INSERT INTO dbo.b20costfactor (id, code, name, expenseaccount, isactive) VALUES (2, N'YT-NC', N'Chi phí Nhân công trực tiếp', N'622', 1);
INSERT INTO dbo.b20pmproject (id, branchcode, code, name, customerid, managerid, isactive) VALUES (1, N'A01', N'DA-2026-01', N'Dự án Cung ứng Thép & Điện KCN Thăng Long', 1, 4, 1);
INSERT INTO dbo.b20pmproject (id, branchcode, code, name, customerid, managerid, isactive) VALUES (2, N'A02', N'DA-2026-02', N'Dự án Hạ tầng Điện nước Bình Dương', 4, 4, 1);
INSERT INTO dbo.b20bom (id, branchcode, doccode, docdate, code, itemid0, productid, description, docstatus, isactive) VALUES (1, N'A01', N'BOM', N'2026-01-01', N'BOM-KHUNG-01', 4, 4, N'Định mức gia công Khung giàn thép', 4, 1);
INSERT INTO dbo.b20bomdetail (id, branchcode, builtinorder, bomid, productid, itemid, quantity, isactive) VALUES (1, N'A01', 1, 1, 4, 1, 120.0, 1);
INSERT INTO dbo.b20bomdetail (id, branchcode, builtinorder, bomid, productid, itemid, quantity, isactive) VALUES (2, N'A01', 2, 1, 4, 15, 0.25, 1);
INSERT INTO dbo.b30statsdoc (id, branchcode, doccode, docdate, docno, description, docstatus, isactive) VALUES (1, N'A01', N'LSX', N'2026-10-05', N'LSX-2026-001', N'Lệnh sản xuất 50 bộ khung giàn thép', 4, 1);
INSERT INTO dbo.b30statsdocdetail (id, branchcode, builtinorder, doccode, docdate, statsdocid, bomid, productid, itemid, quantity, isactive) VALUES (1, N'A01', 1, N'LSX', N'2026-10-05', N'1', 1, 4, 4, 50, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (1, N'A01', 2026, N'1111', NULL, 450000000, 0, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (2, N'A01', 2026, N'1121', NULL, 2850000000, 0, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (3, N'A01', 2026, N'131', 1, 320000000, 0, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (4, N'A01', 2026, N'131', 2, 180000000, 0, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (5, N'A01', 2026, N'331', 7, 0, 290000000, 1);
INSERT INTO dbo.b30openbalance (id, branchcode, year, account, customerid, debitamount, creditamount, isactive) VALUES (6, N'A01', 2026, N'331', 8, 0, 145000000, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (1, N'A01', N'2026', N'OPEN-1-1', 1, 1, 500.0, 8250000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (2, N'A01', N'2026', N'OPEN-1-2', 1, 2, 500.0, 8400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (3, N'A01', N'2026', N'OPEN-1-3', 1, 3, 60.0, 8700000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (4, N'A01', N'2026', N'OPEN-1-4', 1, 4, 60.0, 144000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (5, N'A01', N'2026', N'OPEN-1-5', 1, 5, 60.0, 25200000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (6, N'A01', N'2026', N'OPEN-1-6', 1, 6, 60.0, 53400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (7, N'A01', N'2026', N'OPEN-1-7', 1, 7, 60.0, 11100000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (8, N'A01', N'2026', N'OPEN-1-8', 1, 8, 60.0, 69000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (9, N'A01', N'2026', N'OPEN-1-9', 1, 9, 60.0, 2880000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (10, N'A01', N'2026', N'OPEN-1-10', 1, 10, 60.0, 4440000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (11, N'A01', N'2026', N'OPEN-1-11', 1, 11, 60.0, 3120000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (12, N'A01', N'2026', N'OPEN-1-12', 1, 12, 60.0, 690000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (13, N'A01', N'2026', N'OPEN-2-1', 2, 1, 500.0, 8250000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (14, N'A01', N'2026', N'OPEN-2-2', 2, 2, 500.0, 8400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (15, N'A01', N'2026', N'OPEN-2-3', 2, 3, 60.0, 8700000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (16, N'A01', N'2026', N'OPEN-2-4', 2, 4, 60.0, 144000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (17, N'A01', N'2026', N'OPEN-2-5', 2, 5, 60.0, 25200000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (18, N'A01', N'2026', N'OPEN-2-6', 2, 6, 60.0, 53400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (19, N'A01', N'2026', N'OPEN-2-7', 2, 7, 60.0, 11100000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (20, N'A01', N'2026', N'OPEN-2-8', 2, 8, 60.0, 69000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (21, N'A01', N'2026', N'OPEN-2-9', 2, 9, 60.0, 2880000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (22, N'A01', N'2026', N'OPEN-2-10', 2, 10, 60.0, 4440000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (23, N'A01', N'2026', N'OPEN-2-11', 2, 11, 60.0, 3120000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (24, N'A01', N'2026', N'OPEN-2-12', 2, 12, 60.0, 690000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (25, N'A02', N'2026', N'OPEN-4-1', 4, 1, 500.0, 8250000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (26, N'A02', N'2026', N'OPEN-4-2', 4, 2, 500.0, 8400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (27, N'A02', N'2026', N'OPEN-4-3', 4, 3, 60.0, 8700000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (28, N'A02', N'2026', N'OPEN-4-4', 4, 4, 60.0, 144000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (29, N'A02', N'2026', N'OPEN-4-5', 4, 5, 60.0, 25200000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (30, N'A02', N'2026', N'OPEN-4-6', 4, 6, 60.0, 53400000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (31, N'A02', N'2026', N'OPEN-4-7', 4, 7, 60.0, 11100000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (32, N'A02', N'2026', N'OPEN-4-8', 4, 8, 60.0, 69000000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (33, N'A02', N'2026', N'OPEN-4-9', 4, 9, 60.0, 2880000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (34, N'A02', N'2026', N'OPEN-4-10', 4, 10, 60.0, 4440000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (35, N'A02', N'2026', N'OPEN-4-11', 4, 11, 60.0, 3120000.0, 1);
INSERT INTO dbo.b30openinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, amount, isactive) VALUES (36, N'A02', N'2026', N'OPEN-4-12', 4, 12, 60.0, 690000.0, 1);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (1, N'A01', N'PO1', 1, N'2026-08-05', N'POR1', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (1, N'A01', N'PM20260801', N'PMR1', 1, N'V', N'PM', N'2026-08-05', N'1561', N'331', 1, 1, N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, N'VAT08', 8.0, 528000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 1, N'A01', N'2026', N'PM20260801', N'1', N'PM', N'2026-08-05', N'VND', 1.0, N'PM-2026-0801', N'Nhập mua Thép cuộn D6 - Hòa Phát', 1, 1, N'Kg', 400.0, 16500, 6600000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (2, N'A01', N'PO1', 2, N'2026-08-05', N'POR2', 2, N'Thép cuộn D8 - Pomina', N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (2, N'A01', N'PM20260801', N'PMR2', 2, N'V', N'PM', N'2026-08-05', N'1561', N'331', 1, 2, N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, N'VAT08', 8.0, 537600.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 2, N'A01', N'2026', N'PM20260801', N'1', N'PM', N'2026-08-05', N'VND', 1.0, N'PM-2026-0801', N'Nhập mua Thép cuộn D8 - Pomina', 1, 2, N'Kg', 400.0, 16800, 6720000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (1, N'A01', N'PO1', N'PO', N'2026-08-05', N'PO-2026-0801', 7, 7, N'Đơn đặt hàng mua tháng 8/2026', 13320000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (1, N'A01', N'2026', N'PM20260801', N'V', N'PM', N'V', N'2026-08-05', N'PM-2026-0801', 7, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0801', 13320000.0, 1065600.0, 14385600.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (1, N'PM20260801', N'A01', N'PM', N'2026-08-05', N'PM-2026-0801', N'331', 7, 30, 14385600.0, 14385600.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0801', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 1, N'A01', N'2026', N'PM20260801', N'V', N'V', N'PM', N'2026-08-05', N'PM-2026-0801', N'Mua hàng nhập kho PM-2026-0801', N'1561', N'331', N'1561', N'331', 13320000.0, 13320000.0, 13320000.0, 7, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (3, N'A01', N'PO2', 1, N'2026-08-11', N'POR3', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (3, N'A01', N'PM20260802', N'PMR3', 1, N'V', N'PM', N'2026-08-11', N'1561', N'331', 1, 4, N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, N'VAT08', 8.0, 7680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 3, N'A01', N'2026', N'PM20260802', N'1', N'PM', N'2026-08-11', N'VND', 1.0, N'PM-2026-0802', N'Nhập mua Khung giàn thép gia công hoàn thiện', 1, 4, N'Bộ', 40.0, 2400000, 96000000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (4, N'A01', N'PO2', 2, N'2026-08-11', N'POR4', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (4, N'A01', N'PM20260802', N'PMR4', 2, N'V', N'PM', N'2026-08-11', N'1561', N'331', 1, 5, N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, N'VAT08', 8.0, 1344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 4, N'A01', N'2026', N'PM20260802', N'1', N'PM', N'2026-08-11', N'VND', 1.0, N'PM-2026-0802', N'Nhập mua Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 40.0, 420000, 16800000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (2, N'A01', N'PO2', N'PO', N'2026-08-11', N'PO-2026-0802', 8, 7, N'Đơn đặt hàng mua tháng 8/2026', 112800000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (2, N'A01', N'2026', N'PM20260802', N'V', N'PM', N'V', N'2026-08-11', N'PM-2026-0802', 8, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0802', 112800000.0, 9024000.0, 121824000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (2, N'PM20260802', N'A01', N'PM', N'2026-08-11', N'PM-2026-0802', N'331', 8, 30, 121824000.0, 121824000.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0802', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 2, N'A01', N'2026', N'PM20260802', N'V', N'V', N'PM', N'2026-08-11', N'PM-2026-0802', N'Mua hàng nhập kho PM-2026-0802', N'1561', N'331', N'1561', N'331', 112800000.0, 112800000.0, 112800000.0, 8, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (5, N'A02', N'PO3', 1, N'2026-08-17', N'POR5', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (5, N'A02', N'PM20260803', N'PMR5', 1, N'V', N'PM', N'2026-08-17', N'1561', N'331', 4, 7, N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, N'VAT08', 8.0, 592000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 5, N'A02', N'2026', N'PM20260803', N'1', N'PM', N'2026-08-17', N'VND', 1.0, N'PM-2026-0803', N'Nhập mua Aptomat MCB Schneider 2P 32A', 4, 7, N'Cái', 40.0, 185000, 7400000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (6, N'A02', N'PO3', 2, N'2026-08-17', N'POR6', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (6, N'A02', N'PM20260803', N'PMR6', 2, N'V', N'PM', N'2026-08-17', N'1561', N'331', 4, 8, N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, N'VAT08', 8.0, 3680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 6, N'A02', N'2026', N'PM20260803', N'1', N'PM', N'2026-08-17', N'VND', 1.0, N'PM-2026-0803', N'Nhập mua Đèn LED Highbay 150W Rạng Đông', 4, 8, N'Cái', 40.0, 1150000, 46000000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (3, N'A02', N'PO3', N'PO', N'2026-08-17', N'PO-2026-0803', 9, 7, N'Đơn đặt hàng mua tháng 8/2026', 53400000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (3, N'A02', N'2026', N'PM20260803', N'V', N'PM', N'V', N'2026-08-17', N'PM-2026-0803', 9, 4, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0803', 53400000.0, 4272000.0, 57672000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (3, N'PM20260803', N'A02', N'PM', N'2026-08-17', N'PM-2026-0803', N'331', 9, 30, 57672000.0, 57672000.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0803', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 3, N'A02', N'2026', N'PM20260803', N'V', N'V', N'PM', N'2026-08-17', N'PM-2026-0803', N'Mua hàng nhập kho PM-2026-0803', N'1561', N'331', N'1561', N'331', 53400000.0, 53400000.0, 53400000.0, 9, 4, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (7, N'A01', N'PO4', 1, N'2026-09-05', N'POR7', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (7, N'A01', N'PM20260901', N'PMR7', 1, N'V', N'PM', N'2026-09-05', N'1561', N'331', 1, 1, N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, N'VAT08', 8.0, 528000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 7, N'A01', N'2026', N'PM20260901', N'1', N'PM', N'2026-09-05', N'VND', 1.0, N'PM-2026-0901', N'Nhập mua Thép cuộn D6 - Hòa Phát', 1, 1, N'Kg', 400.0, 16500, 6600000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (8, N'A01', N'PO4', 2, N'2026-09-05', N'POR8', 2, N'Thép cuộn D8 - Pomina', N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (8, N'A01', N'PM20260901', N'PMR8', 2, N'V', N'PM', N'2026-09-05', N'1561', N'331', 1, 2, N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, N'VAT08', 8.0, 537600.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 8, N'A01', N'2026', N'PM20260901', N'1', N'PM', N'2026-09-05', N'VND', 1.0, N'PM-2026-0901', N'Nhập mua Thép cuộn D8 - Pomina', 1, 2, N'Kg', 400.0, 16800, 6720000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (4, N'A01', N'PO4', N'PO', N'2026-09-05', N'PO-2026-0901', 7, 7, N'Đơn đặt hàng mua tháng 9/2026', 13320000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (4, N'A01', N'2026', N'PM20260901', N'V', N'PM', N'V', N'2026-09-05', N'PM-2026-0901', 7, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0901', 13320000.0, 1065600.0, 14385600.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (4, N'PM20260901', N'A01', N'PM', N'2026-09-05', N'PM-2026-0901', N'331', 7, 30, 14385600.0, 14385600.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0901', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 4, N'A01', N'2026', N'PM20260901', N'V', N'V', N'PM', N'2026-09-05', N'PM-2026-0901', N'Mua hàng nhập kho PM-2026-0901', N'1561', N'331', N'1561', N'331', 13320000.0, 13320000.0, 13320000.0, 7, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (9, N'A01', N'PO5', 1, N'2026-09-11', N'POR9', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (9, N'A01', N'PM20260902', N'PMR9', 1, N'V', N'PM', N'2026-09-11', N'1561', N'331', 1, 4, N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, N'VAT08', 8.0, 7680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 9, N'A01', N'2026', N'PM20260902', N'1', N'PM', N'2026-09-11', N'VND', 1.0, N'PM-2026-0902', N'Nhập mua Khung giàn thép gia công hoàn thiện', 1, 4, N'Bộ', 40.0, 2400000, 96000000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (10, N'A01', N'PO5', 2, N'2026-09-11', N'POR10', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (10, N'A01', N'PM20260902', N'PMR10', 2, N'V', N'PM', N'2026-09-11', N'1561', N'331', 1, 5, N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, N'VAT08', 8.0, 1344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 10, N'A01', N'2026', N'PM20260902', N'1', N'PM', N'2026-09-11', N'VND', 1.0, N'PM-2026-0902', N'Nhập mua Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 40.0, 420000, 16800000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (5, N'A01', N'PO5', N'PO', N'2026-09-11', N'PO-2026-0902', 8, 7, N'Đơn đặt hàng mua tháng 9/2026', 112800000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (5, N'A01', N'2026', N'PM20260902', N'V', N'PM', N'V', N'2026-09-11', N'PM-2026-0902', 8, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0902', 112800000.0, 9024000.0, 121824000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (5, N'PM20260902', N'A01', N'PM', N'2026-09-11', N'PM-2026-0902', N'331', 8, 30, 121824000.0, 121824000.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0902', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 5, N'A01', N'2026', N'PM20260902', N'V', N'V', N'PM', N'2026-09-11', N'PM-2026-0902', N'Mua hàng nhập kho PM-2026-0902', N'1561', N'331', N'1561', N'331', 112800000.0, 112800000.0, 112800000.0, 8, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (11, N'A02', N'PO6', 1, N'2026-09-17', N'POR11', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (11, N'A02', N'PM20260903', N'PMR11', 1, N'V', N'PM', N'2026-09-17', N'1561', N'331', 4, 7, N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, N'VAT08', 8.0, 592000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 11, N'A02', N'2026', N'PM20260903', N'1', N'PM', N'2026-09-17', N'VND', 1.0, N'PM-2026-0903', N'Nhập mua Aptomat MCB Schneider 2P 32A', 4, 7, N'Cái', 40.0, 185000, 7400000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (12, N'A02', N'PO6', 2, N'2026-09-17', N'POR12', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (12, N'A02', N'PM20260903', N'PMR12', 2, N'V', N'PM', N'2026-09-17', N'1561', N'331', 4, 8, N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, N'VAT08', 8.0, 3680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 12, N'A02', N'2026', N'PM20260903', N'1', N'PM', N'2026-09-17', N'VND', 1.0, N'PM-2026-0903', N'Nhập mua Đèn LED Highbay 150W Rạng Đông', 4, 8, N'Cái', 40.0, 1150000, 46000000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (6, N'A02', N'PO6', N'PO', N'2026-09-17', N'PO-2026-0903', 9, 7, N'Đơn đặt hàng mua tháng 9/2026', 53400000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (6, N'A02', N'2026', N'PM20260903', N'V', N'PM', N'V', N'2026-09-17', N'PM-2026-0903', 9, 4, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-0903', 53400000.0, 4272000.0, 57672000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (6, N'PM20260903', N'A02', N'PM', N'2026-09-17', N'PM-2026-0903', N'331', 9, 30, 57672000.0, 57672000.0, 0.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-0903', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 6, N'A02', N'2026', N'PM20260903', N'V', N'V', N'PM', N'2026-09-17', N'PM-2026-0903', N'Mua hàng nhập kho PM-2026-0903', N'1561', N'331', N'1561', N'331', 53400000.0, 53400000.0, 53400000.0, 9, 4, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (13, N'A01', N'PO7', 1, N'2026-10-05', N'POR13', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (13, N'A01', N'PM20261001', N'PMR13', 1, N'V', N'PM', N'2026-10-05', N'1561', N'331', 1, 1, N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, N'VAT08', 8.0, 528000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 13, N'A01', N'2026', N'PM20261001', N'1', N'PM', N'2026-10-05', N'VND', 1.0, N'PM-2026-1001', N'Nhập mua Thép cuộn D6 - Hòa Phát', 1, 1, N'Kg', 400.0, 16500, 6600000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (14, N'A01', N'PO7', 2, N'2026-10-05', N'POR14', 2, N'Thép cuộn D8 - Pomina', N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (14, N'A01', N'PM20261001', N'PMR14', 2, N'V', N'PM', N'2026-10-05', N'1561', N'331', 1, 2, N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, N'VAT08', 8.0, 537600.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 14, N'A01', N'2026', N'PM20261001', N'1', N'PM', N'2026-10-05', N'VND', 1.0, N'PM-2026-1001', N'Nhập mua Thép cuộn D8 - Pomina', 1, 2, N'Kg', 400.0, 16800, 6720000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (7, N'A01', N'PO7', N'PO', N'2026-10-05', N'PO-2026-1001', 7, 7, N'Đơn đặt hàng mua tháng 10/2026', 13320000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (7, N'A01', N'2026', N'PM20261001', N'V', N'PM', N'V', N'2026-10-05', N'PM-2026-1001', 7, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1001', 13320000.0, 1065600.0, 14385600.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (7, N'PM20261001', N'A01', N'PM', N'2026-10-05', N'PM-2026-1001', N'331', 7, 30, 14385600.0, 0.0, 14385600.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1001', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 7, N'A01', N'2026', N'PM20261001', N'V', N'V', N'PM', N'2026-10-05', N'PM-2026-1001', N'Mua hàng nhập kho PM-2026-1001', N'1561', N'331', N'1561', N'331', 13320000.0, 13320000.0, 13320000.0, 7, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (15, N'A01', N'PO8', 1, N'2026-10-11', N'POR15', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (15, N'A01', N'PM20261002', N'PMR15', 1, N'V', N'PM', N'2026-10-11', N'1561', N'331', 1, 4, N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, N'VAT08', 8.0, 7680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 15, N'A01', N'2026', N'PM20261002', N'1', N'PM', N'2026-10-11', N'VND', 1.0, N'PM-2026-1002', N'Nhập mua Khung giàn thép gia công hoàn thiện', 1, 4, N'Bộ', 40.0, 2400000, 96000000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (16, N'A01', N'PO8', 2, N'2026-10-11', N'POR16', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (16, N'A01', N'PM20261002', N'PMR16', 2, N'V', N'PM', N'2026-10-11', N'1561', N'331', 1, 5, N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, N'VAT08', 8.0, 1344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 16, N'A01', N'2026', N'PM20261002', N'1', N'PM', N'2026-10-11', N'VND', 1.0, N'PM-2026-1002', N'Nhập mua Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 40.0, 420000, 16800000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (8, N'A01', N'PO8', N'PO', N'2026-10-11', N'PO-2026-1002', 8, 7, N'Đơn đặt hàng mua tháng 10/2026', 112800000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (8, N'A01', N'2026', N'PM20261002', N'V', N'PM', N'V', N'2026-10-11', N'PM-2026-1002', 8, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1002', 112800000.0, 9024000.0, 121824000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (8, N'PM20261002', N'A01', N'PM', N'2026-10-11', N'PM-2026-1002', N'331', 8, 30, 121824000.0, 0.0, 121824000.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1002', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 8, N'A01', N'2026', N'PM20261002', N'V', N'V', N'PM', N'2026-10-11', N'PM-2026-1002', N'Mua hàng nhập kho PM-2026-1002', N'1561', N'331', N'1561', N'331', 112800000.0, 112800000.0, 112800000.0, 8, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (17, N'A02', N'PO9', 1, N'2026-10-17', N'POR17', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (17, N'A02', N'PM20261003', N'PMR17', 1, N'V', N'PM', N'2026-10-17', N'1561', N'331', 4, 7, N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, N'VAT08', 8.0, 592000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 17, N'A02', N'2026', N'PM20261003', N'1', N'PM', N'2026-10-17', N'VND', 1.0, N'PM-2026-1003', N'Nhập mua Aptomat MCB Schneider 2P 32A', 4, 7, N'Cái', 40.0, 185000, 7400000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (18, N'A02', N'PO9', 2, N'2026-10-17', N'POR18', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (18, N'A02', N'PM20261003', N'PMR18', 2, N'V', N'PM', N'2026-10-17', N'1561', N'331', 4, 8, N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, N'VAT08', 8.0, 3680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 18, N'A02', N'2026', N'PM20261003', N'1', N'PM', N'2026-10-17', N'VND', 1.0, N'PM-2026-1003', N'Nhập mua Đèn LED Highbay 150W Rạng Đông', 4, 8, N'Cái', 40.0, 1150000, 46000000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (9, N'A02', N'PO9', N'PO', N'2026-10-17', N'PO-2026-1003', 9, 7, N'Đơn đặt hàng mua tháng 10/2026', 53400000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (9, N'A02', N'2026', N'PM20261003', N'V', N'PM', N'V', N'2026-10-17', N'PM-2026-1003', 9, 4, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1003', 53400000.0, 4272000.0, 57672000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (9, N'PM20261003', N'A02', N'PM', N'2026-10-17', N'PM-2026-1003', N'331', 9, 30, 57672000.0, 0.0, 57672000.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1003', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 9, N'A02', N'2026', N'PM20261003', N'V', N'V', N'PM', N'2026-10-17', N'PM-2026-1003', N'Mua hàng nhập kho PM-2026-1003', N'1561', N'331', N'1561', N'331', 53400000.0, 53400000.0, 53400000.0, 9, 4, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (19, N'A01', N'PO10', 1, N'2026-11-05', N'POR19', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (19, N'A01', N'PM20261101', N'PMR19', 1, N'V', N'PM', N'2026-11-05', N'1561', N'331', 1, 1, N'Kg', 400.0, 16500, 16500, 6600000.0, 6600000.0, N'VAT08', 8.0, 528000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 19, N'A01', N'2026', N'PM20261101', N'1', N'PM', N'2026-11-05', N'VND', 1.0, N'PM-2026-1101', N'Nhập mua Thép cuộn D6 - Hòa Phát', 1, 1, N'Kg', 400.0, 16500, 6600000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (20, N'A01', N'PO10', 2, N'2026-11-05', N'POR20', 2, N'Thép cuộn D8 - Pomina', N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (20, N'A01', N'PM20261101', N'PMR20', 2, N'V', N'PM', N'2026-11-05', N'1561', N'331', 1, 2, N'Kg', 400.0, 16800, 16800, 6720000.0, 6720000.0, N'VAT08', 8.0, 537600.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 20, N'A01', N'2026', N'PM20261101', N'1', N'PM', N'2026-11-05', N'VND', 1.0, N'PM-2026-1101', N'Nhập mua Thép cuộn D8 - Pomina', 1, 2, N'Kg', 400.0, 16800, 6720000.0, N'1561', N'331', 7, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (10, N'A01', N'PO10', N'PO', N'2026-11-05', N'PO-2026-1101', 7, 7, N'Đơn đặt hàng mua tháng 11/2026', 13320000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (10, N'A01', N'2026', N'PM20261101', N'V', N'PM', N'V', N'2026-11-05', N'PM-2026-1101', 7, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1101', 13320000.0, 1065600.0, 14385600.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (10, N'PM20261101', N'A01', N'PM', N'2026-11-05', N'PM-2026-1101', N'331', 7, 30, 14385600.0, 0.0, 14385600.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1101', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 10, N'A01', N'2026', N'PM20261101', N'V', N'V', N'PM', N'2026-11-05', N'PM-2026-1101', N'Mua hàng nhập kho PM-2026-1101', N'1561', N'331', N'1561', N'331', 13320000.0, 13320000.0, 13320000.0, 7, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (21, N'A01', N'PO11', 1, N'2026-11-11', N'POR21', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (21, N'A01', N'PM20261102', N'PMR21', 1, N'V', N'PM', N'2026-11-11', N'1561', N'331', 1, 4, N'Bộ', 40.0, 2400000, 2400000, 96000000.0, 96000000.0, N'VAT08', 8.0, 7680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 21, N'A01', N'2026', N'PM20261102', N'1', N'PM', N'2026-11-11', N'VND', 1.0, N'PM-2026-1102', N'Nhập mua Khung giàn thép gia công hoàn thiện', 1, 4, N'Bộ', 40.0, 2400000, 96000000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (22, N'A01', N'PO11', 2, N'2026-11-11', N'POR22', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (22, N'A01', N'PM20261102', N'PMR22', 2, N'V', N'PM', N'2026-11-11', N'1561', N'331', 1, 5, N'Cuộn', 40.0, 420000, 420000, 16800000.0, 16800000.0, N'VAT08', 8.0, 1344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 22, N'A01', N'2026', N'PM20261102', N'1', N'PM', N'2026-11-11', N'VND', 1.0, N'PM-2026-1102', N'Nhập mua Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 40.0, 420000, 16800000.0, N'1561', N'331', 8, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (11, N'A01', N'PO11', N'PO', N'2026-11-11', N'PO-2026-1102', 8, 7, N'Đơn đặt hàng mua tháng 11/2026', 112800000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (11, N'A01', N'2026', N'PM20261102', N'V', N'PM', N'V', N'2026-11-11', N'PM-2026-1102', 8, 1, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1102', 112800000.0, 9024000.0, 121824000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (11, N'PM20261102', N'A01', N'PM', N'2026-11-11', N'PM-2026-1102', N'331', 8, 30, 121824000.0, 0.0, 121824000.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1102', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 11, N'A01', N'2026', N'PM20261102', N'V', N'V', N'PM', N'2026-11-11', N'PM-2026-1102', N'Mua hàng nhập kho PM-2026-1102', N'1561', N'331', N'1561', N'331', 112800000.0, 112800000.0, 112800000.0, 8, 1, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (23, N'A02', N'PO12', 1, N'2026-11-17', N'POR23', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (23, N'A02', N'PM20261103', N'PMR23', 1, N'V', N'PM', N'2026-11-17', N'1561', N'331', 4, 7, N'Cái', 40.0, 185000, 185000, 7400000.0, 7400000.0, N'VAT08', 8.0, 592000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 23, N'A02', N'2026', N'PM20261103', N'1', N'PM', N'2026-11-17', N'VND', 1.0, N'PM-2026-1103', N'Nhập mua Aptomat MCB Schneider 2P 32A', 4, 7, N'Cái', 40.0, 185000, 7400000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocdetailpo (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (24, N'A02', N'PO12', 2, N'2026-11-17', N'POR24', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, 1);
INSERT INTO dbo.b30accdocpurchase1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, warehouseid, itemid, unit, quantity, unitcost, originalunitcost, amount, originalamount, taxcode, taxrate, amount3, isactive) VALUES (24, N'A02', N'PM20261103', N'PMR24', 2, N'V', N'PM', N'2026-11-17', N'1561', N'331', 4, 8, N'Cái', 40.0, 1150000, 1150000, 46000000.0, 46000000.0, N'VAT08', 8.0, 3680000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, amount, debitaccount, creditaccount, customerid, docstatus) VALUES (N'IN', 24, N'A02', N'2026', N'PM20261103', N'1', N'PM', N'2026-11-17', N'VND', 1.0, N'PM-2026-1103', N'Nhập mua Đèn LED Highbay 150W Rạng Đông', 4, 8, N'Cái', 40.0, 1150000, 46000000.0, N'1561', N'331', 9, 4);
INSERT INTO dbo.b30bizdocpo (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (12, N'A02', N'PO12', N'PO', N'2026-11-17', N'PO-2026-1103', 9, 7, N'Đơn đặt hàng mua tháng 11/2026', 53400000.0, 4, 1);
INSERT INTO dbo.b30accdocpurchase (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (12, N'A02', N'2026', N'PM20261103', N'V', N'PM', N'V', N'2026-11-17', N'PM-2026-1103', 9, 4, 7, N'VND', 1.0, N'Hóa đơn mua hàng PM-2026-1103', 53400000.0, 4272000.0, 57672000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocpurchase (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (12, N'PM20261103', N'A02', N'PM', N'2026-11-17', N'PM-2026-1103', N'331', 9, 30, 57672000.0, 0.0, 57672000.0, N'VND', 1.0, N'Công nợ phải trả PM-2026-1103', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, currencycode, exchangerate) VALUES (N'GL', N'1', 12, N'A02', N'2026', N'PM20261103', N'V', N'V', N'PM', N'2026-11-17', N'PM-2026-1103', N'Mua hàng nhập kho PM-2026-1103', N'1561', N'331', N'1561', N'331', 53400000.0, 53400000.0, 53400000.0, 9, 4, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (1, N'A01', N'SO1', 1, N'2026-08-08', N'SOR1', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 250.0, 19500, 19500, 4875000.0, 4875000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (1, N'A01', N'HD20260801', N'HDR1', 1, N'V', N'HD', N'2026-08-08', N'131', N'5111', N'632', N'1561', 1, 1, N'Kg', 250.0, 16500, 19500, 4875000.0, 4125000.0, N'VAT08', 8.0, 390000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 25, N'A01', N'2026', N'HD20260801', N'2', N'HD', N'2026-08-08', N'VND', 1.0, N'HD-2026-0801', N'Xuất bán Thép cuộn D6 - Hòa Phát', 1, 1, N'Kg', 250.0, 16500, 19500, 4125000.0, 4875000.0, N'632', N'1561', 2, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (2, N'A01', N'SO1', 2, N'2026-08-08', N'SOR2', 2, N'Thép cuộn D8 - Pomina', N'Kg', 250.0, 19800, 19800, 4950000.0, 4950000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (2, N'A01', N'HD20260801', N'HDR2', 2, N'V', N'HD', N'2026-08-08', N'131', N'5111', N'632', N'1561', 1, 2, N'Kg', 250.0, 16800, 19800, 4950000.0, 4200000.0, N'VAT08', 8.0, 396000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 26, N'A01', N'2026', N'HD20260801', N'2', N'HD', N'2026-08-08', N'VND', 1.0, N'HD-2026-0801', N'Xuất bán Thép cuộn D8 - Pomina', 1, 2, N'Kg', 250.0, 16800, 19800, 4200000.0, 4950000.0, N'632', N'1561', 2, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (1, N'A01', N'SO1', N'SO', N'2026-08-08', N'SO-2026-0801', 2, 5, N'Đơn đặt hàng bán tháng 8/2026', 9825000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (1, N'A01', N'2026', N'HD20260801', N'V', N'HD', N'V', N'2026-08-08', N'HD-2026-0801', 2, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0801', 9825000.0, 786000.0, 10611000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (1, N'HD20260801', N'A01', N'HD', N'2026-08-08', N'HD-2026-0801', N'131', 2, 30, 10611000.0, 10611000.0, 0.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0801', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 13, N'A01', N'2026', N'HD20260801', N'V', N'V', N'HD', N'2026-08-08', N'HD-2026-0801', N'Doanh thu bán hàng HD-2026-0801', N'131', N'5111', N'131', N'5111', 9825000.0, 9825000.0, 9825000.0, 2, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (3, N'A01', N'SO2', 1, N'2026-08-13', N'SOR3', 3, N'Thép thanh vằn D12 - Việt Nhật', N'Cây', 25.0, 172000, 172000, 4300000.0, 4300000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (3, N'A01', N'HD20260802', N'HDR3', 1, N'V', N'HD', N'2026-08-13', N'131', N'5111', N'632', N'1561', 2, 3, N'Cây', 25.0, 145000, 172000, 4300000.0, 3625000.0, N'VAT08', 8.0, 344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 27, N'A01', N'2026', N'HD20260802', N'2', N'HD', N'2026-08-13', N'VND', 1.0, N'HD-2026-0802', N'Xuất bán Thép thanh vằn D12 - Việt Nhật', 2, 3, N'Cây', 25.0, 145000, 172000, 3625000.0, 4300000.0, N'632', N'1561', 3, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (4, N'A01', N'SO2', 2, N'2026-08-13', N'SOR4', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 25.0, 3150000, 3150000, 78750000.0, 78750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (4, N'A01', N'HD20260802', N'HDR4', 2, N'V', N'HD', N'2026-08-13', N'131', N'5111', N'632', N'1561', 2, 4, N'Bộ', 25.0, 2400000, 3150000, 78750000.0, 60000000.0, N'VAT08', 8.0, 6300000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 28, N'A01', N'2026', N'HD20260802', N'2', N'HD', N'2026-08-13', N'VND', 1.0, N'HD-2026-0802', N'Xuất bán Khung giàn thép gia công hoàn thiện', 2, 4, N'Bộ', 25.0, 2400000, 3150000, 60000000.0, 78750000.0, N'632', N'1561', 3, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (2, N'A01', N'SO2', N'SO', N'2026-08-13', N'SO-2026-0802', 3, 5, N'Đơn đặt hàng bán tháng 8/2026', 83050000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (2, N'A01', N'2026', N'HD20260802', N'V', N'HD', N'V', N'2026-08-13', N'HD-2026-0802', 3, 2, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0802', 83050000.0, 6644000.0, 89694000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (2, N'HD20260802', N'A01', N'HD', N'2026-08-13', N'HD-2026-0802', N'131', 3, 30, 89694000.0, 89694000.0, 0.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0802', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 14, N'A01', N'2026', N'HD20260802', N'V', N'V', N'HD', N'2026-08-13', N'HD-2026-0802', N'Doanh thu bán hàng HD-2026-0802', N'131', N'5111', N'131', N'5111', 83050000.0, 83050000.0, 83050000.0, 3, 2, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (5, N'A02', N'SO3', 1, N'2026-08-18', N'SOR5', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 25.0, 510000, 510000, 12750000.0, 12750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (5, N'A02', N'HD20260803', N'HDR5', 1, N'V', N'HD', N'2026-08-18', N'131', N'5111', N'632', N'1561', 4, 5, N'Cuộn', 25.0, 420000, 510000, 12750000.0, 10500000.0, N'VAT08', 8.0, 1020000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 29, N'A02', N'2026', N'HD20260803', N'2', N'HD', N'2026-08-18', N'VND', 1.0, N'HD-2026-0803', N'Xuất bán Dây điện đơn Cadivi 1.5mm2', 4, 5, N'Cuộn', 25.0, 420000, 510000, 10500000.0, 12750000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (6, N'A02', N'SO3', 2, N'2026-08-18', N'SOR6', 6, N'Dây cáp điện Trần Phú 2x2.5', N'Cuộn', 25.0, 1080000, 1080000, 27000000.0, 27000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (6, N'A02', N'HD20260803', N'HDR6', 2, N'V', N'HD', N'2026-08-18', N'131', N'5111', N'632', N'1561', 4, 6, N'Cuộn', 25.0, 890000, 1080000, 27000000.0, 22250000.0, N'VAT08', 8.0, 2160000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 30, N'A02', N'2026', N'HD20260803', N'2', N'HD', N'2026-08-18', N'VND', 1.0, N'HD-2026-0803', N'Xuất bán Dây cáp điện Trần Phú 2x2.5', 4, 6, N'Cuộn', 25.0, 890000, 1080000, 22250000.0, 27000000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (3, N'A02', N'SO3', N'SO', N'2026-08-18', N'SO-2026-0803', 4, 5, N'Đơn đặt hàng bán tháng 8/2026', 39750000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (3, N'A02', N'2026', N'HD20260803', N'V', N'HD', N'V', N'2026-08-18', N'HD-2026-0803', 4, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0803', 39750000.0, 3180000.0, 42930000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (3, N'HD20260803', N'A02', N'HD', N'2026-08-18', N'HD-2026-0803', N'131', 4, 30, 42930000.0, 42930000.0, 0.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0803', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 15, N'A02', N'2026', N'HD20260803', N'V', N'V', N'HD', N'2026-08-18', N'HD-2026-0803', N'Doanh thu bán hàng HD-2026-0803', N'131', N'5111', N'131', N'5111', 39750000.0, 39750000.0, 39750000.0, 4, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (7, N'A02', N'SO4', 1, N'2026-08-23', N'SOR7', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 25.0, 240000, 240000, 6000000.0, 6000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (7, N'A02', N'HD20260804', N'HDR7', 1, N'V', N'HD', N'2026-08-23', N'131', N'5111', N'632', N'1561', 4, 7, N'Cái', 25.0, 185000, 240000, 6000000.0, 4625000.0, N'VAT08', 8.0, 480000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 31, N'A02', N'2026', N'HD20260804', N'2', N'HD', N'2026-08-23', N'VND', 1.0, N'HD-2026-0804', N'Xuất bán Aptomat MCB Schneider 2P 32A', 4, 7, N'Cái', 25.0, 185000, 240000, 4625000.0, 6000000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (8, N'A02', N'SO4', 2, N'2026-08-23', N'SOR8', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 25.0, 1450000, 1450000, 36250000.0, 36250000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (8, N'A02', N'HD20260804', N'HDR8', 2, N'V', N'HD', N'2026-08-23', N'131', N'5111', N'632', N'1561', 4, 8, N'Cái', 25.0, 1150000, 1450000, 36250000.0, 28750000.0, N'VAT08', 8.0, 2900000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 32, N'A02', N'2026', N'HD20260804', N'2', N'HD', N'2026-08-23', N'VND', 1.0, N'HD-2026-0804', N'Xuất bán Đèn LED Highbay 150W Rạng Đông', 4, 8, N'Cái', 25.0, 1150000, 1450000, 28750000.0, 36250000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (4, N'A02', N'SO4', N'SO', N'2026-08-23', N'SO-2026-0804', 5, 5, N'Đơn đặt hàng bán tháng 8/2026', 42250000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (4, N'A02', N'2026', N'HD20260804', N'V', N'HD', N'V', N'2026-08-23', N'HD-2026-0804', 5, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0804', 42250000.0, 3380000.0, 45630000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (4, N'HD20260804', N'A02', N'HD', N'2026-08-23', N'HD-2026-0804', N'131', 5, 30, 45630000.0, 45630000.0, 0.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0804', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 16, N'A02', N'2026', N'HD20260804', N'V', N'V', N'HD', N'2026-08-23', N'HD-2026-0804', N'Doanh thu bán hàng HD-2026-0804', N'131', N'5111', N'131', N'5111', 42250000.0, 42250000.0, 42250000.0, 5, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (9, N'A01', N'SO5', 1, N'2026-09-08', N'SOR9', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 250.0, 19500, 19500, 4875000.0, 4875000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (9, N'A01', N'HD20260901', N'HDR9', 1, N'V', N'HD', N'2026-09-08', N'131', N'5111', N'632', N'1561', 2, 1, N'Kg', 250.0, 16500, 19500, 4875000.0, 4125000.0, N'VAT08', 8.0, 390000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 33, N'A01', N'2026', N'HD20260901', N'2', N'HD', N'2026-09-08', N'VND', 1.0, N'HD-2026-0901', N'Xuất bán Thép cuộn D6 - Hòa Phát', 2, 1, N'Kg', 250.0, 16500, 19500, 4125000.0, 4875000.0, N'632', N'1561', 3, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (10, N'A01', N'SO5', 2, N'2026-09-08', N'SOR10', 2, N'Thép cuộn D8 - Pomina', N'Kg', 250.0, 19800, 19800, 4950000.0, 4950000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (10, N'A01', N'HD20260901', N'HDR10', 2, N'V', N'HD', N'2026-09-08', N'131', N'5111', N'632', N'1561', 2, 2, N'Kg', 250.0, 16800, 19800, 4950000.0, 4200000.0, N'VAT08', 8.0, 396000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 34, N'A01', N'2026', N'HD20260901', N'2', N'HD', N'2026-09-08', N'VND', 1.0, N'HD-2026-0901', N'Xuất bán Thép cuộn D8 - Pomina', 2, 2, N'Kg', 250.0, 16800, 19800, 4200000.0, 4950000.0, N'632', N'1561', 3, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (5, N'A01', N'SO5', N'SO', N'2026-09-08', N'SO-2026-0901', 3, 5, N'Đơn đặt hàng bán tháng 9/2026', 9825000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (5, N'A01', N'2026', N'HD20260901', N'V', N'HD', N'V', N'2026-09-08', N'HD-2026-0901', 3, 2, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0901', 9825000.0, 786000.0, 10611000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (5, N'HD20260901', N'A01', N'HD', N'2026-09-08', N'HD-2026-0901', N'131', 3, 30, 10611000.0, 5305500.0, 5305500.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0901', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 17, N'A01', N'2026', N'HD20260901', N'V', N'V', N'HD', N'2026-09-08', N'HD-2026-0901', N'Doanh thu bán hàng HD-2026-0901', N'131', N'5111', N'131', N'5111', 9825000.0, 9825000.0, 9825000.0, 3, 2, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (11, N'A02', N'SO6', 1, N'2026-09-13', N'SOR11', 3, N'Thép thanh vằn D12 - Việt Nhật', N'Cây', 25.0, 172000, 172000, 4300000.0, 4300000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (11, N'A02', N'HD20260902', N'HDR11', 1, N'V', N'HD', N'2026-09-13', N'131', N'5111', N'632', N'1561', 4, 3, N'Cây', 25.0, 145000, 172000, 4300000.0, 3625000.0, N'VAT08', 8.0, 344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 35, N'A02', N'2026', N'HD20260902', N'2', N'HD', N'2026-09-13', N'VND', 1.0, N'HD-2026-0902', N'Xuất bán Thép thanh vằn D12 - Việt Nhật', 4, 3, N'Cây', 25.0, 145000, 172000, 3625000.0, 4300000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (12, N'A02', N'SO6', 2, N'2026-09-13', N'SOR12', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 25.0, 3150000, 3150000, 78750000.0, 78750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (12, N'A02', N'HD20260902', N'HDR12', 2, N'V', N'HD', N'2026-09-13', N'131', N'5111', N'632', N'1561', 4, 4, N'Bộ', 25.0, 2400000, 3150000, 78750000.0, 60000000.0, N'VAT08', 8.0, 6300000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 36, N'A02', N'2026', N'HD20260902', N'2', N'HD', N'2026-09-13', N'VND', 1.0, N'HD-2026-0902', N'Xuất bán Khung giàn thép gia công hoàn thiện', 4, 4, N'Bộ', 25.0, 2400000, 3150000, 60000000.0, 78750000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (6, N'A02', N'SO6', N'SO', N'2026-09-13', N'SO-2026-0902', 4, 5, N'Đơn đặt hàng bán tháng 9/2026', 83050000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (6, N'A02', N'2026', N'HD20260902', N'V', N'HD', N'V', N'2026-09-13', N'HD-2026-0902', 4, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0902', 83050000.0, 6644000.0, 89694000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (6, N'HD20260902', N'A02', N'HD', N'2026-09-13', N'HD-2026-0902', N'131', 4, 30, 89694000.0, 44847000.0, 44847000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0902', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 18, N'A02', N'2026', N'HD20260902', N'V', N'V', N'HD', N'2026-09-13', N'HD-2026-0902', N'Doanh thu bán hàng HD-2026-0902', N'131', N'5111', N'131', N'5111', 83050000.0, 83050000.0, 83050000.0, 4, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (13, N'A02', N'SO7', 1, N'2026-09-18', N'SOR13', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 25.0, 510000, 510000, 12750000.0, 12750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (13, N'A02', N'HD20260903', N'HDR13', 1, N'V', N'HD', N'2026-09-18', N'131', N'5111', N'632', N'1561', 4, 5, N'Cuộn', 25.0, 420000, 510000, 12750000.0, 10500000.0, N'VAT08', 8.0, 1020000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 37, N'A02', N'2026', N'HD20260903', N'2', N'HD', N'2026-09-18', N'VND', 1.0, N'HD-2026-0903', N'Xuất bán Dây điện đơn Cadivi 1.5mm2', 4, 5, N'Cuộn', 25.0, 420000, 510000, 10500000.0, 12750000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (14, N'A02', N'SO7', 2, N'2026-09-18', N'SOR14', 6, N'Dây cáp điện Trần Phú 2x2.5', N'Cuộn', 25.0, 1080000, 1080000, 27000000.0, 27000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (14, N'A02', N'HD20260903', N'HDR14', 2, N'V', N'HD', N'2026-09-18', N'131', N'5111', N'632', N'1561', 4, 6, N'Cuộn', 25.0, 890000, 1080000, 27000000.0, 22250000.0, N'VAT08', 8.0, 2160000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 38, N'A02', N'2026', N'HD20260903', N'2', N'HD', N'2026-09-18', N'VND', 1.0, N'HD-2026-0903', N'Xuất bán Dây cáp điện Trần Phú 2x2.5', 4, 6, N'Cuộn', 25.0, 890000, 1080000, 22250000.0, 27000000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (7, N'A02', N'SO7', N'SO', N'2026-09-18', N'SO-2026-0903', 5, 5, N'Đơn đặt hàng bán tháng 9/2026', 39750000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (7, N'A02', N'2026', N'HD20260903', N'V', N'HD', N'V', N'2026-09-18', N'HD-2026-0903', 5, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0903', 39750000.0, 3180000.0, 42930000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (7, N'HD20260903', N'A02', N'HD', N'2026-09-18', N'HD-2026-0903', N'131', 5, 30, 42930000.0, 21465000.0, 21465000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0903', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 19, N'A02', N'2026', N'HD20260903', N'V', N'V', N'HD', N'2026-09-18', N'HD-2026-0903', N'Doanh thu bán hàng HD-2026-0903', N'131', N'5111', N'131', N'5111', 39750000.0, 39750000.0, 39750000.0, 5, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (15, N'A01', N'SO8', 1, N'2026-09-23', N'SOR15', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 25.0, 240000, 240000, 6000000.0, 6000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (15, N'A01', N'HD20260904', N'HDR15', 1, N'V', N'HD', N'2026-09-23', N'131', N'5111', N'632', N'1561', 1, 7, N'Cái', 25.0, 185000, 240000, 6000000.0, 4625000.0, N'VAT08', 8.0, 480000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 39, N'A01', N'2026', N'HD20260904', N'2', N'HD', N'2026-09-23', N'VND', 1.0, N'HD-2026-0904', N'Xuất bán Aptomat MCB Schneider 2P 32A', 1, 7, N'Cái', 25.0, 185000, 240000, 4625000.0, 6000000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (16, N'A01', N'SO8', 2, N'2026-09-23', N'SOR16', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 25.0, 1450000, 1450000, 36250000.0, 36250000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (16, N'A01', N'HD20260904', N'HDR16', 2, N'V', N'HD', N'2026-09-23', N'131', N'5111', N'632', N'1561', 1, 8, N'Cái', 25.0, 1150000, 1450000, 36250000.0, 28750000.0, N'VAT08', 8.0, 2900000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 40, N'A01', N'2026', N'HD20260904', N'2', N'HD', N'2026-09-23', N'VND', 1.0, N'HD-2026-0904', N'Xuất bán Đèn LED Highbay 150W Rạng Đông', 1, 8, N'Cái', 25.0, 1150000, 1450000, 28750000.0, 36250000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (8, N'A01', N'SO8', N'SO', N'2026-09-23', N'SO-2026-0904', 6, 5, N'Đơn đặt hàng bán tháng 9/2026', 42250000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (8, N'A01', N'2026', N'HD20260904', N'V', N'HD', N'V', N'2026-09-23', N'HD-2026-0904', 6, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-0904', 42250000.0, 3380000.0, 45630000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (8, N'HD20260904', N'A01', N'HD', N'2026-09-23', N'HD-2026-0904', N'131', 6, 30, 45630000.0, 22815000.0, 22815000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-0904', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 20, N'A01', N'2026', N'HD20260904', N'V', N'V', N'HD', N'2026-09-23', N'HD-2026-0904', N'Doanh thu bán hàng HD-2026-0904', N'131', N'5111', N'131', N'5111', 42250000.0, 42250000.0, 42250000.0, 6, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (17, N'A02', N'SO9', 1, N'2026-10-08', N'SOR17', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 250.0, 19500, 19500, 4875000.0, 4875000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (17, N'A02', N'HD20261001', N'HDR17', 1, N'V', N'HD', N'2026-10-08', N'131', N'5111', N'632', N'1561', 4, 1, N'Kg', 250.0, 16500, 19500, 4875000.0, 4125000.0, N'VAT08', 8.0, 390000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 41, N'A02', N'2026', N'HD20261001', N'2', N'HD', N'2026-10-08', N'VND', 1.0, N'HD-2026-1001', N'Xuất bán Thép cuộn D6 - Hòa Phát', 4, 1, N'Kg', 250.0, 16500, 19500, 4125000.0, 4875000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (18, N'A02', N'SO9', 2, N'2026-10-08', N'SOR18', 2, N'Thép cuộn D8 - Pomina', N'Kg', 250.0, 19800, 19800, 4950000.0, 4950000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (18, N'A02', N'HD20261001', N'HDR18', 2, N'V', N'HD', N'2026-10-08', N'131', N'5111', N'632', N'1561', 4, 2, N'Kg', 250.0, 16800, 19800, 4950000.0, 4200000.0, N'VAT08', 8.0, 396000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 42, N'A02', N'2026', N'HD20261001', N'2', N'HD', N'2026-10-08', N'VND', 1.0, N'HD-2026-1001', N'Xuất bán Thép cuộn D8 - Pomina', 4, 2, N'Kg', 250.0, 16800, 19800, 4200000.0, 4950000.0, N'632', N'1561', 4, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (9, N'A02', N'SO9', N'SO', N'2026-10-08', N'SO-2026-1001', 4, 5, N'Đơn đặt hàng bán tháng 10/2026', 9825000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (9, N'A02', N'2026', N'HD20261001', N'V', N'HD', N'V', N'2026-10-08', N'HD-2026-1001', 4, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1001', 9825000.0, 786000.0, 10611000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (9, N'HD20261001', N'A02', N'HD', N'2026-10-08', N'HD-2026-1001', N'131', 4, 30, 10611000.0, 0.0, 10611000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1001', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 21, N'A02', N'2026', N'HD20261001', N'V', N'V', N'HD', N'2026-10-08', N'HD-2026-1001', N'Doanh thu bán hàng HD-2026-1001', N'131', N'5111', N'131', N'5111', 9825000.0, 9825000.0, 9825000.0, 4, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (19, N'A02', N'SO10', 1, N'2026-10-13', N'SOR19', 3, N'Thép thanh vằn D12 - Việt Nhật', N'Cây', 25.0, 172000, 172000, 4300000.0, 4300000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (19, N'A02', N'HD20261002', N'HDR19', 1, N'V', N'HD', N'2026-10-13', N'131', N'5111', N'632', N'1561', 4, 3, N'Cây', 25.0, 145000, 172000, 4300000.0, 3625000.0, N'VAT08', 8.0, 344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 43, N'A02', N'2026', N'HD20261002', N'2', N'HD', N'2026-10-13', N'VND', 1.0, N'HD-2026-1002', N'Xuất bán Thép thanh vằn D12 - Việt Nhật', 4, 3, N'Cây', 25.0, 145000, 172000, 3625000.0, 4300000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (20, N'A02', N'SO10', 2, N'2026-10-13', N'SOR20', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 25.0, 3150000, 3150000, 78750000.0, 78750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (20, N'A02', N'HD20261002', N'HDR20', 2, N'V', N'HD', N'2026-10-13', N'131', N'5111', N'632', N'1561', 4, 4, N'Bộ', 25.0, 2400000, 3150000, 78750000.0, 60000000.0, N'VAT08', 8.0, 6300000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 44, N'A02', N'2026', N'HD20261002', N'2', N'HD', N'2026-10-13', N'VND', 1.0, N'HD-2026-1002', N'Xuất bán Khung giàn thép gia công hoàn thiện', 4, 4, N'Bộ', 25.0, 2400000, 3150000, 60000000.0, 78750000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (10, N'A02', N'SO10', N'SO', N'2026-10-13', N'SO-2026-1002', 5, 5, N'Đơn đặt hàng bán tháng 10/2026', 83050000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (10, N'A02', N'2026', N'HD20261002', N'V', N'HD', N'V', N'2026-10-13', N'HD-2026-1002', 5, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1002', 83050000.0, 6644000.0, 89694000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (10, N'HD20261002', N'A02', N'HD', N'2026-10-13', N'HD-2026-1002', N'131', 5, 30, 89694000.0, 0.0, 89694000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1002', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 22, N'A02', N'2026', N'HD20261002', N'V', N'V', N'HD', N'2026-10-13', N'HD-2026-1002', N'Doanh thu bán hàng HD-2026-1002', N'131', N'5111', N'131', N'5111', 83050000.0, 83050000.0, 83050000.0, 5, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (21, N'A01', N'SO11', 1, N'2026-10-18', N'SOR21', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 25.0, 510000, 510000, 12750000.0, 12750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (21, N'A01', N'HD20261003', N'HDR21', 1, N'V', N'HD', N'2026-10-18', N'131', N'5111', N'632', N'1561', 1, 5, N'Cuộn', 25.0, 420000, 510000, 12750000.0, 10500000.0, N'VAT08', 8.0, 1020000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 45, N'A01', N'2026', N'HD20261003', N'2', N'HD', N'2026-10-18', N'VND', 1.0, N'HD-2026-1003', N'Xuất bán Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 25.0, 420000, 510000, 10500000.0, 12750000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (22, N'A01', N'SO11', 2, N'2026-10-18', N'SOR22', 6, N'Dây cáp điện Trần Phú 2x2.5', N'Cuộn', 25.0, 1080000, 1080000, 27000000.0, 27000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (22, N'A01', N'HD20261003', N'HDR22', 2, N'V', N'HD', N'2026-10-18', N'131', N'5111', N'632', N'1561', 1, 6, N'Cuộn', 25.0, 890000, 1080000, 27000000.0, 22250000.0, N'VAT08', 8.0, 2160000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 46, N'A01', N'2026', N'HD20261003', N'2', N'HD', N'2026-10-18', N'VND', 1.0, N'HD-2026-1003', N'Xuất bán Dây cáp điện Trần Phú 2x2.5', 1, 6, N'Cuộn', 25.0, 890000, 1080000, 22250000.0, 27000000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (11, N'A01', N'SO11', N'SO', N'2026-10-18', N'SO-2026-1003', 6, 5, N'Đơn đặt hàng bán tháng 10/2026', 39750000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (11, N'A01', N'2026', N'HD20261003', N'V', N'HD', N'V', N'2026-10-18', N'HD-2026-1003', 6, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1003', 39750000.0, 3180000.0, 42930000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (11, N'HD20261003', N'A01', N'HD', N'2026-10-18', N'HD-2026-1003', N'131', 6, 30, 42930000.0, 0.0, 42930000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1003', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 23, N'A01', N'2026', N'HD20261003', N'V', N'V', N'HD', N'2026-10-18', N'HD-2026-1003', N'Doanh thu bán hàng HD-2026-1003', N'131', N'5111', N'131', N'5111', 39750000.0, 39750000.0, 39750000.0, 6, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (23, N'A01', N'SO12', 1, N'2026-10-23', N'SOR23', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 25.0, 240000, 240000, 6000000.0, 6000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (23, N'A01', N'HD20261004', N'HDR23', 1, N'V', N'HD', N'2026-10-23', N'131', N'5111', N'632', N'1561', 1, 7, N'Cái', 25.0, 185000, 240000, 6000000.0, 4625000.0, N'VAT08', 8.0, 480000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 47, N'A01', N'2026', N'HD20261004', N'2', N'HD', N'2026-10-23', N'VND', 1.0, N'HD-2026-1004', N'Xuất bán Aptomat MCB Schneider 2P 32A', 1, 7, N'Cái', 25.0, 185000, 240000, 4625000.0, 6000000.0, N'632', N'1561', 1, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (24, N'A01', N'SO12', 2, N'2026-10-23', N'SOR24', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 25.0, 1450000, 1450000, 36250000.0, 36250000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (24, N'A01', N'HD20261004', N'HDR24', 2, N'V', N'HD', N'2026-10-23', N'131', N'5111', N'632', N'1561', 1, 8, N'Cái', 25.0, 1150000, 1450000, 36250000.0, 28750000.0, N'VAT08', 8.0, 2900000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 48, N'A01', N'2026', N'HD20261004', N'2', N'HD', N'2026-10-23', N'VND', 1.0, N'HD-2026-1004', N'Xuất bán Đèn LED Highbay 150W Rạng Đông', 1, 8, N'Cái', 25.0, 1150000, 1450000, 28750000.0, 36250000.0, N'632', N'1561', 1, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (12, N'A01', N'SO12', N'SO', N'2026-10-23', N'SO-2026-1004', 1, 5, N'Đơn đặt hàng bán tháng 10/2026', 42250000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (12, N'A01', N'2026', N'HD20261004', N'V', N'HD', N'V', N'2026-10-23', N'HD-2026-1004', 1, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1004', 42250000.0, 3380000.0, 45630000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (12, N'HD20261004', N'A01', N'HD', N'2026-10-23', N'HD-2026-1004', N'131', 1, 30, 45630000.0, 0.0, 45630000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1004', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 24, N'A01', N'2026', N'HD20261004', N'V', N'V', N'HD', N'2026-10-23', N'HD-2026-1004', N'Doanh thu bán hàng HD-2026-1004', N'131', N'5111', N'131', N'5111', 42250000.0, 42250000.0, 42250000.0, 1, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (25, N'A02', N'SO13', 1, N'2026-11-08', N'SOR25', 1, N'Thép cuộn D6 - Hòa Phát', N'Kg', 250.0, 19500, 19500, 4875000.0, 4875000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (25, N'A02', N'HD20261101', N'HDR25', 1, N'V', N'HD', N'2026-11-08', N'131', N'5111', N'632', N'1561', 4, 1, N'Kg', 250.0, 16500, 19500, 4875000.0, 4125000.0, N'VAT08', 8.0, 390000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 49, N'A02', N'2026', N'HD20261101', N'2', N'HD', N'2026-11-08', N'VND', 1.0, N'HD-2026-1101', N'Xuất bán Thép cuộn D6 - Hòa Phát', 4, 1, N'Kg', 250.0, 16500, 19500, 4125000.0, 4875000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (26, N'A02', N'SO13', 2, N'2026-11-08', N'SOR26', 2, N'Thép cuộn D8 - Pomina', N'Kg', 250.0, 19800, 19800, 4950000.0, 4950000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (26, N'A02', N'HD20261101', N'HDR26', 2, N'V', N'HD', N'2026-11-08', N'131', N'5111', N'632', N'1561', 4, 2, N'Kg', 250.0, 16800, 19800, 4950000.0, 4200000.0, N'VAT08', 8.0, 396000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 50, N'A02', N'2026', N'HD20261101', N'2', N'HD', N'2026-11-08', N'VND', 1.0, N'HD-2026-1101', N'Xuất bán Thép cuộn D8 - Pomina', 4, 2, N'Kg', 250.0, 16800, 19800, 4200000.0, 4950000.0, N'632', N'1561', 5, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (13, N'A02', N'SO13', N'SO', N'2026-11-08', N'SO-2026-1101', 5, 5, N'Đơn đặt hàng bán tháng 11/2026', 9825000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (13, N'A02', N'2026', N'HD20261101', N'V', N'HD', N'V', N'2026-11-08', N'HD-2026-1101', 5, 4, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1101', 9825000.0, 786000.0, 10611000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (13, N'HD20261101', N'A02', N'HD', N'2026-11-08', N'HD-2026-1101', N'131', 5, 30, 10611000.0, 0.0, 10611000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1101', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 25, N'A02', N'2026', N'HD20261101', N'V', N'V', N'HD', N'2026-11-08', N'HD-2026-1101', N'Doanh thu bán hàng HD-2026-1101', N'131', N'5111', N'131', N'5111', 9825000.0, 9825000.0, 9825000.0, 5, 4, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (27, N'A01', N'SO14', 1, N'2026-11-13', N'SOR27', 3, N'Thép thanh vằn D12 - Việt Nhật', N'Cây', 25.0, 172000, 172000, 4300000.0, 4300000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (27, N'A01', N'HD20261102', N'HDR27', 1, N'V', N'HD', N'2026-11-13', N'131', N'5111', N'632', N'1561', 1, 3, N'Cây', 25.0, 145000, 172000, 4300000.0, 3625000.0, N'VAT08', 8.0, 344000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 51, N'A01', N'2026', N'HD20261102', N'2', N'HD', N'2026-11-13', N'VND', 1.0, N'HD-2026-1102', N'Xuất bán Thép thanh vằn D12 - Việt Nhật', 1, 3, N'Cây', 25.0, 145000, 172000, 3625000.0, 4300000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (28, N'A01', N'SO14', 2, N'2026-11-13', N'SOR28', 4, N'Khung giàn thép gia công hoàn thiện', N'Bộ', 25.0, 3150000, 3150000, 78750000.0, 78750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (28, N'A01', N'HD20261102', N'HDR28', 2, N'V', N'HD', N'2026-11-13', N'131', N'5111', N'632', N'1561', 1, 4, N'Bộ', 25.0, 2400000, 3150000, 78750000.0, 60000000.0, N'VAT08', 8.0, 6300000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 52, N'A01', N'2026', N'HD20261102', N'2', N'HD', N'2026-11-13', N'VND', 1.0, N'HD-2026-1102', N'Xuất bán Khung giàn thép gia công hoàn thiện', 1, 4, N'Bộ', 25.0, 2400000, 3150000, 60000000.0, 78750000.0, N'632', N'1561', 6, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (14, N'A01', N'SO14', N'SO', N'2026-11-13', N'SO-2026-1102', 6, 5, N'Đơn đặt hàng bán tháng 11/2026', 83050000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (14, N'A01', N'2026', N'HD20261102', N'V', N'HD', N'V', N'2026-11-13', N'HD-2026-1102', 6, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1102', 83050000.0, 6644000.0, 89694000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (14, N'HD20261102', N'A01', N'HD', N'2026-11-13', N'HD-2026-1102', N'131', 6, 30, 89694000.0, 0.0, 89694000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1102', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 26, N'A01', N'2026', N'HD20261102', N'V', N'V', N'HD', N'2026-11-13', N'HD-2026-1102', N'Doanh thu bán hàng HD-2026-1102', N'131', N'5111', N'131', N'5111', 83050000.0, 83050000.0, 83050000.0, 6, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (29, N'A01', N'SO15', 1, N'2026-11-18', N'SOR29', 5, N'Dây điện đơn Cadivi 1.5mm2', N'Cuộn', 25.0, 510000, 510000, 12750000.0, 12750000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (29, N'A01', N'HD20261103', N'HDR29', 1, N'V', N'HD', N'2026-11-18', N'131', N'5111', N'632', N'1561', 1, 5, N'Cuộn', 25.0, 420000, 510000, 12750000.0, 10500000.0, N'VAT08', 8.0, 1020000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 53, N'A01', N'2026', N'HD20261103', N'2', N'HD', N'2026-11-18', N'VND', 1.0, N'HD-2026-1103', N'Xuất bán Dây điện đơn Cadivi 1.5mm2', 1, 5, N'Cuộn', 25.0, 420000, 510000, 10500000.0, 12750000.0, N'632', N'1561', 1, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (30, N'A01', N'SO15', 2, N'2026-11-18', N'SOR30', 6, N'Dây cáp điện Trần Phú 2x2.5', N'Cuộn', 25.0, 1080000, 1080000, 27000000.0, 27000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (30, N'A01', N'HD20261103', N'HDR30', 2, N'V', N'HD', N'2026-11-18', N'131', N'5111', N'632', N'1561', 1, 6, N'Cuộn', 25.0, 890000, 1080000, 27000000.0, 22250000.0, N'VAT08', 8.0, 2160000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 54, N'A01', N'2026', N'HD20261103', N'2', N'HD', N'2026-11-18', N'VND', 1.0, N'HD-2026-1103', N'Xuất bán Dây cáp điện Trần Phú 2x2.5', 1, 6, N'Cuộn', 25.0, 890000, 1080000, 22250000.0, 27000000.0, N'632', N'1561', 1, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (15, N'A01', N'SO15', N'SO', N'2026-11-18', N'SO-2026-1103', 1, 5, N'Đơn đặt hàng bán tháng 11/2026', 39750000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (15, N'A01', N'2026', N'HD20261103', N'V', N'HD', N'V', N'2026-11-18', N'HD-2026-1103', 1, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1103', 39750000.0, 3180000.0, 42930000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (15, N'HD20261103', N'A01', N'HD', N'2026-11-18', N'HD-2026-1103', N'131', 1, 30, 42930000.0, 0.0, 42930000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1103', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 27, N'A01', N'2026', N'HD20261103', N'V', N'V', N'HD', N'2026-11-18', N'HD-2026-1103', N'Doanh thu bán hàng HD-2026-1103', N'131', N'5111', N'131', N'5111', 39750000.0, 39750000.0, 39750000.0, 1, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (31, N'A01', N'SO16', 1, N'2026-11-23', N'SOR31', 7, N'Aptomat MCB Schneider 2P 32A', N'Cái', 25.0, 240000, 240000, 6000000.0, 6000000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (31, N'A01', N'HD20261104', N'HDR31', 1, N'V', N'HD', N'2026-11-23', N'131', N'5111', N'632', N'1561', 1, 7, N'Cái', 25.0, 185000, 240000, 6000000.0, 4625000.0, N'VAT08', 8.0, 480000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 55, N'A01', N'2026', N'HD20261104', N'2', N'HD', N'2026-11-23', N'VND', 1.0, N'HD-2026-1104', N'Xuất bán Aptomat MCB Schneider 2P 32A', 1, 7, N'Cái', 25.0, 185000, 240000, 4625000.0, 6000000.0, N'632', N'1561', 2, 4);
INSERT INTO dbo.b30bizdocdetailso (id, branchcode, bizdocid, builtinorder, docdate, rowid, itemid, description, unit, quantity, unitcost, originalunitcost, amount, originalamount, isactive) VALUES (32, N'A01', N'SO16', 2, N'2026-11-23', N'SOR32', 8, N'Đèn LED Highbay 150W Rạng Đông', N'Cái', 25.0, 1450000, 1450000, 36250000.0, 36250000.0, 1);
INSERT INTO dbo.b30accdocsales1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, debitaccount, creditaccount, debitaccount2, creditaccount2, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, taxcode, taxrate, amount3, isactive) VALUES (32, N'A01', N'HD20261104', N'HDR32', 2, N'V', N'HD', N'2026-11-23', N'131', N'5111', N'632', N'1561', 1, 8, N'Cái', 25.0, 1150000, 1450000, 36250000.0, 28750000.0, N'VAT08', 8.0, 2900000.0, 1);
INSERT INTO dbo.b30stockledger (datatype, id, branchcode, fiscalyear, stt, docgroup, doccode, docdate, currencycode, exchangerate, docno, description, warehouseid, itemid, unit, quantity, unitcost, unitprice, amount, amount2, debitaccount, creditaccount, customerid, docstatus) VALUES (N'OUT', 56, N'A01', N'2026', N'HD20261104', N'2', N'HD', N'2026-11-23', N'VND', 1.0, N'HD-2026-1104', N'Xuất bán Đèn LED Highbay 150W Rạng Đông', 1, 8, N'Cái', 25.0, 1150000, 1450000, 28750000.0, 36250000.0, N'632', N'1561', 2, 4);
INSERT INTO dbo.b30bizdocso (id, branchcode, bizdocid, doccode, docdate, docno, customerid, employeeid, description, totalamount, docstatus, isactive) VALUES (16, N'A01', N'SO16', N'SO', N'2026-11-23', N'SO-2026-1104', 2, 5, N'Đơn đặt hàng bán tháng 11/2026', 42250000.0, 4, 1);
INSERT INTO dbo.b30accdocsales (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, warehouseid, employeeid, currencycode, exchangerate, description, totalamount0, totalamount3, totalamount, docstatus, posted, postgl, postsl) VALUES (16, N'A01', N'2026', N'HD20261104', N'V', N'HD', N'V', N'2026-11-23', N'HD-2026-1104', 2, 1, 5, N'VND', 1.0, N'Hóa đơn bán hàng HD-2026-1104', 42250000.0, 3380000.0, 45630000.0, 4, 1, 1, 1);
INSERT INTO dbo.b30duedocsales (id, stt, branchcode, doccode, docdate, docno, account, customerid, duedate, dueamount, paidamount, openpaidamount, currencycode, exchangerate, description, isactive) VALUES (16, N'HD20261104', N'A01', N'HD', N'2026-11-23', N'HD-2026-1104', N'131', 2, 30, 45630000.0, 0.0, 45630000.0, N'VND', 1.0, N'Công nợ phải thu HD-2026-1104', 1);
INSERT INTO dbo.b30generalledger (datatype, entryno, id, branchcode, fiscalyear, stt, ma_nvu, docgroup, doccode, docdate, docno, description, account, crspaccount, debitaccount, creditaccount, amount, debitamount, creditamount, customerid, warehouseid, employeeid, currencycode, exchangerate) VALUES (N'GL', N'1', 28, N'A01', N'2026', N'HD20261104', N'V', N'V', N'HD', N'2026-11-23', N'HD-2026-1104', N'Doanh thu bán hàng HD-2026-1104', N'131', N'5111', N'131', N'5111', 42250000.0, 42250000.0, 42250000.0, 2, 1, 5, N'VND', 1.0);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (1, N'A01', N'2026', N'PN20261001', N'V', N'PN', N'V', N'2026-10-11', N'PN-2026-001', 1, 8, N'Phiếu nhập kho thành phẩm/vật tư đợt 1', 25000000, 4, 1);
INSERT INTO dbo.b30accdocitem1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (1, N'A01', N'PN20261001', N'PNR1', 1, N'V', N'PN', N'2026-10-11', 1, 1, N'Kg', 100, 16500, 1650000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (2, N'A01', N'2026', N'PX20261001', N'V', N'PX', N'V', N'2026-10-16', N'PX-2026-001', 1, 8, N'Phiếu xuất kho sản xuất đợt 1', 12000000, 4, 1);
INSERT INTO dbo.b30accdocitem2 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (2, N'A01', N'PX20261001', N'PXR2', 1, N'V', N'PX', N'2026-10-16', 1, 1, N'Kg', 40, 16500, 660000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (3, N'A01', N'2026', N'PN20261002', N'V', N'PN', N'V', N'2026-10-12', N'PN-2026-002', 1, 8, N'Phiếu nhập kho thành phẩm/vật tư đợt 2', 25000000, 4, 1);
INSERT INTO dbo.b30accdocitem1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (3, N'A01', N'PN20261002', N'PNR3', 1, N'V', N'PN', N'2026-10-12', 1, 2, N'Kg', 100, 16800, 1680000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (4, N'A01', N'2026', N'PX20261002', N'V', N'PX', N'V', N'2026-10-17', N'PX-2026-002', 1, 8, N'Phiếu xuất kho sản xuất đợt 2', 12000000, 4, 1);
INSERT INTO dbo.b30accdocitem2 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (4, N'A01', N'PX20261002', N'PXR4', 1, N'V', N'PX', N'2026-10-17', 1, 2, N'Kg', 40, 16800, 672000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (5, N'A01', N'2026', N'PN20261003', N'V', N'PN', N'V', N'2026-10-13', N'PN-2026-003', 1, 8, N'Phiếu nhập kho thành phẩm/vật tư đợt 3', 25000000, 4, 1);
INSERT INTO dbo.b30accdocitem1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (5, N'A01', N'PN20261003', N'PNR5', 1, N'V', N'PN', N'2026-10-13', 1, 3, N'Cây', 100, 145000, 14500000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (6, N'A01', N'2026', N'PX20261003', N'V', N'PX', N'V', N'2026-10-18', N'PX-2026-003', 1, 8, N'Phiếu xuất kho sản xuất đợt 3', 12000000, 4, 1);
INSERT INTO dbo.b30accdocitem2 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (6, N'A01', N'PX20261003', N'PXR6', 1, N'V', N'PX', N'2026-10-18', 1, 3, N'Cây', 40, 145000, 5800000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (7, N'A01', N'2026', N'PN20261004', N'V', N'PN', N'V', N'2026-10-14', N'PN-2026-004', 1, 8, N'Phiếu nhập kho thành phẩm/vật tư đợt 4', 25000000, 4, 1);
INSERT INTO dbo.b30accdocitem1 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (7, N'A01', N'PN20261004', N'PNR7', 1, N'V', N'PN', N'2026-10-14', 1, 4, N'Bộ', 100, 2400000, 240000000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (8, N'A01', N'2026', N'PX20261004', N'V', N'PX', N'V', N'2026-10-19', N'PX-2026-004', 1, 8, N'Phiếu xuất kho sản xuất đợt 4', 12000000, 4, 1);
INSERT INTO dbo.b30accdocitem2 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (8, N'A01', N'PX20261004', N'PXR8', 1, N'V', N'PX', N'2026-10-19', 1, 4, N'Bộ', 40, 2400000, 96000000, 1);
INSERT INTO dbo.b30accdocitem (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, warehouseid, receiptwarehouseid, employeeid, description, totalamount, docstatus, posted) VALUES (9, N'A01', N'2026', N'DC20261001', N'V', N'DC', N'V', N'2026-10-22', N'DC-2026-001', 1, 2, 8, N'Điều chuyển kho K01 -> K02', 8250000, 4, 1);
INSERT INTO dbo.b30accdocitem3 (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, warehouseid, itemid, unit, quantity, unitcost, amount, isactive) VALUES (1, N'A01', N'DC20261001', N'DCR1', 1, N'V', N'DC', N'2026-10-22', 1, 1, N'Kg', 500, 16500, 8250000, 1);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (1, N'A01', N'2026', N'CUR-1-1', 1, 1, 1850.0, 16500, 30525000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (2, N'A01', N'2026', N'CUR-1-2', 1, 2, 1850.0, 16800, 31080000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (3, N'A01', N'2026', N'CUR-1-3', 1, 3, 35.0, 145000, 5075000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (4, N'A01', N'2026', N'CUR-1-4', 1, 4, 195.0, 2400000, 468000000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (5, N'A01', N'2026', N'CUR-1-5', 1, 5, 170.0, 420000, 71400000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (6, N'A01', N'2026', N'CUR-1-6', 1, 6, 10.0, 890000, 8900000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (7, N'A01', N'2026', N'CUR-1-7', 1, 7, 0.0, 185000, 0.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (8, N'A01', N'2026', N'CUR-1-8', 1, 8, 0.0, 1150000, 0.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (9, N'A01', N'2026', N'CUR-1-9', 1, 9, 60.0, 48000, 2880000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (10, N'A01', N'2026', N'CUR-1-10', 1, 10, 60.0, 74000, 4440000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (11, N'A01', N'2026', N'CUR-1-11', 1, 11, 60.0, 52000, 3120000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (12, N'A01', N'2026', N'CUR-1-12', 1, 12, 60.0, 11500, 690000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (13, N'A01', N'2026', N'CUR-2-1', 2, 1, 250.0, 16500, 4125000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (14, N'A01', N'2026', N'CUR-2-2', 2, 2, 250.0, 16800, 4200000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (15, N'A01', N'2026', N'CUR-2-3', 2, 3, 35.0, 145000, 5075000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (16, N'A01', N'2026', N'CUR-2-4', 2, 4, 35.0, 2400000, 84000000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (17, N'A01', N'2026', N'CUR-2-5', 2, 5, 60.0, 420000, 25200000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (18, N'A01', N'2026', N'CUR-2-6', 2, 6, 60.0, 890000, 53400000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (19, N'A01', N'2026', N'CUR-2-7', 2, 7, 60.0, 185000, 11100000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (20, N'A01', N'2026', N'CUR-2-8', 2, 8, 60.0, 1150000, 69000000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (21, N'A01', N'2026', N'CUR-2-9', 2, 9, 60.0, 48000, 2880000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (22, N'A01', N'2026', N'CUR-2-10', 2, 10, 60.0, 74000, 4440000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (23, N'A01', N'2026', N'CUR-2-11', 2, 11, 60.0, 52000, 3120000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (24, N'A01', N'2026', N'CUR-2-12', 2, 12, 60.0, 11500, 690000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (25, N'A02', N'2026', N'CUR-4-1', 4, 1, 0.0, 16500, 0.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (26, N'A02', N'2026', N'CUR-4-2', 4, 2, 0.0, 16800, 0.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (27, N'A02', N'2026', N'CUR-4-3', 4, 3, 10.0, 145000, 1450000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (28, N'A02', N'2026', N'CUR-4-4', 4, 4, 10.0, 2400000, 24000000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (29, N'A02', N'2026', N'CUR-4-5', 4, 5, 10.0, 420000, 4200000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (30, N'A02', N'2026', N'CUR-4-6', 4, 6, 10.0, 890000, 8900000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (31, N'A02', N'2026', N'CUR-4-7', 4, 7, 195.0, 185000, 36075000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (32, N'A02', N'2026', N'CUR-4-8', 4, 8, 195.0, 1150000, 224250000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (33, N'A02', N'2026', N'CUR-4-9', 4, 9, 60.0, 48000, 2880000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (34, N'A02', N'2026', N'CUR-4-10', 4, 10, 60.0, 74000, 4440000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (35, N'A02', N'2026', N'CUR-4-11', 4, 11, 60.0, 52000, 3120000.0);
INSERT INTO dbo.b30currentinventory (id, branchcode, fiscalyear, inventoryid, warehouseid, itemid, quantity, averageunitcost, amount) VALUES (36, N'A02', N'2026', N'CUR-4-12', 4, 12, 60.0, 11500, 690000.0);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (1, N'A01', N'2026', N'PT20261001', N'K', N'PT', N'K', N'2026-10-05', N'PT-2026-001', 1, 3, N'VND', 1.0, N'Thu tiền khách hàng theo hóa đơn đợt 1', 150000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashreceipt (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (1, N'A01', N'PT20261001', N'PTR1', 1, N'K', N'PT', N'2026-10-05', N'Thu tiền hàng KH001', N'1111', N'131', 1, 150000000.0, 1, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (2, N'A01', N'2026', N'PC20261001', N'K', N'PC', N'K', N'2026-10-06', N'PC-2026-001', 7, 3, N'VND', 1.0, N'Chi thanh toán nhà cung cấp đợt 1', 45000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashpayment (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (1, N'A01', N'PC20261001', N'PCR1', 1, N'K', N'PC', N'2026-10-06', N'Thanh toán NCC001', N'331', N'1121', 7, 45000000.0, 2, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (3, N'A01', N'2026', N'PT20261002', N'K', N'PT', N'K', N'2026-10-10', N'PT-2026-002', 2, 3, N'VND', 1.0, N'Thu tiền khách hàng theo hóa đơn đợt 2', 300000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashreceipt (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (2, N'A01', N'PT20261002', N'PTR2', 1, N'K', N'PT', N'2026-10-10', N'Thu tiền hàng KH002', N'1111', N'131', 2, 300000000.0, 1, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (4, N'A01', N'2026', N'PC20261002', N'K', N'PC', N'K', N'2026-10-12', N'PC-2026-002', 8, 3, N'VND', 1.0, N'Chi thanh toán nhà cung cấp đợt 2', 90000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashpayment (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (2, N'A01', N'PC20261002', N'PCR2', 1, N'K', N'PC', N'2026-10-12', N'Thanh toán NCC002', N'331', N'1121', 8, 90000000.0, 2, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (5, N'A01', N'2026', N'PT20261003', N'K', N'PT', N'K', N'2026-10-15', N'PT-2026-003', 3, 3, N'VND', 1.0, N'Thu tiền khách hàng theo hóa đơn đợt 3', 450000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashreceipt (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (3, N'A01', N'PT20261003', N'PTR3', 1, N'K', N'PT', N'2026-10-15', N'Thu tiền hàng KH003', N'1111', N'131', 3, 450000000.0, 1, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (6, N'A01', N'2026', N'PC20261003', N'K', N'PC', N'K', N'2026-10-18', N'PC-2026-003', 9, 3, N'VND', 1.0, N'Chi thanh toán nhà cung cấp đợt 3', 135000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashpayment (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (3, N'A01', N'PC20261003', N'PCR3', 1, N'K', N'PC', N'2026-10-18', N'Thanh toán NCC003', N'331', N'1121', 9, 135000000.0, 2, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (7, N'A01', N'2026', N'PT20261004', N'K', N'PT', N'K', N'2026-10-20', N'PT-2026-004', 4, 3, N'VND', 1.0, N'Thu tiền khách hàng theo hóa đơn đợt 4', 600000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashreceipt (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (4, N'A01', N'PT20261004', N'PTR4', 1, N'K', N'PT', N'2026-10-20', N'Thu tiền hàng KH004', N'1111', N'131', 4, 600000000.0, 1, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, customerid, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (8, N'A01', N'2026', N'PC20261004', N'K', N'PC', N'K', N'2026-10-24', N'PC-2026-004', 10, 3, N'VND', 1.0, N'Chi thanh toán nhà cung cấp đợt 4', 180000000.0, 4, 1);
INSERT INTO dbo.b30accdoccashpayment (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, customerid, amount, cashflowid, isactive) VALUES (4, N'A01', N'PC20261004', N'PCR4', 1, N'K', N'PC', N'2026-10-24', N'Thanh toán NCC004', N'331', N'1121', 10, 180000000.0, 2, 1);
INSERT INTO dbo.b30accdoc (id, branchcode, fiscalyear, stt, docgroup, doccode, ma_nvu, docdate, docno, employeeid, currencycode, exchangerate, description, totalamount, docstatus, posted) VALUES (9, N'A01', N'2026', N'PK20261001', N'K', N'PK', N'K', N'2026-10-31', N'PK-2026-001', 2, N'VND', 1.0, N'Bút toán hạch toán chi phí lương tháng 10/2026', 195000000, 4, 1);
INSERT INTO dbo.b30accdocjournalentry (id, branchcode, stt, rowid, builtinorder, docgroup, doccode, docdate, description, debitaccount, creditaccount, amount, isactive) VALUES (1, N'A01', N'PK20261001', N'PKR1', 1, N'K', N'PK', N'2026-10-31', N'Hạch toán chi phí lương tháng 10/2026', N'642', N'334', 195000000, 1);
INSERT INTO dbo.b30accdocother (id, branchcode, stt, rowid, builtinorder, doccode, docdate, description, debitaccount, creditaccount, amount, isactive) VALUES (1, N'A01', N'PK20261001', N'POR1', 1, N'BT', N'2026-10-31', N'Bút toán đối trừ công nợ cuối kỳ', N'331', N'131', 12000000, 1);
INSERT INTO dbo.b20hrmshift (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'HC', N'Ca hành chính (08:00 - 17:30)', 1);
INSERT INTO dbo.b20hrmshift (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'SX1', N'Ca sản xuất sáng (06:00 - 14:00)', 1);
INSERT INTO dbo.b20hrmsalarytype (id, branchcode, code, name, isactive) VALUES (1, N'A01', N'LUONG_CB', N'Lương cơ bản theo ngày công', 1);
INSERT INTO dbo.b20hrmsalarytype (id, branchcode, code, name, isactive) VALUES (2, N'A01', N'PHU_CAP', N'Phụ cấp ăn trưa & đi lại', 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (1, N'2026', N'LA', N'HDLD-2025-001', N'2025-01-01', N'2025-01-01', 1, N'Giám đốc điều hành', N'2025-01-01', 25500000, 25500000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (1, N'A01', N'ATT1', N'2026-09-28', 1, 1, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (1, N'A01', N'PAY1', N'2026-09-28', 1, 1, 25500000, 22.0, 21.5, 4.0, 25400454.55, 22733406.82, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (11, N'A01', N'ATT11', N'2026-10-28', 1, 1, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (11, N'A01', N'PAY11', N'2026-10-28', 1, 1, 25500000, 22.0, 21.5, 4.0, 25400454.55, 22733406.82, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (2, N'2026', N'LA', N'HDLD-2025-002', N'2025-01-01', N'2025-01-01', 2, N'Kế toán trưởng', N'2025-01-01', 24000000, 24000000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (2, N'A01', N'ATT2', N'2026-09-28', 2, 2, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (2, N'A01', N'PAY2', N'2026-09-28', 2, 2, 24000000, 22.0, 21.0, 8.0, 23869090.91, 21362836.36, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (12, N'A01', N'ATT12', N'2026-10-28', 2, 2, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (12, N'A01', N'PAY12', N'2026-10-28', 2, 2, 24000000, 22.0, 21.0, 8.0, 23869090.91, 21362836.36, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (3, N'2026', N'LA', N'HDLD-2025-003', N'2025-01-01', N'2025-01-01', 3, N'Kế toán công nợ', N'2025-01-01', 22500000, 22500000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (3, N'A01', N'ATT3', N'2026-09-28', 3, 2, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (3, N'A01', N'PAY3', N'2026-09-28', 3, 2, 22500000, 22.0, 22.0, 12.0, 23940000.0, 21426300.0, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (13, N'A01', N'ATT13', N'2026-10-28', 3, 2, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (13, N'A01', N'PAY13', N'2026-10-28', 3, 2, 22500000, 22.0, 22.0, 12.0, 23940000.0, 21426300.0, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (4, N'2026', N'LA', N'HDLD-2025-004', N'2025-01-01', N'2025-01-01', 4, N'Trưởng phòng Kinh doanh', N'2025-01-01', 21000000, 21000000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (4, N'A01', N'ATT4', N'2026-09-28', 4, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (4, N'A01', N'PAY4', N'2026-09-28', 4, 3, 21000000, 22.0, 21.5, 0.0, 20522727.27, 18367840.91, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (14, N'A01', N'ATT14', N'2026-10-28', 4, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (14, N'A01', N'PAY14', N'2026-10-28', 4, 3, 21000000, 22.0, 21.5, 0.0, 20522727.27, 18367840.91, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (5, N'2026', N'LA', N'HDLD-2025-005', N'2025-01-01', N'2025-01-01', 5, N'Chuyên viên Kinh doanh B2B', N'2025-01-01', 19500000, 19500000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (5, N'A01', N'ATT5', N'2026-09-28', 5, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (5, N'A01', N'PAY5', N'2026-09-28', 5, 3, 19500000, 22.0, 21.0, 4.0, 19093636.36, 17088804.54, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (15, N'A01', N'ATT15', N'2026-10-28', 5, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (15, N'A01', N'PAY15', N'2026-10-28', 5, 3, 19500000, 22.0, 21.0, 4.0, 19093636.36, 17088804.54, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (6, N'2026', N'LA', N'HDLD-2025-006', N'2025-01-01', N'2025-01-01', 6, N'Chuyên viên Kinh doanh', N'2025-01-01', 18000000, 18000000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (6, N'A01', N'ATT6', N'2026-09-28', 6, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (6, N'A01', N'PAY6', N'2026-09-28', 6, 3, 18000000, 22.0, 22.0, 8.0, 18960000.0, 16969200.0, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (16, N'A01', N'ATT16', N'2026-10-28', 6, 3, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (16, N'A01', N'PAY16', N'2026-10-28', 6, 3, 18000000, 22.0, 22.0, 8.0, 18960000.0, 16969200.0, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (7, N'2026', N'LA', N'HDLD-2025-007', N'2025-01-01', N'2025-01-01', 7, N'Trưởng bộ phận Kho vận', N'2025-01-01', 16500000, 16500000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (7, N'A01', N'ATT7', N'2026-09-28', 7, 4, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (7, N'A01', N'PAY7', N'2026-09-28', 7, 4, 16500000, 22.0, 21.5, 12.0, 17565000.0, 15720675.0, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (17, N'A01', N'ATT17', N'2026-10-28', 7, 4, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (17, N'A01', N'PAY17', N'2026-10-28', 7, 4, 16500000, 22.0, 21.5, 12.0, 17565000.0, 15720675.0, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (8, N'2026', N'LA', N'HDLD-2025-008', N'2025-01-01', N'2025-01-01', 8, N'Thủ kho K01', N'2025-01-01', 15000000, 15000000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (8, N'A01', N'ATT8', N'2026-09-28', 8, 4, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (8, N'A01', N'PAY8', N'2026-09-28', 8, 4, 15000000, 22.0, 21.0, 0.0, 14318181.82, 12814772.73, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (18, N'A01', N'ATT18', N'2026-10-28', 8, 4, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (18, N'A01', N'PAY18', N'2026-10-28', 8, 4, 15000000, 22.0, 21.0, 0.0, 14318181.82, 12814772.73, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (9, N'2026', N'LA', N'HDLD-2025-009', N'2025-01-01', N'2025-01-01', 9, N'Kỹ sư sản xuất', N'2025-01-01', 13500000, 13500000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (9, N'A01', N'ATT9', N'2026-09-28', 9, 5, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (9, N'A01', N'PAY9', N'2026-09-28', 9, 5, 13500000, 22.0, 22.0, 4.0, 13980000.0, 12512100.0, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (19, N'A01', N'ATT19', N'2026-10-28', 9, 5, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (19, N'A01', N'PAY19', N'2026-10-28', 9, 5, 13500000, 22.0, 22.0, 4.0, 13980000.0, 12512100.0, 1);
INSERT INTO dbo.b30hrmlabourcontract (id, fiscalyear, doccode, contractno, contractdate, effectivedate, employeeid, job, startdate, basesalary, basesalarypermonth, docstatus, isactive) VALUES (10, N'2026', N'LA', N'HDLD-2025-010', N'2025-01-01', N'2025-01-01', 10, N'Chuyên viên Hành chính Nhân sự', N'2025-01-01', 12000000, 12000000, 4, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (10, N'A01', N'ATT10', N'2026-09-28', 10, 6, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (10, N'A01', N'PAY10', N'2026-09-28', 10, 6, 12000000, 22.0, 21.5, 8.0, 12687272.73, 11355109.09, 1);
INSERT INTO dbo.b30hrmattendance (id, branchcode, rowid, date, employeeid, deptid, isconfirm, isactive) VALUES (20, N'A01', N'ATT20', N'2026-10-28', 10, 6, 1, 1);
INSERT INTO dbo.b30hrmpayroll (id, branchcode, rowid, date, employeeid, deptid, basesalary, work_day_std, work_day, normal_ovt, grosssalary, netsalary, isactive) VALUES (20, N'A01', N'PAY20', N'2026-10-28', 10, 6, 12000000, 22.0, 21.5, 8.0, 12687272.73, 11355109.09, 1);
INSERT INTO dbo.b30hrmdoc (id, branchcode, fiscalyear, hrmdocid, doccode, docdate, docno, description, deptid, isactive) VALUES (1, N'A01', N'2026', N'HRM1', N'HA', N'2026-10-01', N'QD-2026-001', N'Quyết định bổ nhiệm Trưởng bộ phận Kho vận', 4, 1);
INSERT INTO dbo.b30hrmdocdetail (id, branchcode, hrmdocid, rowid, builtinorder, doccode, docdate, docno, employeeid, deptid, isactive) VALUES (1, N'A01', N'HRM1', N'HRMD1', 1, N'HA', N'2026-10-01', N'QD-2026-001', 7, 4, 1);
INSERT INTO dbo.b20stationery (id, parentid, isgroup, isactive, branchcode, code, name, unit, unitprice, minqty) VALUES (1, -1, 0, 1, N'A01', N'VPP-A4', N'Giấy in A4 Double A 70gsm', N'Ram', 75000, 20);
INSERT INTO dbo.b20stationery (id, parentid, isgroup, isactive, branchcode, code, name, unit, unitprice, minqty) VALUES (2, -1, 0, 1, N'A01', N'VPP-BUT', N'Bút bi Thiên Long TL-027 Xanh', N'Hộp', 52000, 10);
INSERT INTO dbo.b20stationery (id, parentid, isgroup, isactive, branchcode, code, name, unit, unitprice, minqty) VALUES (3, -1, 0, 1, N'A01', N'VPP-FILE', N'File càng cua 7cm KingJim', N'Cái', 38000, 15);
INSERT INTO dbo.b20stationery (id, parentid, isgroup, isactive, branchcode, code, name, unit, unitprice, minqty) VALUES (4, -1, 0, 1, N'A01', N'VPP-GHIM', N'Hộp ghim bấm số 10 Plus', N'Hộp', 18000, 10);
INSERT INTO dbo.b30stationeryreq (id, branchcode, isactive, doccode, docno, docdate, employeeid, deptid, description, totalamount, docstatus, stt) VALUES (1, N'A01', 1, N'VP', N'VP-2026-001', N'2026-10-18', 10, 6, N'Đề nghị cấp phát VPP tháng 10/2026 Phòng HCNS', 1130000, 4, N'1');
INSERT INTO dbo.b30stationeryreqdetail (id, stationeryreqid, builtinorder, branchcode, isactive, stationeryid, unit, quantity, unitprice, amount) VALUES (1, 1, 1, N'A01', 1, 1, N'Ram', 10, 75000, 750000);
INSERT INTO dbo.b30stationeryreqdetail (id, stationeryreqid, builtinorder, branchcode, isactive, stationeryid, unit, quantity, unitprice, amount) VALUES (2, 1, 2, N'A01', 1, 3, N'Cái', 10, 38000, 380000);