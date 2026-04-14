from auth import (
    login_student,
    register_admin,
    register_instructor,
    register_student,
)

__all__ = [
    'register_student',
    'register_instructor',
    'register_admin',
    'login_student',
    'register',
    'login',
]


def register(name, email, password):
    register_student(name, email, password)
    return 'Registered Successfully'


def login(email, password):
    user = login_student(email, password)
    if user:
        return user['user_id']
    return None
