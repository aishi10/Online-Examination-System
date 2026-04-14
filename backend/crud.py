from backend.db import close_connection, get_connection


def create_student(name, email, password_hash):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO USER (name, email, password_hash, role)
            VALUES (%s, %s, %s, 'student')
            """,
            (name, email, password_hash),
        )
        conn.commit()
        return cur.lastrowid
    finally:
        close_connection(conn)


def authenticate_student(email, password_hash):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """
            SELECT user_id, name, email, role
            FROM USER
            WHERE email = %s AND password_hash = %s AND role = 'student'
            """,
            (email, password_hash),
        )
        return cur.fetchone()
    finally:
        close_connection(conn)


def get_available_exams():
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """
            SELECT exam_id, title, exam_type, total_marks, duration_mins
            FROM EXAM
            WHERE is_published = TRUE
            ORDER BY exam_id
            """
        )
        return cur.fetchall()
    finally:
        close_connection(conn)


def get_exam_questions(exam_id):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """
            SELECT question_id, question_text, question_type, marks, order_no
            FROM QUESTION
            WHERE exam_id = %s
            ORDER BY order_no, question_id
            """,
            (exam_id,),
        )
        questions = cur.fetchall()

        if not questions:
            return []

        question_ids = [q['question_id'] for q in questions]
        placeholders = ','.join(['%s'] * len(question_ids))
        cur.execute(
            f"""
            SELECT option_id, question_id, option_text, is_correct
            FROM CHOICE
            WHERE question_id IN ({placeholders})
            ORDER BY option_id
            """,
            tuple(question_ids),
        )
        choices = cur.fetchall()

        choice_map = {}
        for choice in choices:
            choice_map.setdefault(choice['question_id'], []).append(choice)

        for question in questions:
            question['choices'] = choice_map.get(question['question_id'], [])

        return questions
    finally:
        close_connection(conn)


def start_attempt(student_id, exam_id):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO ATTEMPT (student_id, exam_id, status)
            VALUES (%s, %s, 'in_progress')
            """,
            (student_id, exam_id),
        )
        conn.commit()
        return cur.lastrowid
    finally:
        close_connection(conn)


def save_answer(attempt_id, question_id, selected_option=None, written_answer=None, marks_awarded=0, is_graded=False):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO STUDENT_ANSWER
                (attempt_id, question_id, selected_option, written_answer, marks_awarded, is_graded)
            VALUES (%s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE
                selected_option = VALUES(selected_option),
                written_answer = VALUES(written_answer),
                marks_awarded = VALUES(marks_awarded),
                is_graded = VALUES(is_graded)
            """,
            (attempt_id, question_id, selected_option, written_answer, marks_awarded, is_graded),
        )
        conn.commit()
    finally:
        close_connection(conn)


def submit_attempt(attempt_id, score):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            UPDATE ATTEMPT
            SET submitted_at = CURRENT_TIMESTAMP,
                score = %s,
                status = 'submitted'
            WHERE attempt_id = %s
            """,
            (score, attempt_id),
        )
        conn.commit()
    finally:
        close_connection(conn)


def save_result(attempt_id, student_id, exam_id, total_marks_obtained, total_marks, grade, is_pass):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO RESULT
                (attempt_id, student_id, exam_id, total_marks_obtained, total_marks, grade, is_pass)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE
                total_marks_obtained = VALUES(total_marks_obtained),
                total_marks = VALUES(total_marks),
                grade = VALUES(grade),
                is_pass = VALUES(is_pass)
            """,
            (attempt_id, student_id, exam_id, total_marks_obtained, total_marks, grade, is_pass),
        )
        conn.commit()
    finally:
        close_connection(conn)


def get_student_results(student_id):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """
            SELECT r.result_id, r.attempt_id, r.exam_id, r.total_marks_obtained,
                   r.total_marks, r.percentage, r.grade, r.is_pass, r.graded_at,
                   e.title AS exam_title
            FROM RESULT r
            JOIN EXAM e ON e.exam_id = r.exam_id
            WHERE r.student_id = %s
            ORDER BY r.graded_at DESC, r.result_id DESC
            """,
            (student_id,),
        )
        return cur.fetchall()
    finally:
        close_connection(conn)
