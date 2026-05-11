const express = require('express');
const router = express.Router();
const friendController = require('../controllers/friendController');

router.post('/search', friendController.searchUser);
router.post('/send-request', friendController.sendRequest);
router.post('/accept-request', friendController.acceptRequest);
router.get('/list/:userId', friendController.getFriends);
router.get('/requests/:userId', friendController.getPendingRequests);

module.exports = router;
