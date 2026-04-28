const Quiz = require('../models/Quiz');
const Category = require('../models/Category');

const syncCategoryQuestionCount = async (categoryTitle) => {
    try {
        const quizzes = await Quiz.find({ category: categoryTitle });
        const totalQuestions = quizzes.reduce((acc, quiz) => acc + (quiz.questions ? quiz.questions.length : 0), 0);
        await Category.findOneAndUpdate({ title: categoryTitle }, { questionCount: totalQuestions });
    } catch (error) {
        console.error('Error syncing category question count:', error);
    }
};

const createQuiz = async (req, res) => {
    try {
        const quiz = new Quiz({
            ...req.body,
            createdBy: req.userId
        });
        await quiz.save();
        await syncCategoryQuestionCount(quiz.category);
        res.status(201).json(quiz);
    } catch (error) {
        res.status(500).json({ message: 'Error creating quiz', error: error.message });
    }
};

const getAllQuizzes = async (req, res) => {
    try {
        const quizzes = await Quiz.find().populate('createdBy', 'username');
        res.json(quizzes);
    } catch (error) {
        res.status(500).json({ message: 'Error fetching quizzes', error: error.message });
    }
};

const getQuizById = async (req, res) => {
    try {
        const quiz = await Quiz.findById(req.params.id);
        if (!quiz) return res.status(404).json({ message: 'Quiz not found' });
        res.json(quiz);
    } catch (error) {
        res.status(500).json({ message: 'Error fetching quiz', error: error.message });
    }
};

const updateQuiz = async (req, res) => {
    try {
        const quiz = await Quiz.findByIdAndUpdate(req.params.id, req.body, { new: true });
        if (!quiz) return res.status(404).json({ message: 'Quiz not found' });
        await syncCategoryQuestionCount(quiz.category);
        res.json(quiz);
    } catch (error) {
        res.status(500).json({ message: 'Error updating quiz', error: error.message });
    }
};

const deleteQuiz = async (req, res) => {
    try {
        const quiz = await Quiz.findByIdAndDelete(req.params.id);
        if (!quiz) return res.status(404).json({ message: 'Quiz not found' });
        await syncCategoryQuestionCount(quiz.category);
        res.json({ message: 'Quiz deleted' });
    } catch (error) {
        res.status(500).json({ message: 'Error deleting quiz', error: error.message });
    }
};

module.exports = { createQuiz, getAllQuizzes, getQuizById, updateQuiz, deleteQuiz };
