const mongoose = require('mongoose');
const Quiz = require('./src/models/Quiz');
const User = require('./src/models/User');
const Category = require('./src/models/Category');
require('dotenv').config();

const adminUser = {
    username: "admin",
    email: "admin@quizmaster.com",
    password: "adminpassword123",
    role: "admin"
};

const sampleCategories = [
    { title: 'General Knowledge', iconName: 'public', colorHex: '#6B38FB', questionCount: 50 },
    { title: 'Science', iconName: 'science', colorHex: '#00A36C', questionCount: 42 },
    { title: 'Math', iconName: 'calculate', colorHex: '#E67E22', questionCount: 35 },
    { title: 'Computer', iconName: 'computer', colorHex: '#2196F3', questionCount: 48 },
    { title: 'English', iconName: 'translate', colorHex: '#E91E63', questionCount: 28 },
];

const sampleQuizzes = [
    {
        title: "General Science",
        description: "Test your knowledge of basic science.",
        category: "Science",
        durationInMinutes: 10,
        questions: [
            {
                questionText: "What is the chemical symbol for water?",
                options: [
                    { text: "H2O", isCorrect: true },
                    { text: "O2", isCorrect: false },
                    { text: "CO2", isCorrect: false },
                    { text: "NaCl", isCorrect: false }
                ],
                points: 1
            },
            {
                questionText: "Which planet is known as the Red Planet?",
                options: [
                    { text: "Earth", isCorrect: false },
                    { text: "Mars", isCorrect: true },
                    { text: "Jupiter", isCorrect: false },
                    { text: "Venus", isCorrect: false }
                ],
                points: 1
            }
        ]
    },
    {
        title: "World Capitals",
        description: "Can you name the capitals of these countries?",
        category: "General Knowledge",
        durationInMinutes: 15,
        questions: [
            {
                questionText: "What is the capital of France?",
                options: [
                    { text: "Berlin", isCorrect: false },
                    { text: "Madrid", isCorrect: false },
                    { text: "Paris", isCorrect: true },
                    { text: "Rome", isCorrect: false }
                ],
                points: 1
            }
        ]
    }
];

const seedDB = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/quizmaster');
        console.log('Connected to MongoDB for seeding');
        
        await Category.deleteMany({});
        await Category.insertMany(sampleCategories);
        console.log('Categories seeded!');

        await Quiz.deleteMany({});
        await Quiz.insertMany(sampleQuizzes);
        console.log('Quizzes seeded!');

        await User.deleteMany({ email: adminUser.email });
        const user = new User(adminUser);
        await user.save();
        console.log('Admin user seeded!');

        // Mock players for leaderboard
        const mockPlayers = [
            { username: 'Sarah Jenkins', email: 'sarah@example.com', password: 'password123', totalScore: 3120, level: 4, profileImage: 'https://i.pravatar.cc/150?u=Sarah' },
            { username: 'Alex R.', email: 'alex@example.com', password: 'password123', totalScore: 2840, level: 3, profileImage: 'https://i.pravatar.cc/150?u=Alex' },
            { username: 'Liam W.', email: 'liam@example.com', password: 'password123', totalScore: 2610, level: 3, profileImage: 'https://i.pravatar.cc/150?u=Liam' },
            { username: 'Maya Chen', email: 'maya@example.com', password: 'password123', totalScore: 2450, level: 3, profileImage: 'https://i.pravatar.cc/150?u=Maya' },
            { username: 'David Miller', email: 'david@example.com', password: 'password123', totalScore: 2380, level: 3, profileImage: 'https://i.pravatar.cc/150?u=David' },
            { username: 'Sofia Garcia', email: 'sofia@example.com', password: 'password123', totalScore: 2110, level: 3, profileImage: 'https://i.pravatar.cc/150?u=Sofia' },
        ];

        for (const player of mockPlayers) {
            const exists = await User.findOne({ email: player.email });
            if (!exists) {
                await new User(player).save();
            }
        }
        console.log('Mock leaderboard players seeded!');
        
        console.log('Database fully seeded!');
        process.exit();
    } catch (error) {
        console.error('Error seeding database:', error);
        process.exit(1);
    }
};

seedDB();
