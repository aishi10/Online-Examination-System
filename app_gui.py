import tkinter as tk
from tkinter import messagebox, ttk

from auth import login_student, register_student
from backend.crud import (
    get_available_exams,
    get_exam_questions,
    save_answer,
    save_result,
    start_attempt,
    submit_attempt,
)


class App:
    def __init__(self, root):
        self.root = root
        self.root.title('DBMS Project New')
        self.root.geometry('900x650')
        self.root.configure(bg='#f3f4f6')

        self.student = None
        self.exams = []
        self.exam_map = {}
        self.questions = []
        self.current_index = 0
        self.current_attempt_id = None
        self.current_exam = None
        self.current_score = 0
        self.current_total = 0

        self.login_screen()

    def clear(self):
        for widget in self.root.winfo_children():
            widget.destroy()

    def login_screen(self):
        self.clear()

        frame = tk.Frame(self.root, bg='#f3f4f6', padx=24, pady=24)
        frame.pack(expand=True)

        tk.Label(frame, text='DBMS Project New', font=('Arial', 22, 'bold'), bg='#f3f4f6').pack(pady=(0, 20))
        tk.Label(frame, text='Email', bg='#f3f4f6').pack(anchor='w')
        self.email_entry = tk.Entry(frame, width=35)
        self.email_entry.pack(pady=(0, 12))

        tk.Label(frame, text='Password', bg='#f3f4f6').pack(anchor='w')
        self.password_entry = tk.Entry(frame, width=35, show='*')
        self.password_entry.pack(pady=(0, 20))

        tk.Button(frame, text='Login', width=20, command=self.handle_login).pack(pady=(0, 8))
        tk.Button(frame, text='Register', width=20, command=self.register_screen).pack()

    def register_screen(self):
        self.clear()

        frame = tk.Frame(self.root, bg='#f3f4f6', padx=24, pady=24)
        frame.pack(expand=True)

        tk.Label(frame, text='Create Student Account', font=('Arial', 20, 'bold'), bg='#f3f4f6').pack(pady=(0, 20))

        tk.Label(frame, text='Name', bg='#f3f4f6').pack(anchor='w')
        self.name_entry = tk.Entry(frame, width=35)
        self.name_entry.pack(pady=(0, 12))

        tk.Label(frame, text='Email', bg='#f3f4f6').pack(anchor='w')
        self.email_entry = tk.Entry(frame, width=35)
        self.email_entry.pack(pady=(0, 12))

        tk.Label(frame, text='Password', bg='#f3f4f6').pack(anchor='w')
        self.password_entry = tk.Entry(frame, width=35, show='*')
        self.password_entry.pack(pady=(0, 20))

        tk.Button(frame, text='Submit', width=20, command=self.handle_register).pack(pady=(0, 8))
        tk.Button(frame, text='Back to Login', width=20, command=self.login_screen).pack()

    def handle_register(self):
        name = self.name_entry.get().strip()
        email = self.email_entry.get().strip()
        password = self.password_entry.get().strip()

        if not name or not email or not password:
            messagebox.showwarning('Missing Data', 'Please fill in all fields.')
            return

        try:
            register_student(name, email, password)
        except ValueError as exc:
            messagebox.showerror('Register Failed', str(exc))
            return

        messagebox.showinfo('Success', 'Registered successfully.')
        self.login_screen()

    def handle_login(self):
        email = self.email_entry.get().strip()
        password = self.password_entry.get().strip()

        user = login_student(email, password)
        if not user:
            messagebox.showerror('Login Failed', 'Invalid email or password.')
            return

        self.student = user
        self.dashboard_screen()

    def dashboard_screen(self):
        self.clear()
        self.exams = get_available_exams()
        self.exam_map = {f"{ex['exam_id']} - {ex['title']}": ex for ex in self.exams}

        frame = tk.Frame(self.root, bg='#f3f4f6', padx=24, pady=24)
        frame.pack(fill='both', expand=True)

        tk.Label(frame, text=f"Welcome, {self.student['name']}", font=('Arial', 20, 'bold'), bg='#f3f4f6').pack(anchor='w')
        tk.Label(frame, text='Select a published exam and start.', bg='#f3f4f6').pack(anchor='w', pady=(4, 20))

        tk.Label(frame, text='Available Exams', bg='#f3f4f6').pack(anchor='w')
        self.exam_choice = ttk.Combobox(frame, state='readonly', values=list(self.exam_map.keys()), width=60)
        self.exam_choice.pack(anchor='w', pady=(0, 20))
        if self.exam_map:
            self.exam_choice.current(0)

        tk.Button(frame, text='Start Exam', width=20, command=self.start_exam).pack(anchor='w')
        tk.Button(frame, text='Logout', width=20, command=self.logout).pack(anchor='w', pady=(8, 0))

    def logout(self):
        self.student = None
        self.questions = []
        self.current_attempt_id = None
        self.current_exam = None
        self.current_score = 0
        self.current_total = 0
        self.login_screen()

    def start_exam(self):
        if not self.exam_map:
            messagebox.showwarning('No Exams', 'No published exams are available.')
            return

        selected = self.exam_choice.get()
        if not selected:
            messagebox.showwarning('Select Exam', 'Please select an exam first.')
            return

        self.current_exam = self.exam_map[selected]
        self.questions = get_exam_questions(self.current_exam['exam_id'])
        if not self.questions:
            messagebox.showwarning('No Questions', 'This exam does not have any questions yet.')
            return

        self.current_attempt_id = start_attempt(self.student['user_id'], self.current_exam['exam_id'])
        self.current_index = 0
        self.current_score = 0
        self.current_total = sum(q['marks'] for q in self.questions)
        self.exam_question_screen()

    def exam_question_screen(self):
        self.clear()

        self.exam_frame = tk.Frame(self.root, bg='#f3f4f6', padx=24, pady=24)
        self.exam_frame.pack(fill='both', expand=True)

        self.question_title = tk.Label(self.exam_frame, text='', font=('Arial', 16, 'bold'), bg='#f3f4f6', wraplength=820, justify='left')
        self.question_title.pack(anchor='w', pady=(0, 16))

        self.answer_area = tk.Frame(self.exam_frame, bg='#f3f4f6')
        self.answer_area.pack(fill='both', expand=True)

        btn_row = tk.Frame(self.exam_frame, bg='#f3f4f6')
        btn_row.pack(fill='x', pady=(20, 0))

        self.next_btn = tk.Button(btn_row, text='Next', width=14, command=self.next_question)
        self.next_btn.pack(side='right', padx=(8, 0))

        self.submit_btn = tk.Button(btn_row, text='Submit', width=14, command=self.finish_exam)
        self.submit_btn.pack(side='right')

        self.render_question()

    def render_question(self):
        for widget in self.answer_area.winfo_children():
            widget.destroy()

        q = self.questions[self.current_index]
        self.question_title.config(text=f"Question {self.current_index + 1} of {len(self.questions)}\n{q['question_text']}")

        if q['question_type'] == 'mcq' and q['choices']:
            self.answer_var = tk.IntVar(value=0)
            for idx, choice in enumerate(q['choices'], start=1):
                tk.Radiobutton(
                    self.answer_area,
                    text=choice['option_text'],
                    variable=self.answer_var,
                    value=choice['option_id'],
                    bg='#f3f4f6',
                    anchor='w',
                    justify='left',
                    wraplength=800,
                ).pack(anchor='w', pady=4)
        else:
            tk.Label(self.answer_area, text='Write your answer below:', bg='#f3f4f6').pack(anchor='w', pady=(0, 8))
            self.answer_text = tk.Text(self.answer_area, height=8, wrap='word')
            self.answer_text.pack(fill='both', expand=True)

        self.next_btn.config(text='Finish' if self.current_index == len(self.questions) - 1 else 'Next')

    def save_current_answer(self):
        q = self.questions[self.current_index]

        if q['question_type'] == 'mcq' and q['choices']:
            selected_option_id = int(self.answer_var.get()) if self.answer_var.get() else None
            selected_choice = next((c for c in q['choices'] if c['option_id'] == selected_option_id), None)
            marks_awarded = q['marks'] if selected_choice and selected_choice['is_correct'] else 0
            self.current_score += marks_awarded
            save_answer(
                self.current_attempt_id,
                q['question_id'],
                selected_option=selected_option_id,
                written_answer=None,
                marks_awarded=marks_awarded,
                is_graded=True,
            )
            return

        answer_text = self.answer_text.get('1.0', 'end').strip()
        save_answer(
            self.current_attempt_id,
            q['question_id'],
            selected_option=None,
            written_answer=answer_text,
            marks_awarded=0,
            is_graded=False,
        )

    def next_question(self):
        self.save_current_answer()
        if self.current_index < len(self.questions) - 1:
            self.current_index += 1
            self.render_question()
        else:
            self.finish_exam()

    def finish_exam(self):
        self.save_current_answer()
        submit_attempt(self.current_attempt_id, self.current_score)

        percentage = (self.current_score * 100 / self.current_total) if self.current_total else 0
        if percentage >= 80:
            grade = 'A'
            is_pass = True
        elif percentage >= 60:
            grade = 'B'
            is_pass = True
        elif percentage >= 40:
            grade = 'C'
            is_pass = True
        else:
            grade = 'F'
            is_pass = False

        save_result(
            self.current_attempt_id,
            self.student['user_id'],
            self.current_exam['exam_id'],
            self.current_score,
            self.current_total,
            grade,
            is_pass,
        )

        messagebox.showinfo(
            'Exam Submitted',
            f'Score: {self.current_score}/{self.current_total}\nGrade: {grade}',
        )
        self.dashboard_screen()


if __name__ == '__main__':
    root = tk.Tk()
    app = App(root)
    root.mainloop()
