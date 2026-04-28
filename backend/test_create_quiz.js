const mongoose = require('mongoose');
const Quiz = require('./src/models/Quiz');
const User = require('./src/models/User');
require('dotenv').config();

async function testCreate() {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/quiz_app');
    const user = await User.findOne({ role: 'admin' });
    if (!user) {
        console.log('No admin user found');
        process.exit(1);
    }

    try {
        const quiz = new Quiz({
            title: 'Test Quiz',
            category: 'Math',
            questions: [{
                questionText: '2+1',
                options: [
                    { text: '3', isCorrect: true },
                    { text: '2', isCorrect: false },
                    { text: '1', isCorrect: false },
                    { text: '0', isCorrect: false }
                ],
                points: 10
            }],
            createdBy: user._id
        });
        await quiz.save();
        console.log('Quiz created successfully');
    } catch (err) {
        console.error('FAILED TO CREATE:', err);
    }
    process.exit();
}
testCreate();
