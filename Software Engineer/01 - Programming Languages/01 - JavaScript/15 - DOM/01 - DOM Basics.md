# DOM Basics

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-dom-basics

Every module so far in this course has run entirely inside a script with no actual web page attached to it at all.

The DOM is the bridge between JavaScript and an actual page since it's the structured object representation of a document that JavaScript can read from and write to directly.

![The browser builds a tree of objects from HTML](../images/js-dom-basics/1789452085982-938859883.png)

*That tree is exactly what the DOM actually is*

---

## 1. What The DOM Actually Is

The DOM stands for Document Object Model and it's the browser's in memory representation of a page structured as a tree of objects that JavaScript can interact with directly.

> 💡 **What Is The DOM?**
> 
> The DOM is a tree shaped object representation of an HTML document that the browser builds and keeps in memory. Every element attribute and piece of text on a page becomes a corresponding object in this tree which JavaScript can read from and modify freely.

---

## 2. The DOM Is A Tree Structure

Starting from a single document object at the top every element nests underneath its parent forming a hierarchy that mirrors the nesting of tags in the original HTML.

![document sits at the top of the tree](../images/js-dom-basics/1789452086768-790872345.png)

*Every element nests underneath following the HTML's own structure*

```javascript
console.log("document represents the whole page as an object once loaded in a browser");
console.log("this exact object doesn't exist here since node has no DOM at all");
```

---

## 3. The DOM Is Not The Same Thing As HTML Source

The raw HTML text a server sends is just a string until the browser parses it and the actual DOM is the resulting tree of live objects rather than the text itself.

![HTML source text becomes a tree of objects once parsed](../images/js-dom-basics/1789452087348-331687144.png)

*The DOM is that object tree not the original text*

> **HTML Source Can Be Outdated Once Scripts Run**
> 
> Viewing a page's original HTML source shows what the server sent but the live DOM can look completely different afterward once JavaScript has added removed or changed elements on the page.

---

## 4. The DOM Updates The Page Live

Changing the DOM through JavaScript doesn't just update an abstract in memory object since the browser immediately reflects that change visually on the actual page a person sees.

![Changing the DOM updates what's visually shown right away](../images/js-dom-basics/1789452087928-445291869.png)

*This live connection is exactly what makes interactive pages possible*

```javascript
// document.body.style.backgroundColor = "lightblue" would change the page's visible background instantly
console.log("DOM changes reflect on the page immediately in a real browser");
```

---

## 5. Where The DOM Comes From

The DOM isn't part of the JavaScript language itself since it's actually a separate specification implemented by browsers which is exactly the same Web API relationship covered earlier in this course.

- The core JavaScript language comes from the ECMAScript specification
- The DOM comes from its own separate specification describing how documents are structured
- A browser implements both together which is why DOM code only works in a browser or a browser like environment

---

## 6. Why Node Doesn't Have A DOM

Node runs JavaScript outside a browser entirely with no page to render at all which means the document and window objects central to DOM programming simply don't exist there.

```javascript
console.log(typeof document); // undefined, since there's no DOM at all in plain Node
```

> 💡 **An Analogy For The DOM**
> 
> The DOM is like a building's blueprint turned into an actual physical structure you can walk through and rearrange room by room. The blueprint alone is just a flat description while the DOM is the living structure JavaScript can actually reach into.

---

## 7. What The Rest Of This Module Covers

The remaining topics in this module cover selecting elements creating and removing them changing attributes and styles working with forms and moving through the tree using DOM traversal.

| Topic | Covers |
|---|---|
| Selecting elements | finding specific elements already on the page |
| Creating and updating elements | building new content and changing existing content |
| Attributes classes and styles | changing how an element looks or behaves |
| Forms and traversal | reading input and moving between related elements |

---

## 8. The DOM Isn't Just For HTML

XML documents can be represented as a DOM too since the underlying tree structured model isn't actually specific to HTML even though HTML is by far the most common use a JavaScript developer runs into.

- HTML documents are represented as an HTML DOM in every modern browser
- XML documents can be represented as an XML DOM using the same underlying tree concept
- The general DOM specification describes the tree model itself rather than any one specific document format

---

## 9. Common Mistakes

- Assuming DOM code will run the same way in a plain Node script as it does in a browser
- Confusing the DOM with the raw HTML source text a server originally sent
- Forgetting the DOM is defined by its own specification separate from core JavaScript
- Expecting document or window to exist in an environment without an actual browser

---

## 10. Key Takeaways

- The DOM is the browser's tree shaped object representation of a page
- It's built from parsed HTML but is a live tree of objects rather than raw text
- Changing the DOM through JavaScript updates what's visually shown immediately
- The DOM comes from its own specification separate from core JavaScript
- Node has no DOM at all since it runs outside a browser with no page to render

