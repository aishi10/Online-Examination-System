from backend.crud import (
    get_exam_questions,
    save_answer,
    save_result,
    start_attempt,
    submit_attempt,
)


def calculate_grade(score, total_marks):
    if total_marks <= 0:
        return 'F', False

    percentage = (score * 100) / total_marks
    if percentage >= 80:
        return 'A', True
    if percentage >= 60:
        return 'B', True
    if percentage >= 40:
        return 'C', True
    return 'F', False



def conduct_exam(student_id, exam_id):
    attempt_id = start_attempt(student_id, exam_id)
    questions = get_exam_questions(exam_id)

    if not questions:
        print('No questions found for this exam.')
        return 0

    score = 0
    total_marks = 0

    for q in questions:
        print(f"\n{q['order_no']}. {q['question_text']}")
        total_marks += q['marks']

        if q['question_type'] != 'mcq' or not q['choices']:
            answer_text = input('Enter your answer: ')
            save_answer(
                attempt_id,
                q['question_id'],
                selected_option=None,
                written_answer=answer_text,
                marks_awarded=0,
                is_graded=False,
            )
            continue

        for index, choice in enumerate(q['choices'], start=1):
            print(f"{index}. {choice['option_text']}")

        while True:
            try:
                ans = int(input('Enter option number: '))
                if 1 <= ans <= len(q['choices']):
                    break
                print(f'Please enter a number between 1 and {len(q["choices"])}.')
            except ValueError:
                print('Please enter a valid number.')

        selected_choice = q['choices'][ans - 1]
        marks_awarded = q['marks'] if selected_choice['is_correct'] else 0
        score += marks_awarded

        save_answer(
            attempt_id,
            q['question_id'],
            selected_option=selected_choice['option_id'],
            written_answer=None,
            marks_awarded=marks_awarded,
            is_graded=True,
        )

    submit_attempt(attempt_id, score)
    grade, is_pass = calculate_grade(score, total_marks)
    save_result(attempt_id, student_id, exam_id, score, total_marks, grade, is_pass)

    print(f'Exam submitted. Score: {score}/{total_marks}')
    return score


if __name__ == '__main__':
    print('Import conduct_exam(student_id, exam_id) from this module in your app.')
