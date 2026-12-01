const fs = require('fs');
const path = require('path');

const coursesDir = 'assets/courses';
const files = fs.readdirSync(coursesDir).filter(f => f.endsWith('.json'));

files.forEach(filename => {
    const filePath = path.join(coursesDir, filename);
    let content = fs.readFileSync(filePath, 'utf8');
    let modified = false;

    // Detect ```\nlang and change to ```lang
    // This is the specific bug we found in the logs
    const pattern = /```\s*[\r\n]+(python|javascript|js|c|cpp|c\+\+|html|css|java|rust|go|swift)/gi;
    
    if (pattern.test(content)) {
        content = content.replace(pattern, (match, lang) => {
            return '```' + lang.toLowerCase();
        });
        modified = true;
    }

    if (modified) {
        fs.writeFileSync(filePath, content, 'utf8');
        console.log(`FIXED formatting in: ${filename}`);
    }
});
