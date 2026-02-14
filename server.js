const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const path = require('path');
const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname)));

// Database connection
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'winchester2005',
    database: 'student_feedback_system'
});

db.connect((err) => {
    if (err) {
        console.error('Error connecting to MySQL:', err);
        return;
    }
    console.log('Connected to MySQL database');
});

// Serve index.html for root route
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

// Universal login endpoint
app.post('/api/login', (req, res) => {
    const { email, password } = req.body;
    
    // Try to find the user in each table
    const tables = ['students', 'instructors', 'admins'];
    let currentTable = 0;
    
    function tryNextTable() {
        if (currentTable >= tables.length) {
            return res.status(401).json({ message: 'Invalid credentials' });
        }
        
        const table = tables[currentTable];
        const role = table.slice(0, -1); // Remove 's' from table name to get role
        
        db.query(
            `SELECT * FROM ${table} WHERE email = ? AND password = ?`,
            [email, password],
            (err, results) => {
                if (err) {
                    console.error(`Error checking ${table}:`, err);
                    return res.status(500).json({ message: 'Error during login' });
                }
                
                if (results.length > 0) {
                    // User found, return their data
                    res.json({
                        ...results[0],
                        role: role
                    });
                } else {
                    // Try next table
                    currentTable++;
                    tryNextTable();
                }
            }
        );
    }
    
    tryNextTable();
});

// Get student courses
app.get('/api/student/:id/courses', (req, res) => {
    const studentId = req.params.id;
    db.query(
        `SELECT c.*, i.name as instructor_name 
         FROM student_courses sc 
         JOIN courses c ON sc.course_id = c.course_id 
         JOIN instructor_courses ic ON c.course_id = ic.course_id 
         JOIN instructors i ON ic.instructor_id = i.instructor_id 
         WHERE sc.student_id = ?`,
        [studentId],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error fetching courses' });
            }
            res.json(results);
        }
    );
});

// Get instructor courses
app.get('/api/instructor/:id/courses', (req, res) => {
    const instructorId = req.params.id;
    db.query(
        `SELECT c.*, COUNT(DISTINCT sc.student_id) as total_students 
         FROM instructor_courses ic 
         JOIN courses c ON ic.course_id = c.course_id 
         LEFT JOIN student_courses sc ON c.course_id = sc.course_id 
         WHERE ic.instructor_id = ? 
         GROUP BY c.course_id`,
        [instructorId],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error fetching courses' });
            }
            res.json(results);
        }
    );
});

// Admin routes
app.get('/api/admin/statistics', (req, res) => {
    console.log('Fetching statistics...');
    db.query(
        `SELECT 
            (SELECT COUNT(*) FROM students) as total_students,
            (SELECT COUNT(*) FROM instructors) as total_instructors,
            (SELECT COUNT(*) FROM courses) as total_courses,
            (SELECT COUNT(*) FROM feedback) as total_feedback,
            COALESCE((SELECT AVG(rating) FROM feedback), 0) as average_rating`,
        (err, results) => {
            if (err) {
                console.error('Error fetching statistics:', err);
                console.error('SQL Error:', err.sqlMessage);
                return res.status(500).json({ 
                    message: 'Error fetching statistics',
                    error: err.message 
                });
            }
            console.log('Statistics results:', results);
            res.json(results[0]);
        }
    );
});

app.get('/api/admin/departments/performance', (req, res) => {
    db.query(
        `SELECT 
            c.department,
            COUNT(DISTINCT c.course_id) as total_courses,
            COUNT(DISTINCT sc.student_id) as total_students,
            ROUND(COALESCE(AVG(f.rating), 0), 2) as average_rating,
            COUNT(DISTINCT f.feedback_id) as total_feedback
         FROM courses c
         LEFT JOIN student_courses sc ON c.course_id = sc.course_id
         LEFT JOIN feedback f ON c.course_id = f.course_id
         GROUP BY c.department
         ORDER BY c.department`,
        (err, results) => {
            if (err) {
                console.error('Error fetching department performance:', err);
                console.error('SQL Error:', err.sqlMessage);
                return res.status(500).json({ 
                    message: 'Error fetching department performance',
                    error: err.message 
                });
            }
            res.json(results);
        }
    );
});

// Submit feedback
app.post('/api/feedback', (req, res) => {
    const { student_id, course_id, rating, comment } = req.body;
    
    // First get the instructor_id for this course
    db.query(
        `SELECT instructor_id 
         FROM instructor_courses 
         WHERE course_id = ? 
         AND semester = (SELECT semester FROM student_courses WHERE student_id = ? AND course_id = ?)
         AND year = (SELECT year FROM student_courses WHERE student_id = ? AND course_id = ?)`,
        [course_id, student_id, course_id, student_id, course_id],
        (err, instructorResults) => {
            if (err || instructorResults.length === 0) {
                return res.status(400).json({ message: 'No instructor found for this course' });
            }

            const instructor_id = instructorResults[0].instructor_id;
            
            // First check if feedback already exists
            db.query(
                'SELECT * FROM feedback WHERE student_id = ? AND course_id = ? AND instructor_id = ?',
                [student_id, course_id, instructor_id],
                (err, existingFeedback) => {
                    if (err) {
                        console.error('Error checking existing feedback:', err);
                        return res.status(500).json({ message: 'Error checking feedback status' });
                    }

                    if (existingFeedback.length > 0) {
                        return res.status(400).json({ 
                            message: 'You have already submitted feedback for this course and instructor',
                            existingFeedback: existingFeedback[0]
                        });
                    }

                    // If no existing feedback, proceed with submission
                    db.query(
                        'INSERT INTO feedback (student_id, course_id, instructor_id, rating, comment) VALUES (?, ?, ?, ?, ?)',
                        [student_id, course_id, instructor_id, rating, comment],
                        (err, results) => {
                            if (err) {
                                console.error('Error submitting feedback:', err);
                                return res.status(500).json({ 
                                    message: 'Error submitting feedback',
                                    error: err.message 
                                });
                            }
                            res.status(201).json({ message: 'Feedback submitted successfully' });
                        }
                    );
                }
            );
        }
    );
});

