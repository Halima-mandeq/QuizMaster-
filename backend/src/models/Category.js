const mongoose = require('mongoose');

const CategorySchema = new mongoose.Schema({
    title: {
        type: String,
        required: true,
        unique: true
    },
    iconName: {
        type: String, // e.g., 'public', 'science', 'calculate'
        required: true
    },
    colorHex: {
        type: String, // e.g., '#6B38FB'
        required: true
    },
    questionCount: {
        type: Number,
        default: 0
    },
    order: {
        type: Number,
        default: 0
    }
});

module.exports = mongoose.model('Category', CategorySchema);
