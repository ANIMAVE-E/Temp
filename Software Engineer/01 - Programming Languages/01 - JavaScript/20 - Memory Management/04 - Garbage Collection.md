# Garbage Collection

*JavaScript › Memory Management*

Source: https://algorithmxlr8.io/languages/javascript/module-20-memory-management/js-garbage-collection

References in the previous topic ended by mentioning that an object with zero remaining references becomes eligible for a process this topic now covers directly.

Garbage collection is exactly that process since it's the mechanism JavaScript uses to automatically reclaim memory a program no longer actually needs.

![Garbage collection automatically reclaims unreachable memory](../images/js-garbage-collection/1789456810657-936197774.png)

*This automatic process is what frees a JavaScript developer from manual memory management*

---

## 1. What Garbage Collection Actually Does

Garbage collection periodically scans a program's memory and reclaims whatever is no longer reachable from any actively running part of the program.

> 💡 **What Is Garbage Collection?**
> 
> Garbage collection is the automatic process a JavaScript engine uses to identify and reclaim memory that a program can no longer reach. It runs periodically in the background and frees developers from manually tracking and releasing memory the way some other languages require.

---

## 2. Reachability Decides What Survives

An object stays alive as long as there's some path of references leading to it starting from a root such as a global variable or a currently active function's own local variables.

![Reachability from a root determines whether an object survives](../images/js-garbage-collection/1789456811452-687821974.png)

*An object with no such path becomes eligible for collection*

```javascript
let user = { name: "Maya" }; // reachable through the user variable itself
user = null; // no reachable path to that object remains anymore
console.log(user);
```

---

## 3. Mark And Sweep

Modern engines commonly use a mark and sweep approach which first marks every object still reachable from a root and then sweeps away everything that was left unmarked afterward.

![Mark and sweep marks reachable objects then clears everything unmarked](../images/js-garbage-collection/1789456812053-650896904.png)

*This is the algorithm most modern JavaScript engines actually rely on*

---

## 4. This Is Entirely Automatic

JavaScript doesn't have a manual free or delete call the way some other languages do since the engine itself decides when and what to reclaim without any explicit instruction from the program.

![JavaScript manages memory automatically with no manual free call](../images/js-garbage-collection/1789456812605-288512632.png)

*The engine itself decides when and what memory to actually reclaim*

> **You Cannot Force Garbage Collection Directly**
> 
> A JavaScript program has no reliable way to force garbage collection to run at a specific exact moment since the engine decides entirely on its own timing based on its own internal heuristics.

---

## 5. Circular References Are Handled Correctly

Two objects referencing each other but with no remaining path from any actual root are still both correctly reclaimed since mark and sweep only cares about reachability from a root rather than simply counting references.

```javascript
function createCircular() {
    let a = {};
    let b = {};
    a.other = b;
    b.other = a; // a and b reference each other but neither is reachable once this function returns
}
createCircular();
console.log("both a and b are still correctly reclaimed despite referencing each other");
```

---

## 6. Garbage Collection Runs Periodically

Rather than running constantly garbage collection runs periodically in short pauses which is a deliberate tradeoff between reclaiming memory promptly and not interrupting a running program too often.

> 💡 **An Analogy For Garbage Collection**
> 
> Garbage collection is like a cleaning crew periodically clearing out anything left in a lost and found that nobody has claimed a path back to. They don't need to be told item by item what to remove since unclaimed items are simply cleared away on their own schedule.

---

## 7. What Counts As A Root

A root is a starting point the engine always treats as inherently reachable such as global variables the currently executing function's own local variables and anything referenced from those.

- Global variables are always treated as roots
- A currently running function's local variables are roots for as long as that function is active
- Anything reachable through a chain of references starting from a root stays alive too

---

## 8. A Quick Reference Table

| Concept | Detail |
|---|---|
| Garbage collection | the automatic process reclaiming unreachable memory |
| Reachability | whether a path of references leads to an object from a root |
| Mark and sweep | the common algorithm marking reachable objects then clearing the rest |
| Manual control | not available since JavaScript has no explicit free or delete call |

---

## 9. Common Mistakes

- Assuming a circular reference somehow prevents garbage collection from working
- Expecting a way to force garbage collection to run at an exact chosen moment
- Confusing reachability with simply counting how many references point to something
- Forgetting garbage collection runs periodically rather than continuously

---

## 10. Key Takeaways

- Garbage collection automatically reclaims memory no longer reachable
- Reachability from a root determines whether an object survives or gets reclaimed
- Mark and sweep is the common algorithm modern engines rely on
- JavaScript manages memory automatically with no manual free or delete call
- Circular references are still handled correctly since reachability is what actually matters

