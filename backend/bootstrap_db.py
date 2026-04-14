from pathlib import Path

from backend.db import close_connection, get_connection

DB_NAME = 'dbms_project_new'
SCHEMA_FILE = Path(__file__).resolve().parents[1] / 'mysql_exam_schema.sql'


def split_sql(script):
    return [stmt.strip() for stmt in script.split(';') if stmt.strip()]


def load_schema():
    conn = get_connection(database=False)
    try:
        cursor = conn.cursor()
        cursor.execute(f'DROP DATABASE IF EXISTS {DB_NAME}')
        cursor.execute(f'CREATE DATABASE {DB_NAME}')
        cursor.execute(f'USE {DB_NAME}')
        conn.commit()
    finally:
        close_connection(conn)

    conn = get_connection(database=True)
    try:
        cursor = conn.cursor()
        schema_text = SCHEMA_FILE.read_text()
        statements = split_sql('\n'.join(schema_text.splitlines()[3:]))
        for statement in statements:
            if statement.lstrip().upper().startswith('SELECT '):
                continue
            cursor.execute(statement)
        conn.commit()
    finally:
        close_connection(conn)


def main():
    load_schema()
    print(f'Created and loaded {DB_NAME}')


if __name__ == '__main__':
    main()
