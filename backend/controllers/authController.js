const { pool } = require('../configs/db');

exports.register = async (req, res) => {
    const { email, password, fullName, role, phone } = req.body;
    try {
        const [existing] = await pool.execute('SELECT * FROM users WHERE email = ?', [email]);
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: 'Email already exists' });
        }

        const [result] = await pool.execute(
            'INSERT INTO users (email, password, full_name, role, phone) VALUES (?, ?, ?, ?, ?)',
            [email, password, fullName, role || 'user', phone || null]
        );

        res.json({ 
            success: true, 
            message: 'Registration successful',
            id: result.insertId
        });
    } catch (err) {
        // Fixed: Tránh lộ thông tin cấu trúc DB theo Rule 11 & tiêu chuẩn bảo mật
        res.status(500).json({ success: false, error: 'Internal Server Error' });
        console.error(err);
    }
};

exports.login = async (req, res) => {
    const { email, password } = req.body;
    try {
        const [rows] = await pool.execute(
            'SELECT * FROM users WHERE email = ? AND password = ?',
            [email, password]
        );

        if (rows.length > 0) {
            const user = rows[0];
            res.json({
                success: true,
                user: {
                    id: user.id,
                    email: user.email,
                    fullName: user.full_name,
                    role: user.role,
                    avatarUrl: user.avatar_url,
                    phone: user.phone,
                    address: user.address
                }
            });
        } else {
            res.status(401).json({ success: false, message: 'Invalid credentials' });
        }
    } catch (err) {
        // Fixed: Tránh lộ thông tin cấu trúc DB theo Rule 11 & tiêu chuẩn bảo mật
        res.status(500).json({ success: false, error: 'Internal Server Error' });
        console.error(err);
    }
};

exports.updateProfile = async (req, res) => {
    let { id, fullName, phone, address, avatarUrl } = req.body;
    
    console.log('Update Profile Request:', { id, fullName, phone, address, avatarUrl });

    if (!id) {
        return res.status(400).json({ success: false, message: 'User ID is required' });
    }

    // If a file was uploaded, use its path as the new avatarUrl
    if (req.file) {
        avatarUrl = `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`;
    }

    try {
        // Senior Dev Fix: Use COALESCE(NULLIF(?, ''), field) to handle partial updates.
        // NULLIF converts empty strings to NULL, allowing COALESCE to keep the existing value.
        const [result] = await pool.execute(
            `UPDATE users SET 
                full_name = COALESCE(NULLIF(?, ''), full_name), 
                phone = COALESCE(NULLIF(?, ''), phone), 
                address = COALESCE(NULLIF(?, ''), address), 
                avatar_url = COALESCE(NULLIF(?, ''), avatar_url) 
            WHERE id = ?`,
            [fullName, phone, address, avatarUrl, id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'User not found' });
        }

        res.json({ 
            success: true, 
            message: 'Profile updated successfully',
            avatarUrl: avatarUrl 
        });
    } catch (err) {
        console.error('Update Profile Error:', err);
        res.status(500).json({ success: false, error: 'Internal Server Error' });
    }
};

exports.testDB = async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT NOW() as currentTime, DATABASE() as databaseName');
        res.json({ 
            success: true, 
            message: 'Database connection OK', 
            data: rows[0] 
        });
    } catch (err) {
        res.status(500).json({ success: false, error: 'Database connection failed' });
        console.error(err);
    }
};
