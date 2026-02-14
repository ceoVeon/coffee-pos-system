# Product Requirements Document (PRD)
# ระบบ POS ร้านกาแฟ (Coffee Shop Point of Sale System)

**Version:** 1.0  
**Date:** February 14, 2026  
**Project Type:** Full-Stack Web Application  
**Status:** Draft

---

## 1. Executive Summary

### 1.1 Project Overview
ระบบ POS (Point of Sale) สำหรับร้านกาแฟที่ออกแบบมาเพื่อจัดการการขายหน้าร้าน, การบริหารสต็อกสินค้า, และการรายงานยอดขายแบบ real-time โดยมุ่งเน้นความรวดเร็ว, ความง่ายในการใช้งาน, และความแม่นยำของข้อมูล

### 1.2 Business Goals
- เพิ่มความเร็วในการรับออเดอร์และชำระเงิน
- ลดข้อผิดพลาดในการบันทึกออเดอร์
- ติดตามสต็อกสินค้าแบบ real-time
- วิเคราะห์ยอดขายและรายงานทางธุรกิจ
- รองรับการใช้งานหลายสาขา (Multi-branch support)

### 1.3 Target Users
- **พนักงานขาย (Cashier):** ผู้ใช้หลักที่รับออเดอร์และรับชำระเงิน
- **ผู้จัดการร้าน (Manager):** ดูรายงาน, จัดการพนักงานและสินค้า
- **เจ้าของกิจการ (Owner):** ดูภาพรวมธุรกิจ, รายงานทางการเงิน

---

## 2. Technology Stack

### 2.1 Frontend
- **Framework:** React 18+ with Vite
- **Language:** JavaScript/TypeScript
- **UI Library:** TailwindCSS + shadcn/ui
- **State Management:** Zustand
- **Data Fetching:** React Query (TanStack Query)
- **Routing:** React Router v6
- **Form Handling:** React Hook Form + Zod

### 2.2 Backend
- **Language:** Go 1.21+
- **Framework:** Gin Web Framework
- **ORM:** GORM
- **Authentication:** JWT
- **API Documentation:** Swagger/OpenAPI

### 2.3 Database
- **Primary Database:** PostgreSQL 15+
- **Migrations:** golang-migrate
- **Connection Pooling:** pgx

### 2.4 DevOps & Tools
- **Version Control:** Git
- **Container:** Docker + Docker Compose
- **API Testing:** Postman/Insomnia
- **Hot Reload:** Air (Go), Vite (React)

---

## 3. System Architecture

### 3.1 High-Level Architecture
```
┌─────────────────┐
│   React SPA     │ ← Frontend (Port 5173)
│   (Vite)        │
└────────┬────────┘
         │ HTTP/REST
         ↓
┌─────────────────┐
│   Go Backend    │ ← API Server (Port 8080)
│   (Gin)         │
└────────┬────────┘
         │ SQL
         ↓
┌─────────────────┐
│   PostgreSQL    │ ← Database (Port 5432)
└─────────────────┘
```

### 3.2 Database Schema Overview
- **users** - ข้อมูลผู้ใช้งานและสิทธิ์
- **products** - สินค้า/เมนู
- **categories** - หมวดหมู่สินค้า
- **inventory** - คลังสินค้า
- **orders** - ออเดอร์
- **order_items** - รายการสินค้าในออเดอร์
- **payments** - การชำระเงิน
- **branches** - ข้อมูลสาขา
- **shifts** - กะการทำงาน
- **reports** - ข้อมูลรายงาน (สรุป)

---

## 4. Functional Requirements

### 4.1 Authentication & Authorization

#### 4.1.1 User Login
- **FR-001:** ระบบต้องรองรับการ login ด้วย username/email และ password
- **FR-002:** ระบบต้องใช้ JWT token สำหรับ session management
- **FR-003:** Token มีอายุ 8 ชั่วโมง และสามารถ refresh ได้
- **FR-004:** รองรับ role-based access control (RBAC)

