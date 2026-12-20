-- Membuat database dan user khusus satu servis
-- {{SERVICE}} diganti nama servis dengan huruf kecil, misalnya auth
-- {{PASSWORD}} diganti dari environment variable DB_PASSWORD_<SERVICE> saat provisioning, tidak ditulis di repository
CREATE DATABASE IF NOT EXISTS {{SERVICE}}_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '{{SERVICE}}_svc'@'localhost' IDENTIFIED BY '{{PASSWORD}}';
CREATE USER IF NOT EXISTS '{{SERVICE}}_svc'@'127.0.0.1' IDENTIFIED BY '{{PASSWORD}}';
GRANT ALL PRIVILEGES ON {{SERVICE}}_db.* TO '{{SERVICE}}_svc'@'localhost';
GRANT ALL PRIVILEGES ON {{SERVICE}}_db.* TO '{{SERVICE}}_svc'@'127.0.0.1';
FLUSH PRIVILEGES;