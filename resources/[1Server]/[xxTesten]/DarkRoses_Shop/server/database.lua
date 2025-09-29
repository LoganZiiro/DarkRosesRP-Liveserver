local Database = {}

function Database:Prepare()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS darkroses_shops (
        id INT AUTO_INCREMENT PRIMARY KEY,
        shop_id VARCHAR(64) NOT NULL UNIQUE,
        data LONGTEXT NOT NULL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )]])

    MySQL.query.await([[CREATE TABLE IF NOT EXISTS darkroses_shop_transactions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        shop_id VARCHAR(64) NOT NULL,
        buyer_identifier VARCHAR(64),
        buyer_name VARCHAR(64),
        item VARCHAR(64),
        price INT NOT NULL,
        quantity INT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )]])

    MySQL.query.await([[CREATE TABLE IF NOT EXISTS darkroses_shop_logs (
        id INT AUTO_INCREMENT PRIMARY KEY,
        shop_id VARCHAR(64) NOT NULL,
        actor_identifier VARCHAR(64),
        actor_name VARCHAR(64),
        action VARCHAR(64) NOT NULL,
        payload LONGTEXT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )]])
end

return Database

