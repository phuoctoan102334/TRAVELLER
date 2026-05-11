const { pool } = require('../configs/db');

exports.getAllTours = async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM tours ORDER BY id ASC');
        res.json({
            success: true,
            tours: rows.map(row => ({
                id: row.id,
                title: row.title,
                price: row.price.toString(),
                rating: row.rating,
                duration: row.duration,
                imagePath: row.image_path
            }))
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
};

exports.getAllTrips = async (req, res) => {
    try {
        const [rows] = await pool.query("SELECT * FROM trips WHERE status = 'finding' ORDER BY id ASC");
        res.json({
            success: true,
            trips: rows.map(row => ({
                id: row.id,
                title: 'Finding a guide',
                date: row.date,
                personName: row.user_name,
                from: row.user_from,
                location: row.location,
                imagePath: row.image_path,
                profileImagePath: row.user_avatar
            }))
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
};

exports.getAllExperiences = async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM experiences ORDER BY id ASC');
        res.json({
            success: true,
            experiences: rows.map(row => ({
                id: row.id,
                title: row.title,
                location: row.location,
                guideName: row.guide_name,
                likes: row.likes,
                imagePath: row.background_image,
                guideAvatar: row.guide_avatar
            }))
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
};

exports.getAllGuides = async (req, res) => {
    try {
        const [rows] = await pool.query("SELECT * FROM users WHERE role = 'guide' ORDER BY id ASC LIMIT 4");
        res.json({
            success: true,
            guides: rows.map(row => ({
                id: row.id,
                fullName: row.full_name,
                location: row.address,
                rating: 5,
                avatarUrl: row.avatar_url
            }))
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
};

exports.getAllNews = async (req, res) => {
    try {
        const [rows] = await pool.query("SELECT * FROM news ORDER BY id ASC");
        res.json({
            success: true,
            news: rows.map(row => ({
                id: row.id,
                title: row.title,
                date: row.date,
                imagePath: row.image_path
            }))
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: 'Server error' });
    }
};

exports.search = (req, res) => {
    res.json({
        success: true,
        tours: [],
        trips: []
    });
};