#### 4.1.2 User Roles
- **Owner:** สิทธิ์เต็มทุกฟังก์ชัน
- **Manager:** จัดการสาขา, ดูรายงาน, จัดการสินค้า
- **Cashier:** รับออเดอร์, รับชำระเงิน, ดูสต็อก (read-only)
- **Barista:** ดูออเดอร์ที่ต้องทำ, อัพเดทสถานะออเดอร์

### 4.2 Product Management (จัดการสินค้า)

#### 4.2.1 Menu/Product CRUD
- **FR-101:** เพิ่ม/แก้ไข/ลบสินค้า (Manager, Owner)
- **FR-102:** แต่ละสินค้ามีข้อมูล: ชื่อ, ราคา, หมวดหมู่, รูปภาพ, สถานะ (active/inactive)
- **FR-103:** รองรับ variants (เช่น ขนาด: S, M, L) พร้อมราคาที่แตกต่างกัน
- **FR-104:** รองรับ add-ons/modifiers (เช่น เพิ่มช็อต, เปลี่ยนนม)
- **FR-105:** จัดกลุ่มสินค้าตามหมวดหมู่ (เครื่องดื่มร้อน, เย็น, เบเกอรี่, etc.)

#### 4.2.2 Category Management
- **FR-106:** สร้าง/แก้ไข/ลบหมวดหมู่สินค้า
- **FR-107:** กำหนดลำดับการแสดงผลหมวดหมู่

### 4.3 Order Management (จัดการออเดอร์)

#### 4.3.1 Create Order
- **FR-201:** พนักงานสามารถสร้างออเดอร์ใหม่ได้
- **FR-202:** เลือกสินค้า, ระบุจำนวน, เลือก variants และ add-ons
- **FR-203:** แสดงราคารวมแบบ real-time
- **FR-204:** รองรับส่วนลด (discount) ทั้ง % และจำนวนเงิน
- **FR-205:** สามารถแก้ไขออเดอร์ก่อนชำระเงิน
- **FR-206:** บันทึกชื่อลูกค้า (optional) สำหรับเรียกรับ

#### 4.3.2 Order Processing
- **FR-207:** แสดงรายการออเดอร์ที่รอชำระเงิน (Pending)
- **FR-208:** แสดงรายการออเดอร์ที่ชำระแล้ว รอทำ (Paid - In Queue)
- **FR-209:** แสดงรายการออเดอร์ที่กำลังทำ (In Progress)
- **FR-210:** แสดงรายการออเดอร์เสร็จแล้ว (Completed)
- **FR-211:** สามารถยกเลิกออเดอร์พร้อมระบุเหตุผล (ต้องมีสิทธิ์)

#### 4.3.3 Order Display (Kitchen/Barista View)
- **FR-212:** หน้าจอแสดงออเดอร์สำหรับ Barista แบบ real-time
- **FR-213:** แยกแสดงตามหมวดหมู่เครื่องดื่ม (hot/cold/blended)
- **FR-214:** แสดงเวลาที่รอ และไฮไลท์ออเดอร์ที่รอนาน
- **FR-215:** อัพเดทสถานะออเดอร์ (เริ่มทำ → เสร็จแล้ว)

### 4.4 Payment Processing (ชำระเงิน)

#### 4.4.1 Payment Methods
- **FR-301:** รองรับเงินสด (Cash)
- **FR-302:** รองรับ QR Code (PromptPay)
- **FR-303:** รองรับบัตรเครดิต/เดบิต
- **FR-304:** รองรับการชำระแบบผสม (Split Payment)

#### 4.4.2 Payment Process
- **FR-305:** คำนวณเงินทอนอัตโนมัติ (สำหรับเงินสด)
- **FR-306:** พิมพ์ใบเสร็จหลังชำระเงิน
- **FR-307:** ส่ง e-Receipt ทาง email หรือ SMS (optional)
- **FR-308:** บันทึก payment log ทุกครั้ง

### 4.5 Inventory Management (จัดการสต็อก)