// Get course feedback
app.get('/api/course/:id/feedback', (req, res) => {
    const courseId = req.params.id;
    db.query(
        'CALL get_course_feedback(?)',
        [courseId],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error fetching feedback' });
            }
            res.json(results[0]);
        }
    );
});

// Add comment to feedback
app.post('/api/feedback/:id/comments', (req, res) => {
    const feedbackId = req.params.id;
    const { student_id, instructor_id, comment } = req.body;
    
    // Validate that either student_id or instructor_id is provided, but not both
    if ((!student_id && !instructor_id) || (student_id && instructor_id)) {
        return res.status(400).json({ message: 'Either student_id or instructor_id must be provided, but not both' });
    }

    // Check for duplicate comments
    db.query(
        'SELECT * FROM comments WHERE feedback_id = ? AND instructor_id = ? AND comment = ?',
        [feedbackId, instructor_id, comment],
        (err, results) => {
            if (err) {
                console.error('Error checking for duplicate comments:', err);
                return res.status(500).json({ message: 'Error checking for duplicate comments' });
            }
            
            if (results.length > 0) {
                return res.status(400).json({ message: 'You have already submitted this comment' });
            }

            // If no duplicate, insert the new comment
            db.query(
                'INSERT INTO comments (feedback_id, student_id, instructor_id, comment) VALUES (?, ?, ?, ?)',
                [feedbackId, student_id, instructor_id, comment],
                (err, results) => {
                    if (err) {
                        console.error('Error adding comment:', err);
                        return res.status(500).json({ message: 'Error adding comment' });
                    }
                    res.status(201).json({ message: 'Comment added successfully' });
                }
            );
        }
    );
});

// Get instructor performance
app.get('/api/instructor/:id/performance', (req, res) => {
    const instructorId = req.params.id;
    db.query(
        'CALL get_instructor_performance(?)',
        [instructorId],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error fetching performance data' });
            }
            res.json(results[0]);
        }
    );
});

// Get student feedback history
app.get('/api/student/:id/feedback-history', (req, res) => {
    const studentId = req.params.id;
    db.query(
        'CALL get_student_feedback_history(?)',
        [studentId],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error fetching feedback history' });
            }
            res.json(results[0]);
        }
    );
});

// Get comments for a specific feedback
app.get('/api/feedback/:id/comments', (req, res) => {
    const feedbackId = req.params.id;
    db.query(
        `SELECT c.*, 
                CASE 
                    WHEN c.student_id IS NOT NULL THEN s.name 
                    WHEN c.instructor_id IS NOT NULL THEN i.name 
                END as commenter_name,
                CASE 
                    WHEN c.student_id IS NOT NULL THEN 'student'
                    WHEN c.instructor_id IS NOT NULL THEN 'instructor'
                END as commenter_role
         FROM comments c
         LEFT JOIN students s ON c.student_id = s.student_id
         LEFT JOIN instructors i ON c.instructor_id = i.instructor_id
         WHERE c.feedback_id = ?
         ORDER BY c.created_at ASC`,
        [feedbackId],
        (err, results) => {
            if (err) {
                console.error('Error fetching comments:', err);
                return res.status(500).json({ 
                    message: 'Error fetching comments',
                    error: err.message 
                });
            }
            res.json(results);
        }
    );
});

// Get student feedback using cursor
app.get('/api/student/:id/feedback-cursor', (req, res) => {
    const studentId = req.params.id;
    db.query(
        'CALL process_feedback_cursor(?)',
        [studentId],
        (err, results) => {
            if (err) {
                console.error('Error fetching feedback with cursor:', err);
                return res.status(500).json({ 
                    message: 'Error fetching feedback',
                    error: err.message 
                });
            }
            res.json(results[0]);
        }
    );
});

// Get comments using cursor
app.get('/api/feedback/:id/comments-cursor', (req, res) => {
    const feedbackId = req.params.id;
    db.query(
        'CALL process_comments_cursor(?)',
        [feedbackId],
        (err, results) => {
            if (err) {
                console.error('Error fetching comments with cursor:', err);
                return res.status(500).json({ 
                    message: 'Error fetching comments',
                    error: err.message 
                });
            }
            res.json(results[0]);
        }
    );
});

// Start server
app.listen(3002, () => {
    console.log('Server running on port 3002');
}); 