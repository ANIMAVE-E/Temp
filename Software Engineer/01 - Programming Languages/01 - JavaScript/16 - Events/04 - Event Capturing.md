# Event Capturing

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-event-capturing

Bubbling in the previous topic described an event traveling upward from where it fired all the way to the top of the document.

Capturing is the less commonly used opposite phase where an event actually starts at the very top and travels downward toward the target before bubbling ever begins.

![Capturing travels downward toward the actual target first](../images/js-event-capturing/1789452997345-739940496.png)

*This happens before the more familiar bubbling phase begins*

---

## 1. The Full Three Phase Event Flow

Every event actually goes through three distinct phases in order starting with capturing downward then the target phase at the element itself and finally bubbling back upward.

> 💡 **What Is Event Capturing?**
> 
> Event capturing is the first of three phases an event goes through and travels from the top of the document downward toward the element that triggered it. It happens before the target phase and the more commonly used bubbling phase that follows it.

![Every event goes through three distinct phases](../images/js-event-capturing/1789452998211-426042494.png)

*Capturing then the target phase then bubbling*

---

## 2. Choosing Capturing With addEventListener's Third Argument

Passing true as addEventListener's third argument registers a listener that runs during the capturing phase instead of the default bubbling phase most listeners use.

![The third argument decides which phase a listener runs in](../images/js-event-capturing/1789452998795-914669302.png)

*true selects capturing while false or omitting it selects bubbling*

```javascript
// container.addEventListener("click", handler, true); runs during capturing
// container.addEventListener("click", handler); runs during bubbling by default
console.log("the third argument to addEventListener chooses capturing versus bubbling");
```

---

## 3. Watching The Full Order Play Out

With capturing listeners on outer elements and bubbling listeners also present the full sequence runs outer capturing listeners first then the target itself then outer bubbling listeners afterward.

![Capturing runs outer to inner then bubbling runs inner to outer](../images/js-event-capturing/1789452999344-959144527.png)

*The target's own listener sits right in between the two phases*

```javascript
let order = [];
function containerCapture() { order.push("container capture"); }
function cardCapture() { order.push("card capture"); }
function buttonTarget() { order.push("button target"); }
function cardBubble() { order.push("card bubble"); }
function containerBubble() { order.push("container bubble"); }
containerCapture();
cardCapture();
buttonTarget();
cardBubble();
containerBubble();
console.log("full three phase order:", order);
```

---

## 4. Why Capturing Is Used Less Often

Bubbling matches how most people naturally think about event flow starting from the specific element interacted with which is exactly why the vast majority of real code sticks with the default bubbling phase instead.

> **Capturing Has Legitimate Specific Uses**
> 
> Capturing is occasionally useful for intercepting an event before it ever reaches its actual target such as a global handler that needs to run before any more specific descendant listener gets a chance to respond.

> 💡 **An Analogy For Event Capturing**
> 
> Event capturing is like mail passing through a sorting facility on its way down to a specific mailbox before that mailbox owner ever sees it. Bubbling is the reply traveling back up through that same facility afterward.

---

## 5. Using The Options Object Instead Of A Boolean

The modern options object form of addEventListener's third argument can specify capture as a named property which reads more clearly than a bare boolean while behaving identically.

```javascript
// container.addEventListener("click", handler, { capture: true }); identical to passing true directly
console.log("the options object form spells out capture explicitly instead of a bare boolean");
```

---

## 6. A Practical Use Case For Capturing

A capturing listener at the very top of the document is sometimes used to log or measure every interaction across an entire page before any more specific descendant listener has a chance to run or stop it.

```javascript
function logEveryInteraction(elementName) {
    console.log("logged before any specific listener runs on", elementName);
}
logEveryInteraction("button");
```

---

## 7. Mixing Capturing And Bubbling Listeners On The Same Element

A single element can register both a capturing and a bubbling listener for the exact same event type since the third argument keeps them completely independent of each other.

```javascript
// container.addEventListener("click", captureHandler, true);
// container.addEventListener("click", bubbleHandler, false);
console.log("the same element can hold independent capturing and bubbling listeners for one event type");
```

---

## 8. A Quick Reference Table

| Phase | Direction | How To Select It |
|---|---|---|
| Capturing | top of the document down toward the target | pass true or capture true as the third argument |
| Target | at the element the event actually originated from | the default behavior at that exact element |
| Bubbling | the target back up toward the top | pass false omit the argument or capture false |

---

## 9. Common Mistakes

- Forgetting addEventListener defaults to bubbling unless capturing is explicitly requested
- Assuming capturing listeners run after bubbling ones instead of before them
- Mixing up the boolean and options object forms of the third argument
- Reaching for capturing when the default bubbling phase would have worked just as well

---

## 10. Key Takeaways

- Every event goes through capturing then the target phase then bubbling in that order
- Capturing travels downward from the top of the document toward the actual target
- Passing true or capture true as addEventListener's third argument selects capturing
- Most real code sticks with the default bubbling phase since it feels more natural
- Capturing still has legitimate uses like intercepting an event before a descendant sees it

