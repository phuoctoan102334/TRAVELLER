const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const chatController = require('../controllers/chatController');

// Multer config for chat uploads
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, 'uploads/');
    },
    filename: (req, file, cb) => {
        cb(null, 'chat_' + Date.now() + path.extname(file.originalname));
    }
});

const upload = multer({ storage: storage });

router.get('/history/:userId/:otherId', chatController.getChatHistory);
router.get('/rooms/:userId', chatController.getRooms);
router.post('/upload', upload.single('media'), chatController.uploadMedia);

module.exports = router;
