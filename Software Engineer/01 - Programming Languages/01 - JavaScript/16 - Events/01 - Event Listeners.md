# Event Listeners

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-event-listeners

Every DOM topic so far in this course changed a page's content but never actually reacted to something a person did on it.

Event listeners are what make a page interactive since they let JavaScript run specific code the moment a person clicks types or otherwise interacts with something on the page.

![addEventListener runs code in response to a user action](../images/js-event-listeners/1789452788355-936349910.png)

*This is exactly what makes a page interactive at all*

---

## 1. What addEventListener Actually Does

addEventListener registers a callback function on an element so that function runs automatically whenever a specific kind of event happens on it.

> 💡 **What Is An Event Listener?**
> 
> An event listener is a callback function registered on an element through addEventListener so that it runs automatically whenever a specific event like a click happens on that element. It's the primary mechanism connecting user interaction to actual JavaScript code.

![addEventListener takes an event type and a callback](../images/js-event-listeners/1789452789107-359666220.png)

*This is the core building block for reacting to user interaction*

```javascript
// button.addEventListener("click", () => console.log("button was clicked"));
console.log("addEventListener registers a callback that runs whenever the event actually happens");
```

---

## 2. Common Event Types

click is the most commonly used event type but many others exist for different kinds of interaction ranging from keyboard input to a form being submitted.

| Event Type | Fires When |
|---|---|
| click | an element is clicked |
| input | a form field's value changes as a person types |
| submit | a form is submitted |
| keydown | a key is pressed down |

---

## 3. Attaching Multiple Listeners To One Element

Unlike an older inline onclick style assignment addEventListener can register several independent listeners on the exact same element and every single one runs when the event fires.

![Several independent listeners can share one element](../images/js-event-listeners/1789452789656-898548524.png)

*Every one of them runs when the matching event fires*

```javascript
// button.addEventListener("click", () => console.log("first listener"));
// button.addEventListener("click", () => console.log("second listener"));
console.log("addEventListener supports registering multiple independent listeners on one element");
```

---

## 4. Removing A Listener With removeEventListener

removeEventListener unregisters a previously added listener but only works when given the exact same function reference originally passed to addEventListener which means an inline anonymous function can never actually be removed this way.

![removeEventListener needs the exact original function reference](../images/js-event-listeners/1789452790206-115402419.png)

*An inline anonymous function has no way to be targeted afterward*

```javascript
function handleClick() {
    console.log("handled");
}
// button.addEventListener("click", handleClick);
// button.removeEventListener("click", handleClick); // works since it's the same named function reference
console.log("removeEventListener requires the exact same function reference used when adding it");
```

> **Store The Function If Removal Might Be Needed**
> 
> A listener that might need to be removed later should always be defined as a named function stored in a variable rather than written inline so that exact same reference can be passed to removeEventListener afterward.

---

## 5. The Options Object

addEventListener accepts an optional third argument controlling details like whether the listener should run only once or during the capturing phase covered in a later topic.

```javascript
// button.addEventListener("click", handleClick, { once: true }); runs the listener a single time only
console.log("the options object controls details like running a listener only once");
```

> 💡 **An Analogy For Event Listeners**
> 
> An event listener is like a standing instruction left with a receptionist to notify you the moment a specific visitor arrives. You don't have to keep checking the door yourself since the notification happens automatically when that exact event occurs.

---

## 6. The Older onclick Style Assignment

Assigning a function directly to an element's onclick property still works but only ever supports one single handler at a time since a second assignment simply overwrites the first.

```javascript
// button.onclick = () => console.log("first"); // this gets overwritten below
// button.onclick = () => console.log("second"); // only this one actually remains
console.log("onclick assignment supports only one handler since a second assignment overwrites the first");
```

---

## 7. Listeners Run In The Order They Were Added

Multiple listeners registered on the same element for the same event run in exactly the order addEventListener was called for each one rather than in any other order.

```javascript
let order = [];
function first() { order.push("first"); }
function second() { order.push("second"); }
first();
second();
console.log("listeners run in registration order:", order);
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| addEventListener(type and callback) | registers a callback to run when that event fires |
| removeEventListener(type and callback) | unregisters a previously added listener by exact reference |
| The options object | controls details like running a listener only once |
| onclick style assignment | an older approach supporting only a single handler |

---

## 9. Common Mistakes

- Passing a new inline function to removeEventListener expecting it to match the original
- Forgetting addEventListener supports multiple independent listeners unlike onclick assignment
- Not storing a function reference when removal might realistically be needed later
- Assuming every event type behaves identically to click without checking its actual trigger

---

## 10. Key Takeaways

- addEventListener registers a callback to run when a specific event happens
- Multiple independent listeners can be attached to the same element
- removeEventListener requires the exact same function reference used to add it
- The options object controls details like limiting a listener to a single run
- onclick style assignment is older and only supports a single handler at a time

