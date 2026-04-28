const mongoose = require('mongoose');
require('dotenv').config({ path: '../backend/.env' });

async function checkDB() {
    try {
        await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/quizmaster');
        console.log('Connected to DB');
        
        const User = mongoose.model('User', new mongoose.Schema({}, { strict: false }));
        const users = await User.find();
        console.log('Users found:', users.length);
        users.forEach(u => console.log(`- ${u.username} (${u.role})`));
        
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkDB();
