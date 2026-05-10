-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Май 10 2026 г., 21:42
-- Версия сервера: 10.4.32-MariaDB
-- Версия PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `translogisys`
--

DELIMITER $$
--
-- Процедуры
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_add_fuel_record` (IN `p_trip_id` INT, IN `p_liters` DECIMAL(8,2))   BEGIN
    IF p_liters <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Количество литров должно быть больше 0';
    ELSE
        INSERT INTO fuel_records (trip_id, liters)
        VALUES (p_trip_id, p_liters);
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_assign_trip` (IN `p_order_id` INT, IN `p_driver_id` INT, IN `p_vehicle_id` INT, IN `p_route_info` VARCHAR(255))   BEGIN
    DECLARE v_exists INT;
    
    SELECT COUNT(*) INTO v_exists
    FROM trips
    WHERE order_id = p_order_id;
    
    IF v_exists = 0 THEN
        INSERT INTO trips (order_id, driver_id, vehicle_id, route_info)
        VALUES (p_order_id, p_driver_id, p_vehicle_id, p_route_info);
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Рейс для этого заказа уже существует';
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_change_order_status` (IN `p_order_id` INT, IN `p_new_status_id` INT)   BEGIN
    UPDATE orders
    SET status_id = p_new_status_id
    WHERE order_id = p_order_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `clients`
--

CREATE TABLE `clients` (
  `client_id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `clients`:
--

--
-- Дамп данных таблицы `clients`
--

INSERT INTO `clients` (`client_id`, `name`, `phone`, `email`) VALUES
(1, 'ООО \"Ромашка\"', '+7(495)123-45-67', 'romashka@mail.ru'),
(2, 'ИП Иванов И.И.', '+7(916)111-22-33', 'ivanov@mail.ru'),
(3, 'ЗАО \"Стройсервис\"', '+7(812)333-44-55', 'stroy@mail.ru');

-- --------------------------------------------------------

--
-- Структура таблицы `drivers`
--

