-- ============================================
-- POS SYSTEM DATABASE SCHEMA (Production Ready)
-- MySQL 8+
-- ============================================

CREATE DATABASE pos_system;
USE pos_system;

-- ============================================
-- 1. Categories
-- ============================================

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

-- ============================================
-- 2. Products
-- ============================================

CREATE TABLE products (
    product_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    sku VARCHAR(50) UNIQUE,
    barcode VARCHAR(100) UNIQUE,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,

    category_id INT,
    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE SET NULL
);

CREATE INDEX idx_products_barcode ON products(barcode);

-- ============================================
-- 3. Customers
-- ============================================

CREATE TABLE customers (
    customer_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(20)
);

-- ============================================
-- 4. Roles
-- ============================================

CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- ============================================
-- 5. Users (Cashiers / Admins)
-- ============================================

CREATE TABLE users (
    user_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,

    role_id INT NOT NULL,
    FOREIGN KEY (role_id)
        REFERENCES roles(role_id)
        ON DELETE RESTRICT
);

-- ============================================
-- 6. Sales Transactions
-- ============================================

CREATE TABLE sales (
    sale_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    user_id BIGINT NOT NULL,
    customer_id BIGINT NULL,

    sale_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    payment_status ENUM('paid','pending','refunded')
        NOT NULL DEFAULT 'pending',

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE SET NULL
);

CREATE INDEX idx_sales_date ON sales(sale_date);

-- ============================================
-- 7. Sale Items (Products in Bill)
-- ============================================

CREATE TABLE sale_items (
    sale_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    sale_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,

    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    FOREIGN KEY (sale_id)
        REFERENCES sales(sale_id)
        ON DELETE CASCADE,

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
);

CREATE INDEX idx_sale_items_sale_id ON sale_items(sale_id);

-- ============================================
-- 8. Payments (Split Payment Supported)
-- ============================================

CREATE TABLE payments (
    payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    sale_id BIGINT NOT NULL,

    payment_method ENUM('cash','qr','card','wallet')
        NOT NULL,

    amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sale_id)
        REFERENCES sales(sale_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_payments_sale_id ON payments(sale_id);

-- ============================================
-- 9. Stock Movements (Inventory Audit)
-- ============================================

CREATE TABLE stock_movements (
    movement_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    product_id BIGINT NOT NULL,

    quantity INT NOT NULL,

    movement_type ENUM('sale','purchase','adjustment','transfer')
        NOT NULL,

    date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
);

CREATE INDEX idx_stock_product ON stock_movements(product_id);

-- ============================================
-- 10. Suppliers
-- ============================================

CREATE TABLE suppliers (
    supplier_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    name VARCHAR(200) NOT NULL,
    contact VARCHAR(100),
    address TEXT
);

-- ============================================
-- 11. Purchase Orders
-- ============================================

CREATE TABLE purchase_orders (
    po_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    supplier_id BIGINT NOT NULL,

    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    total_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    status ENUM('draft','received','cancelled')
        NOT NULL DEFAULT 'draft',

    FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON DELETE RESTRICT
);

-- ============================================
-- 12. Audit Logs (Security Tracking)
-- ============================================

CREATE TABLE audit_logs (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    user_id BIGINT NOT NULL,

    action VARCHAR(100) NOT NULL,
    description TEXT,

    timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_audit_user ON audit_logs(user_id);

-- ============================================
-- ✅ END OF POS DATABASE SCHEMA
-- ============================================
