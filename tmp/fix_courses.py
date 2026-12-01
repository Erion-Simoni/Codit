import os
import json
import re

courses_dir = r"c:\Users\C.S.T\Downloads\codemy_4\assets\courses"
files_to_fix = [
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
]

def fix_json_file(filename):
    filepath = os.path.join(courses_dir, filename)
    if not os.path.exists(filepath):
        print(f"File not found: {filename}")
        return

    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # The issue is that the AI appended multiple arrays like [...] [...] [...]
    # We want to merge all objects in these arrays that have the same "id".
    
    # Try to find all top-level arrays
    # A simple regex to find [...] blocks
    # Actually, let's just find "id" and "modules" and group them.
    
    # Another way: content might be like:
    # [ { "id": "A", "modules": [...] } ]
    # [ { "id": "A", "modules": [...] } ]
    
    # Let's split by ][ or ] \n [
    parts = re.split(r'\]\s*\[', content)
    
    # Each part should be a valid JSON array except maybe missing [ at start or ] at end
    processed_data = []
    for i, part in enumerate(parts):
        s = part.strip()
        if not s.startswith('['):
            s = '[' + s
        if not s.endswith(']'):
            s = s + ']'
        
        try:
            data = json.loads(s)
            processed_data.extend(data)
        except json.JSONDecodeError as e:
            print(f"Error decoding part {i} of {filename}: {e}")
            # If it fails, maybe it's partially cut off or has trialing junk
            # Try to fix common issues
            try:
                # Remove trailing junk after last ]
                last_bracket = s.rfind(']')
                if last_bracket != -1:
                    fixed_s = s[:last_bracket+1]
                    processed_data.extend(json.loads(fixed_s))
            except:
                print(f"Could not fix part {i} of {filename}")

    if not processed_data:
        print(f"No data found in {filename}")
        return

    # Merge objects with same ID
    merged_courses = {}
    for item in processed_data:
        course_id = item.get('id')
        if not course_id:
            continue
        
        if course_id not in merged_courses:
            merged_courses[course_id] = item
            if 'modules' not in merged_courses[course_id]:
                merged_courses[course_id]['modules'] = []
        else:
            # Merge modules
            new_modules = item.get('modules', [])
            existing_modules = merged_courses[course_id]['modules']
            # Avoid duplicate module IDs if any
            existing_module_ids = {m.get('id') for m in existing_modules}
            for m in new_modules:
                if m.get('id') not in existing_module_ids:
                    existing_modules.append(m)
            
            # Merge other fields if missing in the original
            for key, value in item.items():
                if key not in merged_courses[course_id] or not merged_courses[course_id][key]:
                    merged_courses[course_id][key] = value

    # Save back
    final_data = list(merged_courses.values())
    
    # Add default path and level if missing
    for course in final_data:
        if not course.get('path'):
            course['path'] = "Programming"
        if not course.get('level'):
            course['level'] = "Beginner to Advanced"
        if not course.get('description'):
            course['description'] = f"Comprehensive course on {course.get('title', course.get('id'))}."
        if not course.get('imagePath'):
            # Default mapping if possible elsewhere, but let's put something
            pass

    with open(filepath, 'w', encoding='utf-8') as f:
        json.dump(final_data, f, indent=4)
    print(f"Fixed {filename}")

for f in files_to_fix:
    fix_json_file(f)
