# async/await

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-asyncawait

The previous topic showed promises flattening nested callbacks into a readable chain of then calls.

async and await build directly on top of promises and let that same chain be written as code that reads almost exactly like ordinary synchronous statements.

![async await is built entirely on top of promises](../images/js-asyncawait/1789450583455-642026533.png)

*It rewrites a then chain into synchronous looking code*

---

## 1. What Async And Await Actually Do

async marks a function as one that works with promises directly while await pauses that function's own execution until a promise it's waiting on finally settles.

> 💡 **What Is Async Await?**
> 
> async and await are syntax built on top of promises. Marking a function async makes it always return a promise and using await inside it pauses that function until the awaited promise settles with either a value or a thrown error.

---

## 2. Every Async Function Returns A Promise

Marking a function async guarantees it always returns a promise even when the function body itself returns an ordinary value that isn't a promise at all.

![async always wraps the return value in a promise](../images/js-asyncawait/1789450584265-963863150.png)

*This holds true even for a plain non promise return*

```javascript
async function getNumber() {
    return 42;
}
console.log(getNumber()); // Promise { 42 }
getNumber().then((value) => console.log(value)); // 42
```

---

## 3. Await Pauses Without Blocking Everything Else

await only pauses the specific async function it appears inside since the rest of the program including other code scheduled to run keeps going normally while that one function waits.

![await pauses one function not the whole program](../images/js-asyncawait/1789450584865-742968193.png)

*Other code keeps running while that function waits*

```javascript
function delay(value, ms) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
async function run() {
    console.log("before await");
    let result = await delay("resolved value", 10);
    console.log(result);
}
run();
console.log("this logs before the await resolves");
```

---

## 4. Rewriting A Then Chain With Await

A sequence of then calls from the previous topic can be rewritten using await so each step reads as a plain statement instead of a callback attached to the one before it.

```javascript
function step(name) {
    return new Promise((resolve) => setTimeout(() => resolve(name + " done"), 5));
}
async function runSteps() {
    let result1 = await step("one");
    console.log(result1);
    let result2 = await step("two");
    console.log(result2);
    let result3 = await step("three");
    console.log(result3);
}
runSteps();
```

---

## 5. Handling Errors With Try Catch

When an awaited promise rejects await throws that rejection as a real JavaScript error which means an ordinary try catch block can handle it exactly the same way it handles any other thrown error.

![A rejected awaited promise becomes a thrown error](../images/js-asyncawait/1789450585463-209812938.png)

*A normal try catch block handles it directly*

```javascript
function riskyStep(shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (shouldFail) reject(new Error("step failed"));
            else resolve("step succeeded");
        }, 5);
    });
}
async function run() {
    try {
        let result = await riskyStep(true);
        console.log(result);
    } catch (err) {
        console.log("caught:", err.message);
    }
}
run();
```

> 💡 **An Analogy For Async Await**
> 
> async await is like reading a recipe written as plain numbered steps instead of a recipe written as a tangled set of cross references pointing at each other. The underlying steps are identical but one is far easier to follow in order.

---

## 6. Await Only Works Inside An Async Function

Using await outside an async function is a syntax error at the top level of most files which means any function using await must itself be declared async.

```javascript
async function outer() {
    async function inner() {
        return await Promise.resolve("nested value");
    }
    console.log(await inner());
}
outer();
```

---

## 7. Awaiting A Value That Isn't A Promise

await also works perfectly fine on a plain value that isn't a promise at all since it simply resumes on the very next microtask with that value unchanged.

```javascript
async function run() {
    let value = await 42;
    console.log(value); // 42 exactly as if it had been an already resolved promise
}
run();
```

---

## 8. A Quick Reference Table

| Keyword | Effect |
|---|---|
| async | marks a function as always returning a promise |
| await | pauses an async function until a promise settles |
| try catch around await | catches a rejection as a normal thrown error |
| await outside async | a syntax error at the top level of most files |

---

## 9. Common Mistakes

- Using await inside a function that wasn't declared async
- Forgetting an async function still always returns a promise even for a plain value
- Omitting try catch around an await and letting a rejection go unhandled
- Awaiting several independent promises one at a time when they could run together

---

## 10. Key Takeaways

- async and await are built directly on top of promises rather than replacing them
- An async function always returns a promise even for a plain returned value
- await pauses only the function it's inside while the rest of the program keeps running
- A rejected awaited promise can be caught with an ordinary try catch block
- await is only valid inside a function that's itself declared async

