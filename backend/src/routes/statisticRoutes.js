const express = require('express');
const router = express.Router();
const StatisticController = require('../controllers/statisticController');

// Statistics
router.get('/', StatisticController.getSummary);

module.exports = router;

