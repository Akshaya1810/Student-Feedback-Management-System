USE student_feedback_system;

-- Drop everything first
DROP FUNCTION IF EXISTS calculate_course_rating;
DROP FUNCTION IF EXISTS can_submit_feedback;
DROP PROCEDURE IF EXISTS submit_feedback;
DROP PROCEDURE IF EXISTS get_course_feedback;
DROP PROCEDURE IF EXISTS get_instructor_performance;
DROP PROCEDURE IF EXISTS get_student_feedback_history;
DROP TRIGGER IF EXISTS prevent_duplicate_feedback;
DROP TRIGGER IF EXISTS update_course_stats;

DELIMITER $$

-- Basic procedures first (no dependencies)
CREATE PROCEDURE get_course_feedback(IN p_course_id INT)
BEGIN
    SELECT f.feedback_id, f.rating, f.comment, f.created_at, s.name as student_name, i.name as instructor_name
    FROM feedback f
    JOIN students s ON f.student_id = s.student_id
    JOIN instructors i ON f.instructor_id = i.instructor_id
    WHERE f.course_id = p_course_id
    ORDER BY f.created_at DESC;
END$$

CREATE PROCEDURE get_instructor_performance(IN p_instructor_id INT)
BEGIN
    SELECT c.course_name, COUNT(DISTINCT f.feedback_id) as total_feedback,
    ROUND(AVG(f.rating), 2) as average_rating, COUNT(DISTINCT sc.student_id) as total_students
    FROM instructor_courses ic
    JOIN courses c ON ic.course_id = c.course_id
    LEFT JOIN feedback f ON c.course_id = f.course_id AND f.instructor_id = p_instructor_id
    LEFT JOIN student_courses sc ON c.course_id = sc.course_id
    WHERE ic.instructor_id = p_instructor_id
    GROUP BY c.course_id;
END$$

CREATE PROCEDURE get_student_feedback_history(IN p_student_id INT)
BEGIN
    SELECT f.feedback_id, c.course_name, i.name as instructor_name, f.rating, f.comment, f.created_at
    FROM feedback f
    JOIN courses c ON f.course_id = c.course_id
    JOIN instructors i ON f.instructor_id = i.instructor_id
    WHERE f.student_id = p_student_id
    ORDER BY f.created_at DESC;
END$$

-- Functions
CREATE FUNCTION calculate_course_rating(course_id_param INT) 
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    SELECT AVG(rating) INTO avg_rating
    FROM feedback
    WHERE course_id = course_id_param;
    RETURN IFNULL(avg_rating, 0);
END$$

CREATE FUNCTION can_submit_feedback(student_id_param INT, course_id_param INT) 
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE is_enrolled BOOLEAN;
    SELECT COUNT(*) > 0 INTO is_enrolled
    FROM student_courses
    WHERE student_id = student_id_param 
    AND course_id = course_id_param;
    RETURN is_enrolled;
END$$

-- Procedure that depends on functions
CREATE PROCEDURE submit_feedback(IN p_student_id INT, IN p_course_id INT, IN p_instructor_id INT, IN p_rating INT, IN p_comment TEXT)
BEGIN
    INSERT INTO feedback (student_id, course_id, instructor_id, rating, comment)
    VALUES (p_student_id, p_course_id, p_instructor_id, p_rating, p_comment);
END$$

-- Triggers last
CREATE TRIGGER prevent_duplicate_feedback
BEFORE INSERT ON feedback
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM feedback 
        WHERE student_id = NEW.student_id 
        AND course_id = NEW.course_id
        AND instructor_id = NEW.instructor_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Feedback already submitted for this course and instructor';
    END IF;
END$$

CREATE TRIGGER update_course_stats
AFTER INSERT ON feedback
FOR EACH ROW
BEGIN
    -- This trigger is for logging purposes
    -- The course_statistics view will automatically reflect changes
END$$

DELIMITER ; 