# stopPropagation

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-stoppropagation

preventDefault in the previous topic cancels a browser's default action without affecting how the event actually travels through the DOM.

stopPropagation does the opposite job entirely since it halts an event's travel through capturing or bubbling while leaving the browser's default action completely untouched.

![stopPropagation halts an event's travel immediately](../images/js-stoppropagation/1789453197827-114566870.png)

*Ancestors further along its path never actually see it*

---

## 1. What stopPropagation Actually Does

stopPropagation is a method on the event object that immediately stops an event from continuing to travel through the capturing or bubbling phases covered earlier in this module.

> 💡 **What Is stopPropagation?**
> 
> stopPropagation is a method called on an event object that stops it from continuing to travel through capturing or bubbling. Any listener on an ancestor further along that path simply never runs for this particular event once stopPropagation has been called.

---

## 2. Watching stopPropagation Block A Bubbling Listener

Calling stopPropagation inside a button's own click listener stops that same event from ever reaching a card's listener sitting above it even though bubbling would normally deliver it there.

![stopPropagation prevents an ancestor's listener from ever running](../images/js-stoppropagation/1789453198610-343869910.png)

*The card's listener simply never sees this particular event*

```javascript
let cardListenerRan = false;
function buttonClick(event) {
    // event.stopPropagation();
    console.log("button's own listener still ran normally");
}
function cardClick() {
    cardListenerRan = true;
}
buttonClick({});
console.log("card listener ran:", cardListenerRan); // false since stopPropagation would have blocked it
```

---

## 3. stopImmediatePropagation Goes Even Further

stopImmediatePropagation stops travel to other elements exactly like stopPropagation but also stops any remaining listeners registered on that exact same element from running at all.

![stopImmediatePropagation adds one more level of stopping](../images/js-stoppropagation/1789453199211-699114438.png)

*It also blocks remaining listeners on that same element itself*

```javascript
let order = [];
function first() {
    order.push("first");
    // event.stopImmediatePropagation(); would prevent second from ever running
}
function second() {
    order.push("second");
}
first();
second();
console.log("order:", order);
```

---

## 4. stopPropagation Can Break Event Delegation

Since event delegation relies entirely on bubbling calling stopPropagation on a child completely prevents a parent's delegated listener from ever running for that particular event.

![stopPropagation on a child blocks a delegated parent listener entirely](../images/js-stoppropagation/1789453199778-127648209.png)

*This is a real conflict worth watching for when both patterns are used together*

> **Be Careful Combining The Two Patterns**
> 
> Reaching for stopPropagation inside code that lives underneath a delegated listener can silently break that delegation entirely which is a subtle bug worth watching for specifically.

---

## 5. A Legitimate Use Case

stopPropagation is genuinely useful when a nested interactive element needs to handle its own click without triggering a broader handler on an ancestor such as a delete icon inside a clickable card.

```javascript
function deleteIconClick() {
    // event.stopPropagation(); prevents the card's own click handler from also firing
    console.log("delete icon handled its own click without triggering the card's handler");
}
deleteIconClick();
```

> 💡 **An Analogy For stopPropagation**
> 
> stopPropagation is like stopping a rumor from spreading any further once it reaches a specific person rather than letting it continue passing along to everyone else down the line. Everyone before that point still heard it normally.

---

## 6. stopPropagation Doesn't Stop Sibling Listeners On The Same Element

stopPropagation alone still lets every other listener registered on the exact same element run normally since it only blocks travel to a different element entirely rather than affecting that element's own remaining listeners.

```javascript
let order = [];
function first() {
    order.push("first");
    // event.stopPropagation(); still lets second run since it's on the same element
}
function second() {
    order.push("second");
}
first();
second();
console.log("both still ran on the same element:", order);
```

---

## 7. Using Both Methods Together

preventDefault and stopPropagation can both be called inside a single handler when both the browser's default action and further travel need to be stopped for the same event.

```javascript
function handleClick() {
    // event.preventDefault();
    // event.stopPropagation();
    console.log("both cancel their own separate aspect of the exact same event");
}
handleClick();
```

---

## 8. A Quick Reference Table

| Method | Effect |
|---|---|
| stopPropagation | stops an event from reaching ancestors further along its path |
| stopImmediatePropagation | also stops remaining listeners on the exact same element |
| preventDefault | cancels the browser's default action without affecting travel |
| Neither called | the event travels and triggers default behavior normally |

---

## 9. Common Mistakes

- Confusing stopPropagation with preventDefault since they solve different problems
- Calling stopPropagation and accidentally breaking a delegated listener on a parent
- Forgetting stopImmediatePropagation also blocks remaining listeners on the same element
- Reaching for stopPropagation as a default habit instead of only when genuinely needed

---

## 10. Key Takeaways

- stopPropagation halts an event's travel through capturing or bubbling immediately
- stopImmediatePropagation also blocks remaining listeners on that same element
- stopPropagation and preventDefault control two genuinely different aspects of an event
- Calling stopPropagation on a child can silently break a delegated listener on a parent
- A legitimate use is letting a nested interactive element handle its own click independently

