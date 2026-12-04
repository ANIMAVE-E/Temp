# Event Object

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-event-object

The previous topic registered callbacks with addEventListener without ever looking at what those callbacks actually receive when they run.

Every event listener callback automatically receives an event object carrying detailed information about exactly what happened and this topic looks at that object closely.

![Every listener callback automatically receives an event object](../images/js-event-object/1789452861452-546476934.png)

*That object carries detailed information about what happened*

---

## 1. What The Event Object Actually Is

The event object is automatically passed as the first argument to every event listener callback and carries information specific to whatever kind of event actually happened.

> 💡 **What Is The Event Object?**
> 
> The event object is automatically passed to every event listener callback as its first argument. It carries details about the event that occurred such as which element triggered it what type of event it was and additional information specific to that particular event type.

```javascript
function handleClick(event) {
    console.log("event object received:", typeof event);
}
handleClick({ type: "click" }); // simulating what a real click event object looks like
```

---

## 2. Common Properties Every Event Shares

A handful of properties appear on essentially every event object regardless of its specific type including what kind of event it was and exactly when it happened.

![Several properties appear on nearly every event object](../images/js-event-object/1789452862225-401484549.png)

*These stay consistent regardless of the specific event type*

| Property | Meaning |
|---|---|
| type | the exact name of the event such as click or keydown |
| target | the specific element the event actually originated from |
| currentTarget | the element the listener itself is attached to |
| timeStamp | when the event occurred relative to the page loading |

---

## 3. target Versus currentTarget

target is whatever specific element the event actually originated from while currentTarget is the element the listener itself is attached to and the two can differ once bubbling covered in a later topic is involved.

![target and currentTarget can point at different elements](../images/js-event-object/1789452862893-407066288.png)

*This matters once a listener sits on a parent rather than the exact element clicked*

```javascript
function handleClick(event) {
    console.log("target is whatever was actually clicked");
    console.log("currentTarget is the element the listener itself sits on");
}
handleClick({ target: "inner button", currentTarget: "outer container" });
```

---

## 4. Properties Specific To Certain Event Types

Beyond the shared properties every event carries some information depends entirely on the specific type of event that actually happened such as coordinates for a click or the key pressed for a keyboard event.

![Different event types carry genuinely different extra details](../images/js-event-object/1789452863562-505664773.png)

*A click carries coordinates while a keydown carries key information*

```javascript
// event.clientX and event.clientY give a click event's coordinates
// event.key gives which key was actually pressed for a keydown event
console.log("specific event types carry additional properties beyond the shared ones");
```

---

## 5. Reading The Event Object's Value In A Form Field

For a form field's input event target.value is the standard way to read whatever the field's current content actually is at the exact moment the event fired.

```javascript
function handleInput(event) {
    console.log("current field value:", event.target.value);
}
handleInput({ target: { value: "typed text" } }); // simulating a real input event
```

> 💡 **An Analogy For The Event Object**
> 
> The event object is like an incident report automatically filled out the moment something happens rather than requiring anyone to go looking for the details afterward. Everything relevant is already right there the instant the callback runs.

---

## 6. The Event Parameter's Name Is Just A Convention

Calling the parameter event or e is purely a naming convention rather than a requirement since JavaScript simply passes whatever object it has as the first argument regardless of what that parameter is called.

```javascript
function handleClick(e) {
    console.log("named e instead of event but works exactly the same way:", e.type);
}
handleClick({ type: "click" });
```

---

## 7. isTrusted Distinguishes Real From Synthetic Events

Every event object carries an isTrusted property that's true only for an event genuinely triggered by an actual user action and false for one dispatched programmatically through code.

```javascript
function handleClick(event) {
    console.log("was this a real user action:", event.isTrusted);
}
handleClick({ isTrusted: true });  // a genuine user click
handleClick({ isTrusted: false }); // an event dispatched programmatically instead
```

---

## 8. A Quick Reference Table

| Property | Common Use |
|---|---|
| type | checking exactly which event actually fired |
| target | reading the specific element the event originated from |
| currentTarget | reading the element the listener itself is attached to |
| target.value | reading a form field's current content during an input event |

---

## 9. Common Mistakes

- Confusing target with currentTarget once a listener sits on a parent element
- Forgetting the event parameter's name is just a convention rather than a requirement
- Assuming every event type carries the exact same specific properties as click
- Reading event.value directly instead of the correct event.target.value

---

## 10. Key Takeaways

- Every event listener callback automatically receives an event object as its first argument
- type target currentTarget and timeStamp appear on nearly every event object
- target is what actually triggered the event while currentTarget is where the listener sits
- Specific event types carry additional properties relevant to that particular kind of event
- The parameter name event or e is purely a naming convention

