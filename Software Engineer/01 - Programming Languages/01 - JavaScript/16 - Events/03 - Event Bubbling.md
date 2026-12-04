# Event Bubbling

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-event-bubbling

The previous topic showed target and currentTarget can differ without fully explaining why.

Event bubbling is exactly that reason since most events don't just fire on the specific element clicked but travel upward through every single ancestor above it too.

![An event travels upward through every ancestor after firing](../images/js-event-bubbling/1789452920303-532763254.png)

*Each ancestor's matching listener gets its own chance to respond*

---

## 1. What Event Bubbling Actually Is

Event bubbling means an event doesn't stop at the specific element it originated from since it continues traveling upward through every single parent all the way to the very top of the document.

> 💡 **What Is Event Bubbling?**
> 
> Event bubbling is the default behavior where most events travel upward through every ancestor element after firing on the specific element they originated from. A listener on any ancestor along that path also gets a chance to respond to the exact same event.

---

## 2. Watching The Bubble Path

Clicking a deeply nested button sends that same click event traveling upward through every single ancestor in order all the way up to the document itself.

![A click travels upward through every ancestor in order](../images/js-event-bubbling/1789452921539-921311366.png)

*This exact path is what bubbling actually describes*

```javascript
// button inside card inside container: clicking button also triggers listeners on card and container
console.log("a click on a nested button bubbles upward through every ancestor in order");
```

---

## 3. Listeners On Every Level Run In Order

If every element along the path from the clicked button up to the top has its own click listener each one runs in order starting from the innermost element and moving outward.

![Listeners run in order from innermost to outermost](../images/js-event-bubbling/1789452922136-908816760.png)

*This is the direct visible effect of event bubbling*

```javascript
let order = [];
function onButton() { order.push("button"); }
function onCard() { order.push("card"); }
function onContainer() { order.push("container"); }
onButton();
onCard();
onContainer();
console.log("bubbling order:", order);
```

---

## 4. Not Every Event Type Bubbles

Most events like click and keydown do bubble by default but a few specific ones such as focus and blur don't which means a listener on a parent won't automatically catch them the same way.

![Some common event types are exceptions to bubbling](../images/js-event-bubbling/1789452922718-881860362.png)

*focus and blur specifically don't bubble by default*

| Event Type | Bubbles |
|---|---|
| click | yes |
| keydown | yes |
| focus | no |
| blur | no |

---

## 5. Checking Whether An Event Bubbles

The bubbles property on an event object reports directly whether that specific event type actually bubbles which removes any guesswork about a particular event's behavior.

```javascript
function checkBubbling(event) {
    console.log(event.type, "bubbles:", event.bubbles);
}
checkBubbling({ type: "click", bubbles: true });
checkBubbling({ type: "focus", bubbles: false });
```

> 💡 **An Analogy For Event Bubbling**
> 
> Event bubbling is like a ripple spreading outward from a stone dropped in a pond rather than staying confined to the exact point of impact. Every surrounding ring still feels that same ripple as it travels further out.

---

## 6. Why Bubbling Matters In Practice

Bubbling is exactly what makes event delegation possible since a single listener on a parent can catch and respond to events from many descendant elements without needing a separate listener attached to each one individually.

> **Event Delegation Builds Directly On Bubbling**
> 
> A later topic in this module covers event delegation in depth but the core idea relies entirely on bubbling letting one parent listener catch events from any of its descendants.

---

## 7. focusin And focusout Bubble Even Though focus And blur Don't

focus and blur have bubbling equivalents named focusin and focusout which fire at the same moment but do travel upward through ancestors making them the right choice when bubbling behavior is actually needed for focus changes.

```javascript
function checkBubbling(event) {
    console.log(event.type, "bubbles:", event.bubbles);
}
checkBubbling({ type: "focus", bubbles: false });
checkBubbling({ type: "focusin", bubbles: true });
```

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Bubbling | an event travels upward through every ancestor after firing |
| Order | listeners run from the innermost element outward |
| event.bubbles | reports whether a specific event type actually bubbles |
| Exceptions | focus and blur are common events that don't bubble |

---

## 9. Common Mistakes

- Assuming every single event type bubbles the same way click does
- Forgetting a listener on a parent still runs even when a descendant was the actual target
- Expecting bubbling order to run outward to inward instead of the reverse
- Not realizing event delegation relies entirely on this exact bubbling behavior

---

## 10. Key Takeaways

- Event bubbling sends most events traveling upward through every ancestor after firing
- Listeners along that path run in order starting from the innermost element
- Not every event type bubbles since focus and blur are common exceptions
- event.bubbles reports directly whether a given event type actually bubbles
- Bubbling is the foundation event delegation is built entirely on top of

