<?php
/**
 * Curtiss POS - Online Storefront Content & SEO Shell
 * Stage 02 Shell Foundation (Full Workflow scheduled for Stage 05)
 */

declare(strict_types=1);

require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/core/Auth.php';
require_once __DIR__ . '/core/OnlineContext.php';
require_once __DIR__ . '/core/View.php';

// Enforce backend access boundary (Super Admin, Admin, Manager)
OnlineContext::requireAccess();

$pageTitle = 'Storefront CMS & SEO Content';
$user = Auth::user();

// Fetch Stage 05 Customer Identity & Storefront Metrics
$db = Database::getInstance()->getConnection();
$onlineCustCount = (int)$db->query("SELECT COUNT(*) FROM `customers` WHERE `online_registered_at` IS NOT NULL AND `deleted_at` IS NULL")->fetchColumn();
$addressCount = (int)$db->query("SELECT COUNT(*) FROM `online_customer_addresses` WHERE `deleted_at` IS NULL")->fetchColumn();
$activeSessions = (int)$db->query("SELECT COUNT(*) FROM `online_customer_sessions` WHERE `expires_at` > NOW()")->fetchColumn();

View::renderOnline('online/website', [
    'user'            => $user,
    'onlineCustCount' => $onlineCustCount,
    'addressCount'    => $addressCount,
    'activeSessions'  => $activeSessions,
], $pageTitle);
