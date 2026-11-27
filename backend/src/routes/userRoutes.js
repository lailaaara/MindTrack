const express = require('express');
const router = express.Router();
const UserController = require('../controllers/userController');

// User Profile
router.get('/', UserController.getProfile);
router.put('/', UserController.updateProfile);

module.exports = router;

