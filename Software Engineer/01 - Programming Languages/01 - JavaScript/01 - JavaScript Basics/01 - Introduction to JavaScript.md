# Introduction to JavaScript

*JavaScript › JavaScript Basics*

Source: https://algorithmxlr8.io/languages/javascript/module-1-javascript-basics/js-introduction-to-javascript

Open almost any website today and click something and JavaScript is usually the reason it responds. It's what makes a menu slide open smoothly or a form check itself as you type or a price update without the whole page reloading.

This first topic gets you writing and running actual JavaScript before anything else. Everything else in this course builds on what you see here.

![The many places JavaScript actually runs today](../images/js-introduction-to-javascript/1789277156327-409193117.png)

*One language now powers websites and servers and mobile apps and desktop apps alike*

---

## 1. What JavaScript Actually Is

JavaScript is a programming language built to run inside a web browser and react to what a person does on a page. That's still its most common job today. It has also grown into something you can run on a server or your own computer through Node.js which this whole course uses.

A language like C++ gets compiled into a finished program before anyone runs it. JavaScript works differently. An engine reads your code and runs it directly wherever it's sitting.

> 💡 **What Is An Engine?**
> 
> An engine is the piece of software that actually reads JavaScript and carries out what it says. A browser has one built in. Node.js ships with one too. Without an engine somewhere JavaScript is just text sitting in a file doing nothing.

---

## 2. A Brief History Worth Knowing

Brendan Eich wrote the first version of JavaScript at Netscape in 1995. He had about ten days to do it before a browser release shipped. A few of the language's odder quirks trace straight back to that rushed timeline.

| Year | What Happened |
|---|---|
| 1995 | JavaScript is created at Netscape in about ten days |
| 1997 | The language is standardized as ECMAScript so other browsers can implement it too |
| 2009 | Node.js arrives and JavaScript can finally run outside a browser |
| 2015 | ES6 lands with classes and arrow functions and most of what modern JavaScript looks like |

> **Same Language Two Names**
> 
> ECMAScript is the name of the official specification. JavaScript is what everyone actually calls the language browsers and Node.js implement from that spec. You'll see both names used for the same thing.

---

## 3. Where JavaScript Runs

Every piece of JavaScript needs an engine to execute it. A browser carries its own engine wherever it goes. Node.js packages that same kind of engine so JavaScript can run on a server or your laptop with no browser anywhere in sight.

![JavaScript running in a browser versus running through Node.js](../images/js-introduction-to-javascript/1789277154661-89030546.png)

*Same language and two very different places to run it*

---

## 4. Writing And Running Your First Script

Inside a browser JavaScript usually lives in a script tag right in the HTML page.

```javascript
<!DOCTYPE html>
<html>
<body>
    <script>
        console.log("Hello from the browser console");
    </script>
</body>
</html>
```

> **Where The Output Goes**
> 
> Nothing shows up on the page itself. console.log writes to the browser's developer console which you open with F12 or by right clicking the page and choosing Inspect.

Node.js skips all of that entirely. You save a file and run it and that's it.

```javascript
// hello.js
console.log("Hello from Node.js");
```

Save that as hello.js and type node hello.js in a terminal sitting in the same folder. The message prints right there. Every runnable example in the rest of this course works exactly this way.

```javascript
console.log("Hello, World!");
```

---

## 5. Statements And Semicolons And Comments

A statement is one complete instruction. You end it with a semicolon.

```javascript
console.log("first statement");
console.log("second statement");
```

JavaScript can often guess where a statement ends even without a semicolon through something called automatic semicolon insertion. It works most of the time. It also occasionally guesses wrong in ways that produce a confusing bug. Writing the semicolon yourself sidesteps the whole problem.

A comment is text the engine skips entirely. It exists purely for whoever reads the code next.

```javascript
// a single line comment
console.log("this line still runs");

/*
  a comment that spans
  more than one line
*/
console.log("this one runs too");
```

---

## 6. Case Sensitivity And Naming Things

myVariable and myvariable and MyVariable are three completely different names to JavaScript. Get the case wrong anywhere and you'll hit an error about an undefined name rather than a helpful nudge about a typo.

```javascript
let userName = "Asha";
console.log(userName); // works
// console.log(username); // fails, lowercase n was never declared
```

> 💡 **What Is An Identifier?**
> 
> An identifier is just the technical term for any name you give something in your code such as a variable name or a function name. Identifiers can use letters and digits and dollar signs and underscores but can't start with a digit and can't be a reserved word like let or function.

