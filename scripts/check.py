import json
import glob
import os

files = glob.glob(r'c:\Users\ex\Desktop\codemy_2\assets\courses\*.json')
for f in files:
    with open(f, 'r', encoding='utf-8') as file:
        data = json.load(file)[0]
        final_module = data['modules'][-1]
        print(f"{os.path.basename(f)}: Module '{final_module['title']}', Lessons: {len(final_module['lessons'])}")
        for i, l in enumerate(final_module['lessons']):
            print(f"  Lesson {i+1} '{l['title']}': {len(l['quiz'])} questions")
