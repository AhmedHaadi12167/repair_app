-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Aug 08, 2025 at 06:08 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `rsms_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `client_list`
--

CREATE TABLE `client_list` (
  `id` int(30) NOT NULL,
  `firstname` text NOT NULL,
  `middlename` text DEFAULT NULL,
  `lastname` text NOT NULL,
  `contact` varchar(100) NOT NULL,
  `email` text NOT NULL,
  `address` text NOT NULL,
  `delete_flag` tinyint(1) NOT NULL DEFAULT 0,
  `date_created` datetime NOT NULL DEFAULT current_timestamp(),
  `date_updated` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `client_list`
--

INSERT INTO `client_list` (`id`, `firstname`, `middlename`, `lastname`, `contact`, `email`, `address`, `delete_flag`, `date_created`, `date_updated`) VALUES
(3, 'Mohamed', 'Awil', 'Abshir', '610481578', 'mohaAbshir@gmail.com', 'Buuhoodle', 0, '2025-05-03 09:36:36', NULL),
(29, 'Geedi', 'Ali', 'Ismail', '610455678', 'geediali2@gmail.com', 'hawl-wadaag, bakaaro', 0, '2025-07-21 12:03:01', '2025-07-21 14:51:51'),
(30, 'Mohamed', 'Ahmed', 'Abdullahi', '613893640', 'baskarcllhi@gmail.com', 'hodan, taleex', 0, '2025-07-21 14:53:50', NULL),
(31, 'Abdullahi', 'Bashiir', 'Warsame', '618379891', 'kaptandies@gmail.com', 'Xamar-jadiid', 0, '2025-07-31 17:50:52', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `materials`
--

CREATE TABLE `materials` (
  `id` int(11) NOT NULL,
  `material` varchar(100) NOT NULL,
  `is_deleted` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `materials`
--

INSERT INTO `materials` (`id`, `material`, `is_deleted`) VALUES
(1, 'cover', 0),
(2, 'Screen', 0),
(3, 'Battery', 0),
(4, 'Charger', 0),
(5, 'Sim Adapter', 0),
(6, 'Charging chip', 0);

-- --------------------------------------------------------

--
-- Table structure for table `material_variants`
--

CREATE TABLE `material_variants` (
  `id` int(11) NOT NULL,
  `material_id` int(11) NOT NULL,
  `variant_name` varchar(100) NOT NULL,
  `variant_type` varchar(50) DEFAULT NULL,
  `spec` varchar(50) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `cost` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `material_variants`
--

INSERT INTO `material_variants` (`id`, `material_id`, `variant_name`, `variant_type`, `spec`, `quantity`, `cost`) VALUES
(1, 1, 'Samsung Cover', NULL, NULL, 95, 3.00),
(2, 1, 'iPhone Cover', NULL, NULL, 75, 6.00),
(3, 2, 'iPhone Screen', '6.75in', NULL, 111, 5.00),
(4, 2, 'Samsung Screen', '5.75in', NULL, 91, 1.50),
(5, 3, 'Samsung Battery', '3000w', NULL, 97, 15.00),
(6, 3, 'iPhone Battery', NULL, NULL, 17, 30.00),
(7, 5, 'Samsung Sim adapter', 'A15 Sim adaper', '', 138, 6.00),
(8, 5, 'Samsung Sim Adapter', 'A24s', '', 48, 5.00),
(9, 2, 'Samsung screen', 'LCD', '5.75inc', 9, 3.00),
(10, 6, 'Samsung chip', 'A15s', '', 8, 1.50),
(11, 6, 'Samsung chip', 'A24s', '', 3, 1.50),
(12, 4, 'Iphone Charger', 'Tab-C', '5000w', 35, 7.00);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `message`, `is_read`, `created_at`) VALUES
(47, 21, 'You paid a total of $120.5 for Repair #46.', 1, '2025-07-06 06:40:16'),
(48, NULL, '📥 Payment of $120.5 received from user #21 for Repair #46.', 1, '2025-07-06 06:40:16'),
(49, 21, '✅ Your Repair #46 has been completed. Please check and collect your device.', 1, '2025-07-06 06:56:59'),
(50, 21, 'You paid a total of $120.5 for Repair #45.', 1, '2025-07-06 09:46:31'),
(51, NULL, '📥 Payment of $120.5 received from user #21 for Repair #45.', 1, '2025-07-06 09:46:32'),
(52, NULL, 'New repair request from user #21}', 1, '2025-07-06 11:23:52'),
(53, NULL, 'New repair request created by user ID 21.', 1, '2025-07-06 11:58:48'),
(54, NULL, 'New repair request created by user ID 21.', 1, '2025-07-06 12:18:57'),
(55, NULL, 'New repair request created by user ID 21.', 1, '2025-07-06 12:22:04'),
(56, NULL, 'New repair request created by user ID 35.', 1, '2025-07-09 09:09:13'),
(57, 35, '✅ Your Request is approved. See repairs for more details', 1, '2025-07-09 09:55:58'),
(58, 35, '❌ Your repair request was rejected. Please contact support for more info.', 1, '2025-07-12 10:37:49'),
(59, 21, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-12 10:50:44'),
(60, NULL, 'New repair request created by user ID 35.', 1, '2025-07-12 19:05:42'),
(61, 35, '❌ Your repair request was rejected. Please contact support for more info.', 1, '2025-07-12 19:10:46'),
(62, 35, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-12 19:59:15'),
(63, 35, 'You paid a total of $18 for Repair #52.', 1, '2025-07-13 07:38:24'),
(64, NULL, '💰 Payment of $18 received from user #35 for Repair #52.', 1, '2025-07-13 07:38:24'),
(65, 21, '✅ Your Repair #51 has been completed. And ready for payment.', 1, '2025-07-13 08:22:08'),
(66, 21, '✅ Your Repair #51 has been completed. And ready for payment.', 1, '2025-07-13 08:22:36'),
(67, 21, '✅ Your Repair #51 has been completed. And ready for payment.', 1, '2025-07-13 08:57:45'),
(68, 21, '✅ Your Repair #51 has been completed. And ready for payment.', 1, '2025-07-13 08:57:54'),
(69, NULL, 'New repair request created by user ID 36.', 1, '2025-07-13 21:45:01'),
(70, 36, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 0, '2025-07-13 22:06:47'),
(71, NULL, 'New repair request created by user ID 21.', 1, '2025-07-18 17:28:46'),
(72, 21, '❌ Your repair request was rejected. Please contact support for more info.', 1, '2025-07-18 17:30:53'),
(73, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 16:52:59'),
(74, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 16:55:17'),
(75, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 16:57:30'),
(76, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 16:59:10'),
(77, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 17:00:41'),
(78, 21, '✅ Your Repair #46 has been completed. And ready for payment.', 1, '2025-07-20 17:05:11'),
(79, 21, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-21 19:53:06'),
(80, 21, 'You paid a total of $115 for Repair #51.', 1, '2025-07-21 19:59:21'),
(81, NULL, '💰 Payment of $115 received from user #21 for Repair #51.', 1, '2025-07-21 19:59:21'),
(82, NULL, 'New repair request created by user ID 39.', 1, '2025-07-21 20:03:49'),
(83, 39, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-21 20:10:18'),
(84, 39, 'You paid a total of $115 for Repair #63.', 0, '2025-07-21 20:15:18'),
(85, NULL, '💰 Payment of $115 received from user #39 for Repair #63.', 1, '2025-07-21 20:15:18'),
(86, 39, '✅ Your Repair #63 has been completed. And ready for payment.', 0, '2025-07-21 20:16:42'),
(87, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-22 08:12:43'),
(88, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 06:09:35'),
(89, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 06:37:24'),
(90, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 06:40:47'),
(91, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 08:37:59'),
(92, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 08:38:51'),
(93, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 19:29:14'),
(94, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 20:24:12'),
(95, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 20:55:16'),
(96, 21, '✅ Your Repair #44 has been completed. And ready for payment.', 1, '2025-07-23 20:58:42'),
(97, NULL, 'New repair request created by user ID 35.', 1, '2025-07-24 10:40:05'),
(98, 21, '❌ Your repair request was rejected. Please contact support for more info.', 1, '2025-07-24 19:06:17'),
(99, NULL, 'New repair request created by user ID 21.', 1, '2025-07-24 19:34:02'),
(100, NULL, 'New repair request created by user ID 21.', 1, '2025-07-24 20:34:29'),
(101, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:37:04'),
(102, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:40:50'),
(103, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:41:23'),
(104, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:41:51'),
(105, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:42:26'),
(106, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:43:13'),
(107, NULL, 'New repair request created by user ID 21.', 1, '2025-07-25 10:43:27'),
(108, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 22:09:39'),
(109, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 22:13:08'),
(110, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 22:14:39'),
(111, 35, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-25 22:35:40'),
(112, 35, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 1, '2025-07-25 22:38:13'),
(113, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 22:40:01'),
(114, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 22:59:16'),
(115, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 23:05:27'),
(116, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 23:05:35'),
(117, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 23:07:26'),
(118, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 23:10:05'),
(119, NULL, 'New repair request created by user ID 35.', 1, '2025-07-25 23:11:09'),
(120, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:04:05'),
(121, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:09:22'),
(122, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:11:45'),
(123, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:11:48'),
(124, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:12:01'),
(125, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:12:38'),
(126, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:17:43'),
(127, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:32:19'),
(128, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:41:09'),
(129, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:46:59'),
(130, NULL, 'New repair request created by user ID 35.', 1, '2025-07-26 07:56:39'),
(131, 35, 'You paid a total of $15 for Repair #52.', 0, '2025-07-26 08:00:04'),
(132, NULL, '💰 Payment of $15 received from user #35 for Repair #52.', 1, '2025-07-26 08:00:04'),
(133, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:03'),
(134, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:14'),
(135, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:23'),
(136, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:33'),
(137, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:38'),
(138, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:44'),
(139, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:04:52'),
(140, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:24'),
(141, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:31'),
(142, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:36'),
(143, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:40'),
(144, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:46'),
(145, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:49'),
(146, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:53'),
(147, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:05:58'),
(148, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:06:11'),
(149, 35, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-26 08:06:16'),
(150, 21, '✅ Your request has been approved. Check your repair status under \'Repairs\'.', 0, '2025-07-31 18:01:27'),
(151, 39, '❌ Your repair request was rejected. Please contact support for more info.', 0, '2025-07-31 18:01:55'),
(152, 21, '✅ Your Repair #67 has been completed. And ready for payment.', 0, '2025-07-31 18:08:59');

-- --------------------------------------------------------

--
-- Table structure for table `password_otps`
--

CREATE TABLE `password_otps` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `otp_code` varchar(10) NOT NULL,
  `is_used` tinyint(1) DEFAULT 0,
  `expires_at` datetime NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `repair_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `method` varchar(50) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `repair_id`, `amount`, `method`, `note`, `created_at`) VALUES
