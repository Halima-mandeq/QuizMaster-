const mongoose = require('mongoose');
const User = require('./src/models/User');
require('dotenv').config();

mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/quizmaster')
    .then(async () => {
        const user = await User.findOne({ email: 'admin@quizmaster.com' });
        console.log('Admin User Details:', user);
        process.exit();
    })
    .catch(err => {
        console.error(err);
        process.exit(1);
    });
