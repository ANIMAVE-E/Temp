# Memory Leaks

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-memory-leaks

Garbage collection in the previous topic reclaims memory that's genuinely no longer reachable from any root.

A memory leak happens when something stays reachable even though the program no longer actually needs it which quietly prevents garbage collection from ever reclaiming it.

![A memory leak is memory that stays reachable but is no longer needed](../images/js-memory-leaks/1789456901822-304538472.png)

*This quietly defeats garbage collection despite nothing being technically broken*

---

## 1. What A Memory Leak Actually Is

A memory leak occurs when a reference to something a program no longer needs is accidentally kept alive which prevents that memory from ever being reclaimed.

> 💡 **What Is A Memory Leak?**
> 
> A memory leak happens when a program accidentally keeps a reference to something it no longer actually needs. Since garbage collection only reclaims genuinely unreachable memory that leaked reference quietly prevents reclamation and memory usage can keep growing over the lifetime of a long running program.

![Garbage collection only reclaims what's genuinely unreachable](../images/js-memory-leaks/1789456902673-178434188.png)

*A leak keeps something reachable that really shouldn't be anymore*

---

## 2. Accidental Global Variables

Forgetting to declare a variable with let const or var creates an accidental global variable that stays reachable for the entire lifetime of the program rather than being cleaned up once it's no longer needed.

![An accidental global variable never becomes unreachable](../images/js-memory-leaks/1789456903273-422232276.png)

*It stays alive for the program's entire lifetime by mistake*

```javascript
function createLeak() {
    accidentalGlobal = "this should have been declared with let"; // missing let creates a global
}
createLeak();
console.log(typeof accidentalGlobal); // string, since it leaked into the global scope
```

---

## 3. Forgotten Event Listeners

An event listener that references a large piece of data keeps that data reachable for as long as the listener itself remains attached even if the code that actually needed it has long since finished.

![A forgotten event listener keeps its referenced data reachable](../images/js-memory-leaks/1789456904108-77881732.png)

*This is one of the most common real world sources of a memory leak*

```javascript
function attachAndForget(emitter) {
    let largeData = new Array(10000).fill("data");
    emitter.on("event", () => console.log(largeData.length)); // keeps largeData reachable indefinitely
}
console.log("without removing this listener later largeData can never be reclaimed");
```

> **Always Remove Listeners You No Longer Need**
> 
> Calling removeEventListener or an equivalent cleanup method once a listener is genuinely no longer needed is exactly what breaks this kind of leak by letting the referenced data finally become unreachable.

---

## 4. Closures Holding Onto More Than They Need

A closure capturing a large piece of data it never actually uses keeps that entire piece of data reachable for as long as the closure itself stays alive.

```javascript
function createClosure() {
    let largeUnused = new Array(10000).fill("unused");
    let smallNeeded = "just this";
    return function () {
        return smallNeeded; // largeUnused is still captured even though it's never actually used here
    };
}
let fn = createClosure();
console.log(fn());
```

---

## 5. Timers That Are Never Cleared

A repeating setInterval that's never cleared keeps running and keeps referencing whatever data its callback closes over for as long as the program itself keeps running.

```javascript
let count = 0;
let id = setInterval(() => {
    count++;
    if (count >= 3) clearInterval(id); // clearing it lets everything the callback referenced finally be reclaimed
}, 5);
```

> 💡 **An Analogy For A Memory Leak**
> 
> A memory leak is like continuing to pay rent on a storage unit you've already emptied out and no longer need. Nothing is technically broken but the space stays reserved indefinitely simply because nobody ever cancelled the lease.

---

## 6. A Growing Cache Without Any Limit

A cache that keeps adding entries forever without ever removing old ones is another common leak source since every cached entry stays reachable and memory usage grows without any real bound.

```javascript
let cache = new Map();
function addToCache(key, value) {
    cache.set(key, value); // never removes anything so this grows without limit
}
addToCache("a", 1);
addToCache("b", 2);
console.log(cache.size);
```

---

## 7. Detecting A Leak With Memory Snapshots

Real applications commonly detect a suspected leak by comparing memory snapshots taken at different points in time and looking specifically for objects that keep accumulating rather than being reclaimed as expected.

- Take a memory snapshot before performing a suspected leaking action
- Perform that action several times in a row
- Take another snapshot afterward and compare which objects kept accumulating unexpectedly

---

## 8. A Quick Reference Table

| Common Source | Fix |
|---|---|
| An accidental global variable | always declare variables with let const or var |
| A forgotten event listener | remove the listener once it's genuinely no longer needed |
| A closure capturing unused data | avoid capturing more than what the closure actually needs |
| An uncleared timer | call clearInterval or clearTimeout once it's no longer needed |

---

## 9. Common Mistakes

- Forgetting to declare a variable and accidentally creating a global one
- Attaching an event listener without ever removing it once it's no longer needed
- Letting a closure capture far more data than it actually uses
- Leaving a repeating timer running indefinitely without ever clearing it

---

## 10. Key Takeaways

- A memory leak happens when something stays reachable that's no longer actually needed
- This quietly prevents garbage collection from ever reclaiming that memory
- Accidental global variables and forgotten event listeners are two common sources
- A closure can leak by capturing more data than it genuinely needs
- An uncleared timer keeps referencing whatever its callback closes over indefinitely

