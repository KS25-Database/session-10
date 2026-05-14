USE telephone_directory_db;

SELECT * FROM contacts;

INSERT INTO contacts (id, name, phone_number, nickname, contact_count, city) 
VALUES
(51, 'Nguyen Thi Y', '0123456789', 'yyyy', 20, 'HCM'),
(55, 'Nguyen Thi W', '0987654321', 'wwww', 25, 'HN'),
(52, 'Nguyen Thi Z', '0147852369', 'zzzz', 21, 'HCM');

CREATE INDEX idx_city ON contacts(city, phone_number);

-- -> Index lookup on contacts using idx_city (city='HN')  
-- (cost=2.15 rows=14) (actual time=0.0732..0.176 rows=14 loops=1)

-- -> Filter: (contacts.city = 'HN')  
-- (cost=5.55 rows=5.3) (actual time=0.065..0.199 rows=14 loops=1)
-- -> Table scan on contacts  
-- (cost=5.55 rows=53) (actual time=0.0539..0.181 rows=53 loops=1)
 
-- -> Index lookup on contacts using idx_city (city='HCM')  
-- (cost=1.45 rows=7) (actual time=0.0384..0.138 rows=7 loops=1)

-- -> Filter: (contacts.city = 'HCM')  
-- (cost=5.55 rows=5.3) (actual time=0.258..0.353 rows=7 loops=1)
-- -> Table scan on contacts  
-- (cost=5.55 rows=53) (actual time=0.199..0.337 rows=53 loops=1)
 
 
EXPLAIN ANALYZE
SELECT * FROM contacts WHERE city = 'HCM'; 

SELECT * FROM contacts WHERE city = 'HCM'; 

DROP INDEX idx_city ON contacts;

-- Tạo View có name, phone_number, city
CREATE VIEW contact_view AS
SELECT name, phone_number, city FROM contacts;

-- Tạo View có name, nickname
CREATE VIEW nickname_view AS
SELECT name, nickname 
FROM contacts 
WHERE nickname IS NOT NULL WITH CHECK OPTION;

-- Tạo view có name, contact_count
CREATE VIEW contact_count_view AS
SELECT name, contact_count
FROM contacts;

DROP VIEW nickname_view;

SELECT * FROM contacts;

CREATE TABLE demo_nulls (
	id INT PRIMARY KEY AUTO_INCREMENT,
    price DECIMAL(10, 0)
);

INSERT INTO demo_nulls (price) VALUES
(100000),
(NULL),
(200000);

SELECT * FROM demo_nulls;

SELECT COUNT(price) count_price FROM demo_nulls;

SET SQL_SAFE_UPDATES = 0;

UPDATE contact_view
SET city = 'HCM'
WHERE name = 'Nguyen Van A';

UPDATE contacts
SET city = 'HN'
WHERE name = 'Nguyen Van A';

-- Hiển thị đầy đủ thông tin name, phone_number, nickname chỉ trong view
SELECT cv.name, phone_number, nickname FROM contact_view cv
JOIN nickname_view nv
ON cv.name = nv.name;

-- Lấy ra thông tin của người dùng, mà có số lượt gọi cao hơn mức trung bình
-- Chỉ lấy thông tin trong View
-- 1. Tìm lượt gọi trung bình
SELECT AVG(contact_count) avg_cc FROM contact_count_view;

-- 2. Lấy danh sách thông tin người dùng cao hơn mức trung bình (25.8113)
CREATE VIEW over_avg_view AS
SELECT cv.name, cv.phone_number, cv.city, ccv.contact_count, nnv.nickname FROM contact_view cv
JOIN contact_count_view ccv
ON cv.name = ccv.name
JOIN nickname_view nnv
ON nnv.name = ccv.name
WHERE ccv.contact_count > (SELECT AVG(contact_count) avg_cc FROM contact_count_view);

SELECT * FROM over_avg_view;
