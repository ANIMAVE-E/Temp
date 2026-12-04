# LocalStorage

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-localstorage

fetch in the previous topic covered getting data from a server but not every piece of data a page needs actually has to come from the network.

localStorage lets a page store simple data directly in the browser itself and that data survives even after the browser is fully closed and reopened later.

![localStorage stores data directly in the browser](../images/js-localstorage/1789453622001-695093260.png)

*It persists across browser restarts unlike a normal variable*

---

## 1. What localStorage Actually Is

localStorage is a simple key value store built into the browser where both the key and the value are always strings.

> 💡 **What Is localStorage?**
> 
> localStorage is a browser API providing a simple key value store where data persists even after the browser is closed and reopened. Every key and value is always a string and the stored data remains until explicitly removed or the browser's storage is cleared.

---

## 2. The Core Methods

setItem stores a value under a given key getItem reads it back removeItem deletes a single entry and clear wipes out everything stored at once.

![setItem getItem removeItem and clear cover nearly everything needed](../images/js-localstorage/1789453622851-588054386.png)

*Together they form the complete localStorage API surface*

```javascript
// localStorage.setItem("theme", "dark");
// let theme = localStorage.getItem("theme");
// localStorage.removeItem("theme");
console.log("setItem getItem and removeItem together manage individual stored entries");
```

---

## 3. localStorage Only Stores Strings

Storing anything other than a plain string requires converting it first with JSON.stringify and reading it back requires parsing that same string with JSON.parse.

![Only strings can actually be stored directly](../images/js-localstorage/1789453623467-855488299.png)

*An object needs JSON.stringify and JSON.parse around it*

```javascript
let settings = { theme: "dark", fontSize: 16 };
let serialized = JSON.stringify(settings);
// localStorage.setItem("settings", serialized);
let restored = JSON.parse(serialized);
console.log("restored settings:", restored);
```

> **A Missing Key Returns Null Not Undefined**
> 
> Calling getItem for a key that was never actually set returns null rather than undefined which matters when checking whether a value genuinely exists before trying to parse it.

---

## 4. localStorage Is Scoped Per Origin

Data stored through localStorage is only ever visible to pages sharing the exact same origin which means two completely different websites can never read each other's stored data.

![localStorage never crosses between different origins](../images/js-localstorage/1789453624067-503938770.png)

*Each origin has its own completely separate storage space*

```javascript
console.log("localStorage data from one origin is never visible to a page on a different origin");
```

---

## 5. Checking How Many Entries Exist

The length property reports how many key value pairs are currently stored and the key method can retrieve a stored key by its numeric position when iterating over everything stored.

```javascript
// for (let i = 0; i < localStorage.length; i++) console.log(localStorage.key(i));
console.log("length and key together allow iterating over every stored entry");
```

> 💡 **An Analogy For localStorage**
> 
> localStorage is like a small filing cabinet kept in a specific office that stays there even after everyone goes home for the night. The files remain exactly where they were left until someone deliberately removes them.

---

## 6. A Practical Use Case

A common real use is remembering a user's chosen theme or preference so that setting is automatically restored the next time they return to the page later.

```javascript
function applyTheme(stored) {
    let theme = stored || "light";
    console.log("applying theme:", theme);
    // document.body.classList.add(theme) would actually apply it in a real browser
}
applyTheme(null); // simulating a first ever visit with nothing stored yet
applyTheme("dark"); // simulating a returning visit with a previously stored preference
```

---

## 7. Listening For Changes Made In Another Tab

The storage event fires on other open tabs of the same origin whenever localStorage is changed which lets separate tabs stay synchronized without any manual polling.

```javascript
// window.addEventListener("storage", (event) => console.log(event.key, "changed to", event.newValue));
console.log("the storage event notifies other open tabs when localStorage changes");
```

---

## 8. A Quick Reference Table

| Method | Purpose |
|---|---|
| setItem(key and value) | stores a string value under a given key |
| getItem(key) | reads a stored value or returns null if it doesn't exist |
| removeItem(key) | deletes a single stored entry |
| clear() | removes every stored entry at once |

---

## 9. Common Mistakes

- Storing an object directly without JSON.stringify and getting a useless string back
- Forgetting getItem returns null rather than undefined for a missing key
- Assuming localStorage data is shared between different origins
- Storing sensitive data in localStorage which any script on the page can read freely

---

## 10. Key Takeaways

- localStorage is a simple key value store where every key and value is a string
- setItem getItem removeItem and clear cover the core operations
- Storing anything beyond a plain string requires JSON.stringify and JSON.parse
- localStorage data is scoped per origin and never shared across different sites
- Data persists even after the browser is closed and reopened

