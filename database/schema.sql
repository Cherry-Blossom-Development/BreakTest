-- =============================================================================
-- Test Database Schema
-- Generated from production database: breakroom
-- Generated at: 2026-12-21T15:12:55.441Z
--
-- Blacklisted tables (not included):
--   - test_cases
--   - test_runs
--   - test_suites
-- =============================================================================

-- Disable foreign key checks during schema creation
SET FOREIGN_KEY_CHECKS = 0;

-- =============================================================================
-- Drop existing tables (in reverse dependency order)
-- =============================================================================

DROP TABLE IF EXISTS `tickets`;
DROP TABLE IF EXISTS `ticket_status_history`;
DROP TABLE IF EXISTS `ticket_projects`;
DROP TABLE IF EXISTS `ticket_dependencies`;
DROP TABLE IF EXISTS `ticket_contributors`;
DROP TABLE IF EXISTS `ticket_comments`;
DROP TABLE IF EXISTS `ticket_attachments`;
DROP TABLE IF EXISTS `session_comments`;
DROP TABLE IF EXISTS `blog_comments`;
DROP TABLE IF EXISTS `haulonaut_pilot_inventory`;
DROP TABLE IF EXISTS `haulonaut_pilots`;
DROP TABLE IF EXISTS `haulonaut_probe_missions`;
DROP TABLE IF EXISTS `haulonaut_surface_maps`;
DROP TABLE IF EXISTS `haulonaut_tracking_buoys`;
DROP TABLE IF EXISTS `haulonaut_trade_offers`;
DROP TABLE IF EXISTS `haulonaut_visited_sectors`;
DROP TABLE IF EXISTS `notifications`;
DROP TABLE IF EXISTS `shortlist_sessions`;
DROP TABLE IF EXISTS `band_page_songs`;
DROP TABLE IF EXISTS `custom_domains`;
DROP TABLE IF EXISTS `employees`;
DROP TABLE IF EXISTS `events`;
DROP TABLE IF EXISTS `game_settings`;
DROP TABLE IF EXISTS `game_users`;
DROP TABLE IF EXISTS `haulonaut_sector_features`;
DROP TABLE IF EXISTS `haulonaut_sector_links`;
DROP TABLE IF EXISTS `haulonaut_sectors`;
DROP TABLE IF EXISTS `mashup_sources`;
DROP TABLE IF EXISTS `notification_type_groups`;
DROP TABLE IF EXISTS `notification_type_users`;
DROP TABLE IF EXISTS `notification_types`;
DROP TABLE IF EXISTS `open_positions`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `project_members`;
DROP TABLE IF EXISTS `projects`;
DROP TABLE IF EXISTS `scheduled_chat_messages`;
DROP TABLE IF EXISTS `session_ratings`;
DROP TABLE IF EXISTS `sessions`;
DROP TABLE IF EXISTS `shortlists`;
DROP TABLE IF EXISTS `user_groups`;
DROP TABLE IF EXISTS `user_instruments`;
DROP TABLE IF EXISTS `user_permissions`;
DROP TABLE IF EXISTS `user_post_last_read`;
DROP TABLE IF EXISTS `user_skills`;
DROP TABLE IF EXISTS `users_rooms`;
DROP TABLE IF EXISTS `account_deletion_requests`;
DROP TABLE IF EXISTS `analytics_feature_usage`;
DROP TABLE IF EXISTS `analytics_logins`;
DROP TABLE IF EXISTS `analytics_marketing_pageviews`;
DROP TABLE IF EXISTS `analytics_visits`;
DROP TABLE IF EXISTS `audio_defaults`;
DROP TABLE IF EXISTS `band_email_invites`;
DROP TABLE IF EXISTS `band_member_instruments`;
DROP TABLE IF EXISTS `band_members`;
DROP TABLE IF EXISTS `band_pages`;
DROP TABLE IF EXISTS `band_setlists`;
DROP TABLE IF EXISTS `bands`;
DROP TABLE IF EXISTS `blog_posts`;
DROP TABLE IF EXISTS `breakroom_block_positions`;
DROP TABLE IF EXISTS `breakroom_blocks`;
DROP TABLE IF EXISTS `breakroom_updates`;
DROP TABLE IF EXISTS `chat_messages`;
DROP TABLE IF EXISTS `chat_rooms`;
DROP TABLE IF EXISTS `collection_items`;
DROP TABLE IF EXISTS `companies`;
DROP TABLE IF EXISTS `content_filter_keywords`;
DROP TABLE IF EXISTS `content_flags`;
DROP TABLE IF EXISTS `creation_logs`;
DROP TABLE IF EXISTS `event_types`;
DROP TABLE IF EXISTS `feature_users`;
DROP TABLE IF EXISTS `features`;
DROP TABLE IF EXISTS `friends`;
DROP TABLE IF EXISTS `gallery_artworks`;
DROP TABLE IF EXISTS `game_admins`;
DROP TABLE IF EXISTS `game_instances`;
DROP TABLE IF EXISTS `games`;
DROP TABLE IF EXISTS `greywire_catalog`;
DROP TABLE IF EXISTS `greywire_pedal_events`;
DROP TABLE IF EXISTS `greywire_pedal_transfers`;
DROP TABLE IF EXISTS `greywire_pedals`;
DROP TABLE IF EXISTS `group_permissions`;
DROP TABLE IF EXISTS `groups`;
DROP TABLE IF EXISTS `haulonaut_items`;
DROP TABLE IF EXISTS `instruments`;
DROP TABLE IF EXISTS `lyrics`;
DROP TABLE IF EXISTS `musician_profiles`;
DROP TABLE IF EXISTS `permissions`;
DROP TABLE IF EXISTS `skills`;
DROP TABLE IF EXISTS `song_collaborators`;
DROP TABLE IF EXISTS `songs`;
DROP TABLE IF EXISTS `survey_responses`;
DROP TABLE IF EXISTS `system_emails`;
DROP TABLE IF EXISTS `user_band_history`;
DROP TABLE IF EXISTS `user_blocks`;
DROP TABLE IF EXISTS `user_blog`;
DROP TABLE IF EXISTS `user_collections`;
DROP TABLE IF EXISTS `user_devices`;
DROP TABLE IF EXISTS `user_fcm_tokens`;
DROP TABLE IF EXISTS `user_gallery`;
DROP TABLE IF EXISTS `user_jobs`;
DROP TABLE IF EXISTS `user_news_preferences`;
DROP TABLE IF EXISTS `user_payment_connect`;
DROP TABLE IF EXISTS `user_payment_customers`;
DROP TABLE IF EXISTS `user_settings`;
DROP TABLE IF EXISTS `user_shipping_settings`;
DROP TABLE IF EXISTS `user_shortcuts`;
DROP TABLE IF EXISTS `user_storefront`;
DROP TABLE IF EXISTS `user_subscriptions`;
DROP TABLE IF EXISTS `users`;

-- =============================================================================
-- Create tables (in dependency order)
-- =============================================================================

CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `handle` varchar(32) NOT NULL,
  `first_name` varchar(32) DEFAULT NULL,
  `last_name` varchar(32) DEFAULT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified` tinyint(1) DEFAULT 0,
  `verification_token` varchar(64) DEFAULT NULL,
  `verification_expires_at` timestamp NULL DEFAULT NULL,
  `hash` varchar(64) DEFAULT NULL,
  `salt` varchar(32) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `bio` text DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `timezone` varchar(64) DEFAULT NULL,
  `city` varchar(128) DEFAULT NULL,
  `latitude` decimal(9,6) DEFAULT NULL,
  `longitude` decimal(9,6) DEFAULT NULL,
  `work_bio` text DEFAULT NULL,
  `password_reset_token` varchar(64) DEFAULT NULL,
  `password_reset_expires_at` timestamp NULL DEFAULT NULL,
  `is_flag_banned` tinyint(1) DEFAULT 0,
  `is_internal` tinyint(1) NOT NULL DEFAULT 0,
  `is_guest` tinyint(1) NOT NULL DEFAULT 0,
  `signup_platform` enum('web','android','ios') NOT NULL DEFAULT 'web',
  `signup_visitor_id` varchar(64) DEFAULT NULL,
  `real_user_number` int(11) DEFAULT NULL,
  `alternate_email` varchar(255) DEFAULT NULL,
  `alternate_email_verified` tinyint(1) NOT NULL DEFAULT 0,
  `alternate_email_verification_token` varchar(64) DEFAULT NULL,
  `alternate_email_verification_expires_at` timestamp NULL DEFAULT NULL,
  `send_notices_to_alternate_email` tinyint(1) NOT NULL DEFAULT 0,
  `signup_site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `greywire_granted_at` datetime DEFAULT NULL,
  `greywire_joined_at` datetime DEFAULT NULL,
  `greywire_granted_by` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `handle` (`handle`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `real_user_number` (`real_user_number`)
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_subscriptions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `platform` enum('google','apple','promo','stripe','square') NOT NULL,
  `platform_subscription_id` varchar(500) NOT NULL,
  `status` enum('active','cancelled','expired','grace_period') NOT NULL DEFAULT 'active',
  `expires_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `user_subscriptions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `user_storefront` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `store_url` varchar(100) DEFAULT NULL,
  `page_title` varchar(255) DEFAULT NULL,
  `is_public` tinyint(1) DEFAULT 0,
  `discover_activity_at` timestamp NULL DEFAULT NULL,
  `content` longtext DEFAULT NULL,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`settings`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `external_url` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `store_url` (`store_url`),
  KEY `idx_storefront_public` (`is_public`,`discover_activity_at`),
  CONSTRAINT `user_storefront_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_shortcuts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(64) NOT NULL,
  `url` varchar(512) NOT NULL,
  `icon` varchar(32) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user_shortcuts_user` (`user_id`),
  KEY `idx_user_shortcuts_order` (`user_id`,`sort_order`),
  CONSTRAINT `user_shortcuts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_shipping_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `address_line1` varchar(255) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state_region` varchar(100) DEFAULT NULL,
  `zip` varchar(20) DEFAULT NULL,
  `country` varchar(100) NOT NULL DEFAULT 'US',
  `ship_destinations` varchar(50) NOT NULL DEFAULT 'us_only',
  `processing_time` varchar(50) NOT NULL DEFAULT '1_2_days',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `user_shipping_settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_settings` (
  `user_id` int(11) NOT NULL,
  `notifications_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `notify_chat_messages` tinyint(1) NOT NULL DEFAULT 1,
  `notify_friend_requests` tinyint(1) NOT NULL DEFAULT 1,
  `notify_blog_comments` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `user_settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_payment_customers` (
  `user_id` int(11) NOT NULL,
  `processor` enum('stripe','square') NOT NULL DEFAULT 'stripe',
  `processor_customer_id` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `user_payment_customers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_payment_connect` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `processor` enum('stripe','square') NOT NULL DEFAULT 'stripe',
  `processor_account_id` varchar(255) NOT NULL,
  `access_token_encrypted` text DEFAULT NULL,
  `refresh_token_encrypted` text DEFAULT NULL,
  `token_expires_at` datetime DEFAULT NULL,
  `onboarding_complete` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `user_payment_connect_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_news_preferences` (
  `user_id` int(11) NOT NULL,
  `enabled_sources` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`enabled_sources`)),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_news_prefs_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(150) NOT NULL,
  `company` varchar(150) NOT NULL,
  `location` varchar(150) DEFAULT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `is_current` tinyint(1) DEFAULT 0,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user_jobs_user_id` (`user_id`),
  KEY `idx_user_jobs_start_date` (`start_date`),
  CONSTRAINT `user_jobs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_gallery` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `gallery_url` varchar(500) NOT NULL,
  `gallery_name` varchar(255) NOT NULL,
  `is_public` tinyint(1) DEFAULT 0,
  `discover_activity_at` timestamp NULL DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`settings`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_gallery_url` (`gallery_url`),
  UNIQUE KEY `idx_gallery_user_id` (`user_id`),
  KEY `idx_gallery_public` (`is_public`,`discover_activity_at`),
  CONSTRAINT `user_gallery_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_fcm_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `fcm_token` varchar(255) NOT NULL,
  `app` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_token` (`fcm_token`),
  KEY `idx_user_fcm_tokens_user_app` (`user_id`,`app`),
  CONSTRAINT `user_fcm_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=657 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `device_token` varchar(64) NOT NULL,
  `system_name` varchar(255) NOT NULL,
  `user_name` varchar(255) DEFAULT NULL,
  `platform` varchar(16) NOT NULL DEFAULT 'web',
  `is_emulator` tinyint(1) NOT NULL DEFAULT 0,
  `device_info` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`device_info`)),
  `first_seen_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_seen_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_device` (`user_id`,`device_token`),
  CONSTRAINT `user_devices_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=212 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_collections` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`settings`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `display_order` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_collections_user` (`user_id`),
  CONSTRAINT `user_collections_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_blog` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `blog_url` varchar(500) NOT NULL,
  `blog_name` varchar(255) NOT NULL,
  `is_public` tinyint(1) DEFAULT 1,
  `discover_activity_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_blog_url` (`blog_url`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_blog_public` (`is_public`,`discover_activity_at`),
  CONSTRAINT `user_blog_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_user_id` int(11) NOT NULL,
  `blocked_user_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_blocks_unique` (`blocker_user_id`,`blocked_user_id`),
  KEY `blocked_user_id` (`blocked_user_id`),
  CONSTRAINT `user_blocks_ibfk_1` FOREIGN KEY (`blocker_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_blocks_ibfk_2` FOREIGN KEY (`blocked_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_band_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `band_name` varchar(100) NOT NULL,
  `role` varchar(100) DEFAULT NULL,
  `start_year` smallint(6) DEFAULT NULL,
  `end_year` smallint(6) DEFAULT NULL,
  `is_current` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user_band_history_user` (`user_id`),
  KEY `idx_user_band_history_name` (`band_name`),
  CONSTRAINT `user_band_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `system_emails` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email_key` varchar(64) NOT NULL,
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `from_address` varchar(255) NOT NULL,
  `subject` varchar(255) NOT NULL,
  `html_content` text NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_system_emails_key_site` (`email_key`,`site`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `survey_responses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `survey` varchar(50) NOT NULL,
  `answers` longtext NOT NULL CHECK (json_valid(`answers`)),
  `ip_hash` char(64) NOT NULL,
  `browser_hash` char(64) NOT NULL,
  `is_valid` tinyint(1) NOT NULL DEFAULT 1,
  `superseded_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_survey_match` (`survey`,`ip_hash`,`browser_hash`),
  KEY `idx_survey_valid` (`survey`,`is_valid`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `songs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `genre` varchar(100) DEFAULT NULL,
  `status` enum('idea','writing','complete','recorded','released') DEFAULT 'idea',
  `visibility` enum('private','collaborators','public') DEFAULT 'private',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `song_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_songs_user_id` (`user_id`),
  KEY `idx_songs_visibility` (`visibility`,`created_at`),
  CONSTRAINT `songs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `song_collaborators` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `song_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('viewer','editor') DEFAULT 'editor',
  `invited_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_song_collaborator` (`song_id`,`user_id`),
  KEY `invited_by` (`invited_by`),
  KEY `idx_song_collaborators_user_id` (`user_id`),
  CONSTRAINT `song_collaborators_ibfk_1` FOREIGN KEY (`song_id`) REFERENCES `songs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `song_collaborators_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `song_collaborators_ibfk_3` FOREIGN KEY (`invited_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `skills` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `idx_skills_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `permissions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `musician_profiles` (
  `user_id` int(11) NOT NULL,
  `bio` text DEFAULT NULL,
  `musician_only` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `musician_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `lyrics` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `song_id` int(11) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `content` text NOT NULL,
  `section_type` enum('idea','verse','chorus','bridge','pre-chorus','hook','intro','outro','other') DEFAULT 'idea',
  `section_order` int(11) DEFAULT NULL,
  `mood` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `status` enum('draft','in-progress','complete','archived') DEFAULT 'draft',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `lyric_date` date DEFAULT NULL,
  `is_hidden` tinyint(1) DEFAULT 0,
  `hidden_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_lyrics_user_id` (`user_id`),
  KEY `idx_lyrics_song_id` (`song_id`),
  KEY `idx_lyrics_song_order` (`song_id`,`section_order`),
  CONSTRAINT `lyrics_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `lyrics_ibfk_2` FOREIGN KEY (`song_id`) REFERENCES `songs` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `instruments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `haulonaut_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `item_key` varchar(32) NOT NULL,
  `name` varchar(64) NOT NULL,
  `category` varchar(32) NOT NULL,
  `description` text DEFAULT NULL,
  `base_price` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `item_key` (`item_key`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `group_permissions` (
  `group_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL,
  PRIMARY KEY (`group_id`,`permission_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `group_permissions_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `group_permissions_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `greywire_pedals` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `model` varchar(50) NOT NULL,
  `serial` char(16) NOT NULL,
  `build_date` date DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `claimed_by` int(11) DEFAULT NULL,
  `claimed_at` datetime DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_greywire_pedals_serial` (`serial`),
  KEY `idx_greywire_pedals_claimed_by` (`claimed_by`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `greywire_pedals_ibfk_1` FOREIGN KEY (`claimed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `greywire_pedals_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `greywire_pedal_transfers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pedal_id` int(11) NOT NULL,
  `from_user_id` int(11) DEFAULT NULL,
  `to_user_id` int(11) DEFAULT NULL,
  `started_by` enum('owner','recipient') NOT NULL,
  `status` enum('pending','completed','declined','cancelled') NOT NULL DEFAULT 'pending',
  `resolved_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gpt_pedal_status` (`pedal_id`,`status`),
  KEY `idx_gpt_from_status` (`from_user_id`,`status`),
  KEY `idx_gpt_to_status` (`to_user_id`,`status`),
  KEY `resolved_by` (`resolved_by`),
  CONSTRAINT `greywire_pedal_transfers_ibfk_1` FOREIGN KEY (`pedal_id`) REFERENCES `greywire_pedals` (`id`) ON DELETE CASCADE,
  CONSTRAINT `greywire_pedal_transfers_ibfk_2` FOREIGN KEY (`from_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `greywire_pedal_transfers_ibfk_3` FOREIGN KEY (`to_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `greywire_pedal_transfers_ibfk_4` FOREIGN KEY (`resolved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `greywire_pedal_events` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pedal_id` int(11) NOT NULL,
  `event` enum('added','claimed','transferred','released') NOT NULL,
  `from_user_id` int(11) DEFAULT NULL,
  `to_user_id` int(11) DEFAULT NULL,
  `by_user_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_greywire_pedal_events_pedal` (`pedal_id`),
  KEY `from_user_id` (`from_user_id`),
  KEY `to_user_id` (`to_user_id`),
  KEY `by_user_id` (`by_user_id`),
  CONSTRAINT `greywire_pedal_events_ibfk_1` FOREIGN KEY (`pedal_id`) REFERENCES `greywire_pedals` (`id`) ON DELETE CASCADE,
  CONSTRAINT `greywire_pedal_events_ibfk_2` FOREIGN KEY (`from_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `greywire_pedal_events_ibfk_3` FOREIGN KEY (`to_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `greywire_pedal_events_ibfk_4` FOREIGN KEY (`by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `greywire_catalog` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `slug` varchar(40) NOT NULL,
  `name` varchar(50) NOT NULL,
  `type` varchar(80) NOT NULL,
  `blurb` varchar(500) NOT NULL DEFAULT '',
  `status` varchar(30) NOT NULL DEFAULT '',
  `tier` enum('main','upcoming') NOT NULL DEFAULT 'upcoming',
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `visible` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_greywire_catalog_slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `games` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_key` varchar(64) NOT NULL,
  `name` varchar(128) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `game_key` (`game_key`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `game_instances` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_id` int(11) NOT NULL,
  `name` varchar(128) NOT NULL,
  `status` enum('setup','active','ended') NOT NULL DEFAULT 'setup',
  `started_at` timestamp NULL DEFAULT NULL,
  `ended_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_game_instances_game` (`game_id`),
  CONSTRAINT `game_instances_ibfk_1` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `game_admins` (
  `game_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `added_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`game_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `game_admins_ibfk_1` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE,
  CONSTRAINT `game_admins_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `gallery_artworks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `image_path` varchar(500) NOT NULL,
  `is_published` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `is_hidden` tinyint(1) DEFAULT 0,
  `hidden_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gallery_artworks_user_id` (`user_id`),
  KEY `idx_gallery_artworks_published` (`user_id`,`is_published`,`created_at`),
  CONSTRAINT `gallery_artworks_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `friends` (
  `user_id` int(11) NOT NULL,
  `friend_id` int(11) NOT NULL,
  `status` enum('pending','accepted','blocked') DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `seen_by_recipient` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`,`friend_id`),
  KEY `idx_friends_friend_id` (`friend_id`),
  KEY `idx_friends_status` (`status`),
  CONSTRAINT `friends_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `friends_ibfk_2` FOREIGN KEY (`friend_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `features` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `feature_key` varchar(64) NOT NULL,
  `name` varchar(128) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `feature_key` (`feature_key`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `feature_users` (
  `feature_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `added_method` enum('manual','random') DEFAULT 'manual',
  `added_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`feature_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `feature_users_ibfk_1` FOREIGN KEY (`feature_id`) REFERENCES `features` (`id`) ON DELETE CASCADE,
  CONSTRAINT `feature_users_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `event_types` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` varchar(64) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `type` (`type`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `creation_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reference_table` varchar(64) NOT NULL,
  `reference_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `device_type` varchar(32) DEFAULT NULL,
  `browser_name` varchar(64) DEFAULT NULL,
  `browser_version` varchar(32) DEFAULT NULL,
  `os_name` varchar(64) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_cl_reference` (`reference_table`,`reference_id`),
  KEY `idx_cl_user` (`user_id`),
  KEY `idx_cl_created_at` (`created_at`),
  CONSTRAINT `creation_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=401 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `content_flags` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `content_type` varchar(50) NOT NULL,
  `content_id` int(11) DEFAULT NULL,
  `content_author_id` int(11) DEFAULT NULL,
  `flagged_by_user_id` int(11) DEFAULT NULL,
  `reason` text DEFAULT NULL,
  `status` enum('pending','approved','restored') DEFAULT 'pending',
  `reviewed_by_user_id` int(11) DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `reviewed_by_user_id` (`reviewed_by_user_id`),
  KEY `idx_flags_content` (`content_type`,`content_id`),
  KEY `idx_flags_status` (`status`),
  KEY `idx_flags_author` (`content_author_id`),
  KEY `idx_flags_flagged_by` (`flagged_by_user_id`),
  KEY `idx_flags_created_at` (`created_at`),
  CONSTRAINT `content_flags_ibfk_1` FOREIGN KEY (`flagged_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `content_flags_ibfk_2` FOREIGN KEY (`content_author_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `content_flags_ibfk_3` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `content_filter_keywords` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `keyword` varchar(255) NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_keywords_keyword` (`keyword`)
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `companies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `collection_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `collection_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `price_cents` int(11) DEFAULT NULL,
  `is_available` tinyint(1) NOT NULL DEFAULT 0,
  `shipping_cost_cents` int(11) DEFAULT NULL,
  `weight_oz` decimal(8,2) DEFAULT NULL,
  `length_in` decimal(8,2) DEFAULT NULL,
  `width_in` decimal(8,2) DEFAULT NULL,
  `height_in` decimal(8,2) DEFAULT NULL,
  `image_path` varchar(500) DEFAULT NULL,
  `display_order` int(11) NOT NULL DEFAULT 0,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`settings`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `in_gallery` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_user_id` (`user_id`),
  CONSTRAINT `collection_items_ibfk_1` FOREIGN KEY (`collection_id`) REFERENCES `user_collections` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=136 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `chat_rooms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `owner_id` int(11) DEFAULT NULL,
  `discoverable` tinyint(1) NOT NULL DEFAULT 0,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `type` enum('room','dm') NOT NULL DEFAULT 'room',
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_chat_rooms_site_name` (`site`,`name`),
  KEY `idx_chat_rooms_owner_id` (`owner_id`),
  KEY `idx_chat_rooms_type` (`type`),
  CONSTRAINT `chat_rooms_ibfk_1` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `chat_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `room_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `message` varchar(1000) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `image_path` varchar(255) DEFAULT NULL,
  `video_path` varchar(255) DEFAULT NULL,
  `is_hidden` tinyint(1) DEFAULT 0,
  `hidden_at` timestamp NULL DEFAULT NULL,
  `is_scheduled` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_chat_messages_room_id` (`room_id`),
  KEY `idx_chat_messages_created_at` (`created_at`),
  CONSTRAINT `chat_messages_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `chat_rooms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chat_messages_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=747 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `breakroom_updates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `commit_hash` varchar(40) DEFAULT NULL,
  `summary` text NOT NULL,
  `platform` enum('all','ios','android') NOT NULL DEFAULT 'all',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `breakroom_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `block_type` varchar(32) NOT NULL,
  `content_id` int(11) DEFAULT NULL,
  `x` int(11) NOT NULL DEFAULT 0,
  `y` int(11) NOT NULL DEFAULT 0,
  `w` int(11) NOT NULL DEFAULT 1,
  `h` int(11) NOT NULL DEFAULT 1,
  `title` varchar(64) DEFAULT NULL,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`settings`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_breakroom_blocks_user` (`user_id`),
  CONSTRAINT `breakroom_blocks_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=438 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `breakroom_block_positions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `block_id` int(11) NOT NULL,
  `col_count` tinyint(4) NOT NULL,
  `x` int(11) NOT NULL DEFAULT 0,
  `y` int(11) NOT NULL DEFAULT 0,
  `w` int(11) NOT NULL,
  `h` int(11) NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_block_col` (`block_id`,`col_count`),
  CONSTRAINT `breakroom_block_positions_ibfk_1` FOREIGN KEY (`block_id`) REFERENCES `breakroom_blocks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=866 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `blog_posts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` mediumtext NOT NULL,
  `is_published` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `is_hidden` tinyint(1) DEFAULT 0,
  `hidden_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_blog_posts_user_id` (`user_id`),
  KEY `idx_blog_posts_created_at` (`created_at`),
  CONSTRAINT `blog_posts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `bands` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  PRIMARY KEY (`id`),
  KEY `fk_bands_created_by` (`created_by`),
  KEY `idx_bands_site` (`site`),
  CONSTRAINT `fk_bands_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `band_setlists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `band_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `songs` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`songs`)),
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_band_setlists_created_by` (`created_by`),
  KEY `idx_band_setlists_band` (`band_id`),
  CONSTRAINT `fk_band_setlists_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_band_setlists_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `band_pages` (
  `band_id` int(11) NOT NULL,
  `band_url` varchar(100) DEFAULT NULL,
  `story` text DEFAULT NULL,
  `background_photo_key` varchar(500) DEFAULT NULL,
  `is_published` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `favicon_key` varchar(500) DEFAULT NULL,
  `background_color` varchar(7) DEFAULT NULL,
  PRIMARY KEY (`band_id`),
  UNIQUE KEY `band_url` (`band_url`),
  CONSTRAINT `fk_bp_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `band_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `band_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('owner','member') NOT NULL DEFAULT 'member',
  `status` enum('active','invited','declined') NOT NULL DEFAULT 'invited',
  `invited_by` int(11) DEFAULT NULL,
  `joined_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_band_member` (`band_id`,`user_id`),
  KEY `fk_band_members_user` (`user_id`),
  KEY `fk_band_members_invited_by` (`invited_by`),
  CONSTRAINT `fk_band_members_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_band_members_invited_by` FOREIGN KEY (`invited_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_band_members_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `band_member_instruments` (
  `band_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `instrument_id` int(11) NOT NULL,
  PRIMARY KEY (`band_id`,`user_id`,`instrument_id`),
  KEY `fk_bmi_user` (`user_id`),
  KEY `fk_bmi_instrument` (`instrument_id`),
  CONSTRAINT `fk_bmi_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bmi_instrument` FOREIGN KEY (`instrument_id`) REFERENCES `instruments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bmi_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `band_email_invites` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `band_id` int(11) NOT NULL,
  `invited_by` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `token` varchar(36) NOT NULL,
  `status` enum('pending','accepted','expired') NOT NULL DEFAULT 'pending',
  `expires_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `token` (`token`),
  KEY `fk_bei_band` (`band_id`),
  KEY `fk_bei_user` (`invited_by`),
  CONSTRAINT `fk_bei_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bei_user` FOREIGN KEY (`invited_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `audio_defaults` (
  `user_id` int(11) NOT NULL,
  `echo_cancellation` tinyint(1) NOT NULL DEFAULT 0,
  `noise_suppression` tinyint(1) NOT NULL DEFAULT 0,
  `auto_gain_control` tinyint(1) NOT NULL DEFAULT 0,
  `playback_volume` decimal(3,2) NOT NULL DEFAULT 0.75,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `wav_playback_boost` float NOT NULL DEFAULT 3.33,
  `recording_normalization` float NOT NULL DEFAULT 0.9,
  `bitrate` int(11) NOT NULL DEFAULT 256000,
  `mashup_backing_volume` float NOT NULL DEFAULT 1,
  `mashup_new_volume` float NOT NULL DEFAULT 1,
  `soft_limiter` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `audio_defaults_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `analytics_visits` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `visitor_id` varchar(64) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `platform` enum('web','android','ios') NOT NULL DEFAULT 'web',
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_visits_created` (`created_at`),
  KEY `idx_visits_platform` (`platform`),
  KEY `idx_visits_site` (`site`),
  CONSTRAINT `analytics_visits_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=52183 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `analytics_marketing_pageviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `page` varchar(64) NOT NULL,
  `visitor_id` varchar(64) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_marketing_pageviews_created` (`created_at`),
  KEY `idx_marketing_pageviews_page` (`page`),
  KEY `idx_marketing_pageviews_visitor` (`visitor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=92 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `analytics_logins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `platform` enum('web','android','ios') NOT NULL DEFAULT 'web',
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_logins_created` (`created_at`),
  KEY `idx_logins_site` (`site`),
  CONSTRAINT `analytics_logins_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=248 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `analytics_feature_usage` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `feature` varchar(64) NOT NULL,
  `visitor_id` varchar(64) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `platform` enum('web','android','ios') NOT NULL DEFAULT 'web',
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_feature_usage_created` (`created_at`),
  KEY `idx_feature_usage_feature` (`feature`),
  KEY `idx_feature_usage_platform` (`platform`),
  KEY `idx_feature_usage_site` (`site`),
  CONSTRAINT `analytics_feature_usage_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=423 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `account_deletion_requests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `username` varchar(255) NOT NULL,
  `requested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` enum('pending','processed','cancelled') DEFAULT 'pending',
  PRIMARY KEY (`id`),
  KEY `idx_deletion_requests_user_id` (`user_id`),
  KEY `idx_deletion_requests_status` (`status`),
  CONSTRAINT `account_deletion_requests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `users_rooms` (
  `user_id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `role` enum('member','moderator') DEFAULT 'member',
  `invited_by` int(11) DEFAULT NULL,
  `accepted` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_read_at` timestamp NULL DEFAULT NULL,
  `notifications_muted` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`,`room_id`),
  KEY `invited_by` (`invited_by`),
  KEY `idx_users_rooms_room_id` (`room_id`),
  CONSTRAINT `users_rooms_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `users_rooms_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `chat_rooms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `users_rooms_ibfk_3` FOREIGN KEY (`invited_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_skills` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `skill_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_skill` (`user_id`,`skill_id`),
  KEY `skill_id` (`skill_id`),
  KEY `idx_user_skills_user_id` (`user_id`),
  CONSTRAINT `user_skills_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_skills_ibfk_2` FOREIGN KEY (`skill_id`) REFERENCES `skills` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_post_last_read` (
  `user_id` int(11) NOT NULL,
  `post_id` int(11) NOT NULL,
  `last_read_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`,`post_id`),
  KEY `post_id` (`post_id`),
  CONSTRAINT `user_post_last_read_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_post_last_read_ibfk_2` FOREIGN KEY (`post_id`) REFERENCES `blog_posts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_permissions` (
  `user_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL,
  PRIMARY KEY (`user_id`,`permission_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `user_permissions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_permissions_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_instruments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `instrument_id` int(11) NOT NULL,
  `skill_level` enum('beginner','intermediate','advanced','professional') DEFAULT NULL,
  `years_playing` smallint(6) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_instruments` (`user_id`,`instrument_id`),
  KEY `idx_user_instruments_instrument` (`instrument_id`),
  CONSTRAINT `user_instruments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_instruments_ibfk_2` FOREIGN KEY (`instrument_id`) REFERENCES `instruments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `user_groups` (
  `user_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL,
  PRIMARY KEY (`user_id`,`group_id`),
  KEY `group_id` (`group_id`),
  CONSTRAINT `user_groups_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_groups_ibfk_2` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `shortlists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `band_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `created_by` (`created_by`),
  KEY `idx_shortlists_band_id` (`band_id`),
  CONSTRAINT `shortlists_ibfk_1` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `shortlists_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `s3_key` varchar(500) NOT NULL,
  `master_s3_key` varchar(500) DEFAULT NULL,
  `file_size` bigint(20) DEFAULT NULL,
  `master_file_size` bigint(20) DEFAULT NULL,
  `mime_type` varchar(100) DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `recorded_at` date DEFAULT NULL,
  `session_type` enum('band','individual','mashup') NOT NULL DEFAULT 'band',
  `instrument_id` int(11) DEFAULT NULL,
  `band_id` int(11) DEFAULT NULL,
  `normalized` tinyint(1) NOT NULL DEFAULT 0,
  `duration_ms` int(11) DEFAULT NULL,
  `site` enum('prosaurus','greywire') NOT NULL DEFAULT 'prosaurus',
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `fk_sessions_instrument` (`instrument_id`),
  KEY `fk_sessions_band` (`band_id`),
  KEY `idx_sessions_site_user` (`site`,`user_id`),
  CONSTRAINT `fk_sessions_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_sessions_instrument` FOREIGN KEY (`instrument_id`) REFERENCES `instruments` (`id`) ON DELETE SET NULL,
  CONSTRAINT `sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=84 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `session_ratings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `session_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `rating` tinyint(4) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_session` (`session_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `session_ratings_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `session_ratings_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `scheduled_chat_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `room_id` int(11) NOT NULL,
  `message_text` text NOT NULL,
  `scheduled_at` datetime NOT NULL,
  `warning_minutes` int(11) NOT NULL DEFAULT 10,
  `indicator_text` varchar(255) DEFAULT '- sent via scheduled message',
  `status` enum('pending','warning_sent','confirmed','sent','cancelled') NOT NULL DEFAULT 'pending',
  `is_editing` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `room_id` (`room_id`),
  CONSTRAINT `scheduled_chat_messages_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `scheduled_chat_messages_ibfk_2` FOREIGN KEY (`room_id`) REFERENCES `chat_rooms` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `projects` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `company_id` int(11) NOT NULL,
  `title` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `is_default` tinyint(1) DEFAULT 0,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `is_public` tinyint(1) DEFAULT 0,
  `sprint_duration_days` int(11) NOT NULL DEFAULT 14,
  PRIMARY KEY (`id`),
  KEY `idx_projects_company_id` (`company_id`),
  KEY `idx_projects_company_default` (`company_id`,`is_default`),
  CONSTRAINT `projects_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `project_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `project_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('owner','manager','member','viewer') NOT NULL DEFAULT 'member',
  `status` enum('invited','active','declined') NOT NULL DEFAULT 'invited',
  `invited_by` int(11) DEFAULT NULL,
  `invited_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `joined_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_project_member` (`project_id`,`user_id`),
  KEY `idx_project_members_user` (`user_id`,`status`),
  KEY `invited_by` (`invited_by`),
  CONSTRAINT `project_members_ibfk_1` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE,
  CONSTRAINT `project_members_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `project_members_ibfk_3` FOREIGN KEY (`invited_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `collection_item_id` int(11) NOT NULL,
  `seller_user_id` int(11) NOT NULL,
  `buyer_name` varchar(255) NOT NULL,
  `buyer_email` varchar(255) NOT NULL,
  `ship_to_name` varchar(255) NOT NULL,
  `ship_to_address1` varchar(255) NOT NULL,
  `ship_to_address2` varchar(255) DEFAULT NULL,
  `ship_to_city` varchar(100) NOT NULL,
  `ship_to_state` varchar(100) NOT NULL,
  `ship_to_zip` varchar(20) NOT NULL,
  `ship_to_country` varchar(100) NOT NULL DEFAULT 'US',
  `item_price_cents` int(11) NOT NULL,
  `shipping_cost_cents` int(11) NOT NULL DEFAULT 0,
  `platform_fee_cents` int(11) NOT NULL DEFAULT 0,
  `total_cents` int(11) NOT NULL,
  `payment_processor` enum('stripe','square') NOT NULL DEFAULT 'stripe',
  `payment_intent_id` varchar(255) DEFAULT NULL,
  `payment_connected_account_id` varchar(255) DEFAULT NULL,
  `status` enum('pending_payment','paid','processing','shipped','delivered','cancelled','refunded') NOT NULL DEFAULT 'pending_payment',
  `tracking_number` varchar(255) DEFAULT NULL,
  `tracking_carrier` varchar(100) DEFAULT NULL,
  `shipped_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_order_item` (`collection_item_id`),
  KEY `fk_order_seller` (`seller_user_id`),
  CONSTRAINT `fk_order_item` FOREIGN KEY (`collection_item_id`) REFERENCES `collection_items` (`id`),
  CONSTRAINT `fk_order_seller` FOREIGN KEY (`seller_user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `open_positions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `company_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `department` varchar(100) DEFAULT NULL,
  `location_type` enum('remote','onsite','hybrid') DEFAULT 'onsite',
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `employment_type` enum('full-time','part-time','contract','internship','temporary','prospecting') DEFAULT 'full-time',
  `pay_rate_min` decimal(12,2) DEFAULT NULL,
  `pay_rate_max` decimal(12,2) DEFAULT NULL,
  `pay_type` enum('hourly','salary','commission','negotiable') DEFAULT 'salary',
  `requirements` text DEFAULT NULL,
  `benefits` text DEFAULT NULL,
  `status` enum('open','closed','filled') DEFAULT 'open',
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `company_id` (`company_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `open_positions_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `open_positions_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `notification_types` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` varchar(1000) DEFAULT NULL,
  `display_type` enum('header','popup') DEFAULT 'header',
  `event_id` int(11) DEFAULT NULL,
  `repeat_rule` varchar(32) DEFAULT 'forever',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_notification_types_event` (`event_id`),
  KEY `idx_notification_types_active` (`is_active`),
  CONSTRAINT `notification_types_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `event_types` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `notification_type_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notification_type_id` int(11) NOT NULL,
  `target_type` enum('trigger_user','trigger_user_friends') NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_target` (`notification_type_id`,`target_type`),
  CONSTRAINT `notification_type_users_ibfk_1` FOREIGN KEY (`notification_type_id`) REFERENCES `notification_types` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `notification_type_groups` (
  `notification_type_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL,
  PRIMARY KEY (`notification_type_id`,`group_id`),
  KEY `group_id` (`group_id`),
  CONSTRAINT `notification_type_groups_ibfk_1` FOREIGN KEY (`notification_type_id`) REFERENCES `notification_types` (`id`) ON DELETE CASCADE,
  CONSTRAINT `notification_type_groups_ibfk_2` FOREIGN KEY (`group_id`) REFERENCES `groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `mashup_sources` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `mashup_session_id` int(11) NOT NULL,
  `source_session_id` int(11) NOT NULL,
  `volume` decimal(4,3) NOT NULL DEFAULT 1.000,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `mashup_session_id` (`mashup_session_id`),
  KEY `source_session_id` (`source_session_id`),
  CONSTRAINT `mashup_sources_ibfk_1` FOREIGN KEY (`mashup_session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `mashup_sources_ibfk_2` FOREIGN KEY (`source_session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `haulonaut_sectors` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_instance_id` int(11) NOT NULL,
  `sector_number` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_haulonaut_sector` (`game_instance_id`,`sector_number`),
  CONSTRAINT `haulonaut_sectors_ibfk_1` FOREIGN KEY (`game_instance_id`) REFERENCES `game_instances` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2001 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_sector_links` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_instance_id` int(11) NOT NULL,
  `from_sector_id` int(11) NOT NULL,
  `to_sector_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_haulonaut_link` (`from_sector_id`,`to_sector_id`),
  KEY `to_sector_id` (`to_sector_id`),
  KEY `idx_haulonaut_links_instance` (`game_instance_id`),
  CONSTRAINT `haulonaut_sector_links_ibfk_1` FOREIGN KEY (`game_instance_id`) REFERENCES `game_instances` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_sector_links_ibfk_2` FOREIGN KEY (`from_sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_sector_links_ibfk_3` FOREIGN KEY (`to_sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7001 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_sector_features` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `sector_id` int(11) NOT NULL,
  `feature_type` varchar(32) NOT NULL,
  `name` varchar(128) NOT NULL,
  `description` text DEFAULT NULL,
  `sells_probe` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_sector_features_sector` (`sector_id`),
  KEY `idx_sector_features_type` (`feature_type`),
  CONSTRAINT `haulonaut_sector_features_ibfk_1` FOREIGN KEY (`sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=159 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `game_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_instance_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `visitor_id` varchar(64) DEFAULT NULL,
  `is_npc` tinyint(1) NOT NULL DEFAULT 0,
  `display_name` varchar(64) NOT NULL,
  `status` enum('active','dead','abandoned') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_played_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `died_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_game_users_instance_user` (`game_instance_id`,`user_id`),
  KEY `idx_game_users_instance_visitor` (`game_instance_id`,`visitor_id`),
  CONSTRAINT `game_users_ibfk_1` FOREIGN KEY (`game_instance_id`) REFERENCES `game_instances` (`id`) ON DELETE CASCADE,
  CONSTRAINT `game_users_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `game_settings` (
  `game_user_id` int(11) NOT NULL,
  `setting_key` varchar(64) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`game_user_id`,`setting_key`),
  CONSTRAINT `game_settings_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `events` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type_id` int(11) NOT NULL,
  `time` timestamp NOT NULL DEFAULT current_timestamp(),
  `user_id` int(11) DEFAULT NULL,
  `data_json` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_events_type` (`type_id`),
  KEY `idx_events_user` (`user_id`),
  KEY `idx_events_time` (`time`),
  CONSTRAINT `events_ibfk_1` FOREIGN KEY (`type_id`) REFERENCES `event_types` (`id`) ON DELETE CASCADE,
  CONSTRAINT `events_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=191 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `employees` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `company_id` int(11) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `department` varchar(255) DEFAULT NULL,
  `hire_date` date DEFAULT NULL,
  `is_owner` tinyint(1) DEFAULT 0,
  `is_admin` tinyint(1) DEFAULT 0,
  `status` enum('active','inactive','pending') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_company` (`user_id`,`company_id`),
  KEY `company_id` (`company_id`),
  CONSTRAINT `employees_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `employees_ibfk_2` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `custom_domains` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `content_type` enum('storefront','band_page') NOT NULL DEFAULT 'storefront',
  `band_id` int(11) DEFAULT NULL,
  `domain` varchar(255) NOT NULL,
  `status` enum('pending_dns','provisioning','active','failed','removing') NOT NULL DEFAULT 'pending_dns',
  `verification_attempts` int(11) NOT NULL DEFAULT 0,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `error_message` varchar(500) DEFAULT NULL,
  `activated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `dns_confirmed_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_custom_domains_domain` (`domain`),
  KEY `user_id` (`user_id`),
  KEY `idx_custom_domains_status` (`status`),
  KEY `fk_custom_domains_band` (`band_id`),
  CONSTRAINT `custom_domains_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_custom_domains_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `band_page_songs` (
  `band_id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `display_order` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`band_id`,`session_id`),
  KEY `fk_bps_session` (`session_id`),
  CONSTRAINT `fk_bps_band` FOREIGN KEY (`band_id`) REFERENCES `bands` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bps_session` FOREIGN KEY (`session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `shortlist_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shortlist_id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `added_by` int(11) NOT NULL,
  `added_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_shortlist_session` (`shortlist_id`,`session_id`),
  KEY `added_by` (`added_by`),
  KEY `idx_shortlist_sessions_session_id` (`session_id`),
  CONSTRAINT `shortlist_sessions_ibfk_1` FOREIGN KEY (`shortlist_id`) REFERENCES `shortlists` (`id`) ON DELETE CASCADE,
  CONSTRAINT `shortlist_sessions_ibfk_2` FOREIGN KEY (`session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `shortlist_sessions_ibfk_3` FOREIGN KEY (`added_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notif_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `status` enum('unviewed','viewed','dismissed') DEFAULT 'unviewed',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user_status` (`user_id`,`status`),
  KEY `idx_notifications_notif` (`notif_id`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`notif_id`) REFERENCES `notification_types` (`id`) ON DELETE CASCADE,
  CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=58 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_visited_sectors` (
  `game_user_id` int(11) NOT NULL,
  `sector_id` int(11) NOT NULL,
  `first_visited_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_visited_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`game_user_id`,`sector_id`),
  KEY `idx_visited_sectors_sector` (`sector_id`),
  CONSTRAINT `haulonaut_visited_sectors_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_visited_sectors_ibfk_2` FOREIGN KEY (`sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_trade_offers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `from_game_user_id` int(11) NOT NULL,
  `to_game_user_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `credits` int(11) NOT NULL,
  `status` enum('pending','accepted','declined') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `item_id` (`item_id`),
  KEY `idx_trade_offers_to` (`to_game_user_id`,`status`),
  KEY `idx_trade_offers_from` (`from_game_user_id`,`status`),
  CONSTRAINT `haulonaut_trade_offers_ibfk_1` FOREIGN KEY (`from_game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_trade_offers_ibfk_2` FOREIGN KEY (`to_game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_trade_offers_ibfk_3` FOREIGN KEY (`item_id`) REFERENCES `haulonaut_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_tracking_buoys` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_game_user_id` int(11) NOT NULL,
  `sector_id` int(11) NOT NULL,
  `status` enum('dropped','attached') NOT NULL DEFAULT 'dropped',
  `attached_game_user_id` int(11) DEFAULT NULL,
  `dropped_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `attached_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `attached_game_user_id` (`attached_game_user_id`),
  KEY `idx_buoy_sector_status` (`sector_id`,`status`),
  KEY `idx_buoy_owner` (`owner_game_user_id`),
  CONSTRAINT `haulonaut_tracking_buoys_ibfk_1` FOREIGN KEY (`owner_game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_tracking_buoys_ibfk_2` FOREIGN KEY (`sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_tracking_buoys_ibfk_3` FOREIGN KEY (`attached_game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_surface_maps` (
  `game_user_id` int(11) NOT NULL,
  `feature_id` int(11) NOT NULL,
  `grid_width` int(11) NOT NULL DEFAULT 12,
  `grid_height` int(11) NOT NULL DEFAULT 8,
  `ship_x` int(11) NOT NULL,
  `ship_y` int(11) NOT NULL,
  `buggy_x` int(11) NOT NULL,
  `buggy_y` int(11) NOT NULL,
  `revealed_cells` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`revealed_cells`)),
  `visited_cells` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`visited_cells`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`game_user_id`,`feature_id`),
  KEY `feature_id` (`feature_id`),
  CONSTRAINT `haulonaut_surface_maps_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_surface_maps_ibfk_2` FOREIGN KEY (`feature_id`) REFERENCES `haulonaut_sector_features` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_probe_missions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `game_user_id` int(11) NOT NULL,
  `mission_type` enum('explore','search','traders') NOT NULL,
  `search_item_id` int(11) DEFAULT NULL,
  `origin_sector_id` int(11) NOT NULL,
  `status` enum('active','completed','failed') NOT NULL DEFAULT 'active',
  `ticks_elapsed` int(11) NOT NULL DEFAULT 0,
  `ticks_to_complete` int(11) NOT NULL,
  `result_sector_id` int(11) DEFAULT NULL,
  `result_summary` text DEFAULT NULL,
  `deployed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `completed_at` timestamp NULL DEFAULT NULL,
  `acknowledged_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `game_user_id` (`game_user_id`),
  KEY `search_item_id` (`search_item_id`),
  KEY `origin_sector_id` (`origin_sector_id`),
  KEY `result_sector_id` (`result_sector_id`),
  CONSTRAINT `haulonaut_probe_missions_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_probe_missions_ibfk_2` FOREIGN KEY (`search_item_id`) REFERENCES `haulonaut_items` (`id`) ON DELETE SET NULL,
  CONSTRAINT `haulonaut_probe_missions_ibfk_3` FOREIGN KEY (`origin_sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_probe_missions_ibfk_4` FOREIGN KEY (`result_sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_pilots` (
  `game_user_id` int(11) NOT NULL,
  `current_sector_id` int(11) NOT NULL,
  `docked_feature_id` int(11) DEFAULT NULL,
  `on_surface` tinyint(1) NOT NULL DEFAULT 0,
  `credits` int(11) NOT NULL DEFAULT 1000,
  `rations` int(11) NOT NULL DEFAULT 100,
  `fuel` int(11) NOT NULL DEFAULT 100,
  `health` int(11) NOT NULL DEFAULT 100,
  `is_magnet` tinyint(1) NOT NULL DEFAULT 0,
  `magnet_target_game_user_id` int(11) DEFAULT NULL,
  `magnet_turns_remaining` int(11) DEFAULT NULL,
  `magnet_homing` tinyint(1) NOT NULL DEFAULT 0,
  `cycles` int(11) NOT NULL DEFAULT 120,
  `cycles_updated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`game_user_id`),
  KEY `idx_haulonaut_pilots_sector` (`current_sector_id`),
  KEY `idx_haulonaut_pilots_docked_feature` (`docked_feature_id`),
  KEY `fk_haulonaut_pilots_magnet_target` (`magnet_target_game_user_id`),
  CONSTRAINT `fk_haulonaut_pilots_magnet_target` FOREIGN KEY (`magnet_target_game_user_id`) REFERENCES `game_users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_haulonaut_pilots_surface_feature` FOREIGN KEY (`docked_feature_id`) REFERENCES `haulonaut_sector_features` (`id`) ON DELETE SET NULL,
  CONSTRAINT `haulonaut_pilots_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_pilots_ibfk_2` FOREIGN KEY (`current_sector_id`) REFERENCES `haulonaut_sectors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `haulonaut_pilot_inventory` (
  `game_user_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`game_user_id`,`item_id`),
  KEY `item_id` (`item_id`),
  CONSTRAINT `haulonaut_pilot_inventory_ibfk_1` FOREIGN KEY (`game_user_id`) REFERENCES `game_users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `haulonaut_pilot_inventory_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `haulonaut_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `blog_comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blog_post_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `content` text NOT NULL,
  `is_deleted` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `is_hidden` tinyint(1) DEFAULT 0,
  `hidden_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_blog_comments_post_id` (`blog_post_id`),
  KEY `idx_blog_comments_user_id` (`user_id`),
  KEY `idx_blog_comments_parent_id` (`parent_id`),
  KEY `idx_blog_comments_created_at` (`created_at`),
  CONSTRAINT `blog_comments_ibfk_1` FOREIGN KEY (`blog_post_id`) REFERENCES `blog_posts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `blog_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `blog_comments_ibfk_3` FOREIGN KEY (`parent_id`) REFERENCES `blog_comments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `session_comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `session_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `content` text NOT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `parent_id` (`parent_id`),
  KEY `idx_session_comments_session_id` (`session_id`),
  CONSTRAINT `session_comments_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `session_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `session_comments_ibfk_3` FOREIGN KEY (`parent_id`) REFERENCES `session_comments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket_attachments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ticket_id` int(11) NOT NULL,
  `uploaded_by` int(11) DEFAULT NULL,
  `s3_key` varchar(512) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `content_type` varchar(127) NOT NULL,
  `size_bytes` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_ticket_attachments_ticket` (`ticket_id`,`created_at`),
  KEY `uploaded_by` (`uploaded_by`),
  CONSTRAINT `ticket_attachments_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_attachments_ibfk_2` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket_comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ticket_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text NOT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_ticket_comments_ticket_id` (`ticket_id`),
  CONSTRAINT `ticket_comments_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

CREATE TABLE `ticket_contributors` (
  `ticket_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` varchar(100) NOT NULL DEFAULT '',
  `added_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`ticket_id`,`user_id`),
  KEY `idx_ticket_contributors_user` (`user_id`),
  KEY `added_by` (`added_by`),
  CONSTRAINT `ticket_contributors_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_contributors_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_contributors_ibfk_3` FOREIGN KEY (`added_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket_dependencies` (
  `ticket_id` int(11) NOT NULL,
  `depends_on_ticket_id` int(11) NOT NULL,
  `created_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`ticket_id`,`depends_on_ticket_id`),
  KEY `idx_ticket_dependencies_depends_on` (`depends_on_ticket_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `ticket_dependencies_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_dependencies_ibfk_2` FOREIGN KEY (`depends_on_ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_dependencies_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `chk_ticket_dependencies_not_self` CHECK (`ticket_id` <> `depends_on_ticket_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket_projects` (
  `ticket_id` int(11) NOT NULL,
  `project_id` int(11) NOT NULL,
  `backlog_rank` int(11) DEFAULT NULL,
  PRIMARY KEY (`ticket_id`,`project_id`),
  KEY `idx_ticket_projects_backlog_rank` (`project_id`,`backlog_rank`),
  CONSTRAINT `ticket_projects_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_projects_ibfk_2` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ticket_status_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ticket_id` int(11) NOT NULL,
  `from_status` varchar(20) DEFAULT NULL,
  `to_status` varchar(20) NOT NULL,
  `changed_by` int(11) DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_ticket_status_history_ticket` (`ticket_id`,`changed_at`),
  KEY `changed_by` (`changed_by`),
  CONSTRAINT `ticket_status_history_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ticket_status_history_ibfk_2` FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `tickets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `company_id` int(11) NOT NULL,
  `parent_ticket_id` int(11) DEFAULT NULL,
  `split_mode` enum('hidden','category') DEFAULT NULL,
  `creator_id` int(11) NOT NULL,
  `assigned_to` int(11) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `status` enum('open','backlog','on-deck','in_progress','resolved','closed') DEFAULT 'backlog',
  `priority` enum('low','medium','high','urgent') DEFAULT 'medium',
  `estimate_amount` decimal(6,2) DEFAULT NULL,
  `estimate_unit` enum('hours','days','weeks','months') DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `resolved_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_id` (`company_id`),
  KEY `creator_id` (`creator_id`),
  KEY `assigned_to` (`assigned_to`),
  KEY `idx_tickets_parent` (`parent_ticket_id`),
  CONSTRAINT `fk_tickets_parent` FOREIGN KEY (`parent_ticket_id`) REFERENCES `tickets` (`id`) ON DELETE SET NULL,
  CONSTRAINT `tickets_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `tickets_ibfk_2` FOREIGN KEY (`creator_id`) REFERENCES `users` (`id`),
  CONSTRAINT `tickets_ibfk_3` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=91 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
