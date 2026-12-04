# catch

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-catch

The previous topic covered the try block and showed that on its own it has no way to actually respond to whatever went wrong.

The catch block is the half of the pair that receives the thrown value and decides what the program should do about it.

![catch receives whatever try threw](../images/js-catch/1789371660552-783325600.png)

*This is the moment a program actually responds to failure*

---

## 1. What A Catch Block Does

A catch block runs only when the matching try block throws and it receives the thrown value as a parameter so the program can inspect exactly what went wrong.

> 💡 **What Is A Catch Block?**
> 
> A catch block is the part of a try catch structure that runs specifically when something inside try throws. It typically declares a parameter that holds the thrown value which is usually an Error object carrying a message describing the failure.

---

## 2. Basic Syntax

catch always follows a try block and declares a parameter in parentheses that becomes available only inside its own block.

```javascript
try {
    throw new Error("something failed");
} catch (err) {
    console.log("caught:", err.message);
}
```

---

## 3. The Catch Parameter Holds Whatever Was Thrown

The value inside a catch parameter is not always an Error instance since JavaScript technically allows throwing any value at all including a plain string or number.

![The catch parameter isn't guaranteed to be an Error](../images/js-catch/1789371661308-708549060.png)

*Well written code almost always throws real Error objects though*

```javascript
try {
    throw "just a plain string";
} catch (err) {
    console.log(typeof err);     // string
    console.log(err);            // just a plain string
}
try {
    throw new Error("a real error object");
} catch (err) {
    console.log(typeof err);     // object
    console.log(err.message);    // a real error object
}
```

---

## 4. Catch Without A Parameter

Since ES2019 a catch block can omit its parameter entirely when the program needs to know a failure happened but doesn't actually care about the details of what was thrown.

![An optional catch binding introduced in ES2019](../images/js-catch/1789371661892-111673401.png)

*Useful when only the fact of failure matters*

```javascript
function isValidJson(text) {
    try {
        JSON.parse(text);
        return true;
    } catch {
        return false;
    }
}
console.log(isValidJson('{"ok": true}')); // true
console.log(isValidJson("not json"));     // false
```

---

## 5. Checking An Error's Type Inside Catch

A single catch block often needs to respond differently depending on which specific kind of error was actually thrown and instanceof checks handle that directly.

![One catch block branching on the error's actual type](../images/js-catch/1789371662473-47818261.png)

*instanceof distinguishes TypeError from RangeError from everything else*

```javascript
function process(value) {
    try {
        if (typeof value !== "number") throw new TypeError("value must be a number");
        if (value < 0) throw new RangeError("value must not be negative");
        return Math.sqrt(value);
    } catch (err) {
        if (err instanceof TypeError) {
            console.log("wrong type:", err.message);
        } else if (err instanceof RangeError) {
            console.log("out of range:", err.message);
        } else {
            console.log("unexpected error:", err.message);
        }
    }
}
process("hello");
process(-4);
process(16);
```

---

## 6. Catch Blocks Have Their Own Scope

A variable declared inside a catch block including the catch parameter itself is only visible inside that block and disappears once the block finishes running.

```javascript
try {
    throw new Error("boom");
} catch (err) {
    let handled = true;
    console.log(handled);
}
try {
    console.log(typeof handled); // undefined since handled doesn't exist here
} catch (err) {
    console.log(err.name);
}
```

> 💡 **An Analogy For Catch Blocks**
> 
> A catch block is like a safety net positioned directly under a specific piece of the tightrope act rather than a vague promise that someone will help if something goes wrong. It receives exactly what fell and decides right then how to respond to it.

---

## 7. Re Throwing From Inside Catch

A catch block isn't required to fully resolve an error since it can inspect the failure and then throw it again so a broader handler further up gets a chance to deal with it.

```javascript
function readConfig(text) {
    try {
        return JSON.parse(text);
    } catch (err) {
        console.log("logging the failure locally:", err.message);
        throw err; // re throwing so a caller further up still finds out
    }
}
try {
    readConfig("not valid json");
} catch (err) {
    console.log("caller received the re thrown error:", err.message);
}
```

---

## 8. Catch Without Try Is Invalid

A catch block can never appear on its own since JavaScript requires it to always follow a matching try block or the file simply fails to parse at all.

- catch must always immediately follow a try block
- catch cannot exist without try preceding it
- catch runs only when the matching try actually throws
- an optional catch binding since ES2019 still requires the catch keyword itself

---

## 9. A Quick Reference Table

| Situation | What Happens In Catch |
|---|---|
| try throws a real Error object | the catch parameter holds that Error and its message |
| try throws a plain string or number | the catch parameter holds that exact primitive value |
| Nothing in try throws | catch is skipped entirely and never runs |
| catch has no declared parameter | the block still runs but has no access to what was thrown |

---

## 10. Common Mistakes

- Assuming the catch parameter is always guaranteed to be a real Error instance
- Swallowing an error silently inside catch without logging or re throwing it
- Forgetting a variable declared inside catch disappears once the block ends
- Writing an empty catch block that hides a genuine bug instead of handling it

---

## 11. Key Takeaways

- catch runs only when the matching try block throws
- The catch parameter holds whatever value was actually thrown
- An optional catch binding since ES2019 can omit the parameter entirely
- instanceof inside catch lets one block respond differently to different error types
- catch can re throw an error so a broader handler further up still receives it

