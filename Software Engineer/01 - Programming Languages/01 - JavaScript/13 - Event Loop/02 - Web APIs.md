# Web APIs

*JavaScript › Event Loop*

Source: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-web-apis

The previous topic showed the call stack only ever handles JavaScript's own synchronous code and hands a scheduled callback off elsewhere while it waits.

Web APIs are exactly that elsewhere since they're features the browser itself provides outside the JavaScript engine including timers network requests and the DOM.

![The JavaScript engine and the browser's Web APIs are separate](../images/js-web-apis/1789450871616-970621526.png)

*Web APIs handle things the engine itself was never built to do*

---

## 1. What A Web API Actually Is

A Web API is a feature the browser provides to JavaScript that isn't actually part of the JavaScript language itself such as setTimeout fetch and the entire DOM.

> 💡 **What Is A Web API?**
> 
> A Web API is a capability the browser exposes to JavaScript code that lives outside the JavaScript engine itself. Timers network requests and DOM manipulation are all handled by the browser rather than by the engine that runs your actual JavaScript statements.

---

## 2. Why setTimeout Isn't Part Of JavaScript Itself

setTimeout feels like a core language feature since it's used constantly but it's actually provided by the surrounding environment which is exactly why it behaves slightly differently between a browser and Node.

```javascript
console.log(typeof setTimeout); // function, but it comes from the runtime not the language spec itself
```

---

## 3. How A Web API Hands Work Off

Calling setTimeout doesn't keep the timer itself running on the call stack since the browser manages the actual waiting separately and only queues the callback once that timer finishes.

![The timer runs outside the JavaScript engine entirely](../images/js-web-apis/1789450872411-431274043.png)

*Only the finished callback gets handed back to run*

```javascript
console.log("start");
setTimeout(() => {
    console.log("this callback is queued once the timer finishes");
}, 10);
console.log("end");
// logs start then end then the callback message
```

---

## 4. Node Provides Its Own Equivalent APIs

Node has no browser and therefore no actual Web APIs but it provides its own similar set of capabilities through its runtime including timers and file system access built on the same underlying idea.

![Node's own runtime APIs mirror the browser's Web APIs](../images/js-web-apis/1789450873010-83817543.png)

*Both exist outside the core JavaScript engine itself*

```javascript
const fs = require("fs");
console.log(typeof fs.readFile); // function, provided by Node's own runtime not the language itself
```

---

## 5. Common Categories Of Web API

Web APIs cover a wide range of browser functionality grouped loosely into a few broad categories each covered later in this course in much greater detail.

![Timers network requests and the DOM are all separate categories](../images/js-web-apis/1789450873615-684338192.png)

*Each one is covered in its own dedicated module later in this course*

| Category | Examples |
|---|---|
| Timers | setTimeout and setInterval |
| Network | fetch and XMLHttpRequest |
| DOM and events | document.querySelector and addEventListener |
| Storage | localStorage and sessionStorage |

---

## 6. Why This Separation Matters

Understanding that a Web API runs outside the engine explains exactly why asynchronous code doesn't block the call stack since the actual waiting never happens on that stack in the first place.

```javascript
function slowSyncLoop() {
    let total = 0;
    for (let i = 0; i < 1e6; i++) total += i;
    return total;
}
console.log("a synchronous loop like this really does block the stack");
console.log(slowSyncLoop());
console.log("a Web API timer never blocks it the same way");
```

> 💡 **An Analogy For Web APIs**
> 
> A Web API is like handing a package to a courier service instead of standing at the door waiting for it to arrive yourself. You're free to keep working and the courier simply notifies you the moment the package is actually ready.

---

## 7. Web APIs Are Not Part Of The ECMAScript Specification

The official JavaScript language specification covers syntax and core built in objects but timers fetch and the DOM are all defined by completely separate specifications maintained by browser vendors instead.

- The core language including variables functions and classes comes from ECMAScript
- setTimeout and setInterval come from the HTML specification rather than ECMAScript
- fetch comes from its own separate specification maintained alongside HTML
- The DOM comes from an entirely separate specification describing how documents are structured

---

## 8. A Quick Reference Table

| Environment | Where Async Capabilities Come From |
|---|---|
| Browser | Web APIs defined by HTML and related specifications |
| Node | Node's own runtime built on the libuv library |
| Both | the core JavaScript engine handling the language itself |

---

## 9. Common Mistakes

- Assuming setTimeout and fetch are core JavaScript language features
- Expecting identical Web API behavior between a browser and Node
- Forgetting Node provides its own runtime APIs rather than actual browser Web APIs
- Confusing the JavaScript engine itself with the surrounding environment running it

---

## 10. Key Takeaways

- A Web API is a capability the browser provides outside the JavaScript engine itself
- setTimeout fetch and the DOM are all Web APIs rather than core language features
- The browser manages the actual waiting for a Web API separately from the call stack
- Node provides its own equivalent runtime APIs since it has no actual browser Web APIs
- The ECMAScript specification covers the language while Web APIs come from separate specifications

