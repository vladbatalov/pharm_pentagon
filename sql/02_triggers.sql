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
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tg_znvlp_price_guard` BEFORE INSERT ON `goods_batches` FOR EACH ROW BEGIN
    DECLARE v_status VARCHAR(30);
    DECLARE v_markup DECIMAL(5,2);
    DECLARE v_raw_price DECIMAL(10,2);

    SELECT matrix_status INTO v_status FROM goods WHERE goods_id = NEW.goods_id;

    IF NEW.retail_price IS NULL OR NEW.retail_price = 0 THEN
        SELECT markup_pct INTO v_markup
          FROM markup_matrix
         WHERE NEW.purchase_price >= price_from AND (price_to IS NULL OR NEW.purchase_price <= price_to)
         LIMIT 1;

        SET v_markup = COALESCE(v_markup, 25.00);
        IF v_status = 'ZNVLP' AND v_markup > 25.00 THEN
            SET v_markup = 25.00;
        END IF;

        SET v_raw_price = ROUND(NEW.purchase_price * (1 + v_markup / 100), 2);

        -- ЖНВЛП оставляем точной до копейки; коммерцию всегда тянем ВВЕРХ до .99
        IF v_status = 'ZNVLP' THEN
            SET NEW.retail_price = v_raw_price;
        ELSE
            SET NEW.retail_price = FLOOR(v_raw_price) + 0.99;
        END IF;
    ELSE
        IF v_status = 'ZNVLP' AND NEW.retail_price > ROUND(NEW.purchase_price * 1.25, 2) THEN
            SET NEW.retail_price = ROUND(NEW.purchase_price * 1.25, 2);
        END IF;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tg_validate_lost_demand` BEFORE INSERT ON `lost_demand_log` FOR EACH ROW BEGIN
    DECLARE v_qty INT DEFAULT 0;

    -- Проверяем наличие ТОЛЬКО физически на полке и не подтвержденных как потеряшки
    SELECT COALESCE(SUM(qty), 0) INTO v_qty
      FROM goods_batches
     WHERE store_id = NEW.store_id
       AND goods_id = NEW.goods_id
       AND batch_status = 'ON_SHELF'
       AND turnover_anomaly_flag <> 'CONFIRMED_MISSING'
       AND expiry_date >= DATE(NEW.scan_timestamp);

    -- Если товар есть на полке: не блокируем вставку (чтобы не вызвать эффект кобры),
    -- а тихо пишем маркер в sabotage_log. Ночью sp_verify_and_clean_declines пометит запись как INVALID.
    IF v_qty > 0 THEN
        INSERT INTO sabotage_log (store_id, employee_id, marker_type, details)
        VALUES (
            NEW.store_id,
            NEW.pharmacist_id,
            'FAKE_DECLINE',
            CONCAT('Фиктивный отказ по goods_id=', NEW.goods_id, ': на полке ', v_qty, ' уп. на ', NEW.scan_timestamp)
        );
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tg_pricing_roles_limit` BEFORE INSERT ON `pricing_roles` FOR EACH ROW BEGIN
    DECLARE v_local_cnt INT DEFAULT 0;

    IF NEW.role = 'LOCAL' THEN
        SELECT COUNT(*) INTO v_local_cnt
          FROM pricing_roles
         WHERE store_id = NEW.store_id AND role = 'LOCAL';

        IF v_local_cnt >= 100 THEN
            INSERT INTO sabotage_log (store_id, employee_id, marker_type, details)
            VALUES (NEW.store_id, NEW.created_by, 'PRICING_CHAOS',
                    'Попытка повесить 101-й локальный маркер ценообразования');
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Лимит 100 локальных маркеров исчерпан. Снимите неэффективные маркеры.';
        END IF;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tg_pricing_roles_limit_upd` BEFORE UPDATE ON `pricing_roles` FOR EACH ROW BEGIN
DECLARE v_local_cnt INT DEFAULT 0;
IF NEW.role = 'LOCAL' AND OLD.role <> 'LOCAL' THEN
SELECT COUNT(*) INTO v_local_cnt
FROM pricing_roles
WHERE store_id = NEW.store_id AND role = 'LOCAL';
IF v_local_cnt >= 100 THEN
INSERT INTO sabotage_log (store_id, employee_id, marker_type, details)
VALUES (NEW.store_id, NEW.created_by, 'PRICING_CHAOS',
'Попытка перевести 101-й маркер в LOCAL через UPDATE');
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Лимит 100 локальных маркеров исчерпан. Снимите неэффективные маркеры.';
END IF;
END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tg_sales_cash_rounding` BEFORE INSERT ON `sales` FOR EACH ROW BEGIN
    -- Если выбрана оплата наличными (CASH), округляем копейки до 00 в пользу покупателя
    IF NEW.payment_method = 'CASH' THEN
        SET NEW.retail_price = GREATEST(NEW.purchase_price, FLOOR(NEW.retail_price));
    END IF;
END */;;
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
