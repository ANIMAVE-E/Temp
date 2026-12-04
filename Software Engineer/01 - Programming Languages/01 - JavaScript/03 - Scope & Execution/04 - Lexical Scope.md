# Lexical Scope

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-lexical-scope

Every scope rule covered so far all the way from global scope down to a single block actually rests on one underlying principle that hasn't been named directly yet.

That principle is lexical scope and once it clicks it explains why a function always behaves the same way no matter where in your program you decide to call it from.

![Scope is decided when code is written not when it runs](../images/js-lexical-scope/1789281813706-24506617.png)

*This single idea underlies everything covered in the rest of this module*

---

## 1. What Lexical Scope Actually Is

Lexical scope means a function's access to variables is determined entirely by where that function was physically written in the source code.

> 💡 **What Is Lexical Scope?**
> 
> Lexical scope is the rule that a function's available variables are fixed based on its physical location in the source code at the time it was written. The word lexical refers to that fixed textual position rather than anything that happens while the program is actually running.

---

## 2. Where A Function Is Written Beats Where It's Called

Calling a function from a completely different part of the program never changes which variables it can see. Only its original location in the code determines that.

![Call location is irrelevant to scope](../images/js-lexical-scope/1789281814568-258181525.png)

*This is exactly what makes JavaScript's scoping predictable no matter how a function gets invoked*

```javascript
let value = "global";

function showValue() {
    console.log(value);
}

function runElsewhere() {
    let value = "local to runElsewhere";
    showValue(); // still prints global, not local to runElsewhere
}

runElsewhere();
```

---

## 3. A Nested Example

A function written inside another function automatically gets access to that outer function's variables purely because of where it sits in the code.

```javascript
function outer() {
    let outerValue = "from outer";

    function inner() {
        console.log(outerValue);
    }

    return inner;
}

let myFunction = outer();
myFunction(); // from outer, this still works no matter where myFunction is called
```

---

## 4. How A Lookup Actually Works

When code references a variable JavaScript checks the current scope first then walks outward through each enclosing scope in order until it finds a match or runs out of places to look.

![A step by step search outward through nested scopes](../images/js-lexical-scope/1789281815203-268388153.png)

*This exact search order is what the next topic calls the scope chain*

```javascript
let a = "global a";

function levelOne() {
    let b = "levelOne b";

    function levelTwo() {
        let c = "levelTwo c";
        console.log(a, b, c); // finds all three by walking outward
    }

    levelTwo();
}

levelOne();
```

---

## 5. Lexical Scope Versus Dynamic Scope

JavaScript uses lexical scoping exclusively but it's worth knowing that some other languages use dynamic scoping instead where a function's available variables depend on where it was called from rather than where it was written.

![Two fundamentally different approaches to scoping](../images/js-lexical-scope/1789281817720-907142989.png)

*JavaScript never uses the dynamic approach shown on the right*

> **this works differently and is not part of lexical scope**
> 
> The value of this is decided by how a function is called rather than where it's written which makes it behave more like dynamic scoping and that's exactly why this trips people up so often. That distinction gets its own dedicated module later.

---

## 6. Lexical Scope Is Why Closures Work At All

A returned inner function keeps remembering variables from its outer function long after that outer function has finished running and that behavior only makes sense because scope was locked in based on where the function was written.

```javascript
function makeCounter() {
    let count = 0;
    return function() {
        count++;
        return count;
    };
}

let counter = makeCounter();
console.log(counter()); // 1
console.log(counter()); // 2, count is still remembered
```

> 💡 **An Analogy For Lexical Scope**
> 
> A function carries its scope with it the same way a person carries their home address on a form no matter which office they walk into to submit it. Handing the form to a different office never changes what address is written on it since that was fixed the moment it was filled out.

---

## 7. Reassigning A Variable Doesn't Change A Function's Scope

Storing the same function in a brand new variable or passing it around to a completely different part of the program never changes what it can see since none of that touches where the function was originally written.

```javascript
function makeGreeter() {
    let greeting = "Hello";
    return function(name) {
        console.log(greeting + " " + name);
    };
}

let greetA = makeGreeter();
let greetB = greetA; // just a second reference to the exact same function

greetB("Asha"); // Hello Asha, scope traveled with the function itself
```

---

## 8. Lexical Scope Inside Object Methods

A method attached to an object still follows lexical scope for its regular variables even though the separate rules for this behave differently and that's worth keeping distinct in your head.

```javascript
let prefix = "Item";

let logger = {
    label: "Report",
    logItem: function(name) {
        console.log(prefix + ": " + name); // reaches out lexically to prefix
    }
};

logger.logItem("Books"); // Item: Books
```

---

## 9. Common Mistakes

- Assuming a function can access variables from wherever it happens to be called instead of where it was written
- Confusing lexical scope with the very different rules that decide the value of this
- Forgetting that moving a function's definition to a different location in the code changes what it can access
- Expecting a nested function's scope to change if the outer function is called from a different part of the program

---

## 10. Key Takeaways

- Lexical scope means a function's available variables depend entirely on where it was written in the code
- Where a function is called from has no effect at all on which variables it can access
- A variable lookup walks outward through each enclosing scope until a match is found
- JavaScript exclusively uses lexical scoping and never dynamic scoping
- Lexical scope is the underlying reason closures are able to remember variables after their outer function finishes

