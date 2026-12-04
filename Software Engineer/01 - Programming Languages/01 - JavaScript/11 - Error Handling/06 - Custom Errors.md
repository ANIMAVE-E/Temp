# Custom Errors

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-custom-errors

Built in error types like TypeError and RangeError cover common generic mistakes but they say nothing about failures specific to a particular program's own domain.

A custom error class fills that gap by extending Error itself and giving a specific kind of failure its own distinct identity that code can check for directly.

![A custom error class extends the built in Error type](../images/js-custom-errors/1789371804987-906992373.png)

*This gives a domain specific failure its own recognizable name*

---

## 1. Why Custom Errors Are Useful

A generic Error thrown for every possible failure forces every catch block to inspect a message string just to figure out what actually went wrong which is fragile and easy to break.

> 💡 **What Is A Custom Error?**
> 
> A custom error is a class that extends the built in Error type to represent a specific kind of failure meaningful to a particular program. It behaves exactly like a normal Error while also carrying its own distinct name that code can reliably check for.

---

## 2. Defining A Custom Error Class

A custom error class extends Error and calls super with a message so the underlying Error machinery still works correctly including the message property and stack trace.

![extends and super connect a custom error to Error](../images/js-custom-errors/1789371805778-803717814.png)

*this.name is set afterward to identify the specific type*

```javascript
class ValidationError extends Error {
    constructor(message) {
        super(message);
        this.name = "ValidationError";
    }
}
let err = new ValidationError("email is required");
console.log(err.name);    // ValidationError
console.log(err.message); // email is required
```

---

## 3. Custom Errors Still Pass Instanceof Checks

Since a custom error class extends Error every instance of it passes instanceof checks for both the custom type itself and for Error since the prototype chain connects both.

![A custom error is still a real Error underneath](../images/js-custom-errors/1789371806358-912469244.png)

*Both instanceof checks succeed thanks to the prototype chain*

```javascript
class ValidationError extends Error {
    constructor(message) {
        super(message);
        this.name = "ValidationError";
    }
}
let err = new ValidationError("invalid input");
console.log(err instanceof ValidationError); // true
console.log(err instanceof Error);            // true
```

---

## 4. Attaching Extra Information

A custom error class can carry additional properties beyond message since it's just a normal class and any extra detail relevant to that specific failure can be stored directly on the instance.

```javascript
class ValidationError extends Error {
    constructor(message, field) {
        super(message);
        this.name = "ValidationError";
        this.field = field;
    }
}
try {
    throw new ValidationError("must not be empty", "username");
} catch (err) {
    console.log(err.message, "on field", err.field);
}
```

---

## 5. Building A Small Hierarchy Of Custom Errors

A real program often needs several distinct custom error types and each one can extend Error independently while still sharing the same base behavior underneath.

![Several custom error types all extending Error](../images/js-custom-errors/1789371806911-245808614.png)

*Each one represents a genuinely different category of failure*

```javascript
class ValidationError extends Error {
    constructor(message) { super(message); this.name = "ValidationError"; }
}
class NotFoundError extends Error {
    constructor(message) { super(message); this.name = "NotFoundError"; }
}
function fetchUser(id) {
    if (id === undefined) throw new ValidationError("id is required");
    if (id !== 1) throw new NotFoundError("user does not exist");
    return { id, name: "Maya" };
}
try {
    fetchUser(99);
} catch (err) {
    console.log(err.name, ":", err.message);
}
```

---

## 6. Handling Multiple Custom Error Types

A single catch block can branch on which specific custom error type was thrown using instanceof and respond very differently depending on the exact category of failure.

```javascript
class ValidationError extends Error {
    constructor(message) { super(message); this.name = "ValidationError"; }
}
class NotFoundError extends Error {
    constructor(message) { super(message); this.name = "NotFoundError"; }
}
function handle(err) {
    if (err instanceof ValidationError) {
        console.log("bad input:", err.message);
    } else if (err instanceof NotFoundError) {
        console.log("missing resource:", err.message);
    } else {
        console.log("unexpected failure:", err.message);
    }
}
handle(new ValidationError("email is required"));
handle(new NotFoundError("user not found"));
```

> 💡 **An Analogy For Custom Errors**
> 
> A custom error is like a specific medical diagnosis rather than a doctor simply saying a patient feels unwell. Naming the exact condition lets everyone downstream respond precisely instead of guessing at what actually happened.

---

## 7. A Common Mistake With Stack Traces

Forgetting to call super with the message inside a custom error's constructor leaves message empty and can also break the automatically generated stack trace entirely.

```javascript
class BrokenError extends Error {
    constructor(message) {
        // super(message) was forgotten here on purpose to show the effect
        this.name = "BrokenError";
    }
}
try {
    let err = new BrokenError("this never actually gets set");
} catch (err) {
    console.log(err.message); // Must call super constructor before accessing this
}
```

> **Always Call Super First**
> 
> Forgetting super inside a custom error's constructor leaves the message property empty and can prevent this from being usable at all before the constructor finishes running.

---

## 8. A Quick Reference Table

| Step | Purpose |
|---|---|
| extends Error | connects the custom class to the built in Error prototype chain |
| super(message) | passes the message up so Error sets it correctly |
| this.name = ... | gives the custom error its own distinct identifiable name |
| Extra properties | attach any additional detail specific to that failure |

---

## 9. Common Mistakes

- Forgetting to call super with the message inside the constructor
- Forgetting to set this.name and leaving every custom error showing as just Error
- Creating a custom error class for something a built in type already covers well
- Checking err.message with string comparisons instead of using instanceof

---

## 10. Key Takeaways

- A custom error class extends Error to represent a specific domain failure
- super(message) must be called first so the underlying Error still works correctly
- Setting this.name gives a custom error its own distinct identity
- A custom error instance still passes instanceof Error thanks to the prototype chain
- Multiple custom error types let one catch block respond differently to each category

