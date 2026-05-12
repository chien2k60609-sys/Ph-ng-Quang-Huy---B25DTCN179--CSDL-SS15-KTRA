CREATE DATABASE StudentManagement;
USE StudentManagement;

CREATE TABLE students (
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
	PRIMARY KEY (student_id,subject_id),
	student_id VARCHAR(5),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    subject_id VARCHAR(5),
    FOREIGN KEY (subject_id) REFERENCES subjects (subject_id),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10)
);

CREATE TABLE grade_log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    old_score DECIMAL(4,2) CHECK (old_score>0) NOT NULL,
    new_score DECIMAL(4,2) CHECK (new_score>0) NOT NULL,
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);


INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);

-- Phần A
-- Câu 1
DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    -- Nếu score < 0 => gán thành 0
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    END IF;

    -- Nếu score > 10 => gán thành 10
    IF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //

DELIMITER ;

-- Test
INSERT INTO grades(student_id, subject_id, score)
VALUES ('SV03', 'MH02', 15);

INSERT INTO grades(student_id, subject_id, score)
VALUES ('SV04', 'MH01', -5);

-- Câu 2
START TRANSACTION;

-- Thêm sinh viên mới
INSERT INTO students(student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');

-- Cập nhật nợ học phí
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;

-- Câu 3
DELIMITER //

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    -- Chỉ ghi log khi điểm thay đổi
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log(
            student_id,
            old_score,
            new_score,
            change_date
        )
        VALUES(
            NEW.student_id,
            OLD.score,
            NEW.score,
            NOW()
        );
    END IF;
END //

DELIMITER ;

-- Test
UPDATE grades
SET score = 9.0
WHERE student_id = 'SV01'
AND subject_id = 'MH01';

-- Câu 4
DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE current_debt DECIMAL(10,2);

    START TRANSACTION;

    -- Trừ học phí
    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    -- Lấy nợ hiện tại
    SELECT total_debt
    INTO current_debt
    FROM students
    WHERE student_id = 'SV01';

    -- Kiểm tra logic
    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;

END //

DELIMITER ;

-- Gọi procedure
CALL sp_pay_tuition();

    






















