USE dbms_project_new;
DELIMITER $$

DROP TRIGGER IF EXISTS trg_student_answer_sync_score$$
CREATE TRIGGER trg_student_answer_sync_score
AFTER INSERT ON STUDENT_ANSWER
FOR EACH ROW
BEGIN
    UPDATE ATTEMPT
    SET score = (
        SELECT COALESCE(SUM(marks_awarded), 0)
        FROM STUDENT_ANSWER
        WHERE attempt_id = NEW.attempt_id
    )
    WHERE attempt_id = NEW.attempt_id;
END$$

DROP TRIGGER IF EXISTS trg_student_answer_sync_score_update$$
CREATE TRIGGER trg_student_answer_sync_score_update
AFTER UPDATE ON STUDENT_ANSWER
FOR EACH ROW
BEGIN
    UPDATE ATTEMPT
    SET score = (
        SELECT COALESCE(SUM(marks_awarded), 0)
        FROM STUDENT_ANSWER
        WHERE attempt_id = NEW.attempt_id
    )
    WHERE attempt_id = NEW.attempt_id;
END$$

DROP TRIGGER IF EXISTS trg_student_answer_sync_score_delete$$
CREATE TRIGGER trg_student_answer_sync_score_delete
AFTER DELETE ON STUDENT_ANSWER
FOR EACH ROW
BEGIN
    UPDATE ATTEMPT
    SET score = (
        SELECT COALESCE(SUM(marks_awarded), 0)
        FROM STUDENT_ANSWER
        WHERE attempt_id = OLD.attempt_id
    )
    WHERE attempt_id = OLD.attempt_id;
END$$

DROP PROCEDURE IF EXISTS sp_recalculate_attempt_score$$
CREATE PROCEDURE sp_recalculate_attempt_score(IN p_attempt_id INT)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_marks INT DEFAULT 0;
    DECLARE v_total INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT marks_awarded
        FROM STUDENT_ANSWER
        WHERE attempt_id = p_attempt_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO v_marks;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_total = v_total + COALESCE(v_marks, 0);
    END LOOP;

    CLOSE cur;

    UPDATE ATTEMPT
    SET score = v_total
    WHERE attempt_id = p_attempt_id;
END$$

DELIMITER ;