(1, 44, 12.00, 'EVC', 'This customer paid the service fee', '2025-07-04 15:50:17'),
(2, 45, 120.50, 'Cash', '', '2025-07-04 17:23:55'),
(3, 46, 120.50, 'Cash', '', '2025-07-04 17:31:27'),
(5, 44, 12.00, 'EVC', 'Paid via mobile app', '2025-07-05 09:20:48'),
(8, 45, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-05 15:02:56'),
(9, 45, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-05 15:05:48'),
(11, 45, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-05 15:35:45'),
(12, 46, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-05 15:37:28'),
(13, 46, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-06 03:27:34'),
(16, 46, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-06 03:40:16'),
(18, 45, 120.50, 'Cash', 'Paid in full for screen replacement', '2025-07-06 06:46:31'),
(19, 52, 18.00, 'EVC', 'Paid via mobile app', '2025-07-13 04:38:22'),
(20, 51, 115.00, 'EVC', 'Paid via mobile app', '2025-07-21 16:59:20'),
(21, 63, 115.00, 'EVC', 'Paid via mobile app', '2025-07-21 17:15:17'),
(22, 52, 15.00, 'EVC', 'Paid via mobile app', '2025-07-26 05:00:04');

-- --------------------------------------------------------

--
-- Table structure for table `repair_list`
--

CREATE TABLE `repair_list` (
  `id` int(30) NOT NULL,
  `code` varchar(50) NOT NULL,
  `client_id` int(30) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `remarks` text DEFAULT NULL,
  `total_amount` float NOT NULL DEFAULT 0,
  `payment_status` tinyint(1) NOT NULL DEFAULT 0 COMMENT '0= Unpaid, 1= paid',
  `status` tinyint(1) NOT NULL DEFAULT 0 COMMENT '0 = pending, 1= Approved, 2 = In-Progress, 3 = Checking, 4 = Done, 5= Cancelled ',
  `date_created` datetime NOT NULL DEFAULT current_timestamp(),
  `date_updated` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `repair_list`
--

INSERT INTO `repair_list` (`id`, `code`, `client_id`, `user_id`, `remarks`, `total_amount`, `payment_status`, `status`, `date_created`, `date_updated`) VALUES
(19, 'RSMS-2025050006', 3, NULL, 'Test for repair', 18, 1, 2, '2025-05-28 05:57:51', '2025-08-01 10:48:22'),
(20, 'RSMS-2025050007', 3, NULL, 'Test for repair', 81, 0, 2, '2025-05-28 05:59:51', '2025-08-01 10:07:13'),
(28, 'RSMS-2025050014', 3, NULL, 'Taleefankeyga shaashada ayaa ka jabtey', 0, 0, 3, '2025-05-28 08:12:12', '2025-06-08 11:15:04'),
(29, 'RSMS-2025050015', 3, NULL, 'Replace battery and screen', 833, 1, 4, '2025-05-28 08:14:35', '2025-05-28 08:14:35'),
(30, 'RSMS-2025050016', 3, NULL, 'Replace battery and screen', 833, 1, 4, '2025-05-28 08:16:04', '2025-05-28 08:16:04'),
(31, 'RSMS-2025050017', 3, NULL, 'Screen crash', 253, 1, 1, '2025-05-28 08:19:51', '2025-06-16 08:20:54'),
(44, 'RSMS-2025070001', NULL, 21, 'Replaced faulty parts and updated software.', 106.5, 1, 4, '2025-07-02 08:17:26', '2025-07-23 20:58:42'),
(45, 'RSMS-2025070002', NULL, 21, 'My screen Crashed', 0, 1, 4, '2025-07-04 16:26:48', '2025-07-05 17:31:09'),
(46, 'RSMS-2025070003', NULL, 21, 'Replaced faulty parts and updated software.', 206, 1, 4, '2025-07-04 17:30:43', '2025-07-20 17:05:11'),
(47, '', NULL, 35, 'My phone screen crashed', 115, 0, 3, '2025-07-09 09:23:49', '2025-07-13 07:56:19'),
(50, 'RSMS-2025070004', NULL, 35, 'My Phone batrery is not working', 23, 1, 3, '2025-07-09 09:55:58', '2025-08-03 08:58:13'),
(51, 'RSMS-2025070005', NULL, 21, 'The screen is changed and it\'s good now.', 115, 1, 4, '2025-07-12 10:50:44', '2025-07-13 08:57:54'),
(52, 'RSMS-2025070006', NULL, 35, 'My phone\'s charger isn\'t working', 18, 1, 3, '2025-07-12 19:59:15', '2025-07-13 21:46:30'),
(53, 'RSMS-2025070007', 3, NULL, 'repairs test', 0, 0, 0, '2025-07-13 19:05:13', '2025-07-13 19:05:13'),
(54, 'RSMS-2025070008', NULL, 36, 'Ar nio telka iga damey mana daarmayo', 0, 0, 0, '2025-07-13 22:06:47', NULL),
(57, 'RSMS-2025070009', 3, NULL, '33', 0, 0, 0, '2025-07-21 11:19:49', '2025-07-21 11:19:49'),
(58, 'RSMS-2025070010', 3, NULL, 'dfgdfg', 0, 0, 0, '2025-07-21 11:20:08', '2025-07-21 11:20:08'),
(61, 'RSMS-2025070011', 3, NULL, 'Charging isn\'t working.', 0, 0, 0, '2025-07-21 11:27:54', '2025-07-21 11:27:54'),
(62, 'RSMS-2025070012', NULL, 21, 'My phone screen crashed', 0, 0, 0, '2025-07-21 19:53:06', NULL),
(63, 'RSMS-2025070013', NULL, 39, 'telephonekeyga ma shidmaayo', 115, 1, 4, '2025-07-21 20:10:18', '2025-07-21 20:16:42'),
(64, 'RSMS-2025070014', NULL, 35, '', 0, 0, 0, '2025-07-25 22:35:40', NULL),
(65, 'RSMS-2025070015', NULL, 35, '', 0, 0, 0, '2025-07-25 22:38:13', NULL),
(67, 'RSMS-2025070016', NULL, 21, 'Replaced faulty parts and updated software.', 130.5, 1, 4, '2025-07-31 18:01:27', '2025-07-31 18:08:59'),
(69, 'RSMS-2025080001', 3, NULL, 'hdhd', 0, 0, 0, '2025-08-01 06:09:30', '2025-08-01 06:09:30');

-- --------------------------------------------------------

--
-- Table structure for table `repair_materials`
--

CREATE TABLE `repair_materials` (
  `id` int(11) NOT NULL,
  `repair_id` int(11) DEFAULT NULL,
  `material_id` int(11) DEFAULT NULL,
  `variant_id` int(11) DEFAULT NULL,
  `used_quantity` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `repair_materials`
--

INSERT INTO `repair_materials` (`id`, `repair_id`, `material_id`, `variant_id`, `used_quantity`) VALUES
(73, 44, 2, 3, 1),
(75, 67, 1, 1, 1),
(76, 67, 2, 1, 1),
(82, 20, 3, 5, 1),
(83, 19, 6, 10, 1),
(84, 50, 6, 11, 1);

-- --------------------------------------------------------

--
-- Table structure for table `repair_requests`
--

CREATE TABLE `repair_requests` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `device_brand` varchar(30) NOT NULL DEFAULT 'Samsung',
  `issue_type` varchar(30) NOT NULL DEFAULT 'Hardware',
  `details` text NOT NULL,
  `status` varchar(20) DEFAULT 'Pending',
  `requested_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `repair_requests`
--

INSERT INTO `repair_requests` (`id`, `user_id`, `device_brand`, `issue_type`, `details`, `status`, `requested_at`, `updated_at`) VALUES
(1, 21, 'Samsung', 'Hardware', 'My phone screen crashed', 'Approved', '2025-07-06 11:51:08', '2025-07-24 10:44:11'),
(2, 21, 'Samsung', 'Hardware', 'My phone screen crashed', 'Approved', '2025-07-06 11:58:48', '2025-07-24 10:44:11'),
(3, 21, 'Samsung', 'Hardware', 'Test it now.', 'Rejected', '2025-07-06 12:18:57', '2025-07-24 19:06:17'),
(4, 21, 'Samsung', 'Hardware', 'Test again for dat updated', 'Pending', '2025-07-06 12:22:04', '2025-07-24 10:44:11'),
(5, 35, 'Samsung', 'Hardware', 'My Phone batrery is not working', 'Rejected', '2025-07-09 09:06:38', '2025-07-24 10:44:11'),
(6, 35, 'Samsung', 'Hardware', 'My phone screen crashed', 'Approved', '2025-07-09 09:09:13', '2025-07-24 10:44:11'),
(7, 35, 'Samsung', 'Hardware', 'My phone\'s charger isn\'t working', 'Pending', '2025-07-12 19:03:56', '2025-07-24 10:44:11'),
(8, 35, 'Samsung', 'Hardware', 'My phone\'s charger isn\'t working', 'Approved', '2025-07-12 19:05:42', '2025-07-24 10:44:11'),
(9, 36, 'Samsung', 'Hardware', 'Ar nio telka iga damey mana daarmayo', 'Approved', '2025-07-13 21:45:01', '2025-07-24 10:44:11'),
(10, 21, 'Samsung', 'Hardware', 'Telephone-keyga  ma shidmaayo', 'Approved', '2025-07-18 17:28:46', '2025-07-31 18:01:27'),
(12, 35, 'Samsung', 'Hardware', 'My phone\'s charger isn\'t working', 'Pending', '2025-07-24 10:40:05', '2025-07-24 10:44:11');

-- --------------------------------------------------------

--
-- Table structure for table `repair_services`
--

CREATE TABLE `repair_services` (
  `repair_id` int(30) NOT NULL,
  `service_id` int(30) NOT NULL,
  `fee` float NOT NULL DEFAULT 0,
  `status` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `repair_services`
--

INSERT INTO `repair_services` (`repair_id`, `service_id`, `fee`, `status`) VALUES
(31, 2, 250, 0),
(47, 3, 100, 0),
(51, 3, 100, 0),
(52, 4, 15, 0),
(46, 2, 12, 0),
(46, 3, 100, 0),
(63, 4, 15, 0),
(63, 3, 100, 0),
(44, 3, 100, 0),
(67, 2, 12, 0),
(67, 3, 100, 0),
(20, 20, 16, 0),
(20, 13, 20, 0),
(19, 7, 15, 0),
(50, 13, 20, 0);

-- --------------------------------------------------------

--
-- Table structure for table `service_list`
--

CREATE TABLE `service_list` (
  `id` int(30) NOT NULL,
  `service` text NOT NULL,
  `description` text NOT NULL,
  `cost` float NOT NULL DEFAULT 0,
  `delete_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '0 = Active, 1 = Delete',
  `date_created` datetime NOT NULL DEFAULT current_timestamp(),
  `date_updated` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `service_list`
--

INSERT INTO `service_list` (`id`, `service`, `description`, `cost`, `delete_flag`, `date_created`, `date_updated`) VALUES
(2, 'Network Troubleshooting', 'Networking problems', 12, 0, '2025-06-27 09:40:21', '2025-07-02 10:06:12'),
(3, 'Fixing Screens and INK', 'Replacing crashed screen', 100, 0, '2025-07-27 09:40:41', '2025-06-17 08:47:48'),
(4, 'Charging & Battery Issues', 'Fixing charging problems', 15, 0, '2025-07-27 09:50:26', '2025-07-02 08:53:58'),
(7, 'Wi-fi Connectivity Problems', 'Wifi refusing connection', 15, 0, '2025-06-18 14:01:24', '2025-07-15 09:30:50'),
(13, 'Data Recovery', 'Data will be rocovered after lost', 20, 0, '2025-07-15 09:33:33', NULL),
(20, 'jajar', 'walaga shakiye', 16, 0, '2025-07-31 17:54:02', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(50) NOT NULL,
  `firstname` varchar(250) NOT NULL,
  `middlename` text DEFAULT NULL,
  `lastname` varchar(250) NOT NULL,
  `email` varchar(30) NOT NULL,
  `username` text NOT NULL,
  `password` text NOT NULL,
  `avatar` text DEFAULT NULL,
  `last_login` datetime DEFAULT NULL,
  `type` enum('Admin','Technician','Customer') NOT NULL,
  `status` int(1) NOT NULL DEFAULT 1 COMMENT '0=not verified, 1 = verified',
  `date_added` datetime NOT NULL DEFAULT current_timestamp(),
  `date_updated` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `firstname`, `middlename`, `lastname`, `email`, `username`, `password`, `avatar`, `last_login`, `type`, `status`, `date_added`, `date_updated`) VALUES
(21, 'Daahir', 'Mohamud', 'Daahir', 'daahir@gmail.com', 'daahir', '$2b$10$O4BPJ7PLqe4AZdSceQ6VDev4mGKn1y.C76PRkexgjiDLzRJo41FSS', NULL, '2025-07-25 22:07:04', 'Customer', 1, '2025-06-28 12:10:34', '2025-07-25 22:07:02'),
(35, 'Abdullahi', 'Abdifatah', 'Khaliif', 'dillahi@gmail.com', 'dillahi@gmail.com', '$2b$10$moj8U/e3M0GTs8i.oJiqh.QHY9eRZJFxOxQ3bazYrluACZmu8mHq6', NULL, '2025-07-26 07:02:42', 'Customer', 1, '2025-07-09 06:47:17', '2025-07-26 07:02:42'),
(36, 'Mohamed', '', '', 'moha@gmail.com', 'moha@gmail.com', '$2b$10$XkHfXrVQD36SDgfPPLnjd.ptQgJtWSErPyTcq3XTt0iqEmYzfQS2.', NULL, '2025-07-13 21:44:24', 'Customer', 1, '2025-07-13 21:44:02', '2025-07-13 21:44:24'),
(37, 'Ahmed Haadi', 'Awil', 'Abshir', 'ahmedhaadi645@gmail.com', 'haadi', '$2b$10$X.woRjHNNsxyf25upqFLROxX3Ta8jmXdZPI.KRDHis47DvIM5K2Z2', NULL, '2025-08-04 08:51:12', 'Admin', 1, '2025-07-20 08:39:04', '2025-08-04 08:51:14'),
(39, 'Farah', 'Hassan', 'Liban', 'xilwa100@gmail.com', 'xilwa100@gmail.com', '$2b$10$7KBOD6L5TkYuWYP.uVXV1u76laBeHH/JiEu171tyotSJeV4y8Ncdy', NULL, '2025-07-21 20:14:57', 'Customer', 1, '2025-07-21 20:02:08', '2025-07-21 20:14:58'),
(45, 'cabdalla', 'bashir', 'warsame', 'kaptandies@gmail.com', 'kaptan', '$2b$10$SRsP7u094OuNqbajErfN5.pUn/qE3Wc0H64LaL/eSGh5uYsiK2tYy', NULL, '2025-08-04 11:40:19', 'Admin', 1, '2025-07-26 19:52:17', '2025-08-04 11:40:21'),
(46, 'mohamed', 'ahmed', 'Cabdulaahi ', 'baskarahmett@gmail.com', 'baskar', '$2b$10$IcFZFY4Zxf9ZMcE.6OJwwehv/O.GWlmcNKo1ZrrJPL5gh8iMy62FG', NULL, NULL, 'Technician', 1, '2025-07-26 20:02:31', NULL),
(47, 'asiya', 'ahmed', 'cawil', 'asiya@gmail.com', 'asiya', '$2b$10$KzKFftVaZcyGAErX8jg5H.uRnEr3zgQQLncMQcnC.6gb42mbT0beq', NULL, NULL, 'Customer', 1, '2025-07-26 20:04:04', NULL),
(48, 'jabriil', 'moha', 'ali', 'japra@gmail.com', 'japra@gmail.com', '$2b$10$EC/3wvb983K9xPMdGVN4UeZtnWFrXDSSpAfd87m3/r5LjutLCZpmy', NULL, NULL, 'Customer', 1, '2025-07-26 20:05:02', NULL),
(49, 'abdikafi ', 'cumar', 'warsame', 'abdikafi@gmai.com', 'abdikafi', '$2b$10$rVZtAVe9.RYBUFmfgKkZeu2BalsLGo.sJzTVbUcB0ILPmk.y6guoe', NULL, NULL, 'Technician', 1, '2025-07-26 20:08:46', NULL),
(50, 'idris', 'ali', 'manka', 'idris@gmail.com', 'idris', '$2b$10$8lc.aG0kRhAnjQExAHrJE.dW7cXWlAuiU6AlNDTkfoSmr9q3LSJo.', NULL, NULL, 'Customer', 1, '2025-07-26 20:17:26', NULL),
(51, 'Mohamed', 'Abshir', 'Ali', 'moha12@gmail.com', 'moha', '$2b$10$E4xgDhaN555LoDugXgx4/O0wST.bAjvAeTUl5SUiMMQLMey6d0v3q', NULL, NULL, 'Technician', 1, '2025-08-03 09:05:19', NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `client_list`
--
ALTER TABLE `client_list`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `materials`
--
ALTER TABLE `materials`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `material_variants`
--
ALTER TABLE `material_variants`
  ADD PRIMARY KEY (`id`),
  ADD KEY `material_id` (`material_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `password_otps`
--
ALTER TABLE `password_otps`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `repair_id` (`repair_id`);

--
-- Indexes for table `repair_list`
--
ALTER TABLE `repair_list`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `fk_user` (`user_id`);

--
-- Indexes for table `repair_materials`
--
ALTER TABLE `repair_materials`
  ADD PRIMARY KEY (`id`),
  ADD KEY `repair_id` (`repair_id`),
  ADD KEY `fk_repair_materials_material_id` (`material_id`),
  ADD KEY `fk_variant_id` (`variant_id`);

--
-- Indexes for table `repair_requests`
--
ALTER TABLE `repair_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `repair_services`
--
ALTER TABLE `repair_services`
  ADD KEY `repair_id` (`repair_id`),
  ADD KEY `service_id` (`service_id`);

--
-- Indexes for table `service_list`
--
ALTER TABLE `service_list`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `client_list`
--
ALTER TABLE `client_list`
  MODIFY `id` int(30) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `materials`
--
ALTER TABLE `materials`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `material_variants`
--
ALTER TABLE `material_variants`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=153;

--
-- AUTO_INCREMENT for table `password_otps`
--
ALTER TABLE `password_otps`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `repair_list`
--
ALTER TABLE `repair_list`
  MODIFY `id` int(30) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=70;

--
-- AUTO_INCREMENT for table `repair_materials`
--
ALTER TABLE `repair_materials`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=85;

--
-- AUTO_INCREMENT for table `repair_requests`
--
ALTER TABLE `repair_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- AUTO_INCREMENT for table `service_list`
--
ALTER TABLE `service_list`
  MODIFY `id` int(30) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(50) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `material_variants`
--
ALTER TABLE `material_variants`
  ADD CONSTRAINT `material_variants_ibfk_1` FOREIGN KEY (`material_id`) REFERENCES `materials` (`id`);

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`repair_id`) REFERENCES `repair_list` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `repair_list`
--
ALTER TABLE `repair_list`
  ADD CONSTRAINT `fk_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `repair_list_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `client_list` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `repair_materials`
--
ALTER TABLE `repair_materials`
  ADD CONSTRAINT `fk_repair_materials_material_id` FOREIGN KEY (`material_id`) REFERENCES `materials` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `material_variants` (`id`),
  ADD CONSTRAINT `repair_materials_ibfk_1` FOREIGN KEY (`repair_id`) REFERENCES `repair_list` (`id`);

--
-- Constraints for table `repair_requests`
--
ALTER TABLE `repair_requests`
  ADD CONSTRAINT `repair_requests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `repair_services`
--
ALTER TABLE `repair_services`
  ADD CONSTRAINT `repair_services_ibfk_1` FOREIGN KEY (`repair_id`) REFERENCES `repair_list` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `repair_services_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `service_list` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
