USE student_feedback_system;

-- Insert sample students with explicit IDs
INSERT INTO students (student_id, name, email, password, department) VALUES
(1, 'John Doe', 'john@example.com', 'password123', 'Computer Science'),
(2, 'Jane Smith', 'jane@example.com', 'password123', 'Mathematics'),
(3, 'Mike Johnson', 'mike@example.com', 'password123', 'Physics'),
(4, 'Sarah Williams', 'sarah@example.com', 'password123', 'Computer Science'),
(5, 'David Brown', 'david@example.com', 'password123', 'Mathematics');

-- Insert sample instructors with explicit IDs
INSERT INTO instructors (instructor_id, name, email, password, department) VALUES
(1, 'Prof. Anderson', 'anderson@example.com', 'password123', 'Computer Science'),
(2, 'Dr. Wilson', 'wilson@example.com', 'password123', 'Mathematics'),
(3, 'Prof. Garcia', 'garcia@example.com', 'password123', 'Physics'),
(4, 'Dr. Lee', 'lee@example.com', 'password123', 'Computer Science'),
(5, 'Prof. Taylor', 'taylor@example.com', 'password123', 'Mathematics');

-- Insert sample admin with explicit ID
INSERT INTO admins (admin_id, name, email, password) VALUES
(1, 'Admin User', 'admin@example.com', 'admin123');

-- Insert sample courses with explicit IDs
INSERT INTO courses (course_id, course_code, course_name, department, credits) VALUES
(1, 'CS101', 'Introduction to Programming', 'Computer Science', 3),
(2, 'CS201', 'Data Structures', 'Computer Science', 3),
(3, 'MATH101', 'Calculus I', 'Mathematics', 4),
(4, 'MATH201', 'Linear Algebra', 'Mathematics', 3),
(5, 'PHYS101', 'General Physics', 'Physics', 4),
(6, 'CS301', 'Database Systems', 'Computer Science', 3),
(7, 'MATH301', 'Differential Equations', 'Mathematics', 3);

-- Insert instructor-course assignments
INSERT INTO instructor_courses (instructor_id, course_id, semester, year) VALUES
(1, 1, 'Fall', 2023),
(1, 2, 'Spring', 2024),
(2, 3, 'Fall', 2023),
(2, 4, 'Spring', 2024),
(3, 5, 'Fall', 2023),
(4, 6, 'Spring', 2024),
(5, 7, 'Fall', 2023);

-- Insert student-course enrollments
INSERT INTO student_courses (student_id, course_id, semester, year) VALUES
(1, 1, 'Fall', 2023),
(1, 3, 'Fall', 2023),
(2, 2, 'Spring', 2024),
(2, 4, 'Spring', 2024),
(3, 5, 'Fall', 2023),
(4, 6, 'Spring', 2024),
(5, 7, 'Fall', 2023);

-- Insert sample feedback with explicit IDs
INSERT INTO feedback (feedback_id, student_id, course_id, instructor_id, rating, comment) VALUES
(1, 1, 1, 1, 5, 'Great course!'),
(2, 2, 2, 1, 4, 'Good content, but fast-paced'),
(3, 3, 5, 3, 5, 'Excellent lectures'),
(4, 4, 6, 4, 4, 'Very informative'),
(5, 5, 7, 5, 3, 'Challenging but rewarding'); 