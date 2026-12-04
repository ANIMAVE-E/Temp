# Creating Elements

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-creating-elements

Selecting elements in the previous topic works only on things already present in the page.

Creating elements is how JavaScript builds entirely new content that didn't exist in the original HTML at all such as a new list item added in response to user input.

![createElement builds an element and appendChild places it](../images/js-creating-elements/1789452209014-368500614.png)

*A new element needs both steps to actually appear on the page*

---

## 1. Creating An Element With createElement

document.createElement takes a tag name and returns a brand new element object that isn't attached to the page anywhere yet.

> 💡 **What Is createElement?**
> 
> createElement is a DOM method that builds a new element object in memory given a tag name like div or button. The returned element exists as a standalone object and has no effect on the visible page until it's explicitly attached somewhere in the DOM tree.

```javascript
// const newParagraph = document.createElement("p") creates a detached paragraph element
console.log("createElement builds a new element that starts out completely detached");
```

---

## 2. A New Element Starts Out Detached

An element returned by createElement has no parent and doesn't appear anywhere on the actual page until something explicitly places it into the existing DOM tree.

![A freshly created element isn't part of the visible tree yet](../images/js-creating-elements/1789452209813-905913759.png)

*It stays invisible until explicitly attached somewhere*

---

## 3. Attaching An Element To The Page

Several methods exist for actually placing a created element into the DOM tree and each one controls exactly where relative to an existing parent or sibling the new element ends up.

![Several methods control exactly where a new element lands](../images/js-creating-elements/1789452210378-385739071.png)

*Each one places the element relative to a parent or sibling differently*

| Method | Where It Places The Element |
|---|---|
| appendChild | as the last child of the given parent |
| prepend | as the first child of the given parent |
| insertBefore | immediately before a specific existing child |

---

## 4. Filling An Element With Content

A newly created element usually needs actual content inside it and textContent versus innerHTML are the two most common ways to fill that content in.

![textContent treats input as plain text while innerHTML parses it as markup](../images/js-creating-elements/1789452210961-67243407.png)

*Choosing correctly between them matters for safety*

```javascript
// newParagraph.textContent = "Hello world" sets safe plain text content
// newParagraph.innerHTML = "<strong>Hello</strong> world" parses the string as real HTML markup
console.log("textContent is always safer than innerHTML for untrusted text");
```

> **innerHTML Can Introduce Security Risks**
> 
> Setting innerHTML with untrusted user provided text can inject real executable markup into the page which is a classic cross site scripting risk that textContent completely avoids.

---

## 5. Setting Attributes On A New Element

setAttribute assigns any attribute to a newly created element and many common attributes like id and className are also available as direct properties on the element itself.

```javascript
// newParagraph.setAttribute("data-role", "greeting") sets a custom attribute
// newParagraph.className = "greeting-text" sets the class attribute directly as a property
console.log("attributes can be set through setAttribute or through matching direct properties");
```

> 💡 **An Analogy For Creating Elements**
> 
> Creating an element is like building a piece of furniture in a workshop before it's ever brought into the actual room. The furniture exists and is fully assembled but nobody sees it until it's physically carried in and placed somewhere.

---

## 6. Creating Multiple Elements At Once With A Loop

Building several similar elements is commonly done in a loop where each iteration creates one element fills its content and appends it before moving on to the next.

```javascript
let items = ["first", "second", "third"];
// items.forEach((text) => {
//     const li = document.createElement("li");
//     li.textContent = text;
//     list.appendChild(li);
// });
console.log("looping through data to build repeated elements is an extremely common pattern");
```

---

## 7. Cloning An Existing Element

cloneNode duplicates an existing element instead of building one from scratch and it accepts a boolean deciding whether the clone should also include that element's descendants.

```javascript
// const copy = existingElement.cloneNode(true) deep clones including all descendants
// const shallowCopy = existingElement.cloneNode(false) clones only the element itself
console.log("cloneNode duplicates a real existing element instead of building a fresh one");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| document.createElement(tag) | builds a new detached element in memory |
| textContent | sets plain text content safely |
| innerHTML | parses a string as real markup which can be risky with untrusted input |
| appendChild or prepend | attaches the new element somewhere in the visible DOM tree |

---

## 9. Common Mistakes

- Forgetting to actually attach a newly created element anywhere on the page
- Using innerHTML with untrusted user provided text instead of textContent
- Setting content before creating the element or in the wrong order entirely
- Rebuilding elements one by one in a loop instead of batching DOM updates when performance matters

---

## 10. Key Takeaways

- createElement builds a new element that starts out completely detached
- An element must be explicitly attached with something like appendChild to actually appear
- textContent sets plain text safely while innerHTML parses a string as real markup
- setAttribute or direct properties assign attributes to a newly created element
- Building several similar elements in a loop is a common and natural pattern

