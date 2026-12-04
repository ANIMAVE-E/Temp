# Path

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-path

File system covered reading and writing files while quietly relying on path.join instead of manually gluing folder names together with a plain slash.

This topic explains exactly why since the path module builds and inspects file paths in a way that stays correct across every operating system a script might run on.

![The path module builds and inspects file paths correctly on every OS](../images/js-path/1789583811216-786964889.png)

*This avoids the subtle bugs manual string concatenation can introduce*

---

## 1. Joining Path Segments

path.join combines several path segments into one correctly separated path automatically choosing the right separator for whichever operating system the script currently runs on.

![path.join combines several segments into one correctly separated path](../images/js-path/1789583812823-563646745.png)

*It automatically picks the right separator for the current operating system*

```javascript
let path = require("path");
let fullPath = path.join("folder", "subfolder", "file.txt");
console.log(fullPath);
```

---

## 2. Why Manual String Concatenation Breaks

Gluing path segments together with a plain slash assumes every operating system uses that exact same separator which simply is not true and silently produces a broken path on some systems.

```javascript
let folder = "folder";
let file = "file.txt";
let brittlePath = folder + "/" + file;
let path = require("path");
let safePath = path.join(folder, file);
console.log(brittlePath === safePath);
```

---

## 3. Resolving An Absolute Path

path.resolve turns a relative path into a full absolute path measured from the current working directory rather than just gluing segments together the way join does.

```javascript
let path = require("path");
let relativePath = "folder/file.txt";
let absolutePath = path.resolve(relativePath);
console.log(path.isAbsolute(absolutePath));
```

> 💡 **What Is The path Module?**
> 
> The path module is Node's built in tool for building and inspecting file paths in a way that stays correct across every operating system. join combines segments together while resolve turns a relative path into a full absolute one.

---

## 4. Extracting A File's Name And Extension

basename returns just the final segment of a path while extname returns only that file's extension which is handy whenever a script needs to inspect a file without its full surrounding path.

```javascript
let path = require("path");
let filePath = "/home/user/photo.png";
console.log(path.basename(filePath));
console.log(path.extname(filePath));
```

---

## 5. Extracting A Directory Name

dirname returns everything before a path's final segment which points directly at the folder containing whatever file the full path refers to.

![dirname strips a path's final segment leaving the containing folder's path](../images/js-path/1789583818290-927522462.png)

*This points directly at whichever folder actually holds the referenced file*

```javascript
let path = require("path");
let filePath = "/home/user/photo.png";
console.log(path.dirname(filePath));
```

---

## 6. Breaking A Path Into All Its Pieces At Once

path.parse returns every piece of a path together in a single object rather than calling several separate methods to gather the same information one at a time.

```javascript
let path = require("path");
let filePath = "/home/user/photo.png";
let parsed = path.parse(filePath);
console.log(parsed.dir);
console.log(parsed.base);
console.log(parsed.ext);
```

---

## 7. The Platform Specific Separator

path.sep holds whichever separator character the current operating system actually uses so a script can reference it directly instead of hardcoding a slash or a backslash.

![path.sep resolves to whichever separator the current operating system uses](../images/js-path/1789583813620-145718275.png)

*This avoids hardcoding a slash or a backslash directly into a script*

```javascript
let path = require("path");
console.log(typeof path.sep);
console.log(path.sep.length);
```

> **__dirname Already Gives An Absolute Path**
> 
> __dirname holds the absolute path of the currently running file's own folder which pairs naturally with path.join whenever a script needs to reference a file relative to itself.

---

## 8. An Analogy For The path Module

The path module behaves like a universal translator for addresses making sure directions written for one country still make perfect sense once read in another.

> 💡 **An Analogy For The path Module**
> 
> The path module is like a universal translator for addresses. Directions built with it still make perfect sense no matter which operating system ends up reading them since it never assumes one single fixed format.

---

## 9. Common Mistakes

- Gluing path segments together with a plain slash instead of using path.join
- Confusing path.join which combines segments with path.resolve which returns an absolute path
- Forgetting extname includes the leading dot in its returned string
- Hardcoding a slash instead of relying on path.sep for the current platform

---

## 10. Key Takeaways

- The path module builds and inspects file paths correctly across every operating system
- path.join combines segments while path.resolve returns a full absolute path
- basename extname and dirname each extract one specific piece of a path
- path.parse returns every piece of a path together in a single object
- path.sep holds whichever separator the current operating system actually uses

