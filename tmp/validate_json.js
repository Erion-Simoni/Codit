const fs = require('fs');
const path = require('path');

const coursesDir = 'assets/courses';
const files = fs.readdirSync(coursesDir);

files.forEach(file => {
    if (!file.endsWith('.json')) return;
    const fullPath = path.join(coursesDir, file);
    try {
        JSON.parse(fs.readFileSync(fullPath, 'utf8'));
        // console.log(`VALID: ${file}`);
    } catch (e) {
        console.log(`INVALID: ${file} - ${e.message}`);
    }
});
