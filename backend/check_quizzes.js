const mongoose = require('mongoose');
const Quiz = require('./src/models/Quiz');
require('dotenv').config();

async function check() {
    await mongoose.connect(process.env.MONGODB_URI);
    const quizzes = await Quiz.find();
    console.log(JSON.stringify(quizzes, null, 2));
    await mongoose.connection.close();
}

check();