#### 4.5.1 Stock Tracking
- **FR-401:** ติดตามสต็อกวัตถุดิบแบบ real-time
- **FR-402:** แจ้งเตือนเมื่อสต็อกใกล้หมด (threshold setting)
- **FR-403:** บันทึกการเพิ่ม-ลดสต็อก (Stock In/Out)
- **FR-404:** รองรับหน่วยนับที่หลากหลาย (กก., ลิตร, ถุง, แก้ว)

#### 4.5.2 Stock Adjustment
- **FR-405:** ปรับสต็อกด้วยตนเอง พร้อมระบุเหตุผล
- **FR-406:** บันทึก history การปรับสต็อกทั้งหมด

### 4.6 Reporting & Analytics (รายงาน)

#### 4.6.1 Sales Reports
- **FR-501:** รายงานยอดขายรายวัน/รายสัปดาห์/รายเดือน
- **FR-502:** รายงานสินค้าขายดี (Top Selling Products)
- **FR-503:** รายงานยอดขายแยกตามหมวดหมู่
- **FR-504:** รายงานยอดขายแยกตามช่วงเวลา (Hour-by-hour)
- **FR-505:** รายงานรายได้แยกตามประเภทการชำระเงิน

#### 4.6.2 Staff Reports
- **FR-506:** รายงานยอดขายของพนักงานแต่ละคน
- **FR-507:** รายงานกะการทำงาน (Shift Report)

#### 4.6.3 Inventory Reports
- **FR-508:** รายงานสต็อกคงเหลือ
- **FR-509:** รายงานการใช้วัตถุดิบ
- **FR-510:** รายงานสินค้าใกล้หมดหรือหมดสต็อก

#### 4.6.4 Export & Print
- **FR-511:** Export รายงานเป็น PDF
- **FR-512:** Export รายงานเป็น Excel
- **FR-513:** พิมพ์รายงานได้โดยตรง

### 4.7 Branch Management (Multi-branch)

#### 4.7.1 Branch Setup
- **FR-601:** เพิ่ม/แก้ไข/ลบข้อมูลสาขา
- **FR-602:** แต่ละสาขามีข้อมูล: ชื่อ, ที่อยู่, เบอร์โทร, สถานะ
- **FR-603:** กำหนดพนักงานให้แต่ละสาขา

#### 4.7.2 Branch Operations
- **FR-604:** แยกข้อมูลสต็อกแต่ละสาขา
- **FR-605:** แยกรายงานยอดขายแต่ละสาขา
- **FR-606:** Owner สามารถดูข้อมูลรวมทุกสาขา

### 4.8 Shift Management (กะการทำงาน)

- **FR-701:** เปิด/ปิดกะการทำงาน (Shift Open/Close)
- **FR-702:** บันทึกเงินทุนต้นกะ (Opening Cash)
- **FR-703:** นับเงินปิดกะพร้อมสรุปยอดขาย
- **FR-704:** คำนวณความคลาดเคลื่อนของเงินสด
- **FR-705:** พิมพ์รายงานสรุปกะ

### 4.9 System Settings (ตั้งค่าระบบ)

- **FR-801:** ตั้งค่าข้อมูลร้าน (ชื่อ, ที่อยู่, โลโก้, เบอร์โทร)
- **FR-802:** ตั้งค่าภาษี (VAT)
- **FR-803:** ตั้งค่าเครื่องพิมพ์ใบเสร็จ
- **FR-804:** ตั้งค่าการแจ้งเตือน
- **FR-805:** ตั้งค่าสกุลเงิน
- **FR-806:** จัดการข้อมูลผู้ใช้งาน (User Management)

---

## 5. Non-Functional Requirements

### 5.1 Performance
- **NFR-001:** หน้า POS ต้องโหลดใน < 2 วินาที
- **NFR-002:** การสร้างออเดอร์ต้องเสร็จใน < 1 วินาที
- **NFR-003:** รองรับผู้ใช้พร้อมกัน 50+ sessions
- **NFR-004:** API response time < 500ms (average)

