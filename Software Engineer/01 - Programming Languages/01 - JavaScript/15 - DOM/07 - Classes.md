# Classes

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-classes-m15

Module 9's classes topic covered JavaScript's own class keyword for building constructors and objects which has nothing to do with what this topic covers.

This topic is specifically about CSS class names on a DOM element and the classList property JavaScript provides for managing them cleanly.

![This topic covers CSS classes not JavaScript class syntax](../images/js-classes-m15/1789452493146-604261395.png)

*The two share a name but are completely unrelated concepts*

---

## 1. What classList Actually Is

classList is a property every element has that represents its current set of CSS class names and provides dedicated methods for adding removing and checking them individually.

> 💡 **What Is classList?**
> 
> classList is a property on every DOM element that represents its current CSS class names as a special collection. It provides methods like add remove toggle and contains that manage individual class names without needing to manually parse or rebuild the whole class attribute string.

![classList manages individual CSS class names cleanly](../images/js-classes-m15/1789452493943-49033802.png)

*It avoids manually parsing or rebuilding a whole class string*

---

## 2. Adding And Removing A Class

add and remove each take one or more class name strings and apply that exact change without disturbing any of the element's other existing classes.

![add remove toggle and contains cover nearly everything needed](../images/js-classes-m15/1789452494509-412234306.png)

*Each one manages class names without disturbing the others*

```javascript
// card.classList.add("highlighted") adds highlighted without removing any existing classes
// card.classList.remove("highlighted") removes just that one class
console.log("add and remove change one class without disturbing any of the others");
```

---

## 3. Toggling A Class

toggle checks whether a class is currently present and removes it if so or adds it if not which is exactly the pattern needed for something like a menu that opens and closes.

![toggle flips a class based on whether it's currently present](../images/js-classes-m15/1789452495092-582978003.png)

*This single call replaces a manual contains and add or remove check*

```javascript
// menu.classList.toggle("open") flips the open class on or off each time it's called
console.log("toggle removes a present class or adds a missing one in a single call");
```

---

## 4. Checking Whether A Class Is Present

contains returns a boolean indicating whether a specific class name currently exists on the element which is the correct way to check state before deciding how to respond.

```javascript
function describeState(hasClass) {
    return hasClass ? "menu is currently open" : "menu is currently closed";
    // menu.classList.contains("open") would provide the real boolean here
}
console.log(describeState(true));
console.log(describeState(false));
```

---

## 5. Toggling With A Forced State

toggle accepts an optional second boolean argument that forces the class to be added when true or removed when false regardless of whether it was already present.

```javascript
// menu.classList.toggle("open", true) always adds open regardless of its current state
// menu.classList.toggle("open", false) always removes open regardless of its current state
console.log("a second boolean argument to toggle forces the class one way or the other");
```

> 💡 **An Analogy For classList**
> 
> classList is like a labeled set of light switches on a single panel rather than one long tangled cord representing every light at once. Flipping one switch affects only that specific light without disturbing any of the others.

---

## 6. Why classList Is Better Than Manipulating className Directly

The older className property holds every class as one plain string which means adding or removing a single class manually requires careful string manipulation that classList avoids entirely.

```javascript
// element.className = "card highlighted active" replaces the entire class string at once
// element.classList.add("highlighted") only affects that one class safely
console.log("classList avoids the manual string manipulation className would otherwise require");
```

---

## 7. Working With Several Elements At Once

Applying the same class change to a group of selected elements usually means looping through them since classList methods only ever operate on the single element they're called on.

```javascript
let items = [{ active: false }, { active: false }, { active: false }];
items.forEach((item) => { item.active = true; }); // standing in for cards.forEach((card) => card.classList.add("active"))
console.log("all items updated:", items.every((item) => item.active));
```

---

## 8. A Quick Reference Table

| Method | Effect |
|---|---|
| add | adds one or more classes without affecting existing ones |
| remove | removes one or more specific classes |
| toggle | adds a missing class or removes a present one |
| contains | returns whether a specific class is currently present |

---

## 9. Common Mistakes

- Confusing this topic's classList with Module 9's completely unrelated JavaScript class syntax
- Manipulating className directly instead of using classList's dedicated methods
- Forgetting toggle's optional second argument forces a specific state regardless of the current one
- Checking a class's presence manually instead of using the simpler contains method

---

## 10. Key Takeaways

- classList manages an element's CSS class names through dedicated methods
- add and remove each change one class without disturbing the others
- toggle flips a class based on its current presence or forces a specific state
- contains checks whether a specific class name is currently present
- classList avoids the manual string manipulation the older className property requires

