const express = require('express');
const router = express.Router();
const FocusSessionController = require('../controllers/focusSessionController');

// Focus Sessions CRUD
router.get('/', FocusSessionController.getAll);
router.get('/:id', FocusSessionController.getById);
router.post('/', FocusSessionController.create);
router.put('/:id', FocusSessionController.update);
router.delete('/:id', FocusSessionController.delete);

module.exports = router;

