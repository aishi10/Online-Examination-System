import os

import mysql.connector


def get_connection(database=True):
    """Return a MySQL connection for the DBMS Project."""
    kwargs = {
        'host': os.getenv('DB_HOST', 'localhost'),
        'port': int(os.getenv('DB_PORT', '3306')),
        'user': os.getenv('DB_USER', 'root'),
        'password': os.getenv('DB_PASSWORD', ''),
    }
    if database:
        kwargs['database'] = os.getenv('DB_NAME', 'dbms_project_new')
    return mysql.connector.connect(**kwargs)


def close_connection(conn):
    if conn and conn.is_connected():
        conn.close()
