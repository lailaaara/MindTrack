const express = require('express');
const router = express.Router();
const HabitController = require('../controllers/habitController');

// Habits CRUD
router.get('/', HabitController.getAll);
router.get('/:id', HabitController.getById);
router.post('/', HabitController.create);
router.put('/:id', HabitController.update);
router.delete('/:id', HabitController.delete);

module.exports = router;

