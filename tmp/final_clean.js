const fs = require('fs');
const path = require('path');

const coursesDir = 'c:\\Users\\C.S.T\\Downloads\\codemy_4\\assets\\courses';
const filesList = [
    "cplusplus_full_course.json",
    "cplusplus_for_game_development.json",
    "cplusplus_for_game_engine.json",
    "cplusplus_for_databases.json",
    "cplusplus_for_ai.json",
    "html_full_course.json",
    "css_full_course.json",
    "java_full_course.json",
    "rust_full_course.json",
    "go_full_course.json",
    "swift_full_course.json"
];

filesList.forEach(filename => {
    const filePath = path.join(coursesDir, filename);
    if (!fs.existsSync(filePath)) return;

    try {
        const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
        if (Array.isArray(data) && data.length > 0) {
            const course = data[0];
            
            // Ensure title exists and is formatted nicely
            if (!course.title) {
                course.title = filename.replace('_full_course.json', '').replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase());
            }

            // Re-order keys to put metadata at top
            const ordered = {
                id: course.id,
                title: course.title,
                path: course.path || "Programming",
                level: course.level || "Beginner to Advanced",
                description: course.description || `Comprehensive course on ${course.title}.`,
                imagePath: course.imagePath || "",
                modules: course.modules || [],
                final_quiz: course.final_quiz || []
            };

            fs.writeFileSync(filePath, JSON.stringify([ordered], null, 4), 'utf8');
            console.log(`Cleaned and Verified: ${filename}`);
        }
    } catch (e) {
        console.log(`FAILED to clean ${filename}: ${e.message}`);
    }
});
