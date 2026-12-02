CREATE DATABASE IF NOT EXISTS animator_booking_db;
USE animator_booking_db;

-- Захист від помилок повторного запуску (вимога Лаб. №3)
DROP TABLE IF EXISTS event_animator;
DROP TABLE IF EXISTS event;
DROP TABLE IF EXISTS agency_animator;
DROP TABLE IF EXISTS animator_skill;
DROP TABLE IF EXISTS skill;
DROP TABLE IF EXISTS holiday_type;
DROP TABLE IF EXISTS client;
DROP TABLE IF EXISTS animator;
DROP TABLE IF EXISTS agency;
DROP TABLE IF EXISTS city;

CREATE TABLE city (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE agency (
    agency_id INT AUTO_INCREMENT PRIMARY KEY,
    agency_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    city_id INT NOT NULL,
    CONSTRAINT FK_agency_city FOREIGN KEY (city_id) REFERENCES city(city_id)
) ENGINE = InnoDB;

CREATE TABLE animator (
    animator_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    birth_date DATE NOT NULL,
    experience_years INT DEFAULT 0
) ENGINE = InnoDB;

CREATE TABLE skill (
    skill_id INT AUTO_INCREMENT PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
) ENGINE = InnoDB;

CREATE TABLE animator_skill (
    animator_id INT NOT NULL,
    skill_id INT NOT NULL,
    PRIMARY KEY (animator_id, skill_id),
    CONSTRAINT FK_as_animator FOREIGN KEY (animator_id) REFERENCES animator(animator_id) ON DELETE CASCADE,
    CONSTRAINT FK_as_skill FOREIGN KEY (skill_id) REFERENCES skill(skill_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE agency_animator (
    agency_id INT NOT NULL,
    animator_id INT NOT NULL,
    cooperation_start_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    PRIMARY KEY (agency_id, animator_id),
    CONSTRAINT FK_aa_agency FOREIGN KEY (agency_id) REFERENCES agency(agency_id) ON DELETE CASCADE,
    CONSTRAINT FK_aa_animator FOREIGN KEY (animator_id) REFERENCES animator(animator_id) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE client (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100)
) ENGINE = InnoDB;

CREATE TABLE holiday_type (
    holiday_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL UNIQUE,
    base_price DECIMAL(10, 2) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE event (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    agency_id INT NOT NULL,
    client_id INT NOT NULL,
    holiday_type_id INT NOT NULL,
    event_date DATETIME NOT NULL,
    duration_hours DECIMAL(4, 2) NOT NULL,
    address VARCHAR(255) NOT NULL,
    total_cost DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) DEFAULT 'New',
    CONSTRAINT FK_event_agency FOREIGN KEY (agency_id) REFERENCES agency(agency_id),
    CONSTRAINT FK_event_client FOREIGN KEY (client_id) REFERENCES client(client_id),
    CONSTRAINT FK_event_holiday_type FOREIGN KEY (holiday_type_id) REFERENCES holiday_type(holiday_type_id)
) ENGINE = InnoDB;

CREATE TABLE event_animator (
    event_id INT NOT NULL,
    animator_id INT NOT NULL,
    individual_fee DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (event_id, animator_id),
    CONSTRAINT FK_ea_event FOREIGN KEY (event_id) REFERENCES event(event_id) ON DELETE CASCADE,
    CONSTRAINT FK_ea_animator FOREIGN KEY (animator_id) REFERENCES animator(animator_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- Додаткові індекси (вимога Лаб. №3)
CREATE INDEX idx_event_date ON event(event_date);
CREATE INDEX idx_client_phone ON client(phone);

-- Розширене наповнення (10-15 INSERT-ів)
INSERT INTO city (city_id, city_name) VALUES
(1, 'Київ'), (2, 'Львів'), (3, 'Одеса'), (4, 'Харків'), (5, 'Дніпро'),
(6, 'Запоріжжя'), (7, 'Івано-Франківськ'), (8, 'Тернопіль'), (9, 'Вінниця'), (10, 'Чернівці');

INSERT INTO agency (agency_id, agency_name, phone, email, city_id) VALUES
(1, 'Happy Kids Lviv', '+380671112233', 'info@happykids.lviv.ua', 2),
(2, 'Fest Carnival', '+380502223344', 'contact@festcarnival.com', 1),
(3, 'Super Sviato', '+380633334455', 'zakaz@supersviato.ua', 3),
(4, 'Event Profi', '+380974445566', 'profi@event.ua', 4),
(5, 'Magic Moments', '+380935556677', 'magic@moments.ua', 5),
(6, 'Disney Style', '+380676667788', 'hello@disneystyle.ua', 1),
(7, 'Karabas Kids', '+380507778899', 'kids@karabas.ua', 2),
(8, 'Holiday Club', '+380638889900', 'club@holiday.ua', 7),
(9, 'Smile Event', '+380979990011', 'office@smile.ua', 8),
(10, 'Art Show Agency', '+380930001122', 'artshow@ukr.net', 6);

INSERT INTO animator (animator_id, first_name, last_name, phone, birth_date, experience_years) VALUES
(1, 'Олександр', 'Петренко', '+380671234567', '1998-05-12', 3),
(2, 'Марія', 'Ковальчук', '+380502345678', '2000-08-22', 2),
(3, 'Андрій', 'Іванов', '+380633456789', '1995-11-03', 5),
(4, 'Софія', 'Мельник', '+380974567890', '1999-01-15', 4),
(5, 'Дмитро', 'Шевченко', '+380935678901', '1997-07-30', 3),
(6, 'Анастасія', 'Бойко', '+380676789012', '2001-03-19', 1),
(7, 'Максим', 'Ткаченко', '+380507890123', '1994-09-25', 6),
(8, 'Юлія', 'Коваль', '+380638901234', '1998-12-05', 3),
(9, 'Павло', 'Гнатюк', '+380979012345', '1996-04-18', 5),
(10, 'Вікторія', 'Павленко', '+380930123456', '2002-06-30', 1),
(11, 'Іван', 'Савченко', '+380671122334', '1995-02-14', 7),
(12, 'Олена', 'Кравченко', '+380502233445', '1999-10-10', 2),
(13, 'Роман', 'Олійник', '+380633344556', '1993-08-08', 8),
(14, 'Тетяна', 'Руденко', '+380974455667', '2000-12-20', 2),
(15, 'Денис', 'Мороз', '+380935566778', '1997-05-05', 4);

INSERT INTO skill (skill_id, skill_name, description) VALUES
(1, 'Аквагрим', 'Професійне малювання на обличчі дітей'),
(2, 'Твістинг (фігури з кульок)', 'Створення фігурок з повітряних куль'),
(3, 'Шоу мильних бульбашок', 'Проведення інтерактивного шоу з великими бульбашками'),
(4, 'Фокуси та ілюзії', 'Мікромагія та дитячі фокусі'),
(5, 'Проведення квестів', 'Активні командні ігри за сценарієм'),
(6, 'Паперове шоу', 'Дискотека з паперовими стрічками'),
(7, 'Наукове шоу', 'Хімічні та фізичні безпечні експерименти'),
(8, 'Водіння хороводів / танці', 'Анімаційні танцювальні флешмоби'),
(9, 'Монтаж/налаштування звуку', 'Робота з портативною колонкою та мікрофонами'),
(10, 'Створення ростових ляльок', 'Робота всередині важких костюмів');

INSERT INTO animator_skill (animator_id, skill_id) VALUES
(1, 1), (1, 2), (2, 2), (2, 3), (3, 4), (3, 5), (4, 1), (4, 6),
(5, 3), (5, 7), (6, 2), (6, 8), (7, 5), (7, 9), (8, 1), (8, 10),
(9, 7), (9, 9), (10, 2), (10, 6);

INSERT INTO agency_animator (agency_id, animator_id, cooperation_start_date, is_active) VALUES
(1, 1, '2023-01-10', TRUE), (1, 2, '2023-02-15', TRUE), (2, 3, '2022-05-20', TRUE),
(2, 4, '2023-03-10', TRUE), (3, 5, '2021-11-01', TRUE), (3, 6, '2023-06-01', TRUE),
(4, 7, '2020-04-12', TRUE), (4, 8, '2022-08-14', TRUE), (5, 9, '2023-01-05', TRUE),
(5, 10, '2023-09-01', TRUE), (6, 11, '2019-07-19', TRUE), (6, 12, '2023-04-22', TRUE),
(7, 13, '2018-10-10', TRUE), (8, 14, '2023-05-11', TRUE), (9, 15, '2022-12-01', TRUE);

INSERT INTO client (client_id, first_name, last_name, phone, email) VALUES
(1, 'Катерина', 'Бондаренко', '+380679876543', 'katya@gmail.com'),
(2, 'Михайло', 'Лисенко', '+380508765432', 'mishanya@ukr.net'),
(3, 'Ольга', 'Петрів', '+380637654321', 'olga.petriv@gmail.com'),
(4, 'Віктор', 'Гончар', '+380976543210', 'gonchar@meta.ua'),
(5, 'Світлана', 'Василенко', '+380935432109', 'svitlana@gmail.com'),
(6, 'Артем', 'Романюк', '+380674321098', 'artem.rom@gmail.com'),
(7, 'Наталія', 'Козак', '+380503210987', 'kozak.nat@ukr.net'),
(8, 'Олег', 'Павлюк', '+380632109876', 'oleg.pav@gmail.com'),
(9, 'Ірина', 'Марчук', '+380971098765', 'ira.march@gmail.com'),
(10, 'Богдан', 'Сидор', '+380930987654', 'bogdan.syd@gmail.com'),
(11, 'Юрій', 'Мельничук', '+380671122998', 'yuriy.m@gmail.com'),
(12, 'Анна', 'Дмитренко', '+380503344556', 'anna.dm@ukr.net');

INSERT INTO holiday_type (holiday_type_id, type_name, base_price) VALUES
(1, 'Дитячий день народження', 2500.00),
(2, 'Весільна церемонія', 7000.00),
(3, 'Випускний у садочку', 4000.00),
(4, 'Шкільний останній дзвоник', 5000.00),
(5, 'Новорічний ранок', 4500.00),
(6, 'Корпоративна вечірка', 10000.00),
(7, 'Відкриття магазину / промо', 6000.00),
(8, 'Вечірка-сюрприз', 3500.00),
(9, 'День народження компанії', 12000.00),
(10, 'Тематичний квест на природі', 3000.00);

INSERT INTO event (event_id, agency_id, client_id, holiday_type_id, event_date, duration_hours, address, total_cost, status) VALUES
(1, 1, 1, 1, '2026-06-10 14:00:00', 2.50, 'м. Львів, вул. Стрийська 45', 3000.00, 'Confirmed'),
(2, 2, 2, 2, '2026-06-15 16:00:00', 5.00, 'м. Київ, Ресторан "Прага"', 8500.00, 'Completed'),
(3, 3, 3, 3, '2026-06-20 10:00:00', 3.00, 'м. Одеса, Садочок №12', 4500.00, 'New'),
(4, 4, 4, 5, '2026-12-25 11:00:00', 2.00, 'м. Харків, Школа №5', 5000.00, 'Confirmed'),
(5, 5, 5, 1, '2026-07-01 15:00:00', 3.00, 'м. Дніпро, пр. Яворницького 20', 3500.00, 'New'),
(6, 6, 6, 7, '2026-07-05 12:00:00', 4.00, 'м. Київ, ТРЦ "Ocean Plaza"', 7000.00, 'Confirmed'),
(7, 7, 7, 10, '2026-07-10 13:00:00', 3.50, 'м. Львів, Парк ім. Франка', 3500.00, 'Confirmed'),
(8, 8, 8, 4, '2026-05-31 09:00:00', 4.00, 'м. Івано-Франківськ, Ліцей №1', 5500.00, 'Completed'),
(9, 9, 9, 8, '2026-07-15 18:00:00', 3.00, 'м. Тернопіль, Кафе "Файне"', 4000.00, 'New'),
(10, 10, 10, 6, '2026-07-20 19:00:00', 6.00, 'м. Запоріжжя, Готель "Хортиця"', 12000.00, 'Confirmed'),
(11, 1, 11, 1, '2026-07-22 15:00:00', 2.00, 'м. Львів, вул. Зелена 112', 2800.00, 'New'),
(12, 2, 12, 5, '2026-12-28 10:00:00', 3.00, 'м. Київ, Дитячий клуб "Зірочка"', 5200.00, 'Confirmed');

INSERT INTO event_animator (event_id, animator_id, individual_fee) VALUES
(1, 1, 1000.00), (1, 2, 900.00),
(2, 3, 2000.00), (2, 4, 1800.00), (2, 7, 2200.00),
(3, 5, 1200.00), (3, 6, 1100.00),
(4, 8, 1500.00), (4, 9, 1500.00),
(5, 10, 1000.00),
(6, 11, 2500.00), (6, 12, 2000.00),
(7, 1, 1200.00), (7, 3, 1300.00),
(8, 2, 1500.00), (8, 4, 1500.00);
