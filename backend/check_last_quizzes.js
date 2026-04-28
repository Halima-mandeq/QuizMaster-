const mongoose = require('mongoose');
const Quiz = require('./src/models/Quiz');
require('dotenv').config();

async function check() {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/quiz_app');
    const quizzes = await Quiz.find().sort({ createdAt: -1 }).limit(5);
    console.log('Last 5 quizzes:');
    quizzes.forEach(q => {
        console.log(`- ${q.title} (${q.category}): ${q.questions.length} questions`);
    });
    process.exit();
}
check();
