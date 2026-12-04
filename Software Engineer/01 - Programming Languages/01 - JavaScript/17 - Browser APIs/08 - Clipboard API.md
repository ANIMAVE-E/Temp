# Clipboard API

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-clipboard-api

The File API in the previous topic covered reading content a person explicitly selected from their own device.

The Clipboard API covers a different kind of transfer entirely since it lets JavaScript read from and write to the operating system's own clipboard directly.

![navigator.clipboard reads from and writes to the system clipboard](../images/js-clipboard-api/1789454082895-885364920.png)

*This is a genuinely different kind of data transfer than a selected file*

---

## 1. Writing Text To The Clipboard

navigator.clipboard.writeText copies a given string onto the system clipboard which is commonly used for a simple copy button next to a piece of text.

> 💡 **What Is The Clipboard API?**
> 
> The Clipboard API lets JavaScript read from and write to the operating system's clipboard through methods like writeText and readText. Both are asynchronous and typically require a secure context along with a genuine user action rather than running silently in the background.

```javascript
// navigator.clipboard.writeText("copied text").then(() => console.log("copied successfully"));
console.log("writeText copies a given string onto the system clipboard");
```

---

## 2. Clipboard Access Is Always Asynchronous

Both writeText and readText return promises since interacting with the system clipboard is never something JavaScript can do synchronously the way reading a plain variable would be.

![writeText and readText both return promises](../images/js-clipboard-api/1789454085242-7699357.png)

*Clipboard access is never available synchronously*

```javascript
async function copyToClipboard(text) {
    try {
        // await navigator.clipboard.writeText(text);
        console.log("would copy:", text);
    } catch (err) {
        console.log("copy failed:", err.message);
    }
}
copyToClipboard("hello world");
```

---

## 3. Reading From The Clipboard

navigator.clipboard.readText reads whatever text is currently on the system clipboard and resolves with that string once the read actually succeeds.

```javascript
// navigator.clipboard.readText().then((text) => console.log("clipboard contains:", text));
console.log("readText resolves with whatever text is currently on the system clipboard");
```

---

## 4. Clipboard Access Requires Permission

Reading and writing the clipboard is deliberately restricted since it requires a secure context and generally needs to happen in direct response to an actual user action like a click rather than running silently on its own.

![Clipboard access requires a secure context and a real user gesture](../images/js-clipboard-api/1789454085976-572432094.png)

*This prevents a page from silently reading or writing the clipboard*

> **Clipboard Access Can Be Denied**
> 
> A browser can reject a clipboard operation entirely if it isn't triggered by a genuine user gesture or if the user hasn't granted permission which makes error handling around every clipboard call genuinely necessary.

---

## 5. The Older document.execCommand Approach

Before the modern Clipboard API existed copying text relied on selecting a hidden element and calling the now deprecated document.execCommand which is still occasionally seen in older code.

![The modern Clipboard API replaced an older synchronous approach](../images/js-clipboard-api/1789454086654-919802006.png)

*document.execCommand for clipboard operations is now considered deprecated*

> 💡 **An Analogy For The Clipboard API**
> 
> The Clipboard API is like asking permission before reaching into someone's shared notebook rather than being able to read or scribble in it freely at any moment. That permission requirement is exactly what keeps clipboard access from being abused silently.

---

## 6. Copying Rich Content Beyond Plain Text

write and read handle richer clipboard content like images through ClipboardItem objects while writeText and readText stay focused specifically on plain text alone.

```javascript
// const item = new ClipboardItem({ "text/plain": new Blob(["copied text"], { type: "text/plain" }) });
// await navigator.clipboard.write([item]);
console.log("write and ClipboardItem handle richer content beyond the plain text writeText covers");
```

---

## 7. A Practical Copy Button Example

A realistic copy button combines writeText with a brief visual confirmation so the person clicking it gets immediate feedback that the copy actually succeeded.

```javascript
async function handleCopyClick(text) {
    try {
        // await navigator.clipboard.writeText(text);
        console.log("copied and would now show a brief confirmation message");
    } catch (err) {
        console.log("could not copy:", err.message);
    }
}
handleCopyClick("share this link");
```

---

## 8. A Quick Reference Table

| Method | Purpose |
|---|---|
| navigator.clipboard.writeText | copies a given string onto the system clipboard |
| navigator.clipboard.readText | reads whatever text is currently on the clipboard |
| Secure context requirement | clipboard access only works over HTTPS or localhost |
| User gesture requirement | most clipboard operations need to follow a real user action |

---

## 9. Common Mistakes

- Calling a clipboard method without awaiting the promise it returns
- Forgetting clipboard access typically requires a genuine user gesture to succeed
- Not handling a rejected clipboard promise when permission is denied
- Reaching for the deprecated document.execCommand instead of the modern Clipboard API

---

## 10. Key Takeaways

- navigator.clipboard.writeText copies a string onto the system clipboard
- navigator.clipboard.readText reads whatever text is currently there
- Both methods are asynchronous and return promises
- Clipboard access requires a secure context and usually a genuine user gesture
- The modern Clipboard API replaced the older deprecated document.execCommand approach

