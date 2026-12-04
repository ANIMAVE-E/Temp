# Execution Context

*JavaScript › Scope & Execution*

Source: https://algorithmxlr8.io/languages/javascript/module-3-scope-execution/js-execution-context

Every function call and every script that runs needs some kind of workspace to keep track of its own variables and settings while it executes.

That workspace is called an execution context and it's the concept sitting quietly behind scope and hoisting and the value of this and it ties a lot of earlier topics together into one bigger picture.

![What an execution context actually holds](../images/js-execution-context/1789282696607-698179012.png)

*This single package of information is created fresh for every run of code*

---

## 1. What An Execution Context Actually Is

An execution context is the environment JavaScript sets up to run a piece of code including its variables and its scope and the value of this for that particular run.

> 💡 **What Is An Execution Context?**
> 
> An execution context is a container JavaScript creates to manage everything a piece of running code needs including its own variables and access to outer scopes and the current value of this. One gets created for the whole program and another fresh one gets created every time a function is called.

---

## 2. Two Main Types

A global execution context gets created exactly once when a program first starts running. A function execution context gets created fresh every single time any function is called.

![One global context and many function contexts](../images/js-execution-context/1789282697780-863758262.png)

*Every function call gets its own brand new context even if the same function runs many times*

```javascript
let name = "Asha"; // lives in the global execution context

function greet() {
    let message = "Hello"; // lives in greet's own execution context
    console.log(message, name);
}

greet();
```

---

## 3. The Call Stack Tracks Contexts

Every time a function is called its execution context gets stacked on top of whatever was already running and it gets removed the moment that function finishes.

![Contexts stack up and unwind in order](../images/js-execution-context/1789282698480-58199451.png)

*The call stack topic covered later in this course goes much deeper into exactly this mechanism*

```javascript
function first() {
    second();
    console.log("first finishing");
}

function second() {
    console.log("second running");
}

first();
// second running
// first finishing
```

---

## 4. Two Phases Inside Every Context

Every execution context goes through a creation phase before any code actually runs followed by an execution phase where the code runs line by line.

![Setup happens before a single line actually executes](../images/js-execution-context/1789282699164-92657061.png)

*This creation phase is exactly why hoisting behaves the way it does*

```javascript
console.log(value); // undefined, not an error, thanks to the creation phase
var value = "assigned during execution phase";

sayHi(); // works fine, function declarations are fully ready during creation phase
function sayHi() {
    console.log("Hi!");
}
```

> **Hoisting is really just this creation phase in disguise**
> 
> Everything the earlier hoisting topic described comes directly from what the creation phase sets up before the execution phase ever begins running actual statements.

---

## 5. this Gets Decided During Context Creation

The value of this for a given execution context is determined during that context's creation phase based on how the function was called and that's exactly why this behaves so differently depending on the calling style.

```javascript
const person = {
    name: "Raj",
    greet: function() {
        console.log(this.name); // this is decided fresh in this call's own context
    }
};

person.greet(); // Raj
```

---

## 6. A Worked Example Tracing Contexts

Following a small chain of calls step by step shows contexts being created and removed in order.

```javascript
function outer() {
    console.log("outer starts"); // outer's context is active
    inner();
    console.log("outer ends"); // outer's context resumes after inner finishes
}

function inner() {
    console.log("inner runs"); // inner's context is active here
}

outer();
// outer starts
// inner runs
// outer ends
```

> 💡 **An Analogy For Execution Contexts**
> 
> An execution context is like a fresh desk set up for a specific task with all the tools that task needs already laid out. Finishing that task clears the desk away completely and a brand new desk gets set up the next time the same task needs doing again.

---

## 7. What's Actually Stored Inside A Context

An execution context bundles together a few distinct pieces internally including a variable environment holding local variables and function declarations and a reference to the outer scope for the chain covered in the previous topic and a binding for the current this value.

| Piece | What It Holds |
|---|---|
| Variable environment | Local variables function declarations and parameters for this run |
| Outer environment reference | A link out to the next scope in the chain |
| This binding | Whatever this resolves to for this specific call |

---

## 8. Arrow Functions Skip Their Own this Binding

An arrow function's execution context is created without its own this binding at all and instead borrows the this value from whatever context it was written inside and that's exactly the behavior covered back in the arrow functions topic.

```javascript
const timer = {
    label: "Timer",
    start: function() {
        setTimeout(() => {
            console.log(this.label); // Timer, the arrow borrows start's this
        }, 0);
    }
};

timer.start();
```

---

## 9. Common Mistakes

- Assuming a variable declared with var is undefined only because it hasn't been reached yet rather than understanding the creation phase already registered it
- Forgetting that every function call gets a completely separate execution context even when calling the exact same function twice in a row
- Confusing an execution context with a scope even though the two ideas are closely related but not identical
- Overlooking that this is settled fresh during each context's creation and not tied permanently to where a function was written

---

## 10. Key Takeaways

- An execution context is the environment JavaScript builds to run a piece of code with its own variables and scope and this value
- A global execution context is created once while a function execution context is created fresh on every call
- The call stack tracks execution contexts as they get created and removed in order
- Every context goes through a creation phase before an execution phase and hoisting comes directly from that creation phase
- The value of this for a context is settled during that context's creation based on how the function was actually called

