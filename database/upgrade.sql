-- Выполнить один раз после импорта database/tripmix_db.sql.
-- Подходит для MariaDB в составе XAMPP.

CREATE TABLE IF NOT EXISTS user_sessions (
    session_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    token_hash CHAR(64) NOT NULL UNIQUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME NOT NULL,
    CONSTRAINT fk_user_sessions_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS phone VARCHAR(25) NULL,
    ADD COLUMN IF NOT EXISTS city VARCHAR(80) NULL,
    ADD COLUMN IF NOT EXISTS travel_style VARCHAR(80) NULL,
    ADD COLUMN IF NOT EXISTS about VARCHAR(500) NULL;

ALTER TABLE activities
    ADD COLUMN IF NOT EXISTS opening_hours VARCHAR(150) NULL;

CREATE TABLE IF NOT EXISTS error_reports (
    report_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    message VARCHAR(1000) NOT NULL,
    resolved BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_error_reports_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
