-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 15 2026 г., 13:15
-- Версия сервера: 10.11.19-MariaDB
-- Версия PHP: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `tripmix_db`
--

-- --------------------------------------------------------

--
-- Структура таблицы `activities`
--

CREATE TABLE `activities` (
  `activity_id` int(10) UNSIGNED NOT NULL,
  `destination_id` int(10) UNSIGNED NOT NULL,
  `activity_name` varchar(180) NOT NULL,
  `category` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `address` varchar(255) NOT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `currency` char(3) NOT NULL DEFAULT 'RUB',
  `duration_minutes` smallint(5) UNSIGNED DEFAULT NULL,
  `rating` decimal(2,1) DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL
) ;

--
-- Дамп данных таблицы `activities`
--

INSERT INTO `activities` (`activity_id`, `destination_id`, `activity_name`, `category`, `description`, `address`, `price`, `currency`, `duration_minutes`, `rating`, `latitude`, `longitude`, `image_url`) VALUES
(1, 1, 'Красная площадь', 'Достопримечательность', 'Посещение главной исторической площади столицы.', 'Москва, Красная площадь', 0.00, 'RUB', 90, 4.9, 55.7539000, 37.6208000, NULL),
(2, 2, 'Государственный Эрмитаж', 'Музей', 'Знакомство с коллекциями одного из крупнейших музеев России.', 'Санкт-Петербург, Дворцовая площадь, 2', 700.00, 'RUB', 180, 4.9, 59.9398000, 30.3146000, NULL),
(3, 3, 'Казанский кремль', 'Достопримечательность', 'Осмотр историко-архитектурного комплекса.', 'Казань, территория Казанского кремля', 0.00, 'RUB', 120, 4.9, 55.7985000, 49.1064000, NULL),
(4, 4, 'Нижегородский кремль', 'Достопримечательность', 'Прогулка по исторической территории кремля.', 'Нижний Новгород, Кремль', 0.00, 'RUB', 120, 4.8, 56.3287000, 44.0020000, NULL),
(5, 5, 'Сочинский дендрарий', 'Парк', 'Прогулка по парку с коллекцией растений.', 'Сочи, Курортный проспект, 74', 500.00, 'RUB', 150, 4.8, 43.5795000, 39.7302000, NULL),
(6, 6, 'Храм на Крови', 'Достопримечательность', 'Посещение исторического храма в центре Екатеринбурга.', 'Екатеринбург, улица Царская, 10', 0.00, 'RUB', 60, 4.8, 56.8443000, 60.6093000, NULL),
(7, 7, 'Музей Мирового океана', 'Музей', 'Знакомство с морской историей и экспозициями музея.', 'Калининград, набережная Петра Великого, 1', 600.00, 'RUB', 120, 4.7, 54.7063000, 20.5110000, NULL),
(8, 8, 'Новосибирский зоопарк', 'Парк и зоопарк', 'Посещение зоопарка и знакомство с животными.', 'Новосибирск, улица Тимирязева, 71/1', 500.00, 'RUB', 180, 4.8, 55.0602000, 82.9005000, NULL),
(9, 9, 'Смотровая площадка Орлиное гнездо', 'Смотровая площадка', 'Осмотр панорамы Владивостока и бухты Золотой Рог.', 'Владивосток, сопка Орлиное гнездо', 0.00, 'RUB', 60, 4.8, 43.1155000, 131.8855000, NULL),
(10, 10, 'Ярославский музей-заповедник', 'Музей', 'Знакомство с историей и культурой Ярославля.', 'Ярославль, Богоявленская площадь, 25', 400.00, 'RUB', 120, 4.7, 57.6269000, 39.8933000, NULL);

-- --------------------------------------------------------

--
-- Структура таблицы `destinations`
--

