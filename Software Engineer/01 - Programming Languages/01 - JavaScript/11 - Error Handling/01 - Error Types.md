# Error Types

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-error-types

Every earlier topic in this course has focused on writing code that works correctly and occasionally mentioned an error in passing without ever explaining what these objects actually are.

This topic introduces JavaScript's built in error types directly and forms the foundation the rest of this module on error handling is built on top of.

![An error represents something that went wrong](../images/js-error-types/1789371543019-208558456.png)

*Different built in types cover different specific categories of mistake*

---

## 1. What An Error Actually Is

An error is a regular JavaScript object carrying information about something that went wrong and typically includes a message describing the problem and where it happened.

> 💡 **What Is An Error Object?**
> 
> An error object is a value representing a problem that occurred while a program was running and carries at minimum a message property describing what went wrong. JavaScript provides several built in error types and each one is meant for a specific common category of mistake.

---

## 2. The Base Error Type

Error is the most general built in error type and is usable for any problem that doesn't fit one of the more specific categories covered later in this topic.

```javascript
let err = new Error("something went wrong");
console.log(err.message); // something went wrong
console.log(err.name);    // Error
```

---

## 3. The Built In Error Hierarchy

Several more specific error types all extend Error itself and each one signals a distinct kind of problem rather than a vague general failure.

![Specific error types built on top of one shared base type](../images/js-error-types/1789371543874-511649244.png)

*This mirrors the extends pattern covered back in the classes module*

---

## 4. TypeError

TypeError signals that a value was used in a way its actual type doesn't support and a classic example is calling something that isn't actually a function.

![One of the most common error types you'll actually run into](../images/js-error-types/1789371544591-586349145.png)

*This exact category shows up constantly while debugging real code*

```javascript
try {
    let notAFunction = 5;
    notAFunction();
} catch (err) {
    console.log(err.name); // TypeError
}
```

---

## 5. RangeError And ReferenceError

RangeError signals a value fell outside an allowed set of values while ReferenceError signals code referenced a variable that doesn't actually exist anywhere reachable.

![Two more specific and genuinely common error types](../images/js-error-types/1789371545258-232493899.png)

*Both point at very different underlying mistakes despite sounding somewhat similar*

```javascript
try {
    let arr = new Array(-1); // an invalid array length
} catch (err) {
    console.log(err.name); // RangeError
}

try {
    console.log(undeclaredVariable);
} catch (err) {
    console.log(err.name); // ReferenceError
}
```

---

## 6. SyntaxError

SyntaxError signals code that isn't even valid JavaScript in the first place and is typically caught before a program ever starts running rather than during normal execution.

```javascript
try {
    eval("let x = ;"); // invalid syntax passed to eval
} catch (err) {
    console.log(err.name); // SyntaxError
}
```

> **SyntaxError is a bit different from the others**
> 
> Unlike TypeError or RangeError a SyntaxError usually prevents a script from running at all rather than something thrown partway through normal execution since the code itself was never valid to begin with.

---

## 7. Checking An Error's Type

instanceof which was covered back in an earlier module works on error objects exactly the same way it works on any other object and lets code check specifically which kind of error was thrown.

```javascript
try {
    null.someProperty;
} catch (err) {
    console.log(err instanceof TypeError); // true
    console.log(err instanceof Error);      // true, TypeError extends Error
}
```

> 💡 **An Analogy For Error Types**
> 
> Error types are like categories on a medical chart rather than one single generic label saying something is wrong. Knowing whether a patient has a specific condition rather than just an unspecified illness makes it far easier to decide exactly how to respond.

---

## 8. A Quick Reference Table

| Error Type | Typical Cause |
|---|---|
| Error | A general problem that doesn't fit a more specific category |
| TypeError | A value used in a way its type doesn't support |
| RangeError | A value falling outside an allowed set of values |
| ReferenceError | Code referencing a variable that doesn't exist |
| SyntaxError | Code that isn't valid JavaScript in the first place |

---

## 9. Common Mistakes

- Using the generic Error type everywhere instead of a more specific and informative built in type
- Assuming every thrown value is guaranteed to be a real Error object with a message property
- Confusing RangeError with TypeError despite them signaling genuinely different kinds of mistakes
- Forgetting instanceof works on error objects the same way it works on any other object

---

## 10. Key Takeaways

- An error object carries information about something that went wrong typically a message and a name
- Error is the most general built in type while several more specific types extend it
- TypeError signals a value used in a way its type doesn't support
- RangeError signals a value outside an allowed range while ReferenceError signals a missing variable
- instanceof checks which specific error type was actually thrown

