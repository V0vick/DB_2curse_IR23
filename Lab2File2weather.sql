-- =====================================================================
-- ЧАСТИНА 2. СТВОРЕННЯ БАЗИ ДАНИХ AccuWeather_DB ТА 10 ЗАПИТІВ
-- =====================================================================

DROP DATABASE IF EXISTS AccuWeather_DB;
CREATE DATABASE AccuWeather_DB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE AccuWeather_DB;

-- 1. Довідник країн
CREATE TABLE Country (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Довідник міст
CREATE TABLE City (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    latitude DECIMAL(8,5),
    longitude DECIMAL(8,5),
    CONSTRAINT fk_city_country FOREIGN KEY (country_id) REFERENCES Country(country_id)
);

-- 3. Довідник погодних умов
CREATE TABLE WeatherCondition (
    condition_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- 4. Фактичні спостереження за погодою
CREATE TABLE WeatherObservation (
    observation_id INT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    observation_time DATETIME NOT NULL,
    temperature_c DECIMAL(4,1) NOT NULL,
    humidity_pct TINYINT UNSIGNED NOT NULL,
    wind_speed_ms DECIMAL(4,1) NOT NULL,
    water_temperature_c DECIMAL(4,1) NULL,
    condition_id INT NOT NULL,
    CONSTRAINT fk_obs_city FOREIGN KEY (city_id) REFERENCES City(city_id),
    CONSTRAINT fk_obs_cond FOREIGN KEY (condition_id) REFERENCES WeatherCondition(condition_id)
);

-- 5. Прогноз погоди
CREATE TABLE Forecast (
    forecast_id INT AUTO_INCREMENT PRIMARY KEY,
    city_id INT NOT NULL,
    forecast_date DATE NOT NULL,
    temp_min_c DECIMAL(4,1) NOT NULL,
    temp_max_c DECIMAL(4,1) NOT NULL,
    precipitation_prob_pct TINYINT UNSIGNED NOT NULL,
    condition_id INT NOT NULL,
    CONSTRAINT fk_fc_city FOREIGN KEY (city_id) REFERENCES City(city_id),
    CONSTRAINT fk_fc_cond FOREIGN KEY (condition_id) REFERENCES WeatherCondition(condition_id)
);

-- 6. Користувачі та улюблені міста
CREATE TABLE AppUser (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE FavoriteCity (
    user_id INT NOT NULL,
    city_id INT NOT NULL,
    PRIMARY KEY (user_id, city_id),
    CONSTRAINT fk_fav_user FOREIGN KEY (user_id) REFERENCES AppUser(user_id),
    CONSTRAINT fk_fav_city FOREIGN KEY (city_id) REFERENCES City(city_id)
);

-- =====================================================================
-- НАПОВНЕННЯ БАЗИ ДАНИХ ТЕСТОВИМИ ДАНИМИ
-- =====================================================================

INSERT INTO Country (name) VALUES ('Україна'), ('Польща'), ('Німеччина');

INSERT INTO City (country_id, name, latitude, longitude) VALUES
(1, 'Львів', 49.83968, 24.02972),
(1, 'Київ', 50.45010, 30.52340),
(1, 'Одеса', 46.48253, 30.72331),
(2, 'Варшава', 52.22968, 21.01223),
(3, 'Берлін', 52.52001, 13.40495);

INSERT INTO WeatherCondition (name, description) VALUES
('Сонячно', 'Ясне небо без опадів'),
('Хмарно', 'Суцільна хмарність'),
('Дощ', 'Помірні опади у вигляді дощу'),
('Сніг', 'Снігопад'),
('Туман', 'Обмежена видимість');

INSERT INTO WeatherObservation (city_id, observation_time, temperature_c, humidity_pct, wind_speed_ms, water_temperature_c, condition_id) VALUES
(1, '2026-10-05 12:00:00', 14.5, 65, 3.2, NULL, 1),
(1, '2026-10-18 12:00:00', 9.0, 82, 4.5, NULL, 3),
(2, '2026-10-10 15:00:00', 16.0, 58, 2.8, NULL, 1),
(3, '2026-10-12 14:00:00', 19.5, 70, 5.1, 17.5, 2),
(4, '2026-10-20 10:00:00', 8.5, 88, 6.0, NULL, 3),
(5, '2026-11-02 09:00:00', 5.0, 90, 4.0, NULL, 5);

INSERT INTO Forecast (city_id, forecast_date, temp_min_c, temp_max_c, precipitation_prob_pct, condition_id) VALUES
(1, '2026-11-14', 2.0, 7.5, 60, 3),
(1, '2026-11-15', 0.5, 5.0, 20, 2),
(2, '2026-11-14', 1.0, 6.0, 10, 1),
(3, '2026-11-14', 6.0, 11.5, 40, 2),
(4, '2026-11-14', -1.0, 4.0, 80, 4);

INSERT INTO AppUser (username, email) VALUES
('taras_lviv', 'taras@example.com'),
('olena_kyiv', 'olena@example.com');

INSERT INTO FavoriteCity (user_id, city_id) VALUES (1, 1), (1, 3), (2, 2), (2, 4);

-- =====================================================================
-- 10 АНАЛІТИЧНИХ ЗАПИТІВ ДО БАЗИ ДАНИХ AccuWeather_DB
-- =====================================================================

-- Запит 1. Список усіх міст із назвою їхньої країни, відсортований за країною та містом
SELECT co.name AS country, c.name AS city, c.latitude, c.longitude
FROM City c
JOIN Country co ON co.country_id = c.country_id
ORDER BY co.name, c.name;

-- Запит 2. Усі фактичні спостереження погоди з назвою міста та описом погодних умов
SELECT c.name AS city, o.observation_time, o.temperature_c, o.humidity_pct, wc.name AS weather_condition
FROM WeatherObservation o
JOIN City c ON c.city_id = o.city_id
JOIN WeatherCondition wc ON wc.condition_id = o.condition_id
ORDER BY o.observation_time DESC;

-- Запит 3. Середня температура повітря за жовтень 2026 року для кожного міста
SELECT c.name AS city, ROUND(AVG(o.temperature_c), 2) AS avg_temp_october_2026
FROM WeatherObservation o
JOIN City c ON c.city_id = o.city_id
WHERE o.observation_time >= '2026-10-01'
  AND o.observation_time < '2026-11-01'
GROUP BY c.city_id, c.name;

-- Запит 4. Міста, де зафіксована температура води (прибережні спостереження)
SELECT c.name AS city, o.observation_time, o.temperature_c AS air_temp, o.water_temperature_c AS water_temp
FROM WeatherObservation o
JOIN City c ON c.city_id = o.city_id
WHERE o.water_temperature_c IS NOT NULL;

-- Запит 5. Прогноз погоди на найближчі дні з імовірністю опадів понад 50%
SELECT c.name AS city, f.forecast_date, f.temp_min_c, f.temp_max_c, f.precipitation_prob_pct, wc.name AS expected_weather
FROM Forecast f
JOIN City c ON c.city_id = f.city_id
JOIN WeatherCondition wc ON wc.condition_id = f.condition_id
WHERE f.precipitation_prob_pct > 50
ORDER BY f.precipitation_prob_pct DESC;

-- Запит 6. Кількість прогнозів для кожного міста (з використанням GROUP BY та HAVING)
SELECT c.name AS city, COUNT(f.forecast_id) AS forecasts_count
FROM City c
JOIN Forecast f ON f.city_id = c.city_id
GROUP BY c.city_id, c.name
HAVING COUNT(f.forecast_id) >= 1;

-- Запит 7. Міста з максимальною зафіксованою температурою повітря за весь час спостережень
SELECT c.name AS city, o.observation_time, o.temperature_c
FROM WeatherObservation o
JOIN City c ON c.city_id = o.city_id
WHERE o.temperature_c = (SELECT MAX(temperature_c) FROM WeatherObservation);

-- Запит 8. Улюблені міста кожного користувача
SELECT u.username, c.name AS favorite_city, co.name AS country
FROM AppUser u
JOIN FavoriteCity fc ON fc.user_id = u.user_id
JOIN City c ON c.city_id = fc.city_id
JOIN Country co ON co.country_id = c.country_id
ORDER BY u.username;

-- Запит 9. Класифікація температурного режиму в прогнозах за допомогою оператора CASE
SELECT c.name AS city,
       f.forecast_date,
       f.temp_max_c,
       CASE
           WHEN f.temp_max_c < 0 THEN 'Морозно'
           WHEN f.temp_max_c BETWEEN 0 AND 10 THEN 'Прохолодно'
           ELSE 'Тепло'
       END AS weather_feeling
FROM Forecast f
JOIN City c ON c.city_id = f.city_id;

-- Запит 10. Об'єднання міст, де спостерігався дощ або сніг (використання UNION)
SELECT DISTINCT c.name AS city, 'Дощ' AS precipitation_type
FROM WeatherObservation o
JOIN City c ON c.city_id = o.city_id
JOIN WeatherCondition wc ON wc.condition_id = o.condition_id
WHERE wc.name = 'Дощ'
UNION
SELECT DISTINCT c.name AS city, 'Сніг' AS precipitation_type
FROM Forecast f
JOIN City c ON c.city_id = f.city_id
JOIN WeatherCondition wc ON wc.condition_id = f.condition_id
WHERE wc.name = 'Сніг';