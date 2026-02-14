DELIMITER //

-- Procedure to process feedback with cursor
CREATE PROCEDURE process_feedback_cursor(IN student_id INT)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE feedback_id INT;
    DECLARE course_name VARCHAR(100);
    DECLARE instructor_name VARCHAR(100);
    DECLARE rating INT;
    DECLARE comment_text TEXT;
    DECLARE created_date DATETIME;
    
    -- Declare cursor for feedback
    DECLARE feedback_cursor CURSOR FOR 
        SELECT f.feedback_id, c.course_name, i.name, f.rating, f.comment, f.created_at
        FROM feedback f
        JOIN courses c ON f.course_id = c.course_id
        JOIN instructors i ON f.instructor_id = i.instructor_id
        WHERE f.student_id = student_id;
    
    -- Declare continue handler
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Create temporary table to store results
    CREATE TEMPORARY TABLE IF NOT EXISTS feedback_results (
        feedback_id INT,
        course_name VARCHAR(100),
        instructor_name VARCHAR(100),
        rating INT,
        comment TEXT,
        created_at DATETIME
    );
    
    -- Open cursor
    OPEN feedback_cursor;
    
    -- Start processing
    feedback_loop: LOOP
        FETCH feedback_cursor INTO feedback_id, course_name, instructor_name, rating, comment_text, created_date;
        
        IF done THEN
            LEAVE feedback_loop;
        END IF;
        
        -- Insert into temporary table
        INSERT INTO feedback_results 
        VALUES (feedback_id, course_name, instructor_name, rating, comment_text, created_date);
        
    END LOOP;
    
    -- Close cursor
    CLOSE feedback_cursor;
    
    -- Return results
    SELECT * FROM feedback_results;
    
    -- Drop temporary table
    DROP TEMPORARY TABLE IF EXISTS feedback_results;
END //

-- Procedure to process comments with cursor
CREATE PROCEDURE process_comments_cursor(IN feedback_id INT)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE comment_id INT;
    DECLARE commenter_name VARCHAR(100);
    DECLARE commenter_role VARCHAR(20);
    DECLARE comment_text TEXT;
    DECLARE created_date DATETIME;
    
    -- Declare cursor for comments
    DECLARE comments_cursor CURSOR FOR 
        SELECT c.comment_id, 
               COALESCE(s.name, i.name) as commenter_name,
               CASE 
                   WHEN c.student_id IS NOT NULL THEN 'student'
                   WHEN c.instructor_id IS NOT NULL THEN 'instructor'
               END as commenter_role,
               c.comment,
               c.created_at
        FROM comments c
        LEFT JOIN students s ON c.student_id = s.student_id
        LEFT JOIN instructors i ON c.instructor_id = i.instructor_id
        WHERE c.feedback_id = feedback_id;
    
    -- Declare continue handler
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Create temporary table to store results
    CREATE TEMPORARY TABLE IF NOT EXISTS comment_results (
        comment_id INT,
        commenter_name VARCHAR(100),
        commenter_role VARCHAR(20),
        comment TEXT,
        created_at DATETIME
    );
    
    -- Open cursor
    OPEN comments_cursor;
    
    -- Start processing
    comments_loop: LOOP
        FETCH comments_cursor INTO comment_id, commenter_name, commenter_role, comment_text, created_date;
        
        IF done THEN
            LEAVE comments_loop;
        END IF;
        
        -- Insert into temporary table
        INSERT INTO comment_results 
        VALUES (comment_id, commenter_name, commenter_role, comment_text, created_date);
        
    END LOOP;
    
    -- Close cursor
    CLOSE comments_cursor;
    
    -- Return results
    SELECT * FROM comment_results;
    
    -- Drop temporary table
    DROP TEMPORARY TABLE IF EXISTS comment_results;
END //

DELIMITER ; 