require('dotenv').config();
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const { checkConnection, pool } = require('./configs/db');
const authRoutes = require('./routes/authRoutes');
const tourRoutes = require('./routes/tourRoutes');
const chatRoutes = require('./routes/chatRoutes');
const friendRoutes = require('./routes/friendRoutes');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST"]
    }
});

// Middleware
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static('uploads'));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/tour', tourRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/friend', friendRoutes);

// Socket.io logic
const users = new Map(); // Store online users: userId -> socketId

io.on('connection', (socket) => {
    console.log(`New client connected: ${socket.id}`);

    socket.on('join', async (userId) => {
        users.set(userId.toString(), socket.id);
        console.log(`User ${userId} joined with socket ${socket.id}`);
        
        try {
            // Tự động tham gia tất cả các phòng (rooms) mà user này là thành viên
            const [rooms] = await pool.query(
                'SELECT room_id FROM room_members WHERE user_id = ?',
                [userId]
            );
            rooms.forEach(row => {
                socket.join(`room_${row.room_id}`);
                console.log(`User ${userId} auto-joined room_${row.room_id}`);
            });
        } catch (err) {
            console.error('Error auto-joining rooms:', err);
        }
    });

    socket.on('send_message', async (data) => {
        const { senderId, receiverId, roomId, text, type, tempId, mediaUrl } = data;
        
        try {
            // 1. Lấy thông tin người gửi để gửi kèm (tên, avatar)
            const [senderRows] = await pool.query('SELECT full_name, avatar_url FROM users WHERE id = ?', [senderId]);
            const senderName = senderRows[0]?.full_name || 'User';

            // 2. Save to Database
            const [result] = await pool.query(
                'INSERT INTO messages (room_id, sender_id, receiver_id, message_text, message_type, media_url) VALUES (?, ?, ?, ?, ?, ?)',
                [roomId || null, senderId, receiverId || null, text, type || 'text', mediaUrl || null]
            );
            
            const newMessage = {
                id: result.insertId,
                roomId,
                senderId,
                senderName,
                receiverId,
                text,
                mediaUrl: mediaUrl || null,
                type: type || 'text',
                timestamp: new Date().toISOString(),
                status: 'sent',
                tempId
            };

            // 3. Emit to Room or Receiver
            if (roomId) {
                // Broadcast to others in the room
                socket.to(`room_${roomId}`).emit('receive_message', newMessage);
            } else if (receiverId) {
                const receiverSocketId = users.get(receiverId.toString());
                if (receiverSocketId) {
                    io.to(receiverSocketId).emit('receive_message', newMessage);
                }
            }

            // 4. Confirm to sender
            socket.emit('message_sent', newMessage);
            
        } catch (err) {
            console.error('Error saving message:', err);
            socket.emit('error', { message: 'Failed to send message', tempId });
        }
    });

    socket.on('create_group', async (data) => {
        const { name, memberIds, creatorId } = data;
        try {
            // 1. Create Room
            const [roomResult] = await pool.query(
                'INSERT INTO rooms (name, type) VALUES (?, "group")',
                [name]
            );
            const roomId = roomResult.insertId;

            // 2. Add Members
            const allMembers = [...new Set([...memberIds, creatorId])];
            for (const userId of allMembers) {
                await pool.query(
                    'INSERT INTO room_members (room_id, user_id) VALUES (?, ?)',
                    [roomId, userId]
                );
                
                // 3. Join socket to room if online
                const userSocketId = users.get(userId.toString());
                if (userSocketId) {
                    const userSocket = io.sockets.sockets.get(userSocketId);
                    if (userSocket) {
                        userSocket.join(`room_${roomId}`);
                        userSocket.emit('group_created', { roomId, name, creatorId });
                    }
                }
            }
        } catch (err) {
            console.error('Error creating group:', err);
        }
    });

    socket.on('add_group_members', async (data) => {
        const { roomId, userIds } = data;
        try {
            for (const userId of userIds) {
                await pool.query(
                    'INSERT INTO room_members (room_id, user_id) VALUES (?, ?)',
                    [roomId, userId]
                );
                const userSocketId = users.get(userId.toString());
                if (userSocketId) {
                    const userSocket = io.sockets.sockets.get(userSocketId);
                    if (userSocket) {
                        userSocket.join(`room_${roomId}`);
                        userSocket.emit('added_to_group', { roomId });
                    }
                }
            }
            io.to(`room_${roomId}`).emit('members_added', { roomId, userIds });
        } catch (err) {
            console.error('Error adding members:', err);
        }
    });

    socket.on('rename_group', async (data) => {
        const { roomId, newName } = data;
        try {
            await pool.query('UPDATE rooms SET name = ? WHERE id = ?', [newName, roomId]);
            io.to(`room_${roomId}`).emit('group_renamed', { roomId, newName });
        } catch (err) {
            console.error('Error renaming group:', err);
        }
    });

    socket.on('disconnect', () => {
        for (let [userId, socketId] of users.entries()) {
            if (socketId === socket.id) {
                users.delete(userId);
                break;
            }
        }
        console.log(`Client disconnected: ${socket.id}`);
    });
});

// Database connection check
checkConnection();

const PORT = process.env.PORT || 3000;
server.listen(PORT, '0.0.0.0', () => {
    console.log(`--------------------------------------------------`);
    console.log(`🚀 Server + Socket.io running at http://localhost:${PORT}`);
    console.log(`--------------------------------------------------`);
});
