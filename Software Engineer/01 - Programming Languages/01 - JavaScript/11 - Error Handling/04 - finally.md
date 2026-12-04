# finally

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-finally

try and catch together handle whether something failed but neither one guarantees any code runs afterward no matter what happened.

finally closes that gap since it's the one block guaranteed to run whether the try block succeeded threw an error or even returned early.

![finally always runs after try and catch settle](../images/js-finally/1789371702608-914770598.png)

*This holds true regardless of success or failure*

---

## 1. What A Finally Block Does

A finally block runs after try and catch have finished regardless of whether an error was thrown caught or never happened at all.

> 💡 **What Is A Finally Block?**
> 
> A finally block is an optional third part of a try catch structure that always executes once try and catch are done. It runs whether try succeeded threw an error that catch handled or even threw an error with no catch present at all.

---

## 2. Basic Syntax

finally follows catch and never declares a parameter since it has no thrown value of its own to receive.

```javascript
try {
    console.log("try runs");
} catch (err) {
    console.log("catch would run only if try threw");
} finally {
    console.log("finally always runs");
}
```

---

## 3. Finally Runs No Matter What

Whether the try block finished cleanly threw an error that catch handled or threw an error with no catch block present at all finally still runs in every single one of those situations.

![Three very different outcomes for try](../images/js-finally/1789371703391-980029865.png)

*finally is the one constant across every single one of them*

```javascript
function attempt(shouldThrow) {
    try {
        if (shouldThrow) throw new Error("failed");
        console.log("succeeded");
    } catch (err) {
        console.log("handled:", err.message);
    } finally {
        console.log("finally ran regardless");
    }
}
attempt(false);
attempt(true);
```

---

## 4. Finally Even Runs When There's No Catch

try can be paired with finally alone without any catch block at all and finally still runs even though the thrown error itself keeps propagating upward afterward.

```javascript
function riskyNoHandler() {
    try {
        throw new Error("nobody catches this here");
    } finally {
        console.log("finally still runs before the error escapes");
    }
}
try {
    riskyNoHandler();
} catch (err) {
    console.log("caught further up:", err.message);
}
```

---

## 5. Using Finally For Cleanup

finally is the natural place to release a resource that was opened before try started since it's the one spot guaranteed to run whether things went well or badly.

![A resource closed reliably in finally](../images/js-finally/1789371703993-116421944.png)

*This pattern shows up constantly with files connections and locks*

```javascript
function useConnection(shouldFail) {
    let connectionOpen = true;
    try {
        if (shouldFail) throw new Error("query failed");
        console.log("query succeeded");
    } catch (err) {
        console.log("handled:", err.message);
    } finally {
        connectionOpen = false;
        console.log("connection closed:", !connectionOpen);
    }
}
useConnection(false);
useConnection(true);
```

---

## 6. Finally And Return Statements

When try contains a return statement finally still runs before the function actually returns and if finally itself also returns a value that value silently overrides the one from try.

![finally runs even when try already returned](../images/js-finally/1789371704557-980726017.png)

*A return inside finally quietly wins over one from try*

```javascript
function example() {
    try {
        return "from try";
    } finally {
        console.log("finally runs before the function actually returns");
    }
}
console.log(example()); // from try

function overridden() {
    try {
        return "from try";
    } finally {
        return "from finally"; // this silently wins
    }
}
console.log(overridden()); // from finally
```

> 💡 **An Analogy For Finally**
> 
> A finally block is like locking up a store at closing time regardless of whether the day's sales went well or poorly. The lock gets turned either way since closing procedures don't depend on how the day actually went.

---

## 7. Why Overriding Returns In Finally Is Risky

Letting finally return or throw its own value is technically legal but it silently discards whatever try or catch already decided which usually surprises whoever reads the code later.

- A return inside finally always overrides a return from try or catch
- A throw inside finally always overrides an error already being thrown from try
- This override happens silently without any warning from JavaScript itself
- Most style guides recommend never returning or throwing from inside finally for this exact reason

---

## 8. A Quick Reference Table

| Situation | Does Finally Run |
|---|---|
| try succeeds with no error | yes |
| try throws and catch handles it | yes |
| try throws with no catch present | yes and the error still propagates afterward |
| try or catch contains a return statement | yes before the function actually returns |

---

## 9. Common Mistakes

- Assuming finally only runs when an error was actually thrown
- Returning a value from inside finally and silently overriding the real result
- Forgetting finally still runs even when try has no catch block paired with it
- Putting logic in finally that depends on whether catch actually ran

---

## 10. Key Takeaways

- finally always runs after try and catch settle no matter the outcome
- finally never declares a parameter since it has no thrown value of its own
- finally runs even when try has no catch block attached to it
- finally is the natural place for cleanup code like closing a resource
- A return or throw inside finally silently overrides one from try or catch

