# try

*JavaScript › Error Handling*

Source: https://algorithmxlr8.io/languages/javascript/module-11-error-handling/js-try

The previous topic introduced JavaScript's built in error types without actually showing how a program catches one and keeps running instead of crashing.

The try block is where that protection begins since it marks a region of code JavaScript watches for a thrown error.

![A try block wraps code that might fail](../images/js-try/1789371615362-423328669.png)

*Success continues normally while a thrown error jumps elsewhere*

---

## 1. What A Try Block Does

A try block simply marks a region of code as something JavaScript should watch closely so that if any statement inside it throws an error the program doesn't immediately crash.

> 💡 **What Is A Try Block?**
> 
> A try block is a section of code wrapped in the try keyword and curly braces that JavaScript monitors for thrown errors. On its own a try block does nothing to handle a failure and must be paired with a catch block to actually respond to one. JavaScript also accepts try with only a finally block, which runs cleanup code but does not handle the error.

---

## 2. Basic Syntax

A try block is always followed immediately by a catch block, a finally block or both, since try alone is not valid JavaScript syntax.

```javascript
try {
    console.log("this runs normally");
} catch (err) {
    console.log("this only runs if something above threw");
}
```

---

## 3. What Happens When Code Throws

The moment a statement inside a try block throws an error every remaining statement in that block is skipped entirely and control jumps straight into the matching catch block.

![Execution inside try stops the instant something throws](../images/js-try/1789371616325-197467427.png)

*Everything after the failing line never runs at all*

```javascript
try {
    console.log("line one runs");
    throw new Error("line two throws");
    console.log("line three never runs");
} catch (err) {
    console.log("caught:", err.message);
}
```

---

## 4. Code That Doesn't Throw Runs Untouched

When nothing inside a try block throws the catch block is skipped completely and the program simply continues past the whole try catch structure as if it wasn't there.

```javascript
try {
    let result = 10 / 2;
    console.log("result is", result);
} catch (err) {
    console.log("this line never runs since nothing threw");
}
console.log("execution continues normally after the block");
```

---

## 5. Try Blocks Have Their Own Scope

A variable declared with let or const inside a try block is not visible inside the matching catch block since each block forms its own separate scope.

![try and catch are two separate block scopes](../images/js-try/1789371616910-29039902.png)

*A variable local to try can't be read directly inside catch*

```javascript
try {
    let message = "declared inside try";
    console.log(message);
} catch (err) {
    console.log("caught an error if one happened");
}
try {
    console.log(typeof message);
} catch (err) {
    console.log(err.name); // ReferenceError since message doesn't exist here
}
```

---

## 6. Wrapping Code That Might Fail For Unpredictable Reasons

Try blocks are most useful around code whose success depends on something outside the program's own control such as parsing untrusted input or reading a value that might not exist.

```javascript
function parseConfig(text) {
    try {
        return JSON.parse(text);
    } catch (err) {
        console.log("invalid config provided:", err.message);
        return null;
    }
}
console.log(parseConfig('{"port": 3000}'));
console.log(parseConfig("not valid json"));
```

---

## 7. Nesting Try Blocks

A try block can contain another try block entirely and this lets a program handle one specific failure locally while still letting an unrelated failure bubble out to a broader handler.

![An inner try block nested inside an outer one](../images/js-try/1789371617561-78672902.png)

*Each level can respond to a different kind of failure*

```javascript
try {
    try {
        JSON.parse("not valid json");
    } catch (innerErr) {
        console.log("inner catch handled parsing:", innerErr.name);
    }
    console.log("outer try continues after inner catch handled it");
} catch (outerErr) {
    console.log("outer catch would only run for something inner didn't handle");
}
```

> 💡 **An Analogy For Try Blocks**
> 
> A try block is like walking across a floor you suspect might have a loose board rather than a floor you already trust completely. Marking the risky stretch means you're ready to catch yourself the moment something gives way instead of being caught off guard.

---

## 8. What Try Cannot Do Alone

A try block by itself has no way to respond to a thrown error since responding is entirely the catch block's job which the very next topic covers in detail.

- try only marks a region of code as monitored for errors
- try cannot run without at least a catch or finally block attached
- try does not prevent an error from being thrown in the first place
- try does not stop unrelated code outside the block from being affected by a crash if no catch exists

---

## 9. A Quick Reference Table

| Situation | What Happens |
|---|---|
| No statement in try throws | catch is skipped and execution continues after the block |
| A statement in try throws | remaining try statements are skipped and catch runs |
| try has no catch or finally | this is a syntax error and the file won't even run |
| A variable is declared inside try | it is not visible inside the matching catch block |

---

## 10. Common Mistakes

- Wrapping far too much code in a single try block making it unclear what actually failed
- Expecting a variable declared inside try to be readable inside catch
- Forgetting try must always be paired with catch or finally to be valid
- Wrapping code that can never realistically throw and adding unnecessary complexity

---

## 11. Key Takeaways

- A try block marks a region of code JavaScript watches for a thrown error
- The instant something throws remaining statements in try are skipped
- try must always be paired with a catch or finally block
- Variables declared inside try are not visible inside catch
- try blocks can be nested so different failures are handled at different levels

