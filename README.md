# Student Feedback Management System

A comprehensive system for managing student feedback on courses and instructors.

## Features

- Student and instructor authentication
- Course management
- Feedback submission and management
- Instructor performance tracking
- Real-time statistics and analytics
- Comment system for feedback discussions

## Database Features

- Stored procedures for feedback submission and retrieval
- Functions for calculating ratings and validating submissions
- Triggers for maintaining data integrity
- Cursors for efficient data processing
- Derived attributes for performance metrics
- Aggregate functions for statistics

## Setup

1. Install MySQL and create a database:
```sql
mysql -u root -p
CREATE DATABASE student_feedback_system;
```

2. Set up the database schema:
```sql
mysql -u root -p student_feedback_system < schema.sql
```

3. Create stored procedures and functions:
```sql
mysql -u root -p student_feedback_system < procedures.sql
```

4. Install Node.js dependencies:
```bash
npm install
```

5. Start the server:
```bash
npm start
```

## Usage

1. Access the application at `http://localhost:3002`
2. Login as a student or instructor
3. Students can:
   - View their enrolled courses
   - Submit feedback for courses
   - View their feedback history
4. Instructors can:
   - View their assigned courses
   - See student feedback
   - Respond to feedback
   - View performance metrics

## API Endpoints

### Student Endpoints
- `POST /api/student/login` - Student login
- `GET /api/student/:id/courses` - Get student's courses
- `GET /api/student/:id/feedback-history` - Get student's feedback history

### Instructor Endpoints
- `POST /api/instructor/login` - Instructor login
- `GET /api/instructor/:id/courses` - Get instructor's courses
- `GET /api/instructor/:id/performance` - Get instructor's performance metrics

### Feedback Endpoints
- `POST /api/feedback` - Submit feedback
- `GET /api/course/:id/feedback` - Get course feedback
- `POST /api/feedback/:id/comments` - Add comment to feedback

## Database Schema

The system includes the following tables:
- `students` - Student information
- `instructors` - Instructor information
- `courses` - Course information
- `instructor_courses` - Many-to-many relationship between instructors and courses
- `student_courses` - Many-to-many relationship between students and courses
- `feedback` - Student feedback
- `comments` - Comments on feedback

## Security

- Password protection for all user accounts
- Input validation and sanitization
- Protection against SQL injection
- Secure session management

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a new Pull Request 