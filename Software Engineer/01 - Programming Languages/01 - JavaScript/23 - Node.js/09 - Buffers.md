# Buffers

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-buffers

Streams and file system both moved data around as chunks without explaining exactly what shape that raw chunk data actually takes underneath.

A Buffer is that exact shape since it's Node's dedicated object for holding raw binary data directly in memory outside JavaScript's usual string based world.

![A Buffer holds raw binary data directly in memory](../images/js-buffers/1789584037590-304845762.png)

*This is the shape file reads and stream chunks actually take underneath*

---

## 1. What A Buffer Actually Is

A Buffer is a fixed size chunk of raw memory representing binary data as a sequence of bytes rather than as readable text.

```javascript
let buf = Buffer.from("hello");
console.log(Buffer.isBuffer(buf));
console.log(buf.length);
```

---

## 2. Strings Versus Buffers

A string represents readable text while a Buffer represents raw binary bytes and converting between the two always requires choosing a specific character encoding.

![A string represents readable text while a Buffer represents raw binary bytes](../images/js-buffers/1789584042903-121456151.png)

*Converting between the two always goes through a specific character encoding*

```javascript
let text = "hi";
let buf = Buffer.from(text);
console.log(typeof text);
console.log(typeof buf);
console.log(buf);
```

---

## 3. Creating A Buffer

A Buffer can be created from an existing string or array or allocated as an empty block of a given size ready to be filled in afterward.

![A Buffer can come from a string an array or an empty allocation](../images/js-buffers/1789584044715-676720856.png)

*File reads and stream chunks also naturally arrive as Buffers already*

```javascript
let fromString = Buffer.from("data");
let allocated = Buffer.alloc(4);
console.log(fromString.length);
console.log(allocated.length);
```

> 💡 **What Is A Buffer?**
> 
> A Buffer is Node's dedicated object for holding raw binary data directly in memory as a sequence of bytes. Converting a Buffer to or from a readable string always requires choosing a specific character encoding.

---

## 4. Reading Individual Bytes

A Buffer behaves somewhat like an array of numbers since each individual byte can be read or written directly through a plain numeric index.

```javascript
let buf = Buffer.from("AB");
console.log(buf[0]);
console.log(buf[1]);
```

---

## 5. Converting A Buffer Back To A String

The toString method converts a Buffer's raw bytes back into a readable string using whichever encoding is passed or utf8 by default when none is given.

![An encoding turns a Buffer's raw bytes back into a readable string](../images/js-buffers/1789584045700-817418383.png)

*utf8 is the default encoding used whenever none is explicitly given*

```javascript
let buf = Buffer.from("hello world");
console.log(buf.toString());
console.log(buf.toString("utf8"));
```

---

## 6. Buffers And File System Reads

A file read without an explicit encoding argument returns its content as a raw Buffer which is exactly why file system examples earlier in this module always passed utf8 explicitly.

```javascript
let fs = require("fs");
let path = require("path");
let filePath = path.join(__dirname, "buffer-demo.txt");
fs.writeFileSync(filePath, "raw content");
let raw = fs.readFileSync(filePath);
console.log(Buffer.isBuffer(raw));
console.log(raw.toString());
```

---

## 7. Concatenating Buffers

Buffer.concat joins several separate Buffers together into one combined Buffer which comes up naturally whenever chunks from a stream need to be reassembled.

```javascript
let first = Buffer.from("hello ");
let second = Buffer.from("world");
let combined = Buffer.concat([first, second]);
console.log(combined.toString());
```

> **Buffers Are Fixed Size**
> 
> Unlike a JavaScript array a Buffer cannot grow or shrink after creation which is exactly why joining Buffers together requires a dedicated method like concat instead of a simple push.

---

## 8. An Analogy For Buffers

A Buffer behaves like a sealed crate of raw parts that only becomes a readable label once someone applies the correct decoding instructions to it.

> 💡 **An Analogy For Buffers**
> 
> A Buffer is like a sealed crate holding raw parts rather than a finished readable label. Applying the correct decoding instructions such as an encoding is exactly what turns those raw parts into readable text.

---

## 9. Common Mistakes

- Expecting a raw Buffer to print as readable text without calling toString first
- Forgetting a file read without an encoding argument returns a Buffer not a string
- Trying to push a new byte onto a Buffer the way an array push would work
- Mixing up Buffer.alloc which zeroes memory with older unsafe allocation methods

---

## 10. Key Takeaways

- A Buffer holds raw binary data directly in memory as a sequence of bytes
- Converting between a Buffer and a string always goes through a specific encoding
- Individual bytes inside a Buffer can be read through a plain numeric index
- File reads without an explicit encoding return a raw Buffer by default
- Buffer.concat joins several separate Buffers into one combined Buffer

