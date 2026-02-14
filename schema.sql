-- Drop existing database if it exists
DROP DATABASE IF EXISTS student_feedback_system;

-- Create new database
CREATE DATABASE student_feedback_system;
USE student_feedback_system;

-- Create students table
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    department VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create instructors table
CREATE TABLE instructors (
    instructor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    department VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create admins table
CREATE TABLE admins (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create courses table
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    credits INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create instructor_courses table (many-to-many relationship)
CREATE TABLE instructor_courses (
    instructor_id INT,
    course_id INT,
    semester VARCHAR(20) NOT NULL,
    year INT NOT NULL,
    PRIMARY KEY (instructor_id, course_id, semester, year),
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Create student_courses table (many-to-many relationship)
CREATE TABLE student_courses (
    student_id INT,
    course_id INT,
    semester VARCHAR(20) NOT NULL,
    year INT NOT NULL,
    grade VARCHAR(2),
    PRIMARY KEY (student_id, course_id, semester, year),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Create feedback table
CREATE TABLE feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    instructor_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
);

-- Create comments table for feedback discussions
CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    feedback_id INT NOT NULL,
    student_id INT,
    instructor_id INT,
    comment TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (feedback_id) REFERENCES feedback(feedback_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
);

-- Create derived attributes view for course statistics
CREATE VIEW course_statistics AS
SELECT 
    c.course_id,
    c.course_code,
    c.course_name,
    COUNT(DISTINCT sc.student_id) as total_students,
    AVG(f.rating) as average_rating,
    COUNT(f.feedback_id) as total_feedbacks
FROM courses c
LEFT JOIN student_courses sc ON c.course_id = sc.course_id
LEFT JOIN feedback f ON c.course_id = f.course_id
GROUP BY c.course_id, c.course_code, c.course_name;

-- Create derived attributes view for instructor statistics
CREATE VIEW instructor_statistics AS
SELECT 
    i.instructor_id,
    i.name,
    i.department,
    COUNT(DISTINCT ic.course_id) as total_courses,
    AVG(f.rating) as average_rating,
    COUNT(f.feedback_id) as total_feedbacks
FROM instructors i
LEFT JOIN instructor_courses ic ON i.instructor_id = ic.instructor_id
LEFT JOIN feedback f ON i.instructor_id = f.instructor_id
GROUP BY i.instructor_id, i.name, i.department; 