### 5.2 Security
- **NFR-101:** ข้อมูล sensitive ต้อง encrypt (passwords, payment info)
- **NFR-102:** ใช้ HTTPS สำหรับ production
- **NFR-103:** Implement rate limiting เพื่อป้องกัน brute force
- **NFR-104:** Session timeout หลังไม่ใช้งาน 30 นาที
- **NFR-105:** Audit log สำหรับ sensitive actions

### 5.3 Reliability
- **NFR-201:** Database backup อัตโนมัติทุกวัน
- **NFR-202:** System uptime ≥ 99.5%
- **NFR-203:** มี error logging และ monitoring

### 5.4 Usability
- **NFR-301:** UI รองรับ responsive design (tablet, desktop)
- **NFR-302:** รองรับภาษาไทยและอังกฤษ
- **NFR-303:** Keyboard shortcuts สำหรับ common actions
- **NFR-304:** Touch-friendly สำหรับ tablet

### 5.5 Scalability
- **NFR-401:** รองรับการเพิ่มสาขาได้ไม่จำกัด
- **NFR-402:** Database ออกแบบให้รองรับข้อมูล 1M+ transactions

### 5.6 Compatibility
- **NFR-501:** รองรับ Chrome, Firefox, Edge (latest versions)
- **NFR-502:** รองรับ iOS Safari, Android Chrome (mobile/tablet)
- **NFR-503:** รองรับเครื่องพิมพ์ใบเสร็จ (ESC/POS protocol)

---

## 6. User Interface Requirements

### 6.1 Main Screens

#### 6.1.1 Login Screen
- ฟอร์ม login (username/email + password)
- Remember me checkbox
- Forgot password link

#### 6.1.2 Dashboard (Home)
- สรุปยอดขายวันนี้
- จำนวนออเดอร์วันนี้
- สินค้าขายดี Top 5
- สต็อกที่ใกล้หมด
- กราฟยอดขายรายชั่วโมง

#### 6.1.3 POS Screen (หน้าขาย)
- **ส่วนซ้าย:** รายการสินค้าแบ่งตามหมวดหมู่ (grid view)
- **ส่วนขวา:** รายการออเดอร์ปัจจุบัน พร้อมยอดรวม
- **ปุ่มด่วน:** Hold Order, Discount, Clear, Payment
- **Search bar:** ค้นหาสินค้า

#### 6.1.4 Order Management Screen
- Tab: รอชำระ / ชำระแล้ว / กำลังทำ / เสร็จแล้ว / ยกเลิก
- Filter: ตามวันที่, ชื่อลูกค้า, พนักงาน
- Action buttons: View Detail, Edit, Cancel, Refund

#### 6.1.5 Kitchen Display Screen
- แสดงออเดอร์ที่ต้องทำเป็น cards
- สี-code ตามเวลาที่รอ (green < 5 min, yellow 5-10 min, red > 10 min)
- ปุ่ม Start / Complete สำหรับแต่ละออเดอร์

#### 6.1.6 Product Management Screen
- ตารางแสดงรายการสินค้าทั้งหมด
- ปุ่ม Add New Product
- Actions: Edit, Delete, Toggle Active/Inactive
- Filter ตามหมวดหมู่

#### 6.1.7 Inventory Screen
- รายการสต็อกทั้งหมด
- Stock Level indicator (green/yellow/red)
- ปุ่ม Add Stock / Adjust Stock
- History log

#### 6.1.8 Reports Screen
- เมนูเลือกประเภทรายงาน
- Date range picker
- กราฟและตาราง
- ปุ่ม Export (PDF, Excel)

