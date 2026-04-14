# DBMS Project New

This folder contains the MySQL-based DBMS project for the online examination system concept.

## Main Files

- `mysql_exam_schema.sql` - database tables and sample data
- `mysql_routines.sql` - MySQL triggers and a cursor-based stored procedure
- `docs_normalization.md` - short normalization notes for the report
- `main.py` - Tkinter launcher
- `app_gui.py` - GUI implementation

## How To Set Up

1. Create and load the database schema:

```bash
cd "/Users/chaku/Desktop/DBMS Project"
python3 -m backend.bootstrap_db
```

2. Load the triggers and stored procedure:

```bash
mysql -u root < mysql_routines.sql
```

3. Start the GUI:

```bash
python3 main.py
```

## Notes

- The schema is normalized into separate tables for users, courses, exams, questions, choices, attempts, answers, and results.
- `mysql_routines.sql` includes MySQL triggers and a stored procedure using a cursor.
