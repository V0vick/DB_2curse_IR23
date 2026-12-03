USE animator_booking_db;

-- 1. Додаткова таблиця (зв'язок 1:M з animator через тригери без фізичного FK)
DROP TABLE IF EXISTS animator_review;
CREATE TABLE animator_review (
    id INT AUTO_INCREMENT PRIMARY KEY,
    animator_id INT NOT NULL,
    author_name VARCHAR(100) NOT NULL,
    rating INT NOT NULL,
    comment_text VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_review_before_insert
BEFORE INSERT ON animator_review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM animator WHERE animator_id = NEW.animator_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: animator_id does not exist in animator table';
    END IF;
END//

CREATE TRIGGER trg_review_before_update
BEFORE UPDATE ON animator_review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM animator WHERE animator_id = NEW.animator_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: new animator_id does not exist in animator table';
    END IF;
END//

CREATE TRIGGER trg_animator_before_delete_reviews
BEFORE DELETE ON animator
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM animator_review WHERE animator_id = OLD.animator_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: cannot delete animator with existing reviews';
    END IF;
END//

-- 2. Збережені процедури
DROP PROCEDURE IF EXISTS sp_insert_city//
CREATE PROCEDURE sp_insert_city(
    IN p_name VARCHAR(100),
    OUT p_new_id INT
)
BEGIN
    INSERT INTO city (city_name) VALUES (p_name);
    SET p_new_id = LAST_INSERT_ID();
END//

DROP PROCEDURE IF EXISTS sp_link_animator_program_by_names//
CREATE PROCEDURE sp_link_animator_program_by_names(
    IN p_animator_name VARCHAR(150),
    IN p_program_title VARCHAR(150)
)
BEGIN
    DECLARE v_animator_id INT;
    DECLARE v_program_id INT;

    SELECT animator_id INTO v_animator_id
    FROM animator
    WHERE CONCAT(first_name, ' ', last_name) = p_animator_name
       OR first_name = p_animator_name
    LIMIT 1;

    SELECT id INTO v_program_id FROM program WHERE title = p_program_title LIMIT 1;

    IF v_animator_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Animator with given name not found';
    END IF;

    IF v_program_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Program with given title not found';
    END IF;

    INSERT INTO animator_program (animator_id, program_id)
    VALUES (v_animator_id, v_program_id);
END//

DROP PROCEDURE IF EXISTS sp_insert_10_noname_cities//
CREATE PROCEDURE sp_insert_10_noname_cities(IN p_start_num INT)
BEGIN
    DECLARE i INT DEFAULT 0;
    WHILE i < 10 DO
        INSERT INTO city (city_name) VALUES (CONCAT('Noname', p_start_num + i));
        SET i = i + 1;
    END WHILE;
END//

-- 3. Функція + процедура, яка викликає її у SELECT
DROP FUNCTION IF EXISTS fn_get_avg_hourly_rate//
CREATE FUNCTION fn_get_avg_hourly_rate()
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(10, 2);
    SELECT IFNULL(AVG(experience_years), 0.00) INTO v_avg FROM animator;
    RETURN v_avg;
END//

DROP PROCEDURE IF EXISTS sp_show_animators_with_avg_rate//
CREATE PROCEDURE sp_show_animators_with_avg_rate()
BEGIN
    SELECT
        animator_id,
        first_name,
        last_name,
        experience_years,
        fn_get_avg_hourly_rate() AS overall_avg_experience
    FROM animator;
END//

-- 4. Процедура з курсором: 2 динамічні таблиці зі штампом часу і випадковий розподіл рядків з city
DROP PROCEDURE IF EXISTS sp_split_cities_randomly_cursor//
CREATE PROCEDURE sp_split_cities_randomly_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(100);
    DECLARE v_ts VARCHAR(32);
    DECLARE v_tbl1 VARCHAR(100);
    DECLARE v_tbl2 VARCHAR(100);

    DECLARE cur_cities CURSOR FOR SELECT city_id, city_name FROM city;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_ts = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_tbl1 = CONCAT('city_part1_', v_ts);
    SET v_tbl2 = CONCAT('city_part2_', v_ts);

    SET @sql1 = CONCAT('CREATE TABLE `', v_tbl1, '` LIKE city');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE `', v_tbl2, '` LIKE city');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur_cities;
    read_loop: LOOP
        FETCH cur_cities INTO v_id, v_name;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @ins = CONCAT('INSERT INTO `', v_tbl1, '` (city_id, city_name) VALUES (?, ?)');
        ELSE
            SET @ins = CONCAT('INSERT INTO `', v_tbl2, '` (city_id, city_name) VALUES (?, ?)');
        END IF;

        SET @p_id = v_id;
        SET @p_name = v_name;
        PREPARE stmt_ins FROM @ins;
        EXECUTE stmt_ins USING @p_id, @p_name;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur_cities;

    SELECT v_tbl1 AS created_table_1, v_tbl2 AS created_table_2;
END//

-- 5. Три тригери
DROP TRIGGER IF EXISTS trg_animator_no_double_zero//
CREATE TRIGGER trg_animator_no_double_zero
BEFORE INSERT ON animator
FOR EACH ROW
BEGIN
    IF FLOOR(NEW.experience_years) > 0 AND MOD(FLOOR(NEW.experience_years), 100) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: experience_years cannot end with two zeros (00)';
    END IF;
END//

DROP TABLE IF EXISTS city_delete_log//
CREATE TABLE city_delete_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_city_id INT,
    deleted_city_name VARCHAR(100),
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)//

DROP TRIGGER IF EXISTS trg_city_after_delete_log//
CREATE TRIGGER trg_city_after_delete_log
AFTER DELETE ON city
FOR EACH ROW
BEGIN
    INSERT INTO city_delete_log (deleted_city_id, deleted_city_name)
    VALUES (OLD.city_id, OLD.city_name);
END//

DROP TRIGGER IF EXISTS trg_review_allowed_names//
CREATE TRIGGER trg_review_allowed_names
BEFORE INSERT ON animator_review
FOR EACH ROW
BEGIN
    IF NEW.author_name NOT IN ('Svitlana', 'Petro', 'Olha', 'Taras') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: author_name must be Svitlana, Petro, Olha or Taras';
    END IF;
END//

DELIMITER ;