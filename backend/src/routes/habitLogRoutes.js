const express = require('express');
const router = express.Router();
const HabitLogController = require('../controllers/habitLogController');

// Habit Logs CRUD
router.get('/', HabitLogController.getAll);
router.post('/', HabitLogController.create);
router.put('/:id', HabitLogController.update);
router.delete('/:id', HabitLogController.delete);

module.exports = router;

