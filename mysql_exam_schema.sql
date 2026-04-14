DROP DATABASE IF EXISTS dbms_project_new;
CREATE DATABASE dbms_project_new;
USE dbms_project_new;

CREATE TABLE USER (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('student','instructor','admin') NOT NULL DEFAULT 'student',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE COURSE (
    course_id    INT AUTO_INCREMENT PRIMARY KEY,
    course_name  VARCHAR(150) NOT NULL,
    course_code  VARCHAR(20) NOT NULL UNIQUE,
    created_by   INT NOT NULL,
    FOREIGN KEY (created_by) REFERENCES USER(user_id) ON DELETE RESTRICT
);

CREATE TABLE ENROLLMENT (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    course_id     INT NOT NULL,
    enrolled_on   DATE DEFAULT (CURRENT_DATE),
    UNIQUE KEY uq_enrollment (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES USER(user_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES COURSE(course_id) ON DELETE CASCADE
);

CREATE TABLE EXAM (
    exam_id        INT AUTO_INCREMENT PRIMARY KEY,
    course_id      INT NOT NULL,
    created_by     INT NOT NULL,
    exam_type      ENUM('midsemester','endsemester') NOT NULL,
    title          VARCHAR(200) NOT NULL,
    duration_mins  INT NOT NULL CHECK (duration_mins > 0),
    total_marks    INT NOT NULL CHECK (total_marks > 0),
    start_time     DATETIME NOT NULL,
    end_time       DATETIME NOT NULL,
    is_published   BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (course_id) REFERENCES COURSE(course_id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES USER(user_id) ON DELETE RESTRICT
);

CREATE TABLE QUESTION (
    question_id     INT AUTO_INCREMENT PRIMARY KEY,
    exam_id         INT NOT NULL,
    question_text   VARCHAR(500) NOT NULL,
    question_type   ENUM('mcq','descriptive','long_answer') NOT NULL,
    marks           INT NOT NULL CHECK (marks > 0),
    order_no        INT NOT NULL,
    FOREIGN KEY (exam_id) REFERENCES EXAM(exam_id) ON DELETE CASCADE
);

CREATE TABLE CHOICE (
    option_id      INT AUTO_INCREMENT PRIMARY KEY,
    question_id    INT NOT NULL,
    option_text    VARCHAR(255) NOT NULL,
    is_correct     BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (question_id) REFERENCES QUESTION(question_id) ON DELETE CASCADE
);

CREATE TABLE ATTEMPT (
    attempt_id    INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    exam_id       INT NOT NULL,
    started_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    submitted_at  DATETIME DEFAULT NULL,
    score         INT DEFAULT 0,
    status        ENUM('in_progress','submitted','timed_out') DEFAULT 'in_progress',
    UNIQUE KEY uq_attempt (student_id, exam_id),
    FOREIGN KEY (student_id) REFERENCES USER(user_id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES EXAM(exam_id) ON DELETE CASCADE
);

CREATE TABLE STUDENT_ANSWER (
    answer_id        INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id       INT NOT NULL,
    question_id      INT NOT NULL,
    selected_option  INT DEFAULT NULL,
    written_answer   TEXT DEFAULT NULL,
    marks_awarded    INT DEFAULT 0,
    is_graded        BOOLEAN DEFAULT FALSE,
    answered_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_answer (attempt_id, question_id),
    FOREIGN KEY (attempt_id) REFERENCES ATTEMPT(attempt_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES QUESTION(question_id) ON DELETE RESTRICT,
    FOREIGN KEY (selected_option) REFERENCES CHOICE(option_id) ON DELETE SET NULL
);

CREATE TABLE RESULT (
    result_id             INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id            INT NOT NULL UNIQUE,
    student_id            INT NOT NULL,
    exam_id               INT NOT NULL,
    total_marks_obtained  INT DEFAULT 0,
    total_marks           INT NOT NULL,
    percentage            DECIMAL(5,2) GENERATED ALWAYS AS
                          (total_marks_obtained * 100.0 / total_marks) STORED,
    grade                 CHAR(2),
    is_pass               BOOLEAN,
    graded_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (attempt_id) REFERENCES ATTEMPT(attempt_id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES USER(user_id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES EXAM(exam_id) ON DELETE CASCADE
);

INSERT INTO USER (name, email, password_hash, role) VALUES
('Dr. Ramesh Kumar', 'ramesh@college.edu', 'hashed_pw_1', 'instructor'),
('Prof. Anita Sharma', 'anita@college.edu', 'hashed_pw_2', 'instructor'),
('Dr. Vikram Nair', 'vikram@college.edu', 'hashed_pw_3', 'instructor'),
('Dr. Neha Sethi', 'neha@college.edu', 'hashed_pw_4', 'instructor'),
('Prof. Arjun Rao', 'arjun@college.edu', 'hashed_pw_5', 'instructor'),
('Aarav Mehta', 'aarav@student.edu', 'hashed_pw_6', 'student'),
('Sneha Iyer', 'sneha@student.edu', 'hashed_pw_7', 'student'),
('Rohan Das', 'rohan@student.edu', 'hashed_pw_8', 'student'),
('Priya Patel', 'priya@student.edu', 'hashed_pw_9', 'student'),
('Karan Singh', 'karan@student.edu', 'hashed_pw_10', 'student'),
('Meera Joshi', 'meera@student.edu', 'hashed_pw_11', 'student');

INSERT INTO COURSE (course_name, course_code, created_by) VALUES
('Database Systems', 'CS301', 1),
('Operating Systems', 'CS302', 2),
('Design and Analysis of Algorithms', 'CS303', 3),
('Introduction to AI', 'CS304', 4),
('Mathematics', 'CS305', 5);

INSERT INTO ENROLLMENT (student_id, course_id) VALUES
(6,1),(6,2),(6,3),(6,4),(6,5),
(7,1),(7,2),(7,3),(7,4),(7,5),
(8,1),(8,2),(8,3),(8,4),(8,5),
(9,1),(9,2),(9,3),(9,4),(9,5),
(10,1),(10,2),(10,3),(10,4),(10,5),
(11,1),(11,2),(11,3),(11,4),(11,5);

INSERT INTO EXAM
    (course_id, created_by, exam_type, title, duration_mins, total_marks, start_time, end_time, is_published)
VALUES
(1, 1, 'midsemester', 'Database Systems Midsemester Exam', 90, 30, '2026-05-05 09:00:00', '2026-05-05 10:30:00', TRUE),
(1, 1, 'endsemester', 'Database Systems Endsemester Exam', 180, 50, '2026-06-20 09:00:00', '2026-06-20 12:00:00', TRUE),
(2, 2, 'midsemester', 'Operating Systems Midsemester Exam', 90, 30, '2026-05-06 09:00:00', '2026-05-06 10:30:00', TRUE),
(2, 2, 'endsemester', 'Operating Systems Endsemester Exam', 180, 50, '2026-06-21 09:00:00', '2026-06-21 12:00:00', TRUE),
(3, 3, 'midsemester', 'Design and Analysis of Algorithms Midsemester Exam', 90, 30, '2026-05-07 09:00:00', '2026-05-07 10:30:00', TRUE),
(3, 3, 'endsemester', 'Design and Analysis of Algorithms Endsemester Exam', 180, 50, '2026-06-22 09:00:00', '2026-06-22 12:00:00', TRUE),
(4, 4, 'midsemester', 'Introduction to AI Midsemester Exam', 90, 30, '2026-05-08 09:00:00', '2026-05-08 10:30:00', TRUE),
(4, 4, 'endsemester', 'Introduction to AI Endsemester Exam', 180, 50, '2026-06-23 09:00:00', '2026-06-23 12:00:00', TRUE),
(5, 5, 'midsemester', 'Mathematics Midsemester Exam', 90, 30, '2026-05-09 09:00:00', '2026-05-09 10:30:00', TRUE),
(5, 5, 'endsemester', 'Mathematics Endsemester Exam', 180, 50, '2026-06-24 09:00:00', '2026-06-24 12:00:00', TRUE);

INSERT INTO QUESTION (exam_id, question_text, question_type, marks, order_no) VALUES
(1, 'Which SQL command is used to remove all rows from a table while keeping the table structure intact?', 'mcq', 1, 1),
(1, 'Which normal form removes transitive dependency?', 'mcq', 1, 2),
(1, 'Which join returns only the matching rows from both tables?', 'mcq', 1, 3),
(1, 'Which key uniquely identifies each record in a relation?', 'mcq', 1, 4),
(1, 'Which SQL clause is used to filter grouped records?', 'mcq', 1, 5),
(1, 'What does ACID stand for in transaction management?', 'mcq', 1, 6),
(1, 'Which command is used to give privileges to a user?', 'mcq', 1, 7),
(1, 'Which index structure is most commonly used in DBMS?', 'mcq', 1, 8),
(1, 'A foreign key is used to maintain which property?', 'mcq', 1, 9),
(1, 'Which relational algebra operation combines tuples from two relations?', 'mcq', 1, 10),
(1, 'Explain the difference between DELETE, DROP and TRUNCATE commands.', 'descriptive', 5, 11),
(1, 'Describe the concept of normalization and its benefits in schema design.', 'descriptive', 5, 12),
(1, 'Explain entity integrity and referential integrity with examples.', 'descriptive', 5, 13),
(1, 'Write a short note on transaction states in DBMS.', 'descriptive', 5, 14),

(2, 'Explain the purpose of database recovery techniques in transaction processing.', 'long_answer', 5, 1),
(2, 'Discuss different types of joins with suitable SQL examples.', 'long_answer', 5, 2),
(2, 'Explain functional dependency and its role in normalization.', 'long_answer', 5, 3),
(2, 'Describe the architecture of a DBMS and the role of each component.', 'long_answer', 5, 4),
(2, 'Explain concurrency control and compare lock-based and timestamp-based protocols.', 'long_answer', 5, 5),
(2, 'Discuss the importance of indexing and explain clustered and non-clustered indexes.', 'long_answer', 5, 6),
(2, 'Explain the differences between relational and NoSQL databases.', 'long_answer', 5, 7),
(2, 'Describe ER modeling and explain how ER diagrams are converted into relational schemas.', 'long_answer', 5, 8),
(2, 'Discuss serializability and its importance in transaction scheduling.', 'long_answer', 5, 9),
(2, 'Explain view, stored procedure and trigger with suitable use cases.', 'long_answer', 5, 10),

(3, 'Which scheduling algorithm may cause starvation for low-priority processes?', 'mcq', 1, 1),
(3, 'Which memory management technique uses pages of fixed size?', 'mcq', 1, 2),
(3, 'What is the main purpose of a semaphore?', 'mcq', 1, 3),
(3, 'Which of the following is not a Coffman deadlock condition?', 'mcq', 1, 4),
(3, 'Which system call creates a new process in Unix-like systems?', 'mcq', 1, 5),
(3, 'Which CPU scheduling algorithm gives the shortest average waiting time in theory?', 'mcq', 1, 6),
(3, 'Thrashing occurs because of excessive:', 'mcq', 1, 7),
(3, 'Which memory allocation strategy chooses the smallest suitable hole?', 'mcq', 1, 8),
(3, 'What does a context switch save and restore?', 'mcq', 1, 9),
(3, 'Which file allocation method uses a linked list of disk blocks?', 'mcq', 1, 10),
(3, 'Differentiate between process and thread.', 'descriptive', 5, 11),
(3, 'Explain deadlock and the methods used for handling it.', 'descriptive', 5, 12),
(3, 'Describe paging and segmentation in memory management.', 'descriptive', 5, 13),
(3, 'Write a short note on critical section problems and solutions.', 'descriptive', 5, 14),

(4, 'Explain process scheduling criteria and compare FCFS, SJF and Round Robin.', 'long_answer', 5, 1),
(4, 'Discuss virtual memory and demand paging in operating systems.', 'long_answer', 5, 2),
(4, 'Explain deadlock prevention, avoidance and detection techniques.', 'long_answer', 5, 3),
(4, 'Describe the producer-consumer problem and its synchronization solution.', 'long_answer', 5, 4),
(4, 'Explain file system structure and common file allocation methods.', 'long_answer', 5, 5),
(4, 'Discuss contiguous, linked and indexed allocation with advantages and disadvantages.', 'long_answer', 5, 6),
(4, 'Explain the concept of a process control block and its importance.', 'long_answer', 5, 7),
(4, 'Discuss page replacement algorithms such as FIFO, LRU and Optimal.', 'long_answer', 5, 8),
(4, 'Explain disk scheduling algorithms and compare SSTF, SCAN and C-SCAN.', 'long_answer', 5, 9),
(4, 'Describe kernel, system calls and the role of user mode and kernel mode.', 'long_answer', 5, 10),

(5, 'Which asymptotic notation gives an upper bound on growth rate?', 'mcq', 1, 1),
(5, 'Which algorithmic paradigm does Merge Sort follow?', 'mcq', 1, 2),
(5, 'What is the worst-case time complexity of Binary Search?', 'mcq', 1, 3),
(5, 'Which graph traversal technique uses a queue?', 'mcq', 1, 4),
(5, 'Which problem is solved optimally by Huffman coding?', 'mcq', 1, 5),
(5, 'Which algorithm is used to find the minimum spanning tree?', 'mcq', 1, 6),
(5, 'The recurrence T(n) = 2T(n/2) + n has which time complexity?', 'mcq', 1, 7),
(5, 'Which design technique is used in the 0/1 knapsack dynamic programming solution?', 'mcq', 1, 8),
(5, 'Dijkstra algorithm works correctly on graphs with:', 'mcq', 1, 9),
(5, 'Which of the following is an NP-complete problem?', 'mcq', 1, 10),
(5, 'Differentiate between greedy method and dynamic programming.', 'descriptive', 5, 11),
(5, 'Explain divide and conquer with a suitable example.', 'descriptive', 5, 12),
(5, 'Describe asymptotic notations and their significance in algorithm analysis.', 'descriptive', 5, 13),
(5, 'Write a short note on backtracking and branch and bound.', 'descriptive', 5, 14),

(6, 'Explain the Master Theorem with suitable examples.', 'long_answer', 5, 1),
(6, 'Discuss the time complexity of Merge Sort, Quick Sort and Heap Sort.', 'long_answer', 5, 2),
(6, 'Explain dynamic programming using the longest common subsequence problem.', 'long_answer', 5, 3),
(6, 'Describe minimum spanning tree algorithms: Prim and Kruskal.', 'long_answer', 5, 4),
(6, 'Explain shortest path algorithms and compare Dijkstra and Floyd-Warshall.', 'long_answer', 5, 5),
(6, 'Discuss the Travelling Salesperson Problem and its computational complexity.', 'long_answer', 5, 6),
(6, 'Explain the concept of NP-hard and NP-complete problems.', 'long_answer', 5, 7),
(6, 'Discuss amortized analysis with a suitable example.', 'long_answer', 5, 8),
(6, 'Explain backtracking using the N-Queens problem.', 'long_answer', 5, 9),
(6, 'Describe the role of recurrence relations in algorithm analysis.', 'long_answer', 5, 10),

(7, 'Which search strategy explores the deepest node first?', 'mcq', 1, 1),
(7, 'Which AI technique is commonly used for rule-based expert systems?', 'mcq', 1, 2),
(7, 'In machine learning, labeled data is used in:', 'mcq', 1, 3),
(7, 'Which of the following is a heuristic search algorithm?', 'mcq', 1, 4),
(7, 'A Turing test is associated with evaluating:', 'mcq', 1, 5),
(7, 'Which logic is widely used in knowledge representation?', 'mcq', 1, 6),
(7, 'Which type of agent acts only on the current percept?', 'mcq', 1, 7),
(7, 'Which evaluation metric is suitable for classification problems?', 'mcq', 1, 8),
(7, 'Which search algorithm guarantees the shortest path in an unweighted graph?', 'mcq', 1, 9),
(7, 'Which field of AI focuses on enabling computers to understand human language?', 'mcq', 1, 10),
(7, 'Explain intelligent agents and their types.', 'descriptive', 5, 11),
(7, 'Differentiate between uninformed and informed search strategies.', 'descriptive', 5, 12),
(7, 'Describe the applications of artificial intelligence in daily life.', 'descriptive', 5, 13),
(7, 'Write a short note on knowledge representation in AI.', 'descriptive', 5, 14),

(8, 'Explain problem solving in AI and discuss the characteristics of a good search strategy.', 'long_answer', 5, 1),
(8, 'Discuss breadth-first search, depth-first search and A* search with examples.', 'long_answer', 5, 2),
(8, 'Explain knowledge representation using propositional and predicate logic.', 'long_answer', 5, 3),
(8, 'Describe expert systems and their architecture.', 'long_answer', 5, 4),
(8, 'Discuss machine learning types: supervised, unsupervised and reinforcement learning.', 'long_answer', 5, 5),
(8, 'Explain the concept of heuristics and their role in AI problem solving.', 'long_answer', 5, 6),
(8, 'Discuss natural language processing and its applications.', 'long_answer', 5, 7),
(8, 'Explain game playing in AI using minimax and alpha-beta pruning.', 'long_answer', 5, 8),
(8, 'Discuss the ethical issues and limitations of artificial intelligence.', 'long_answer', 5, 9),
(8, 'Explain neural networks and describe the basic working of a perceptron.', 'long_answer', 5, 10),

(9, 'The derivative of sin x is:', 'mcq', 1, 1),
(9, 'The determinant of a 2 x 2 matrix [[a,b],[c,d]] is:', 'mcq', 1, 2),
(9, 'Which method is used to solve a system of linear equations approximately?', 'mcq', 1, 3),
(9, 'The value of integral of 1 dx from 0 to 5 is:', 'mcq', 1, 4),
(9, 'A matrix with equal number of rows and columns is called:', 'mcq', 1, 5),
(9, 'The limit of 1/n as n approaches infinity is:', 'mcq', 1, 6),
(9, 'If a function is differentiable, then it is:', 'mcq', 1, 7),
(9, 'The derivative of a constant is:', 'mcq', 1, 8),
(9, 'Which of the following is a first-order differential equation?', 'mcq', 1, 9),
(9, 'The number of solutions of a consistent linear system can be:', 'mcq', 1, 10),
(9, 'Explain the concept of matrices and their types.', 'descriptive', 5, 11),
(9, 'Describe the methods of solving a quadratic equation.', 'descriptive', 5, 12),
(9, 'Explain limits and continuity with examples.', 'descriptive', 5, 13),
(9, 'Write a short note on probability distribution.', 'descriptive', 5, 14),

(10, 'Explain the concept of vectors and vector spaces.', 'long_answer', 5, 1),
(10, 'Discuss matrices, determinants and their properties.', 'long_answer', 5, 2),
(10, 'Explain the use of calculus in optimization problems.', 'long_answer', 5, 3),
(10, 'Describe the steps to find eigenvalues and eigenvectors.', 'long_answer', 5, 4),
(10, 'Explain probability axioms and conditional probability.', 'long_answer', 5, 5),
(10, 'Discuss permutations and combinations with examples.', 'long_answer', 5, 6),
(10, 'Explain the binomial theorem and its applications.', 'long_answer', 5, 7),
(10, 'Describe the role of differential equations in modeling.', 'long_answer', 5, 8),
(10, 'Discuss probability distributions and the difference between discrete and continuous variables.', 'long_answer', 5, 9),
(10, 'Explain Laplace transforms and their use in solving differential equations.', 'long_answer', 5, 10);

INSERT INTO CHOICE (question_id, option_text, is_correct) VALUES
(1, 'DELETE', FALSE), (1, 'TRUNCATE', TRUE), (1, 'DROP', FALSE), (1, 'REMOVE', FALSE),
(2, '1NF', FALSE), (2, '2NF', FALSE), (2, '3NF', TRUE), (2, 'BCNF', FALSE),
(3, 'INNER JOIN', TRUE), (3, 'LEFT JOIN', FALSE), (3, 'RIGHT JOIN', FALSE), (3, 'FULL JOIN', FALSE),
(4, 'Foreign Key', FALSE), (4, 'Super Key', FALSE), (4, 'Primary Key', TRUE), (4, 'Alternate Key', FALSE),
(5, 'WHERE', FALSE), (5, 'GROUP BY', FALSE), (5, 'HAVING', TRUE), (5, 'ORDER BY', FALSE),
(6, 'Atomicity, Consistency, Isolation, Durability', TRUE), (6, 'Accuracy, Consistency, Isolation, Durability', FALSE), (6, 'Atomicity, Clarity, Isolation, Durability', FALSE), (6, 'Atomicity, Consistency, Integration, Durability', FALSE),
(7, 'REVOKE', FALSE), (7, 'GRANT', TRUE), (7, 'ALLOW', FALSE), (7, 'PERMIT', FALSE),
(8, 'B+ Tree', TRUE), (8, 'Stack', FALSE), (8, 'Queue', FALSE), (8, 'Array', FALSE),
(9, 'Data Independence', FALSE), (9, 'Referential Integrity', TRUE), (9, 'Normalization', FALSE), (9, 'Transaction Control', FALSE),
(10, 'Selection', FALSE), (10, 'Projection', FALSE), (10, 'Cartesian Product', TRUE), (10, 'Division', FALSE),
(25, 'Round Robin', FALSE), (25, 'Priority Scheduling', TRUE), (25, 'FCFS', FALSE), (25, 'Multilevel Queue', FALSE),
(26, 'Segmentation', FALSE), (26, 'Paging', TRUE), (26, 'Swapping', FALSE), (26, 'Compaction', FALSE),
(27, 'Process creation', FALSE), (27, 'Resource sharing and synchronization', TRUE), (27, 'File compression', FALSE), (27, 'Memory compaction', FALSE),
(28, 'Mutual exclusion', FALSE), (28, 'Hold and wait', FALSE), (28, 'Preemption', TRUE), (28, 'Circular wait', FALSE),
(29, 'exec()', FALSE), (29, 'fork()', TRUE), (29, 'wait()', FALSE), (29, 'exit()', FALSE),
(30, 'FCFS', FALSE), (30, 'SJF', TRUE), (30, 'Round Robin', FALSE), (30, 'Priority', FALSE),
(31, 'Context switching', FALSE), (31, 'Page faults', TRUE), (31, 'CPU scheduling', FALSE), (31, 'File allocation', FALSE),
(32, 'First fit', FALSE), (32, 'Best fit', TRUE), (32, 'Worst fit', FALSE), (32, 'Next fit', FALSE),
(33, 'Only memory pages', FALSE), (33, 'CPU state of a process or thread', TRUE), (33, 'Only file pointers', FALSE), (33, 'Only I/O buffers', FALSE),
(34, 'Contiguous allocation', FALSE), (34, 'Linked allocation', TRUE), (34, 'Indexed allocation', FALSE), (34, 'Extent allocation', FALSE),
(49, 'Big O', TRUE), (49, 'Big Omega', FALSE), (49, 'Theta', FALSE), (49, 'Little o', FALSE),
(50, 'Greedy', FALSE), (50, 'Divide and Conquer', TRUE), (50, 'Dynamic Programming', FALSE), (50, 'Backtracking', FALSE),
(51, 'O(log n)', TRUE), (51, 'O(n)', FALSE), (51, 'O(n log n)', FALSE), (51, 'O(n^2)', FALSE),
(52, 'DFS', FALSE), (52, 'BFS', TRUE), (52, 'Backtracking', FALSE), (52, 'Branch and Bound', FALSE),
(53, 'Sorting', FALSE), (53, 'Compression', TRUE), (53, 'Searching', FALSE), (53, 'Shortest Path', FALSE),
(54, 'Kruskal', TRUE), (54, 'Warshall', FALSE), (54, 'Bellman-Ford', FALSE), (54, 'Rabin-Karp', FALSE),
(55, 'O(log n)', FALSE), (55, 'O(n)', FALSE), (55, 'O(n log n)', TRUE), (55, 'O(n^2)', FALSE),
(56, 'Backtracking', FALSE), (56, 'Dynamic Programming', TRUE), (56, 'Branch and Bound', FALSE), (56, 'Randomized', FALSE),
(57, 'Negative edge weights', FALSE), (57, 'Non-negative edge weights', TRUE), (57, 'Undirected edges only', FALSE), (57, 'Disconnected graphs only', FALSE),
(58, 'Minimum spanning tree', FALSE), (58, 'Travelling Salesperson Problem', TRUE), (58, 'Binary search', FALSE), (58, 'Counting sort', FALSE),
(73, 'Breadth-first search', FALSE), (73, 'Depth-first search', TRUE), (73, 'Hill climbing', FALSE), (73, 'Uniform cost search', FALSE),
(74, 'Neural network', FALSE), (74, 'Production rules', TRUE), (74, 'Sorting', FALSE), (74, 'Matrix inversion', FALSE),
(75, 'Supervised learning', TRUE), (75, 'Unsupervised learning', FALSE), (75, 'Reinforcement learning', FALSE), (75, 'Semi-random learning', FALSE),
(76, 'A*', TRUE), (76, 'DFS', FALSE), (76, 'BFS', FALSE), (76, 'Iterative deepening', FALSE),
(77, 'Speech recognition', FALSE), (77, 'Intelligence of a machine', TRUE), (77, 'Network security', FALSE), (77, 'Compiler efficiency', FALSE),
(78, 'Boolean algebra', FALSE), (78, 'Predicate logic', TRUE), (78, 'Vector algebra', FALSE), (78, 'Graph coloring', FALSE),
(79, 'Simple reflex agent', TRUE), (79, 'Utility-based agent', FALSE), (79, 'Learning agent', FALSE), (79, 'Goal-based agent', FALSE),
(80, 'Accuracy', TRUE), (80, 'Mean deviation', FALSE), (80, 'Amplitude', FALSE), (80, 'Modulus', FALSE),
(81, 'Depth-first search', FALSE), (81, 'Breadth-first search', TRUE), (81, 'Hill climbing', FALSE), (81, 'Alpha-beta pruning', FALSE),
(82, 'Computer vision', FALSE), (82, 'Natural language processing', TRUE), (82, 'Robotics', FALSE), (82, 'Expert systems', FALSE),
(97, 'cos x', TRUE), (97, '-sin x', FALSE), (97, '-cos x', FALSE), (97, 'tan x', FALSE),
(98, 'ab - cd', FALSE), (98, 'ad - bc', TRUE), (98, 'ac - bd', FALSE), (98, 'a + d', FALSE),
(99, 'Gaussian elimination', TRUE), (99, 'Binary search', FALSE), (99, 'Euler formula', FALSE), (99, 'Huffman coding', FALSE),
(100, '1', FALSE), (100, '5', TRUE), (100, '0', FALSE), (100, 'Undefined', FALSE),
(101, 'Diagonal matrix', FALSE), (101, 'Square matrix', TRUE), (101, 'Unit matrix', FALSE), (101, 'Null matrix', FALSE),
(102, 'Infinity', FALSE), (102, '1', FALSE), (102, '0', TRUE), (102, '-1', FALSE),
(103, '1', FALSE), (103, '-1', FALSE), (103, '0', TRUE), (103, 'Undefined', FALSE),
(104, '1', FALSE), (104, '0', TRUE), (104, '0.5', FALSE), (104, 'Undefined', FALSE),
(105, 'dy/dx + y = 0', TRUE), (105, 'd2y/dx2 + y = 0', FALSE), (105, 'x2 + y2 = 1', FALSE), (105, 'x + y + z = 0', FALSE),
(106, '1', FALSE), (106, '2', FALSE), (106, '3', TRUE), (106, '4', FALSE);

INSERT INTO ATTEMPT (student_id, exam_id, started_at, submitted_at, score, status) VALUES
(6, 1, '2026-05-05 09:05:00', '2026-05-05 09:42:00', 14, 'submitted'),
(7, 2, '2026-06-20 09:10:00', '2026-06-20 10:18:00', 10, 'submitted'),
(8, 5, '2026-05-07 09:02:00', NULL, 0, 'in_progress');

INSERT INTO STUDENT_ANSWER (attempt_id, question_id, selected_option, written_answer, marks_awarded, is_graded) VALUES
(1, 11, NULL, 'Normalization reduces redundancy and improves data integrity.', 5, TRUE),
(1, 12, NULL, 'Entity integrity ensures primary keys are not NULL, and referential integrity keeps foreign keys valid.', 5, TRUE),
(1, 13, NULL, 'Transaction states include active, partially committed, committed, failed, and aborted.', 4, TRUE),
(2, 15, NULL, 'Database recovery restores the database after crashes using logs and checkpoints.', 5, TRUE),
(2, 16, NULL, 'A join combines rows from multiple tables based on a related column.', 5, TRUE);

INSERT INTO RESULT (attempt_id, student_id, exam_id, total_marks_obtained, total_marks, grade, is_pass) VALUES
(1, 6, 1, 14, 30, 'A', TRUE),
(2, 7, 2, 10, 50, 'B', TRUE);

SELECT * FROM USER;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;
SELECT * FROM EXAM;
SELECT * FROM QUESTION;
SELECT * FROM CHOICE;
SELECT * FROM ATTEMPT;
SELECT * FROM STUDENT_ANSWER;
SELECT * FROM RESULT;