CREATE TABLE `drivers` (
  `driver_id` int(11) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `license_num` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `drivers`:
--

--
-- Дамп данных таблицы `drivers`
--

INSERT INTO `drivers` (`driver_id`, `full_name`, `license_num`) VALUES
(1, 'Петров Сергей Иванович', '77 01 123456'),
(2, 'Сидоров Алексей Владимирович', '77 02 654321'),
(3, 'Кузнецов Дмитрий Андреевич', '77 03 789012');

-- --------------------------------------------------------

--
-- Структура таблицы `fuel_records`
--

CREATE TABLE `fuel_records` (
  `record_id` int(11) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `liters` decimal(8,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `fuel_records`:
--   `trip_id`
--       `trips` -> `trip_id`
--

--
-- Дамп данных таблицы `fuel_records`
--

INSERT INTO `fuel_records` (`record_id`, `trip_id`, `liters`) VALUES
(1, 1, 150.50),
(2, 2, 45.20),
(3, 3, 210.00),
(4, 1, 80.30),
(5, 1, 45.50);

-- --------------------------------------------------------

--
-- Структура таблицы `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `status_id` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `orders`:
--   `client_id`
--       `clients` -> `client_id`
--   `status_id`
--       `statuses` -> `status_id`
--

--
-- Дамп данных таблицы `orders`
--

INSERT INTO `orders` (`order_id`, `client_id`, `status_id`, `description`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 'Перевозка стройматериалов из Москвы в Казань', '2026-05-06 09:00:27', NULL),
(2, 2, 3, 'Доставка продуктов в магазины г. Москва', '2026-05-06 09:00:27', '2026-05-06 11:14:36'),
(3, 1, 3, 'Груз: электроника. Маршрут: СПб → Москва', '2026-05-06 09:00:27', NULL);

--
-- Триггеры `orders`
--
DELIMITER $$
CREATE TRIGGER `trg_orders_audit` AFTER UPDATE ON `orders` FOR EACH ROW BEGIN
    IF OLD.status_id <> NEW.status_id THEN
        INSERT INTO orders_audit (order_id, old_status, new_status, changed_at)
        VALUES (OLD.order_id, OLD.status_id, NEW.status_id, NOW());
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_orders_timestamp` BEFORE UPDATE ON `orders` FOR EACH ROW BEGIN
    SET NEW.updated_at = NOW();
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `orders_audit`
--

CREATE TABLE `orders_audit` (
  `audit_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `old_status` int(11) DEFAULT NULL,
  `new_status` int(11) DEFAULT NULL,
  `changed_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `orders_audit`:
--

--
-- Дамп данных таблицы `orders_audit`
--

INSERT INTO `orders_audit` (`audit_id`, `order_id`, `old_status`, `new_status`, `changed_at`) VALUES
(1, 1, 3, 2, '2026-05-06 11:09:01'),
(2, 2, 2, 3, '2026-05-06 11:14:36');

-- --------------------------------------------------------

--
-- Структура таблицы `statuses`
--

CREATE TABLE `statuses` (
  `status_id` int(11) NOT NULL,
  `status_name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `statuses`:
--

--
-- Дамп данных таблицы `statuses`
--

INSERT INTO `statuses` (`status_id`, `status_name`) VALUES
(1, 'новый'),
(2, 'в пути'),
(3, 'доставлен'),
(4, 'отменён');

-- --------------------------------------------------------

--
-- Структура таблицы `trips`
--

CREATE TABLE `trips` (
  `trip_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `driver_id` int(11) NOT NULL,
  `vehicle_id` int(11) NOT NULL,
  `route_info` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `trips`:
--   `driver_id`
--       `drivers` -> `driver_id`
--   `order_id`
--       `orders` -> `order_id`
--   `vehicle_id`
--       `vehicles` -> `vehicle_id`
--

--
-- Дамп данных таблицы `trips`
--

INSERT INTO `trips` (`trip_id`, `order_id`, `driver_id`, `vehicle_id`, `route_info`) VALUES
(1, 1, 1, 1, 'Москва → Казань, трасса М7'),
(2, 2, 2, 2, 'Склад → магазины, кольцевая маршрут'),
(3, 3, 3, 3, 'Санкт-Петербург → Москва, М11');

-- --------------------------------------------------------

--
-- Структура таблицы `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `login` varchar(80) NOT NULL,
  `password_salt` varchar(32) NOT NULL,
  `password_hash` varchar(64) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `role` varchar(30) NOT NULL DEFAULT 'client',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `users`:
--

--
-- Дамп данных таблицы `users`
--

INSERT INTO `users` (`user_id`, `login`, `password_salt`, `password_hash`, `full_name`, `email`, `role`, `is_active`, `created_at`) VALUES
(1, 'ivanov', 'a1b2c3d4e5f67890a1b2c3d4e5f67890', 'e5c8c9e6f7a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7', 'Иван Иванов', 'ivanov@mail.ru', 'client', 1, '2026-05-06 15:03:59'),
(2, 'petrov', 'b2c3d4e5f67890a1b2c3d4e5f67890a1', 'f6d9d0f7e8b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8', 'Пётр Петров', 'petrov@mail.ru', 'dispatcher', 1, '2026-05-06 15:03:59'),
(3, 'sidorov', 'c3d4e5f67890a1b2c3d4e5f67890a1b2', 'a7e0e1f8e9c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9', 'Сидор Сидоров', 'sidorov@mail.ru', 'admin', 1, '2026-05-06 15:03:59');

-- --------------------------------------------------------

--
-- Структура таблицы `vehicles`
--

CREATE TABLE `vehicles` (
  `vehicle_id` int(11) NOT NULL,
  `plate_number` varchar(20) NOT NULL,
  `model` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- ССЫЛКИ ТАБЛИЦЫ `vehicles`:
--

--
-- Дамп данных таблицы `vehicles`
--

INSERT INTO `vehicles` (`vehicle_id`, `plate_number`, `model`) VALUES
(1, 'А123ВВ777', 'КАМАЗ-5490'),
(2, 'В456СС777', 'ГАЗель NEXT'),
(3, 'Е789КК777', 'Volvo FH16');

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `v_order_details`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `v_order_details` (
`order_id` int(11)
,`client_name` varchar(150)
,`status` varchar(50)
,`description` text
,`created_at` datetime
);

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `v_trip_fuel_stats`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `v_trip_fuel_stats` (
`trip_id` int(11)
,`driver_name` varchar(150)
,`vehicle_model` varchar(100)
,`route_info` varchar(255)
,`total_fuel` decimal(30,2)
);

-- --------------------------------------------------------

--
-- Структура для представления `v_order_details`
--
DROP TABLE IF EXISTS `v_order_details`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_order_details`  AS SELECT `o`.`order_id` AS `order_id`, `c`.`name` AS `client_name`, `s`.`status_name` AS `status`, `o`.`description` AS `description`, `o`.`created_at` AS `created_at` FROM ((`orders` `o` join `clients` `c` on(`o`.`client_id` = `c`.`client_id`)) join `statuses` `s` on(`o`.`status_id` = `s`.`status_id`)) ;

-- --------------------------------------------------------

--
-- Структура для представления `v_trip_fuel_stats`
--
DROP TABLE IF EXISTS `v_trip_fuel_stats`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_trip_fuel_stats`  AS SELECT `t`.`trip_id` AS `trip_id`, `d`.`full_name` AS `driver_name`, `v`.`model` AS `vehicle_model`, `t`.`route_info` AS `route_info`, sum(`f`.`liters`) AS `total_fuel` FROM (((`trips` `t` join `drivers` `d` on(`t`.`driver_id` = `d`.`driver_id`)) join `vehicles` `v` on(`t`.`vehicle_id` = `v`.`vehicle_id`)) left join `fuel_records` `f` on(`t`.`trip_id` = `f`.`trip_id`)) GROUP BY `t`.`trip_id`, `d`.`full_name`, `v`.`model`, `t`.`route_info` ;

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`client_id`);

--
-- Индексы таблицы `drivers`
--
ALTER TABLE `drivers`
  ADD PRIMARY KEY (`driver_id`);

--
-- Индексы таблицы `fuel_records`
--
ALTER TABLE `fuel_records`
  ADD PRIMARY KEY (`record_id`),
  ADD KEY `fk_fuel_trip` (`trip_id`);

--
-- Индексы таблицы `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `fk_orders_client` (`client_id`),
  ADD KEY `fk_orders_status` (`status_id`);

--
-- Индексы таблицы `orders_audit`
--
ALTER TABLE `orders_audit`
  ADD PRIMARY KEY (`audit_id`);

--
-- Индексы таблицы `statuses`
--
ALTER TABLE `statuses`
  ADD PRIMARY KEY (`status_id`);

--
-- Индексы таблицы `trips`
--
ALTER TABLE `trips`
  ADD PRIMARY KEY (`trip_id`),
  ADD KEY `fk_trips_order` (`order_id`),
  ADD KEY `fk_trips_driver` (`driver_id`),
  ADD KEY `fk_trips_vehicle` (`vehicle_id`);

--
-- Индексы таблицы `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `login` (`login`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Индексы таблицы `vehicles`
--
ALTER TABLE `vehicles`
  ADD PRIMARY KEY (`vehicle_id`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `clients`
--
ALTER TABLE `clients`
  MODIFY `client_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `drivers`
--
ALTER TABLE `drivers`
  MODIFY `driver_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `fuel_records`
--
ALTER TABLE `fuel_records`
  MODIFY `record_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT для таблицы `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT для таблицы `orders_audit`
--
ALTER TABLE `orders_audit`
  MODIFY `audit_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT для таблицы `statuses`
--
ALTER TABLE `statuses`
  MODIFY `status_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT для таблицы `trips`
--
ALTER TABLE `trips`
  MODIFY `trip_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `vehicles`
--
ALTER TABLE `vehicles`
  MODIFY `vehicle_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `fuel_records`
--
ALTER TABLE `fuel_records`
  ADD CONSTRAINT `fk_fuel_trip` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `fk_orders_client` FOREIGN KEY (`client_id`) REFERENCES `clients` (`client_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_orders_status` FOREIGN KEY (`status_id`) REFERENCES `statuses` (`status_id`) ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `trips`
--
ALTER TABLE `trips`
  ADD CONSTRAINT `fk_trips_driver` FOREIGN KEY (`driver_id`) REFERENCES `drivers` (`driver_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trips_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_trips_vehicle` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
