from backend.db import close_connection, get_connection


def main():
    conn = get_connection()
    try:
        cursor = conn.cursor()
        cursor.execute('SELECT DATABASE()')
        print('Connected to:', cursor.fetchone()[0])
    finally:
        close_connection(conn)


if __name__ == '__main__':
    main()
