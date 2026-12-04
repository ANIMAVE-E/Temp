# JavaScript

*skill roadmap* · about 220 hours · Languages / Platforms, Web Development, Absolute Beginners

> Step by step guide to learning JavaScript in 2026

Source: https://roadmap.algorithmxlr8.io/javascript

JavaScript is the language of the web. It runs in every browser, on servers through Node.js and in many other places, from mobile apps to desktop tools.
This roadmap takes you from your first variable to async code, modules, testing and tooling. Learn the language itself first, then pick the environment you want to work in.

## 1. Getting Started

### Overview

Set up a place to write and run code, and learn how JavaScript gets executed. A few minutes here saves hours of confusion later.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

- *official*: [MDN: JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript)
- *article*: [JavaScript](https://en.wikipedia.org/wiki/JavaScript)

### What is JavaScript?

A high level, dynamically typed language standardized as ECMAScript. Engines like V8 and SpiderMonkey run it.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

- *article*: [ECMAScript](https://en.wikipedia.org/wiki/ECMAScript)

### Browser console

Open the developer tools and run code instantly. It is the fastest way to experiment and inspect values.

- *official*: [MDN: Console](https://developer.mozilla.org/en-US/docs/Web/API/console)

### Code editor

Install a modern editor with syntax highlighting and linting. VS Code is the common choice.

### Running with Node.js

Node lets you run scripts outside the browser. Learn node file.js and the interactive REPL.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [Node.js](https://nodejs.org/)

### Script tags and modules

Load scripts in a page with script tags, and learn the difference between classic scripts and type module.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

## 2. Language Basics

### Overview *(rec)*

The building blocks every program uses. Take your time here because everything else sits on top.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-variables

- *official*: [MDN: JavaScript Guide](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide)

### Variables

Declare values with let and const and understand why var is mostly avoided. Learn naming rules and scope basics.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-variables

- *official*: [MDN: Grammar and types](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Grammar_and_types)

### Data types

Strings, numbers, booleans, null, undefined, symbols and bigints. Know which are primitives and which are objects.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-data-types

- *official*: [MDN: Data structures](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Data_structures)

### Type coercion

JavaScript converts values automatically in some operations. Learn the rules and prefer strict equality.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-type-coercion

### Operators

Arithmetic, comparison, logical, ternary, nullish coalescing and optional chaining.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-operators

### Conditionals

if, else, switch and truthy or falsy values. Learn what counts as false in a condition.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-conditions

### Loops

for, while, do while, for of and for in. Know when each is the right fit.

Lesson: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-loops

### Template literals

Build strings with embedded expressions and multi line text using backtick strings.

## 3. Functions

### Overview *(rec)*

Functions are first class values in JavaScript. Mastering them is the biggest step toward writing clean code.

Lesson: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-function-declaration

- *official*: [MDN: Functions](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Functions)

### Declarations and expressions

Learn function declarations, function expressions and how hoisting treats each one.

Lesson: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-function-declaration

### Arrow functions

A short syntax that also keeps the surrounding this value. Great for callbacks.

Lesson: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-arrow-functions

- *official*: [MDN: Arrow functions](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Functions/Arrow_functions)

### Parameters and defaults

Default values, rest parameters and arguments handling.

Lesson: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-default-parameters

### Scope

Global, function and block scope. Understand where a variable can be seen.

Lesson: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-lexical-scope

### Closures

A function that remembers variables from where it was created. Closures power callbacks, modules and many patterns.

Lesson: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-closures

- *official*: [MDN: Closures](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Closures)

### Higher order functions

Functions that take or return other functions. Think map, filter and reduce.

Lesson: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-higher-order-functions

### Recursion

A function that calls itself. Learn base cases and when recursion beats loops.

### More

#### checkpoint

Checkpoint: Language Core. You can write small programs with variables, control flow and reusable functions.

## 4. Objects and Arrays

### Overview *(rec)*

Almost all real data in JavaScript lives in objects and arrays. Learn to create, read and transform them confidently.

Lesson: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-array-basics

- *official*: [MDN: Working with objects](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Working_with_objects)

### Object basics

Properties, methods, computed keys and shorthand syntax. Learn how to read and update them safely.

Lesson: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-object-properties

### Destructuring

Pull values out of objects and arrays in one line. Works in parameters too.

Lesson: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-destructuring

- *official*: [MDN: Destructuring](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/Destructuring)

### Spread and rest

Copy and merge objects and arrays without mutating the original.

Lesson: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-spread-operator

### Array methods

map, filter, reduce, find, some, every, flat and sort. These replace most manual loops.

Lesson: https://algorithmxlr8.io/languages/javascript/module-5-arrays/js-array-methods

- *official*: [MDN: Array](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Array)

### Map and Set

Collections with better semantics than plain objects for keyed data and unique values.

Lesson: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-map-m21

- *official*: [MDN: Map](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Map)

### JSON

The data format of the web. Use JSON.parse and JSON.stringify and know their limits.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-json

- *official*: [MDN: JSON](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/JSON)

### Immutability

Prefer new copies over in place changes. Object.freeze and structuredClone help.

## 5. The this Keyword

### Overview *(rec)*

What this points to depends on how a function is called. It is a classic source of bugs, so learn the rules once.

Lesson: https://algorithmxlr8.io/languages/javascript/module-7-this/js-function-this

- *official*: [MDN: this](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/this)

### Binding rules

Default, implicit, explicit and new binding, and how arrow functions differ.

Lesson: https://algorithmxlr8.io/languages/javascript/module-7-this/js-bind

### call, apply and bind

Set this by hand when you need to.

Lesson: https://algorithmxlr8.io/languages/javascript/module-7-this/js-call

### Losing context

Why passing a method as a callback breaks, and the common fixes.

## 6. Prototypes and Classes

### Overview *(rec)*

JavaScript uses prototype based inheritance. Classes are a cleaner syntax on top of it.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-classes

- *official*: [MDN: Inheritance and the prototype chain](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Inheritance_and_the_prototype_chain)

### Prototype chain

How property lookup walks up through linked objects.

Lesson: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-prototype-chain

### Constructor functions

The older way to create objects with new. Still useful for understanding classes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-8-prototypes-inheritance/js-constructor-functions

### Classes

class, constructor, extends and super, plus static members.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-classes

- *official*: [MDN: Classes](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Classes)

### Private fields

Use the hash prefix for truly private state inside classes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-9-classes/js-private-fields

### Getters and setters

Computed properties that look like plain fields.

Lesson: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-getters-setters

### Composition over inheritance

Build behavior by combining small objects or functions instead of deep class trees.

Lesson: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-composition

## 7. Asynchronous JavaScript

### Overview *(rec)*

Network calls, timers and files all take time. Learn how to wait for them without freezing the program.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-synchronous-vs-asynchronous

- *official*: [MDN: Asynchronous JavaScript](https://developer.mozilla.org/en-US/docs/Learn/JavaScript/Asynchronous)

### Event loop

How the call stack, task queue and microtask queue decide what runs next.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-event-loop

- *article*: [Event loop](https://en.wikipedia.org/wiki/Event_loop)

### Callbacks

The original pattern. Understand callback hell so you can appreciate promises.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-callbacks

### Promises

Represent a future value. Chain with then and catch, and use Promise.all and Promise.allSettled.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-promises

- *official*: [MDN: Promise](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise)

### async and await

Write async code that reads top to bottom. Pair it with try and catch.

Lesson: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-asyncawait

- *official*: [MDN: async function](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/async_function)

### Timers

setTimeout, setInterval and requestAnimationFrame, and how to clear them.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-settimeout

### Fetch API

Make HTTP requests, read responses and handle errors and status codes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-fetch-api

- *official*: [MDN: Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API)

### AbortController

Cancel requests and other async work cleanly.

Lesson: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-abortcontroller

### More

#### checkpoint

Checkpoint: Async Ready. You can fetch data from an API and handle loading, success and failure properly.

## 8. Errors and Debugging

### Overview *(rec)*

Bugs are normal. Good developers find them fast and handle failures gracefully.

Lesson: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-error-types

- *official*: [MDN: Control flow and error handling](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Control_flow_and_error_handling)

### try, catch and finally

Catch exceptions and always clean up. Throw your own Error objects.

Lesson: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-try

### Custom errors

Extend Error to carry useful information about what went wrong.

Lesson: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-custom-errors

### Browser debugger

Breakpoints, step through, watch expressions and the network tab.

- *official*: [Chrome DevTools](https://developer.chrome.com/docs/devtools)

### Reading stack traces

Find the real source of a failure from the trace.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-call-stack

### Strict mode

Opt into safer language rules that turn silent mistakes into errors.

## 9. Modules

### Overview *(rec)*

Split code into files with clear boundaries. Modules keep large projects understandable.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-modules

- *official*: [MDN: JavaScript modules](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Modules)

### ES modules

import and export, default versus named exports and dynamic import.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-es-modules

### CommonJS

The older require system still common in Node.js projects.

Lesson: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-commonjs

### Package managers

npm, pnpm and Yarn install and version packages. Learn package.json and lock files.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-npm

- *official*: [npm Docs](https://docs.npmjs.com/)

### Bundlers

Vite, esbuild and others combine and optimize modules for the browser.

Lesson: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-code-splitting

- *official*: [Vite](https://vite.dev/)

## 10. The DOM and Browser

### Overview *(rec)*

In the browser JavaScript can read and change the page. This is where your code becomes visible.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-dom-basics

- *official*: [MDN: DOM](https://developer.mozilla.org/en-US/docs/Web/API/Document_Object_Model)

### Selecting elements

querySelector, querySelectorAll and traversing parent and child nodes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-selecting-elements

### Changing the page

Create, insert, remove and update elements, text and classes.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-updating-elements

### Events

Listen for clicks, input and keys. Learn bubbling, capturing and event delegation.

Lesson: https://algorithmxlr8.io/languages/javascript/module-16-events/js-event-listeners

- *official*: [MDN: Events](https://developer.mozilla.org/en-US/docs/Learn/JavaScript/Building_blocks/Events)

### Forms

Read input values, validate and prevent default submission.

Lesson: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-forms

### Web storage

localStorage and sessionStorage for small client side data.

Lesson: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-localstorage

- *official*: [MDN: Web Storage API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Storage_API)

### Observers

IntersectionObserver and MutationObserver react to changes efficiently.

### Web APIs

Geolocation, clipboard, notifications and more. Check support before relying on them.

Lesson: https://algorithmxlr8.io/languages/javascript/module-13-event-loop/js-web-apis

## 11. Modern JavaScript

### Overview *(rec)*

The language keeps improving every year. Know the useful features added since ES2015.

- *article*: [ECMAScript version history](https://en.wikipedia.org/wiki/ECMAScript_version_history)

### Optional chaining

Safely read deep properties with the question dot operator.

### Iterators and generators

Lazy sequences and custom iteration with function star.

Lesson: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-iterators

- *official*: [MDN: Iteration protocols](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Iteration_protocols)

### Symbols and Proxies

Advanced features for libraries and metaprogramming.

Lesson: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-symbol

### Intl and dates

Format dates, numbers and currencies for any locale.

- *official*: [MDN: Intl](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl)

### Temporal

The modern date and time API. Check browser and runtime support before depending on it.

## 12. Tooling and Quality

### Overview *(rec)*

Tools keep code consistent and catch mistakes before users do.

### ESLint

Find bugs and enforce rules in your code.

- *official*: [ESLint](https://eslint.org/)

### Prettier

Automatic formatting so teams stop arguing about style.

- *official*: [Prettier](https://prettier.io/)

### Git

Track changes and collaborate with other developers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git](https://git-scm.com/doc)

### Unit testing

Test functions with Vitest or Jest. Learn assertions, mocks and test structure.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-unit-testing

- *official*: [Vitest](https://vitest.dev/)

### End to end testing

Drive a real browser with Playwright to test full flows.

Lesson: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

- *official*: [Playwright](https://playwright.dev/)

### TypeScript

Add static types to catch a whole class of bugs early.

Lesson: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-types

- *official*: [TypeScript](https://www.typescriptlang.org/)

### More

#### checkpoint

Checkpoint: Professional Workflow. You can organize a project into modules, lint and test it, and keep history in Git.

## 13. Runtimes and Next Steps

### Overview *(rec)*

Choose where you want to apply JavaScript. Pick one path and build something real.

Lesson: https://algorithmxlr8.io/languages/javascript/module-19-javascript-runtime/js-runtime

### Node.js

Build servers, scripts and APIs with the most widely used server runtime.

Lesson: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-nodejs-runtime

- *official*: [Node.js Docs](https://nodejs.org/en/docs)

### Deno *(alt)*

A secure runtime with built in TypeScript and tooling.

- *official*: [Deno](https://deno.com/)

### Bun *(alt)*

A fast runtime and package manager in one tool.

- *official*: [Bun](https://bun.sh/)

### React

The most used UI library. A natural step for frontend work.

- *official*: [React](https://react.dev/)

### Vue and Svelte *(alt)*

Friendly alternatives with gentler learning curves.

### Express and Fastify

Web frameworks for building APIs on Node.js.

- *official*: [Express](https://expressjs.com/)

### Mobile and desktop *(opt)*

React Native and Electron let you reuse JavaScript skills on other platforms.

## FAQ

**How long does it take to learn JavaScript?**

You can write useful small programs in 2 to 3 months of steady practice. Being comfortable with async code, the browser and tooling usually takes 6 to 9 months. Build small projects along the way.

**Should I learn JavaScript or TypeScript first?**

Learn JavaScript first. TypeScript is JavaScript with types on top, so everything you learn here carries over. Once you are comfortable with the basics, adding TypeScript is a smooth next step.

**Do I need to learn a framework right away?**

No. Spend time with plain JavaScript and the DOM first. Frameworks make much more sense once you understand what they are abstracting away.

**Is JavaScript only for websites?**

Not at all. With Node.js, Deno and Bun you can build servers, command line tools and APIs. Frameworks also let you build mobile and desktop apps with it.

## Related roadmaps

- [typescript](typescript.md)
- [frontend](frontend.md)
- [nodejs](nodejs.md)
- [react](react.md)

