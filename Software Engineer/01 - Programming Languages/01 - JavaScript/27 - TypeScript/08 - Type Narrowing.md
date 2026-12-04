# Type Narrowing

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-type-narrowing

Type guards covered the specific runtime expressions like typeof and instanceof that TypeScript actually recognizes and trusts.

Type narrowing is the broader process built on top of those guards since TypeScript follows a program's entire control flow tracking exactly how a type shrinks down as code moves through different branches.

![TypeScript follows a program's control flow narrowing a broad type down](../images/js-type-narrowing/1789587722815-143564580.png)

*This happens progressively as code moves through if else and other branches*

---

## 1. Narrowing Through if And else

Inside an if branch TypeScript narrows a type based on whatever condition guards that branch while the matching else branch narrows based on that exact same condition being false instead.

```javascript
function describe(value) {
    if (typeof value === "string") {
        return value.toUpperCase();
    } else {
        return value.toFixed(2);
    }
}
console.log(describe("hi") === "HI");
console.log(describe(5) === "5.00");
```

---

## 2. Narrowing Preserved Through Several Control Flow Constructs

Narrowing works consistently across if else switch statements and even early returns since TypeScript tracks a type's possibilities through every one of these different control flow shapes.

![Narrowing happens consistently across if else switch and early returns](../images/js-type-narrowing/1789587723996-114734311.png)

*TypeScript tracks a type's possibilities through every one of these shapes*

```javascript
function describe(value) {
    switch (typeof value) {
        case "string":
            return value.toUpperCase();
        case "number":
            return value.toFixed(2);
        default:
            return "unknown";
    }
}
console.log(describe("hi") === "HI");
console.log(describe(5) === "5.00");
```

---

## 3. Narrowing With An Early Return

Returning early inside a narrowing branch means every line of code after that early return already knows the value could not have matched that branch's own condition.

```javascript
function process(value) {
    if (value === null) {
        return "nothing here";
    }
    return value.toString();
}
console.log(process(null) === "nothing here");
console.log(process(5) === "5");
```

> 💡 **What Is Type Narrowing?**
> 
> Type narrowing is TypeScript following a program's control flow to track how a broader type shrinks down through if else switch and early returns. It builds directly on top of the type guards a program's conditions actually use.

---

## 4. Truthiness Narrowing

A simple truthiness check on its own narrows away null and undefined from a broader type since TypeScript knows a falsy check's failing branch could not have held either of those two values.

```javascript
function greet(name) {
    if (name) {
        return "hi " + name;
    }
    return "hi stranger";
}
console.log(greet("Maya") === "hi Maya");
console.log(greet(null) === "hi stranger");
```

---

## 5. Discriminated Unions Narrow Reliably

A shared literal property like kind present on every member of a union lets TypeScript narrow between differently shaped objects with complete confidence based purely on checking that one shared field.

![A shared kind property narrows a union of object shapes reliably](../images/js-type-narrowing/1789587724812-102464931.png)

*Checking that one shared field alone confidently identifies the exact shape*

```javascript
function area(shape) {
    if (shape.kind === "circle") {
        return Math.PI * shape.radius * shape.radius;
    }
    return shape.side * shape.side;
}
console.log(Math.round(area({ kind: "circle", radius: 2 })) === 13);
console.log(area({ kind: "square", side: 4 }) === 16);
```

---

## 6. Exhaustiveness Checking

Handling every possible member of a union narrows the remaining unhandled type down to never which lets the compiler catch a forgotten case the moment a new union member gets added later.

![Handling every union member narrows what remains down to never](../images/js-type-narrowing/1789587725497-75166712.png)

*A forgotten case then fails to compile rather than silently slipping through*

```javascript
function assertNever(value) {
    throw new Error("unhandled case: " + value);
}
function handle(status) {
    switch (status) {
        case "pending": return "waiting";
        case "done": return "finished";
        default: return assertNever(status);
    }
}
console.log(handle("pending") === "waiting");
```

> **Narrowing Only Lasts Within Its Own Scope**
> 
> A narrowed type generally only stays narrowed within the exact same function or block where the check happened rather than persisting automatically somewhere else entirely.

---

## 7. Narrowing With Equality Checks

Comparing a value directly against a specific literal with strict equality narrows it down to exactly that literal type inside the branch where the comparison actually succeeds.

```javascript
function handle(value) {
    if (value === "active") {
        return "currently active";
    }
    return "not active";
}
console.log(handle("active") === "currently active");
console.log(handle("done") === "not active");
```

---

## 8. An Analogy For Type Narrowing

Type narrowing behaves like following a decision tree through a series of questions where each answer eliminates a whole branch of remaining possibilities along the way.

> 💡 **An Analogy For Type Narrowing**
> 
> Type narrowing is like following a decision tree through a series of questions. Each answer eliminates a whole branch of remaining possibilities until only one specific outcome is actually left standing.

---

## 9. Common Mistakes

- Assuming narrowing survives being passed into a separate unrelated function
- Forgetting a discriminated union needs every member sharing the exact same tag property
- Writing an exhaustiveness check without actually handling every real union member
- Confusing truthiness narrowing with a genuine explicit type check on that value

---

## 10. Key Takeaways

- Type narrowing tracks how a broader type shrinks through a program's control flow
- Narrowing works consistently across if else switch and early returns
- Truthiness narrowing removes null and undefined from a broader type
- A shared kind property lets a discriminated union narrow reliably
- Exhaustiveness checking catches a forgotten union case at compile time