CREATE TABLE `destinations` (
  `destination_id` int(10) UNSIGNED NOT NULL,
  `city_name` varchar(100) NOT NULL,
  `country_name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `destinations`
--

INSERT INTO `destinations` (`destination_id`, `city_name`, `country_name`, `description`) VALUES
(1, 'Москва', 'Россия', 'Столица России, музеи, парки и исторический центр.'),
(2, 'Санкт-Петербург', 'Россия', 'Город музеев, набережных и исторической архитектуры.'),
(3, 'Казань', 'Россия', 'Город с историческим центром и Казанским кремлём.'),
(4, 'Нижний Новгород', 'Россия', 'Город на слиянии Оки и Волги.'),
(5, 'Сочи', 'Россия', 'Курортный город на побережье Чёрного моря.'),
(6, 'Екатеринбург', 'Россия', 'Крупный город Урала с музеями и парками.'),
(7, 'Калининград', 'Россия', 'Город с историческими кварталами и музеями.'),
(8, 'Новосибирск', 'Россия', 'Крупный культурный и научный центр Сибири.'),
(9, 'Владивосток', 'Россия', 'Портовый город на побережье Тихого океана.'),
(10, 'Ярославль', 'Россия', 'Исторический город Золотого кольца России.');

-- --------------------------------------------------------

--
-- Структура таблицы `hotels`
--

CREATE TABLE `hotels` (
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `destination_id` int(10) UNSIGNED NOT NULL,
  `hotel_name` varchar(180) NOT NULL,
  `address` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `rating` decimal(2,1) DEFAULT NULL,
  `price_per_night` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'RUB',
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL
) ;

--
-- Дамп данных таблицы `hotels`
--

INSERT INTO `hotels` (`hotel_id`, `destination_id`, `hotel_name`, `address`, `description`, `rating`, `price_per_night`, `currency`, `latitude`, `longitude`, `image_url`) VALUES
(1, 1, 'Отель Арбат', 'Москва, улица Арбат, 20', 'Демонстрационный отель в центральной части Москвы.', 4.7, 8500.00, 'RUB', 55.7522000, 37.5927000, NULL),
(2, 2, 'Невский Берег', 'Санкт-Петербург, Невский проспект, 88', 'Демонстрационный отель рядом с центральными улицами города.', 4.6, 7200.00, 'RUB', 59.9343000, 30.3351000, NULL),
(3, 3, 'Казань Центр', 'Казань, улица Баумана, 15', 'Демонстрационный отель недалеко от исторического центра.', 4.5, 5600.00, 'RUB', 55.7961000, 49.1064000, NULL),
(4, 4, 'Волга Плаза', 'Нижний Новгород, улица Большая Покровская, 20', 'Демонстрационный отель в центральной части города.', 4.4, 5900.00, 'RUB', 56.3269000, 44.0059000, NULL),
(5, 5, 'Морской Бриз', 'Сочи, Курортный проспект, 75', 'Демонстрационный отель в курортной части Сочи.', 4.5, 9100.00, 'RUB', 43.5855000, 39.7231000, NULL),
(6, 6, 'Урал Сити', 'Екатеринбург, улица Малышева, 51', 'Демонстрационный отель в деловом центре города.', 4.3, 5700.00, 'RUB', 56.8389000, 60.6057000, NULL),
(7, 7, 'Янтарный Город', 'Калининград, Ленинский проспект, 45', 'Демонстрационный отель недалеко от центра Калининграда.', 4.4, 6400.00, 'RUB', 54.7104000, 20.4522000, NULL),
(8, 8, 'Обь Отель', 'Новосибирск, улица Ленина, 12', 'Демонстрационный отель в центральной части Новосибирска.', 4.2, 5300.00, 'RUB', 55.0084000, 82.9357000, NULL),
(9, 9, 'Тихоокеанский', 'Владивосток, улица Светланская, 21', 'Демонстрационный отель в историческом центре города.', 4.5, 7800.00, 'RUB', 43.1155000, 131.8855000, NULL),
(10, 10, 'Золотое Кольцо', 'Ярославль, улица Свободы, 15', 'Демонстрационный отель рядом с историческим центром.', 4.3, 5100.00, 'RUB', 57.6261000, 39.8845000, NULL);

-- --------------------------------------------------------

--
-- Структура таблицы `route_points`
--

CREATE TABLE `route_points` (
  `route_point_id` int(10) UNSIGNED NOT NULL,
  `trip_id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED DEFAULT NULL,
  `activity_id` int(10) UNSIGNED DEFAULT NULL,
  `point_name` varchar(180) NOT NULL,
  `point_type` enum('hotel','activity','airport','station','other') NOT NULL,
  `address` varchar(255) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `point_order` smallint(5) UNSIGNED NOT NULL,
  `planned_at` datetime DEFAULT NULL,
  `note` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `route_points`
--

INSERT INTO `route_points` (`route_point_id`, `trip_id`, `hotel_id`, `activity_id`, `point_name`, `point_type`, `address`, `latitude`, `longitude`, `point_order`, `planned_at`, `note`) VALUES
(1, 1, 1, NULL, 'Отель Арбат', 'hotel', 'Москва, улица Арбат, 20', 55.7522000, 37.5927000, 1, '2027-05-10 14:00:00', 'Начальная точка поездки.'),
(2, 2, NULL, 2, 'Государственный Эрмитаж', 'activity', 'Санкт-Петербург, Дворцовая площадь, 2', 59.9398000, 30.3146000, 1, '2027-06-02 11:00:00', 'Запланированное посещение музея.'),
(3, 3, 3, NULL, 'Казань Центр', 'hotel', 'Казань, улица Баумана, 15', 55.7961000, 49.1064000, 1, '2027-06-10 14:00:00', 'Начальная точка поездки.'),
(4, 4, NULL, 4, 'Нижегородский кремль', 'activity', 'Нижний Новгород, Кремль', 56.3287000, 44.0020000, 1, '2027-06-21 11:00:00', 'Запланированное посещение достопримечательности.'),
(5, 5, 5, NULL, 'Морской Бриз', 'hotel', 'Сочи, Курортный проспект, 75', 43.5855000, 39.7231000, 1, '2027-07-01 14:00:00', 'Начальная точка поездки.'),
(6, 6, NULL, 6, 'Храм на Крови', 'activity', 'Екатеринбург, улица Царская, 10', 56.8443000, 60.6093000, 1, '2027-07-11 12:00:00', 'Запланированное посещение достопримечательности.'),
(7, 7, 7, NULL, 'Янтарный Город', 'hotel', 'Калининград, Ленинский проспект, 45', 54.7104000, 20.4522000, 1, '2027-07-20 14:00:00', 'Начальная точка поездки.'),
(8, 8, NULL, 8, 'Новосибирский зоопарк', 'activity', 'Новосибирск, улица Тимирязева, 71/1', 55.0602000, 82.9005000, 1, '2027-08-03 12:00:00', 'Запланированное посещение зоопарка.'),
(9, 9, 9, NULL, 'Тихоокеанский', 'hotel', 'Владивосток, улица Светланская, 21', 43.1155000, 131.8855000, 1, '2027-08-10 14:00:00', 'Начальная точка поездки.'),
(10, 10, NULL, 10, 'Ярославский музей-заповедник', 'activity', 'Ярославль, Богоявленская площадь, 25', 57.6269000, 39.8933000, 1, '2027-08-21 11:00:00', 'Запланированное посещение музея.');

-- --------------------------------------------------------

--
-- Структура таблицы `tickets`
--

CREATE TABLE `tickets` (
  `ticket_id` int(10) UNSIGNED NOT NULL,
  `destination_id` int(10) UNSIGNED NOT NULL,
  `ticket_type` enum('plane','train','bus','other') NOT NULL,
  `departure_city` varchar(120) NOT NULL,
  `arrival_city` varchar(120) NOT NULL,
  `carrier_name` varchar(150) DEFAULT NULL,
  `departure_at` datetime NOT NULL,
  `arrival_at` datetime DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'RUB',
  `description` text DEFAULT NULL
) ;

--
-- Дамп данных таблицы `tickets`
--

INSERT INTO `tickets` (`ticket_id`, `destination_id`, `ticket_type`, `departure_city`, `arrival_city`, `carrier_name`, `departure_at`, `arrival_at`, `price`, `currency`, `description`) VALUES
(1, 1, 'train', 'Санкт-Петербург', 'Москва', 'РЖД', '2027-05-10 07:00:00', '2027-05-10 11:00:00', 4200.00, 'RUB', 'Демонстрационный билет на поезд внутри России.'),
(2, 2, 'train', 'Москва', 'Санкт-Петербург', 'РЖД', '2027-06-01 08:00:00', '2027-06-01 12:00:00', 3900.00, 'RUB', 'Демонстрационный билет на поезд внутри России.'),
(3, 3, 'train', 'Москва', 'Казань', 'РЖД', '2027-06-10 07:30:00', '2027-06-10 19:00:00', 4600.00, 'RUB', 'Демонстрационный билет на поезд внутри России.'),
(4, 4, 'train', 'Москва', 'Нижний Новгород', 'РЖД', '2027-06-20 09:00:00', '2027-06-20 13:00:00', 1800.00, 'RUB', 'Демонстрационный билет на поезд внутри России.'),
(5, 5, 'plane', 'Москва', 'Сочи', 'Аэрофлот', '2027-07-01 08:00:00', '2027-07-01 11:50:00', 8900.00, 'RUB', 'Демонстрационный внутренний авиабилет.'),
(6, 6, 'plane', 'Москва', 'Екатеринбург', 'Уральские авиалинии', '2027-07-10 07:00:00', '2027-07-10 09:30:00', 7200.00, 'RUB', 'Демонстрационный внутренний авиабилет.'),
(7, 7, 'plane', 'Москва', 'Калининград', 'Аэрофлот', '2027-07-20 09:00:00', '2027-07-20 11:10:00', 8100.00, 'RUB', 'Демонстрационный внутренний авиабилет.'),
(8, 8, 'plane', 'Москва', 'Новосибирск', 'S7 Airlines', '2027-08-01 06:30:00', '2027-08-01 11:00:00', 9500.00, 'RUB', 'Демонстрационный внутренний авиабилет.'),
(9, 9, 'plane', 'Москва', 'Владивосток', 'Аэрофлот', '2027-08-10 00:30:00', '2027-08-10 15:00:00', 22000.00, 'RUB', 'Демонстрационный внутренний авиабилет.'),
(10, 10, 'train', 'Москва', 'Ярославль', 'РЖД', '2027-08-20 08:00:00', '2027-08-20 12:00:00', 1500.00, 'RUB', 'Демонстрационный билет на поезд внутри России.');

-- --------------------------------------------------------

--
-- Структура таблицы `trips`
--

CREATE TABLE `trips` (
  `trip_id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `destination_id` int(10) UNSIGNED NOT NULL,
  `trip_name` varchar(150) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `travellers_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `trip_status` enum('draft','saved') NOT NULL DEFAULT 'draft',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Дамп данных таблицы `trips`
--

INSERT INTO `trips` (`trip_id`, `user_id`, `destination_id`, `trip_name`, `start_date`, `end_date`, `travellers_count`, `trip_status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Выходные в Москве', '2027-05-10', '2027-05-14', 2, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(2, 2, 2, 'Поездка в Санкт-Петербург', '2027-06-01', '2027-06-05', 2, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(3, 3, 3, 'Знакомство с Казанью', '2027-06-10', '2027-06-14', 3, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(4, 4, 4, 'Выходные в Нижнем Новгороде', '2027-06-20', '2027-06-24', 2, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(5, 5, 5, 'Отдых в Сочи', '2027-07-01', '2027-07-08', 3, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(6, 6, 6, 'Путешествие в Екатеринбург', '2027-07-10', '2027-07-14', 1, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(7, 7, 7, 'Лето в Калининграде', '2027-07-20', '2027-07-24', 2, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(8, 8, 8, 'Знакомство с Новосибирском', '2027-08-01', '2027-08-08', 2, 'saved', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(9, 9, 9, 'Дальневосточное путешествие', '2027-08-10', '2027-08-18', 2, 'draft', '2026-12-15 15:09:06', '2026-12-15 15:09:06'),
(10, 10, 10, 'Поездка в Ярославль', '2027-08-20', '2027-08-24', 2, 'draft', '2026-12-15 15:09:06', '2026-12-15 15:09:06');

-- --------------------------------------------------------

--
-- Структура таблицы `trip_activities`
--

CREATE TABLE `trip_activities` (
  `trip_activity_id` int(10) UNSIGNED NOT NULL,
  `trip_id` int(10) UNSIGNED NOT NULL,
  `activity_id` int(10) UNSIGNED NOT NULL,
  `visit_date` date DEFAULT NULL,
  `participants_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `price_at_selection` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'RUB',
  `selected_at` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Дамп данных таблицы `trip_activities`
--

INSERT INTO `trip_activities` (`trip_activity_id`, `trip_id`, `activity_id`, `visit_date`, `participants_count`, `price_at_selection`, `currency`, `selected_at`) VALUES
(1, 1, 1, '2027-05-11', 2, 0.00, 'RUB', '2026-12-15 15:09:06'),
(2, 2, 2, '2027-06-02', 2, 700.00, 'RUB', '2026-12-15 15:09:06'),
(3, 3, 3, '2027-06-11', 3, 0.00, 'RUB', '2026-12-15 15:09:06'),
(4, 4, 4, '2027-06-21', 2, 0.00, 'RUB', '2026-12-15 15:09:06'),
(5, 5, 5, '2027-07-03', 3, 500.00, 'RUB', '2026-12-15 15:09:06'),
(6, 6, 6, '2027-07-11', 1, 0.00, 'RUB', '2026-12-15 15:09:06'),
(7, 7, 7, '2027-07-21', 2, 600.00, 'RUB', '2026-12-15 15:09:06'),
(8, 8, 8, '2027-08-03', 2, 500.00, 'RUB', '2026-12-15 15:09:06'),
(9, 9, 9, '2027-08-12', 2, 0.00, 'RUB', '2026-12-15 15:09:06'),
(10, 10, 10, '2027-08-21', 2, 400.00, 'RUB', '2026-12-15 15:09:06');

-- --------------------------------------------------------

--
-- Структура таблицы `trip_hotels`
--

CREATE TABLE `trip_hotels` (
  `trip_hotel_id` int(10) UNSIGNED NOT NULL,
  `trip_id` int(10) UNSIGNED NOT NULL,
  `hotel_id` int(10) UNSIGNED NOT NULL,
  `check_in` date NOT NULL,
  `check_out` date NOT NULL,
  `rooms_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `nightly_price_at_selection` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'RUB'
) ;

--
-- Дамп данных таблицы `trip_hotels`
--

INSERT INTO `trip_hotels` (`trip_hotel_id`, `trip_id`, `hotel_id`, `check_in`, `check_out`, `rooms_count`, `nightly_price_at_selection`, `currency`) VALUES
(1, 1, 1, '2027-05-10', '2027-05-14', 1, 8500.00, 'RUB'),
(2, 2, 2, '2027-06-01', '2027-06-05', 1, 7200.00, 'RUB'),
(3, 3, 3, '2027-06-10', '2027-06-14', 2, 5600.00, 'RUB'),
(4, 4, 4, '2027-06-20', '2027-06-24', 1, 5900.00, 'RUB'),
(5, 5, 5, '2027-07-01', '2027-07-08', 1, 9100.00, 'RUB'),
(6, 6, 6, '2027-07-10', '2027-07-14', 1, 5700.00, 'RUB'),
(7, 7, 7, '2027-07-20', '2027-07-24', 1, 6400.00, 'RUB'),
(8, 8, 8, '2027-08-01', '2027-08-08', 1, 5300.00, 'RUB'),
(9, 9, 9, '2027-08-10', '2027-08-18', 1, 7800.00, 'RUB'),
(10, 10, 10, '2027-08-20', '2027-08-24', 1, 5100.00, 'RUB');

-- --------------------------------------------------------

--
-- Структура таблицы `trip_tickets`
--

CREATE TABLE `trip_tickets` (
  `trip_ticket_id` int(10) UNSIGNED NOT NULL,
  `trip_id` int(10) UNSIGNED NOT NULL,
  `ticket_id` int(10) UNSIGNED NOT NULL,
  `passengers_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `price_at_selection` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'RUB',
  `selected_at` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Дамп данных таблицы `trip_tickets`
--

INSERT INTO `trip_tickets` (`trip_ticket_id`, `trip_id`, `ticket_id`, `passengers_count`, `price_at_selection`, `currency`, `selected_at`) VALUES
(1, 1, 1, 2, 4200.00, 'RUB', '2026-12-15 15:09:06'),
(2, 2, 2, 2, 3900.00, 'RUB', '2026-12-15 15:09:06'),
(3, 3, 3, 3, 4600.00, 'RUB', '2026-12-15 15:09:06'),
(4, 4, 4, 2, 1800.00, 'RUB', '2026-12-15 15:09:06'),
(5, 5, 5, 3, 8900.00, 'RUB', '2026-12-15 15:09:06'),
(6, 6, 6, 1, 7200.00, 'RUB', '2026-12-15 15:09:06'),
(7, 7, 7, 2, 8100.00, 'RUB', '2026-12-15 15:09:06'),
(8, 8, 8, 2, 9500.00, 'RUB', '2026-12-15 15:09:06'),
(9, 9, 9, 2, 22000.00, 'RUB', '2026-12-15 15:09:06'),
(10, 10, 10, 2, 1500.00, 'RUB', '2026-12-15 15:09:06');

-- --------------------------------------------------------

--
-- Структура таблицы `users`
--

CREATE TABLE `users` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `user_role` enum('user','admin') NOT NULL DEFAULT 'user',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `users`
--

INSERT INTO `users` (`user_id`, `full_name`, `email`, `password_hash`, `user_role`, `created_at`) VALUES
(1, 'Анна Смирнова', 'anna.smirnova@example.test', 'DEMO_HASH_01_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(2, 'Максим Иванов', 'maksim.ivanov@example.test', 'DEMO_HASH_02_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(3, 'Екатерина Петрова', 'ekaterina.petrova@example.test', 'DEMO_HASH_03_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(4, 'Дмитрий Соколов', 'dmitry.sokolov@example.test', 'DEMO_HASH_04_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(5, 'Мария Кузнецова', 'maria.kuznetsova@example.test', 'DEMO_HASH_05_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(6, 'Алексей Попов', 'alexey.popov@example.test', 'DEMO_HASH_06_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(7, 'Ольга Васильева', 'olga.vasilieva@example.test', 'DEMO_HASH_07_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(8, 'Илья Новиков', 'ilya.novikov@example.test', 'DEMO_HASH_08_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(9, 'Наталья Морозова', 'natalia.morozova@example.test', 'DEMO_HASH_09_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06'),
(10, 'Сергей Фёдоров', 'sergey.fedorov@example.test', 'DEMO_HASH_10_NOT_FOR_LOGIN', 'user', '2026-12-15 15:09:06');

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `activities`
--
ALTER TABLE `activities`
  ADD PRIMARY KEY (`activity_id`),
  ADD KEY `idx_activities_destination` (`destination_id`),
  ADD KEY `idx_activities_category` (`category`);

--
-- Индексы таблицы `destinations`
--
ALTER TABLE `destinations`
  ADD PRIMARY KEY (`destination_id`),
  ADD UNIQUE KEY `uq_destination_city_country` (`city_name`,`country_name`);

--
-- Индексы таблицы `hotels`
--
ALTER TABLE `hotels`
  ADD PRIMARY KEY (`hotel_id`),
  ADD KEY `idx_hotels_destination` (`destination_id`),
  ADD KEY `idx_hotels_price` (`price_per_night`);

--
-- Индексы таблицы `route_points`
--
ALTER TABLE `route_points`
  ADD PRIMARY KEY (`route_point_id`),
  ADD UNIQUE KEY `uq_trip_point_order` (`trip_id`,`point_order`),
  ADD KEY `idx_route_points_hotel` (`hotel_id`),
  ADD KEY `idx_route_points_activity` (`activity_id`);

--
-- Индексы таблицы `tickets`
--
ALTER TABLE `tickets`
  ADD PRIMARY KEY (`ticket_id`),
  ADD KEY `idx_tickets_destination` (`destination_id`),
  ADD KEY `idx_tickets_departure` (`departure_at`);

--
-- Индексы таблицы `trips`
--
ALTER TABLE `trips`
  ADD PRIMARY KEY (`trip_id`),
  ADD KEY `idx_trips_user` (`user_id`),
  ADD KEY `idx_trips_destination` (`destination_id`);

--
-- Индексы таблицы `trip_activities`
--
ALTER TABLE `trip_activities`
  ADD PRIMARY KEY (`trip_activity_id`),
  ADD UNIQUE KEY `uq_trip_activity_date` (`trip_id`,`activity_id`,`visit_date`),
  ADD KEY `fk_trip_activities_activity` (`activity_id`);

--
-- Индексы таблицы `trip_hotels`
--
ALTER TABLE `trip_hotels`
  ADD PRIMARY KEY (`trip_hotel_id`),
  ADD UNIQUE KEY `uq_trip_hotel` (`trip_id`,`hotel_id`),
  ADD KEY `fk_trip_hotels_hotel` (`hotel_id`);

--
-- Индексы таблицы `trip_tickets`
--
ALTER TABLE `trip_tickets`
  ADD PRIMARY KEY (`trip_ticket_id`),
  ADD UNIQUE KEY `uq_trip_ticket` (`trip_id`,`ticket_id`),
  ADD KEY `fk_trip_tickets_ticket` (`ticket_id`);

--
-- Индексы таблицы `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `uq_users_email` (`email`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `activities`
--
ALTER TABLE `activities`
  MODIFY `activity_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `destinations`
--
ALTER TABLE `destinations`
  MODIFY `destination_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT для таблицы `hotels`
--
ALTER TABLE `hotels`
  MODIFY `hotel_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `route_points`
--
ALTER TABLE `route_points`
  MODIFY `route_point_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT для таблицы `tickets`
--
ALTER TABLE `tickets`
  MODIFY `ticket_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `trips`
--
ALTER TABLE `trips`
  MODIFY `trip_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `trip_activities`
--
ALTER TABLE `trip_activities`
  MODIFY `trip_activity_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `trip_hotels`
--
ALTER TABLE `trip_hotels`
  MODIFY `trip_hotel_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `trip_tickets`
--
ALTER TABLE `trip_tickets`
  MODIFY `trip_ticket_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT для таблицы `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `activities`
--
ALTER TABLE `activities`
  ADD CONSTRAINT `fk_activities_destination` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `hotels`
--
ALTER TABLE `hotels`
  ADD CONSTRAINT `fk_hotels_destination` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `route_points`
--
ALTER TABLE `route_points`
  ADD CONSTRAINT `fk_route_points_activity` FOREIGN KEY (`activity_id`) REFERENCES `activities` (`activity_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_route_points_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`hotel_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_route_points_trip` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `tickets`
--
ALTER TABLE `tickets`
  ADD CONSTRAINT `fk_tickets_destination` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `trips`
--
ALTER TABLE `trips`
  ADD CONSTRAINT `fk_trips_destination` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trips_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `trip_activities`
--
ALTER TABLE `trip_activities`
  ADD CONSTRAINT `fk_trip_activities_activity` FOREIGN KEY (`activity_id`) REFERENCES `activities` (`activity_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trip_activities_trip` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `trip_hotels`
--
ALTER TABLE `trip_hotels`
  ADD CONSTRAINT `fk_trip_hotels_hotel` FOREIGN KEY (`hotel_id`) REFERENCES `hotels` (`hotel_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trip_hotels_trip` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `trip_tickets`
--
ALTER TABLE `trip_tickets`
  ADD CONSTRAINT `fk_trip_tickets_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`ticket_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trip_tickets_trip` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
