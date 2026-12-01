const fs = require('fs');
const path = require('path');

const coursesDir = 'c:\\Users\\C.S.T\\Downloads\\codemy_4\\assets\\courses';
const filesToFix = [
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

function fixJsonFile(filename) {
    const filePath = path.join(coursesDir, filename);
    if (!fs.existsSync(filePath)) {
        console.log(`File not found: ${filename}`);
        return;
    }

    let content = fs.readFileSync(filePath, 'utf8');

    // The issue is that the AI appended multiple arrays like [...] [...] [...]
    // We want to merge all objects in these arrays that have the same "id".
    
    // Split by possible ][ or ] \n [
    const parts = content.split(/\]\s*\[/);
    
    let processedData = [];
    parts.forEach((part, i) => {
        let s = part.trim();
        if (!s.startsWith('[')) s = '[' + s;
        if (!s.endsWith(']')) s = s + ']';
        
        try {
            const data = JSON.parse(s);
            processedData = processedData.concat(data);
        } catch (e) {
            console.log(`Error parsing part ${i} of ${filename}: ${e.message}`);
            // Try careful fix
            try {
                const lastBracket = s.lastIndexOf(']');
                if (lastBracket !== -1) {
                    const fixedS = s.substring(0, lastBracket + 1);
                    processedData = processedData.concat(JSON.parse(fixedS));
                }
            } catch (err) {
                console.log(`Could not fix part ${i} of ${filename}`);
            }
        }
    });

    if (processedData.length === 0) {
        console.log(`No data found in ${filename}`);
        return;
    }

    // Merge objects with same ID
    const mergedCourses = {};
    processedData.forEach(item => {
        const courseId = item.id;
        if (!courseId) return;
        
        if (!mergedCourses[courseId]) {
            mergedCourses[courseId] = item;
            if (!mergedCourses[courseId].modules) {
                mergedCourses[courseId].modules = [];
            }
        } else {
            // Merge modules
            const newModules = item.modules || [];
            const existingModules = mergedCourses[courseId].modules;
            const existingModuleIds = new Set(existingModules.map(m => m.id));
            
            newModules.forEach(m => {
                if (!existingModuleIds.has(m.id)) {
                    existingModules.push(m);
                }
            });
            
            // Merge other fields
            Object.keys(item).forEach(key => {
                if (!mergedCourses[courseId][key] || mergedCourses[courseId][key] === "" || mergedCourses[courseId][key].length === 0) {
                    mergedCourses[courseId][key] = item[key];
                }
            });
        }
    });

    const finalData = Object.values(mergedCourses);
    
    // Add defaults
    finalData.forEach(course => {
        if (!course.path) course.path = "Programming";
        if (!course.level) course.level = "Beginner to Advanced";
        if (!course.description) course.description = `Comprehensive course on ${course.title || course.id}.`;
    });

    fs.writeFileSync(filePath, JSON.stringify(finalData, null, 4), 'utf8');
    console.log(`Fixed ${filename}`);
}

filesToFix.forEach(fixJsonFile);
