# Lexical Environment

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-lexical-environment

Scope and the scope chain were both covered earlier as ideas but there's an actual internal structure sitting behind those ideas that JavaScript builds and maintains constantly while a program runs.

That structure is the lexical environment and this topic gets specific about what it actually contains since understanding it directly is what makes the closures covered in the very next topic click.

![Every scope has a lexical environment behind it](../images/js-lexical-environment/1789285080237-7367749.png)

*This is the real mechanism that scope and the scope chain were both describing all along*

---

## 1. What A Lexical Environment Actually Is

A lexical environment is the internal structure JavaScript creates for every scope to hold that scope's own variables along with a link back to its parent scope.

> 💡 **What Is A Lexical Environment?**
> 
> A lexical environment is a data structure JavaScript maintains internally for every scope and pairs a record of that scope's own variables with a reference pointing to the parent scope's own lexical environment. It's the actual mechanism underneath the scope chain covered in an earlier topic.

---

## 2. The Two Parts Of A Lexical Environment

Every lexical environment carries exactly two pieces: a record of local variables and a reference to the enclosing lexical environment.

![Two simple pieces doing all the work](../images/js-lexical-environment/1789285081089-849467303.png)

*Everything about scope resolution comes down to these two pieces working together*

```javascript
function outer() {
    let outerValue = "from outer"; // lives in outer's lexical environment record

    function inner() {
        let innerValue = "from inner"; // lives in inner's own lexical environment record
        console.log(outerValue); // reached through the reference to outer's environment
    }

    inner();
}

outer(); // from outer
```

---

## 3. How The Environments Link Together

Each lexical environment's reference to its parent forms a chain reaching all the way out to the global lexical environment and that's the exact chain a variable lookup follows.

![This chain is literally what the scope chain topic was describing](../images/js-lexical-environment/1789285081755-514737649.png)

*The scope chain isn't a separate idea since it's this exact linked structure*

```javascript
let global = "global value";

function levelOne() {
    let levelOneValue = "level one";

    function levelTwo() {
        console.log(levelOneValue, global);
    }

    levelTwo();
}

levelOne(); // level one global value
```

---

## 4. When A Lexical Environment Gets Created

A new lexical environment gets created every time a function is called and matches exactly the fresh execution context created for that same call.

```javascript
function greet() {
    let message = "Hello"; // a brand new lexical environment record every call
    console.log(message);
}

greet(); // Hello
greet(); // Hello, a completely separate lexical environment from the first call
```

> **This ties directly back to the execution context topic**
> 
> Each execution context carries its own lexical environment as one of the pieces it holds so understanding one naturally helps explain the other.

---

## 5. When A Lexical Environment Gets Discarded

Once a function finishes running its lexical environment is normally cleaned up since nothing needs it anymore unless something created inside that function still holds a reference to it.

![Most lexical environments are temporary but not all of them](../images/js-lexical-environment/1789285082506-178142126.png)

*That exception is exactly what makes closures possible and is the subject of the very next topic*

---

## 6. A Preview Of Why This Matters

A function returned from another function can keep a reference to that outer function's lexical environment alive long after the outer function has finished and lets the inner function keep reading variables that would otherwise be gone.

```javascript
function makeCounter() {
    let count = 0; // this lexical environment would normally disappear

    return function() {
        count++; // but this function keeps a reference to it alive
        return count;
    };
}

let counter = makeCounter();
console.log(counter()); // 1
console.log(counter()); // 2
```

> 💡 **An Analogy For Lexical Environments**
> 
> A lexical environment is like a labeled filing cabinet created fresh for every meeting along with a note pointing to the filing cabinet from whatever meeting called this one. Most cabinets get cleared out once their meeting ends but a cabinet someone is still actively referencing stays put instead of being thrown away.

---

## 7. Blocks Get Their Own Lexical Environment Too

It isn't only functions that create a fresh lexical environment. A block scoped with let or const such as the body of an if statement gets its own lexical environment nested inside its enclosing function's one.

```javascript
function example() {
    let outside = "function level";

    if (true) {
        let inside = "block level"; // its own nested lexical environment
        console.log(outside, inside);
    }

    // console.log(inside); // ReferenceError, that block's environment is gone
}

example(); // function level block level
```

---

## 8. A Worked Example Tracing The Chain

Following a small nested example step by step shows exactly how a lookup travels through several linked lexical environments before it succeeds.

```javascript
let siteName = "MyApp";

function renderPage() {
    let pageTitle = "Home";

    function renderHeader() {
        let headerText = "Welcome";
        console.log(headerText, pageTitle, siteName);
        // headerText found immediately
        // pageTitle found one level out in renderPage's environment
        // siteName found two levels out in the global environment
    }

    renderHeader();
}

renderPage(); // Welcome Home MyApp
```

---

## 9. Common Mistakes

- Treating scope and lexical environment as two unrelated ideas rather than one being the mechanism behind the other
- Assuming every lexical environment disappears the instant its function finishes running
- Forgetting that each function call creates its own fresh lexical environment even for the exact same function
- Confusing the lexical environment's parent reference with a value stored inside the environment itself

---

## 10. Key Takeaways

- A lexical environment is the internal structure holding a scope's variables and a link to its parent scope
- It carries two parts: a record of local variables and a reference to the parent lexical environment
- The chain formed by these parent references is the actual mechanism behind the scope chain
- A new lexical environment is created for every function call
- A lexical environment can outlive its function if something still holds a reference to it and that's exactly what makes closures possible

