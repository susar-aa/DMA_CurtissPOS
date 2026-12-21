-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: dma_db
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `audit_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned DEFAULT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `module` varchar(50) NOT NULL,
  `record_id` varchar(50) DEFAULT NULL,
  `old_values` longtext DEFAULT NULL,
  `new_values` longtext DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_audit_user` (`user_id`),
  KEY `idx_audit_branch` (`branch_id`),
  KEY `idx_audit_module` (`module`),
  KEY `idx_audit_created` (`created_at`),
  KEY `idx_audit_action` (`action`),
  KEY `idx_audit_branch_created` (`branch_id`,`created_at`),
  KEY `idx_audit_module_action` (`module`,`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bank_accounts`
--

DROP TABLE IF EXISTS `bank_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bank_accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `bank_name` varchar(100) NOT NULL,
  `account_name` varchar(100) NOT NULL,
  `account_number` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `bank_branch_name` varchar(100) DEFAULT NULL,
  `opening_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `show_on_pos` tinyint(1) NOT NULL DEFAULT 1,
  `account_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_number` (`account_number`),
  KEY `idx_bankacc_branch` (`branch_id`),
  KEY `idx_bankacc_status` (`status`),
  KEY `idx_ba_del_status_id` (`deleted_at`,`status`,`id`),
  KEY `idx_ba_branch_del` (`branch_id`,`deleted_at`),
  KEY `idx_ba_account_del` (`account_id`,`deleted_at`),
  KEY `idx_show_on_pos` (`show_on_pos`),
  CONSTRAINT `bank_accounts_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `bank_accounts_ibfk_2` FOREIGN KEY (`account_id`) REFERENCES `chart_of_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bank_deposits`
--

DROP TABLE IF EXISTS `bank_deposits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bank_deposits` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `deposit_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned NOT NULL,
  `deposit_date` date NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `source_type` enum('active_drawer','closed_day','other_cash') NOT NULL DEFAULT 'active_drawer',
  `business_day_id` bigint(20) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `deposit_no` (`deposit_no`),
  KEY `business_day_id` (`business_day_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_dep_bank` (`bank_account_id`),
  KEY `idx_dep_branch` (`branch_id`),
  KEY `idx_bd_ba_date` (`bank_account_id`,`deposit_date`),
  KEY `idx_bd_source_bday` (`source_type`,`business_day_id`),
  CONSTRAINT `bank_deposits_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `bank_deposits_ibfk_2` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`),
  CONSTRAINT `bank_deposits_ibfk_3` FOREIGN KEY (`business_day_id`) REFERENCES `business_days` (`id`),
  CONSTRAINT `bank_deposits_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bank_reconciliation_items`
--

DROP TABLE IF EXISTS `bank_reconciliation_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bank_reconciliation_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `reconciliation_id` bigint(20) unsigned NOT NULL,
  `journal_line_id` bigint(20) unsigned NOT NULL,
  `is_cleared` tinyint(1) NOT NULL DEFAULT 0,
  `cleared_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_bri_rec` (`reconciliation_id`),
  KEY `idx_bri_line` (`journal_line_id`),
  CONSTRAINT `bank_reconciliation_items_ibfk_1` FOREIGN KEY (`reconciliation_id`) REFERENCES `bank_reconciliations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `bank_reconciliation_items_ibfk_2` FOREIGN KEY (`journal_line_id`) REFERENCES `journal_lines` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bank_reconciliations`
--

DROP TABLE IF EXISTS `bank_reconciliations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bank_reconciliations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `reconciliation_no` varchar(50) NOT NULL,
  `bank_account_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `statement_start_date` date NOT NULL,
  `statement_end_date` date NOT NULL,
  `statement_opening_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `statement_closing_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `book_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `cleared_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `outstanding_deposits` decimal(12,2) NOT NULL DEFAULT 0.00,
  `outstanding_payments` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reconciliation_difference` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','completed') NOT NULL DEFAULT 'draft',
  `reconciled_at` datetime DEFAULT NULL,
  `reconciled_by` int(10) unsigned DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `reconciliation_no` (`reconciliation_no`),
  KEY `created_by` (`created_by`),
  KEY `reconciled_by` (`reconciled_by`),
  KEY `idx_brec_bank_status` (`bank_account_id`,`status`),
  CONSTRAINT `bank_reconciliations_ibfk_1` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`),
  CONSTRAINT `bank_reconciliations_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `bank_reconciliations_ibfk_3` FOREIGN KEY (`reconciled_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bank_transfers`
--

DROP TABLE IF EXISTS `bank_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bank_transfers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `transfer_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `from_bank_account_id` int(10) unsigned NOT NULL,
  `to_bank_account_id` int(10) unsigned NOT NULL,
  `transfer_date` date NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `transfer_charges` decimal(12,2) NOT NULL DEFAULT 0.00,
  `charge_account_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('completed','reversed') NOT NULL DEFAULT 'completed',
  `reversal_journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversed_at` datetime DEFAULT NULL,
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversal_reason` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_transfer_no` (`transfer_no`),
  KEY `idx_bt_from_bank` (`from_bank_account_id`),
  KEY `idx_bt_to_bank` (`to_bank_account_id`),
  KEY `idx_bt_branch` (`branch_id`),
  KEY `idx_bt_date` (`transfer_date`),
  KEY `idx_bt_status` (`status`),
  KEY `idx_bt_journal_entry` (`journal_entry_id`),
  KEY `idx_bt_created_by` (`created_by`),
  KEY `idx_bt_branch_status_date` (`branch_id`,`status`,`transfer_date`),
  CONSTRAINT `fk_bt_from_bank` FOREIGN KEY (`from_bank_account_id`) REFERENCES `bank_accounts` (`id`),
  CONSTRAINT `fk_bt_to_bank` FOREIGN KEY (`to_bank_account_id`) REFERENCES `bank_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `branch_inventory`
--

DROP TABLE IF EXISTS `branch_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `branch_inventory` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `in_transit_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `damaged_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `low_stock_threshold` decimal(12,2) NOT NULL DEFAULT 10.00,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_branch_product` (`branch_id`,`product_id`),
  KEY `fk_bi_product` (`product_id`),
  CONSTRAINT `fk_bi_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bi_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `branches`
--

DROP TABLE IF EXISTS `branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `branches` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(20) NOT NULL,
  `address` text DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  KEY `idx_branches_status` (`status`),
  KEY `idx_branches_deleted` (`deleted_at`),
  KEY `idx_branches_del_stat_id` (`deleted_at`,`status`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `business_days`
--

DROP TABLE IF EXISTS `business_days`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `business_days` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL,
  `business_date` date NOT NULL,
  `opening_cash` decimal(12,2) NOT NULL DEFAULT 20000.00,
  `expected_cash` decimal(12,2) NOT NULL DEFAULT 0.00,
  `actual_cash` decimal(12,2) DEFAULT NULL,
  `card_settlement_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `shortage_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `overage_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `retained_cash` decimal(12,2) NOT NULL DEFAULT 20000.00,
  `cash_to_deposit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('open','closed') NOT NULL DEFAULT 'open',
  `opened_by` int(10) unsigned NOT NULL,
  `closed_by` int(10) unsigned DEFAULT NULL,
  `opened_at` datetime NOT NULL DEFAULT current_timestamp(),
  `closed_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `cash_denominations` longtext DEFAULT NULL,
  `split_transfers` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `opened_by` (`opened_by`),
  KEY `closed_by` (`closed_by`),
  KEY `idx_bday_branch_status` (`branch_id`,`status`),
  KEY `idx_bday_date` (`business_date`),
  KEY `idx_bday_branch_status_id` (`branch_id`,`status`,`id`),
  KEY `idx_bday_branch_date` (`branch_id`,`business_date`),
  CONSTRAINT `business_days_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `business_days_ibfk_2` FOREIGN KEY (`opened_by`) REFERENCES `users` (`id`),
  CONSTRAINT `business_days_ibfk_3` FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `card_machines`
--

DROP TABLE IF EXISTS `card_machines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `card_machines` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `name` varchar(100) NOT NULL,
  `terminal_id` varchar(50) NOT NULL,
  `bank_account_id` int(10) unsigned NOT NULL,
  `bank_provider` varchar(100) NOT NULL,
  `fee_percentage` decimal(5,2) NOT NULL DEFAULT 0.00,
  `fixed_fee` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cm_branch_status` (`branch_id`,`status`),
  KEY `idx_cm_bank_account` (`bank_account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `card_processors`
--

DROP TABLE IF EXISTS `card_processors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `card_processors` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `processor_code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `merchant_id` varchar(100) DEFAULT NULL,
  `default_bank_account_id` int(10) unsigned DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `processor_code` (`processor_code`),
  KEY `idx_cp_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `card_settlement_items`
--

DROP TABLE IF EXISTS `card_settlement_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `card_settlement_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `settlement_id` bigint(20) unsigned NOT NULL,
  `payment_id` bigint(20) unsigned NOT NULL,
  `gross_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_csi_settlement` (`settlement_id`),
  KEY `idx_csi_payment` (`payment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `card_settlements`
--

DROP TABLE IF EXISTS `card_settlements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `card_settlements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `settlement_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `processor_id` int(10) unsigned DEFAULT NULL,
  `bank_account_id` int(10) unsigned NOT NULL,
  `settlement_date` date NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `gross_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `processing_fee` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_bank_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','posted','reversed') NOT NULL DEFAULT 'draft',
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `settlement_no` (`settlement_no`),
  KEY `idx_cs_branch` (`branch_id`),
  KEY `idx_cs_processor` (`processor_id`),
  KEY `idx_cs_bank_acc` (`bank_account_id`),
  KEY `idx_cs_status` (`status`),
  KEY `idx_cs_date` (`settlement_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `cash_drawer_movements`
--

DROP TABLE IF EXISTS `cash_drawer_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cash_drawer_movements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `business_day_id` bigint(20) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `movement_type` varchar(50) NOT NULL,
  `source_type` varchar(50) DEFAULT NULL,
  `source_id` bigint(20) unsigned DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL,
  `direction` enum('in','out') NOT NULL,
  `reason` varchar(255) NOT NULL,
  `notes` text DEFAULT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_cdm_bday` (`business_day_id`),
  KEY `idx_cdm_branch` (`branch_id`),
  KEY `idx_cdm_type` (`movement_type`),
  KEY `idx_cdm_source` (`source_type`,`source_id`),
  KEY `idx_cdm_bday_id` (`business_day_id`,`id`),
  KEY `idx_cdm_bday_type` (`business_day_id`,`movement_type`),
  CONSTRAINT `cash_drawer_movements_ibfk_1` FOREIGN KEY (`business_day_id`) REFERENCES `business_days` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cash_drawer_movements_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `cash_drawer_movements_ibfk_3` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `name` varchar(100) NOT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_categories_name` (`name`),
  KEY `idx_categories_status` (`status`),
  KEY `idx_categories_branch_name` (`branch_id`,`name`),
  KEY `idx_categories_branch_status` (`branch_id`,`status`),
  CONSTRAINT `fk_categories_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts`
--

DROP TABLE IF EXISTS `chart_of_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chart_of_accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_code` varchar(20) NOT NULL,
  `account_name` varchar(100) NOT NULL,
  `account_type` enum('asset','liability','equity','income','expense') NOT NULL,
  `parent_id` int(10) unsigned DEFAULT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_code` (`account_code`),
  KEY `parent_id` (`parent_id`),
  KEY `idx_coa_code` (`account_code`),
  KEY `idx_coa_type` (`account_type`),
  KEY `idx_coa_branch` (`branch_id`),
  KEY `idx_coa_stat_type` (`status`,`account_type`),
  KEY `idx_coa_branch_status` (`branch_id`,`status`),
  KEY `idx_coa_name` (`account_name`),
  CONSTRAINT `chart_of_accounts_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `chart_of_accounts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `chart_of_accounts_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_cheques`
--

DROP TABLE IF EXISTS `customer_cheques`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_cheques` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `cheque_no` varchar(100) NOT NULL,
  `customer_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_name` varchar(100) DEFAULT NULL,
  `cheque_date` date NOT NULL,
  `received_date` date NOT NULL,
  `amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payment_no` varchar(100) DEFAULT NULL,
  `customer_credit_ledger_id` bigint(20) unsigned DEFAULT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `deposit_date` date DEFAULT NULL,
  `deposit_ref` varchar(100) DEFAULT NULL,
  `deposited_at` datetime DEFAULT NULL,
  `deposited_by` int(10) unsigned DEFAULT NULL,
  `cleared_date` date DEFAULT NULL,
  `bank_ref` varchar(100) DEFAULT NULL,
  `cleared_at` datetime DEFAULT NULL,
  `cleared_by` int(10) unsigned DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('in_hand','deposited','cleared','returned','cancelled') NOT NULL DEFAULT 'in_hand',
  `return_reason` varchar(255) DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancelled_by` int(10) unsigned DEFAULT NULL,
  `returned_at` datetime DEFAULT NULL,
  `returned_by` int(10) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cust_chq_cust` (`customer_id`),
  KEY `idx_cust_chq_branch` (`branch_id`),
  KEY `idx_cust_chq_status` (`status`),
  KEY `idx_cc_status_del` (`status`,`deleted_at`),
  KEY `idx_cc_branch_status` (`branch_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_credit_ledger`
--

DROP TABLE IF EXISTS `customer_credit_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_credit_ledger` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `customer_id` int(10) unsigned NOT NULL,
  `transaction_type` enum('credit_sale','payment','opening_balance','adjustment','cheque_return') NOT NULL DEFAULT 'payment',
  `payment_method` varchar(50) DEFAULT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `invoice_total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `amount_paid` decimal(12,2) NOT NULL DEFAULT 0.00,
  `amount_due` decimal(12,2) NOT NULL DEFAULT 0.00,
  `balance_after` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `user_id` int(10) unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_ccl_branch` (`branch_id`),
  KEY `fk_ccl_user` (`user_id`),
  KEY `idx_ccl_customer` (`customer_id`),
  KEY `idx_ccl_type` (`transaction_type`),
  KEY `idx_ccl_cust_id` (`customer_id`,`id`),
  CONSTRAINT `fk_ccl_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_ccl_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ccl_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_credit_notes`
--

DROP TABLE IF EXISTS `customer_credit_notes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_credit_notes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `credit_note_no` varchar(50) NOT NULL,
  `sales_return_id` bigint(20) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `customer_id` int(10) unsigned NOT NULL DEFAULT 1,
  `original_sale_id` bigint(20) unsigned DEFAULT NULL,
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `redeemed_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `remaining_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('available','partially_redeemed','fully_redeemed','cancelled') NOT NULL DEFAULT 'available',
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `credit_note_no` (`credit_note_no`),
  KEY `idx_ccn_branch` (`branch_id`),
  KEY `idx_ccn_customer` (`customer_id`),
  KEY `idx_ccn_status` (`status`),
  KEY `idx_ccn_return` (`sales_return_id`),
  KEY `idx_ccn_original_sale` (`original_sale_id`),
  KEY `idx_ccn_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customer_credit_redemptions`
--

DROP TABLE IF EXISTS `customer_credit_redemptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_credit_redemptions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `credit_note_id` bigint(20) unsigned NOT NULL,
  `sale_id` bigint(20) unsigned NOT NULL,
  `payment_id` bigint(20) unsigned DEFAULT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `redeemed_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `previous_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `balance_after` decimal(12,2) NOT NULL DEFAULT 0.00,
  `user_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_ccr_note` (`credit_note_id`),
  KEY `idx_ccr_sale` (`sale_id`),
  KEY `idx_ccr_branch` (`branch_id`),
  KEY `idx_ccr_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `customer_code` varchar(50) NOT NULL,
  `name` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `phone_normalized` varchar(30) DEFAULT NULL,
  `whatsapp` varchar(30) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `card_barcode` varchar(100) DEFAULT NULL,
  `credit_limit` decimal(12,2) DEFAULT NULL,
  `credit_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `is_walkin` tinyint(1) NOT NULL DEFAULT 0,
  `is_loyalty` tinyint(1) NOT NULL DEFAULT 0,
  `loyalty_discount_override` decimal(5,2) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `online_registered_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `customer_code` (`customer_code`),
  UNIQUE KEY `card_barcode` (`card_barcode`),
  KEY `idx_cust_barcode` (`card_barcode`),
  KEY `idx_cust_phone` (`phone`),
  KEY `idx_cust_name` (`name`),
  KEY `idx_cust_status` (`status`),
  KEY `idx_cust_deleted` (`deleted_at`),
  KEY `idx_customers_loyalty` (`is_loyalty`),
  KEY `idx_cust_del_stat_id` (`deleted_at`,`status`,`id`),
  KEY `idx_cust_phone_norm` (`phone_normalized`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `damaged_stock`
--

DROP TABLE IF EXISTS `damaged_stock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `damaged_stock` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned DEFAULT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `stock_type` enum('damaged','wastage','expired') NOT NULL DEFAULT 'damaged',
  `cost` decimal(12,2) DEFAULT NULL,
  `sales_return_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('active','disposed') NOT NULL DEFAULT 'active',
  `reason` varchar(255) DEFAULT NULL,
  `logged_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `disposed_at` datetime DEFAULT NULL,
  `disposed_by` int(10) unsigned DEFAULT NULL,
  `disposal_notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `sales_return_id` (`sales_return_id`),
  KEY `logged_by` (`logged_by`),
  KEY `idx_damaged_branch` (`branch_id`),
  KEY `idx_damaged_product` (`product_id`),
  KEY `idx_ds_branch_id` (`branch_id`,`id`),
  KEY `idx_ds_branch_status_id` (`branch_id`,`status`,`id`),
  CONSTRAINT `damaged_stock_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `damaged_stock_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `damaged_stock_ibfk_3` FOREIGN KEY (`sales_return_id`) REFERENCES `sales_returns` (`id`) ON DELETE SET NULL,
  CONSTRAINT `damaged_stock_ibfk_4` FOREIGN KEY (`logged_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `discount_rule_targets`
--

DROP TABLE IF EXISTS `discount_rule_targets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `discount_rule_targets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `rule_id` int(10) unsigned NOT NULL,
  `target_type` enum('product','category','brand','supplier','lot','get_product','get_category') NOT NULL DEFAULT 'product',
  `target_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_target_lookup` (`rule_id`,`target_type`,`target_id`),
  KEY `idx_target_entity` (`target_type`,`target_id`),
  CONSTRAINT `discount_rule_targets_ibfk_1` FOREIGN KEY (`rule_id`) REFERENCES `discount_rules` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `discount_rules`
--

DROP TABLE IF EXISTS `discount_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `discount_rules` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `rule_code` varchar(50) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `rule_type` enum('item','category','brand','supplier','invoice','quantity','bogo','bundle','customer','payment_method','coupon') NOT NULL DEFAULT 'item',
  `priority` int(11) NOT NULL DEFAULT 10,
  `is_exclusive` tinyint(1) NOT NULL DEFAULT 0,
  `is_stackable` tinyint(1) NOT NULL DEFAULT 1,
  `allow_manual_discount` tinyint(1) NOT NULL DEFAULT 1,
  `discount_mode` enum('percentage','fixed_amount','fixed_price','free_qty') NOT NULL DEFAULT 'percentage',
  `discount_value` decimal(12,2) NOT NULL DEFAULT 0.00,
  `max_discount_amount` decimal(12,2) DEFAULT NULL,
  `min_invoice_subtotal` decimal(12,2) NOT NULL DEFAULT 0.00,
  `min_quantity` decimal(12,2) NOT NULL DEFAULT 1.00,
  `get_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `get_discount_mode` enum('free','percentage','fixed_amount') DEFAULT NULL,
  `get_discount_value` decimal(12,2) DEFAULT NULL,
  `max_usage_total` int(11) DEFAULT NULL,
  `max_usage_per_customer` int(11) DEFAULT NULL,
  `max_usage_per_invoice` int(11) DEFAULT NULL,
  `usage_count` int(11) NOT NULL DEFAULT 0,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `days_of_week` varchar(50) DEFAULT NULL COMMENT 'Comma separated 1-7 (1=Mon, 7=Sun)',
  `branch_id` int(10) unsigned DEFAULT NULL COMMENT 'NULL for all branches',
  `customer_id` int(10) unsigned DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `coupon_code` varchar(50) DEFAULT NULL,
  `min_margin_percent` decimal(5,2) DEFAULT NULL,
  `status` enum('active','inactive','scheduled','expired','archived') NOT NULL DEFAULT 'active',
  `created_by` int(10) unsigned NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `rule_code` (`rule_code`),
  KEY `idx_disc_branch_status` (`branch_id`,`status`,`deleted_at`),
  KEY `idx_disc_dates` (`start_date`,`end_date`),
  KEY `idx_disc_coupon` (`coupon_code`),
  KEY `idx_disc_priority` (`priority`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employee_advances`
--

DROP TABLE IF EXISTS `employee_advances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employee_advances` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `advance_no` varchar(50) NOT NULL,
  `employee_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `recovered_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `remaining_amount` decimal(12,2) NOT NULL,
  `disbursement_date` date NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Cash in Hand',
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `source_account_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `recovery_period_id` int(10) unsigned DEFAULT NULL,
  `status` enum('active','fully_recovered','cancelled') NOT NULL DEFAULT 'active',
  `notes` text DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancelled_by` int(10) unsigned DEFAULT NULL,
  `cancel_reason` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `advance_no` (`advance_no`),
  KEY `idx_adv_emp` (`employee_id`),
  KEY `idx_adv_branch` (`branch_id`),
  KEY `idx_adv_status` (`status`),
  KEY `idx_emp_adv_branch_status` (`branch_id`,`status`),
  KEY `idx_emp_adv_emp_status` (`employee_id`,`status`),
  KEY `idx_emp_adv_br_stat_date` (`branch_id`,`status`,`disbursement_date`),
  CONSTRAINT `fk_adv_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employee_attendance_exceptions`
--

DROP TABLE IF EXISTS `employee_attendance_exceptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employee_attendance_exceptions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `employee_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `attendance_date` date NOT NULL,
  `exception_type` enum('absent','half_day','approved_leave','unapproved_leave') NOT NULL DEFAULT 'absent',
  `reason` varchar(255) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `is_excused` tinyint(1) NOT NULL DEFAULT 0,
  `deduction_type` enum('percentage','amount') NOT NULL DEFAULT 'percentage',
  `deduction_value` decimal(12,2) NOT NULL DEFAULT 0.00,
  `deduction_multiplier` decimal(5,2) NOT NULL DEFAULT 1.00,
  `recorded_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_emp_date` (`employee_id`,`attendance_date`),
  KEY `idx_branch_date` (`branch_id`,`attendance_date`),
  KEY `idx_date_type` (`attendance_date`,`exception_type`),
  CONSTRAINT `fk_att_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employee_chat`
--

DROP TABLE IF EXISTS `employee_chat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employee_chat` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(11) unsigned NOT NULL,
  `sender_id` int(11) unsigned NOT NULL,
  `message` text NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_chat_branch_sent` (`branch_id`,`sent_at`),
  KEY `idx_chat_sender` (`sender_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employees` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `employee_code` varchar(30) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `whatsapp` varchar(30) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `nic` varchar(30) DEFAULT NULL,
  `job_role` varchar(50) NOT NULL DEFAULT 'Sales Rep',
  `is_sales_rep` tinyint(1) NOT NULL DEFAULT 1,
  `branch_id` int(10) unsigned NOT NULL,
  `joining_date` date DEFAULT NULL,
  `basic_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `bank_name` varchar(100) DEFAULT NULL,
  `bank_account_name` varchar(150) DEFAULT NULL,
  `bank_account_no` varchar(50) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employee_code` (`employee_code`),
  KEY `idx_emp_branch` (`branch_id`),
  KEY `idx_emp_status` (`status`),
  KEY `idx_emp_sales_rep` (`is_sales_rep`),
  KEY `idx_emp_deleted` (`deleted_at`),
  KEY `idx_emp_del_branch_id` (`deleted_at`,`branch_id`,`id`),
  KEY `idx_emp_del_stat_id` (`deleted_at`,`status`,`id`),
  KEY `idx_emp_name` (`full_name`),
  KEY `idx_emp_phone` (`phone`),
  KEY `idx_emp_nic` (`nic`),
  CONSTRAINT `fk_emp_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `epf_etf_remittances`
--

DROP TABLE IF EXISTS `epf_etf_remittances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `epf_etf_remittances` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `remittance_no` varchar(50) NOT NULL,
  `payroll_period_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `remittance_type` enum('EPF','ETF','Combined') NOT NULL DEFAULT 'Combined',
  `total_employee_epf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_employer_epf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_employer_etf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(12,2) NOT NULL,
  `payment_date` date NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `etf_bank_account_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `etf_reference_no` varchar(100) DEFAULT NULL,
  `cheque_no` varchar(50) DEFAULT NULL,
  `etf_cheque_no` varchar(50) DEFAULT NULL,
  `cheque_date` date DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `remittance_no` (`remittance_no`),
  KEY `idx_rem_period` (`payroll_period_id`),
  KEY `idx_rem_type` (`remittance_type`),
  KEY `idx_rem_br_date` (`branch_id`,`payment_date`),
  CONSTRAINT `fk_rem_period` FOREIGN KEY (`payroll_period_id`) REFERENCES `payroll_periods` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `error_logs`
--

DROP TABLE IF EXISTS `error_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `error_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned DEFAULT NULL,
  `error_level` varchar(20) NOT NULL,
  `message` text NOT NULL,
  `file` varchar(255) DEFAULT NULL,
  `line` int(10) unsigned DEFAULT NULL,
  `trace` longtext DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_error_level` (`error_level`),
  KEY `idx_error_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `expense_attachments`
--

DROP TABLE IF EXISTS `expense_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expense_attachments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `expense_id` bigint(20) unsigned NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `file_type` varchar(50) NOT NULL,
  `file_size` int(10) unsigned NOT NULL,
  `uploaded_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_expa_expense_id` (`expense_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `expense_categories`
--

DROP TABLE IF EXISTS `expense_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expense_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(50) NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `description` text DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `deleted_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  KEY `idx_expcat_status` (`status`),
  KEY `idx_expcat_account` (`account_id`),
  KEY `idx_expcat_del_status` (`deleted_at`,`status`,`name`),
  CONSTRAINT `expense_categories_ibfk_1` FOREIGN KEY (`account_id`) REFERENCES `chart_of_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `expense_payments`
--

DROP TABLE IF EXISTS `expense_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expense_payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `payment_no` varchar(50) NOT NULL,
  `expense_id` bigint(20) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `payment_date` date NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'cash_in_hand',
  `payment_account_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `business_day_id` bigint(20) unsigned DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('posted','reversed') NOT NULL DEFAULT 'posted',
  `reversed_at` datetime DEFAULT NULL,
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversal_reason` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `idx_expp_exp_id` (`expense_id`),
  KEY `idx_expp_branch_date` (`branch_id`,`payment_date`),
  KEY `idx_expp_method` (`payment_method`),
  KEY `idx_expp_bday` (`business_day_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expenses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `expense_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `expense_date` date NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'cash_drawer',
  `payment_account_id` int(10) unsigned DEFAULT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL,
  `paid_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payee` varchar(150) NOT NULL,
  `description` text NOT NULL,
  `vendor_supplier` varchar(150) DEFAULT NULL,
  `invoice_ref` varchar(100) DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `status` enum('draft','posted','partially_paid','paid','reversed') NOT NULL DEFAULT 'posted',
  `business_day_id` bigint(20) unsigned DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversal_journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversed_at` datetime DEFAULT NULL,
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversal_reason` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `expense_no` (`expense_no`),
  KEY `idx_exp_branch_date` (`branch_id`,`expense_date`),
  KEY `idx_exp_status_date` (`status`,`expense_date`),
  KEY `idx_exp_category` (`category_id`),
  KEY `idx_exp_account` (`account_id`),
  KEY `idx_exp_pay_acc` (`payment_account_id`),
  KEY `idx_exp_method` (`payment_method`),
  KEY `idx_exp_bday` (`business_day_id`),
  KEY `idx_exp_del` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `gift_vouchers`
--

DROP TABLE IF EXISTS `gift_vouchers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gift_vouchers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `voucher_code` varchar(100) NOT NULL,
  `amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Cash Drawer',
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `issue_date` date NOT NULL,
  `expiry_date` date NOT NULL,
  `status` enum('active','redeemed','expired','cancelled') NOT NULL DEFAULT 'active',
  `created_by` int(10) unsigned NOT NULL,
  `sale_id` bigint(20) unsigned DEFAULT NULL,
  `redeemed_sale_id` bigint(20) unsigned DEFAULT NULL,
  `redeemed_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `voucher_code` (`voucher_code`),
  KEY `fk_gv_created_by` (`created_by`),
  KEY `fk_gv_redeemed_sale` (`redeemed_sale_id`),
  KEY `idx_gv_code` (`voucher_code`),
  KEY `idx_gv_status` (`status`),
  KEY `idx_gv_expiry` (`expiry_date`),
  KEY `idx_gv_del_status_id` (`deleted_at`,`status`,`id`),
  KEY `idx_gv_code_del` (`voucher_code`,`deleted_at`),
  KEY `idx_gv_sale_id` (`sale_id`),
  CONSTRAINT `fk_gv_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_gv_redeemed_sale` FOREIGN KEY (`redeemed_sale_id`) REFERENCES `sales` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `grn_items`
--

DROP TABLE IF EXISTS `grn_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `grn_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `grn_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `batch_number` varchar(100) DEFAULT NULL,
  `line_total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `lot_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_gi_product` (`product_id`),
  KEY `fk_gi_lot` (`lot_id`),
  KEY `idx_gi_grn` (`grn_id`),
  KEY `idx_grn_items_batch` (`batch_number`),
  CONSTRAINT `fk_gi_grn` FOREIGN KEY (`grn_id`) REFERENCES `grns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_gi_lot` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_gi_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `grns`
--

DROP TABLE IF EXISTS `grns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `grns` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `grn_number` varchar(50) NOT NULL,
  `po_id` int(10) unsigned DEFAULT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `supplier_invoice_no` varchar(100) NOT NULL,
  `supplier_invoice_date` date DEFAULT NULL,
  `received_date` date NOT NULL,
  `payment_due_date` date DEFAULT NULL,
  `actual_grn_total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `paid_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payment_status` enum('unpaid','partially_paid','paid') NOT NULL DEFAULT 'unpaid',
  `supplier_invoice_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `difference_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `difference_reason` varchar(100) NOT NULL DEFAULT 'None',
  `notes` text DEFAULT NULL,
  `status` enum('Draft','Approved','Cancelled') NOT NULL DEFAULT 'Draft',
  `created_by` int(10) unsigned NOT NULL,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `grn_number` (`grn_number`),
  KEY `fk_grn_po` (`po_id`),
  KEY `fk_grn_created_by` (`created_by`),
  KEY `fk_grn_approved_by` (`approved_by`),
  KEY `idx_grn_supplier` (`supplier_id`),
  KEY `idx_grn_branch` (`branch_id`),
  KEY `idx_grn_invoice` (`supplier_invoice_no`),
  KEY `idx_grn_status` (`status`),
  KEY `idx_grns_payment_due_date` (`payment_due_date`),
  KEY `idx_grn_br_id` (`branch_id`,`id`),
  KEY `idx_grn_br_status` (`branch_id`,`status`),
  KEY `idx_grn_br_supp` (`branch_id`,`supplier_id`),
  KEY `idx_grn_br_stat_recdate` (`branch_id`,`status`,`received_date`),
  KEY `idx_grn_recdate` (`received_date`),
  CONSTRAINT `fk_grn_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_grn_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `fk_grn_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_grn_po` FOREIGN KEY (`po_id`) REFERENCES `purchase_orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_grn_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `journal_entries`
--

DROP TABLE IF EXISTS `journal_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `journal_entries` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `entry_number` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `entry_date` date NOT NULL,
  `source_type` varchar(50) NOT NULL DEFAULT 'manual',
  `source_id` bigint(20) unsigned DEFAULT NULL,
  `description` text NOT NULL,
  `total_debit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_credit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `posting_status` enum('draft','posted','reversed') NOT NULL DEFAULT 'posted',
  `reversed_journal_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `entry_number` (`entry_number`),
  KEY `created_by` (`created_by`),
  KEY `idx_je_number` (`entry_number`),
  KEY `idx_je_branch` (`branch_id`),
  KEY `idx_je_source` (`source_type`,`source_id`),
  KEY `idx_je_date` (`entry_date`),
  KEY `idx_je_status_date` (`posting_status`,`entry_date`),
  KEY `idx_je_branch_status_date` (`branch_id`,`posting_status`,`entry_date`),
  KEY `idx_je_branch_source` (`branch_id`,`source_type`),
  KEY `idx_je_date_id` (`entry_date`,`id`),
  KEY `idx_je_stat_date_id` (`posting_status`,`entry_date`,`id`),
  CONSTRAINT `journal_entries_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `journal_entries_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `journal_lines`
--

DROP TABLE IF EXISTS `journal_lines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `journal_lines` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `journal_entry_id` bigint(20) unsigned NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `debit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `credit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `memo` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_jl_entry` (`journal_entry_id`),
  KEY `idx_jl_account` (`account_id`),
  KEY `idx_jl_acc_je` (`account_id`,`journal_entry_id`),
  KEY `idx_jl_je_acc` (`journal_entry_id`,`account_id`),
  KEY `idx_jl_acc_debit_credit` (`account_id`,`debit`,`credit`),
  CONSTRAINT `journal_lines_ibfk_1` FOREIGN KEY (`journal_entry_id`) REFERENCES `journal_entries` (`id`) ON DELETE CASCADE,
  CONSTRAINT `journal_lines_ibfk_2` FOREIGN KEY (`account_id`) REFERENCES `chart_of_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `koko_transactions`
--

DROP TABLE IF EXISTS `koko_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `koko_transactions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned DEFAULT NULL,
  `invoice_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `currency` varchar(10) NOT NULL DEFAULT 'LKR',
  `customer_phone` varchar(30) DEFAULT NULL,
  `customer_name` varchar(150) DEFAULT NULL,
  `koko_order_id` varchar(100) NOT NULL,
  `koko_payment_id` varchar(100) DEFAULT NULL,
  `koko_trn_id` varchar(100) DEFAULT NULL,
  `payment_url` text DEFAULT NULL,
  `qr_data` text DEFAULT NULL,
  `data_string` text DEFAULT NULL,
  `signature` text DEFAULT NULL,
  `response_signature` text DEFAULT NULL,
  `channel` enum('qr','link','sms','direct') NOT NULL DEFAULT 'qr',
  `status` enum('initiated','pending','paid','failed','cancelled','expired') NOT NULL DEFAULT 'pending',
  `response_payload` longtext DEFAULT NULL,
  `order_view_response` longtext DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `is_settled` tinyint(1) NOT NULL DEFAULT 0,
  `settled_at` datetime DEFAULT NULL,
  `settlement_bank_account_id` int(10) unsigned DEFAULT NULL,
  `settlement_ref` varchar(100) DEFAULT NULL,
  `settlement_journal_id` int(10) unsigned DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `koko_order_id` (`koko_order_id`),
  KEY `idx_koko_invoice` (`invoice_no`),
  KEY `idx_koko_order` (`koko_order_id`),
  KEY `idx_koko_status` (`status`),
  KEY `idx_koko_branch` (`branch_id`),
  KEY `idx_koko_sale` (`sale_id`),
  KEY `idx_koko_trn` (`koko_trn_id`),
  KEY `idx_koko_settled` (`is_settled`),
  KEY `idx_koko_branch_date` (`branch_id`,`created_at`),
  KEY `idx_koko_status_settled` (`status`,`is_settled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `monthly\_sales\_targets`
--

DROP TABLE IF EXISTS `monthly\_sales\_targets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `monthly\_sales\_targets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch\_id` int(10) unsigned NOT NULL,
  `year` smallint(5) unsigned NOT NULL,
  `month` tinyint(3) unsigned NOT NULL,
  `target\_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `notes` varchar(255) DEFAULT NULL,
  `created\_by` int(10) unsigned NOT NULL,
  `updated\_by` int(10) unsigned DEFAULT NULL,
  `created\_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated\_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq\_branch\_year\_month` (`branch\_id`,`year`,`month`),
  KEY `idx\_mst\_branch\_year` (`branch\_id`,`year`),
  CONSTRAINT `fk\_mst\_branch` FOREIGN KEY (`branch\_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `monthly_sales_targets`
--

DROP TABLE IF EXISTS `monthly_sales_targets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `monthly_sales_targets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL,
  `year` smallint(5) unsigned NOT NULL,
  `month` tinyint(3) unsigned NOT NULL,
  `target_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `updated_by` int(10) unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_branch_year_month` (`branch_id`,`year`,`month`),
  KEY `idx_mst_branch_year` (`branch_id`,`year`),
  CONSTRAINT `fk_mst_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `nav_wallpaper_cache`
--

DROP TABLE IF EXISTS `nav_wallpaper_cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nav_wallpaper_cache` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `image_url` varchar(500) NOT NULL,
  `thumb_url` varchar(500) DEFAULT NULL,
  `photographer` varchar(255) DEFAULT NULL,
  `fetched_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_attribute_values`
--

DROP TABLE IF EXISTS `online_attribute_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_attribute_values` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `attribute_id` int(10) unsigned NOT NULL,
  `value` varchar(100) NOT NULL,
  `color_code` varchar(30) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_online_attr_val` (`attribute_id`,`value`),
  KEY `idx_oav_attr` (`attribute_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_attributes`
--

DROP TABLE IF EXISTS `online_attributes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_attributes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `slug` varchar(100) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_online_attr_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_bank_accounts`
--

DROP TABLE IF EXISTS `online_bank_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_bank_accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_name` varchar(150) NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_number` varchar(50) NOT NULL,
  `branch_name` varchar(100) DEFAULT NULL,
  `swift_code` varchar(30) DEFAULT NULL,
  `currency` varchar(10) NOT NULL DEFAULT 'LKR',
  `opening_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `current_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `gl_account_id` int(10) unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_bank_acc_num` (`account_number`),
  KEY `idx_onl_bank_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_bank_reconciliations`
--

DROP TABLE IF EXISTS `online_bank_reconciliations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_bank_reconciliations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `reconciliation_number` varchar(50) NOT NULL,
  `bank_account_id` int(10) unsigned NOT NULL,
  `statement_date` date NOT NULL,
  `statement_opening_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `statement_ending_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `gl_calculated_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `difference` decimal(14,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','reconciled') NOT NULL DEFAULT 'draft',
  `reconciled_transactions_count` int(10) unsigned NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `reconciled_by` varchar(100) DEFAULT NULL,
  `reconciled_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_rec_number` (`reconciliation_number`),
  KEY `idx_onl_rec_bank` (`bank_account_id`),
  KEY `idx_onl_rec_date` (`statement_date`),
  KEY `idx_onl_rec_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_bank_slips`
--

DROP TABLE IF EXISTS `online_bank_slips`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_bank_slips` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `payment_id` bigint(20) unsigned DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `file_path` varchar(255) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_size` int(10) unsigned NOT NULL DEFAULT 0,
  `mime_type` varchar(50) NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('pending_review','approved','rejected') NOT NULL DEFAULT 'pending_review',
  `reviewed_by` varchar(100) DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  `rejection_reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_slip_order` (`order_id`),
  KEY `idx_slip_status` (`status`),
  KEY `idx_slip_payment` (`payment_id`),
  CONSTRAINT `fk_slip_order` FOREIGN KEY (`order_id`) REFERENCES `online_orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_bank_transactions`
--

DROP TABLE IF EXISTS `online_bank_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_bank_transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `bank_account_id` int(10) unsigned NOT NULL,
  `transaction_date` date NOT NULL,
  `transaction_type` enum('deposit','withdrawal','transfer_in','transfer_out','gateway_settlement','cod_remittance','expense_payment','fee','refund') NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `description` varchar(255) NOT NULL,
  `source_type` varchar(50) DEFAULT NULL,
  `source_id` bigint(20) unsigned DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `is_reconciled` tinyint(1) NOT NULL DEFAULT 0,
  `reconciliation_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` varchar(100) NOT NULL DEFAULT 'System',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_bt_bank` (`bank_account_id`),
  KEY `idx_onl_bt_date` (`transaction_date`),
  KEY `idx_onl_bt_recon` (`is_reconciled`,`reconciliation_id`),
  KEY `idx_onl_bt_je` (`journal_entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_brands`
--

DROP TABLE IF EXISTS `online_brands`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_brands` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `slug` varchar(160) NOT NULL,
  `logo_path` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_online_brand_slug` (`slug`),
  KEY `idx_online_brand_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_cart`
--

DROP TABLE IF EXISTS `online_cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_cart` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `session_token` varchar(64) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_cart_cust` (`customer_id`),
  KEY `idx_cart_token` (`session_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_cart_items`
--

DROP TABLE IF EXISTS `online_cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_cart_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `cart_id` bigint(20) unsigned NOT NULL,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `quantity` int(10) unsigned NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_cart_items_cart` (`cart_id`),
  KEY `idx_cart_items_prod` (`online_product_id`,`online_variant_id`),
  CONSTRAINT `fk_cart_items_parent` FOREIGN KEY (`cart_id`) REFERENCES `online_cart` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_categories`
--

DROP TABLE IF EXISTS `online_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(150) NOT NULL,
  `slug` varchar(150) NOT NULL,
  `image_path` varchar(255) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `icon_svg` text DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cat_slug` (`slug`),
  KEY `idx_cat_parent` (`parent_id`),
  KEY `idx_cat_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_coa`
--

DROP TABLE IF EXISTS `online_coa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_coa` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_code` varchar(20) NOT NULL,
  `account_name` varchar(150) NOT NULL,
  `account_type` enum('asset','liability','equity','revenue','expense') NOT NULL,
  `normal_balance` enum('debit','credit') NOT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT 1,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_coa_code` (`account_code`),
  KEY `idx_onl_coa_type` (`account_type`),
  KEY `idx_onl_coa_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_couriers`
--

DROP TABLE IF EXISTS `online_couriers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_couriers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(50) NOT NULL,
  `contact_phone` varchar(30) DEFAULT NULL,
  `contact_email` varchar(100) DEFAULT NULL,
  `tracking_url_template` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_courier_code` (`code`),
  KEY `idx_onl_courier_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_customer_addresses`
--

DROP TABLE IF EXISTS `online_customer_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_customer_addresses` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `customer_id` int(10) unsigned NOT NULL,
  `label` varchar(50) NOT NULL DEFAULT 'Home',
  `recipient_name` varchar(150) NOT NULL,
  `recipient_phone` varchar(30) NOT NULL,
  `address_line1` varchar(255) NOT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city` varchar(100) NOT NULL,
  `district` varchar(100) NOT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `delivery_instructions` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_onl_addr_cust` (`customer_id`,`deleted_at`),
  KEY `idx_onl_addr_default` (`customer_id`,`is_default`),
  CONSTRAINT `fk_onl_addr_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_customer_otps`
--

DROP TABLE IF EXISTS `online_customer_otps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_customer_otps` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `phone` varchar(30) NOT NULL,
  `otp_code` varchar(10) NOT NULL,
  `action` varchar(30) NOT NULL DEFAULT 'login',
  `expires_at` datetime NOT NULL,
  `is_verified` tinyint(1) NOT NULL DEFAULT 0,
  `verified_at` datetime DEFAULT NULL,
  `attempts` int(11) NOT NULL DEFAULT 0,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_phone_code` (`phone`,`otp_code`),
  KEY `idx_expires` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_customer_sessions`
--

DROP TABLE IF EXISTS `online_customer_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_customer_sessions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `customer_id` int(10) unsigned NOT NULL,
  `session_token` varchar(64) NOT NULL,
  `phone` varchar(30) NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `last_activity_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_sess_token` (`session_token`),
  KEY `idx_onl_sess_cust` (`customer_id`),
  KEY `idx_onl_sess_expires` (`expires_at`),
  CONSTRAINT `fk_onl_sess_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_expenses`
--

DROP TABLE IF EXISTS `online_expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_expenses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `expense_number` varchar(50) NOT NULL,
  `expense_date` date NOT NULL,
  `category` enum('packaging','courier_fee','gateway_fee','marketing_ads','hosting_software','admin_general','other') NOT NULL,
  `amount` decimal(14,2) NOT NULL,
  `payment_method` enum('bank_transfer','card','cash','cod_deduction') NOT NULL DEFAULT 'bank_transfer',
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `payee` varchar(150) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `description` text NOT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` varchar(100) NOT NULL DEFAULT 'Staff',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_exp_number` (`expense_number`),
  KEY `idx_onl_exp_date` (`expense_date`),
  KEY `idx_onl_exp_cat` (`category`),
  KEY `idx_onl_exp_je` (`journal_entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_inventory`
--

DROP TABLE IF EXISTS `online_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_inventory` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reserved_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `in_transit_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `low_stock_threshold` decimal(12,2) NOT NULL DEFAULT 5.00,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_inv_prod_var` (`online_product_id`,`online_variant_id`),
  KEY `idx_onl_inv_variant` (`online_variant_id`),
  CONSTRAINT `fk_onl_inv_product` FOREIGN KEY (`online_product_id`) REFERENCES `online_products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_onl_inv_variant` FOREIGN KEY (`online_variant_id`) REFERENCES `online_product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_inventory_movements`
--

DROP TABLE IF EXISTS `online_inventory_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_inventory_movements` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `lot_id` int(10) unsigned DEFAULT NULL,
  `movement_type` enum('transfer_in','transfer_shortage','transfer_damage','transfer_rejected','order_reserved','order_released','order_dispatched','order_returned','manual_adjustment') NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `balance_after` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reference_type` varchar(50) NOT NULL DEFAULT 'stock_transfer',
  `reference_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_mov_prod` (`online_product_id`),
  KEY `idx_onl_mov_var` (`online_variant_id`),
  KEY `idx_onl_mov_lot` (`lot_id`),
  KEY `idx_onl_mov_type` (`movement_type`),
  KEY `idx_onl_mov_ref` (`reference_type`,`reference_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_journal_entries`
--

DROP TABLE IF EXISTS `online_journal_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_journal_entries` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `entry_number` varchar(50) NOT NULL,
  `entry_date` date NOT NULL,
  `source_type` enum('order_sale','order_cogs','payment_clearing','cod_remittance','gateway_settlement','order_refund','order_return','expense','manual','reversal') NOT NULL,
  `source_id` bigint(20) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `description` text NOT NULL,
  `total_debit` decimal(14,2) NOT NULL DEFAULT 0.00,
  `total_credit` decimal(14,2) NOT NULL DEFAULT 0.00,
  `is_reversed` tinyint(1) NOT NULL DEFAULT 0,
  `reversal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversed_at` datetime DEFAULT NULL,
  `reversed_by` varchar(100) DEFAULT NULL,
  `reversal_reason` text DEFAULT NULL,
  `created_by` varchar(100) NOT NULL DEFAULT 'System',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_je_number` (`entry_number`),
  KEY `idx_onl_je_source` (`source_type`,`source_id`),
  KEY `idx_onl_je_ref` (`reference_no`),
  KEY `idx_onl_je_date` (`entry_date`),
  KEY `idx_onl_je_reversed` (`is_reversed`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_journal_lines`
--

DROP TABLE IF EXISTS `online_journal_lines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_journal_lines` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `journal_entry_id` bigint(20) unsigned NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `account_code` varchar(20) NOT NULL,
  `debit` decimal(14,2) NOT NULL DEFAULT 0.00,
  `credit` decimal(14,2) NOT NULL DEFAULT 0.00,
  `memo` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_jl_entry` (`journal_entry_id`),
  KEY `idx_onl_jl_acc` (`account_id`),
  KEY `idx_onl_jl_code` (`account_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_order_items`
--

DROP TABLE IF EXISTS `online_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_order_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `online_product_id` int(10) unsigned NOT NULL,
  `variant_id` int(10) unsigned DEFAULT NULL,
  `product_title` varchar(255) NOT NULL,
  `variant_title` varchar(150) DEFAULT '',
  `sku` varchar(100) DEFAULT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `quantity` int(11) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_item_order` (`order_id`),
  KEY `idx_item_variant` (`variant_id`),
  CONSTRAINT `fk_item_order` FOREIGN KEY (`order_id`) REFERENCES `online_orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_order_return_items`
--

DROP TABLE IF EXISTS `online_order_return_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_order_return_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `return_id` bigint(20) unsigned NOT NULL,
  `order_item_id` bigint(20) unsigned NOT NULL,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 1.00,
  `condition_status` enum('reusable','damaged','rejected') NOT NULL DEFAULT 'reusable',
  `restock_action` enum('restocked','scrapped','none') NOT NULL DEFAULT 'none',
  `inspection_notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_ret_item_ret` (`return_id`),
  KEY `idx_onl_ret_item_prod` (`online_product_id`),
  KEY `idx_onl_ret_item_cond` (`condition_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_order_returns`
--

DROP TABLE IF EXISTS `online_order_returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_order_returns` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `return_number` varchar(50) NOT NULL,
  `order_id` bigint(20) unsigned NOT NULL,
  `return_type` enum('customer_return','delivery_failure','exchange','cancellation_post_dispatch') NOT NULL DEFAULT 'customer_return',
  `status` enum('requested','received','inspected','completed','rejected') NOT NULL DEFAULT 'received',
  `return_reason` text NOT NULL,
  `refund_status` enum('none','pending','refunded','store_credit') NOT NULL DEFAULT 'none',
  `refund_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `processed_by` varchar(100) DEFAULT NULL,
  `processed_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_onl_ret_number` (`return_number`),
  KEY `idx_onl_ret_order` (`order_id`),
  KEY `idx_onl_ret_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_order_status_history`
--

DROP TABLE IF EXISTS `online_order_status_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_order_status_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `status_from` varchar(50) DEFAULT NULL,
  `status_to` varchar(50) NOT NULL,
  `notes` text DEFAULT NULL,
  `created_by` varchar(100) DEFAULT 'system',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_hist_order` (`order_id`),
  CONSTRAINT `fk_hist_order` FOREIGN KEY (`order_id`) REFERENCES `online_orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_orders`
--

DROP TABLE IF EXISTS `online_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_orders` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_number` varchar(50) NOT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `customer_name` varchar(150) NOT NULL,
  `customer_phone` varchar(30) NOT NULL,
  `customer_email` varchar(100) DEFAULT NULL,
  `delivery_address` text NOT NULL,
  `district` varchar(50) NOT NULL,
  `city` varchar(100) NOT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `subtotal` decimal(12,2) NOT NULL DEFAULT 0.00,
  `delivery_fee` decimal(12,2) NOT NULL DEFAULT 0.00,
  `delivery_rule_applied` varchar(50) NOT NULL DEFAULT 'standard_flat',
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payment_method` enum('cod','bank_transfer','card','koko') NOT NULL DEFAULT 'cod',
  `payment_status` enum('pending','awaiting_verification','paid','failed','refunded') NOT NULL DEFAULT 'pending',
  `order_status` enum('pending_payment','processing','packed','dispatched','delivered','cancelled','returned') NOT NULL DEFAULT 'processing',
  `bank_slip_path` varchar(255) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `reserved_until` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_number` (`order_number`),
  KEY `idx_customer_phone` (`customer_phone`),
  KEY `idx_order_status` (`order_status`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_customer_id` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_payments`
--

DROP TABLE IF EXISTS `online_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `payment_method` enum('cod','bank_transfer','card','gateway','koko') NOT NULL,
  `status` enum('pending','awaiting_verification','paid','failed','cancelled','refunded') NOT NULL DEFAULT 'pending',
  `amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `currency` varchar(10) NOT NULL DEFAULT 'LKR',
  `provider` varchar(50) NOT NULL DEFAULT 'manual_cod',
  `provider_reference` varchar(100) DEFAULT NULL,
  `idempotency_key` varchar(64) DEFAULT NULL,
  `callback_payload` longtext DEFAULT NULL,
  `verified_by` varchar(100) DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pay_idempotency` (`idempotency_key`),
  KEY `idx_pay_order` (`order_id`),
  KEY `idx_pay_status` (`status`),
  KEY `idx_pay_method` (`payment_method`),
  KEY `idx_pay_prov_ref` (`provider_reference`),
  CONSTRAINT `fk_pay_order` FOREIGN KEY (`order_id`) REFERENCES `online_orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_product_category_mappings`
--

DROP TABLE IF EXISTS `online_product_category_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_product_category_mappings` (
  `product_id` int(10) unsigned NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `is_main` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`product_id`,`category_id`),
  KEY `idx_opcm_cat` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_product_images`
--

DROP TABLE IF EXISTS `online_product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_product_images` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `product_id` int(10) unsigned NOT NULL,
  `variant_id` int(10) unsigned DEFAULT NULL,
  `image_path` varchar(255) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_opi_prod` (`product_id`),
  KEY `idx_opi_var` (`variant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_product_variants`
--

DROP TABLE IF EXISTS `online_product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_product_variants` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `online_product_id` int(10) unsigned NOT NULL,
  `sku` varchar(100) NOT NULL,
  `variant_title` varchar(150) NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `compare_at_price` decimal(12,2) DEFAULT NULL,
  `stock_quantity` int(11) NOT NULL DEFAULT 0,
  `reserved_quantity` int(11) NOT NULL DEFAULT 0,
  `image` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  `product_id` int(10) unsigned DEFAULT NULL,
  `barcode` varchar(100) DEFAULT NULL,
  `cost_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `attribute_summary` varchar(255) DEFAULT NULL,
  `combination_hash` varchar(64) DEFAULT NULL,
  `is_enabled` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_var_sku` (`sku`),
  KEY `idx_var_product` (`online_product_id`),
  KEY `idx_var_status` (`status`),
  CONSTRAINT `fk_var_product` FOREIGN KEY (`online_product_id`) REFERENCES `online_products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_products`
--

DROP TABLE IF EXISTS `online_products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_products` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `pos_product_id` int(10) unsigned DEFAULT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `brand_id` int(10) unsigned DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `short_description` text DEFAULT NULL,
  `description` longtext DEFAULT NULL,
  `featured_image` varchar(255) DEFAULT NULL,
  `gallery_images` text DEFAULT NULL,
  `is_featured` tinyint(1) NOT NULL DEFAULT 0,
  `is_bestseller` tinyint(1) NOT NULL DEFAULT 0,
  `is_new_arrival` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `main_category_id` int(10) unsigned DEFAULT NULL,
  `cost_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `barcode` varchar(100) DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `seo_title` varchar(255) DEFAULT NULL,
  `seo_description` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_prod_slug` (`slug`),
  KEY `idx_prod_category` (`category_id`),
  KEY `idx_prod_brand` (`brand_id`),
  KEY `idx_prod_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_settings`
--

DROP TABLE IF EXISTS `online_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_settings` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_group` varchar(50) NOT NULL DEFAULT 'general',
  `description` varchar(255) DEFAULT NULL,
  `updated_by` int(10) unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_online_setting_key` (`setting_key`),
  KEY `idx_online_setting_group` (`setting_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_shipments`
--

DROP TABLE IF EXISTS `online_shipments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_shipments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `courier_id` int(10) unsigned DEFAULT NULL,
  `courier_name` varchar(100) NOT NULL,
  `tracking_number` varchar(100) NOT NULL,
  `tracking_url` varchar(255) DEFAULT NULL,
  `shipment_status` enum('manifested','picked_up','in_transit','out_for_delivery','delivered','failed_attempt','returned','cancelled') NOT NULL DEFAULT 'manifested',
  `dispatched_at` datetime DEFAULT NULL,
  `delivered_at` datetime DEFAULT NULL,
  `delivery_attempts` int(10) unsigned NOT NULL DEFAULT 0,
  `recipient_name` varchar(150) DEFAULT NULL,
  `delivery_notes` text DEFAULT NULL,
  `cod_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `cod_collected_status` enum('not_applicable','pending','collected','remitted') NOT NULL DEFAULT 'not_applicable',
  `cod_collected_at` datetime DEFAULT NULL,
  `cod_remitted_at` datetime DEFAULT NULL,
  `created_by` varchar(100) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_ship_order` (`order_id`),
  KEY `idx_onl_ship_tracking` (`tracking_number`),
  KEY `idx_onl_ship_status` (`shipment_status`),
  KEY `idx_onl_ship_cod_status` (`cod_collected_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_stock_lots`
--

DROP TABLE IF EXISTS `online_stock_lots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_stock_lots` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `lot_number` varchar(100) NOT NULL,
  `batch_number` varchar(100) DEFAULT NULL,
  `source_lot_id` int(10) unsigned DEFAULT NULL,
  `source_branch_id` int(10) unsigned DEFAULT NULL,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `initial_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `remaining_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reserved_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `expiry_date` date DEFAULT NULL,
  `status` enum('active','depleted','expired') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_onl_lot_prod` (`online_product_id`),
  KEY `idx_onl_lot_var` (`online_variant_id`),
  KEY `idx_onl_lot_src_lot` (`source_lot_id`),
  KEY `idx_onl_lot_src_br` (`source_branch_id`),
  KEY `idx_onl_lot_status` (`status`),
  CONSTRAINT `fk_onl_lot_prod` FOREIGN KEY (`online_product_id`) REFERENCES `online_products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_onl_lot_var` FOREIGN KEY (`online_variant_id`) REFERENCES `online_product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_stock_reservations`
--

DROP TABLE IF EXISTS `online_stock_reservations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_stock_reservations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) unsigned NOT NULL,
  `online_product_id` int(10) unsigned NOT NULL,
  `online_variant_id` int(10) unsigned DEFAULT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 1.00,
  `reserved_until` datetime NOT NULL,
  `status` enum('active','released','consumed','cancelled') NOT NULL DEFAULT 'active',
  `release_reason` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `released_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_res_order` (`order_id`),
  KEY `idx_res_prod_var` (`online_product_id`,`online_variant_id`),
  KEY `idx_res_status` (`status`),
  KEY `idx_res_until` (`reserved_until`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_stock_transfer_items`
--

DROP TABLE IF EXISTS `online_stock_transfer_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_stock_transfer_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `transfer_id` int(10) unsigned NOT NULL,
  `source_product_id` int(10) unsigned NOT NULL,
  `source_lot_id` int(10) unsigned NOT NULL,
  `source_lot_number` varchar(100) NOT NULL,
  `target_online_product_id` int(10) unsigned NOT NULL,
  `target_online_variant_id` int(10) unsigned DEFAULT NULL,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `source_selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `online_selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `requested_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `dispatched_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `received_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `shortage_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `damage_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `rejected_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discrepancy_reason` text DEFAULT NULL,
  `target_online_lot_id` int(10) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_osti_transfer` (`transfer_id`),
  KEY `idx_osti_src_prod` (`source_product_id`),
  KEY `idx_osti_src_lot` (`source_lot_id`),
  KEY `idx_osti_tgt_prod` (`target_online_product_id`),
  KEY `idx_osti_tgt_var` (`target_online_variant_id`),
  KEY `idx_osti_tgt_lot` (`target_online_lot_id`),
  CONSTRAINT `fk_osti_src_lot` FOREIGN KEY (`source_lot_id`) REFERENCES `product_lots` (`id`),
  CONSTRAINT `fk_osti_src_prod` FOREIGN KEY (`source_product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `fk_osti_tgt_prod` FOREIGN KEY (`target_online_product_id`) REFERENCES `online_products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_osti_transfer` FOREIGN KEY (`transfer_id`) REFERENCES `online_stock_transfers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_stock_transfers`
--

DROP TABLE IF EXISTS `online_stock_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_stock_transfers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `transfer_number` varchar(100) NOT NULL,
  `source_branch_id` int(10) unsigned NOT NULL,
  `transfer_date` date NOT NULL,
  `status` enum('draft','approved','dispatched','received','partially_received','rejected','cancelled') NOT NULL DEFAULT 'draft',
  `total_items` int(11) NOT NULL DEFAULT 0,
  `total_requested_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_dispatched_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_received_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_discrepancy_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `dispatched_by` int(10) unsigned DEFAULT NULL,
  `dispatched_at` datetime DEFAULT NULL,
  `received_by` int(10) unsigned DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  `rejected_by` int(10) unsigned DEFAULT NULL,
  `rejected_at` datetime DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ost_number` (`transfer_number`),
  KEY `idx_ost_source_br` (`source_branch_id`),
  KEY `idx_ost_status` (`status`),
  KEY `idx_ost_date` (`transfer_date`),
  CONSTRAINT `fk_ost_source_br` FOREIGN KEY (`source_branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `online_variant_attribute_values`
--

DROP TABLE IF EXISTS `online_variant_attribute_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `online_variant_attribute_values` (
  `variant_id` int(10) unsigned NOT NULL,
  `attribute_id` int(10) unsigned NOT NULL,
  `attribute_value_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`variant_id`,`attribute_id`),
  KEY `idx_ovav_val` (`attribute_value_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `payment_no` varchar(50) NOT NULL,
  `sale_id` bigint(20) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `processor_id` int(10) unsigned DEFAULT NULL,
  `card_machine_id` int(10) unsigned DEFAULT NULL,
  `card_fee_percentage` decimal(5,2) NOT NULL DEFAULT 0.00,
  `card_fee_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `card_net_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `koko_fee_percentage` decimal(5,2) NOT NULL DEFAULT 0.00,
  `koko_fee_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `koko_net_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `customer_id` int(10) unsigned NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Cash in Hand',
  `amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reference_no` varchar(100) DEFAULT NULL,
  `voucher_id` int(10) unsigned DEFAULT NULL,
  `settlement_status` enum('unsettled','partially_settled','settled') NOT NULL DEFAULT 'unsettled',
  `settled_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `refunded_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `user_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `fk_pay_voucher` (`voucher_id`),
  KEY `fk_pay_user` (`user_id`),
  KEY `idx_pay_sale` (`sale_id`),
  KEY `idx_pay_branch` (`branch_id`),
  KEY `idx_pay_customer` (`customer_id`),
  KEY `idx_pay_method` (`payment_method`),
  KEY `idx_pmt_processor` (`processor_id`),
  KEY `idx_pmt_settle_status` (`settlement_status`),
  KEY `idx_pmt_br_method` (`branch_id`,`payment_method`),
  KEY `idx_pmt_br_created` (`branch_id`,`created_at`),
  KEY `idx_pay_card_machine` (`card_machine_id`),
  CONSTRAINT `fk_pay_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `fk_pay_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_pay_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pay_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_pay_voucher` FOREIGN KEY (`voucher_id`) REFERENCES `gift_vouchers` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payroll_entries`
--

DROP TABLE IF EXISTS `payroll_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payroll_entries` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `payroll_period_id` int(10) unsigned NOT NULL,
  `employee_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `basic_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `working_days_in_period` decimal(5,2) NOT NULL DEFAULT 0.00,
  `attendance_days_present` decimal(5,2) NOT NULL DEFAULT 0.00,
  `attendance_days_absent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `attendance_days_half` decimal(5,2) NOT NULL DEFAULT 0.00,
  `attendance_days_leave` decimal(5,2) NOT NULL DEFAULT 0.00,
  `attendance_deduction` decimal(12,2) NOT NULL DEFAULT 0.00,
  `earned_basic_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `allowances` decimal(12,2) NOT NULL DEFAULT 0.00,
  `bonuses` decimal(12,2) NOT NULL DEFAULT 0.00,
  `commissions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `overtime_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `gross_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `employee_epf_rate` decimal(5,2) NOT NULL DEFAULT 8.00,
  `employee_epf_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `salary_advances_deducted` decimal(12,2) NOT NULL DEFAULT 0.00,
  `other_deductions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_deductions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `employer_epf_rate` decimal(5,2) NOT NULL DEFAULT 12.00,
  `employer_epf_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `employer_etf_rate` decimal(5,2) NOT NULL DEFAULT 3.00,
  `employer_etf_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `paid_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','approved','partially_paid','paid','cancelled') NOT NULL DEFAULT 'draft',
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pp_emp` (`payroll_period_id`,`employee_id`),
  KEY `idx_pe_emp` (`employee_id`),
  KEY `idx_pe_branch` (`branch_id`),
  KEY `idx_pe_status` (`status`),
  KEY `idx_pe_period_status` (`payroll_period_id`,`status`),
  CONSTRAINT `fk_pe_employee` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`),
  CONSTRAINT `fk_pe_period` FOREIGN KEY (`payroll_period_id`) REFERENCES `payroll_periods` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payroll_payments`
--

DROP TABLE IF EXISTS `payroll_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payroll_payments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `payment_no` varchar(50) NOT NULL,
  `payroll_entry_id` int(10) unsigned NOT NULL,
  `employee_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Cash',
  `payment_date` date NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `cheque_number` varchar(50) DEFAULT NULL,
  `cheque_date` date DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `idx_pay_pe` (`payroll_entry_id`),
  KEY `idx_pay_emp` (`employee_id`),
  KEY `idx_pay_method` (`payment_method`),
  KEY `idx_pay_br_date` (`branch_id`,`payment_date`),
  CONSTRAINT `fk_pay_emp` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`),
  CONSTRAINT `fk_pay_pe` FOREIGN KEY (`payroll_entry_id`) REFERENCES `payroll_entries` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payroll_periods`
--

DROP TABLE IF EXISTS `payroll_periods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payroll_periods` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `period_code` varchar(20) NOT NULL,
  `period_name` varchar(100) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `branch_id` int(10) unsigned DEFAULT NULL,
  `status` enum('draft','approved','completed','cancelled') NOT NULL DEFAULT 'draft',
  `total_basic` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_allowances` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_commissions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_gross` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_employee_epf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_employer_epf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_employer_etf` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_deductions` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_net_salary` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_paid` decimal(12,2) NOT NULL DEFAULT 0.00,
  `created_by` int(10) unsigned NOT NULL,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_pp_period_code` (`period_code`),
  KEY `idx_pp_status` (`status`),
  KEY `idx_pp_branch` (`branch_id`),
  KEY `idx_pp_br_stat_date` (`branch_id`,`status`,`start_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `permissions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `permission_code` varchar(80) NOT NULL,
  `module` varchar(50) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `permission_code` (`permission_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `petty_cash_adjustments`
--

DROP TABLE IF EXISTS `petty_cash_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `petty_cash_adjustments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `adjustment_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `adjustment_type` enum('positive','negative') NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `reason` text NOT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `adjustment_no` (`adjustment_no`),
  KEY `created_by` (`created_by`),
  KEY `idx_pca_branch` (`branch_id`),
  KEY `idx_pca_branch_type_created` (`branch_id`,`adjustment_type`,`created_at`),
  CONSTRAINT `petty_cash_adjustments_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `petty_cash_adjustments_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `petty_cash_reimbursements`
--

DROP TABLE IF EXISTS `petty_cash_reimbursements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `petty_cash_reimbursements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `reimbursement_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `reimbursement_date` date NOT NULL,
  `source_type` varchar(50) NOT NULL DEFAULT 'bank',
  `amount` decimal(12,2) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `reimbursement_no` (`reimbursement_no`),
  KEY `created_by` (`created_by`),
  KEY `idx_pcr_branch_date` (`branch_id`,`reimbursement_date`),
  KEY `bank_account_id` (`bank_account_id`),
  KEY `idx_pcr_branch_date_source` (`branch_id`,`reimbursement_date`,`source_type`),
  CONSTRAINT `petty_cash_reimbursements_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `petty_cash_reimbursements_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `petty_cash_reimbursements_ibfk_3` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `petty_cash_vouchers`
--

DROP TABLE IF EXISTS `petty_cash_vouchers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `petty_cash_vouchers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `voucher_no` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `voucher_date` date NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `payee` varchar(150) NOT NULL,
  `description` text NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `receipt_ref` varchar(100) DEFAULT NULL,
  `status` enum('draft','posted','reversed') NOT NULL DEFAULT 'posted',
  `reversed_at` datetime DEFAULT NULL,
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversal_reason` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversal_journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `voucher_no` (`voucher_no`),
  KEY `category_id` (`category_id`),
  KEY `account_id` (`account_id`),
  KEY `created_by` (`created_by`),
  KEY `reversed_by` (`reversed_by`),
  KEY `idx_pcv_branch_date` (`branch_id`,`voucher_date`),
  KEY `idx_pcv_status` (`status`),
  KEY `idx_pcv_branch_date_status` (`branch_id`,`voucher_date`,`status`),
  KEY `idx_pcv_branch_status` (`branch_id`,`status`),
  KEY `idx_pcv_del_status` (`deleted_at`,`status`),
  CONSTRAINT `petty_cash_vouchers_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `petty_cash_vouchers_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `expense_categories` (`id`),
  CONSTRAINT `petty_cash_vouchers_ibfk_3` FOREIGN KEY (`account_id`) REFERENCES `chart_of_accounts` (`id`),
  CONSTRAINT `petty_cash_vouchers_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `petty_cash_vouchers_ibfk_5` FOREIGN KEY (`reversed_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `product_import_batches`
--

DROP TABLE IF EXISTS `product_import_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_import_batches` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `batch_no` varchar(50) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `import_date` datetime NOT NULL,
  `import_mode` varchar(50) NOT NULL,
  `total_rows` int(10) unsigned NOT NULL DEFAULT 0,
  `created_count` int(10) unsigned NOT NULL DEFAULT 0,
  `updated_count` int(10) unsigned NOT NULL DEFAULT 0,
  `skipped_count` int(10) unsigned NOT NULL DEFAULT 0,
  `failed_count` int(10) unsigned NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `batch_no` (`batch_no`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `product_import_batches_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `product_lots`
--

DROP TABLE IF EXISTS `product_lots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_lots` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `lot_number` varchar(50) NOT NULL,
  `batch_number` varchar(100) DEFAULT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `initial_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `remaining_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `source_type` enum('opening_stock','grn','transfer','adjustment') NOT NULL DEFAULT 'grn',
  `source_id` int(10) unsigned DEFAULT NULL,
  `status` enum('active','depleted','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_lot_product` (`product_id`),
  KEY `idx_lot_branch` (`branch_id`),
  KEY `idx_lot_status` (`status`),
  KEY `idx_lots_batch` (`batch_number`),
  KEY `idx_lots_source` (`source_type`,`source_id`),
  KEY `idx_lots_branch_prod_status` (`branch_id`,`product_id`,`status`,`remaining_quantity`),
  KEY `idx_lots_expiry_fefo` (`branch_id`,`status`,`remaining_quantity`,`id`),
  KEY `idx_lots_price_alloc` (`branch_id`,`product_id`,`status`,`selling_price`),
  CONSTRAINT `fk_lot_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_lot_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `product_suppliers`
--

DROP TABLE IF EXISTS `product_suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_suppliers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `product_id` int(10) unsigned NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_product_supplier` (`product_id`,`supplier_id`),
  KEY `idx_product_suppliers_supplier` (`supplier_id`),
  KEY `idx_product_suppliers_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `products` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `barcode` varchar(50) NOT NULL,
  `sku` varchar(100) DEFAULT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `name` varchar(200) NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `opening_stock` decimal(10,2) NOT NULL DEFAULT 0.00,
  `low_stock_threshold` decimal(10,2) NOT NULL DEFAULT 10.00,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_prod_cat` (`category_id`),
  KEY `fk_prod_supplier` (`supplier_id`),
  KEY `idx_prod_barcode` (`barcode`),
  KEY `idx_prod_name` (`name`),
  KEY `idx_prod_status` (`status`),
  KEY `idx_prod_sku` (`sku`),
  KEY `idx_prod_deleted_at` (`deleted_at`),
  KEY `idx_prod_del_status` (`deleted_at`,`status`),
  KEY `idx_prod_del_cat` (`deleted_at`,`category_id`),
  KEY `idx_prod_del_supp` (`deleted_at`,`supplier_id`),
  KEY `idx_prod_branch_barcode` (`branch_id`,`barcode`),
  KEY `idx_prod_branch_sku` (`branch_id`,`sku`),
  KEY `idx_prod_branch_name` (`branch_id`,`name`),
  KEY `idx_prod_branch_status` (`branch_id`,`status`,`deleted_at`),
  CONSTRAINT `fk_prod_cat` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`),
  CONSTRAINT `fk_prod_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `fk_products_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_order_items`
--

DROP TABLE IF EXISTS `purchase_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_order_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `po_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `received_quantity` decimal(12,2) NOT NULL DEFAULT 0.00,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `selling_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `line_total` decimal(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_poi_po` (`po_id`),
  KEY `idx_poi_product` (`product_id`),
  CONSTRAINT `fk_poi_po` FOREIGN KEY (`po_id`) REFERENCES `purchase_orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_poi_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `purchase_orders`
--

DROP TABLE IF EXISTS `purchase_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_orders` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `po_number` varchar(50) NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `order_date` date NOT NULL,
  `expected_date` date DEFAULT NULL,
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `status` enum('Draft','Approved','Cancelled','Completed') NOT NULL DEFAULT 'Draft',
  `created_by` int(10) unsigned NOT NULL,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `po_number` (`po_number`),
  KEY `fk_po_created_by` (`created_by`),
  KEY `fk_po_approved_by` (`approved_by`),
  KEY `idx_po_supplier` (`supplier_id`),
  KEY `idx_po_branch` (`branch_id`),
  KEY `idx_po_status` (`status`),
  KEY `idx_po_deleted_at` (`deleted_at`),
  KEY `idx_po_br_del_id` (`branch_id`,`deleted_at`,`id`),
  KEY `idx_po_br_del_status` (`branch_id`,`deleted_at`,`status`),
  KEY `idx_po_br_del_supp` (`branch_id`,`deleted_at`,`supplier_id`),
  CONSTRAINT `fk_po_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_po_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `fk_po_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_po_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `refunds`
--

DROP TABLE IF EXISTS `refunds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `refunds` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sales_return_id` bigint(20) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `refund_method` varchar(50) NOT NULL DEFAULT 'cash',
  `amount` decimal(12,2) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `replacement_voucher_id` int(10) DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `branch_id` (`branch_id`),
  KEY `customer_id` (`customer_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_refund_return` (`sales_return_id`),
  KEY `idx_refund_method` (`refund_method`),
  KEY `bank_account_id` (`bank_account_id`),
  CONSTRAINT `refunds_ibfk_1` FOREIGN KEY (`sales_return_id`) REFERENCES `sales_returns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `refunds_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `refunds_ibfk_3` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `refunds_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `refunds_ibfk_5` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `role_permissions` (
  `role_id` int(10) unsigned NOT NULL,
  `permission_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `fk_rp_permission` (`permission_id`),
  CONSTRAINT `fk_rp_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `roles` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `code` varchar(30) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sale_discounts`
--

DROP TABLE IF EXISTS `sale_discounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sale_discounts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned NOT NULL,
  `sale_item_id` bigint(20) unsigned DEFAULT NULL COMMENT 'NULL for invoice-level discount',
  `rule_id` int(10) unsigned DEFAULT NULL,
  `coupon_code` varchar(50) DEFAULT NULL,
  `discount_name` varchar(150) NOT NULL,
  `rule_type` varchar(50) NOT NULL,
  `discount_mode` varchar(50) NOT NULL,
  `discount_rate` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_sd_sale` (`sale_id`),
  KEY `idx_sd_item` (`sale_item_id`),
  KEY `idx_sd_rule` (`rule_id`),
  KEY `idx_sd_coupon` (`coupon_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sale_item_lots`
--

DROP TABLE IF EXISTS `sale_item_lots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sale_item_lots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_item_id` bigint(20) unsigned NOT NULL,
  `sale_id` bigint(20) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_sil_sale_item` (`sale_item_id`),
  KEY `idx_sil_sale` (`sale_id`),
  KEY `idx_sil_lot` (`lot_id`),
  KEY `idx_sil_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sale_items`
--

DROP TABLE IF EXISTS `sale_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sale_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sale_id` bigint(20) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT 1.00,
  `original_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `unit_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `unit_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_type` varchar(20) DEFAULT NULL,
  `discount_value` varchar(50) DEFAULT NULL,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `applied_rule_id` int(10) unsigned DEFAULT NULL,
  `promo_discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `promo_name` varchar(150) DEFAULT NULL,
  `line_total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `line_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `is_gift_card` tinyint(1) NOT NULL DEFAULT 0,
  `gift_card_code` varchar(100) DEFAULT NULL,
  `gift_card_expiry` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_si_sale` (`sale_id`),
  KEY `idx_si_product` (`product_id`),
  KEY `idx_si_lot` (`lot_id`),
  KEY `idx_si_sale_lot` (`sale_id`,`lot_id`),
  KEY `idx_si_gift_card` (`is_gift_card`,`gift_card_code`),
  CONSTRAINT `fk_si_lot` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`),
  CONSTRAINT `fk_si_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `fk_si_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sales`
--

DROP TABLE IF EXISTS `sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `invoice_no` varchar(50) NOT NULL,
  `offline_uuid` varchar(64) DEFAULT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `customer_id` int(10) unsigned NOT NULL,
  `sales_rep_id` int(10) unsigned DEFAULT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `subtotal` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_type` varchar(20) DEFAULT NULL,
  `discount_value` varchar(50) DEFAULT NULL,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `promo_discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `roundup_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('draft','held','completed','cancelled') NOT NULL DEFAULT 'draft',
  `started_at` datetime DEFAULT NULL,
  `ended_at` datetime DEFAULT NULL,
  `held_at` datetime DEFAULT NULL,
  `held_notes` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_no` (`invoice_no`),
  UNIQUE KEY `offline_uuid` (`offline_uuid`),
  KEY `fk_sales_user` (`user_id`),
  KEY `idx_sales_invoice` (`invoice_no`),
  KEY `idx_sales_branch` (`branch_id`),
  KEY `idx_sales_customer` (`customer_id`),
  KEY `idx_sales_status` (`status`),
  KEY `idx_sales_created` (`created_at`),
  KEY `idx_sales_rep_id` (`sales_rep_id`),
  KEY `idx_sales_branch_status_id` (`branch_id`,`status`,`id`),
  KEY `idx_sales_branch_created` (`branch_id`,`created_at`,`id`),
  KEY `idx_sales_br_stat_date` (`branch_id`,`status`,`created_at`),
  CONSTRAINT `fk_sales_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `fk_sales_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_sales_rep` FOREIGN KEY (`sales_rep_id`) REFERENCES `employees` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_sales_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sales_return_items`
--

DROP TABLE IF EXISTS `sales_return_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_return_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sales_return_id` bigint(20) unsigned NOT NULL,
  `sale_item_id` bigint(20) unsigned DEFAULT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `cost_price` decimal(12,2) NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `item_condition` enum('good','damaged') NOT NULL DEFAULT 'good',
  `reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `lot_id` (`lot_id`),
  KEY `idx_sri_return` (`sales_return_id`),
  KEY `idx_sri_sale_item` (`sale_item_id`),
  CONSTRAINT `sales_return_items_ibfk_1` FOREIGN KEY (`sales_return_id`) REFERENCES `sales_returns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sales_return_items_ibfk_2` FOREIGN KEY (`sale_item_id`) REFERENCES `sale_items` (`id`) ON DELETE SET NULL,
  CONSTRAINT `sales_return_items_ibfk_3` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `sales_return_items_ibfk_4` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sales_returns`
--

DROP TABLE IF EXISTS `sales_returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_returns` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `return_no` varchar(50) NOT NULL,
  `sale_id` bigint(20) unsigned DEFAULT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `return_type` enum('return_only','exchange') NOT NULL DEFAULT 'return_only',
  `total_return_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_exchange_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `net_difference` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'completed',
  `exchange_sale_id` bigint(20) unsigned DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `return_no` (`return_no`),
  KEY `exchange_sale_id` (`exchange_sale_id`),
  KEY `customer_id` (`customer_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_return_no` (`return_no`),
  KEY `idx_return_sale` (`sale_id`),
  KEY `idx_return_branch` (`branch_id`),
  KEY `idx_returns_branch_id` (`branch_id`,`id`),
  KEY `idx_returns_branch_created` (`branch_id`,`created_at`,`id`),
  CONSTRAINT `sales_returns_ibfk_1` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`) ON DELETE SET NULL,
  CONSTRAINT `sales_returns_ibfk_2` FOREIGN KEY (`exchange_sale_id`) REFERENCES `sales` (`id`) ON DELETE SET NULL,
  CONSTRAINT `sales_returns_ibfk_3` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `sales_returns_ibfk_4` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `sales_returns_ibfk_5` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shop_holidays`
--

DROP TABLE IF EXISTS `shop_holidays`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shop_holidays` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `holiday_date` date NOT NULL,
  `title` varchar(150) NOT NULL,
  `holiday_type` enum('poya','public_holiday','mercantile','special') NOT NULL DEFAULT 'public_holiday',
  `branch_id` int(10) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_date_branch` (`holiday_date`,`branch_id`),
  KEY `idx_holiday_date` (`holiday_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_adjustments`
--

DROP TABLE IF EXISTS `stock_adjustments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_adjustments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `adjustment_number` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `stock_before` decimal(12,2) DEFAULT NULL,
  `stock_after` decimal(12,2) DEFAULT NULL,
  `adjustment_type` enum('increase','decrease') NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `cost` decimal(12,2) NOT NULL,
  `reason` varchar(255) NOT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `adjustment_number` (`adjustment_number`),
  KEY `lot_id` (`lot_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_sa_branch` (`branch_id`),
  KEY `idx_sa_product` (`product_id`),
  KEY `idx_sa_created_at` (`created_at`),
  KEY `idx_sa_branch_id` (`branch_id`,`id`),
  KEY `idx_sa_branch_type_id` (`branch_id`,`adjustment_type`,`id`),
  CONSTRAINT `stock_adjustments_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `stock_adjustments_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `stock_adjustments_ibfk_3` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`),
  CONSTRAINT `stock_adjustments_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_audit_items`
--

DROP TABLE IF EXISTS `stock_audit_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_audit_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `audit_id` bigint(20) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `expected_quantity` decimal(12,2) NOT NULL,
  `counted_quantity` decimal(12,2) NOT NULL,
  `variance_quantity` decimal(12,2) NOT NULL,
  `cost` decimal(12,2) NOT NULL,
  `notes` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `lot_id` (`lot_id`),
  KEY `idx_sai_audit` (`audit_id`),
  KEY `idx_sai_product` (`product_id`),
  KEY `idx_sai_audit_id` (`audit_id`,`id`),
  CONSTRAINT `stock_audit_items_ibfk_1` FOREIGN KEY (`audit_id`) REFERENCES `stock_audits` (`id`) ON DELETE CASCADE,
  CONSTRAINT `stock_audit_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `stock_audit_items_ibfk_3` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_audits`
--

DROP TABLE IF EXISTS `stock_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_audits` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `audit_number` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `audit_date` date NOT NULL,
  `status` enum('draft','counting','review','posted') NOT NULL DEFAULT 'draft',
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `posted_by` int(10) unsigned DEFAULT NULL,
  `posted_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `audit_number` (`audit_number`),
  KEY `created_by` (`created_by`),
  KEY `posted_by` (`posted_by`),
  KEY `idx_aud_branch` (`branch_id`),
  KEY `idx_aud_status` (`status`),
  KEY `idx_aud_branch_status_id` (`branch_id`,`status`,`id`),
  KEY `idx_aud_branch_id` (`branch_id`,`id`),
  CONSTRAINT `stock_audits_ibfk_1` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `stock_audits_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `stock_audits_ibfk_3` FOREIGN KEY (`posted_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_issue_items`
--

DROP TABLE IF EXISTS `stock_issue_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_issue_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `stock_issue_id` bigint(20) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,2) NOT NULL,
  `total_cost` decimal(12,2) NOT NULL,
  `stock_before` decimal(12,2) NOT NULL DEFAULT 0.00,
  `stock_after` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_issue_items_issue` (`stock_issue_id`),
  KEY `idx_issue_items_product` (`product_id`),
  KEY `idx_issue_items_lot` (`lot_id`),
  CONSTRAINT `fk_issue_items_issue` FOREIGN KEY (`stock_issue_id`) REFERENCES `stock_issues` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_issues`
--

DROP TABLE IF EXISTS `stock_issues`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_issues` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `issue_number` varchar(50) NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `issue_date` date NOT NULL,
  `issue_type` enum('company_usage','owner_personal','staff_usage','other_internal') NOT NULL,
  `department` varchar(100) DEFAULT NULL,
  `recipient_name` varchar(100) DEFAULT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `reason` varchar(255) NOT NULL,
  `notes` text DEFAULT NULL,
  `total_qty` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('confirmed','reversed') NOT NULL DEFAULT 'confirmed',
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversal_journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `reversal_reason` varchar(255) DEFAULT NULL,
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversed_at` datetime DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `issue_number` (`issue_number`),
  KEY `idx_stock_issues_branch` (`branch_id`),
  KEY `idx_stock_issues_date` (`issue_date`),
  KEY `idx_stock_issues_type` (`issue_type`),
  KEY `idx_stock_issues_status` (`status`),
  KEY `idx_stock_issues_account` (`account_id`),
  KEY `idx_stock_issues_creator` (`created_by`),
  KEY `idx_stock_issues_journal` (`journal_entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_ledger`
--

DROP TABLE IF EXISTS `stock_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_ledger` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned DEFAULT NULL,
  `movement_type` enum('opening_stock','purchase_grn','sale','customer_return','supplier_return','transfer_in','transfer_out','adjustment','damage_wastage','stock_issue','stock_issue_reversal') NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `balance_after` decimal(12,2) NOT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `user_id` int(10) unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_sl_lot` (`lot_id`),
  KEY `idx_sl_branch` (`branch_id`),
  KEY `idx_sl_product` (`product_id`),
  KEY `idx_sl_movement` (`movement_type`),
  KEY `idx_sl_branch_prod` (`branch_id`,`product_id`,`id`),
  KEY `idx_sl_branch_mvt` (`branch_id`,`movement_type`,`id`),
  KEY `idx_sl_ref_mvt` (`reference_no`,`movement_type`),
  CONSTRAINT `fk_sl_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `fk_sl_lot` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_sl_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_transfer_items`
--

DROP TABLE IF EXISTS `stock_transfer_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_transfer_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `transfer_id` bigint(20) unsigned NOT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `dest_product_id` int(10) unsigned DEFAULT NULL,
  `source_lot_id` int(10) unsigned NOT NULL,
  `dest_lot_id` int(10) unsigned DEFAULT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `cost` decimal(12,2) NOT NULL,
  `selling_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `source_lot_id` (`source_lot_id`),
  KEY `dest_lot_id` (`dest_lot_id`),
  KEY `idx_sti_transfer` (`transfer_id`),
  KEY `idx_sti_product` (`product_id`),
  KEY `idx_sti_dest_prod` (`dest_product_id`),
  CONSTRAINT `stock_transfer_items_ibfk_1` FOREIGN KEY (`transfer_id`) REFERENCES `stock_transfers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `stock_transfer_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `stock_transfer_items_ibfk_3` FOREIGN KEY (`source_lot_id`) REFERENCES `product_lots` (`id`),
  CONSTRAINT `stock_transfer_items_ibfk_4` FOREIGN KEY (`dest_lot_id`) REFERENCES `product_lots` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `stock_transfers`
--

DROP TABLE IF EXISTS `stock_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_transfers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `transfer_number` varchar(50) NOT NULL,
  `from_branch_id` int(10) unsigned NOT NULL,
  `to_branch_id` int(10) unsigned NOT NULL,
  `transfer_date` date NOT NULL,
  `status` enum('draft','sent','received','cancelled') NOT NULL DEFAULT 'draft',
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `sent_by` int(10) unsigned DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `received_by` int(10) unsigned DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  `cancelled_by` int(10) unsigned DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `transfer_number` (`transfer_number`),
  KEY `created_by` (`created_by`),
  KEY `sent_by` (`sent_by`),
  KEY `received_by` (`received_by`),
  KEY `cancelled_by` (`cancelled_by`),
  KEY `idx_st_from` (`from_branch_id`),
  KEY `idx_st_to` (`to_branch_id`),
  KEY `idx_st_status` (`status`),
  KEY `idx_st_from_status_id` (`from_branch_id`,`status`,`id`),
  KEY `idx_st_to_status_id` (`to_branch_id`,`status`,`id`),
  CONSTRAINT `stock_transfers_ibfk_1` FOREIGN KEY (`from_branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `stock_transfers_ibfk_2` FOREIGN KEY (`to_branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `stock_transfers_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `stock_transfers_ibfk_4` FOREIGN KEY (`sent_by`) REFERENCES `users` (`id`),
  CONSTRAINT `stock_transfers_ibfk_5` FOREIGN KEY (`received_by`) REFERENCES `users` (`id`),
  CONSTRAINT `stock_transfers_ibfk_6` FOREIGN KEY (`cancelled_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_cheques`
--

DROP TABLE IF EXISTS `supplier_cheques`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_cheques` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `supplier_payment_id` bigint(20) unsigned DEFAULT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `cheque_number` varchar(100) NOT NULL,
  `cheque_date` date NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('pending','cleared','bounced','cancelled') NOT NULL DEFAULT 'pending',
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `cleared_at` datetime DEFAULT NULL,
  `cleared_by` int(10) unsigned DEFAULT NULL,
  `cleared_date` date DEFAULT NULL,
  `bank_ref` varchar(100) DEFAULT NULL,
  `bounced_at` datetime DEFAULT NULL,
  `bounced_by` int(10) unsigned DEFAULT NULL,
  `bounced_reason` varchar(255) DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancelled_by` int(10) unsigned DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `supplier_payment_id` (`supplier_payment_id`),
  KEY `branch_id` (`branch_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_cheque_supplier` (`supplier_id`),
  KEY `idx_cheque_status` (`status`),
  KEY `idx_sc_del_status_id` (`deleted_at`,`status`,`id`),
  KEY `idx_sc_del_branch_status` (`deleted_at`,`branch_id`,`status`),
  KEY `idx_sc_cheque_num` (`cheque_number`),
  KEY `idx_sc_cheque_date` (`cheque_date`),
  KEY `idx_sc_bank_chq` (`bank_account_id`,`cheque_number`),
  CONSTRAINT `supplier_cheques_ibfk_1` FOREIGN KEY (`supplier_payment_id`) REFERENCES `supplier_payments` (`id`) ON DELETE SET NULL,
  CONSTRAINT `supplier_cheques_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `supplier_cheques_ibfk_3` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `supplier_cheques_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `supplier_cheques_ibfk_5` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_credit_settlements`
--

DROP TABLE IF EXISTS `supplier_credit_settlements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_credit_settlements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `settlement_number` varchar(50) NOT NULL,
  `supplier_credit_id` bigint(20) unsigned NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `settlement_date` date NOT NULL,
  `settlement_type` enum('bank_refund','cash_refund','future_grn_offset') NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `target_grn_id` int(10) unsigned DEFAULT NULL,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `settlement_number` (`settlement_number`),
  KEY `bank_account_id` (`bank_account_id`),
  KEY `target_grn_id` (`target_grn_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_scs_credit` (`supplier_credit_id`),
  KEY `idx_scs_supplier` (`supplier_id`),
  KEY `idx_scs_branch_credit` (`branch_id`,`supplier_credit_id`,`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_1` FOREIGN KEY (`supplier_credit_id`) REFERENCES `supplier_credits` (`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_3` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_4` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_5` FOREIGN KEY (`target_grn_id`) REFERENCES `grns` (`id`),
  CONSTRAINT `supplier_credit_settlements_ibfk_6` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_credits`
--

DROP TABLE IF EXISTS `supplier_credits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_credits` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `credit_number` varchar(50) NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `supplier_return_id` bigint(20) unsigned DEFAULT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `credit_date` date NOT NULL,
  `total_credit_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `remaining_credit_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('active','fully_settled','void') NOT NULL DEFAULT 'active',
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `credit_number` (`credit_number`),
  KEY `supplier_return_id` (`supplier_return_id`),
  KEY `created_by` (`created_by`),
  KEY `idx_scrd_supplier` (`supplier_id`),
  KEY `idx_scrd_status` (`status`),
  KEY `idx_scrd_supp_status` (`supplier_id`,`status`),
  KEY `idx_scrd_branch_status` (`branch_id`,`status`,`id`),
  CONSTRAINT `supplier_credits_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `supplier_credits_ibfk_2` FOREIGN KEY (`supplier_return_id`) REFERENCES `supplier_returns` (`id`) ON DELETE SET NULL,
  CONSTRAINT `supplier_credits_ibfk_3` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `supplier_credits_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_opening_balances`
--

DROP TABLE IF EXISTS `supplier_opening_balances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_opening_balances` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `entry_date` date NOT NULL,
  `balance_type` enum('owe_supplier','supplier_owes_us') NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `paid_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reference_no` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('posted','reversed') NOT NULL DEFAULT 'posted',
  `reversed_by` int(10) unsigned DEFAULT NULL,
  `reversed_at` datetime DEFAULT NULL,
  `reversal_notes` text DEFAULT NULL,
  `reversal_journal_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `supplier_id` (`supplier_id`),
  KEY `branch_id` (`branch_id`),
  KEY `status` (`status`),
  KEY `idx_sob_supp_status` (`supplier_id`,`status`),
  KEY `idx_sob_supp_branch_status` (`supplier_id`,`branch_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_payment_grns`
--

DROP TABLE IF EXISTS `supplier_payment_grns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_payment_grns` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `supplier_payment_id` bigint(20) unsigned NOT NULL,
  `grn_id` int(10) unsigned NOT NULL,
  `allocated_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_spg_payment` (`supplier_payment_id`),
  KEY `idx_spg_grn` (`grn_id`),
  CONSTRAINT `supplier_payment_grns_ibfk_1` FOREIGN KEY (`supplier_payment_id`) REFERENCES `supplier_payments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `supplier_payment_grns_ibfk_2` FOREIGN KEY (`grn_id`) REFERENCES `grns` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_payments`
--

DROP TABLE IF EXISTS `supplier_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `payment_no` varchar(50) NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `bank_account_id` int(10) unsigned DEFAULT NULL,
  `payment_date` date NOT NULL,
  `payment_method` varchar(50) NOT NULL DEFAULT 'Cash in Hand',
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `reference_no` varchar(100) DEFAULT NULL,
  `bank_name` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_no` (`payment_no`),
  KEY `created_by` (`created_by`),
  KEY `idx_sp_supplier` (`supplier_id`),
  KEY `idx_sp_branch` (`branch_id`),
  KEY `bank_account_id` (`bank_account_id`),
  CONSTRAINT `supplier_payments_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `supplier_payments_ibfk_2` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `supplier_payments_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `supplier_payments_ibfk_4` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_return_items`
--

DROP TABLE IF EXISTS `supplier_return_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_return_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `supplier_return_id` bigint(20) unsigned NOT NULL,
  `grn_item_id` bigint(20) unsigned DEFAULT NULL,
  `product_id` int(10) unsigned NOT NULL,
  `lot_id` int(10) unsigned NOT NULL,
  `quantity` decimal(12,2) NOT NULL,
  `unit_cost` decimal(12,2) NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `lot_id` (`lot_id`),
  KEY `idx_srti_return` (`supplier_return_id`),
  KEY `idx_srti_product` (`product_id`),
  KEY `idx_srti_grn_item` (`grn_item_id`),
  CONSTRAINT `supplier_return_items_ibfk_1` FOREIGN KEY (`supplier_return_id`) REFERENCES `supplier_returns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `supplier_return_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `supplier_return_items_ibfk_3` FOREIGN KEY (`lot_id`) REFERENCES `product_lots` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `supplier_returns`
--

DROP TABLE IF EXISTS `supplier_returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `supplier_returns` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `return_number` varchar(50) NOT NULL,
  `supplier_id` int(10) unsigned NOT NULL,
  `grn_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `return_date` date NOT NULL,
  `total_return_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `applied_to_payable` decimal(12,2) NOT NULL DEFAULT 0.00,
  `credit_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `journal_entry_id` bigint(20) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `return_number` (`return_number`),
  KEY `created_by` (`created_by`),
  KEY `idx_srtn_supplier` (`supplier_id`),
  KEY `idx_srtn_grn` (`grn_id`),
  KEY `idx_srtn_branch` (`branch_id`),
  KEY `idx_srtn_date` (`return_date`),
  KEY `idx_sret_branch_id` (`branch_id`,`id`),
  KEY `idx_sret_branch_supp` (`branch_id`,`supplier_id`,`id`),
  KEY `idx_sret_branch_date` (`branch_id`,`return_date`,`id`),
  CONSTRAINT `supplier_returns_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`),
  CONSTRAINT `supplier_returns_ibfk_2` FOREIGN KEY (`grn_id`) REFERENCES `grns` (`id`),
  CONSTRAINT `supplier_returns_ibfk_3` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`),
  CONSTRAINT `supplier_returns_ibfk_4` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `suppliers`
--

DROP TABLE IF EXISTS `suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `suppliers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `branch_id` int(10) unsigned NOT NULL DEFAULT 1,
  `supplier_code` varchar(50) DEFAULT NULL,
  `name` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `whatsapp` varchar(30) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `bank_name` varchar(150) DEFAULT NULL,
  `bank_account_name` varchar(150) DEFAULT NULL,
  `bank_account_no` varchar(50) DEFAULT NULL,
  `bank_branch` varchar(150) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_suppliers_name` (`name`),
  KEY `idx_suppliers_status` (`status`),
  KEY `idx_supplier_code` (`supplier_code`),
  KEY `idx_suppliers_del_name` (`deleted_at`,`name`),
  KEY `idx_suppliers_del_status` (`deleted_at`,`status`),
  KEY `idx_suppliers_branch_name` (`branch_id`,`name`),
  KEY `idx_suppliers_branch_status` (`branch_id`,`status`),
  CONSTRAINT `fk_suppliers_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `system_settings`
--

DROP TABLE IF EXISTS `system_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `system_settings` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(80) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_group` varchar(50) NOT NULL DEFAULT 'general',
  `description` varchar(255) DEFAULT NULL,
  `updated_by` int(10) unsigned DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `setting_key` (`setting_key`),
  KEY `idx_settings_group` (`setting_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_branches`
--

DROP TABLE IF EXISTS `user_branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_branches` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `branch_id` int(10) unsigned NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `assigned_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_branch` (`user_id`,`branch_id`),
  KEY `fk_ub_branch` (`branch_id`),
  CONSTRAINT `fk_ub_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ub_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_roles` (
  `user_id` int(10) unsigned NOT NULL,
  `role_id` int(10) unsigned NOT NULL,
  `assigned_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `idx_ur_role` (`role_id`),
  CONSTRAINT `fk_ur_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ur_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `pin_hash` varchar(255) DEFAULT NULL,
  `full_name` varchar(100) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `role_id` int(10) unsigned NOT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_role` (`role_id`),
  KEY `idx_users_status` (`status`),
  KEY `idx_users_deleted` (`deleted_at`),
  KEY `idx_users_del_name` (`deleted_at`,`full_name`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping routines for database 'dma_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09 12:09:55
-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: dma_db
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` (`id`, `name`, `code`, `description`, `created_at`, `updated_at`) VALUES (1,'Super Admin','super_admin','System owner & developer account with unrestricted global access','2026-10-01 18:51:44','2026-10-01 18:51:44'),(2,'Admin','admin','Shop owner with multi-branch management capabilities','2026-10-01 18:51:44','2026-10-01 18:51:44'),(3,'Manager','manager','Branch manager with branch-level operational control','2026-10-01 18:51:44','2026-10-01 18:51:44'),(4,'Cashier','cashier','POS billing operator with terminal transaction access','2026-10-01 18:51:44','2026-10-01 18:51:44'),(5,'Accountant','accountant','Financial and ledger record manager','2026-10-01 18:51:44','2026-10-01 18:51:44'),(6,'Special User','special_user','Restricted view user with configurable visibility percentages','2026-10-01 18:51:44','2026-10-01 18:51:44');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` (`id`, `permission_code`, `module`, `description`, `created_at`) VALUES (1,'dashboard.view','dashboard','View main dashboard','2026-10-01 18:51:44'),(2,'branches.view','branches','View branch list and details','2026-10-01 18:51:44'),(3,'branches.manage','branches','Create and edit branches','2026-10-01 18:51:44'),(4,'users.view','users','View user accounts','2026-10-01 18:51:44'),(5,'users.manage','users','Create and manage user accounts and branch assignments','2026-10-01 18:51:44'),(6,'settings.view','settings','View system settings','2026-10-01 18:51:44'),(7,'settings.manage','settings','Update system configuration','2026-10-01 18:51:44'),(8,'audit.view','audit','View system audit logs','2026-10-01 18:51:44'),(9,'products.view','products','View products list and details','2026-10-01 18:51:44'),(10,'products.create','products','Create new products','2026-10-01 18:51:44'),(11,'products.edit','products','Edit existing product details','2026-10-01 18:51:44'),(12,'products.status','products','Activate or deactivate products','2026-10-01 18:51:44'),(14,'categories.manage','categories','Manage categories list and status','2026-10-01 18:51:44'),(15,'suppliers.manage','suppliers','Manage suppliers list and status','2026-10-01 18:51:44'),(16,'inventory.view','inventory','View branch inventory levels, lots and ledger history','2026-10-01 18:51:44'),(17,'inventory.manage','inventory','Manage opening stock and stock adjustments','2026-10-01 18:51:44'),(18,'inventory.lots','inventory','View product price and cost lots','2026-10-01 18:51:44'),(19,'po.view','purchasing','View Purchase Orders','2026-10-01 18:51:44'),(20,'po.create','purchasing','Create Purchase Orders','2026-10-01 18:51:44'),(21,'po.approve','purchasing','Approve and cancel Purchase Orders','2026-10-01 18:51:44'),(22,'grn.view','purchasing','View Goods Received Notes','2026-10-01 18:51:44'),(23,'grn.create','purchasing','Create Goods Received Notes','2026-10-01 18:51:44'),(24,'grn.approve','purchasing','Approve Goods Received Notes','2026-10-01 18:51:44'),(25,'customers.view','customers','View customer list, profile and credit history','2026-10-01 18:51:44'),(26,'customers.manage','customers','Create and edit customer accounts and barcode cards','2026-10-01 18:51:44'),(27,'customers.status','customers','Activate or deactivate customer accounts','2026-10-01 18:51:44'),(28,'pos.access','pos','Access POS billing screen','2026-10-01 18:51:44'),(29,'sales.create','pos','Create POS billing transactions','2026-10-01 18:51:44'),(30,'sales.hold','pos','Hold and resume POS invoices','2026-10-01 18:51:44'),(31,'sales.override_price','pos','Override product selling price manually','2026-10-01 18:51:44'),(32,'sales.discount','pos','Apply item and invoice level discounts','2026-10-01 18:51:44'),(33,'vouchers.view','vouchers','View gift vouchers list and redemption status','2026-10-01 18:51:44'),(34,'vouchers.manage','vouchers','Create and manage gift vouchers','2026-10-01 18:51:44'),(35,'vouchers.redeem','vouchers','Redeem gift vouchers during POS payment settlement','2026-10-01 18:51:44'),(36,'sales.reprint_receipt','pos','Reprint customer sales receipt','2026-10-01 18:51:44'),(37,'returns.view','returns','View sales returns and history','2026-10-01 18:51:45'),(38,'returns.create','returns','Process sales returns, refunds and exchanges','2026-10-01 18:51:45'),(39,'returns.no_invoice','returns','Process returns without original invoice','2026-10-01 18:51:45'),(40,'customers.pay','customers','Process customer credit outstanding collections','2026-10-01 18:51:45'),(41,'suppliers.view_payments','purchasing','View supplier outstanding balances and payment history','2026-10-01 18:51:45'),(42,'suppliers.pay','purchasing','Process payments to suppliers against approved GRNs','2026-10-01 18:51:45'),(43,'accounting.view','accounting','View Chart of Accounts, Journal Entries, and General Ledger','2026-10-01 18:51:44'),(44,'accounts.manage','accounting','Create and manage Chart of Accounts','2026-10-01 18:51:44'),(45,'accounting.post_manual','accounting','Create manual double-entry journal postings','2026-10-01 18:51:44'),(46,'accounting.reverse','accounting','Post journal reversal entries','2026-10-01 18:51:44'),(47,'accounting.backfill','accounting','Execute historical accounting backfill migration','2026-10-01 18:51:44'),(48,'start_business_day','cash_drawer','Start / Open new business day for branch','2026-10-01 18:51:44'),(49,'manual_cash_movement','cash_drawer','Perform manual drawer cash in and cash out','2026-10-01 18:51:44'),(50,'close_business_day','cash_drawer','Perform day closing and cash reconciliation','2026-10-01 18:51:44'),(51,'view_closed_days','cash_drawer','View closed business days log history','2026-10-01 18:51:44'),(52,'view_cash_drawer','cash_drawer','View active cash drawer status and movement history','2026-10-01 18:51:44'),(53,'view_petty_cash','petty_cash','View petty cash dashboard, balance and transactions','2026-10-01 18:51:44'),(54,'create_expense','petty_cash','Create petty cash expense vouchers','2026-10-01 18:51:44'),(55,'manage_expense_categories','petty_cash','Create and edit expense categories & COA mapping','2026-10-01 18:51:44'),(56,'reimburse_petty_cash','petty_cash','Reimburse / top-up petty cash fund from bank or drawer','2026-10-01 18:51:44'),(57,'adjust_petty_cash','petty_cash','Perform manual petty cash adjustments with accounting','2026-10-01 18:51:44'),(58,'reverse_petty_cash_voucher','petty_cash','Cancel / reverse petty cash expense vouchers','2026-10-01 18:51:44'),(59,'view_bank_accounts','banking','View company bank accounts and balances','2026-10-01 18:51:44'),(60,'manage_bank_accounts','banking','Create, edit and manage company bank accounts and COA mapping','2026-10-01 18:51:44'),(61,'make_bank_deposit','banking','Deposit cash into company bank account','2026-10-01 18:51:44'),(62,'view_bank_register','banking','View bank transaction activity register and running balances','2026-10-01 18:51:44'),(63,'manage_bank_reconciliation','banking','Create, edit and complete bank reconciliation sessions','2026-10-01 18:51:44'),(64,'post_bank_adjustment','banking','Post bank charges, interest and direct adjustments','2026-10-01 18:51:44'),(65,'view_stock_transfers','transfers','View branch stock transfer requests and history','2026-10-01 18:51:44'),(66,'create_stock_transfer','transfers','Create and send branch stock transfers','2026-10-01 18:51:44'),(67,'receive_stock_transfer','transfers','Receive and confirm branch stock transfers','2026-10-01 18:51:44'),(68,'manage_stock_adjustments','inventory','Post manual stock adjustments (increase and decrease)','2026-10-01 18:51:44'),(69,'manage_damaged_stock','inventory','Move stock to damaged or wastage and record disposal','2026-10-01 18:51:44'),(70,'manage_stock_audits','inventory','Create, count, review and post physical stock audits','2026-10-01 18:51:44'),(71,'view_stock_ledger','inventory','View full append-only stock movement ledger history','2026-10-01 18:51:44'),(72,'view_supplier_returns','supplier_returns','View supplier purchase returns and credit history','2026-10-01 18:51:44'),(73,'create_supplier_return','supplier_returns','Create supplier purchase returns against GRN','2026-10-01 18:51:44'),(74,'manage_supplier_credits','supplier_returns','Settle supplier credit via refund or future GRN offset','2026-10-01 18:51:44'),(75,'view_cheques','cheques','View supplier cheques management register','2026-10-01 18:51:44'),(76,'clear_cheque','cheques','Confirm supplier cheque clearing to bank','2026-10-01 18:51:44'),(77,'bounce_cheque','cheques','Mark supplier cheque as bounced/returned and restore AP','2026-10-01 18:51:44'),(78,'cancel_cheque','cheques','Cancel pending supplier cheque and reverse allocation','2026-10-01 18:51:44'),(79,'view_reports','reports','View central reports and analytics viewer','2026-10-01 18:51:45'),(80,'export_reports','reports','Export reports to Excel/CSV, PDF, and print format','2026-10-01 18:51:45'),(81,'view_financial_statements','reports','View financial statements (Trial Balance, P&L, Balance Sheet)','2026-10-01 18:51:45'),(82,'view_card_settlements','banking','View Card Settlements & Unsettled Card Reports','2026-10-01 18:51:47'),(83,'create_card_settlement','banking','Create and Edit Card Settlement Drafts','2026-10-01 18:51:47'),(84,'post_card_settlement','banking','Post Card Settlements to Bank & General Ledger','2026-10-01 18:51:47'),(85,'reverse_card_settlement','banking','Reverse Posted Card Settlements','2026-10-01 18:51:47'),(86,'manage_card_processors','banking','Manage Card Processor / Acquirer Masters','2026-10-01 18:51:47'),(87,'employees.view','employees','View Employees Directory','2026-10-11 23:40:25'),(88,'employees.manage','employees','Create & Edit Employees','2026-10-11 23:40:25'),(89,'payroll.view','payroll','View Payroll Ledgers & Periods','2026-10-11 23:40:25'),(90,'payroll.create','payroll','Create & Draft Payroll Periods','2026-10-11 23:40:25'),(91,'payroll.approve','payroll','Approve & Post Payroll Journals','2026-10-11 23:40:25'),(92,'payroll.pay','payroll','Disburse Salaries & Advances','2026-10-11 23:40:25'),(93,'payroll.remit','payroll','Remit Statutory EPF & ETF','2026-10-11 23:40:25'),(94,'expenses.view','expenses','View Expense List & Details','2026-10-17 21:53:36'),(95,'expenses.create','expenses','Record New Expense','2026-10-17 21:54:29'),(96,'expenses.edit_draft','expenses','Edit Draft Expense','2026-10-17 21:54:29'),(97,'expenses.post','expenses','Post Expense to Accounting','2026-10-17 21:54:29'),(98,'expenses.reverse','expenses','Reverse Posted Expense','2026-10-17 21:54:29'),(99,'expenses.export','expenses','Export Expense Records','2026-10-17 21:54:29'),(100,'expenses.view_reports','expenses','View Expense Analytics & Reports','2026-10-17 21:54:29'),(101,'expenses.manage_categories','expenses','Manage Expense Categories','2026-10-17 21:54:29'),(102,'barcode_labels.view','inventory','View Barcode & Price Tag Label Printing Generator','2026-11-05 00:27:32'),(103,'barcode_labels.print','inventory','Generate and Print TSC Thermal Barcode Labels & Setup Printer','2026-11-05 00:27:32'),(104,'discounts.view','discounts','View Discounts & Promotional Rules List','2026-11-05 00:27:32'),(105,'discounts.manage','discounts','Create, Edit, and Manage Discounts & Promotions','2026-11-05 00:27:32'),(107,'brands.delete','brands','Delete Brands to Trash Bin','2026-11-05 00:27:32'),(108,'categories.view','categories','View Product Categories List','2026-11-05 00:27:32'),(109,'categories.delete','categories','Delete Categories to Trash Bin','2026-11-05 00:27:32'),(110,'suppliers.view','suppliers','View Suppliers Directory and Profiles','2026-11-05 00:27:32'),(111,'suppliers.delete','suppliers','Delete Suppliers to Trash Bin','2026-11-05 00:27:32'),(112,'products.delete','products','Delete Products to Trash Bin and Restore','2026-11-05 00:27:32'),(113,'products.import','products','Import Products via CSV Batch Upload','2026-11-05 00:27:32'),(114,'products.export','products','Export Products Catalog to CSV','2026-11-05 00:27:32'),(115,'customers.delete','customers','Delete Customer Accounts','2026-11-05 00:27:32'),(116,'customers.import','customers','Import Customers via CSV Batch Upload','2026-11-05 00:27:32'),(117,'customers.export','customers','Export Customer Records to CSV','2026-11-05 00:27:32'),(118,'sales.view','pos','View Sales History Transactions and Invoices','2026-11-05 00:27:32'),(119,'sales.export','pos','Export Sales History to CSV','2026-11-05 00:27:32'),(120,'po.cancel','purchasing','Cancel Approved or Pending Purchase Orders','2026-11-05 00:27:32'),(121,'po.delete','purchasing','Delete Purchase Orders','2026-11-05 00:27:32'),(122,'grn.cancel','purchasing','Cancel or Reverse Goods Received Notes','2026-11-05 00:27:32'),(125,'roles.view','users','View Roles & Permissions Matrix','2026-11-05 00:27:32'),(126,'roles.manage','users','Manage Roles and Edit Role Permissions','2026-11-05 00:27:32'),(127,'users.delete','users','Deactivate or Delete User Accounts','2026-11-05 00:27:32'),(128,'branches.delete','branches','Delete Branches','2026-11-05 00:27:32'),(129,'stock_issues.view','inventory','View Stock Usage & Internal Issues','2026-11-19 05:28:44'),(130,'stock_issues.create','inventory','Create Stock Usage & Internal Issues','2026-11-19 05:28:44'),(131,'stock_issues.approve','inventory','Approve Stock Usage & Internal Issues','2026-11-19 05:28:44'),(132,'stock_issues.print','inventory','Print Stock Issue Vouchers','2026-11-19 05:28:44'),(133,'stock_issues.reverse','inventory','Reverse / Cancel Stock Issues','2026-11-19 05:28:44'),(134,'attendance.view','attendance','View Daily Attendance & Exception Records','2026-11-21 00:24:52'),(135,'attendance.record','attendance','Record & Revert Employee Absences, Half Days & Leaves','2026-11-21 00:24:52'),(136,'attendance.manage','attendance','Manage Attendance Settings & Holiday Calendar','2026-11-21 00:24:52'),(137,'attendance.reports','attendance','View & Export Attendance Reports & Payroll Summaries','2026-11-21 00:24:52'),(138,'view_bank_transfers','banking','View bank-to-bank transfer history and vouchers','2026-11-24 18:15:24'),(139,'create_bank_transfer','banking','Create bank-to-bank fund transfers','2026-11-24 18:15:24'),(140,'reverse_bank_transfer','banking','Reverse posted bank-to-bank fund transfers','2026-11-24 18:15:24'),(141,'online.store.access','online_store','Access Online Store management portal & dashboard shell','2026-11-29 12:43:57'),(142,'online.dashboard.view','online_store','View Online Store overview metrics & system status','2026-11-29 12:43:57'),(143,'online.settings.manage','online_store','Manage Online Store configuration, domain, and policies','2026-11-29 12:43:57'),(144,'online.transfers.manage','online_store','Full permission for Physical-to-Online stock transfers (create, approve, dispatch, receive)','2026-11-29 12:43:57'),(145,'online.orders.view','online_store','View Online Store customer orders and reservations','2026-11-29 12:43:57'),(146,'online.inventory.view','online_store','View Online Store stock levels and lot reserves','2026-11-29 12:43:57');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` (`role_id`, `permission_id`) VALUES (1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),(1,8),(1,9),(1,10),(1,11),(1,12),(1,14),(1,15),(1,16),(1,17),(1,18),(1,19),(1,20),(1,21),(1,22),(1,23),(1,24),(1,25),(1,26),(1,27),(1,28),(1,29),(1,30),(1,31),(1,32),(1,33),(1,34),(1,35),(1,36),(1,37),(1,38),(1,39),(1,40),(1,41),(1,42),(1,43),(1,44),(1,45),(1,46),(1,47),(1,48),(1,49),(1,50),(1,51),(1,52),(1,53),(1,54),(1,55),(1,56),(1,57),(1,58),(1,59),(1,60),(1,61),(1,62),(1,63),(1,64),(1,65),(1,66),(1,67),(1,68),(1,69),(1,70),(1,71),(1,72),(1,73),(1,74),(1,75),(1,76),(1,77),(1,78),(1,79),(1,80),(1,81),(1,82),(1,83),(1,84),(1,85),(1,86),(1,87),(1,88),(1,89),(1,90),(1,91),(1,92),(1,93),(1,94),(1,95),(1,96),(1,97),(1,98),(1,99),(1,100),(1,101),(1,102),(1,103),(1,104),(1,105),(1,107),(1,108),(1,109),(1,110),(1,111),(1,112),(1,113),(1,114),(1,115),(1,116),(1,117),(1,118),(1,119),(1,120),(1,121),(1,122),(1,125),(1,126),(1,127),(1,128),(1,129),(1,130),(1,131),(1,132),(1,133),(1,134),(1,135),(1,136),(1,137),(1,138),(1,139),(1,140),(1,141),(1,142),(1,143),(1,144),(1,145),(1,146),(2,1),(2,2),(2,3),(2,4),(2,5),(2,6),(2,7),(2,8),(2,9),(2,10),(2,11),(2,12),(2,14),(2,15),(2,16),(2,17),(2,18),(2,19),(2,20),(2,21),(2,22),(2,23),(2,24),(2,25),(2,26),(2,27),(2,28),(2,29),(2,30),(2,31),(2,32),(2,33),(2,34),(2,35),(2,36),(2,37),(2,38),(2,39),(2,40),(2,41),(2,42),(2,43),(2,44),(2,45),(2,46),(2,47),(2,48),(2,49),(2,50),(2,51),(2,52),(2,53),(2,54),(2,55),(2,56),(2,57),(2,58),(2,59),(2,60),(2,61),(2,62),(2,63),(2,64),(2,65),(2,66),(2,67),(2,68),(2,69),(2,70),(2,71),(2,72),(2,73),(2,74),(2,75),(2,76),(2,77),(2,78),(2,79),(2,80),(2,81),(2,82),(2,83),(2,84),(2,85),(2,86),(2,87),(2,88),(2,89),(2,90),(2,91),(2,92),(2,93),(2,94),(2,95),(2,96),(2,97),(2,98),(2,99),(2,100),(2,101),(2,102),(2,103),(2,104),(2,105),(2,107),(2,108),(2,109),(2,110),(2,111),(2,112),(2,113),(2,114),(2,115),(2,116),(2,117),(2,118),(2,119),(2,120),(2,121),(2,122),(2,125),(2,126),(2,127),(2,128),(2,129),(2,130),(2,131),(2,132),(2,133),(2,138),(2,139),(2,140),(2,141),(2,142),(2,143),(2,144),(2,145),(2,146),(3,1),(3,2),(3,4),(3,6),(3,9),(3,10),(3,11),(3,12),(3,14),(3,15),(3,16),(3,17),(3,18),(3,19),(3,20),(3,21),(3,22),(3,23),(3,24),(3,25),(3,26),(3,27),(3,28),(3,29),(3,30),(3,31),(3,32),(3,33),(3,34),(3,35),(3,36),(3,37),(3,38),(3,39),(3,40),(3,41),(3,42),(3,43),(3,44),(3,45),(3,46),(3,47),(3,48),(3,49),(3,50),(3,51),(3,52),(3,53),(3,54),(3,55),(3,56),(3,57),(3,58),(3,59),(3,60),(3,61),(3,62),(3,63),(3,64),(3,65),(3,66),(3,67),(3,68),(3,69),(3,70),(3,71),(3,72),(3,73),(3,74),(3,75),(3,76),(3,77),(3,78),(3,79),(3,81),(3,82),(3,83),(3,84),(3,85),(3,86),(3,87),(3,88),(3,89),(3,90),(3,91),(3,92),(3,93),(3,94),(3,95),(3,97),(3,99),(3,100),(3,101),(3,102),(3,103),(3,104),(3,105),(3,108),(3,110),(3,113),(3,114),(3,116),(3,117),(3,118),(3,119),(3,120),(3,122),(3,129),(3,130),(3,132),(3,141),(3,142),(3,144),(3,145),(3,146),(4,12),(4,25),(4,26),(4,27),(4,28),(4,29),(4,30),(4,31),(4,32),(4,35),(4,36),(4,37),(4,38),(4,39),(4,40),(5,1),(5,6),(5,8),(5,9),(5,16),(5,18),(5,19),(5,22),(5,25),(5,26),(5,28),(5,29),(5,30),(5,33),(5,36),(5,40),(5,41),(5,42),(5,43),(5,44),(5,45),(5,46),(5,47),(5,48),(5,49),(5,50),(5,51),(5,52),(5,53),(5,54),(5,55),(5,56),(5,57),(5,58),(5,59),(5,60),(5,61),(5,62),(5,63),(5,64),(5,65),(5,66),(5,67),(5,68),(5,69),(5,70),(5,71),(5,72),(5,73),(5,74),(5,75),(5,76),(5,77),(5,78),(5,79),(5,80),(5,81),(5,82),(5,83),(5,84),(5,85),(5,86),(5,138),(5,139),(5,140),(6,1),(6,9),(6,16),(6,19),(6,22),(6,25),(6,79),(6,81);
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `chart_of_accounts`
--

LOCK TABLES `chart_of_accounts` WRITE;
/*!40000 ALTER TABLE `chart_of_accounts` DISABLE KEYS */;
INSERT INTO `chart_of_accounts` (`id`, `account_code`, `account_name`, `account_type`, `parent_id`, `branch_id`, `is_system`, `status`, `created_at`, `updated_at`) VALUES (1,'1010','Cash in Hand','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(2,'1015','Petty Cash','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(3,'1020','Bank Account','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(4,'1030','Card Receivable','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(5,'1040','Customer Receivables (AR)','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(6,'1200','Inventory Asset','asset',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(7,'1250','Damaged Inventory Loss','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(8,'2010','Gift Voucher Liability','liability',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(9,'2020','Supplier Payables (AP)','liability',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(10,'3010','Opening Balance Equity','equity',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(11,'4010','Sales Revenue','income',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(12,'4020','Sales Returns & Allowances','income',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(13,'5010','Cost of Goods Sold (COGS)','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(14,'5020','Inventory Adjustments','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(15,'5030','Sales Discounts','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(16,'5040','Cash Shortage / Overage','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(17,'5100','General Operating Expenses','expense',NULL,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(20,'5300','Inventory Adjustment Account','expense',16,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(21,'5310','Damage & Wastage Expense Account','expense',16,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(22,'1045','Supplier Credit / Receivable Account','asset',3,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(23,'2025','Outstanding Cheques / Cheques Issued Account','liability',7,NULL,1,'active','2026-10-01 18:51:44','2026-10-01 18:51:44'),(24,'4050','Bank Interest / Other Income Account','income',NULL,NULL,1,'active','2026-10-01 18:51:45','2026-10-01 18:51:45'),(32,'5170','Card Processing Fees','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(33,'5110','Fuel & Transport Expense','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(34,'5120','Meals & Refreshment Expense','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(35,'5130','Utilities & Bills Expense','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(36,'5140','Repairs & Maintenance Expense','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(37,'5150','Accommodation & Travel Expense','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(38,'5160','General Office Expenses','expense',NULL,NULL,1,'active','2026-10-01 18:51:47','2026-10-01 18:51:47'),(49,'1012','Cash Drawer','asset',NULL,NULL,1,'active','2026-10-11 01:10:05','2026-10-11 01:10:05'),(50,'1048','Employee Salary Advances','asset',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(51,'2050','Salaries & Wages Payable','liability',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(52,'2055','EPF Payable','liability',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(53,'2060','ETF Payable','liability',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(54,'5200','Salaries & Wages Expense','expense',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(55,'5210','Employer EPF & ETF Contribution Expense','expense',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(56,'5220','Sales Commissions & Employee Allowances Expense','expense',NULL,NULL,1,'active','2026-10-11 23:39:54','2026-10-11 23:39:54'),(57,'1032','KOKO Payments Receivable','asset',NULL,NULL,1,'active','2026-10-12 00:40:02','2026-10-12 00:40:02'),(99,'2030','Accrued Expenses & Operating Payables','liability',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(100,'5135','Rent & Property Expense','expense',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(101,'5145','Cleaning & Sanitation Expense','expense',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(102,'5180','Bank Charges & Transaction Fees','expense',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(103,'5190','Advertising & Marketing Expense','expense',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(104,'5195','Professional & Administrative Fees','expense',NULL,NULL,1,'active','2026-10-17 21:53:36','2026-10-17 21:53:36'),(113,'1035','Cheques in Hand','asset',NULL,NULL,1,'active','2026-10-21 01:43:37','2026-10-21 01:43:37'),(136,'1021','Sampath Bank - Mahasen Wimalarathne (022050005228)','asset',3,1,0,'active','2026-11-04 22:24:24','2026-11-04 22:24:24'),(137,'1022','Lovalla - SDB - Business Account (3592377)','asset',3,1,0,'active','2026-11-04 22:25:09','2026-11-04 22:25:09'),(138,'1023','SDB - Business Account (3430033)','asset',3,1,0,'active','2026-11-04 22:26:29','2026-11-04 22:26:29'),(139,'1024','Union Bank - Business Account (0680201000040730)','asset',3,1,0,'active','2026-11-04 22:27:20','2026-11-04 22:27:20'),(140,'1025','Amex - Business Account (1010101010)','asset',3,1,0,'active','2026-11-04 22:28:02','2026-11-04 22:28:02'),(141,'1026','TMP - Sandaru - Sandaru Bandara (0000000000)','asset',3,1,0,'active','2026-11-04 22:29:31','2026-11-04 22:29:31'),(142,'1027','TMP - Chamath - Chamath Weerasekara (1000000000)','asset',3,1,0,'active','2026-11-04 22:30:18','2026-11-04 22:30:18'),(143,'1028','Sampath Bank - B - Buwaneka Wimalarathna (106452892632)','asset',3,NULL,0,'active','2026-11-17 09:36:46','2026-11-17 09:38:21'),(144,'1029','Sampath Bank - M - Mahasen Wimalarathne (100652219230)','asset',3,NULL,0,'active','2026-11-17 09:38:07','2026-11-17 09:38:07'),(145,'1031','HNB - A - Anushka Jayakodi (100020305696)','asset',3,NULL,0,'active','2026-11-17 09:39:42','2026-11-19 09:03:23'),(146,'1033','SDB - Mahasen Wimalarathne (3430068)','asset',3,NULL,0,'active','2026-11-17 09:40:46','2026-11-17 09:40:46'),(147,'1011','Cash in Hand (Buwaneka)','asset',NULL,NULL,0,'active','2026-11-17 16:45:01','2026-11-17 16:45:01'),(148,'3020','Owner Drawings / Personal Withdrawals','equity',NULL,NULL,1,'active','2026-11-19 05:28:44','2026-11-19 05:28:44'),(149,'5230','Staff Welfare & Consumables Expense','expense',NULL,NULL,1,'active','2026-11-19 05:28:44','2026-11-19 05:28:44');
/*!40000 ALTER TABLE `chart_of_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `expense_categories`
--

LOCK TABLES `expense_categories` WRITE;
/*!40000 ALTER TABLE `expense_categories` DISABLE KEYS */;
INSERT INTO `expense_categories` (`id`, `name`, `code`, `account_id`, `description`, `status`, `deleted_at`, `created_at`, `updated_at`) VALUES (1,'Transport','EXP-TRAN217',17,'Quick-created from Expense Voucher','active',NULL,'2026-11-05 13:03:39',NULL),(2,'Birthday Celebration','EXP-CAKE288',17,NULL,'active',NULL,'2026-11-05 13:05:23','2026-11-05 14:02:49'),(3,'Polythene bag','EXP-POLY714',17,'Quick-created from Expense Management','active',NULL,'2026-11-05 13:50:25',NULL),(4,'Birthday Allowance','EXP-BIRT723',17,'Quick-created from Expense Management','active',NULL,'2026-11-05 14:11:49',NULL),(5,'TEA','EXP-TEA394',17,'Quick-created from Expense Management','active',NULL,'2026-11-07 20:36:54',NULL),(6,'Water','EXP-WATE556',17,'Quick-created from Expense Management','active',NULL,'2026-11-10 10:14:48',NULL),(7,'Owner salary','EXP-OWNE408',17,'Quick-created from Expense Management','active',NULL,'2026-11-10 13:34:56',NULL),(8,'Stock Purchasing','EXP-STOC416',17,'Quick-created from Expense Management','active',NULL,'2026-11-10 13:38:29',NULL),(9,'Chemical','EXP-CHEM740',17,'Quick-created from Expense Management','active',NULL,'2026-11-10 13:55:28',NULL),(10,'Courier','EXP-COUR900',17,'Quick-created from Expense Management','active',NULL,'2026-11-13 16:51:20',NULL),(11,'Worship items','EXP-WORS590',17,'Quick-created from Expense Management','active',NULL,'2026-11-13 16:58:41',NULL),(12,'Tea Items','EXP-TEAI783',17,'Quick-created from Expense Management','active',NULL,'2026-11-18 17:03:22',NULL),(13,'Printer','EXP-PRIN696',17,'Quick-created from Expense Management','active',NULL,'2026-11-19 18:41:25',NULL),(14,'Sticker','EXP-STIC515',17,'Quick-created from Expense Management','active',NULL,'2026-11-20 18:36:10',NULL),(15,'MOH','EXP-MOH736',17,'Quick-created from Expense Management','active',NULL,'2026-11-20 18:37:14',NULL),(16,'CLEANER','EXP-CLEA844',17,'Quick-created from Expense Management','active',NULL,'2026-11-21 18:32:38',NULL),(17,'CLEANER ITEM','EXP-CLEA836',17,'Quick-created from Expense Management','active',NULL,'2026-11-21 18:32:52',NULL),(18,'Cleaning Items','EXP-CLEA475',17,'Quick-created from Expense Management','active',NULL,'2026-11-22 12:46:19',NULL),(19,'Connection Payments','EXP-CONN515',17,'Quick-created from Expense Management','active',NULL,'2026-11-22 12:49:36',NULL),(20,'POLY BAG','EXP-POLY179',17,'Quick-created from Expense Management','active',NULL,'2026-11-22 20:30:00',NULL),(21,'Shop Maintenance','EXP-SHOP595',17,'Quick-created from Expense Management','active',NULL,'2026-11-23 19:01:02',NULL),(22,'Against to Purchase Invoice','EXP-AGAI946',17,'Quick-created from Expense Management','active',NULL,'2026-11-23 19:05:05',NULL),(23,'SLT','EXP-SLT536',17,'Quick-created from Expense Management','active',NULL,'2026-11-23 19:11:22',NULL),(24,'Water Bill','EXP-WATE758',17,'Quick-created from Expense Management','active',NULL,'2026-11-23 19:12:13',NULL),(25,'ETF','EXP-ETF692',17,'Quick-created from Expense Management','active',NULL,'2026-11-24 10:29:25',NULL),(26,'Medical Items','EXP-MEDI833',17,'Quick-created from Expense Management','active',NULL,'2026-11-24 12:12:42',NULL),(27,'Other','EXP-OTHE144',17,'Quick-created from Expense Management','active',NULL,'2026-11-24 12:13:42',NULL),(28,'Building Rent','EXP-BUIL868',17,'Quick-created from Expense Management','active',NULL,'2026-11-26 20:15:12',NULL),(29,'EPF','EXP-EPF605',17,'Quick-created from Expense Management','active',NULL,'2026-11-26 20:44:45',NULL),(30,'Charity','EXP-CHAR161',17,'Quick-created from Expense Management','active',NULL,'2026-11-27 20:19:59',NULL);
/*!40000 ALTER TABLE `expense_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `card_processors`
--

LOCK TABLES `card_processors` WRITE;
/*!40000 ALTER TABLE `card_processors` DISABLE KEYS */;
/*!40000 ALTER TABLE `card_processors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `branches`
--

LOCK TABLES `branches` WRITE;
/*!40000 ALTER TABLE `branches` DISABLE KEYS */;
INSERT INTO `branches` (`id`, `name`, `code`, `address`, `phone`, `email`, `status`, `created_at`, `updated_at`, `deleted_at`) VALUES (1,'DMA Auto Electricals - Main Branch','BR-DMA-01','','','info@dma.trycurtiss.com','active','2026-12-09 11:46:10','2026-12-09 11:46:10',NULL);
/*!40000 ALTER TABLE `branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `system_settings`
--

LOCK TABLES `system_settings` WRITE;
/*!40000 ALTER TABLE `system_settings` DISABLE KEYS */;
INSERT INTO `system_settings` (`id`, `setting_key`, `setting_value`, `setting_group`, `description`, `updated_by`, `updated_at`) VALUES (111,'business_name','DMA Auto Electricals','general',NULL,NULL,'2026-12-09 11:46:10'),(112,'business_email','info@dma.trycurtiss.com','general',NULL,NULL,'2026-12-09 11:46:10'),(113,'business_website','dma.trycurtiss.com','general',NULL,NULL,'2026-12-09 11:46:10'),(114,'koko_merchant_name','DMA Auto Electricals','payment',NULL,NULL,'2026-12-09 11:46:10'),(115,'sms_sender_id','DMA','notifications',NULL,NULL,'2026-12-09 11:46:10');
/*!40000 ALTER TABLE `system_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` (`id`, `username`, `email`, `password_hash`, `pin_hash`, `full_name`, `phone`, `role_id`, `status`, `last_login_at`, `created_at`, `updated_at`, `deleted_at`) VALUES (1,'admin','admin@dma.trycurtiss.com','$2y$10$..lBqn3cdBJ8NpCxS/W5Z.I/LxwAQKndJxvfw7/v/.yh4/ksCv6fq','$2y$10$CtvXuamf1pBArJ9sT4DOUeViWqNQ.xjL0ImNXZsE1fuc3KNtgWcAm','Super Admin',NULL,1,'active','2026-12-09 11:50:22','2026-12-09 11:46:10','2026-12-09 11:50:22',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` (`user_id`, `role_id`, `assigned_at`) VALUES (1,1,'2026-12-09 11:46:10');
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09 12:09:55
