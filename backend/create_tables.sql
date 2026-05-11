-- 0. dự án chạy bằng xampp và sử dụng phpmyadmin để quản lý database.
-- 1. Tạo Database (nếu chưa có)
CREATE DATABASE IF NOT EXISTS appphone CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE appphone;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) DEFAULT 'user',
    phone VARCHAR(20),
    address TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    type ENUM('private', 'group') DEFAULT 'private',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE room_members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY (room_id, user_id)
) ENGINE=InnoDB;

CREATE TABLE messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT,
    sender_id INT NOT NULL,
    receiver_id INT,
    message_text TEXT,
    media_url TEXT,
    message_type ENUM('text', 'image', 'audio', 'file') DEFAULT 'text',
    status ENUM('sending', 'sent', 'delivered', 'seen', 'error') DEFAULT 'sent',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE friendships (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id1 INT NOT NULL,
    user_id2 INT NOT NULL,
    status ENUM('pending', 'accepted', 'declined') DEFAULT 'pending',
    action_user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY (user_id1, user_id2),
    FOREIGN KEY (user_id1) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id2) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- BẢNG MỚI THEO YÊU CẦU
CREATE TABLE tours (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    rating FLOAT DEFAULT 5.0,
    duration VARCHAR(50),
    image_path TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE trips (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_name VARCHAR(255),
    user_from VARCHAR(255),
    user_avatar TEXT,
    date VARCHAR(50),
    location VARCHAR(255),
    status ENUM('finding', 'bidding', 'accepted') DEFAULT 'finding',
    image_path TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE experiences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255),
    location VARCHAR(255),
    guide_name VARCHAR(255),
    guide_avatar TEXT,
    background_image TEXT,
    likes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE news (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255),
    date VARCHAR(50),
    image_path TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    message TEXT,
    time_str VARCHAR(50),
    avatar_url TEXT,
    badge_icon VARCHAR(50),
    badge_color VARCHAR(20),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. THÊM DỮ LIỆU MẪU 
INSERT INTO users (email, password, full_name, role, phone, address, avatar_url) VALUES 
('admin@example.com', '123123', 'System Admin', 'admin', '0123456789', 'Hanoi, Vietnam', 'https://i.pravatar.cc/150?img=1'),
('guide@example.com', '123123', 'Tuan Tran', 'guide', '0987654321', 'Danang, Vietnam', 'assets/images/Tuan Tran 1.png'),
('user@example.com', '123123', 'Yoo Jin', 'user', '0555666777', 'Seoul, Korea', 'assets/images/yoojin.png'),
('emmy@example.com', '123123', 'Emmy', 'guide', '0987654322', 'Hanoi, Vietnam', 'assets/images/Emmy 1.png'),
('linh@example.com', '123123', 'Linh Hana', 'guide', '0987654323', 'Danang, Vietnam', 'assets/images/Linh Hana.png'),
('khai@example.com', '123123', 'Khai Ho', 'guide', '0987654324', 'HCM, Vietnam', 'assets/images/Khai Ho.png');

INSERT INTO tours (title, duration, price, rating, image_path) VALUES
('Danang - Ba Na - Hoi An', '3 days', 400.00, 5.0, 'assets/images/sunrise.png'),
('Melbourne - Sydney', '3 days', 600.00, 4.8, 'assets/images/sydney.png'),
('Hanoi - Ha Long Bay', '3 days', 300.00, 4.9, 'assets/images/halongbay.png');

INSERT INTO trips (user_name, user_from, date, location, user_avatar, image_path, status) VALUES
('Yoo Jin', 'Seoul, Korea', 'Jan 30, 2020', 'Danang, Vietnam', 'assets/images/yoojin.png', 'assets/images/yoojin.png', 'finding'),
('Jon Mark', 'Spain', 'Jan 30, 2020', 'Danang, Vietnam', 'assets/images/jonmark.png', 'assets/images/jonmark.png', 'finding'),
('Lynd Nguyen', 'US', 'Jan 30, 2020', 'Danang, Vietnam', 'assets/images/lynd nguyen.png', 'assets/images/lynd nguyen.png', 'finding'),
('Patrick', 'Italy', 'Jan 30, 2020', 'Danang, Vietnam', 'assets/images/patrick.png', 'assets/images/patrick.png', 'finding');

INSERT INTO experiences (title, location, guide_name, guide_avatar, background_image, likes) VALUES
('2 Hour Bicycle Tour exploring Hoian', 'Hoian, Vietnam', 'Tuan Tran', 'assets/images/Tuan Tran 1.png', 'assets/images/hoian 1.png', 234),
('1 day at Bana Hill', 'Bana, Vietnam', 'Linh Hana', 'assets/images/Linh Hana.png', 'assets/images/hoian 2.png', 124);

INSERT INTO news (title, date, image_path) VALUES
('New destination in Danang City', 'Feb 5, 2020', 'assets/images/cungvanhoathieunhi-danang-vntrip 1.png'),
('Visit Korea For This Holiday', 'Jan 28, 2020', 'assets/images/korean.png'),
('$1 Flight Ticket', 'Feb 5, 2020', 'assets/images/afternoon-plane.png');

INSERT INTO notifications (user_id, message, time_str, avatar_url, badge_icon, badge_color) VALUES
(3, 'Yoo Jin chose you for the trip in Danang, Vietnam on Jan 20, 2020', 'Jan 16', 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=200&auto=format&fit=crop', 'Icons.person', '0xFFFFC107'),
(3, 'Yoo Jin paid upfront 50% for the trip in Danang, Vietnam on Jan 20, 2020. You can start the trip as scheduled.', 'Jan 16', 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=200&auto=format&fit=crop', 'Icons.attach_money', '0xFF4CAF50'),
(3, 'Yoo Jin left a review for you', 'Jan 24', 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=200&auto=format&fit=crop', 'Icons.rate_review', '0xFF2196F3');
