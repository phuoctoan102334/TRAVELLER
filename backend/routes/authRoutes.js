const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const upload = require('../configs/upload');

router.get('/test-db', authController.testDB);
router.post('/register', authController.register);
router.post('/login', authController.login);
router.post('/update-profile', upload.single('avatar'), authController.updateProfile);

module.exports = router;
