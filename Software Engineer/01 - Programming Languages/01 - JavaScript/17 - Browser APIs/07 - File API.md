# File API

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-file-api

Forms covered in an earlier module read text values from ordinary input fields but never touched a file a person actually selected from their own device.

The File API represents exactly that kind of selected file as a JavaScript object letting code read its metadata and actual content directly in the browser.

![A locally selected file becomes a JavaScript object](../images/js-file-api/1789453999178-181782991.png)

*The File API exposes both its metadata and its actual content*

---

## 1. What A File Object Represents

A File object represents one specific file a person has selected and it carries both metadata describing that file and a reference to its actual underlying content.

> 💡 **What Is The File API?**
> 
> The File API represents a locally selected file as a JavaScript object carrying metadata like name and size along with access to its actual content. It's most commonly encountered through a file input element or a drag and drop interaction on the page.

---

## 2. Properties On A File Object

name size type and lastModified together describe a selected file without needing to actually read any of its content to find those details out.

![Several properties describe a file without reading its content](../images/js-file-api/1789454000089-752876888.png)

*These are available immediately once a file is selected*

```javascript
// let file = fileInput.files[0];
// console.log(file.name, file.size, file.type);
console.log("name size and type describe a selected file without reading its actual content");
```

---

## 3. Reading A File's Content With FileReader

FileReader reads a File object's actual content asynchronously and fires a load event once that reading has fully finished with the result available on the reader itself.

![FileReader reads a file's content asynchronously](../images/js-file-api/1789454000974-728116552.png)

*The load event fires once that reading is fully complete*

```javascript
// let reader = new FileReader();
// reader.addEventListener("load", () => console.log(reader.result));
// reader.readAsText(file);
console.log("FileReader reads a file's content asynchronously firing load once it finishes");
```

---

## 4. Different Ways To Read A File

FileReader supports several distinct reading methods depending on what format the content is actually needed in from plain text to a base64 encoded data URL.

| Method | Reads The File As |
|---|---|
| readAsText | a plain text string |
| readAsDataURL | a base64 encoded data URL usable directly as an image source |
| readAsArrayBuffer | raw binary data as an ArrayBuffer |

---

## 5. Getting Files From A File Input

A file input element's files property holds every file a person actually selected as a FileList which behaves like an array like collection of File objects.

![A file input and drag and drop are the two common sources of files](../images/js-file-api/1789454001792-100101040.png)

*Both ultimately expose the same kind of File objects to JavaScript*

```javascript
// fileInput.addEventListener("change", () => {
//     let selectedFile = fileInput.files[0];
//     console.log(selectedFile.name);
// });
console.log("a file input's files property holds every File the person actually selected");
```

---

## 6. Getting Files From Drag And Drop

Dropping a file onto the page fires a drop event whose dataTransfer.files property gives access to the exact same kind of File objects a file input would provide.

```javascript
// dropZone.addEventListener("drop", (event) => {
//     event.preventDefault();
//     let droppedFile = event.dataTransfer.files[0];
//     console.log(droppedFile.name);
// });
console.log("a drop event's dataTransfer.files provides File objects too");
```

> 💡 **An Analogy For The File API**
> 
> The File API is like being handed a labeled parcel with its weight and contents description visible on the outside before ever actually opening it. Reading the content itself with FileReader is the separate step of opening that parcel up.

---

## 7. Handling A Failed Read

FileReader fires an error event when reading genuinely fails such as a file being unexpectedly removed or unreadable and that event should be handled alongside load rather than assuming every read always succeeds.

```javascript
// reader.addEventListener("error", () => console.log("reading failed:", reader.error));
console.log("FileReader fires a separate error event when reading genuinely fails");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| File object | represents one selected file with metadata like name and size |
| FileReader | reads a File's actual content asynchronously |
| fileInput.files | a FileList holding every file selected through an input |
| event.dataTransfer.files | the FileList from a drag and drop interaction |

---

## 9. Common Mistakes

- Trying to read a file's content synchronously instead of through FileReader's async events
- Forgetting preventDefault is needed on drop for a drag and drop file upload to work at all
- Choosing the wrong FileReader method for the format actually needed afterward
- Assuming file.size and file.type are always perfectly accurate for every possible file

---

## 10. Key Takeaways

- A File object represents a locally selected file with metadata and content access
- name size type and lastModified describe a file without reading its content
- FileReader reads a file's actual content asynchronously firing load once finished
- Different FileReader methods read a file as text a data URL or raw binary data
- Both a file input and drag and drop ultimately provide the same kind of File objects

