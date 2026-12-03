-- MySQL Comprehensive Exercise. Run once in a fresh schema.
-- A registration points to a course assignment so it has an unambiguous term
-- and instructor. Capacity is per offering; letter grades use a 4-point scale.
CREATE DATABASE university_exercise CHARACTER SET utf8mb4;
USE university_exercise;

-- 1. Schema
CREATE TABLE students (
    student_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(254) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(30) NOT NULL,
    major VARCHAR(100) NOT NULL,
    enrollment_year YEAR NOT NULL,
    CONSTRAINT uq_student_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE courses (
    course_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(15) NOT NULL,
    credits TINYINT UNSIGNED NOT NULL CHECK (credits > 0),
    department VARCHAR(100) NOT NULL,
    UNIQUE KEY idx_course_code (course_code)
) ENGINE=InnoDB;

CREATE TABLE instructors (
    instructor_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    hire_date DATE NOT NULL,
    department VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE course_assignments (
    assignment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    instructor_id INT UNSIGNED NOT NULL,
    course_id INT UNSIGNED NOT NULL,
    semester ENUM('Spring','Summer','Fall') NOT NULL,
    `year` YEAR NOT NULL,
    capacity SMALLINT UNSIGNED NOT NULL CHECK (capacity > 0),
    UNIQUE KEY uq_course_assignment (assignment_id, course_id),
    UNIQUE KEY uq_offering (course_id, semester, `year`, instructor_id),
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
) ENGINE=InnoDB;

CREATE TABLE enrollments (
    enrollment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    course_id INT UNSIGNED NOT NULL,
    assignment_id INT UNSIGNED NOT NULL,
    grade ENUM('A','B','C','D','F','I') DEFAULT NULL,
    UNIQUE KEY uq_student_assignment (student_id, assignment_id),
    KEY idx_enrollment_course (course_id, student_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (assignment_id, course_id)
        REFERENCES course_assignments(assignment_id, course_id)
) ENGINE=InnoDB;

-- This exercise uses Jan-May = Spring, Jun-Aug = Summer, Sep-Dec = Fall.
SET @current_year = YEAR(CURRENT_DATE);
SET @semester = CASE
    WHEN MONTH(CURRENT_DATE) <= 5 THEN 'Spring'
    WHEN MONTH(CURRENT_DATE) <= 8 THEN 'Summer'
    ELSE 'Fall'
END;
SET @course_code = 'CS101';
SET @department = 'Computer Science';

-- 2. Demo data
INSERT INTO students (first_name,last_name,email,date_of_birth,gender,major,enrollment_year) VALUES
('Lina','Haddad','lina@example.test','2005-01-14','Female','Computer Science',2024),
('Omar','Nasser','omar@example.test','2004-03-11','Male','Computer Science',2023),
('Maya','Saleh','maya@example.test','2005-07-19','Female','Mathematics',2024),
('Yousef','Khalil','yousef@example.test','2004-08-07','Male','Engineering',2023),
('Sara','Amari','sara@example.test','2006-01-25','Female','Business',2024),
('Adam','Issa','adam@example.test','2005-10-02','Male','Computer Science',2024),
('Nour','Awad','nour@example.test','2004-11-09','Female','Mathematics',2023),
('Zaid','Suleiman','zaid@example.test','2005-04-12','Male','Engineering',2024),
('Dina','Mansour','dina@example.test','2005-12-04','Female','Business',2024),
('Karim','Saad','karim@example.test','2004-02-21','Male','Computer Science',2023);

INSERT INTO courses (course_name,course_code,credits,department) VALUES
('Introduction to Programming','CS101',3,'Computer Science'),
('Database Systems','CS202',3,'Computer Science'),
('Calculus I','MATH101',4,'Mathematics'),
('Business Fundamentals','BUS101',3,'Business'),
('Engineering Design','ENG201',3,'Engineering');

INSERT INTO instructors (first_name,last_name,email,hire_date,department) VALUES
('Hala','Ali','hala@example.test','2018-08-01','Computer Science'),
('Ahmad','Sami','ahmad@example.test','2020-09-01','Computer Science'),
('Salma','Maher','salma@example.test','2019-02-01','Mathematics'),
('Tariq','Faris','tariq@example.test','2021-09-01','Business'),
('Rana','Nabil','rana@example.test','2022-08-01','Engineering');

INSERT INTO course_assignments (instructor_id,course_id,semester,`year`,capacity) VALUES
(1,1,@semester,@current_year,12),(2,2,@semester,@current_year,12),
(3,3,@semester,@current_year,12),(4,4,@semester,@current_year,12),
(5,5,@semester,@current_year,2);

INSERT INTO enrollments (student_id,course_id,assignment_id,grade) VALUES
(1,1,1,'A'),(1,2,2,'A'),(1,3,3,'A'),(1,4,4,'A'),
(2,1,1,'A'),(2,2,2,'B'),(3,2,2,'B'),(3,3,3,'A'),
(4,3,3,'C'),(4,4,4,'B'),(5,2,2,NULL),(5,4,4,'A'),
(6,1,1,'B'),(6,2,2,'A'),(7,1,1,'I'),(7,3,3,'B'),
(8,3,3,'B'),(8,4,4,'C'),(9,2,2,'A'),(9,4,4,'B'),
(10,1,1,'C'),(10,2,2,'D');

-- I and NULL both represent incomplete results and are excluded from averages.
CREATE VIEW enrollment_results AS
SELECT e.*,
       CASE e.grade WHEN 'A' THEN 4 WHEN 'B' THEN 3 WHEN 'C' THEN 2
                    WHEN 'D' THEN 1 WHEN 'F' THEN 0 END AS grade_points
FROM enrollments e;

-- 3.1 All students
SELECT * FROM students ORDER BY student_id;
-- 3.2 Count courses
SELECT COUNT(*) AS total_courses FROM courses;
-- 3.3 Students in a specific course
SELECT DISTINCT s.student_id,s.first_name,s.last_name
FROM students s JOIN enrollments e ON e.student_id=s.student_id
JOIN courses c ON c.course_id=e.course_id
WHERE c.course_code=@course_code;
-- 3.4 Instructor emails by department
SELECT email FROM instructors WHERE department=@department;
-- 3.5 Course enrollment counts, including zero
SELECT c.course_code,c.course_name,COUNT(DISTINCT e.student_id) AS student_count
FROM courses c LEFT JOIN enrollments e ON e.course_id=c.course_id
GROUP BY c.course_id,c.course_code,c.course_name;
-- 3.6 Students with an A
SELECT DISTINCT s.student_id,s.first_name,s.last_name
FROM students s JOIN enrollments e ON e.student_id=s.student_id WHERE e.grade='A';
-- 3.7 Courses and instructors by term
SELECT c.course_code,c.course_name,CONCAT_WS(' ',i.first_name,i.last_name) AS instructor,
       a.semester,a.`year`
FROM course_assignments a JOIN courses c ON c.course_id=a.course_id
JOIN instructors i ON i.instructor_id=a.instructor_id
WHERE a.semester=@semester AND a.`year`=@current_year;
-- 3.8 Average grade for a course
SELECT ROUND(AVG(e.grade_points),2) AS average_grade_points
FROM enrollment_results e JOIN courses c ON c.course_id=e.course_id
WHERE c.course_code=@course_code;
-- 3.9 Students taking more than three distinct courses in the current term
SELECT s.student_id,s.first_name,s.last_name,COUNT(DISTINCT e.course_id) AS course_count
FROM students s JOIN enrollments e ON e.student_id=s.student_id
JOIN course_assignments a ON a.assignment_id=e.assignment_id
WHERE a.semester=@semester AND a.`year`=@current_year
GROUP BY s.student_id,s.first_name,s.last_name
HAVING COUNT(DISTINCT e.course_id)>3;
-- 3.10 Incomplete grades
SELECT s.student_id,CONCAT_WS(' ',s.first_name,s.last_name) AS student,c.course_code,
       COALESCE(e.grade,'Not recorded') AS grade
FROM enrollments e JOIN students s ON s.student_id=e.student_id
JOIN courses c ON c.course_id=e.course_id WHERE e.grade IS NULL OR e.grade='I';
-- 3.11 Highest average, including ties
WITH averages AS (
    SELECT student_id,AVG(grade_points) AS average_grade
    FROM enrollment_results GROUP BY student_id HAVING COUNT(grade_points)>0
)
SELECT s.student_id,s.first_name,s.last_name,ROUND(a.average_grade,2) AS average_grade
FROM averages a JOIN students s ON s.student_id=a.student_id
WHERE a.average_grade=(SELECT MAX(average_grade) FROM averages);
-- 3.12 Department teaching the most distinct courses this year, including ties
WITH totals AS (
    SELECT c.department,COUNT(DISTINCT c.course_id) AS courses_taught
    FROM courses c JOIN course_assignments a ON a.course_id=c.course_id
    WHERE a.`year`=@current_year GROUP BY c.department
)
SELECT department,courses_taught FROM totals
WHERE courses_taught=(SELECT MAX(courses_taught) FROM totals);
-- 3.13 Courses without enrollment
SELECT c.course_id,c.course_name,c.course_code FROM courses c
WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.course_id=c.course_id);

-- 4.1 Age function
DELIMITER $$
CREATE FUNCTION student_age(p_birth_date DATE) RETURNS INT
NOT DETERMINISTIC NO SQL
BEGIN
    RETURN TIMESTAMPDIFF(YEAR,p_birth_date,CURRENT_DATE);
END$$

-- 4.2 and 5.2. Enroll in an offering, with a transaction and a capacity check.
-- Call this procedure as a standalone operation. All enrollment writers should
-- use it so concurrent registrations share the same row lock.
CREATE PROCEDURE enroll_student(IN p_student_id INT UNSIGNED, IN p_assignment_id INT UNSIGNED)
BEGIN
    DECLARE v_course_id INT UNSIGNED DEFAULT NULL;
    DECLARE v_capacity INT UNSIGNED;
    DECLARE v_enrolled INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;

    SELECT course_id,capacity INTO v_course_id,v_capacity
    FROM course_assignments WHERE assignment_id=p_assignment_id FOR UPDATE;
    IF v_course_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Course assignment does not exist';
    END IF;

    IF EXISTS (SELECT 1 FROM enrollments WHERE student_id=p_student_id
               AND assignment_id=p_assignment_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student is already enrolled';
    END IF;

    SELECT COUNT(*) INTO v_enrolled FROM enrollments WHERE assignment_id=p_assignment_id;
    IF v_enrolled >= v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Course capacity has been reached';
    END IF;

    INSERT INTO enrollments (student_id,course_id,assignment_id)
    VALUES (p_student_id,v_course_id,p_assignment_id);
    COMMIT;
END$$
DELIMITER ;

SELECT student_id,first_name,student_age(date_of_birth) AS age FROM students;
-- Optional demo, after reviewing the initial reports:
-- CALL enroll_student(1,5);
-- CALL enroll_student(2,5);
-- CALL enroll_student(3,5); -- Expected failure: capacity two.

-- 4.3 Average grade by department
SELECT c.department,ROUND(AVG(e.grade_points),2) AS average_grade_points
FROM courses c LEFT JOIN enrollment_results e ON e.course_id=c.course_id
GROUP BY c.department ORDER BY c.department;

-- 5.1 Unique student email is enforced by uq_student_email in Step 1.
-- 6. Course search uses idx_course_code and enrollment lookup has
-- idx_enrollment_course(course_id, student_id). Inspect the chosen plan.
EXPLAIN
SELECT s.student_id,s.first_name,s.last_name
FROM courses c JOIN enrollments e ON e.course_id=c.course_id
JOIN students s ON s.student_id=e.student_id WHERE c.course_code='CS101';

-- 7.1 Inner join
SELECT s.student_id,CONCAT_WS(' ',s.first_name,s.last_name) AS student,c.course_name
FROM students s INNER JOIN enrollments e ON e.student_id=s.student_id
INNER JOIN courses c ON c.course_id=e.course_id;
-- 7.2 Left join, retaining instructors with no assignments
SELECT CONCAT_WS(' ',i.first_name,i.last_name) AS instructor,c.course_name
FROM instructors i LEFT JOIN course_assignments a ON a.instructor_id=i.instructor_id
LEFT JOIN courses c ON c.course_id=a.course_id;
-- 7.3 One list of students and instructors
SELECT 'Student' AS person_type,student_id AS person_id,first_name,last_name,email FROM students
UNION
SELECT 'Instructor',instructor_id,first_name,last_name,email FROM instructors
ORDER BY person_type,person_id;

-- 8. Transcript: one row per enrollment, with total enrolled credits per student.
-- Retaken offerings each contribute their credits. Unenrolled students show zero.
SELECT s.student_id,CONCAT_WS(' ',s.first_name,s.last_name) AS student,
       s.email,s.major,c.course_code,c.course_name,
       CONCAT_WS(' ',i.first_name,i.last_name) AS instructor,
       a.semester,a.`year`,e.grade,
       COALESCE(SUM(c.credits) OVER (PARTITION BY s.student_id),0) AS total_credits
FROM students s LEFT JOIN enrollments e ON e.student_id=s.student_id
LEFT JOIN courses c ON c.course_id=e.course_id
LEFT JOIN course_assignments a ON a.assignment_id=e.assignment_id
LEFT JOIN instructors i ON i.instructor_id=a.instructor_id
ORDER BY s.student_id,a.`year`,a.semester,c.course_code,e.enrollment_id;
