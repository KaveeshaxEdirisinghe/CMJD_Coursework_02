

# 🗄️ schema.sql
CREATE DATABASE IF NOT EXISTS gear_rent_pro;
USE gear_rent_pro;

-- ---------- MASTER TABLES ----------
CREATE TABLE branch (
  branch_id INT PRIMARY KEY AUTO_INCREMENT,
  code VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  address VARCHAR(255),
  contact VARCHAR(30)
);

CREATE TABLE category (
  category_id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50) UNIQUE NOT NULL,
  description VARCHAR(255),
  base_price_factor DECIMAL(6,2) NOT NULL DEFAULT 1.00,
  weekend_multiplier DECIMAL(6,2) NOT NULL DEFAULT 1.00,
  late_fee_per_day DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE equipment (
  equipment_id VARCHAR(30) PRIMARY KEY,
  category_id INT NOT NULL,
  branch_id INT NOT NULL,
  brand VARCHAR(50),
  model VARCHAR(50),
  purchase_year INT,
  base_daily_price DECIMAL(12,2),
  security_deposit DECIMAL(12,2),
  status ENUM('AVAILABLE','RESERVED','RENTED','MAINTENANCE') DEFAULT 'AVAILABLE',
  FOREIGN KEY (category_id) REFERENCES category(category_id),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE membership_level (
  level ENUM('REGULAR','SILVER','GOLD') PRIMARY KEY,
  discount_percent DECIMAL(5,2)
);

CREATE TABLE customer (
  customer_id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100),
  nic_passport VARCHAR(30) UNIQUE,
  contact VARCHAR(30),
  email VARCHAR(100),
  address VARCHAR(255),
  membership ENUM('REGULAR','SILVER','GOLD'),
  FOREIGN KEY (membership) REFERENCES membership_level(level)
);

CREATE TABLE system_user (
  user_id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(50) UNIQUE,
  password_hash VARCHAR(255),
  role ENUM('ADMIN','BRANCH_MANAGER','STAFF'),
  branch_id INT,
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

-- ---------- TRANSACTIONS ----------
CREATE TABLE rental (
  rental_id INT PRIMARY KEY AUTO_INCREMENT,
  equipment_id VARCHAR(30),
  customer_id INT,
  branch_id INT,
  start_date DATE,
  end_date DATE,
  rental_amount DECIMAL(12,2),
  security_deposit DECIMAL(12,2),
  membership_discount DECIMAL(12,2),
  long_rental_discount DECIMAL(12,2),
  final_payable DECIMAL(12,2),
  payment_status ENUM('PAID','PARTIALLY_PAID','UNPAID'),
  rental_status ENUM('ACTIVE','RETURNED','OVERDUE','CANCELLED'),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id),
  FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

-- ---------- SAMPLE DATA ----------
INSERT INTO branch(code,name,address,contact) VALUES
('PAN','Panadura Branch','Panadura','038-0000000'),
('GAL','Galle Branch','Galle','091-0000000'),
('COL','Colombo Branch','Colombo','011-0000000');

INSERT INTO category(name,description,base_price_factor,weekend_multiplier,late_fee_per_day) VALUES
('Camera','DSLR/Mirrorless',1.00,1.10,2500),
('Lens','Prime/Zoom',0.80,1.05,1500),
('Drone','Aerial',1.50,1.20,5000),
('Lighting','Lights & Kits',0.70,1.05,1200),
('Audio','Mics & Recorders',0.60,1.05,1000);

INSERT INTO membership_level VALUES
('REGULAR',0.00),('SILVER',3.00),('GOLD',5.00);

INSERT INTO customer(name,nic_passport,contact,membership) VALUES
('Kasun Perera','990011223V','0771111111','REGULAR'),
('Nimal Silva','991122334V','0772222222','SILVER'),
('Sahan Jay','200012345678','0773333333','GOLD');

INSERT INTO equipment VALUES
('CAM-001',1,1,'Canon','R6',2022,18000,120000,'AVAILABLE'),
('CAM-002',1,2,'Sony','A7IV',2023,20000,150000,'AVAILABLE'),
('LEN-001',2,1,'Sigma','24-70',2021,12000,80000,'AVAILABLE'),
('LEN-002',2,2,'Canon','70-200',2020,15000,90000,'AVAILABLE');

INSERT INTO system_user(username,password_hash,role,branch_id) VALUES
('admin','1234','ADMIN',NULL),
('pan_mgr','1234','BRANCH_MANAGER',1),
('gal_staff','1234','STAFF',2);
