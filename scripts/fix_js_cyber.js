
const fs = require('fs');
const path = require('path');

const filePath = path.join(process.cwd(), 'assets/courses/javascript_cyber.json');
let content = fs.readFileSync(filePath, 'utf8');

// 1. Fix comma issue (module 6 area)
content = content.replace(/\}\r?\n,\r?\n      \{/g, '},\n      {');

// 2. Add fake compiler/code blocks for JavaScript examples
const codeMap = {
  "document.getElementById('demo').innerHTML = 'Hello';": "```javascript\ndocument.getElementById('demo').innerHTML = 'Hello';\n```",
  "innerHTML = userInput": "```javascript\ninnerHTML = userInput;\n```",
  "const input = location.hash;\ndocument.innerHTML = input;": "```javascript\nconst input = location.hash;\ndocument.innerHTML = input;\n```",
  "window.location = 'http://malicious.com';": "```javascript\nwindow.location = 'http://malicious.com';\n```",
  "if(typeof input !== 'string') reject();": "```javascript\nif (typeof input !== 'string') reject();\n```"
};

for (const [oldCode, newCode] of Object.entries(codeMap)) {
  content = content.replace(new RegExp(oldCode.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'g'), newCode);
}

// 3. Fix the ending structure to ensure valid JSON
const lastQuizPart = '"question": "Sanitization does:"';
const parts = content.split(lastQuizPart);

if (parts.length > 1) {
  const header = parts.slice(0, -1).join(lastQuizPart) + lastQuizPart;
  // This footer properly closes all levels: quiz object, quiz array, lesson object, lessons array, module object, modules array, course object, root array
  const footer = `
                "options": [
                  "Add scripts",
                  "Remove harmful input",
                  "Delete DB",
                  "Create UI"
                ],
                "answer": "Remove harmful input"
              }
            ]
          }
        ]
      }
    ]
  }
]`;
  content = header + footer;
}

fs.writeFileSync(filePath, content);

try {
  JSON.parse(content);
  console.log('SUCCESS: javascript_cyber.json is now valid');
} catch (e) {
  console.log('STILL ERROR:', e.message);
  // Output a bit of context if there's an error
  const match = e.message.match(/position (\d+)/);
  if (match) {
    const pos = parseInt(match[1]);
    console.log('Error context:', content.substring(Math.max(0, pos - 40), Math.min(content.length, pos + 40)));
  }
  process.exit(1);
}
