# Debouncing

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-debouncing

The task queue and event loop earlier in this course explained how quickly a browser can fire an event like scroll or keystroke over and over again.

Debouncing controls exactly that flood by delaying a function's actual execution until a burst of rapid calls has genuinely paused for a moment.

![Debouncing waits out a rapid burst of calls and only runs the very last one](../images/js-debouncing/1789585508197-694596416.png)

*This prevents an expensive function from running far too many times too quickly*

---

## 1. What Debouncing Actually Does

A debounced function waits a fixed delay after being called and only actually runs if that delay passes without another call coming in to reset it.

```javascript
function debounce(fn, delay) {
    let timer;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), delay);
    };
}
let debounced = debounce(() => console.log("ran"), 50);
debounced();
debounced();
debounced();
```

---

## 2. Each Call Resets The Pending Timer

Every new call to a debounced function cancels whatever timer the previous call had already started and begins a brand new one measured from that latest call instead.

![Each new call cancels the previous pending timer and starts a fresh one](../images/js-debouncing/1789585509387-417041368.png)

*Only once calls actually stop coming in does the timer finally finish*

```javascript
function debounce(fn, delay) {
    let timer;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), delay);
    };
}
let count = 0;
let debounced = debounce(() => { count++; }, 30);
debounced();
debounced();
setTimeout(() => console.log(count === 0), 10);
setTimeout(() => console.log(count === 1), 50);
```

---

## 3. Good Candidates For Debouncing

Debouncing fits naturally whenever only the final state after a burst of activity actually matters such as a search box waiting for someone to stop typing before firing a request.

![Debouncing fits naturally when only the final state after a burst matters](../images/js-debouncing/1789585510336-848981978.png)

*A search box waiting for typing to pause is the most classic example*

- Waiting for someone to stop typing before firing a search request
- Waiting for a window resize to settle before recalculating layout
- Waiting for a form field to stop changing before running validation

> 💡 **What Is Debouncing?**
> 
> Debouncing delays a function's execution until a burst of rapid calls has genuinely paused. Each new call cancels the previous pending timer and starts a fresh one so only the very last call in a burst actually runs.

---

## 4. Tracing A Debounced Timeline

Several calls arriving in quick succession each reset the pending timer and only once that stream of calls actually pauses does the debounced function finally fire.

![Several rapid calls each reset the timer until a pause lets it finally fire](../images/js-debouncing/1789585511256-83530146.png)

*The debounced function only runs once after the burst has genuinely stopped*

```javascript
function debounce(fn, delay) {
    let timer;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), delay);
    };
}
let calls = [];
let debounced = debounce((value) => calls.push(value), 20);
debounced("a");
debounced("b");
debounced("c");
setTimeout(() => {
    console.log(calls.length === 1);
    console.log(calls[0] === "c");
}, 40);
```

---

## 5. Debouncing A Search Input

A debounced search handler waits until someone actually pauses typing before firing an expensive lookup rather than firing that same lookup on every single keystroke.

```javascript
function debounce(fn, delay) {
    let timer;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), delay);
    };
}
function search(query) {
    console.log("searching for", query);
}
let debouncedSearch = debounce(search, 20);
debouncedSearch("h");
debouncedSearch("he");
debouncedSearch("hello");
```

---

## 6. Immediate Versus Trailing Debounce

A trailing debounce waits for the pause and then runs at the end while a leading debounce instead runs immediately on the very first call and ignores further calls until the delay passes.

```javascript
function debounceLeading(fn, delay) {
    let timer;
    return function (...args) {
        if (!timer) {
            fn(...args);
        }
        clearTimeout(timer);
        timer = setTimeout(() => { timer = null; }, delay);
    };
}
let count = 0;
let debounced = debounceLeading(() => count++, 30);
debounced();
debounced();
console.log(count === 1);
```

> **Debouncing Differs From Throttling**
> 
> The next topic covers throttling which guarantees a function runs at a steady regular interval rather than debouncing's approach of waiting for activity to fully pause first.

---

## 7. An Analogy For Debouncing

Debouncing behaves like an elevator waiting a moment after someone presses its button in case another person is about to press it too before it actually departs.

> 💡 **An Analogy For Debouncing**
> 
> Debouncing is like an elevator waiting a moment after someone presses its button. If another person presses it again before the wait finishes the elevator resets that wait rather than departing immediately.

---

## 8. Cancelling A Debounced Call Manually

A debounce helper can expose its own cancel method letting the calling code clear a still pending timer explicitly before it would otherwise fire on its own.

```javascript
function debounce(fn, delay) {
    let timer;
    function debounced(...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn(...args), delay);
    }
    debounced.cancel = () => clearTimeout(timer);
    return debounced;
}
let count = 0;
let debounced = debounce(() => count++, 30);
debounced();
debounced.cancel();
setTimeout(() => console.log(count === 0), 50);
```

---

## 9. Common Mistakes

- Choosing a delay so long the debounced function feels sluggish to a user
- Forgetting a debounced function might never run at all under constant activity
- Confusing debouncing's wait for a pause with throttling's steady interval
- Not clearing a pending timer when a component using it gets removed

---

## 10. Key Takeaways

- Debouncing delays a function until a burst of rapid calls genuinely pauses
- Each new call cancels the previous pending timer and starts a fresh one
- Only the very last call in a burst actually ends up running
- A search box waiting for typing to pause is the classic debouncing example
- A leading debounce runs immediately while a trailing debounce waits for the pause