---

## 7. JavaScript Is Dynamically Typed

A variable in JavaScript isn't locked to one type the way it is in C++. The same variable can hold a number then a moment later hold a string with nothing special required to make that switch.

```javascript
let value = 42;
console.log(typeof value); // number

value = "now some text";
console.log(typeof value); // string
```

![The same variable holding different types over time](../images/js-introduction-to-javascript/1789277155728-849888283.png)

*value starts as a number and later becomes a string and then a boolean with no conversion step needed*

> 💡 **A Quick Analogy**
> 
> Think of a variable in JavaScript like a labeled box rather than a labeled slot shaped for one specific thing. You can drop an apple in today and a book in tomorrow since the box itself doesn't care what's inside. A language like C++ gives you a slot shaped only for apples so trying to put a book there simply won't fit.

> **A Tradeoff To Know**
> 
> This flexibility is convenient but it also means a whole class of mistakes only shows up while the program is running rather than being caught ahead of time. Later modules cover ways to manage that.

---

## 8. How The Engine Actually Runs Your Code

V8 is the engine inside both Chrome and Node.js. It compiles your JavaScript into fast machine code right before running it. All of that happens automatically behind the scenes. There's no separate compile step you run by hand the way there is in C++. You just run the file and the engine handles the rest.

---

## 9. Using The Console While Developing

console.log isn't the only tool available. console.warn and console.error exist too and are worth reaching for on purpose.

```javascript
console.log("a normal message");
console.warn("a warning message");
console.error("an error message");
```

> **Browser Styling**
> 
> In a browser's developer console warn shows up with a yellow background and error with a red one. Problems stand out at a glance instead of getting lost in a wall of ordinary logs.

---

## 10. Linking And Placing External Scripts

A real project keeps JavaScript in its own file and links it from the HTML page instead of writing it inline.

```javascript
<!DOCTYPE html>
<html>
<body>
    <script src="app.js"></script>
</body>
</html>
```

Where that script tag sits changes exactly when your code runs.

| Placement | When It Runs |
|---|---|
| In the head with no attribute | Immediately before the page body has even loaded |
| At the very end of the body | After the whole page has loaded which is a common traditional choice |
| In the head with defer | In the background while loading then runs once the page is ready |
| In the head with async | In the background then runs the instant it's ready with no order guaranteed |

![How script placement changes when your code actually runs](../images/js-introduction-to-javascript/1789277157161-220687453.png)

*The same script can run at very different moments depending on where the tag sits and which attribute it carries*

---

## 11. A First Look At The DOM

The Document Object Model is usually just called the DOM. It's how JavaScript running in a browser actually reads and changes a page's content. A dedicated module later in this course covers it properly. For now just know that this connection is what turns a static page into an interactive one.

---

## 12. Putting It Together

A small script that computes something and logs each step shows most of this topic working at once.

```javascript
// Calculates the total price of an order including tax

const pricePerItem = 25;
const quantity = 3;
const taxRate = 0.08;

const subtotal = pricePerItem * quantity;
const tax = subtotal * taxRate;
const total = subtotal + tax;

console.log("Subtotal:", subtotal);
console.log("Tax:", tax);
console.log("Total:", total);
```

Every line ends in a semicolon and the comment up top says what the script does before you even read the code. These are small habits but they're the ones that make a real difference once a file grows past a few lines.

---

## 13. Common Mistakes

- Expecting console.log output to appear on the page instead of the terminal or developer console
- Mistyping a variable's case and getting a confusing undefined error instead of the value you expected
- Leaning on automatic semicolon insertion instead of just writing the semicolon
- Placing a script tag in the head with no defer or async and having it fail because the page isn't ready yet
- Assuming JavaScript and Java are related because the names look alike
- Forgetting to save a .js file before running it and being confused by output from an older version

---

## 14. Key Takeaways

- JavaScript began as a browser scripting language and now also runs on servers through Node.js
- ECMAScript is the official spec that JavaScript implementations follow
- console.log is your main window into what a piece of code is actually doing
- A script tag with src links an external JavaScript file to a page
- defer and async control exactly when a linked script runs relative to the page loading
- JavaScript is dynamically typed so the same variable can hold different types at different times
- JavaScript is case sensitive so myVariable and myvariable are different names entirely
- Comments use // for one line and /* */ for several and the engine ignores both completely
- JavaScript and Java are unrelated languages that just happen to share part of a name

