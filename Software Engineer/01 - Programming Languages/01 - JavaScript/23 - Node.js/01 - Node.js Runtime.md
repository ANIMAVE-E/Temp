# Node.js Runtime

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

Every earlier module in this course ran JavaScript either directly in a browser or through examples that could technically run there too.

Node.js changes that entirely by taking the exact same JavaScript language and running it outside a browser on a server or a personal machine instead.

![Node.js pairs the V8 engine with extra APIs beyond what a browser offers](../images/js-nodejs-runtime/1789459274257-508567219.png)

*This lets the same JavaScript language run in entirely new environments*

---

## 1. What Node.js Actually Is

Node.js is a runtime built around Google's V8 engine that lets JavaScript run outside a browser with access to files networking and the underlying operating system.

```javascript
console.log("Hello from Node");
console.log(typeof process);
```

---

## 2. Node Versus A Browser Runtime

Both environments run the exact same core JavaScript language but each one exposes a completely different set of extra objects and APIs suited to its own purpose.

![The same core language runs inside two very different environments](../images/js-nodejs-runtime/1789459275081-203380042.png)

*A browser exposes document and window while Node exposes files and process*

```javascript
console.log(typeof document);
console.log(typeof window);
console.log(typeof process);
```

---

## 3. The Global Object In Node

Node offers its own global object simply called global which plays the exact same role window plays in a browser holding things available everywhere without an import.

![globalThis resolves to a different underlying object depending on the environment](../images/js-nodejs-runtime/1789459275683-96622787.png)

*Node resolves it to global while a browser resolves it to window*

```javascript
console.log(typeof globalThis);
console.log(typeof global);
global.myValue = 42;
console.log(myValue);
```

> 💡 **What Is Node.js?**
> 
> Node.js is a runtime built on the V8 engine letting JavaScript run outside a browser with access to files networking and the operating system. It shares the same core language a browser uses but exposes an entirely different set of built in APIs.

---

## 4. Running A File From The Command Line

A JavaScript file runs in Node simply by passing its filename to the node command from a terminal rather than needing any browser or html page at all.

![A plain .js file runs directly through the node command](../images/js-nodejs-runtime/1789459276234-352100666.png)

*No browser or html page is needed to execute it*

```javascript
console.log("This file runs through node directly");
console.log(process.argv[0]);
```

---

## 5. Why Node.js Matters

Using one language for both a browser interface and a server backend removes the need to context switch between two completely different languages while building the same application.

- Building servers and APIs entirely in JavaScript
- Writing command line tools and build scripts
- Running the exact same language on both a client and a server
- Powering the very tooling this course's examples were verified with

---

## 6. Node Uses The Same V8 Engine As Chrome

V8 is the exact same JavaScript engine Google Chrome uses internally which means the core language performance and behavior stays consistent between the two environments.

```javascript
function fib(n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}
console.log(fib(10));
```

> **Node Adds APIs V8 Doesn't Provide**
> 
> V8 alone only understands the JavaScript language itself while Node wraps it with extra APIs like file system access that V8 has no built in concept of.

---

## 7. An Analogy For Node.js

Node.js behaves like the exact same car engine dropped into a completely different vehicle chassis built for an entirely different kind of driving.

> 💡 **An Analogy For Node.js**
> 
> Node.js is like taking the exact same engine that powers a race car and installing it inside a delivery truck instead. The engine itself works identically while everything built around it serves an entirely different purpose.

---

## 8. Checking A Node Installation

Node exposes its own version and platform details through the process object which is a quick way to confirm exactly what environment a script is currently running inside.

```javascript
console.log(process.version);
console.log(process.platform);
```

---

## 9. Common Mistakes

- Expecting document or window to exist inside a Node script
- Assuming Node and a browser share every single built in API
- Forgetting Node scripts run through the terminal rather than a browser tab
- Confusing V8 the engine with Node.js the broader runtime built around it

---

## 10. Key Takeaways

- Node.js is a runtime built on V8 letting JavaScript run outside a browser
- Node exposes file system networking and process APIs a browser does not
- globalThis resolves to global in Node and to window in a browser
- A plain .js file runs through the node command from a terminal
- Node and a browser share the same core language but very different surrounding APIs

