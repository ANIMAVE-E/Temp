# File System

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-file-system

A browser script has no way to read or write a file sitting on the visitor's own computer without that person explicitly choosing one through a file picker.

Node removes that restriction entirely through its built in fs module giving a script direct access to reading writing and managing files on whatever machine it runs on.

![The fs module reads writes and manages files directly](../images/js-file-system/1789459577562-173276634.png)

*This is something a browser script could never do on its own*

---

## 1. Writing A File Synchronously

writeFileSync creates or overwrites a file with the given content and blocks the rest of the script from continuing until that write finishes completely.

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "demo.txt");
fs.writeFileSync(filePath, "hello from node");
console.log(fs.existsSync(filePath));
```

---

## 2. Reading A File Synchronously

readFileSync reads a file's entire content back into memory returning it as a buffer unless an encoding like utf8 is passed to get a plain string instead.

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "demo.txt");
fs.writeFileSync(filePath, "hello from node");
let content = fs.readFileSync(filePath, "utf8");
console.log(content);
```

---

## 3. Sync Versus Async File Operations

A Sync method blocks the entire script until it finishes while the callback and promise based versions let other code keep running while the file operation happens in the background.

![A Sync method blocks execution while async versions let other code keep running](../images/js-file-system/1789459578552-63872635.png)

*Real applications usually prefer the async versions to avoid blocking everything else*

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "async-demo.txt");
fs.writeFile(filePath, "written asynchronously", function (err) {
    if (err) throw err;
    console.log("write finished");
});
console.log("this logs first since writeFile does not block");
```

> 💡 **What Is The fs Module?**
> 
> The fs module is Node's built in tool for reading writing and managing files directly on the machine a script runs on. Sync methods block execution until they finish while callback and promise based methods let other code keep running.

---

## 4. Using fs/promises With Async And Await

The promise based fs module returns a real promise from every method which pairs naturally with async and await instead of nesting callbacks.

![fs/promises returns real promises pairing naturally with async and await](../images/js-file-system/1789459579152-900777680.png)

*This avoids the nested callback style the older nested fs methods required*

```javascript
let fsPromises = require("fs/promises");
let path = require("path");
async function run() {
    let filePath = path.join(__dirname, "promise-demo.txt");
    await fsPromises.writeFile(filePath, "written with a promise");
    let content = await fsPromises.readFile(filePath, "utf8");
    console.log(content);
}
run();
```

---

## 5. Checking Whether A File Exists

existsSync reports a simple boolean for whether a given path currently exists which is handy before attempting a read that would otherwise throw for a missing file.

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "missing-file.txt");
console.log(fs.existsSync(filePath));
```

---

## 6. Creating A Directory

mkdirSync creates a new folder and accepts a recursive option letting it create any missing parent folders along the way in a single call.

```javascript
let fs = require("fs");
let path = require("path");
let dirPath = path.join(__dirname, "nested", "folder");
fs.mkdirSync(dirPath, { recursive: true });
console.log(fs.existsSync(dirPath));
```

---

## 7. Listing A Directory's Contents

readdirSync returns an array of every file and folder name sitting directly inside a given directory without descending into any of its subfolders automatically.

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "list-demo.txt");
fs.writeFileSync(filePath, "content");
let entries = fs.readdirSync(__dirname);
console.log(entries.includes("list-demo.txt"));
```

> **File Paths Should Stay Cross Platform**
> 
> Building a path manually with plain string concatenation breaks on some operating systems which is exactly why the next topic covers Node's dedicated path module.

---

## 8. A Full Read Write Delete Lifecycle

A typical script writes a file reads it back to confirm the content and then removes it entirely once that file is no longer needed.

![A typical file lifecycle writes reads and then deletes a file](../images/js-file-system/1789459579703-788720756.png)

*Each step uses its own dedicated fs method for that specific job*

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "lifecycle.txt");
fs.writeFileSync(filePath, "temporary content");
console.log(fs.readFileSync(filePath, "utf8"));
fs.unlinkSync(filePath);
console.log(fs.existsSync(filePath));
```

---

## 9. An Analogy For The fs Module

The fs module behaves like a set of hands reaching directly into a filing cabinet able to pull out a folder read it and put it back exactly where it belongs.

> 💡 **An Analogy For The fs Module**
> 
> The fs module is like a set of hands reaching directly into a filing cabinet. It can pull a folder out read its contents write something new into it and put it back exactly where it belongs.

---

## 10. Common Mistakes

- Using a Sync method inside a server handling many requests at once
- Forgetting readFileSync returns a buffer without an explicit encoding argument
- Assuming a file exists without checking first then hitting a thrown error
- Building file paths with manual string concatenation instead of the path module

---

## 11. Key Takeaways

- The fs module gives Node direct access to reading writing and managing files
- Sync methods block execution while callback and promise versions do not
- fs/promises pairs naturally with async and await
- existsSync mkdirSync and readdirSync each handle a different file system check
- unlinkSync removes a file once it is no longer needed

