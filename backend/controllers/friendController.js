const { pool } = require('../configs/db');

// Tìm kiếm người dùng bằng email, số điện thoại hoặc tên
exports.searchUser = async (req, res) => {
    let { query, currentUserId } = req.body;
    
    if (!query || !currentUserId) {
        return res.status(400).json({ success: false, message: 'Query and currentUserId are required' });
    }

    query = query.trim().toLowerCase();
    const searchQuery = `%${query}%`;

    try {
        // Sử dụng LIKE để tìm kiếm mờ và bao gồm cả full_name
        const [users] = await pool.execute(
            `SELECT id, email, full_name, avatar_url, phone 
             FROM users 
             WHERE (LOWER(email) LIKE ? OR phone LIKE ? OR LOWER(full_name) LIKE ?)`,
            [searchQuery, searchQuery, searchQuery]
        );

        if (users.length === 0) {
            return res.json({ success: true, user: null });
        }

        const targetUser = users[0];

        // Nếu tìm thấy chính mình
        if (targetUser.id == currentUserId) {
            return res.json({ 
                success: true, 
                user: {
                    ...targetUser,
                    friendshipStatus: 'self'
                } 
            });
        }

        // Kiểm tra trạng thái quan hệ hiện tại
        const [friendship] = await pool.execute(
            `SELECT * FROM friendships 
             WHERE (user_id1 = ? AND user_id2 = ?) OR (user_id1 = ? AND user_id2 = ?)`,
            [currentUserId, targetUser.id, targetUser.id, currentUserId]
        );

        res.json({ 
            success: true, 
            user: {
                ...targetUser,
                friendshipStatus: friendship.length > 0 ? friendship[0].status : 'none',
                isActionUser: friendship.length > 0 ? friendship[0].action_user_id == currentUserId : false
            } 
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};

// Gửi yêu cầu kết bạn
exports.sendRequest = async (req, res) => {
    const { senderId, receiverId } = req.body;
    const user1 = Math.min(senderId, receiverId);
    const user2 = Math.max(senderId, receiverId);

    try {
        await pool.execute(
            `INSERT INTO friendships (user_id1, user_id2, status, action_user_id) 
             VALUES (?, ?, 'pending', ?) 
             ON DUPLICATE KEY UPDATE status = 'pending', action_user_id = ?`,
            [user1, user2, senderId, senderId]
        );
        res.json({ success: true, message: 'Request sent' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};

// Chấp nhận yêu cầu kết bạn
exports.acceptRequest = async (req, res) => {
    const { userId, friendId } = req.body;
    const user1 = Math.min(userId, friendId);
    const user2 = Math.max(userId, friendId);

    try {
        await pool.execute(
            `UPDATE friendships SET status = 'accepted', action_user_id = ? 
             WHERE user_id1 = ? AND user_id2 = ?`,
            [userId, user1, user2]
        );
        res.json({ success: true, message: 'Friendship accepted' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};

// Lấy danh sách bạn bè đã chấp nhận
exports.getFriends = async (req, res) => {
    const { userId } = req.params;
    try {
        const [rows] = await pool.execute(
            `SELECT u.id, u.email, u.full_name, u.avatar_url 
             FROM users u
             JOIN friendships f ON (u.id = f.user_id1 OR u.id = f.user_id2)
             WHERE (f.user_id1 = ? OR f.user_id2 = ?) AND f.status = 'accepted' AND u.id != ?`,
            [userId, userId, userId]
        );
        res.json({ success: true, friends: rows });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};

// Lấy danh sách yêu cầu kết bạn đang chờ (người khác gửi cho mình)
exports.getPendingRequests = async (req, res) => {
    const { userId } = req.params;
    try {
        const [rows] = await pool.execute(
            `SELECT u.id, u.email, u.full_name, u.avatar_url 
             FROM users u
             JOIN friendships f ON (u.id = f.user_id1 OR u.id = f.user_id2)
             WHERE (f.user_id1 = ? OR f.user_id2 = ?) 
               AND f.status = 'pending' 
               AND f.action_user_id != ? 
               AND u.id != ?`,
            [userId, userId, userId, userId]
        );
        res.json({ success: true, requests: rows });
    } catch (err) {
        console.error(err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};