### 6.2 Design Guidelines
- **Color Scheme:** 
  - Primary: Coffee brown (#6F4E37)
  - Secondary: Cream (#F5F5DC)
  - Accent: Gold (#FFD700)
  - Success: Green (#10B981)
  - Warning: Yellow (#F59E0B)
  - Error: Red (#EF4444)
- **Typography:** 
  - Headings: Prompt (Thai) / Inter (English)
  - Body: Sarabun (Thai) / Inter (English)
- **Components:** shadcn/ui components with custom coffee theme

---

## 7. API Endpoints (Backend)

### 7.1 Authentication
```
POST   /api/v1/auth/login
POST   /api/v1/auth/logout
POST   /api/v1/auth/refresh
GET    /api/v1/auth/me
```

### 7.2 Products
```
GET    /api/v1/products
GET    /api/v1/products/:id
POST   /api/v1/products
PUT    /api/v1/products/:id
DELETE /api/v1/products/:id
GET    /api/v1/products/categories
```

### 7.3 Orders
```
GET    /api/v1/orders
GET    /api/v1/orders/:id
POST   /api/v1/orders
PUT    /api/v1/orders/:id
DELETE /api/v1/orders/:id
PATCH  /api/v1/orders/:id/status
GET    /api/v1/orders/pending
GET    /api/v1/orders/active
```

### 7.4 Payments
```
POST   /api/v1/payments
GET    /api/v1/payments/:order_id
POST   /api/v1/payments/:id/refund
```

### 7.5 Inventory
```
GET    /api/v1/inventory
GET    /api/v1/inventory/:id
POST   /api/v1/inventory/adjust
GET    /api/v1/inventory/low-stock
GET    /api/v1/inventory/history
```

### 7.6 Reports
```
GET    /api/v1/reports/sales/daily
GET    /api/v1/reports/sales/summary
GET    /api/v1/reports/products/top-selling
GET    /api/v1/reports/staff/performance
GET    /api/v1/reports/inventory/usage
POST   /api/v1/reports/export
```

### 7.7 Users & Staff
```
GET    /api/v1/users
GET    /api/v1/users/:id
POST   /api/v1/users
PUT    /api/v1/users/:id
DELETE /api/v1/users/:id
```

### 7.8 Branches
```
GET    /api/v1/branches
GET    /api/v1/branches/:id
POST   /api/v1/branches
PUT    /api/v1/branches/:id
DELETE /api/v1/branches/:id
```

### 7.9 Shifts
```
POST   /api/v1/shifts/open
POST   /api/v1/shifts/close
GET    /api/v1/shifts/current
GET    /api/v1/shifts/history
```

---

## 8. Database Schema

### 8.1 Core Tables

#### users
```sql
id              UUID PRIMARY KEY
username        VARCHAR(50) UNIQUE NOT NULL
email           VARCHAR(100) UNIQUE NOT NULL
password_hash   VARCHAR(255) NOT NULL
full_name       VARCHAR(100) NOT NULL
role            VARCHAR(20) NOT NULL -- owner, manager, cashier, barista
branch_id       UUID REFERENCES branches(id)
is_active       BOOLEAN DEFAULT true
created_at      TIMESTAMP
updated_at      TIMESTAMP
```

#### branches
```sql
id              UUID PRIMARY KEY
name            VARCHAR(100) NOT NULL
address         TEXT
phone           VARCHAR(20)
is_active       BOOLEAN DEFAULT true
created_at      TIMESTAMP
updated_at      TIMESTAMP
```

#### categories
```sql
id              UUID PRIMARY KEY
name            VARCHAR(100) NOT NULL
description     TEXT
display_order   INTEGER
is_active       BOOLEAN DEFAULT true
created_at      TIMESTAMP
updated_at      TIMESTAMP
```

#### products
```sql
id              UUID PRIMARY KEY
name            VARCHAR(100) NOT NULL
description     TEXT
category_id     UUID REFERENCES categories(id)
base_price      DECIMAL(10,2) NOT NULL
image_url       VARCHAR(500)
is_active       BOOLEAN DEFAULT true
branch_id       UUID REFERENCES branches(id)
created_at      TIMESTAMP
updated_at      TIMESTAMP
```

#### product_variants
```sql
id              UUID PRIMARY KEY
product_id      UUID REFERENCES products(id)
name            VARCHAR(50) -- S, M, L
price_modifier  DECIMAL(10,2) -- +0, +10, +20
created_at      TIMESTAMP
```

#### product_modifiers
```sql
id              UUID PRIMARY KEY
product_id      UUID REFERENCES products(id)
name            VARCHAR(50) -- extra shot, soy milk
price           DECIMAL(10,2)
created_at      TIMESTAMP
```

#### orders
```sql
id              UUID PRIMARY KEY
order_number    VARCHAR(20) UNIQUE NOT NULL
customer_name   VARCHAR(100)
branch_id       UUID REFERENCES branches(id)
user_id         UUID REFERENCES users(id)
status          VARCHAR(20) -- pending, paid, in_progress, completed, cancelled
subtotal        DECIMAL(10,2)
discount_amount DECIMAL(10,2) DEFAULT 0
tax_amount      DECIMAL(10,2)
total_amount    DECIMAL(10,2)
notes           TEXT
created_at      TIMESTAMP
updated_at      TIMESTAMP
completed_at    TIMESTAMP
cancelled_at    TIMESTAMP
cancel_reason   TEXT
```

#### order_items
```sql
id              UUID PRIMARY KEY
order_id        UUID REFERENCES orders(id)
product_id      UUID REFERENCES products(id)
product_name    VARCHAR(100) -- snapshot
variant_id      UUID REFERENCES product_variants(id)
variant_name    VARCHAR(50)
quantity        INTEGER NOT NULL
unit_price      DECIMAL(10,2)
subtotal        DECIMAL(10,2)
notes           TEXT -- special instructions
created_at      TIMESTAMP
```

#### order_item_modifiers
```sql
id              UUID PRIMARY KEY
order_item_id   UUID REFERENCES order_items(id)
modifier_id     UUID REFERENCES product_modifiers(id)
modifier_name   VARCHAR(50)
price           DECIMAL(10,2)
created_at      TIMESTAMP
```

#### payments
```sql
id              UUID PRIMARY KEY
order_id        UUID REFERENCES orders(id)
payment_method  VARCHAR(20) -- cash, qr_code, card
amount          DECIMAL(10,2)
received_amount DECIMAL(10,2) -- for cash
change_amount   DECIMAL(10,2) -- for cash
reference_number VARCHAR(100) -- for qr/card
status          VARCHAR(20) -- pending, completed, failed, refunded
paid_at         TIMESTAMP
created_at      TIMESTAMP
```

#### inventory
```sql
id              UUID PRIMARY KEY
item_name       VARCHAR(100) NOT NULL
unit            VARCHAR(20) -- kg, liter, piece
current_stock   DECIMAL(10,2)
min_stock       DECIMAL(10,2) -- threshold
unit_cost       DECIMAL(10,2)
branch_id       UUID REFERENCES branches(id)
created_at      TIMESTAMP
updated_at      TIMESTAMP
```

#### inventory_transactions
```sql
id              UUID PRIMARY KEY
inventory_id    UUID REFERENCES inventory(id)
transaction_type VARCHAR(20) -- in, out, adjustment
quantity        DECIMAL(10,2)
reference_type  VARCHAR(50) -- purchase, usage, adjustment
reference_id    UUID
notes           TEXT
user_id         UUID REFERENCES users(id)
created_at      TIMESTAMP
```

#### shifts
```sql
id              UUID PRIMARY KEY
branch_id       UUID REFERENCES branches(id)
user_id         UUID REFERENCES users(id)
opened_at       TIMESTAMP
closed_at       TIMESTAMP
opening_cash    DECIMAL(10,2)
closing_cash    DECIMAL(10,2)
expected_cash   DECIMAL(10,2)
cash_difference DECIMAL(10,2)
total_sales     DECIMAL(10,2)
notes           TEXT
```

---

## 9. Development Phases

### Phase 1: Foundation (Week 1-2)
- [ ] Project setup (React + Vite, Go, PostgreSQL)
- [ ] Database schema design and migrations
- [ ] Authentication system (JWT)
- [ ] Basic CRUD APIs
- [ ] React routing setup
- [ ] UI component library integration

### Phase 2: Core POS Features (Week 3-4)
- [ ] Product management UI
- [ ] POS screen (order creation)
- [ ] Payment processing
- [ ] Order management
- [ ] Receipt printing

### Phase 3: Inventory & Kitchen (Week 5-6)
- [ ] Inventory management
- [ ] Stock tracking
- [ ] Kitchen display screen
- [ ] Order status workflow
- [ ] Low stock alerts

### Phase 4: Reporting & Analytics (Week 7-8)
- [ ] Sales reports
- [ ] Dashboard with charts
- [ ] Staff performance reports
- [ ] Inventory reports
- [ ] Export functionality (PDF, Excel)

### Phase 5: Multi-branch & Advanced (Week 9-10)
- [ ] Branch management
- [ ] Shift management
- [ ] Role-based permissions
- [ ] System settings
- [ ] Audit logs

### Phase 6: Testing & Deployment (Week 11-12)
- [ ] Unit testing
- [ ] Integration testing
- [ ] Performance optimization
- [ ] Security audit
- [ ] User acceptance testing (UAT)
- [ ] Deployment setup (Docker)
- [ ] Documentation

---

## 10. Success Metrics

### Business Metrics
- ลดเวลาการรับออเดอร์ลง 30%
- ลดข้อผิดพลาดในการออเดอร์ 90%
- เพิ่มความแม่นยำของสต็อก 95%+
- Customer satisfaction score ≥ 4.5/5

### Technical Metrics
- System uptime 99.5%+
- API response time < 500ms
- Zero critical bugs in production
- Code coverage ≥ 70%

---

## 11. Risks & Mitigation

### Technical Risks
| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Database performance issues | High | Medium | Proper indexing, query optimization |
| Receipt printer compatibility | Medium | Medium | Support multiple printer protocols |
| Concurrent order conflicts | High | Low | Implement optimistic locking |
| Session management issues | Medium | Low | Implement Redis for session store |

### Business Risks
| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| User adoption resistance | High | Medium | User training, intuitive UI |
| Data migration complexity | Medium | Medium | Thorough testing, rollback plan |
| Internet connectivity loss | High | Low | Implement offline mode (future) |

---

## 12. Future Enhancements (Phase 2)

- **Mobile App:** iOS/Android app สำหรับลูกค้า (order ahead)
- **Customer Loyalty Program:** ระบบสะสมแต้ม
- **Advanced Analytics:** ML-based sales forecasting
- **Integration:** เชื่อมต่อกับ accounting software
- **Queue Management:** ระบบคิวอัจฉริยะ
- **Online Ordering:** รับออเดอร์ออนไลน์
- **Offline Mode:** ทำงานได้แม้ไม่มีอินเทอร์เน็ต
- **Multi-language:** รองรับหลายภาษา

---

## 13. Appendix

### 13.1 Glossary
- **POS:** Point of Sale - ระบบจุดขาย
- **SKU:** Stock Keeping Unit - รหัสสินค้า
- **JWT:** JSON Web Token - token สำหรับ authentication
- **RBAC:** Role-Based Access Control - การควบคุมสิทธิ์ตาม role
- **ORM:** Object-Relational Mapping - library สำหรับจัดการ database

### 13.2 References
- React Documentation: https://react.dev
- Go Gin Framework: https://gin-gonic.com
- PostgreSQL Documentation: https://www.postgresql.org/docs
- TailwindCSS: https://tailwindcss.com

### 13.3 Contact Information
- **Product Owner:** [Your Name]
- **Tech Lead:** [Your Name]
- **Project Start Date:** February 14, 2026
- **Target Launch Date:** May 1, 2026

---

**Document Control**
- **Last Updated:** February 14, 2026
- **Version:** 1.0
- **Status:** Draft → Review → Approved → In Development
- **Next Review:** March 1, 2026