const { pool } = require('../configs/db');

exports.uploadMedia = async (req, res) => {
    if (!req.file) {
        return res.status(400).json({ success: false, message: 'No file uploaded' });
    }

    const mediaUrl = `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`;
    res.json({ success: true, mediaUrl });
};

exports.getRooms = async (req, res) => {
    const { userId } = req.params;
    console.log(`[ChatController] Fetching rooms for user: ${userId}`);
    try {
        // 1. Lấy tất cả các phòng mà user tham gia
        const [roomRows] = await pool.query(
            `SELECT r.id, r.name as roomName, r.type, 
             m.message_text as lastMessage,
             m.created_at as lastTime
             FROM rooms r
             JOIN room_members rm ON r.id = rm.room_id
             LEFT JOIN (
                SELECT m1.room_id, m1.message_text, m1.created_at
                FROM messages m1
                WHERE m1.id = (SELECT MAX(id) FROM messages m2 WHERE m2.room_id = m1.room_id)
             ) m ON r.id = m.room_id
             WHERE rm.user_id = ?`,
            [userId]
        );

        // 2. Lấy tất cả lịch sử chat legacy (1-1 không có room_id)
        const [legacyRows] = await pool.query(
            `SELECT 
                CASE WHEN sender_id = ? THEN receiver_id ELSE sender_id END as otherUserId,
                message_text as lastMessage,
                created_at as lastTime
             FROM messages 
             WHERE room_id IS NULL AND (sender_id = ? OR receiver_id = ?)
             AND id IN (
                 SELECT MAX(id) FROM messages 
                 WHERE room_id IS NULL 
                 GROUP BY CASE WHEN sender_id = ? THEN receiver_id ELSE sender_id END
             )`,
            [userId, userId, userId, userId]
        );

        // 3. Lấy tất cả bạn bè đã kết bạn
        const [friendRows] = await pool.query(
            `SELECT u.id as otherUserId, u.full_name, u.avatar_url
             FROM users u
             JOIN friendships f ON (u.id = f.user_id1 OR u.id = f.user_id2)
             WHERE (f.user_id1 = ? OR f.user_id2 = ?) 
               AND f.status = 'accepted' 
               AND u.id != ?`,
            [userId, userId, userId]
        );

        console.log(`[ChatController] Found: ${roomRows.length} rooms, ${legacyRows.length} legacy, ${friendRows.length} friends`);

        // Xử lý Map và Lọc trùng bằng Javascript
        const results = [];
        const seenUserIds = new Set();

        // Ưu tiên 1: Các phòng chat/nhóm chính thức
        for (const row of roomRows) {
            let name = row.roomName;
            let avatarUrl = null;
            let otherUserId = null;

            if (row.type === 'private') {
                const [members] = await pool.query(
                    'SELECT u.full_name, u.avatar_url, u.id FROM room_members rm JOIN users u ON rm.user_id = u.id WHERE rm.room_id = ? AND rm.user_id != ?',
                    [row.id, userId]
                );
                if (members.length > 0) {
                    name = members[0].full_name;
                    avatarUrl = members[0].avatar_url;
                    otherUserId = members[0].id;
                    seenUserIds.add(otherUserId.toString());
                }
            }

            results.push({
                id: row.id,
                name: name || 'Group Chat',
                avatarUrl: avatarUrl,
                type: row.type,
                lastMessage: row.lastMessage,
                lastTime: row.lastTime,
                otherUserId: otherUserId
            });
        }

        // Ưu tiên 2: Chat legacy (nếu user đó chưa có trong rooms)
        for (const row of legacyRows) {
            if (!seenUserIds.has(row.otherUserId.toString())) {
                const [user] = await pool.query('SELECT full_name, avatar_url FROM users WHERE id = ?', [row.otherUserId]);
                results.push({
                    id: row.otherUserId, // Dùng ID người kia làm fallback
                    name: user[0]?.full_name || 'User',
                    avatarUrl: user[0]?.avatar_url,
                    type: 'private',
                    lastMessage: row.lastMessage,
                    lastTime: row.lastTime,
                    otherUserId: row.otherUserId
                });
                seenUserIds.add(row.otherUserId.toString());
            }
        }

        // Ưu tiên 3: Bạn bè chưa bao giờ chat (nếu chưa có trong cả 2 loại trên)
        for (const row of friendRows) {
            if (!seenUserIds.has(row.otherUserId.toString())) {
                results.push({
                    id: row.otherUserId,
                    name: row.full_name,
                    avatarUrl: row.avatar_url,
                    type: 'private',
                    lastMessage: null,
                    lastTime: null,
                    otherUserId: row.otherUserId
                });
                seenUserIds.add(row.otherUserId.toString());
            }
        }

        // Sắp xếp theo tin nhắn mới nhất
        results.sort((a, b) => {
            if (a.lastTime && b.lastTime) return new Date(b.lastTime) - new Date(a.lastTime);
            if (a.lastTime) return -1;
            if (b.lastTime) return 1;
            return 0;
        });

        res.json({ success: true, rooms: results });
    } catch (err) {
        console.error('Error fetching rooms:', err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};

exports.getChatHistory = async (req, res) => {
    const { userId, otherId } = req.params; // otherId can be a room ID if prefixed/determined
    
    try {
        // Check if otherId is actually a Room ID (Determined by context or client)
        // For simplicity, let's assume we fetch by Room ID if possible
        const [roomRows] = await pool.query(
            'SELECT room_id FROM room_members WHERE (user_id = ? AND room_id = ?) OR (room_id = ?)',
            [userId, otherId, otherId]
        );

        let query = '';
        let params = [];

        if (roomRows.length > 0) {
            // It's a room
            query = `SELECT m.*, u.full_name as senderName FROM messages m 
                     JOIN users u ON m.sender_id = u.id
                     WHERE m.room_id = ? 
                     ORDER BY m.created_at ASC`;
            params = [otherId];
        } else {
            // Fallback to 1-1 logic
            query = `SELECT m.*, u.full_name as senderName FROM messages m 
                     JOIN users u ON m.sender_id = u.id
                     WHERE (m.sender_id = ? AND m.receiver_id = ?) 
                        OR (m.sender_id = ? AND m.receiver_id = ?) 
                     ORDER BY m.created_at ASC`;
            params = [userId, otherId, otherId, userId];
        }

        const [rows] = await pool.query(query, params);
        
        const messages = rows.map(row => ({
            id: row.id,
            roomId: row.room_id,
            senderId: row.sender_id,
            senderName: row.senderName,
            receiverId: row.receiver_id,
            text: row.message_text,
            mediaUrl: row.media_url,
            type: row.message_type,
            status: row.status,
            timestamp: row.created_at
        }));
        
        res.json({ success: true, messages });
    } catch (err) {
        console.error('Error fetching chat history:', err);
        res.status(500).json({ success: false, message: 'Internal Server Error' });
    }
};
