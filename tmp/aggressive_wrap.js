const fs = require('fs');
const path = require('path');

const coursesDir = 'c:\\Users\\C.S.T\\Downloads\\codemy_4\\assets\\courses';
const mapping = {
    "cplusplus_full_course.json": "cpp",
    "cplusplus_for_game_development.json": "cpp",
    "cplusplus_for_game_engine.json": "cpp",
    "cplusplus_for_databases.json": "cpp",
    "cplusplus_for_ai.json": "cpp",
    "java_full_course.json": "java",
    "rust_full_course.json": "rust",
    "go_full_course.json": "go",
    "swift_full_course.json": "swift",
    "html_full_course.json": "html",
    "css_full_course.json": "css",
    "python_full_course.json": "python",
    "javascript_full_course.json": "javascript"
};

// Language markers to detect code
const markersMap = {
    "cpp": ["#include", "int main()", "std::", "cout <<", "printf("],
    "java": ["public class", "System.out.println", "public static void main"],
    "rust": ["fn main()", "println!", "let mut"],
    "go": ["package main", "func main()", "import \"fmt\"", "fmt.Println"],
    "swift": ["import UIKit", "print(", "var ", "let "],
    "html": ["<!DOCTYPE html>", "<html>", "<div", "<p>"],
    "css": ["body {", ".class", "#id", "color:", "background-color:"],
    "python": ["def ", "print(", "import ", "if __name__ =="],
    "javascript": ["console.log(", "function ", "const ", "let ", "var "]
};

Object.entries(mapping).forEach(([filename, lang]) => {
    const filePath = path.join(coursesDir, filename);
    if (!fs.existsSync(filePath)) return;

    let content = fs.readFileSync(filePath, 'utf8');
    try {
        const data = JSON.parse(content);
        let modified = false;

        data.forEach(course => {
            course.modules.forEach(module => {
                module.lessons.forEach(lesson => {
                    if (!lesson.summary) return;
                    if (lesson.summary.includes('```')) return; // Already has code blocks

                    const markers = markersMap[lang] || [];
                    let foundMarker = false;
                    let firstMarkerIndex = -1;

                    for (const marker of markers) {
                        const idx = lesson.summary.indexOf(marker);
                        if (idx !== -1) {
                            if (firstMarkerIndex === -1 || idx < firstMarkerIndex) {
                                firstMarkerIndex = idx;
                            }
                            foundMarker = true;
                        }
                    }

                    if (foundMarker) {
                        // Found code but no backticks!
                        // Let's try to wrap it.
                        // We'll wrap from the start of the line containing the first marker
                        // to the end of the text (or before specific markers).
                        
                        const textBefore = lesson.summary.substring(0, firstMarkerIndex);
                        const linesBefore = textBefore.split('\n');
                        const lastLineBefore = linesBefore.pop();
                        
                        // Keep text until the last clean intro line
                        const cleanBefore = linesBefore.join('\n');
                        const codeStart = lastLineBefore + lesson.summary.substring(firstMarkerIndex);
                        
                        // Check for common trailing text markers
                        const endMarkers = ["Key Concepts:", "Explanation:", "Next Lesson:", "Exercise:"];
                        let code = codeStart;
                        let after = "";
                        
                        for (const em of endMarkers) {
                            if (codeStart.includes(em)) {
                                const split = codeStart.split(em);
                                code = split[0];
                                after = em + split[1];
                                break;
                            }
                        }

                        lesson.summary = `${cleanBefore.trim()}\n\n\`\`\`${lang}\n${code.trim()}\n\`\`\`\n\n${after.trim()}`;
                        modified = true;
                    }
                });
            });
        });

        if (modified) {
            fs.writeFileSync(filePath, JSON.stringify(data, null, 4), 'utf8');
            console.log(`Updated (Aggressive): ${filename}`);
        }
    } catch (e) {
        console.log(`FAILED: ${filename} - ${e.message}`);
    }
});
