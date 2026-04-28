const Category = require('../models/Category');

exports.getCategories = async (req, res) => {
    try {
        const categories = await Category.find().sort({ order: 1 });
        res.json(categories);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.createCategory = async (req, res) => {
    const category = new Category({
        title: req.body.title,
        iconName: req.body.iconName,
        colorHex: req.body.colorHex,
        questionCount: req.body.questionCount
    });

    try {
        const newCategory = await category.save();
        res.status(201).json(newCategory);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.updateCategory = async (req, res) => {
    try {
        const updatedCategory = await Category.findByIdAndUpdate(
            req.params.id, 
            req.body, 
            { new: true }
        );
        if (!updatedCategory) return res.status(404).json({ message: 'Category not found' });
        res.json(updatedCategory);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.deleteCategory = async (req, res) => {
    try {
        console.log('Attempting to delete category with ID:', req.params.id);
        const category = await Category.findByIdAndDelete(req.params.id);
        if (!category) {
            console.log('Category not found for ID:', req.params.id);
            return res.status(404).json({ message: 'Category not found' });
        }
        console.log('Successfully deleted category:', category.title);
        res.json({ message: 'Category deleted' });
    } catch (err) {
        console.error('Error deleting category:', err.message);
        res.status(500).json({ message: err.message });
    }
};
exports.reorderCategories = async (req, res) => {
    const { orders } = req.body;
    try {
        const updates = orders.map(item => 
            Category.findByIdAndUpdate(item.id, { order: item.order })
        );
        await Promise.all(updates);
        res.json({ message: 'Reordered successfully' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};
