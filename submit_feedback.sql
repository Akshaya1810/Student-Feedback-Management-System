USE student_feedback_system;

DROP PROCEDURE IF EXISTS submit_feedback;

DELIMITER //

CREATE PROCEDURE submit_feedback(
    IN p_student_id INT,
    IN p_course_id INT,
    IN p_instructor_id INT,
    IN p_rating INT,
    IN p_comment TEXT
)
BEGIN
    INSERT INTO feedback (student_id, course_id, instructor_id, rating, comment)
    VALUES (p_student_id, p_course_id, p_instructor_id, p_rating, p_comment);
END //

DELIMITER ; 
