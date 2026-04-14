# Normalization Notes

The database design for this project is organized to reduce redundancy and avoid update anomalies.

## 1NF
- Every table stores atomic values only.
- Repeating groups are separated into their own tables.
- Example: question options are stored in `CHOICE` instead of keeping `option1`, `option2`, `option3`, and `option4` in `QUESTION`.

## 2NF
- Non-key attributes depend on the whole key.
- Junction and child tables are separated properly.
- Example: `ENROLLMENT` maps students to courses instead of storing course lists inside `USER`.

## 3NF
- Non-key attributes do not depend on other non-key attributes.
- Transitive dependencies are removed.
- Example: exam details are stored in `EXAM`, question details in `QUESTION`, and result details in `RESULT`.

## Why This Design Helps
- Less duplicate data
- Easier updates
- Better data integrity
- Cleaner relationships between students, exams, questions, attempts, and results
