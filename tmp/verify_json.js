const fs = require('fs');
const path = require('path');

const coursesDir = 'c:\\Users\\C.S.T\\Downloads\\codemy_4\\assets\\courses';
const filesToCheck = [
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

filesToCheck.forEach(filename => {
    const filePath = path.join(coursesDir, filename);
    if (!fs.existsSync(filePath)) {
        console.log(`MISSING: ${filename}`);
        return;
    }

    try {
        const content = fs.readFileSync(filePath, 'utf8');
        JSON.parse(content);
        console.log(`VALID: ${filename}`);
    } catch (e) {
        console.log(`INVALID: ${filename} - ${e.message}`);
    }
});
