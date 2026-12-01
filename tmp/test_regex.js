const fs = require('fs');
const path = require('path');

const files = [
    'assets/courses/go_full_course.json',
    'assets/courses/swift_full_course.json',
    'assets/courses/rust_full_course.json'
];

// Re-creating the Dart regex logic in JS (approximately)
const regex = /```(python|javascript|js|c|cpp|c\+\+|html|css|java|rust|go|swift)[ \t]*[\r\n]+([\s\S]*?)```/g;

files.forEach(file => {
    const fullPath = path.join('c:\\Users\\C.S.T\\Downloads\\codemy_4', file);
    if (!fs.existsSync(fullPath)) {
        console.log(`NOT FOUND: ${file}`);
        return;
    }
    const content = fs.readFileSync(fullPath, 'utf8');
    const matches = content.match(regex);
    console.log(`${file}: ${matches ? matches.length : 0} matches found.`);
    if (matches && matches.length > 0) {
        console.log(`First match snippet: ${matches[0].substring(0, 50)}...`);
    } else {
        // Debugging: why no match?
        const tripleBacktickIndex = content.indexOf('```');
        const snippet = content.substring(tripleBacktickIndex, tripleBacktickIndex + 20);
        console.log(`Debug snippet at first triple backtick: ${JSON.stringify(snippet)}`);
    }
});
