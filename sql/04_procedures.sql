USE `apteka_bober`;

-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: apteka_bober
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping routines for database 'apteka_bober'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_check_office_load` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_check_office_load`(
    IN `p_store_id` INT UNSIGNED,
    IN `p_goods_id` INT UNSIGNED,
    IN `p_qty`      INT
)
BEGIN
    DECLARE `v_need_month` DECIMAL(12,2) DEFAULT 0;
    DECLARE `v_ref_date`   DATE;

    SELECT MAX(`sale_date`) INTO `v_ref_date` FROM `sales`;

    SELECT ROUND(COALESCE(SUM(`s`.`qty`), 0) / 14 * 30, 2) INTO `v_need_month`
      FROM `sales` `s`
     WHERE `s`.`store_id` = `p_store_id`
       AND `s`.`sale_date` >= COALESCE(`v_ref_date`, CURDATE()) - INTERVAL 14 DAY
       AND `s`.`goods_id` IN (
            SELECT `p_goods_id`
            UNION
            SELECT `analog_goods_id` FROM `goods_analogs`
             WHERE `contract_goods_id` = `p_goods_id`
            UNION
            SELECT `contract_goods_id` FROM `goods_analogs`
             WHERE `analog_goods_id` = `p_goods_id`
           );

    IF `p_qty` > GREATEST(`v_need_month`, 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Прогруз заблокирован: объём превышает месячную оборачиваемость точки с учётом аналогов.';
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_check_zero_declines` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_check_zero_declines`(IN p_date DATE)
BEGIN
    INSERT INTO sabotage_log (store_id, employee_id, marker_type, details)
    SELECT st.store_id, NULL, 'ZERO_DECLINES_KCH_FALL',
           CONCAT('КЧ падает, остатков нет, отказов за 7 дней нет (на ', p_date, ')')
      FROM stores st
     WHERE st.is_active = 1
       AND DATEDIFF(p_date, st.opened_date) >= 30
       AND NOT EXISTS (
            SELECT 1 FROM lost_demand_log l
             WHERE l.store_id = st.store_id
               AND DATE(l.scan_timestamp) BETWEEN p_date - INTERVAL 7 DAY AND p_date
           )
       AND EXISTS (
            SELECT 1 FROM goods_batches b
             WHERE b.store_id = st.store_id
             GROUP BY b.store_id
            HAVING SUM(b.qty) = 0
           );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_confirm_missing_batch` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_confirm_missing_batch`(
    IN p_batch_id BIGINT UNSIGNED, 
    IN p_employee_id INT UNSIGNED
)
BEGIN
    UPDATE goods_batches 
    SET turnover_anomaly_flag = 'CONFIRMED_MISSING',
        anomaly_resolved_by = p_employee_id
    WHERE batch_id = p_batch_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_daily_minmax_recalc` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_daily_minmax_recalc`(IN p_date DATE)
BEGIN
    DECLARE v_season VARCHAR(10);

    SET v_season = CASE
        WHEN MONTH(p_date) IN (12, 1, 2) THEN 'WINTER'
        WHEN MONTH(p_date) IN (3, 4, 5)  THEN 'SPRING'
        WHEN MONTH(p_date) IN (6, 7, 8)  THEN 'SUMMER'
        ELSE 'AUTUMN'
    END;

    UPDATE goods_batches
       SET batch_status = 'ON_SHELF'
     WHERE batch_status = 'IN_TRANSIT'
       AND expected_arrival_date <= p_date;

    INSERT INTO min_max
        (store_id, goods_id, calc_date, adu,
         calc_min, calc_max, seasonal_boost, effective_min, effective_max)
    SELECT
        s.store_id,
        g.goods_id,
        p_date,
        ROUND(
            (COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
            IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1)),
            3
        ) AS adu,

        LEAST(
            CEIL(
                ((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
                 IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1)))
* (CASE WHEN g.matrix_status = 'COMMERCIAL_PRIORITY' THEN 5 ELSE 3 END)
) * IF(g.matrix_status = 'COMMERCIAL_PRIORITY' AND COALESCE(d7.lost_7d, 0) >= 10, 3, 1),
32000
) AS calc_min,
LEAST(
CEIL(
((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1)))
* (CASE WHEN g.matrix_status = 'COMMERCIAL_PRIORITY' THEN 14 ELSE 10 END)
) * IF(g.matrix_status = 'COMMERCIAL_PRIORITY' AND COALESCE(d7.lost_7d, 0) >= 10, 3, 1),
32000
) AS calc_max,
COALESCE(cs.boost_qty, 0) AS seasonal_boost,
IF(g.matrix_status IN ('ZNVLP', 'COMMERCIAL_PRIORITY'),
GREATEST(
LEAST(
CEIL(
((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1)))
* (CASE WHEN g.matrix_status = 'COMMERCIAL_PRIORITY' THEN 5 ELSE 3 END)
) * IF(g.matrix_status = 'COMMERCIAL_PRIORITY' AND COALESCE(d7.lost_7d, 0) >= 10, 3, 1),
32000
) + COALESCE(cs.boost_qty, 0),
1
),
LEAST(
CEIL(
((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1))) * 3
),
32000
) + COALESCE(cs.boost_qty, 0)
) AS effective_min,
IF(g.matrix_status IN ('ZNVLP', 'COMMERCIAL_PRIORITY'),
GREATEST(
LEAST(
CEIL(
((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1)))
* (CASE WHEN g.matrix_status = 'COMMERCIAL_PRIORITY' THEN 14 ELSE 10 END)
) * IF(g.matrix_status = 'COMMERCIAL_PRIORITY' AND COALESCE(d7.lost_7d, 0) >= 10, 3, 1),
32000
) + COALESCE(cs.boost_qty, 0),
1
),
LEAST(
CEIL(
((COALESCE(s7.sold_7d, 0) + COALESCE(d7.lost_7d, 0)) /
IF(COALESCE(stk.on_shelf_qty, 0) > 0 AND COALESCE(d7.lost_7d, 0) = 0, 7, COALESCE(s7.active_days_7d, 1))) * 10
),
32000
) + COALESCE(cs.boost_qty, 0)
) AS effective_max
FROM stores s
CROSS JOIN goods g
LEFT JOIN (
SELECT store_id, goods_id, SUM(qty) AS on_shelf_qty
FROM goods_batches
WHERE batch_status = 'ON_SHELF' AND turnover_anomaly_flag != 'CONFIRMED_MISSING'
GROUP BY store_id, goods_id
) stk ON stk.store_id = s.store_id AND stk.goods_id = g.goods_id
LEFT JOIN (
SELECT store_id, goods_id,
SUM(qty) AS sold_7d,
GREATEST(COUNT(DISTINCT sale_date), 1) AS active_days_7d
FROM sales
WHERE sale_date BETWEEN p_date - INTERVAL 7 DAY AND p_date - INTERVAL 1 DAY
GROUP BY store_id, goods_id
) s7 ON s7.store_id = s.store_id AND s7.goods_id = g.goods_id
LEFT JOIN (
-- Теперь учитываем и ручные отказы, и речевой ИИ-аудит зала (кроме городской дефектуры и некоммерческого шума)
SELECT store_id, goods_id, SUM(lost_qty) AS lost_7d
FROM v_all_valid_declines
WHERE (rejection_reason IS NULL OR rejection_reason = 'OUT_OF_STOCK')
AND DATE(scan_timestamp) BETWEEN p_date - INTERVAL 7 DAY AND p_date - INTERVAL 1 DAY
GROUP BY store_id, goods_id
) d7 ON d7.store_id = s.store_id AND d7.goods_id = g.goods_id
LEFT JOIN category_seasonality cs
ON cs.group_id = g.group_id AND cs.season = v_season
WHERE s.is_active = 1 AND g.is_active = 1
ON DUPLICATE KEY UPDATE
adu            = VALUES(adu),
calc_min       = IF(manual_override = 1, calc_min, VALUES(calc_min)),
calc_max       = IF(manual_override = 1, calc_max, VALUES(calc_max)),
seasonal_boost = IF(manual_override = 1, seasonal_boost, VALUES(seasonal_boost)),
effective_min  = IF(manual_override = 1, COALESCE(fixed_min, effective_min), VALUES(effective_min)),
effective_max  = IF(manual_override = 1, COALESCE(fixed_max, effective_max), VALUES(effective_max));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_detect_latent_shortages` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_detect_latent_shortages`(IN p_date DATE)
BEGIN
    UPDATE goods_batches b
    JOIN goods g ON g.goods_id = b.goods_id
    JOIN pharm_groups pg ON pg.group_id = g.group_id
    LEFT JOIN (
        SELECT store_id, goods_id, MAX(sale_date) AS last_sale_date
        FROM sales
        GROUP BY store_id, goods_id
    ) s ON s.store_id = b.store_id AND s.goods_id = b.goods_id
    SET b.turnover_anomaly_flag = 'SUSPECT',
        b.anomaly_detected_at = p_date
    WHERE b.qty > 0
      AND b.turnover_anomaly_flag = 'NONE' 
      AND (
          DATEDIFF(p_date, COALESCE(s.last_sale_date, b.received_at)) > 
          CASE 
              WHEN pg.shelf_life_days = 180 THEN 180 
              WHEN b.qty > (SELECT COALESCE(effective_max, 999) FROM min_max WHERE store_id=b.store_id AND goods_id=b.goods_id ORDER BY calc_date DESC LIMIT 1) THEN 120 
              ELSE 90 
          END
      );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_distribute_writeoff_penalty` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_distribute_writeoff_penalty`(
    IN p_date DATE,
    OUT p_status_msg VARCHAR(150)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 p_status_msg = MESSAGE_TEXT;
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO `penalty_distribution` (`writeoff_id`, `employee_id`, `amount`, `period`)
    SELECT `w`.`writeoff_id`,
           `e`.`employee_id`,
           ROUND((`w`.`loss_amount` * 0.50) / NULLIF(`cnt`.`staff_cnt`, 0), 2),
           DATE_FORMAT(p_date, '%Y-%m-01')
      FROM `expiry_writeoffs` `w`
      JOIN `employees` `e` ON `e`.`store_id` = `w`.`store_id`
      JOIN (
          SELECT `store_id`, COUNT(*) AS `staff_cnt`
            FROM `employees`
           WHERE `is_active` = 1 AND `position` = 'PHARMACIST'
             AND DATEDIFF(p_date, `hire_date`) >= 90
           GROUP BY `store_id`
      ) `cnt` ON `cnt`.`store_id` = `w`.`store_id`
     WHERE `w`.`penalty_distributed` = 0
       AND `e`.`is_active` = 1
       AND `e`.`position` = 'PHARMACIST'
       AND DATEDIFF(p_date, `e`.`hire_date`) >= 90;

    UPDATE `expiry_writeoffs` `w`
      JOIN (
          SELECT `store_id`, COUNT(*) AS `staff_cnt`
            FROM `employees`
           WHERE `is_active` = 1 AND `position` = 'PHARMACIST'
             AND DATEDIFF(p_date, `hire_date`) >= 90
           GROUP BY `store_id`
      ) `cnt` ON `cnt`.`store_id` = `w`.`store_id`
       SET `w`.`penalty_distributed` = 1
     WHERE `w`.`penalty_distributed` = 0 AND `cnt`.`staff_cnt` > 0;

    COMMIT;
    SET p_status_msg = 'УСПЕХ (COMMIT): Штрафы за просрочку распределены с учетом амнистии новичков.';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_expire_repricing` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_expire_repricing`(IN `p_date` DATE, OUT `p_status_msg` VARCHAR(255))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 `p_status_msg` = MESSAGE_TEXT;
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO `repricing_log` (`batch_id`, `old_price`, `new_price`, `reason`, `reprice_date`)
    SELECT `b`.`batch_id`, `b`.`retail_price`, ROUND(`b`.`retail_price` * 0.90, 2), 'EXPIRY_DISCOUNT_10_PCT', `p_date`
      FROM `goods_batches` `b`
     WHERE `b`.`batch_status` = 'ON_SHELF' AND `b`.`qty` > 0
       AND DATEDIFF(`b`.`expiry_date`, `p_date`) BETWEEN 31 AND 90
       AND NOT EXISTS (
           SELECT 1 FROM `repricing_log` `rl`
            WHERE `rl`.`batch_id` = `b`.`batch_id` AND `rl`.`reason` IN ('EXPIRY_DISCOUNT_10_PCT', 'EXPIRY_DISCOUNT_50_PCT')
       );

    UPDATE `goods_batches` `b`
       SET `b`.`retail_price` = ROUND(`b`.`retail_price` * 0.90, 2)
     WHERE `b`.`batch_status` = 'ON_SHELF' AND `b`.`qty` > 0
       AND DATEDIFF(`b`.`expiry_date`, `p_date`) BETWEEN 31 AND 90
       AND EXISTS (
           SELECT 1 FROM `repricing_log` `rl`
            WHERE `rl`.`batch_id` = `b`.`batch_id` AND `rl`.`reason` = 'EXPIRY_DISCOUNT_10_PCT' AND `rl`.`reprice_date` = `p_date`
       );

    INSERT INTO `repricing_log` (`batch_id`, `old_price`, `new_price`, `reason`, `reprice_date`)
    SELECT `b`.`batch_id`, `b`.`retail_price`, ROUND(`b`.`retail_price` * 0.50, 2), 'EXPIRY_DISCOUNT_50_PCT', `p_date`
      FROM `goods_batches` `b`
     WHERE `b`.`batch_status` = 'ON_SHELF' AND `b`.`qty` > 0
       AND DATEDIFF(`b`.`expiry_date`, `p_date`) BETWEEN 1 AND 30
       AND NOT EXISTS (
           SELECT 1 FROM `repricing_log` `rl`
            WHERE `rl`.`batch_id` = `b`.`batch_id` AND `rl`.`reason` = 'EXPIRY_DISCOUNT_50_PCT'
       );

    UPDATE `goods_batches` `b`
       SET `b`.`retail_price` = ROUND(`b`.`retail_price` * 0.50, 2)
     WHERE `b`.`batch_status` = 'ON_SHELF' AND `b`.`qty` > 0
       AND DATEDIFF(`b`.`expiry_date`, `p_date`) BETWEEN 1 AND 30
       AND EXISTS (
           SELECT 1 FROM `repricing_log` `rl`
            WHERE `rl`.`batch_id` = `b`.`batch_id` AND `rl`.`reason` = 'EXPIRY_DISCOUNT_50_PCT' AND `rl`.`reprice_date` = `p_date`
       );

    INSERT INTO `expiry_writeoffs` (`store_id`, `batch_id`, `goods_id`, `qty`, `loss_amount`, `writeoff_date`)
    SELECT `b`.`store_id`, `b`.`batch_id`, `b`.`goods_id`, `b`.`qty`, ROUND(`b`.`qty` * `b`.`purchase_price`, 2), `p_date`
      FROM `goods_batches` `b`
     WHERE `b`.`batch_status` = 'ON_SHELF' AND `b`.`qty` > 0 AND `b`.`expiry_date` <= `p_date`;

    UPDATE `goods_batches`
       SET `batch_status` = 'EXPIRED'
     WHERE `batch_status` = 'ON_SHELF' AND `qty` > 0 AND `expiry_date` <= `p_date`;

    COMMIT;
    SET `p_status_msg` = 'УСПЕХ (COMMIT): Уценка сроков (-10% / -50%) и списание просрочки выполнены.';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_get_personal_offers` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_get_personal_offers`(
    IN `p_store_id`         INT UNSIGNED,
    IN `p_card_id`          BIGINT UNSIGNED,
    IN `p_trigger_goods_id` INT UNSIGNED
)
BEGIN
    DECLARE `v_ref_date` DATE;
    SELECT MAX(`sale_date`) INTO `v_ref_date` FROM `sales`;

    SELECT
        `pr`.`promo_type`,
        `g_offer`.`goods_name` AS `offer_name`,
        MAX(`b`.`retail_price`) AS `price_before_rub`,
        ROUND(MAX(`b`.`retail_price`) * (1 - `pr`.`discount_pct` / 100), 2) AS `price_after_rub`,
        ROUND(MAX(`b`.`retail_price`) * (`pr`.`discount_pct` / 100), 2) AS `benefit_rub`,
        `pr`.`discount_pct` AS `discount_pct`
      FROM `promo_rules` `pr`
      JOIN `goods` `g_offer` ON `g_offer`.`goods_id` = `pr`.`offer_goods_id`
      JOIN `goods_batches` `b` ON `b`.`goods_id` = `pr`.`offer_goods_id`
                              AND `b`.`store_id` = `p_store_id`
                              AND `b`.`qty` > 0
                              AND `b`.`batch_status` = 'ON_SHELF'
                              AND `b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING'
     WHERE `pr`.`trigger_goods_id` = `p_trigger_goods_id`
       AND `pr`.`is_active` = 1
       AND (`p_card_id` IS NULL OR NOT EXISTS (
            SELECT 1 FROM `sales` `s`
             WHERE `s`.`card_id` = `p_card_id`
               AND `s`.`goods_id` = `pr`.`offer_goods_id`
               AND `s`.`sale_date` >= COALESCE(`v_ref_date`, CURDATE()) - INTERVAL 14 DAY
       ))
       AND ROUND(`b`.`retail_price` * (1 - `pr`.`discount_pct` / 100), 2) >=
           CASE
               WHEN `g_offer`.`matrix_status` = 'ZNVLP' THEN `b`.`purchase_price`
               ELSE ROUND(`b`.`purchase_price` * (1 + `pr`.`min_markup_guard` / 100), 2)
           END
     GROUP BY `pr`.`rule_id`, `pr`.`promo_type`, `g_offer`.`goods_name`, `pr`.`discount_pct`
     ORDER BY `benefit_rub` DESC
     LIMIT 3;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_motivation_close_month` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_motivation_close_month`(IN p_period DATE)
BEGIN
    INSERT INTO motivation_log
        (store_id, period, liquid_share_pct, liquid_growth_pp,
         def_share_pct, def_multiplier, kpi_adjust_pct)
    SELECT
        q.store_id,
        p_period,
        q.liquid_pct,
        ROUND(q.liquid_pct - COALESCE(prev.liquid_share_pct, q.liquid_pct), 2) AS growth_pp,
        COALESCE(defs.def_share, 0) AS def_share_pct,
        ROUND(CASE
            WHEN COALESCE(defs.def_share, 0) <= 2  THEN 1.00
            WHEN COALESCE(defs.def_share, 0) >= 10 THEN 0.00
            ELSE 1.00 - (defs.def_share - 2) / 8
        END, 2) AS def_multiplier,
        ROUND(
          CASE
            WHEN q.liquid_pct > 65.00 THEN
                 LEAST(q.liquid_pct - 65.00, 10.00)
                 * CASE
                     WHEN COALESCE(defs.def_share, 0) <= 2  THEN 1.00
                     WHEN COALESCE(defs.def_share, 0) >= 10 THEN 0.00
                     ELSE 1.00 - (defs.def_share - 2) / 8
                   END
            WHEN PERIOD_DIFF(DATE_FORMAT(LAST_DAY(p_period), '%Y%m'),
                             DATE_FORMAT(st.opened_date, '%Y%m')) <= 3
                 THEN 0.00
            WHEN q.liquid_pct < 65.00 THEN
                 CASE
                   WHEN q.liquid_pct - COALESCE(prev.liquid_share_pct, q.liquid_pct) > 2.00
                        THEN 0.00
                   ELSE GREATEST(q.liquid_pct - 65.00, -10.00)
                 END
            ELSE 0.00
          END, 2) AS kpi_adjust_pct
      FROM v_stock_quality q
      JOIN stores st ON st.store_id = q.store_id
      LEFT JOIN motivation_log prev
             ON prev.store_id = q.store_id
            AND prev.period = p_period - INTERVAL 1 MONTH
      LEFT JOIN (
            SELECT lp.store_id,
                   ROUND(SUM(lp.lost_margin)
                         / NULLIF(TO_tab.to_sum + SUM(lp.lost_margin), 0) * 100, 2) AS def_share
              FROM lost_profit_log lp
              JOIN (
                    SELECT store_id, SUM(qty * retail_price) AS to_sum
                      FROM sales
                     WHERE sale_date BETWEEN p_period AND LAST_DAY(p_period)
                     GROUP BY store_id
                   ) TO_tab ON TO_tab.store_id = lp.store_id
             WHERE lp.calc_date BETWEEN p_period AND LAST_DAY(p_period)
               AND lp.reason_code <> 'EXPIRED_WRITEOFF' -- Исключаем просрочку из доли дефектуры
             GROUP BY lp.store_id, TO_tab.to_sum
           ) defs ON defs.store_id = q.store_id
    ON DUPLICATE KEY UPDATE
        liquid_share_pct = VALUES(liquid_share_pct),
        liquid_growth_pp = VALUES(liquid_growth_pp),
        def_share_pct    = VALUES(def_share_pct),
        def_multiplier   = VALUES(def_multiplier),
        kpi_adjust_pct   = VALUES(kpi_adjust_pct);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_night_repricing` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_night_repricing`(
    IN p_date DATE,
    OUT p_status_msg VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_msg = 'КРИТИЧЕСКИЙ СБОЙ: Переоценка ценников отменена (ROLLBACK).';
    END;

    START TRANSACTION;

    INSERT INTO repricing_log (batch_id, old_price, new_price, reprice_date, reason)
    SELECT b.batch_id, b.retail_price,
           CASE
               WHEN g.matrix_status = 'ZNVLP' THEN ROUND(b.purchase_price * (1 + LEAST(m.markup_pct, 25.00) / 100), 2)
               ELSE FLOOR(ROUND(b.purchase_price * (1 + m.markup_pct / 100), 2)) + 0.99
           END,
           p_date, 'MATRIX_RECALC_SMART_99'
      FROM goods_batches b
      JOIN goods g ON g.goods_id = b.goods_id
      JOIN markup_matrix m
        ON b.purchase_price >= m.price_from AND (m.price_to IS NULL OR b.purchase_price <= m.price_to)
     WHERE b.qty > 0 AND b.min_reprice_down = 10.00;

    UPDATE goods_batches b
      JOIN goods g ON g.goods_id = b.goods_id
      JOIN markup_matrix m
        ON b.purchase_price >= m.price_from AND (m.price_to IS NULL OR b.purchase_price <= m.price_to)
       SET b.retail_price = CASE
               WHEN g.matrix_status = 'ZNVLP' THEN ROUND(b.purchase_price * (1 + LEAST(m.markup_pct, 25.00) / 100), 2)
               ELSE FLOOR(ROUND(b.purchase_price * (1 + m.markup_pct / 100), 2)) + 0.99
           END
     WHERE b.qty > 0 AND b.min_reprice_down = 10.00;

    COMMIT;
    SET p_status_msg = 'УСПЕХ (COMMIT): ЖНВЛП по точной цене, коммерция округлена ВВЕРХ до .99.';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_process_inventory_audit` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_process_inventory_audit`(
    IN `p_batch_id` BIGINT UNSIGNED,
    IN `p_actual_qty` INT,
    IN `p_audit_date` DATE
)
BEGIN
    DECLARE v_verify_id BIGINT UNSIGNED;
    DECLARE v_store_id INT UNSIGNED;
    DECLARE v_goods_id INT UNSIGNED;
    DECLARE v_emp_id INT UNSIGNED;
    DECLARE v_book_qty INT;
    DECLARE v_ver_date DATE;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_cover_transfer_qty INT DEFAULT 0;
    DECLARE v_clean_actual_qty INT;
    DECLARE v_shortage INT;
    DECLARE v_loss DECIMAL(12,2);
    DECLARE v_writeoff_id BIGINT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT store_id, goods_id, qty, purchase_price
      INTO v_store_id, v_goods_id, v_book_qty, v_price
      FROM goods_batches
     WHERE batch_id = p_batch_id
     FOR UPDATE;

    SELECT verify_id, employee_id, verified_at
      INTO v_verify_id, v_emp_id, v_ver_date
      FROM batch_verification_log
     WHERE batch_id = p_batch_id
       AND action_type = 'FOUND_ON_SHELF'
       AND audit_status = 'PENDING_AUDIT'
     ORDER BY verified_at DESC
     LIMIT 1
     FOR UPDATE;

    IF v_verify_id IS NOT NULL THEN
        SELECT COALESCE(SUM(qty), 0) INTO v_cover_transfer_qty
          FROM transfers
         WHERE recipient_store_id = v_store_id
           AND goods_id = v_goods_id
           AND status IN ('ACCEPTED', 'IN_TRANSIT')
           AND DATE(shipped_at) BETWEEN p_audit_date - INTERVAL 7 DAY AND p_audit_date;

        SET v_clean_actual_qty = GREATEST(p_actual_qty - v_cover_transfer_qty, 0);
        SET v_shortage = GREATEST(v_book_qty - v_clean_actual_qty, 0);

        IF v_shortage > 0 THEN
            SET v_loss = ROUND(v_shortage * v_price, 2);

            UPDATE batch_verification_log
               SET audit_status = 'DISCREPANCY_CAUGHT',
                   audit_date = p_audit_date,
                   actual_audit_qty = v_clean_actual_qty
             WHERE verify_id = v_verify_id;

            INSERT INTO sabotage_log (store_id, employee_id, marker_type, details, created_at)
            VALUES (
                v_store_id,
                v_emp_id,
                'FALSE_STOCK_CONFIRMATION',
                CONCAT('Ревизия от ', p_audit_date, ': недостача ', v_shortage,
                       ' уп. (убыток ', v_loss, ' руб.',
                       IF(v_cover_transfer_qty > 0, CONCAT(', отсечено прикрытие перемещением: ', v_cover_transfer_qty, ' уп.'), ''),
                       '). Заведующая подтвердила наличие ', v_ver_date),
                p_audit_date
            );

            INSERT INTO expiry_writeoffs (store_id, batch_id, goods_id, qty, writeoff_reason, loss_amount, writeoff_date, penalty_distributed)
            VALUES (v_store_id, p_batch_id, v_goods_id, v_shortage, 'AUDIT_FRAUD', v_loss, p_audit_date, 1);

            SET v_writeoff_id = LAST_INSERT_ID();

            INSERT INTO penalty_distribution (writeoff_id, employee_id, amount, period)
            VALUES (v_writeoff_id, v_emp_id, v_loss, DATE_FORMAT(p_audit_date, '%Y-%m-01'));

            UPDATE goods_batches
               SET qty = v_clean_actual_qty,
                   turnover_anomaly_flag = 'CONFIRMED_MISSING'
             WHERE batch_id = p_batch_id;
        ELSE
            UPDATE batch_verification_log
               SET audit_status = 'VERIFIED_OK',
                   audit_date = p_audit_date,
                   actual_audit_qty = v_clean_actual_qty
             WHERE verify_id = v_verify_id;
        END IF;
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_process_transfer_returns` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_process_transfer_returns`(IN p_date DATE)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    INSERT INTO `goods_batches`
        (`store_id`, `goods_id`, `qty`, `purchase_price`, `retail_price`, `vat_pct`, `expiry_date`, `purchase_type`, `batch_status`, `is_returned_dead`, `received_at`)
    SELECT `t`.`donor_store_id`, `t`.`goods_id`, `t`.`qty`, `b`.`purchase_price`, `b`.`retail_price`, `b`.`vat_pct`, `b`.`expiry_date`, `b`.`purchase_type`, 'ON_SHELF', 1, p_date
      FROM `transfers` `t`
      JOIN `goods_batches` `b` ON `b`.`batch_id` = `t`.`batch_id`
      JOIN `goods` `g` ON `g`.`goods_id` = `t`.`goods_id`
      JOIN `pharm_groups` `pg` ON `pg`.`group_id` = `g`.`group_id`
     WHERE `t`.`status` = 'ACCEPTED'
       AND DATEDIFF(p_date, DATE(`t`.`accepted_at`)) > `pg`.`shelf_life_days`
       AND NOT EXISTS (
           SELECT 1 FROM `sales` `s`
            WHERE `s`.`store_id` = `t`.`recipient_store_id`
              AND `s`.`goods_id` = `t`.`goods_id`
              AND `s`.`sale_date` >= DATE(`t`.`accepted_at`)
       );

    UPDATE `transfers` `t`
      JOIN `goods` `g` ON `g`.`goods_id` = `t`.`goods_id`
      JOIN `pharm_groups` `pg` ON `pg`.`group_id` = `g`.`group_id`
       SET `t`.`status` = 'RETURNED_DEAD'
     WHERE `t`.`status` = 'ACCEPTED'
       AND DATEDIFF(p_date, DATE(`t`.`accepted_at`)) > `pg`.`shelf_life_days`
       AND NOT EXISTS (
           SELECT 1 FROM `sales` `s`
            WHERE `s`.`store_id` = `t`.`recipient_store_id`
              AND `s`.`goods_id` = `t`.`goods_id`
              AND `s`.`sale_date` >= DATE(`t`.`accepted_at`)
       );

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resolve_suspect_batch` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_resolve_suspect_batch`(
    IN `p_batch_id` BIGINT UNSIGNED,
    IN `p_employee_id` INT UNSIGNED,
    IN `p_action` VARCHAR(20),
    IN `p_date` DATE
)
BEGIN
    DECLARE v_store_id INT UNSIGNED;
    DECLARE v_goods_id INT UNSIGNED;
    DECLARE v_qty INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT `store_id`, `goods_id`, `qty`
      INTO v_store_id, v_goods_id, v_qty
      FROM `goods_batches`
     WHERE `batch_id` = p_batch_id
     FOR UPDATE;

    IF v_store_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Партия с указанным batch_id не найдена.';
    END IF;

    IF p_action = 'MISSING' THEN
        UPDATE `goods_batches`
           SET `turnover_anomaly_flag` = 'CONFIRMED_MISSING',
               `anomaly_resolved_by` = p_employee_id
         WHERE `batch_id` = p_batch_id;

        INSERT INTO `batch_verification_log` (`store_id`, `batch_id`, `goods_id`, `employee_id`, `action_type`, `verified_qty`, `verified_at`, `audit_status`)
        VALUES (v_store_id, p_batch_id, v_goods_id, p_employee_id, 'CONFIRMED_MISSING', v_qty, p_date, 'VERIFIED_OK');
    ELSE
        UPDATE `goods_batches`
           SET `turnover_anomaly_flag` = 'NONE',
               `anomaly_detected_at` = p_date,
               `anomaly_resolved_by` = p_employee_id
         WHERE `batch_id` = p_batch_id;

        INSERT INTO `batch_verification_log` (`store_id`, `batch_id`, `goods_id`, `employee_id`, `action_type`, `verified_qty`, `verified_at`, `audit_status`)
        VALUES (v_store_id, p_batch_id, v_goods_id, p_employee_id, 'FOUND_ON_SHELF', v_qty, p_date, 'PENDING_AUDIT');
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_verify_and_clean_declines` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_verify_and_clean_declines`(IN `p_date` DATE, OUT `p_status_msg` VARCHAR(255))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 `p_status_msg` = MESSAGE_TEXT;
        ROLLBACK;
    END;

    START TRANSACTION;

    -- 1. Определяем разрыв в пути (на полке 0, но товар уже едет в машине)
    UPDATE `lost_demand_log` `d`
    INNER JOIN (
        SELECT `store_id`, `goods_id`, SUM(`qty`) AS `transit_qty`
          FROM `goods_batches`
         WHERE `batch_status` = 'IN_TRANSIT'
         GROUP BY `store_id`, `goods_id`
    ) `t` ON `t`.`store_id` = `d`.`store_id` AND `t`.`goods_id` = `d`.`goods_id`
    LEFT JOIN (
        SELECT `store_id`, `goods_id`, SUM(`qty`) AS `on_shelf_qty`
          FROM `goods_batches`
         WHERE `batch_status` = 'ON_SHELF' AND `turnover_anomaly_flag` <> 'CONFIRMED_MISSING'
         GROUP BY `store_id`, `goods_id`
    ) `s` ON `s`.`store_id` = `d`.`store_id` AND `s`.`goods_id` = `d`.`goods_id`
       SET `d`.`defectura_type` = 'IN_TRANSIT_GAP'
     WHERE `d`.`validation_status` = 'PENDING'
       AND COALESCE(`s`.`on_shelf_qty`, 0) = 0
       AND `t`.`transit_qty` > 0;

    -- 2. Фиксируем фиктивные отказы (товар реально лежал на полке)
    INSERT INTO `sabotage_log` (`store_id`, `employee_id`, `marker_type`, `details`)
    SELECT `d`.`store_id`, `d`.`pharmacist_id`, 'FAKE_DECLINE',
           CONCAT('Аудит на ', `p_date`, ': фиктивный отказ goods_id=', `d`.`goods_id`, ', на полке=', `b`.`on_shelf_qty`)
      FROM `lost_demand_log` `d`
     INNER JOIN (
        SELECT `store_id`, `goods_id`, SUM(`qty`) AS `on_shelf_qty`
          FROM `goods_batches`
         WHERE `batch_status` = 'ON_SHELF' AND `turnover_anomaly_flag` <> 'CONFIRMED_MISSING'
         GROUP BY `store_id`, `goods_id`
    ) `b` ON `b`.`store_id` = `d`.`store_id` AND `b`.`goods_id` = `d`.`goods_id`
     WHERE `d`.`validation_status` = 'PENDING'
       AND `b`.`on_shelf_qty` > 0;

    UPDATE `lost_demand_log` `d`
     INNER JOIN (
        SELECT `store_id`, `goods_id`, SUM(`qty`) AS `on_shelf_qty`
          FROM `goods_batches`
         WHERE `batch_status` = 'ON_SHELF' AND `turnover_anomaly_flag` <> 'CONFIRMED_MISSING'
         GROUP BY `store_id`, `goods_id`
    ) `b` ON `b`.`store_id` = `d`.`store_id` AND `b`.`goods_id` = `d`.`goods_id`
       SET `d`.`validation_status` = 'INVALID'
     WHERE `d`.`validation_status` = 'PENDING'
       AND `b`.`on_shelf_qty` > 0;

    -- 3. Считаем упущенную выгоду по каскаду: 1) последняя партия аптеки -> 2) последняя партия по сети -> 3) 0.00
    INSERT INTO `lost_profit_log`
        (`store_id`, `goods_id`, `contract_goods_id`, `analog_goods_id`, `calc_date`,
         `lost_qty`, `lost_revenue`, `lost_margin`, `reason_code`, `defectura_type`)
    SELECT `d`.`store_id`,
           `d`.`goods_id`,
           `d`.`goods_id`,
           `d`.`goods_id`,
           `p_date`,
           SUM(`d`.`lost_qty`),
           ROUND(SUM(`d`.`lost_qty` * COALESCE(`pr_store`.`retail_price`, `pr_net`.`retail_price`, 0.00)), 2),
           ROUND(SUM(
               CASE
                   WHEN `d`.`defectura_type` = 'CITY_DEFECTURA' THEN 0.00
                   ELSE `d`.`lost_qty` * GREATEST(
                       (COALESCE(`pr_store`.`retail_price`, `pr_net`.`retail_price`, 0.00)
                        - COALESCE(`pr_store`.`purchase_price`, `pr_net`.`purchase_price`, 0.00))
                       + (COALESCE(`pr_store`.`purchase_price`, `pr_net`.`purchase_price`, 0.00) * (`g`.`marketing_bonus_pct` / 100)),
                       0.00
                   )
               END
           ), 2),
           'REAL_DEFECTURA',
           MAX(`d`.`defectura_type`)
      FROM `lost_demand_log` `d`
     INNER JOIN `goods` `g` ON `g`.`goods_id` = `d`.`goods_id`
      LEFT JOIN (
          SELECT `b1`.`store_id`, `b1`.`goods_id`,
                 MAX(`b1`.`purchase_price`) AS `purchase_price`,
                 MAX(`b1`.`retail_price`) AS `retail_price`
            FROM `goods_batches` `b1`
           INNER JOIN (
               SELECT `store_id`, `goods_id`, MAX(`batch_id`) AS `max_id`
                 FROM `goods_batches`
                GROUP BY `store_id`, `goods_id`
           ) `b2` ON `b1`.`batch_id` = `b2`.`max_id`
           GROUP BY `b1`.`store_id`, `b1`.`goods_id`
      ) `pr_store` ON `pr_store`.`store_id` = `d`.`store_id` AND `pr_store`.`goods_id` = `d`.`goods_id`
      LEFT JOIN (
          SELECT `b1`.`goods_id`,
                 MAX(`b1`.`purchase_price`) AS `purchase_price`,
                 MAX(`b1`.`retail_price`) AS `retail_price`
            FROM `goods_batches` `b1`
           INNER JOIN (
               SELECT `goods_id`, MAX(`batch_id`) AS `max_id`
                 FROM `goods_batches`
                GROUP BY `goods_id`
           ) `b2` ON `b1`.`batch_id` = `b2`.`max_id`
           GROUP BY `b1`.`goods_id`
      ) `pr_net` ON `pr_net`.`goods_id` = `d`.`goods_id`
     WHERE `d`.`validation_status` = 'PENDING'
     GROUP BY `d`.`store_id`, `d`.`goods_id`
    ON DUPLICATE KEY UPDATE
        `lost_qty`     = `lost_profit_log`.`lost_qty` + VALUES(`lost_qty`),
        `lost_revenue` = `lost_profit_log`.`lost_revenue` + VALUES(`lost_revenue`),
        `lost_margin`  = `lost_profit_log`.`lost_margin` + VALUES(`lost_margin`),
        `reason_code`  = 'REAL_DEFECTURA';

    UPDATE `lost_demand_log`
       SET `validation_status` = 'VALID'
     WHERE `validation_status` = 'PENDING';

    -- 4. Расчет каннибализации дешевыми аналогами за день (с защитой от самосвязи в справочнике)
    INSERT INTO `lost_profit_log`
        (`store_id`, `goods_id`, `contract_goods_id`, `analog_goods_id`, `calc_date`,
         `lost_qty`, `lost_revenue`, `lost_margin`, `reason_code`)
    SELECT `s`.`store_id`,
           `ga`.`contract_goods_id`,
           `ga`.`contract_goods_id`,
           `s`.`goods_id`,
           `p_date`,
           SUM(`s`.`qty`),
           ROUND(SUM(`s`.`qty` * COALESCE(`cp`.`retail_price`, `s`.`retail_price`)), 2),
           ROUND(SUM(`s`.`qty` * GREATEST(
               (COALESCE(`cp`.`retail_price` - `cp`.`purchase_price`, 0)
                + COALESCE(`cp`.`purchase_price`, 0) * (`cg`.`marketing_bonus_pct` / 100))
               - ((`s`.`retail_price` - `s`.`purchase_price`)
                + `s`.`purchase_price` * (`ag`.`marketing_bonus_pct` / 100)),
               0
           )), 2) AS `calc_lost_margin`,
           'ANALOG_CANNIBALIZATION'
      FROM `sales` `s`
     INNER JOIN `goods_analogs` `ga` ON `ga`.`analog_goods_id` = `s`.`goods_id`
     INNER JOIN `goods` `cg` ON `cg`.`goods_id` = `ga`.`contract_goods_id`
     INNER JOIN `goods` `ag` ON `ag`.`goods_id` = `s`.`goods_id`
      LEFT JOIN (
          SELECT `b1`.`goods_id`,
                 MAX(`b1`.`purchase_price`) AS `purchase_price`,
                 MAX(`b1`.`retail_price`) AS `retail_price`
            FROM `goods_batches` `b1`
           INNER JOIN (
               SELECT `goods_id`, MAX(`batch_id`) AS `max_id`
                 FROM `goods_batches`
                GROUP BY `goods_id`
           ) `b2` ON `b1`.`batch_id` = `b2`.`max_id`
           GROUP BY `b1`.`goods_id`
      ) `cp` ON `cp`.`goods_id` = `ga`.`contract_goods_id`
     WHERE `s`.`sale_date` = `p_date`
       AND `ga`.`contract_goods_id` <> `ga`.`analog_goods_id`
     GROUP BY `s`.`store_id`, `ga`.`contract_goods_id`, `s`.`goods_id`
    HAVING `calc_lost_margin` > 0
    ON DUPLICATE KEY UPDATE
        `lost_qty`     = VALUES(`lost_qty`),
        `lost_revenue` = VALUES(`lost_revenue`),
        `lost_margin`  = VALUES(`lost_margin`);

    COMMIT;
    SET `p_status_msg` = 'УСПЕХ (COMMIT): Дефектура и каннибализация рассчитаны по реальным закупочным ценам.';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_viability_recalc` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `sp_viability_recalc`(IN p_date DATE)
BEGIN
DECLARE v_month_start DATE;
DECLARE v_prev_start DATE;
DECLARE v_days_passed INT;
DECLARE v_days_total INT;
SET v_month_start = DATE_FORMAT(p_date, '%Y-%m-01');
SET v_prev_start  = v_month_start - INTERVAL 1 MONTH;
SET v_days_passed = DAYOFMONTH(p_date);
SET v_days_total  = DAYOFMONTH(LAST_DAY(p_date));
INSERT INTO dm_business_viability
(store_id, snapshot_date,
to_past, margin_past_rub, plan_exec_past_pct,
to_current, margin_current_rub, upch, sch,
tz_rub, liquid_share_pct, surplus_share_pct,
bad_stock_share_pct, expiring_share_pct,
lost_profit_rub, to_forecast, plan_gap_pct,
viability_marker, marker_comment)
SELECT
st.store_id,
p_date,
COALESCE(past.to_past, 0),
COALESCE(past.margin_past, 0),
ROUND((COALESCE(past.to_past, 0) / NULLIF(COALESCE(fc_past.plan_to, fc.plan_to), 0)) * 100, 2),
COALESCE(cur.to_cur, 0),
COALESCE(cur.margin_cur, 0),
COALESCE(cur.upch, 0),
COALESCE(cur.sch, 0),
COALESCE(q.tz_rub_net, 0),
COALESCE(q.liquid_pct, 0),
COALESCE(q.surplus_pct, 0),
COALESCE(q.bad_pct, 0),
COALESCE(q.expiring_pct, 0),
COALESCE(lp.lost_margin_sum, 0),
ROUND(IF(v_days_passed < 5, COALESCE(fc.plan_to, 0), (COALESCE(cur.to_cur, 0) / v_days_passed) * v_days_total), 2),
ROUND(IF(v_days_passed < 5, 100.00, (((COALESCE(cur.to_cur, 0) / v_days_passed) * v_days_total) / NULLIF(fc.plan_to, 0)) * 100), 2),
CASE
WHEN DATEDIFF(p_date, st.opened_date) < 30 THEN 'INCUBATION'
WHEN COALESCE(lp.lost_margin_sum, 0) > COALESCE(cur.to_cur, 0) * 0.15
AND COALESCE(cur.margin_cur, 0) < (COALESCE(fc.rent_cost, 0) + COALESCE(fc.fot_cost, 0)) THEN 'CLOSURE'
WHEN ROUND(IF(v_days_passed < 5, 100.00, (((COALESCE(cur.to_cur, 0) / v_days_passed) * v_days_total) / NULLIF(fc.plan_to, 0)) * 100), 2) > 95
AND COALESCE(q.liquid_pct, 0) >= 65 THEN 'RENTABLE'
ELSE 'RISK_ZONE'
END,
CASE
WHEN DATEDIFF(p_date, st.opened_date) < 30 THEN 'Стадия раскачки нового объекта, санкции к KPI заблокированы'
WHEN COALESCE(lp.lost_margin_sum, 0) > COALESCE(cur.to_cur, 0) * 0.15 THEN 'Логистика уничтожает точку: упущенная выгода > 15% ТО'
ELSE NULL
END
FROM stores st
LEFT JOIN pharmacy_fixed_costs fc
ON fc.store_id = st.store_id AND fc.period = v_month_start
LEFT JOIN pharmacy_fixed_costs fc_past
ON fc_past.store_id = st.store_id AND fc_past.period = v_prev_start
LEFT JOIN (
SELECT store_id,
SUM(qty * retail_price) AS to_past,
SUM(qty * (retail_price - purchase_price)) AS margin_past
FROM sales
WHERE sale_date >= v_prev_start
AND sale_date < v_month_start
GROUP BY store_id
) past ON past.store_id = st.store_id
LEFT JOIN (
SELECT store_id,
SUM(qty * retail_price) AS to_cur,
SUM(qty * (retail_price - purchase_price)) AS margin_cur,
ROUND(SUM(qty) / NULLIF(COUNT(DISTINCT sale_datetime), 0), 2) AS upch,
ROUND(SUM(qty * retail_price) / NULLIF(COUNT(DISTINCT sale_datetime), 0), 2) AS sch
FROM sales
WHERE sale_date BETWEEN v_month_start AND p_date
GROUP BY store_id
) cur ON cur.store_id = st.store_id
LEFT JOIN v_stock_quality q ON q.store_id = st.store_id
LEFT JOIN (
SELECT store_id, SUM(lost_margin) AS lost_margin_sum
FROM lost_profit_log
WHERE calc_date BETWEEN v_month_start AND p_date
AND reason_code IN ('REAL_DEFECTURA', 'ANALOG_CANNIBALIZATION')
GROUP BY store_id
) lp ON lp.store_id = st.store_id
WHERE st.is_active = 1
ON DUPLICATE KEY UPDATE
to_past = VALUES(to_past), margin_past_rub = VALUES(margin_past_rub), plan_exec_past_pct = VALUES(plan_exec_past_pct),
to_current = VALUES(to_current), margin_current_rub = VALUES(margin_current_rub), upch = VALUES(upch), sch = VALUES(sch),
tz_rub = VALUES(tz_rub), liquid_share_pct = VALUES(liquid_share_pct), surplus_share_pct = VALUES(surplus_share_pct),
bad_stock_share_pct = VALUES(bad_stock_share_pct), expiring_share_pct = VALUES(expiring_share_pct),
lost_profit_rub = VALUES(lost_profit_rub), to_forecast = VALUES(to_forecast), plan_gap_pct = VALUES(plan_gap_pct),
viability_marker = VALUES(viability_marker), marker_comment = VALUES(marker_comment);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 10:33:57
