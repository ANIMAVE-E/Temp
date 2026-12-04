# throw

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-throw

Every error caught in the last two topics happened to already exist as something JavaScript itself decided to throw.

throw is how a program creates that same kind of failure deliberately the moment it detects a problem no built in check would ever catch on its own.

![throw creates a failure on purpose](../images/js-throw/1789371745251-718583706.png)

*Execution stops the instant throw runs*

---

## 1. What Throw Actually Does

throw immediately stops whatever function it's inside and hands a value up to be caught by the nearest surrounding catch block if one exists anywhere along the call chain.

> 💡 **What Does Throw Do?**
> 
> throw is a statement that deliberately raises an error at a specific point in code. The moment it runs every remaining statement in that function is skipped and the thrown value is passed up to whichever catch block ends up handling it.

---

## 2. Basic Syntax

throw is followed directly by the value being thrown and that statement ends execution of the current function immediately.

```javascript
function checkAge(age) {
    if (age < 0) {
        throw new Error("age cannot be negative");
    }
    return age;
}
try {
    checkAge(-5);
} catch (err) {
    console.log(err.message);
}
```

---

## 3. Throwing An Error Object

Throwing a real Error instance is by far the most common and recommended pattern since it automatically carries a message property and a stack trace describing where the failure happened.

```javascript
function withdraw(balance, amount) {
    if (amount > balance) {
        throw new Error("insufficient funds");
    }
    return balance - amount;
}
try {
    withdraw(100, 500);
} catch (err) {
    console.log(err.name, ":", err.message);
}
```

---

## 4. Throw Technically Accepts Any Value

JavaScript doesn't actually restrict throw to Error objects since a string a number or even a plain object can be thrown too even though doing so is rarely a good idea.

![throw isn't limited to Error objects](../images/js-throw/1789371746029-527078243.png)

*A real Error is almost always the better choice though*

```javascript
try {
    throw "just a string";
} catch (err) {
    console.log(typeof err, err);
}
try {
    throw { code: 404, message: "not found" };
} catch (err) {
    console.log(err.code, err.message);
}
```

> **Prefer Throwing Real Errors**
> 
> A thrown Error object automatically carries a stack trace showing exactly where the failure happened which makes debugging far easier than a plain string or object ever could.

---

## 5. Thrown Errors Propagate Up The Call Chain

When a thrown error has no catch block anywhere inside the function that threw it JavaScript keeps looking further up the chain of callers until it finds one that does.

![An uncaught throw keeps moving up the call chain](../images/js-throw/1789371746642-434854909.png)

*This continues until a catch block finally intercepts it*

```javascript
function innermost() {
    throw new Error("deep failure");
}
function middle() {
    innermost();
}
function outer() {
    try {
        middle();
    } catch (err) {
        console.log("caught far up the chain:", err.message);
    }
}
outer();
```

---

## 6. Using Throw For Input Validation

A common use of throw is stopping bad data right where it enters a function instead of letting it quietly spread into the rest of a program and cause a confusing failure somewhere else entirely.

![throw guards against bad input immediately](../images/js-throw/1789371747207-694369238.png)

*This stops a small mistake from becoming a much bigger one later*

```javascript
function createUser(name, age) {
    if (typeof name !== "string" || name.length === 0) {
        throw new TypeError("name must be a non empty string");
    }
    if (typeof age !== "number" || age < 0) {
        throw new RangeError("age must be a non negative number");
    }
    return { name, age };
}
try {
    createUser("", 25);
} catch (err) {
    console.log(err.name, ":", err.message);
}
console.log(createUser("Maya", 30));
```

> 💡 **An Analogy For Throw**
> 
> throw is like pulling a fire alarm the instant smoke is spotted rather than waiting to see if the situation gets worse on its own. Everything nearby stops immediately and attention shifts straight to whoever is positioned to respond.

---

## 7. An Uncaught Throw Crashes The Program

If a thrown error propagates all the way up without ever meeting a catch block Node prints the error and its stack trace then exits the process entirely.

```javascript
function willCrash() {
    throw new Error("nobody is catching this one");
}
try {
    willCrash();
} catch (err) {
    console.log("caught here instead of crashing:", err.message);
}
```

---

## 8. A Quick Reference Table

| What Is Thrown | Typical Use |
|---|---|
| new Error(message) | the general purpose default choice for most failures |
| new TypeError(message) | a value was used in a way its type doesn't support |
| new RangeError(message) | a value fell outside an allowed set of values |
| A plain string or object | technically legal but discouraged since it lacks a stack trace |

---

## 9. Common Mistakes

- Throwing a plain string instead of a real Error object and losing the stack trace
- Forgetting an uncaught throw crashes the entire Node process
- Validating input after it's already been used instead of throwing right away
- Throwing a generic Error everywhere instead of a more specific and informative type

---

## 10. Key Takeaways

- throw deliberately raises an error at a specific point in code
- throw immediately stops the current function and skips everything after it
- throw technically accepts any value but a real Error object is strongly preferred
- An uncaught thrown error keeps propagating up the call chain until something catches it
- throw is commonly used right where bad input is first detected

