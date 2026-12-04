# Mouse Events

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-mouse-events

Keyboard events in the previous topic covered reacting to key presses which is a completely different kind of interaction from pointer movement.

Mouse events cover exactly that pointer based interaction letting JavaScript react to clicking moving and hovering over elements on a page.

![Mouse interaction fires a whole family of related events](../images/js-mouse-events/1789453351858-597350536.png)

*This topic covers the most common ones in that family*

---

## 1. The Click Event Family

A single click actually fires three separate events in sequence starting with mousedown as the button goes down then mouseup as it comes back up and finally click itself.

> 💡 **What Are Mouse Events?**
> 
> Mouse events are events like click mousedown mouseup and mousemove that fire in response to pointer interaction. Some fire on a single click while others like mousemove fire continuously as the pointer moves and each carries coordinates describing exactly where it happened.

![A single click actually fires three separate events in order](../images/js-mouse-events/1789453352605-765311358.png)

*click itself is the last one in that specific sequence*

```javascript
let order = [];
function onMousedown() { order.push("mousedown"); }
function onMouseup() { order.push("mouseup"); }
function onClick() { order.push("click"); }
onMousedown();
onMouseup();
onClick();
console.log("click sequence:", order);
```

---

## 2. Reading Click Coordinates

A mouse event carries several coordinate properties reporting exactly where it happened relative to different reference points like the whole screen or just the browser's visible viewport.

```javascript
function describeClick(clientX, clientY, pageX, pageY) {
    console.log("relative to viewport:", clientX, clientY);
    console.log("relative to the full page including scroll:", pageX, pageY);
}
describeClick(100, 200, 100, 450); // pageY differs here since the page was scrolled
```

---

## 3. Hover Events

mouseenter fires once when the pointer enters an element and mouseleave fires once when it leaves which together cover the most common hover based interaction pattern.

![mouseenter and mouseleave bracket a hover interaction](../images/js-mouse-events/1789453353158-530751689.png)

*Each one fires exactly once per entry or exit*

```javascript
// card.addEventListener("mouseenter", () => card.classList.add("hovered"));
// card.addEventListener("mouseleave", () => card.classList.remove("hovered"));
console.log("mouseenter and mouseleave together implement a common hover pattern");
```

---

## 4. mouseenter Versus mouseover

mouseenter and mouseover sound similar but differ in one important way since mouseover bubbles and fires again for every nested child entered while mouseenter fires only once for the element it's attached to.

![mouseenter and mouseover differ specifically in bubbling](../images/js-mouse-events/1789453353805-149889157.png)

*This difference matters a lot once nested elements are involved*

> **mouseover Can Fire Unexpectedly Often**
> 
> Because mouseover bubbles and fires for every nested child entered a listener on a container can trigger repeatedly while moving across its own descendants which mouseenter deliberately avoids.

---

## 5. Tracking Continuous Movement With mousemove

mousemove fires continuously and rapidly as the pointer moves across an element which makes it useful for things like drawing but also means its handler needs to stay efficient since it can fire dozens of times per second.

```javascript
// element.addEventListener("mousemove", (event) => console.log(event.clientX, event.clientY));
console.log("mousemove fires continuously and rapidly as the pointer moves");
```

> 💡 **An Analogy For Mouse Events**
> 
> Mouse events are like a security camera reporting not just when someone enters a room but every small movement while they're inside it. Some events report a single moment while others report a continuous stream of activity.

---

## 6. Distinguishing Left Right And Middle Clicks

event.button reports which physical mouse button was actually used which matters since a right click and a left click both fire related events but usually need completely different handling.

```javascript
function describeButton(button) {
    if (button === 0) return "left button";
    if (button === 1) return "middle button";
    if (button === 2) return "right button";
}
console.log(describeButton(0));
console.log(describeButton(2));
```

---

## 7. Detecting A Double Click

dblclick fires when the same spot is clicked twice in quick succession and provides a dedicated event rather than requiring manual timing logic between two separate click events.

```javascript
// card.addEventListener("dblclick", () => console.log("double clicked"));
console.log("dblclick provides a dedicated event for two quick clicks in the same spot");
```

---

## 8. A Quick Reference Table

| Event | Fires |
|---|---|
| click | after a full press and release of a mouse button |
| mousedown and mouseup | as the button goes down and comes back up separately |
| mouseenter and mouseleave | once when the pointer enters or leaves without bubbling |
| mousemove | continuously and rapidly as the pointer moves |

---

## 9. Common Mistakes

- Confusing mouseenter with mouseover and getting unexpected repeated firing
- Writing an expensive mousemove handler that fires far too often to stay efficient
- Forgetting event.button distinguishes which physical mouse button was used
- Assuming click alone captures every detail mousedown and mouseup separately provide

---

## 10. Key Takeaways

- A single click actually fires mousedown mouseup and then click in sequence
- Mouse events carry coordinates describing exactly where the interaction happened
- mouseenter and mouseleave bracket hover without the bubbling mouseover has
- mousemove fires continuously and needs an efficient handler to stay performant
- event.button distinguishes which physical mouse button was actually used

