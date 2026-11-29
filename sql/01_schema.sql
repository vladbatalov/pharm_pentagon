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
-- Table structure for table `ai_demand_log`
--

DROP TABLE IF EXISTS `ai_demand_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_demand_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `scan_timestamp` datetime NOT NULL,
  `lost_qty` int NOT NULL DEFAULT '1',
  `rejection_reason` enum('OUT_OF_STOCK','PRICE','QUEUE','INCOMPETENCE','UNKNOWN') COLLATE utf8mb4_unicode_ci DEFAULT 'UNKNOWN',
  `raw_audio_text` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Расшифровка фразы',
  `ai_confidence` decimal(4,2) DEFAULT '1.00',
  `is_converted_to_sale` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fk_ai_store` (`store_id`),
  KEY `fk_ai_goods` (`goods_id`),
  CONSTRAINT `fk_ai_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_ai_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1141 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `ai_omni_audit_log`
--

DROP TABLE IF EXISTS `ai_omni_audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_omni_audit_log` (
  `audit_id` int unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `employee_id` int unsigned DEFAULT NULL,
  `goods_id` int unsigned DEFAULT NULL,
  `log_timestamp` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `audit_reason` enum('PRICE_OBJECTION','QUEUE_PEAK','LOW_UX_SKILLS','DEFECTURA','NO_RECIPE','NON_COMMERCIAL') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `raw_ai_transcript` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT 'Что услышал/увидел ИИ у кассы',
  PRIMARY KEY (`audit_id`),
  KEY `fk_ai_audit_stores` (`store_id`),
  KEY `fk_ai_audit_employees` (`employee_id`),
  CONSTRAINT `fk_ai_audit_employees` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `fk_ai_audit_stores` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=497 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Лог ИИ-фиксации событий в торговом зале';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `batch_verification_log`
--

DROP TABLE IF EXISTS `batch_verification_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `batch_verification_log` (
  `verify_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `batch_id` bigint unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `employee_id` int unsigned NOT NULL COMMENT 'Кто проводил проверку (заведующая)',
  `action_type` enum('FOUND_ON_SHELF','CONFIRMED_MISSING') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `verified_qty` int NOT NULL COMMENT 'Сколько упаковок числилось при проверке',
  `verified_at` date NOT NULL,
  `audit_status` enum('PENDING_AUDIT','VERIFIED_OK','DISCREPANCY_CAUGHT') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING_AUDIT',
  `audit_date` date DEFAULT NULL COMMENT 'Дата годовой/внеплановой ревизии',
  `actual_audit_qty` int DEFAULT NULL COMMENT 'Фактический остаток на ревизии',
  `shortage_qty` int GENERATED ALWAYS AS (greatest((`verified_qty` - coalesce(`actual_audit_qty`,`verified_qty`)),0)) STORED,
  PRIMARY KEY (`verify_id`),
  KEY `idx_bvl_store_date` (`store_id`,`verified_at`),
  KEY `fk_bvl_batch` (`batch_id`),
  KEY `fk_bvl_emp` (`employee_id`),
  CONSTRAINT `fk_bvl_batch` FOREIGN KEY (`batch_id`) REFERENCES `goods_batches` (`batch_id`),
  CONSTRAINT `fk_bvl_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `fk_bvl_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Журнал проверок зависших партий и встречного аудита ревизий';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bonus_cards`
--

DROP TABLE IF EXISTS `bonus_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bonus_cards` (
  `card_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `card_number` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `holder_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issued_at` date NOT NULL,
  PRIMARY KEY (`card_id`),
  UNIQUE KEY `uq_card_number` (`card_number`)
) ENGINE=InnoDB AUTO_INCREMENT=13851 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `category_seasonality`
--

DROP TABLE IF EXISTS `category_seasonality`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `category_seasonality` (
  `group_id` int unsigned NOT NULL,
  `season` enum('WINTER','SPRING','SUMMER','AUTUMN') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `boost_qty` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`group_id`,`season`),
  CONSTRAINT `fk_season_group` FOREIGN KEY (`group_id`) REFERENCES `pharm_groups` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clinical_bundle_items`
--

DROP TABLE IF EXISTS `clinical_bundle_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinical_bundle_items` (
  `bundle_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  PRIMARY KEY (`bundle_id`,`goods_id`),
  KEY `fk_cbi_goods` (`goods_id`),
  CONSTRAINT `fk_cbi_bundle` FOREIGN KEY (`bundle_id`) REFERENCES `clinical_bundles` (`bundle_id`),
  CONSTRAINT `fk_cbi_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `clinical_bundles`
--

DROP TABLE IF EXISTS `clinical_bundles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinical_bundles` (
  `bundle_id` int unsigned NOT NULL AUTO_INCREMENT,
  `bundle_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'нозология / название комплекса',
  PRIMARY KEY (`bundle_id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `competitor_prices`
--

DROP TABLE IF EXISTS `competitor_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `competitor_prices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL COMMENT 'наша аптека, рядом с которой конкурент',
  `goods_id` int unsigned NOT NULL,
  `competitor_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `comp_price` decimal(10,2) NOT NULL,
  `price_date` date NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_comp` (`store_id`,`goods_id`,`competitor_name`,`price_date`)
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `dm_business_viability`
--

DROP TABLE IF EXISTS `dm_business_viability`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dm_business_viability` (
  `store_id` int unsigned NOT NULL,
  `snapshot_date` date NOT NULL,
  `to_past` decimal(14,2) DEFAULT '0.00',
  `margin_past_rub` decimal(14,2) DEFAULT '0.00',
  `plan_exec_past_pct` decimal(7,2) DEFAULT '0.00',
  `to_current` decimal(14,2) DEFAULT '0.00',
  `margin_current_rub` decimal(14,2) DEFAULT '0.00',
  `upch` decimal(6,2) DEFAULT '0.00' COMMENT 'упаковок в чеке',
  `sch` decimal(10,2) DEFAULT '0.00' COMMENT 'средний чек, руб',
  `tz_rub` decimal(14,2) DEFAULT '0.00' COMMENT 'товарный запас в закупке',
  `liquid_share_pct` decimal(6,2) DEFAULT '0.00',
  `surplus_share_pct` decimal(6,2) DEFAULT '0.00',
  `bad_stock_share_pct` decimal(6,2) DEFAULT '0.00' COMMENT 'доля неликвидов',
  `expiring_share_pct` decimal(6,2) DEFAULT '0.00',
  `lost_profit_rub` decimal(14,2) DEFAULT '0.00',
  `to_forecast` decimal(14,2) DEFAULT '0.00',
  `plan_gap_pct` decimal(7,2) DEFAULT '0.00',
  `viability_marker` enum('RENTABLE','RISK_ZONE','CLOSURE','INCUBATION') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'RISK_ZONE',
  `marker_comment` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`store_id`,`snapshot_date`),
  CONSTRAINT `fk_dm_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employees` (
  `employee_id` int unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `first_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Имя',
  `last_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Фамилия',
  `middle_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Отчество',
  `position` enum('PHARMACIST','STORE_MANAGER') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Должность',
  `hire_date` date NOT NULL DEFAULT '2023-01-01' COMMENT 'Дата трудоустройства',
  `termination_date` date DEFAULT NULL COMMENT 'Дата увольнения',
  `is_active` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 = активен, 0 = уволен',
  PRIMARY KEY (`employee_id`),
  KEY `fk_employees_stores` (`store_id`),
  CONSTRAINT `fk_employees_stores_new` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Справочник сотрудников сети';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `expiry_writeoffs`
--

DROP TABLE IF EXISTS `expiry_writeoffs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expiry_writeoffs` (
  `writeoff_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `batch_id` bigint unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `qty` int NOT NULL,
  `writeoff_reason` enum('EXPIRY','AUDIT_FRAUD','INVENTORY_SHORTAGE') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EXPIRY',
  `loss_amount` decimal(12,2) NOT NULL COMMENT 'закупочная стоимость списанного',
  `writeoff_date` date NOT NULL,
  `penalty_distributed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`writeoff_id`),
  KEY `idx_wo_store` (`store_id`,`penalty_distributed`),
  KEY `fk_wo_batch` (`batch_id`),
  CONSTRAINT `fk_wo_batch` FOREIGN KEY (`batch_id`) REFERENCES `goods_batches` (`batch_id`),
  CONSTRAINT `fk_wo_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=287 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `goods`
--

DROP TABLE IF EXISTS `goods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods` (
  `goods_id` int unsigned NOT NULL AUTO_INCREMENT,
  `goods_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `group_id` int unsigned NOT NULL,
  `matrix_status` enum('ZNVLP','COMMERCIAL_PRIORITY','STANDARD','MARKER') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'STANDARD',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_prescription` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = строгий рецептурный отпуск',
  `marketing_bonus_pct` decimal(4,2) NOT NULL DEFAULT '0.00' COMMENT 'Процент ретро-бонуса от завода за закупку',
  `is_impulse` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = импульсный товар у кассы',
  PRIMARY KEY (`goods_id`),
  KEY `idx_goods_group` (`group_id`),
  CONSTRAINT `fk_goods_group` FOREIGN KEY (`group_id`) REFERENCES `pharm_groups` (`group_id`)
) ENGINE=InnoDB AUTO_INCREMENT=205 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `goods_analogs`
--

DROP TABLE IF EXISTS `goods_analogs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_analogs` (
  `contract_goods_id` int unsigned NOT NULL,
  `analog_goods_id` int unsigned NOT NULL,
  PRIMARY KEY (`contract_goods_id`,`analog_goods_id`),
  KEY `fk_ga_analog` (`analog_goods_id`),
  CONSTRAINT `fk_ga_analog` FOREIGN KEY (`analog_goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_ga_contract` FOREIGN KEY (`contract_goods_id`) REFERENCES `goods` (`goods_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `goods_batches`
--

DROP TABLE IF EXISTS `goods_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goods_batches` (
  `batch_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `qty` int NOT NULL DEFAULT '0',
  `purchase_price` decimal(10,2) NOT NULL,
  `retail_price` decimal(10,2) NOT NULL,
  `markup_pct` decimal(7,2) GENERATED ALWAYS AS (round((((`retail_price` / nullif(`purchase_price`,0)) - 1) * 100),2)) STORED,
  `expiry_date` date NOT NULL,
  `purchase_type` enum('OFFICE_LOAD','AUTO','MANUAL') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'AUTO',
  `donor_store_id` int unsigned DEFAULT NULL COMMENT 'аптека-донор при возврате неликвида',
  `received_at` date NOT NULL,
  `min_reprice_up` decimal(6,2) NOT NULL DEFAULT '5.00' COMMENT 'буфер шума повышения (Слон 5)',
  `min_reprice_down` decimal(6,2) NOT NULL DEFAULT '10.00' COMMENT 'буфер шума снижения (Слон 5)',
  `is_returned_dead` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = партия создана процедурой возврата неликвида',
  `vat_pct` tinyint unsigned NOT NULL DEFAULT '10' COMMENT 'Ставка НДС из накладной (10 или 22%)',
  `purchase_price_net` decimal(10,2) GENERATED ALWAYS AS (round((`purchase_price` / (1 + (`vat_pct` / 100))),2)) STORED COMMENT 'Чистый закуп без НДС (считается сам!)',
  `turnover_anomaly_flag` enum('NONE','SUSPECT','CONFIRMED_MISSING') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'NONE',
  `anomaly_detected_at` date DEFAULT NULL,
  `anomaly_resolved_by` int unsigned DEFAULT NULL,
  `batch_status` enum('IN_TRANSIT','ON_SHELF') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ON_SHELF',
  `expected_arrival_date` date DEFAULT NULL,
  PRIMARY KEY (`batch_id`),
  KEY `idx_batch_store_goods` (`store_id`,`goods_id`),
  KEY `idx_batch_expiry` (`expiry_date`),
  KEY `fk_batch_goods` (`goods_id`),
  CONSTRAINT `fk_batch_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_batch_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`),
  CONSTRAINT `chk_batch_qty_nonneg` CHECK ((`qty` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=732 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `lost_demand_log`
--

DROP TABLE IF EXISTS `lost_demand_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lost_demand_log` (
  `decline_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `pharmacist_id` int unsigned NOT NULL,
  `scan_timestamp` datetime NOT NULL,
  `lost_qty` int NOT NULL DEFAULT '1',
  `validation_status` enum('PENDING','VALID','INVALID','VALID_PHARM_REFUSAL') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `defectura_type` enum('STORE_FAULT','CITY_DEFECTURA','IN_TRANSIT_GAP') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'STORE_FAULT',
  PRIMARY KEY (`decline_id`),
  KEY `idx_ldl_store_goods` (`store_id`,`goods_id`,`scan_timestamp`),
  KEY `fk_ldl_goods` (`goods_id`),
  KEY `fk_ldl_emp` (`pharmacist_id`),
  CONSTRAINT `fk_ldl_emp` FOREIGN KEY (`pharmacist_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `fk_ldl_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_ldl_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1078 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `lost_profit_log`
--

DROP TABLE IF EXISTS `lost_profit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lost_profit_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `calc_date` date NOT NULL,
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned DEFAULT NULL,
  `contract_goods_id` int unsigned NOT NULL,
  `analog_goods_id` int unsigned DEFAULT NULL,
  `lost_qty` int NOT NULL,
  `lost_revenue` decimal(12,2) NOT NULL COMMENT 'дутые деньги аналога',
  `lost_margin` decimal(12,2) NOT NULL COMMENT 'чистая упущенная маржа сети',
  `reason_code` enum('ANALOG_CANNIBALIZATION','REAL_DEFECTURA','EXPIRED_WRITEOFF') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'REAL_DEFECTURA',
  `is_penalty_distributed` tinyint(1) NOT NULL DEFAULT '0',
  `defectura_type` enum('STORE_FAULT','CITY_DEFECTURA','IN_TRANSIT_GAP') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'STORE_FAULT',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_lpl` (`calc_date`,`store_id`,`contract_goods_id`,`analog_goods_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2272 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `markup_matrix`
--

DROP TABLE IF EXISTS `markup_matrix`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `markup_matrix` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `price_from` decimal(10,2) NOT NULL,
  `price_to` decimal(10,2) DEFAULT NULL COMMENT 'NULL = без верхней границы',
  `markup_pct` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `min_max`
--

DROP TABLE IF EXISTS `min_max`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `min_max` (
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `calc_date` date NOT NULL,
  `adu` decimal(10,3) NOT NULL DEFAULT '0.000' COMMENT 'среднедневные продажи + честные отказы',
  `calc_min` smallint unsigned NOT NULL DEFAULT '0',
  `calc_max` smallint unsigned NOT NULL DEFAULT '0',
  `manual_override` tinyint(1) NOT NULL DEFAULT '0',
  `fixed_min` smallint unsigned DEFAULT NULL,
  `fixed_max` smallint unsigned DEFAULT NULL,
  `seasonal_boost` smallint unsigned NOT NULL DEFAULT '0',
  `effective_min` smallint unsigned NOT NULL DEFAULT '0',
  `effective_max` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`store_id`,`goods_id`,`calc_date`),
  KEY `fk_mm_goods` (`goods_id`),
  CONSTRAINT `fk_mm_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_mm_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `motivation_log`
--

DROP TABLE IF EXISTS `motivation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `motivation_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `period` date NOT NULL,
  `liquid_share_pct` decimal(6,2) NOT NULL,
  `liquid_growth_pp` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT 'рост доли ликвида в п.п. к пред. месяцу',
  `def_share_pct` decimal(6,2) NOT NULL DEFAULT '0.00' COMMENT 'доля дефектуры: lost_margin к ТО за месяц',
  `def_multiplier` decimal(4,2) NOT NULL DEFAULT '1.00' COMMENT '1.00..0.00: выжигатель премии',
  `kpi_adjust_pct` decimal(5,2) NOT NULL COMMENT 'итоговая корректировка ЗП, % (-10.00..+10.00)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_mot` (`store_id`,`period`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `penalty_distribution`
--

DROP TABLE IF EXISTS `penalty_distribution`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `penalty_distribution` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `writeoff_id` bigint unsigned NOT NULL,
  `employee_id` int unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `period` date NOT NULL COMMENT 'месяц расчёта ЗП',
  PRIMARY KEY (`id`),
  KEY `fk_pd_wo` (`writeoff_id`),
  KEY `fk_pd_emp` (`employee_id`),
  CONSTRAINT `fk_pd_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`),
  CONSTRAINT `fk_pd_wo` FOREIGN KEY (`writeoff_id`) REFERENCES `expiry_writeoffs` (`writeoff_id`)
) ENGINE=InnoDB AUTO_INCREMENT=657 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pharm_groups`
--

DROP TABLE IF EXISTS `pharm_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pharm_groups` (
  `group_id` int unsigned NOT NULL AUTO_INCREMENT,
  `group_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `shelf_life_days` smallint unsigned NOT NULL DEFAULT '90',
  PRIMARY KEY (`group_id`)
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pharmacy_fixed_costs`
--

DROP TABLE IF EXISTS `pharmacy_fixed_costs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pharmacy_fixed_costs` (
  `store_id` int unsigned NOT NULL,
  `period` date NOT NULL COMMENT 'первое число месяца',
  `rent_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `fot_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `plan_to` decimal(14,2) NOT NULL DEFAULT '0.00' COMMENT 'план товарооборота',
  PRIMARY KEY (`store_id`,`period`),
  CONSTRAINT `fk_costs_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pricing_roles`
--

DROP TABLE IF EXISTS `pricing_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pricing_roles` (
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `role` enum('OFFICE','LOCAL') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'OFFICE',
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`store_id`,`goods_id`),
  KEY `fk_pr_goods` (`goods_id`),
  CONSTRAINT `fk_pr_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_pr_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `promo_rules`
--

DROP TABLE IF EXISTS `promo_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `promo_rules` (
  `rule_id` int unsigned NOT NULL AUTO_INCREMENT,
  `trigger_goods_id` int unsigned NOT NULL COMMENT 'отсканированный товар',
  `offer_goods_id` int unsigned NOT NULL COMMENT 'что предлагаем',
  `promo_type` enum('SECOND_UNIT','BUNDLE','CHAOTIC') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `discount_pct` decimal(5,2) NOT NULL,
  `min_markup_guard` decimal(5,2) NOT NULL DEFAULT '5.00' COMMENT 'скидка не может уронить наценку ниже этого порога (окупаемость логистики)',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`rule_id`),
  KEY `idx_promo_trigger` (`trigger_goods_id`,`is_active`),
  KEY `fk_promo_offer` (`offer_goods_id`),
  CONSTRAINT `fk_promo_offer` FOREIGN KEY (`offer_goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_promo_trig` FOREIGN KEY (`trigger_goods_id`) REFERENCES `goods` (`goods_id`)
) ENGINE=InnoDB AUTO_INCREMENT=617 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `repricing_log`
--

DROP TABLE IF EXISTS `repricing_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `repricing_log` (
  `reprice_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` bigint unsigned NOT NULL,
  `reprice_date` date NOT NULL,
  `old_price` decimal(10,2) NOT NULL,
  `new_price` decimal(10,2) NOT NULL,
  `reason` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`reprice_id`),
  KEY `idx_repr_batch` (`batch_id`),
  CONSTRAINT `fk_repr_batch` FOREIGN KEY (`batch_id`) REFERENCES `goods_batches` (`batch_id`)
) ENGINE=InnoDB AUTO_INCREMENT=530 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sabotage_log`
--

DROP TABLE IF EXISTS `sabotage_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sabotage_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `employee_id` int unsigned DEFAULT NULL COMMENT 'NULL = маркер руководителю точки',
  `marker_type` enum('FAKE_DECLINE','ZERO_DECLINES_KCH_FALL','AUTOORDER_TAMPER','PRICING_CHAOS','FALSE_STOCK_CONFIRMATION') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `details` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sab_store` (`store_id`,`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=241 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sales`
--

DROP TABLE IF EXISTS `sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales` (
  `sale_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `store_id` int unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `card_id` bigint unsigned DEFAULT NULL,
  `employee_id` int unsigned DEFAULT NULL,
  `sale_datetime` datetime NOT NULL,
  `sale_date` date GENERATED ALWAYS AS (cast(`sale_datetime` as date)) STORED,
  `qty` int NOT NULL,
  `retail_price` decimal(10,2) NOT NULL,
  `payment_method` enum('CARD','CASH') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CARD',
  `purchase_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`sale_id`),
  KEY `idx_sales_adu` (`store_id`,`goods_id`,`sale_date`),
  KEY `idx_sales_card` (`card_id`,`sale_date`),
  KEY `fk_sales_goods` (`goods_id`),
  KEY `idx_sales_DWH_range_perf` (`sale_date`,`store_id`,`goods_id`),
  CONSTRAINT `fk_sales_goods` FOREIGN KEY (`goods_id`) REFERENCES `goods` (`goods_id`),
  CONSTRAINT `fk_sales_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=608857 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stores`
--

DROP TABLE IF EXISTS `stores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stores` (
  `store_id` int unsigned NOT NULL AUTO_INCREMENT,
  `store_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `segment` enum('FLAGSHIP','RESIDENTIAL','HOSPITAL','DISCOUNTER','NEW') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'RESIDENTIAL',
  `opened_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `max_stagnation_multiplier` decimal(4,2) NOT NULL DEFAULT '3.00' COMMENT 'Коэффициент критического застоя для заведующей',
  `absolute_dead_threshold_days` smallint unsigned NOT NULL DEFAULT '90' COMMENT 'Железный потолок неликвида при 0 продаж',
  `daily_to_plan_rub` decimal(10,2) NOT NULL DEFAULT '150000.00' COMMENT 'Ежедневный план по ТО в рублях',
  `daily_checks_plan` smallint unsigned NOT NULL DEFAULT '170' COMMENT 'Суточный план аптеки по количеству чеков (КЧ)',
  `daily_margin_plan_rub` decimal(10,2) NOT NULL DEFAULT '25000.00' COMMENT 'Суточный план валовой маржи аптеки',
  `norm_per_shift_rub` decimal(10,2) NOT NULL DEFAULT '3000.00' COMMENT 'Ставка сотрудника за одну смену',
  PRIMARY KEY (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `transfers`
--

DROP TABLE IF EXISTS `transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transfers` (
  `transfer_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `batch_id` bigint unsigned NOT NULL,
  `goods_id` int unsigned NOT NULL,
  `donor_store_id` int unsigned NOT NULL,
  `recipient_store_id` int unsigned NOT NULL,
  `qty` int NOT NULL,
  `status` enum('IN_TRANSIT','ACCEPTED','RETURNED_DEAD') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'IN_TRANSIT',
  `shipped_at` datetime NOT NULL,
  `accepted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`transfer_id`),
  KEY `idx_tr_status` (`status`),
  KEY `fk_tr_batch` (`batch_id`),
  KEY `fk_tr_donor` (`donor_store_id`),
  KEY `fk_tr_recipient` (`recipient_store_id`),
  CONSTRAINT `fk_tr_batch` FOREIGN KEY (`batch_id`) REFERENCES `goods_batches` (`batch_id`),
  CONSTRAINT `fk_tr_donor` FOREIGN KEY (`donor_store_id`) REFERENCES `stores` (`store_id`),
  CONSTRAINT `fk_tr_recipient` FOREIGN KEY (`recipient_store_id`) REFERENCES `stores` (`store_id`)
) ENGINE=InnoDB AUTO_INCREMENT=146 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `v_ai_executive_navigator`
--

DROP TABLE IF EXISTS `v_ai_executive_navigator`;
/*!50001 DROP VIEW IF EXISTS `v_ai_executive_navigator`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_ai_executive_navigator` AS SELECT 
 1 AS `ID Аптеки`,
 1 AS `Аптека`,
 1 AS `Тип События`,
 1 AS `Количество за месяц`,
 1 AS `Рекомендация системе`,
 1 AS `Последняя фиксация`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_ai_recommendations`
--

DROP TABLE IF EXISTS `v_ai_recommendations`;
/*!50001 DROP VIEW IF EXISTS `v_ai_recommendations`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_ai_recommendations` AS SELECT 
 1 AS `store_id`,
 1 AS `goods_id`,
 1 AS `goods_name`,
 1 AS `rejection_reason`,
 1 AS `fail_count`,
 1 AS `recommendation`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_all_valid_declines`
--

DROP TABLE IF EXISTS `v_all_valid_declines`;
/*!50001 DROP VIEW IF EXISTS `v_all_valid_declines`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_all_valid_declines` AS SELECT 
 1 AS `store_id`,
 1 AS `goods_id`,
 1 AS `scan_timestamp`,
 1 AS `lost_qty`,
 1 AS `defectura_type`,
 1 AS `source`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_cash_register_scan`
--

DROP TABLE IF EXISTS `v_cash_register_scan`;
/*!50001 DROP VIEW IF EXISTS `v_cash_register_scan`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_cash_register_scan` AS SELECT 
 1 AS `goods_id`,
 1 AS `goods_name`,
 1 AS `is_prescription`,
 1 AS `rx_alert_message`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_employee_daily_salary`
--

DROP TABLE IF EXISTS `v_employee_daily_salary`;
/*!50001 DROP VIEW IF EXISTS `v_employee_daily_salary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_employee_daily_salary` AS SELECT 
 1 AS `Дата смены`,
 1 AS `ID Аптеки`,
 1 AS `Аптека`,
 1 AS `ID Сотрудника`,
 1 AS `Сотрудник`,
 1 AS `Стаж (дней)`,
 1 AS `Факт КЧ (чеков)`,
 1 AS `Выручка дня (руб)`,
 1 AS `Личная маржа (руб)`,
 1 AS `Коэф ТО (командный)`,
 1 AS `Коэф КЧ (командный)`,
 1 AS `Командный коэф оклада`,
 1 AS `Личный коэф ТЗ`,
 1 AS `Оклад за смену (руб)`,
 1 AS `Премия 15% маржи (руб)`,
 1 AS `Начислено грязными (руб)`,
 1 AS `ЗП чистыми (руб)`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_manager_audit_fraud`
--

DROP TABLE IF EXISTS `v_manager_audit_fraud`;
/*!50001 DROP VIEW IF EXISTS `v_manager_audit_fraud`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_manager_audit_fraud` AS SELECT 
 1 AS `ID_Проверки`,
 1 AS `ID_Аптеки`,
 1 AS `Аптека`,
 1 AS `Заведующая`,
 1 AS `ID_Товара`,
 1 AS `Препарат`,
 1 AS `Фарм_группа`,
 1 AS `Дата_отметки_В_наличии`,
 1 AS `Заявлено_на_полке_уп`,
 1 AS `Дата_ревизии`,
 1 AS `Факт_на_ревизии_уп`,
 1 AS `Недостача_уп`,
 1 AS `Цена_закупа_руб`,
 1 AS `Убыток_в_закупке_руб`,
 1 AS `Убыток_в_рознице_руб`,
 1 AS `Дней_между_ложью_и_ревизией`,
 1 AS `Статус_аудита`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_owner_markup_audit`
--

DROP TABLE IF EXISTS `v_owner_markup_audit`;
/*!50001 DROP VIEW IF EXISTS `v_owner_markup_audit`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_owner_markup_audit` AS SELECT 
 1 AS `ID Аптеки`,
 1 AS `Аптека`,
 1 AS `Формат`,
 1 AS `Выручка_тек_мес_руб`,
 1 AS `Факт_наценка_на_полке_pct`,
 1 AS `Витринная_наценка_остатков_pct`,
 1 AS `Фронт_маржа_руб`,
 1 AS `Бэк_маржа_ретро_бонусы_руб`,
 1 AS `Итого_совокупная_маржа_руб`,
 1 AS `Итого_реальная_маржа_pct`,
 1 AS `Доля_бэк_маржи_в_прибыли_pct`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_payroll_ready`
--

DROP TABLE IF EXISTS `v_payroll_ready`;
/*!50001 DROP VIEW IF EXISTS `v_payroll_ready`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_payroll_ready` AS SELECT 
 1 AS `store_id`,
 1 AS `store_name`,
 1 AS `undistributed_writeoffs`,
 1 AS `blocked_amount`,
 1 AS `payroll_status`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_personal_offers`
--

DROP TABLE IF EXISTS `v_personal_offers`;
/*!50001 DROP VIEW IF EXISTS `v_personal_offers`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_personal_offers` AS SELECT 
 1 AS `store_id`,
 1 AS `trigger_goods_id`,
 1 AS `offer_goods_id`,
 1 AS `offer_goods_name`,
 1 AS `matrix_status`,
 1 AS `promo_type`,
 1 AS `discount_pct`,
 1 AS `price_before`,
 1 AS `price_after`,
 1 AS `benefit_rub`,
 1 AS `dynamic_floor_price`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_stock_quality`
--

DROP TABLE IF EXISTS `v_stock_quality`;
/*!50001 DROP VIEW IF EXISTS `v_stock_quality`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_stock_quality` AS SELECT 
 1 AS `store_id`,
 1 AS `tz_rub_net`,
 1 AS `liquid_pct`,
 1 AS `surplus_pct`,
 1 AS `bad_pct`,
 1 AS `expiring_pct`,
 1 AS `suspicious_pct`,
 1 AS `incubation_pct`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_stock_status`
--

DROP TABLE IF EXISTS `v_stock_status`;
/*!50001 DROP VIEW IF EXISTS `v_stock_status`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_stock_status` AS SELECT 
 1 AS `store_id`,
 1 AS `goods_id`,
 1 AS `goods_name`,
 1 AS `group_name`,
 1 AS `qty_on_shelf`,
 1 AS `qty_in_transit`,
 1 AS `stock_value_purchase`,
 1 AS `stock_value_purchase_net`,
 1 AS `sku_turnover_days`,
 1 AS `stock_status`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_viability_live`
--

DROP TABLE IF EXISTS `v_viability_live`;
/*!50001 DROP VIEW IF EXISTS `v_viability_live`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_viability_live` AS SELECT 
 1 AS `snapshot_date`,
 1 AS `store_id`,
 1 AS `store_name`,
 1 AS `to_current`,
 1 AS `margin_current_rub`,
 1 AS `checks_current`,
 1 AS `upch`,
 1 AS `sch`,
 1 AS `liquid_share_pct`,
 1 AS `surplus_share_pct`,
 1 AS `bad_stock_share_pct`,
 1 AS `lost_profit_rub`,
 1 AS `plan_gap_pct`,
 1 AS `viability_marker`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `v_ai_executive_navigator`
--

/*!50001 DROP VIEW IF EXISTS `v_ai_executive_navigator`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_ai_executive_navigator` AS select `l`.`store_id` AS `ID Аптеки`,`st`.`store_name` AS `Аптека`,`l`.`audit_reason` AS `Тип События`,count(0) AS `Количество за месяц`,(case when (`l`.`audit_reason` = 'PRICE_OBJECTION') then 'Пересмотреть наценку / Внести в LOCAL-маркеры (Слон 5)' when (`l`.`audit_reason` = 'QUEUE_PEAK') then 'КРИТИЧЕСКИЙ ТРАФИК: Выход заведующей на кассу / Пересмотр сменности' when (`l`.`audit_reason` = 'LOW_UX_SKILLS') then 'Слабые продажи: Направить сотрудника на скрипты / Очный тренинг' when (`l`.`audit_reason` = 'DEFECTURA') then 'Мертвая зона: Превентивно расширить Мин-Макс (Слон 3) / Внеплановый заказ' when (`l`.`audit_reason` = 'NO_RECIPE') then 'Рецептурный отказ: Норматив РФ соблюден, действия не требуются' else 'Игнорировать: Внекоммерческий шум торгового зала' end) AS `Рекомендация системе`,max(`l`.`log_timestamp`) AS `Последняя фиксация` from (`ai_omni_audit_log` `l` join `stores` `st` on((`st`.`store_id` = `l`.`store_id`))) where (`l`.`log_timestamp` >= ((select max(`ai_omni_audit_log`.`log_timestamp`) from `ai_omni_audit_log`) - interval 30 day)) group by `l`.`store_id`,`st`.`store_name`,`l`.`audit_reason` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_ai_recommendations`
--

/*!50001 DROP VIEW IF EXISTS `v_ai_recommendations`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_ai_recommendations` AS select `a`.`store_id` AS `store_id`,`a`.`goods_id` AS `goods_id`,`g`.`goods_name` AS `goods_name`,`a`.`rejection_reason` AS `rejection_reason`,count(0) AS `fail_count`,(case when ((`a`.`rejection_reason` = 'PRICE') and (count(0) > 3)) then 'Добавить в LOCAL-маркеры (Слон 5) и снизить цену' when ((`a`.`rejection_reason` = 'OUT_OF_STOCK') and (count(0) > 3)) then 'Увеличить Мин-Макс (Слон 3), товар в дефиците' when (`a`.`rejection_reason` = 'QUEUE') then 'Риск: Нехватка персонала в часы пик (Слон 7)' when (`a`.`rejection_reason` = 'INCOMPETENCE') then 'Обучить персонал: недостаточно знаний по товару' else 'Проанализировать вручную' end) AS `recommendation` from (`ai_demand_log` `a` join `goods` `g` on((`g`.`goods_id` = `a`.`goods_id`))) group by `a`.`store_id`,`a`.`goods_id`,`g`.`goods_name`,`a`.`rejection_reason` having (count(0) > 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_all_valid_declines`
--

/*!50001 DROP VIEW IF EXISTS `v_all_valid_declines`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_all_valid_declines` AS select `lost_demand_log`.`store_id` AS `store_id`,`lost_demand_log`.`goods_id` AS `goods_id`,`lost_demand_log`.`scan_timestamp` AS `scan_timestamp`,`lost_demand_log`.`lost_qty` AS `lost_qty`,`lost_demand_log`.`defectura_type` AS `defectura_type`,'MANUAL' AS `source` from `lost_demand_log` where (`lost_demand_log`.`validation_status` = 'VALID') union all select `ai_demand_log`.`store_id` AS `store_id`,`ai_demand_log`.`goods_id` AS `goods_id`,`ai_demand_log`.`scan_timestamp` AS `scan_timestamp`,`ai_demand_log`.`lost_qty` AS `lost_qty`,'STORE_FAULT' AS `defectura_type`,'AI_OMNI' AS `source` from `ai_demand_log` where ((`ai_demand_log`.`rejection_reason` = 'OUT_OF_STOCK') and (`ai_demand_log`.`is_converted_to_sale` = 0) and (`ai_demand_log`.`ai_confidence` >= 0.80)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_cash_register_scan`
--

/*!50001 DROP VIEW IF EXISTS `v_cash_register_scan`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_cash_register_scan` AS select `g`.`goods_id` AS `goods_id`,`g`.`goods_name` AS `goods_name`,`g`.`is_prescription` AS `is_prescription`,(case when (`g`.`is_prescription` = 1) then 'ВНИМАНИЕ: ТРЕБУЕТСЯ РЕЦЕПТ! ПРОВЕРЬТЕ БЛАНК!' else 'Продажа разрешена (Безрецептурный отпуск)' end) AS `rx_alert_message` from `goods` `g` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_employee_daily_salary`
--

/*!50001 DROP VIEW IF EXISTS `v_employee_daily_salary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_employee_daily_salary` AS with `store_daily_kpi` as (select `s`.`store_id` AS `store_id`,`s`.`sale_date` AS `sale_date`,round(greatest(0.90,least(1.10,(sum((`s`.`qty` * `s`.`retail_price`)) / nullif(`st`.`daily_to_plan_rub`,0)))),2) AS `team_coef_to`,round(greatest(0.90,least(1.10,(count(distinct `s`.`sale_datetime`) / nullif(`st`.`daily_checks_plan`,0)))),2) AS `team_coef_kch` from (`sales` `s` join `stores` `st` on((`st`.`store_id` = `s`.`store_id`))) group by `s`.`store_id`,`s`.`sale_date`,`st`.`daily_to_plan_rub`,`st`.`daily_checks_plan`), `store_tz_coef` as (select `v_stock_quality`.`store_id` AS `store_id`,round(greatest(0.80,least(1.20,(1.20 - (((coalesce(`v_stock_quality`.`bad_pct`,0) + coalesce(`v_stock_quality`.`expiring_pct`,0)) / 18.00) * 0.40)))),2) AS `coef_tz` from `v_stock_quality`) select `s`.`sale_date` AS `Дата смены`,`s`.`store_id` AS `ID Аптеки`,`st`.`store_name` AS `Аптека`,`s`.`employee_id` AS `ID Сотрудника`,concat(`e`.`last_name`,' ',substr(`e`.`first_name`,1,1),'.',(case when (`e`.`middle_name` is not null) then concat(substr(`e`.`middle_name`,1,1),'.') else '' end)) AS `Сотрудник`,(to_days(`s`.`sale_date`) - to_days(`e`.`hire_date`)) AS `Стаж (дней)`,count(distinct `s`.`sale_datetime`) AS `Факт КЧ (чеков)`,round(sum((`s`.`qty` * `s`.`retail_price`)),2) AS `Выручка дня (руб)`,round(sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))),2) AS `Личная маржа (руб)`,`sdk`.`team_coef_to` AS `Коэф ТО (командный)`,`sdk`.`team_coef_kch` AS `Коэф КЧ (командный)`,round(((`sdk`.`team_coef_to` + `sdk`.`team_coef_kch`) / 2),2) AS `Командный коэф оклада`,round((case when ((to_days(`s`.`sale_date`) - to_days(`e`.`hire_date`)) < 90) then greatest(1.00,coalesce(`tz`.`coef_tz`,1.00)) else coalesce(`tz`.`coef_tz`,1.00) end),2) AS `Личный коэф ТЗ`,round((`st`.`norm_per_shift_rub` * ((`sdk`.`team_coef_to` + `sdk`.`team_coef_kch`) / 2)),2) AS `Оклад за смену (руб)`,round(((sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))) * 0.15) * (case when ((to_days(`s`.`sale_date`) - to_days(`e`.`hire_date`)) < 90) then greatest(1.00,coalesce(`tz`.`coef_tz`,1.00)) else coalesce(`tz`.`coef_tz`,1.00) end)),2) AS `Премия 15% маржи (руб)`,round(((`st`.`norm_per_shift_rub` * ((`sdk`.`team_coef_to` + `sdk`.`team_coef_kch`) / 2)) + ((sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))) * 0.15) * (case when ((to_days(`s`.`sale_date`) - to_days(`e`.`hire_date`)) < 90) then greatest(1.00,coalesce(`tz`.`coef_tz`,1.00)) else coalesce(`tz`.`coef_tz`,1.00) end))),2) AS `Начислено грязными (руб)`,round((((`st`.`norm_per_shift_rub` * ((`sdk`.`team_coef_to` + `sdk`.`team_coef_kch`) / 2)) + ((sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))) * 0.15) * (case when ((to_days(`s`.`sale_date`) - to_days(`e`.`hire_date`)) < 90) then greatest(1.00,coalesce(`tz`.`coef_tz`,1.00)) else coalesce(`tz`.`coef_tz`,1.00) end))) * 0.87),2) AS `ЗП чистыми (руб)` from ((((`sales` `s` join `employees` `e` on((`e`.`employee_id` = `s`.`employee_id`))) join `stores` `st` on((`st`.`store_id` = `s`.`store_id`))) join `store_daily_kpi` `sdk` on(((`sdk`.`store_id` = `s`.`store_id`) and (`sdk`.`sale_date` = `s`.`sale_date`)))) left join `store_tz_coef` `tz` on((`tz`.`store_id` = `st`.`store_id`))) where ((`e`.`is_active` = 1) and (`e`.`position` = 'PHARMACIST')) group by `s`.`sale_date`,`s`.`store_id`,`st`.`store_name`,`s`.`employee_id`,`e`.`last_name`,`e`.`first_name`,`e`.`middle_name`,`e`.`hire_date`,`st`.`norm_per_shift_rub`,`sdk`.`team_coef_to`,`sdk`.`team_coef_kch`,`tz`.`coef_tz` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_manager_audit_fraud`
--

/*!50001 DROP VIEW IF EXISTS `v_manager_audit_fraud`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_manager_audit_fraud` AS select `bvl`.`verify_id` AS `ID_Проверки`,`st`.`store_id` AS `ID_Аптеки`,`st`.`store_name` AS `Аптека`,concat(`e`.`last_name`,' ',substr(`e`.`first_name`,1,1),'.',ifnull(concat(substr(`e`.`middle_name`,1,1),'.'),'')) AS `Заведующая`,`g`.`goods_id` AS `ID_Товара`,`g`.`goods_name` AS `Препарат`,`pg`.`group_name` AS `Фарм_группа`,`bvl`.`verified_at` AS `Дата_отметки_В_наличии`,`bvl`.`verified_qty` AS `Заявлено_на_полке_уп`,`bvl`.`audit_date` AS `Дата_ревизии`,`bvl`.`actual_audit_qty` AS `Факт_на_ревизии_уп`,`bvl`.`shortage_qty` AS `Недостача_уп`,`b`.`purchase_price` AS `Цена_закупа_руб`,round((`bvl`.`shortage_qty` * `b`.`purchase_price`),2) AS `Убыток_в_закупке_руб`,round((`bvl`.`shortage_qty` * `b`.`retail_price`),2) AS `Убыток_в_рознице_руб`,(to_days(`bvl`.`audit_date`) - to_days(`bvl`.`verified_at`)) AS `Дней_между_ложью_и_ревизией`,`bvl`.`audit_status` AS `Статус_аудита` from (((((`batch_verification_log` `bvl` join `stores` `st` on((`st`.`store_id` = `bvl`.`store_id`))) join `employees` `e` on((`e`.`employee_id` = `bvl`.`employee_id`))) join `goods` `g` on((`g`.`goods_id` = `bvl`.`goods_id`))) join `pharm_groups` `pg` on((`pg`.`group_id` = `g`.`group_id`))) join `goods_batches` `b` on((`b`.`batch_id` = `bvl`.`batch_id`))) where (`bvl`.`action_type` = 'FOUND_ON_SHELF') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_owner_markup_audit`
--

/*!50001 DROP VIEW IF EXISTS `v_owner_markup_audit`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_owner_markup_audit` AS with `anchor` as (select max(`sales`.`sale_date`) AS `ref_date` from `sales`), `cur_sales` as (select `s`.`store_id` AS `store_id`,round(sum((`s`.`qty` * `s`.`retail_price`)),2) AS `revenue_rub`,round(sum((`s`.`qty` * `s`.`purchase_price`)),2) AS `cogs_rub`,round(sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))),2) AS `front_margin_rub`,round(sum(((`s`.`qty` * `s`.`purchase_price`) * (coalesce(`g`.`marketing_bonus_pct`,0) / 100))),2) AS `back_margin_rub` from ((`sales` `s` join `goods` `g` on((`g`.`goods_id` = `s`.`goods_id`))) join `anchor` `a`) where ((`s`.`sale_date` >= date_format(`a`.`ref_date`,'%Y-%m-01')) and (`s`.`sale_date` <= `a`.`ref_date`)) group by `s`.`store_id`), `shelf_stock` as (select `goods_batches`.`store_id` AS `store_id`,round(sum((`goods_batches`.`qty` * `goods_batches`.`purchase_price`)),2) AS `stock_cost_rub`,round(sum((`goods_batches`.`qty` * `goods_batches`.`retail_price`)),2) AS `stock_retail_rub` from `goods_batches` where ((`goods_batches`.`batch_status` = 'ON_SHELF') and (`goods_batches`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING')) group by `goods_batches`.`store_id`) select `st`.`store_id` AS `ID Аптеки`,`st`.`store_name` AS `Аптека`,`st`.`segment` AS `Формат`,coalesce(`cs`.`revenue_rub`,0) AS `Выручка_тек_мес_руб`,round(coalesce(((`cs`.`front_margin_rub` / nullif(`cs`.`cogs_rub`,0)) * 100),0),2) AS `Факт_наценка_на_полке_pct`,round(coalesce((((`ss`.`stock_retail_rub` - `ss`.`stock_cost_rub`) / nullif(`ss`.`stock_cost_rub`,0)) * 100),0),2) AS `Витринная_наценка_остатков_pct`,coalesce(`cs`.`front_margin_rub`,0) AS `Фронт_маржа_руб`,coalesce(`cs`.`back_margin_rub`,0) AS `Бэк_маржа_ретро_бонусы_руб`,round((coalesce(`cs`.`front_margin_rub`,0) + coalesce(`cs`.`back_margin_rub`,0)),2) AS `Итого_совокупная_маржа_руб`,round(coalesce((((coalesce(`cs`.`front_margin_rub`,0) + coalesce(`cs`.`back_margin_rub`,0)) / nullif(`cs`.`revenue_rub`,0)) * 100),0),2) AS `Итого_реальная_маржа_pct`,round(coalesce(((coalesce(`cs`.`back_margin_rub`,0) / nullif((coalesce(`cs`.`front_margin_rub`,0) + coalesce(`cs`.`back_margin_rub`,0)),0)) * 100),0),2) AS `Доля_бэк_маржи_в_прибыли_pct` from ((`stores` `st` left join `cur_sales` `cs` on((`cs`.`store_id` = `st`.`store_id`))) left join `shelf_stock` `ss` on((`ss`.`store_id` = `st`.`store_id`))) order by `st`.`store_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_payroll_ready`
--

/*!50001 DROP VIEW IF EXISTS `v_payroll_ready`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_payroll_ready` AS select `s`.`store_id` AS `store_id`,`s`.`store_name` AS `store_name`,count(`w`.`writeoff_id`) AS `undistributed_writeoffs`,coalesce(sum(`w`.`loss_amount`),0) AS `blocked_amount`,if((count(`w`.`writeoff_id`) = 0),'READY','BLOCKED') AS `payroll_status` from (`stores` `s` left join `expiry_writeoffs` `w` on(((`w`.`store_id` = `s`.`store_id`) and (`w`.`penalty_distributed` = 0)))) group by `s`.`store_id`,`s`.`store_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_personal_offers`
--

/*!50001 DROP VIEW IF EXISTS `v_personal_offers`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_personal_offers` AS select `b`.`store_id` AS `store_id`,`pr`.`trigger_goods_id` AS `trigger_goods_id`,`pr`.`offer_goods_id` AS `offer_goods_id`,`g_offer`.`goods_name` AS `offer_goods_name`,`g_offer`.`matrix_status` AS `matrix_status`,`pr`.`promo_type` AS `promo_type`,`pr`.`discount_pct` AS `discount_pct`,`b`.`retail_price` AS `price_before`,round((`b`.`retail_price` * (1 - (`pr`.`discount_pct` / 100))),2) AS `price_after`,round((`b`.`retail_price` * (`pr`.`discount_pct` / 100)),2) AS `benefit_rub`,(case when (`g_offer`.`matrix_status` = 'ZNVLP') then `b`.`purchase_price` else round((`b`.`purchase_price` * (1 + (`pr`.`min_markup_guard` / 100))),2) end) AS `dynamic_floor_price` from ((`promo_rules` `pr` join `goods` `g_offer` on((`g_offer`.`goods_id` = `pr`.`offer_goods_id`))) join `goods_batches` `b` on(((`b`.`goods_id` = `pr`.`offer_goods_id`) and (`b`.`qty` > 0)))) where ((`pr`.`is_active` = 1) and (round((`b`.`retail_price` * (1 - (`pr`.`discount_pct` / 100))),2) >= (case when (`g_offer`.`matrix_status` = 'ZNVLP') then `b`.`purchase_price` else round((`b`.`purchase_price` * (1 + (`pr`.`min_markup_guard` / 100))),2) end))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_stock_quality`
--

/*!50001 DROP VIEW IF EXISTS `v_stock_quality`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_stock_quality` AS select `v_stock_status`.`store_id` AS `store_id`,round(sum(`v_stock_status`.`stock_value_purchase_net`),2) AS `tz_rub_net`,round(((sum((case when (`v_stock_status`.`stock_status` = 'LIQUID') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `liquid_pct`,round(((sum((case when (`v_stock_status`.`stock_status` = 'SURPLUS') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `surplus_pct`,round(((sum((case when (`v_stock_status`.`stock_status` = 'DEAD_STOCK') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `bad_pct`,round(((sum((case when (`v_stock_status`.`stock_status` = 'EXPIRING') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `expiring_pct`,round(((sum((case when (`v_stock_status`.`stock_status` = 'SUSPECT_STAGNATION') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `suspicious_pct`,round(((sum((case when (`v_stock_status`.`stock_status` = 'INCUBATION') then `v_stock_status`.`stock_value_purchase_net` else 0 end)) / nullif(sum(`v_stock_status`.`stock_value_purchase_net`),0)) * 100),2) AS `incubation_pct` from `v_stock_status` group by `v_stock_status`.`store_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_stock_status`
--

/*!50001 DROP VIEW IF EXISTS `v_stock_status`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_stock_status` AS with `anchor` as (select max(`sales`.`sale_date`) AS `ref_date` from `sales`) select `b`.`store_id` AS `store_id`,`b`.`goods_id` AS `goods_id`,`g`.`goods_name` AS `goods_name`,`pg`.`group_name` AS `group_name`,sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING')) then `b`.`qty` else 0 end)) AS `qty_on_shelf`,sum((case when (`b`.`batch_status` = 'IN_TRANSIT') then `b`.`qty` else 0 end)) AS `qty_in_transit`,round(sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING')) then (`b`.`qty` * `b`.`purchase_price`) else 0 end)),2) AS `stock_value_purchase`,round(sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING') and (`b`.`purchase_type` <> 'OFFICE_LOAD')) then (`b`.`qty` * `b`.`purchase_price`) else 0 end)),2) AS `stock_value_purchase_net`,round((sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING')) then `b`.`qty` else 0 end)) / nullif((coalesce(`sl`.`sold_30d`,0) / 30.0),0)),1) AS `sku_turnover_days`,(case when (sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING')) then `b`.`qty` else 0 end)) = 0) then 'OUT_OF_STOCK' when (min((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`qty` > 0)) then `b`.`expiry_date` end)) <= (`a`.`ref_date` + interval 90 day)) then 'EXPIRING' when ((max(`b`.`is_returned_dead`) = 1) or ((coalesce(`sl`.`sold_30d`,0) = 0) and ((to_days(`a`.`ref_date`) - to_days(min(`b`.`received_at`))) > (case when (max(`b`.`received_at`) < (`a`.`ref_date` - interval 365 day)) then greatest(`pg`.`shelf_life_days`,180) else `pg`.`shelf_life_days` end)))) then 'DEAD_STOCK' when ((`mm`.`effective_max` is not null) and (sum((case when ((`b`.`batch_status` = 'ON_SHELF') and (`b`.`turnover_anomaly_flag` <> 'CONFIRMED_MISSING') and (`b`.`purchase_type` <> 'OFFICE_LOAD')) then `b`.`qty` else 0 end)) > `mm`.`effective_max`)) then 'SURPLUS' else 'LIQUID' end) AS `stock_status` from (((((`goods_batches` `b` join `anchor` `a`) join `goods` `g` on((`g`.`goods_id` = `b`.`goods_id`))) join `pharm_groups` `pg` on((`pg`.`group_id` = `g`.`group_id`))) left join `min_max` `mm` on(((`mm`.`store_id` = `b`.`store_id`) and (`mm`.`goods_id` = `b`.`goods_id`) and (`mm`.`calc_date` = (select max(`min_max`.`calc_date`) from `min_max`))))) left join (select `s`.`store_id` AS `store_id`,`s`.`goods_id` AS `goods_id`,sum(`s`.`qty`) AS `sold_30d` from (`sales` `s` join `anchor` `anc`) where (`s`.`sale_date` >= (`anc`.`ref_date` - interval 30 day)) group by `s`.`store_id`,`s`.`goods_id`) `sl` on(((`sl`.`store_id` = `b`.`store_id`) and (`sl`.`goods_id` = `b`.`goods_id`)))) group by `b`.`store_id`,`b`.`goods_id`,`g`.`goods_name`,`pg`.`group_name`,`pg`.`shelf_life_days`,`mm`.`effective_max`,`sl`.`sold_30d`,`a`.`ref_date` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_viability_live`
--

/*!50001 DROP VIEW IF EXISTS `v_viability_live`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `v_viability_live` AS with `anchor` as (select max(`sales`.`sale_date`) AS `ref_date` from `sales`), `cur_sales` as (select `s`.`store_id` AS `store_id`,round(sum((`s`.`qty` * `s`.`retail_price`)),2) AS `to_cur`,round(sum((`s`.`qty` * (`s`.`retail_price` - `s`.`purchase_price`))),2) AS `margin_cur`,count(distinct `s`.`sale_datetime`) AS `checks_cur`,round((sum(`s`.`qty`) / nullif(count(distinct `s`.`sale_datetime`),0)),2) AS `upch_cur`,round((sum((`s`.`qty` * `s`.`retail_price`)) / nullif(count(distinct `s`.`sale_datetime`),0)),2) AS `sch_cur` from (`sales` `s` join `anchor` `a`) where ((`s`.`sale_date` >= date_format(`a`.`ref_date`,'%Y-%m-01')) and (`s`.`sale_date` <= `a`.`ref_date`)) group by `s`.`store_id`), `cur_lost` as (select `l`.`store_id` AS `store_id`,round(sum(`l`.`lost_margin`),2) AS `lost_cur` from (`lost_profit_log` `l` join `anchor` `a`) where ((`l`.`calc_date` >= date_format(`a`.`ref_date`,'%Y-%m-01')) and (`l`.`calc_date` <= `a`.`ref_date`)) group by `l`.`store_id`), `fc_dedup` as (select `pharmacy_fixed_costs`.`store_id` AS `store_id`,max(`pharmacy_fixed_costs`.`plan_to`) AS `plan_to` from `pharmacy_fixed_costs` group by `pharmacy_fixed_costs`.`store_id`) select `a`.`ref_date` AS `snapshot_date`,`st`.`store_id` AS `store_id`,`st`.`store_name` AS `store_name`,coalesce(`cs`.`to_cur`,0) AS `to_current`,coalesce(`cs`.`margin_cur`,0) AS `margin_current_rub`,coalesce(`cs`.`checks_cur`,0) AS `checks_current`,coalesce(`cs`.`upch_cur`,0) AS `upch`,coalesce(`cs`.`sch_cur`,0) AS `sch`,round(coalesce(`sq`.`liquid_pct`,0),2) AS `liquid_share_pct`,round(coalesce(`sq`.`surplus_pct`,0),2) AS `surplus_share_pct`,round((coalesce(`sq`.`bad_pct`,0) + coalesce(`sq`.`expiring_pct`,0)),2) AS `bad_stock_share_pct`,coalesce(`cl`.`lost_cur`,0) AS `lost_profit_rub`,round(((((coalesce(`cs`.`to_cur`,0) / dayofmonth(`a`.`ref_date`)) * dayofmonth(last_day(`a`.`ref_date`))) / nullif(`fc`.`plan_to`,0)) * 100),2) AS `plan_gap_pct`,(case when ((to_days(`a`.`ref_date`) - to_days(`st`.`opened_date`)) < 30) then 'INCUBATION' when (coalesce(`cl`.`lost_cur`,0) > (coalesce(`cs`.`to_cur`,0) * 0.15)) then 'CLOSURE' when ((((((coalesce(`cs`.`to_cur`,0) / dayofmonth(`a`.`ref_date`)) * dayofmonth(last_day(`a`.`ref_date`))) / nullif(`fc`.`plan_to`,0)) * 100) >= 95) and (coalesce(`sq`.`liquid_pct`,0) >= 65)) then 'RENTABLE' else 'RISK_ZONE' end) AS `viability_marker` from (((((`stores` `st` join `anchor` `a`) left join `cur_sales` `cs` on((`cs`.`store_id` = `st`.`store_id`))) left join `cur_lost` `cl` on((`cl`.`store_id` = `st`.`store_id`))) left join `v_stock_quality` `sq` on((`sq`.`store_id` = `st`.`store_id`))) left join `fc_dedup` `fc` on((`fc`.`store_id` = `st`.`store_id`))) order by `st`.`store_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 10:33:57
