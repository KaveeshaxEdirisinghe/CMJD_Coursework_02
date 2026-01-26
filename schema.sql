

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

INSERT INTO customer 
(customer_id, name, nic_passport, contact, email, address, membership) VALUES
(1, 'Kamal Perera', '901234567V', '0771234567', 'kamal@gmail.com', 'Colombo', 1),
(2, 'Nimal Silva', '911234568V', '0771234568', 'nimal@gmail.com', 'Gampaha', 1),
(3, 'Sunil Fernando', '921234569V', '0771234569', 'sunil@gmail.com', 'Kalutara', 2),
(4, 'Amal Jayasinghe', '931234570V', '0771234570', 'amal@gmail.com', 'Kandy', 2),
(5, 'Saman Kumara', '941234571V', '0771234571', 'saman@gmail.com', 'Galle', 1),
(6, 'Chathura Perera', '951234572V', '0771234572', 'chathura@gmail.com', 'Matara', 1),
(7, 'Isuru Bandara', '961234573V', '0771234573', 'isuru@gmail.com', 'Kurunegala', 2),
(8, 'Kasun Wijesinghe', '971234574V', '0771234574', 'kasun@gmail.com', 'Negombo', 1),
(9, 'Dinesh Rathnayake', '981234575V', '0771234575', 'dinesh@gmail.com', 'Anuradhapura', 2),
(10,'Tharindu Gunasekara','991234576V','0771234576','tharindu@gmail.com','Hambantota',1);



INSERT INTO equipment (equipment_id, name, category_id, branch_id, daily_rate, status) VALUES
(1, 'DSLR Camera', 1, 1, 3500, 'AVAILABLE'),
(2, 'Mirrorless Camera', 1, 1, 4000, 'AVAILABLE'),
(3, 'Tripod Stand', 2, 1, 800, 'AVAILABLE'),
(4, 'Lighting Kit', 2, 1, 1200, 'AVAILABLE'),
(5, 'GoPro Camera', 1, 2, 3000, 'AVAILABLE'),
(6, 'Action Camera', 1, 2, 2800, 'AVAILABLE'),
(7, 'Wireless Microphone', 3, 2, 1500, 'AVAILABLE'),
(8, 'Boom Microphone', 3, 2, 1800, 'AVAILABLE'),
(9, 'Speaker System', 4, 2, 2500, 'AVAILABLE'),
(10,'PA System', 4, 2, 3000, 'AVAILABLE'),
(11,'Drone Camera', 1, 3, 5000, 'AVAILABLE'),
(12,'4K Video Camera', 1, 3, 4500, 'AVAILABLE'),
(13,'Camera Stabilizer', 2, 3, 2000, 'AVAILABLE'),
(14,'LED Panel Light', 2, 3, 1500, 'AVAILABLE'),
(15,'Handheld Microphone', 3, 3, 1000, 'AVAILABLE'),
(16,'Studio Microphone', 3, 3, 2200, 'AVAILABLE'),
(17,'Portable Speaker', 4, 1, 1800, 'AVAILABLE'),
(18,'Subwoofer Speaker', 4, 1, 3200, 'AVAILABLE'),
(19,'Power Generator', 5, 1, 6000, 'AVAILABLE'),
(20,'Extension Cable', 5, 2, 500, 'AVAILABLE');

INSERT INTO system_user(username,password_hash,role,branch_id) VALUES
('admin','1234','ADMIN',NULL),
('pan_mgr','1234','BRANCH_MANAGER',1),
('gal_staff','1234','STAFF',2);
