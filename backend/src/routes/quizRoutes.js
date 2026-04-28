const express = require('express');
const router = express.Router();
const { createQuiz, getAllQuizzes, getQuizById, updateQuiz, deleteQuiz } = require('../controllers/quizController');
const auth = require('../middleware/auth');

router.post('/', auth, createQuiz);
router.get('/', getAllQuizzes);
router.get('/:id', getQuizById);
router.put('/:id', auth, updateQuiz);
router.delete('/:id', auth, deleteQuiz);

module.exports = router;
