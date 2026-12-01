const fs = require('fs');
const path = require('path');

const coursesDir = 'c:\\Users\\C.S.T\\Downloads\\codemy_4\\assets\\courses';
const filesList = fs.readdirSync(coursesDir).filter(f => f.endsWith('.json'));

filesList.forEach(filename => {
    const filePath = path.join(coursesDir, filename);
    try {
        const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
        if (Array.isArray(data) && data.length > 0) {
            console.log(`${filename}: ID=${data[0].id}, TITLE=${data[0].title}`);
        }
    } catch (e) {}
});
