# Parallel Execution

*JavaScript › Asynchronous JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-12-asynchronous-javascript/js-parallel-execution

Every async await example so far in this module awaited one task completely before even starting the next one.

Parallel execution starts several independent asynchronous tasks together instead so the total wait time depends on the slowest one rather than the sum of every single one.

![Sequential awaits versus starting tasks together](../images/js-parallel-execution/1789450725936-313020096.png)

*Parallel execution can dramatically cut total wait time*

---

## 1. Why Sequential Awaiting Can Be Wasteful

Awaiting one independent task and then awaiting another right after it forces the second task to wait even though nothing about it actually depends on the first one finishing.

> 💡 **What Is Parallel Execution?**
> 
> Parallel execution means starting multiple independent asynchronous tasks at roughly the same moment instead of waiting for each one to finish before starting the next. The tasks still run one at a time on JavaScript's single thread but their waiting periods overlap.

---

## 2. Sequential Awaiting In Practice

Awaiting three independent delays one after another means the total time is roughly the sum of every individual delay even though none of them actually needed to wait on each other.

![Each await waits for the previous one to fully finish](../images/js-parallel-execution/1789450726747-150776645.png)

*Total time becomes the sum of every individual delay*

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
async function sequential() {
    let a = await delay(20, "a");
    let b = await delay(20, "b");
    let c = await delay(20, "c");
    console.log(a, b, c); // takes roughly 60 milliseconds total
}
sequential();
```

---

## 3. Running Tasks In Parallel With Promise.all

Promise.all takes an array of promises and returns a single promise that resolves once every one of them has resolved letting all three tasks run at the same time instead of one after another.

![All three tasks start together immediately](../images/js-parallel-execution/1789450727295-14849241.png)

*Total time becomes roughly the slowest single task*

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
async function parallel() {
    let [a, b, c] = await Promise.all([delay(20, "a"), delay(20, "b"), delay(20, "c")]);
    console.log(a, b, c); // takes roughly 20 milliseconds total instead of 60
}
parallel();
```

---

## 4. Promise.all Fails Fast

If even one promise passed to Promise.all rejects the whole thing rejects immediately with that same reason even while the other tasks might still be running in the background.

![One rejection makes Promise.all reject right away](../images/js-parallel-execution/1789450727845-279874729.png)

*The other still running tasks are not automatically cancelled*

```javascript
function delay(ms, value, shouldFail) {
    return new Promise((resolve, reject) => {
        setTimeout(() => shouldFail ? reject(new Error(value + " failed")) : resolve(value), ms);
    });
}
async function run() {
    try {
        let results = await Promise.all([delay(10, "a", false), delay(10, "b", true), delay(50, "c", false)]);
        console.log(results);
    } catch (err) {
        console.log("Promise.all rejected:", err.message);
    }
}
run();
```

---

## 5. Starting Tasks Before Awaiting Them

Calling an async function without await immediately starts its work and returns a promise right away which means several tasks can be started first and awaited together afterward without needing Promise.all at all.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
async function run() {
    let promiseA = delay(20, "a"); // starts immediately without waiting
    let promiseB = delay(20, "b"); // also starts immediately
    let a = await promiseA;
    let b = await promiseB;
    console.log(a, b); // still takes roughly 20 milliseconds total
}
run();
```

> 💡 **An Analogy For Parallel Execution**
> 
> Parallel execution is like starting a washing machine and a dishwasher together instead of running one completely before starting the other. Both finish around the same time since neither one actually needed to wait for the other to begin.

---

## 6. When Sequential Awaiting Is Actually Necessary

Not every sequence of awaits can become parallel since a later task sometimes genuinely needs a value produced by an earlier one and running them together would simply be incorrect.

```javascript
function fetchUserId() {
    return new Promise((resolve) => setTimeout(() => resolve(7), 10));
}
function fetchUserById(id) {
    return new Promise((resolve) => setTimeout(() => resolve("user " + id), 10));
}
async function run() {
    let id = await fetchUserId();
    let user = await fetchUserById(id); // genuinely depends on id so this must stay sequential
    console.log(user);
}
run();
```

---

## 7. Mixing Parallel And Sequential Steps

A real workflow often combines both approaches since a group of independent tasks can run in parallel while a later step that depends on their combined result still waits for all of them first.

```javascript
function delay(ms, value) {
    return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}
async function run() {
    let [profile, settings] = await Promise.all([delay(15, "profile"), delay(15, "settings")]);
    let combined = await delay(10, profile + " and " + settings + " combined");
    console.log(combined);
}
run();
```

---

## 8. A Quick Reference Table

| Situation | Best Approach |
|---|---|
| Tasks are fully independent of each other | start them together and await with Promise.all |
| A later task needs an earlier task's result | sequential awaiting is required |
| One failure should stop everything immediately | Promise.all |
| Every task's outcome is needed regardless of failures | Promise.allSettled covered later in Module 14 |

---

## 9. Common Mistakes

- Awaiting independent tasks one at a time when they could run together
- Forgetting Promise.all rejects immediately on the first failure
- Assuming parallel execution means true simultaneous multi threaded work
- Starting a dependent task before the value it actually needs is ready

---

## 10. Key Takeaways

- Sequential awaiting adds up the time of every independent task
- Promise.all starts several tasks together and waits for all of them at once
- Promise.all rejects immediately the moment any single task rejects
- Calling an async function without await starts it immediately without blocking
- Sequential awaiting is still required whenever a later task depends on an earlier result

