import os
import json
import re

dir_path = r"c:\Users\ex\Desktop\codemy_2\assets\courses"

files = {
    "IT EXPERT.txt": {"id": "it_expert", "title": "IT Expert", "path": "IT", "level": "Expert"},
    "It advanced.txt": {"id": "it_advanced", "title": "IT Advanced", "path": "IT", "level": "Advanced"},
    "cybersecurity advanced.txt": {"id": "cybersecurity_advanced", "title": "Cybersecurity Advanced", "path": "Cybersecurity", "level": "Advanced"},
    "cybersecurity beginner.txt": {"id": "cybersecurity_beginner", "title": "Cybersecurity Beginner", "path": "Cybersecurity", "level": "Beginner"},
    "cybersecurity expert.txt": {"id": "cybersecurity_expert", "title": "Cybersecurity Expert", "path": "Cybersecurity", "level": "Expert"},
    "my app It begginer lessons.txt": {"id": "it_beginner", "title": "IT Beginner", "path": "IT", "level": "Beginner"}
}

for filename, meta in files.items():
    filepath = os.path.join(dir_path, filename)
    if not os.path.exists(filepath):
        print(f"File not found: {filepath}")
        continue
    
    with open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    modules = []
    current_module = None
    current_lesson = None
    current_quiz_list = None
    current_question = None
    last_line_buffer = ""
    
    state = "NONE" # NONE, BODY, QUIZ, COURSE_QUIZ
    
    for line in lines:
        line = line.strip()
        if not line:
            continue
            
        if ("Final Quiz" in line or "Course Quiz" in line) and state != "COURSE_QUIZ":
            state = "COURSE_QUIZ"
            current_module = {
                "id": meta["id"] + "_final_module",
                "title": "Course Final Quiz",
                "lessons": []
            }
            modules.append(current_module)
            current_lesson = {
                "id": meta["id"] + "_final_lesson",
                "title": line.strip(),
                "summary": "Final Course Quiz. Please complete the following questions to finish the course.",
                "resources": [],
                "quiz": []
            }
            current_module["lessons"].append(current_lesson)
            current_quiz_list = current_lesson["quiz"]
            continue
            
        if line.startswith("📦"):
            state = "NONE"
            m_title = line.split(":", 1)[-1].strip() if ":" in line else line.replace("📦 Module", "").strip()
            m_title = m_title.replace("(APP CONTENT)", "").strip()
            current_module = {
                "id": f"module_{len(modules)+1}",
                "title": m_title,
                "lessons": []
            }
            modules.append(current_module)
            continue
            
        if line.startswith("🧩"):
            state = "NONE"
            if "—" in line:
                l_title = line.split("—", 1)[-1].strip()
            elif "-" in line:
                l_title = line.split("-", 1)[-1].strip()
            else:
                l_title = line.replace("🧩 LESSON", "").replace("🧩 Lesson", "").strip()
            
            if current_module is None:
                 current_module = {"id": "m_1", "title": "Default Module", "lessons": []}
                 modules.append(current_module)

            current_lesson = {
                "id": f"lesson_{len(current_module['lessons'])+1}",
                "title": l_title,
                "summary": l_title,
                "resources": [],
                "quiz": []
            }
            current_module["lessons"].append(current_lesson)
            continue
            
        if line.startswith("Title:") and current_lesson and state != "COURSE_QUIZ":
            current_lesson["title"] = line.replace("Title:", "").strip()
            continue
            
        if line == "Body:" and state != "COURSE_QUIZ":
            state = "BODY"
            if current_lesson:
                current_lesson["summary"] = ""
            continue
            
        if ("❓ Quiz" in line or line == "Quiz") and state != "COURSE_QUIZ":
            state = "QUIZ"
            if current_lesson:
                current_quiz_list = current_lesson["quiz"]
            continue
            
        if state == "QUIZ" or state == "COURSE_QUIZ":
            q_match = re.match(r'^Q\d+:\s*(.*)', line)
            if q_match:
                current_question = {
                    "question": q_match.group(1).strip(),
                    "options": [],
                    "answer": ""
                }
                if current_quiz_list is not None:
                    current_quiz_list.append(current_question)
                continue
            
            opt_match = re.match(r'^([A-D])\.\s*(.*)', line)
            if opt_match:
                if opt_match.group(1) == "A" and (current_question is None or len(current_question["options"]) > 0):
                    current_question = {
                        "question": last_line_buffer,
                        "options": [],
                        "answer": ""
                    }
                    if current_quiz_list is not None:
                        current_quiz_list.append(current_question)

                opt_text = opt_match.group(2).strip()
                is_correct = "✅" in opt_text or "✅" in line
                opt_text = opt_text.replace("✅", "").strip()
                if current_question:
                    current_question["options"].append(opt_text)
                    if is_correct:
                        current_question["answer"] = opt_text
                continue
            
            if line and not any(line.startswith(x) for x in ["Instructions:", "Questions:", "Scoring", "Correct", "Incorrect", "Total", "Passing"]):
                last_line_buffer = line
            continue
            
        if state == "BODY" and current_lesson:
            if current_lesson["summary"] == "":
                current_lesson["summary"] = line
            else:
                current_lesson["summary"] += "\n\n" + line

    output_data = [{
        "id": meta["id"],
        "title": meta["title"],
        "path": meta["path"],
        "level": meta["level"],
        "modules": modules
    }]
    
    out_file = os.path.join(dir_path, meta["id"] + ".json")
    with open(out_file, 'w', encoding='utf-8') as fw:
        json.dump(output_data, fw, indent=2, ensure_ascii=False)
    print(f"Generated {out_file}")

# Cleanup unused course JSON files
old_list = [
    "comprehensive_courses.json", 
    "sample_course.json", 
    "sample_courses.json", 
    "ultimate_courses.json", 
    "ultimate_courses_complete.json", 
    "ultimate_courses_complete_generated.json"
]
for old in old_list:
    p = os.path.join(dir_path, old)
    if os.path.exists(p):
        os.remove(p)
        print("Removed Old " + old)
