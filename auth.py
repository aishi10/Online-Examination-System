import hashlib
import hmac
from secrets import token_hex

import mysql.connector

from backend.crud import create_student as _create_student
from backend.db import close_connection, get_connection

PBKDF2_ITERATIONS = 200_000


def hash_password(password, salt=None):
    if salt is None:
        salt = token_hex(16)
    digest = hashlib.pbkdf2_hmac(
        'sha256',
        password.encode('utf-8'),
        salt.encode('utf-8'),
        PBKDF2_ITERATIONS,
    )
    return f'pbkdf2_sha256${PBKDF2_ITERATIONS}${salt}${digest.hex()}'


def verify_password(password, stored_hash):
    try:
        algorithm, iterations, salt, hash_hex = stored_hash.split('$', 3)
    except ValueError:
        return False

    if algorithm != 'pbkdf2_sha256':
        return False

    expected = hashlib.pbkdf2_hmac(
        'sha256',
        password.encode('utf-8'),
        salt.encode('utf-8'),
        int(iterations),
    ).hex()
    return hmac.compare_digest(expected, hash_hex)


def _insert_user(name, email, password_hash, role):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO USER (name, email, password_hash, role)
            VALUES (%s, %s, %s, %s)
            """,
            (name, email, password_hash, role),
        )
        conn.commit()
        return cur.lastrowid
    except mysql.connector.IntegrityError as exc:
        if exc.errno == 1062:
            raise ValueError('Email already exists.') from exc
        raise
    finally:
        close_connection(conn)


def register_user(name, email, password, role='student'):
    password_hash = hash_password(password)
    if role == 'student':
        return _create_student(name, email, password_hash)
    return _insert_user(name, email, password_hash, role)


def register_student(name, email, password):
    return register_user(name, email, password, role='student')


def register_instructor(name, email, password):
    return register_user(name, email, password, role='instructor')


def register_admin(name, email, password):
    return register_user(name, email, password, role='admin')


def login_student(email, password, role='student'):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """
            SELECT user_id, name, email, password_hash, role
            FROM USER
            WHERE email = %s
            """,
            (email,),
        )
        user = cur.fetchone()
        if not user:
            return None
        if role and user['role'] != role:
            return None
        if not verify_password(password, user['password_hash']):
            return None
        user.pop('password_hash', None)
        return user
    finally:
        close_connection(conn)


def login(email, password):
    user = login_student(email, password)
    if user:
        return user['user_id']
    return None
