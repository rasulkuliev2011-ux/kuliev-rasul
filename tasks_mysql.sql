SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS conferences
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE conferences;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS requests;
DROP TABLE IF EXISTS payment_methods;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS room_types;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  user_id       INT AUTO_INCREMENT PRIMARY KEY,
  login         VARCHAR(50)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name     VARCHAR(150) NOT NULL,
  phone         VARCHAR(20)  NOT NULL,
  email         VARCHAR(100) NOT NULL,
  birth_date    DATE         NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE room_types (
  room_type_id   INT AUTO_INCREMENT PRIMARY KEY,
  room_type_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE rooms (
  room_id      INT AUTO_INCREMENT PRIMARY KEY,
  room_type_id INT          NOT NULL,
  room_name    VARCHAR(100) NOT NULL,
  people_count INT          NOT NULL DEFAULT 0,
  description  VARCHAR(255) NULL,
  CONSTRAINT fk_rooms_type
    FOREIGN KEY (room_type_id) REFERENCES room_types (room_type_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_rooms_people_count CHECK (people_count >= 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE payment_methods (
  payment_method_id   INT AUTO_INCREMENT PRIMARY KEY,
  payment_method_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE requests (
  request_id        INT AUTO_INCREMENT PRIMARY KEY,
  user_id           INT         NOT NULL,
  room_id           INT         NOT NULL,
  payment_method_id INT         NOT NULL,
  start_date        DATE        NOT NULL,
  status            ENUM('Новая', 'Мероприятие назначено', 'Завершено')
                                NOT NULL DEFAULT 'Новая',
  created_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
                                ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_requests_user
    FOREIGN KEY (user_id) REFERENCES users (user_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_requests_room
    FOREIGN KEY (room_id) REFERENCES rooms (room_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_requests_payment
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods (payment_method_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_requests_user (user_id),
  INDEX idx_requests_status (status),
  INDEX idx_requests_date (start_date)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE reviews (
  review_id   INT AUTO_INCREMENT PRIMARY KEY,
  request_id  INT      NOT NULL UNIQUE,
  rating      TINYINT UNSIGNED NULL,
  review_text TEXT     NOT NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reviews_request
    FOREIGN KEY (request_id) REFERENCES requests (request_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

INSERT INTO users (user_id, login, password_hash, full_name, phone, email, birth_date) VALUES
  (1, 'ivan2027',    SHA2('password1', 256), 'Иванов Иван Иванович',     '8(900)123-45-67', 'ivanov@example.ru',  '1990-01-01'),
  (2, 'petrova2027', SHA2('password2', 256), 'Петрова Анна Сергеевна',   '8(921)555-10-20', 'petrova@example.ru', '1980-01-01'),
  (3, 'kuliev2027',  SHA2('password3', 256), 'Кулиев Расул Русланович',  '8(928)777-30-40', 'kuliev@example.ru',  '2005-03-04');

INSERT INTO room_types (room_type_id, room_type_name) VALUES
  (1, 'Аудитория'),
  (2, 'Коворкинг'),
  (3, 'Кинозал');

INSERT INTO rooms (room_id, room_type_id, room_name, people_count, description) VALUES
  (1, 1, 'Аудитория «Волга»',          120, 'Большая аудитория с проектором и микрофонами'),
  (2, 1, 'Аудитория «Наука»',           80, 'Аудитория для секционных докладов'),
  (3, 2, 'Коворкинг «Точка кипения»',   40, 'Гибкое пространство для дискуссий и нетворкинга'),
  (4, 3, 'Кинозал «Премьер»',          200, 'Кинозал с большим экраном и сценой');

INSERT INTO payment_methods (payment_method_id, payment_method_name) VALUES
  (1, 'Очное посещение'),
  (2, 'Перевод по СБП');

INSERT INTO requests (request_id, user_id, room_id, payment_method_id, start_date, status, created_at, updated_at) VALUES
  (1001, 1, 1, 1, '2027-01-20', 'Новая',                   '2026-12-18 09:15:00', '2026-12-18 09:15:00'),
  (1002, 2, 3, 2, '2027-02-05', 'Мероприятие назначено',   '2026-12-17 14:30:00', '2026-12-17 16:00:00'),
  (1003, 1, 4, 1, '2026-12-10', 'Завершено',               '2026-12-01 12:00:00', '2026-12-11 18:00:00'),
  (1004, 3, 2, 2, '2027-03-15', 'Завершено',               '2026-12-10 10:00:00', '2026-12-12 09:00:00');

INSERT INTO reviews (request_id, rating, review_text, created_at) VALUES
  (1003, 5, 'Отличная организация мероприятия: удобный зал, понятная регистрация и качественная звуковая аппаратура.', '2026-12-11 18:10:00'),
  (1004, 4, 'Хорошая аудитория, всё прошло по расписанию. Не хватило немного свободных мест у входа.', '2026-12-12 09:15:00');

SELECT * FROM users;

SELECT full_name, email
FROM users
WHERE email LIKE '%@example.ru';

SELECT room_type_name
FROM room_types
ORDER BY room_type_name ASC;

SELECT room_name, people_count
FROM rooms
ORDER BY people_count DESC, room_name ASC
LIMIT 2;

SELECT full_name, birth_date
FROM users
WHERE YEAR(birth_date) > 1985
ORDER BY birth_date ASC;

SELECT rt.room_type_name, COUNT(r.room_id) AS rooms_count
FROM room_types rt
LEFT JOIN rooms r ON r.room_type_id = rt.room_type_id
GROUP BY rt.room_type_id, rt.room_type_name
ORDER BY rt.room_type_name ASC;

SELECT
  rq.request_id,
  u.full_name,
  rt.room_type_name,
  rq.status
FROM requests rq
JOIN users u ON u.user_id = rq.user_id
JOIN rooms r ON r.room_id = rq.room_id
JOIN room_types rt ON rt.room_type_id = r.room_type_id
ORDER BY rq.request_id ASC;

SELECT status, COUNT(*) AS requests_count
FROM requests
GROUP BY status
ORDER BY requests_count DESC;

SELECT DISTINCT
  u.full_name,
  pm.payment_method_name
FROM users u
JOIN requests rq ON rq.user_id = u.user_id
JOIN payment_methods pm ON pm.payment_method_id = rq.payment_method_id
ORDER BY u.full_name ASC;

SELECT
  u.full_name,
  COUNT(rq.request_id) AS total_requests,
  SUM(rq.status = 'Завершено') AS completed_requests,
  MIN(DATE(rq.created_at)) AS first_request_date,
  MAX(DATE(rq.created_at)) AS last_request_date
FROM users u
JOIN requests rq ON rq.user_id = u.user_id
GROUP BY u.user_id, u.full_name
HAVING SUM(rq.status = 'Завершено') > 0
ORDER BY total_requests DESC, u.full_name ASC;
