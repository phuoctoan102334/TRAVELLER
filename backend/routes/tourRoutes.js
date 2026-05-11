const express = require('express');
const router = express.Router();
const tourController = require('../controllers/tourController');

router.get('/tours', tourController.getAllTours);
router.get('/trips', tourController.getAllTrips);
router.get('/experiences', tourController.getAllExperiences);
router.get('/guides', tourController.getAllGuides);
router.get('/news', tourController.getAllNews);
router.get('/search', tourController.search);

module.exports = router;
