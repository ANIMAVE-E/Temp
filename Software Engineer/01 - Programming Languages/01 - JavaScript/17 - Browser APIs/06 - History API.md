# History API

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-history-api

The URL API in the previous topic parsed a URL string without ever actually changing what a browser tab displays in its address bar.

The History API does exactly that since it lets JavaScript change the visible URL and manage navigation history entirely on its own without forcing a full page reload.

![The History API changes the URL without a full page reload](../images/js-history-api/1789453924326-935343065.png)

*This is the foundation behind how modern single page applications navigate*

---

## 1. What The History API Actually Does

The History API exposes methods for adding to and modifying a browser tab's own navigation history which is the exact stack of entries the back and forward buttons move through.

> 💡 **What Is The History API?**
> 
> The History API lets JavaScript manipulate a browser tab's navigation history directly. Methods like pushState and replaceState change the visible URL and history stack without triggering a full page reload and this is exactly how single page applications fake multiple distinct pages.

---

## 2. pushState Adds A New Entry

history.pushState adds a brand new entry to the history stack and updates the visible URL while leaving the current page's content completely untouched unless JavaScript separately updates it.

![pushState adds a new entry while replaceState overwrites the current one](../images/js-history-api/1789453925136-865644056.png)

*Both change the visible URL without triggering a reload*

```javascript
// history.pushState({ page: "profile" }, "", "/profile");
console.log("pushState adds a new history entry and updates the URL without reloading");
```

---

## 3. replaceState Overwrites The Current Entry

history.replaceState changes the current entry in place instead of adding a new one which is useful when the URL needs correcting without adding an extra step to the back button's history.

```javascript
// history.replaceState({ page: "profile" }, "", "/profile/edit");
console.log("replaceState overwrites the current history entry instead of adding a new one");
```

---

## 4. Reacting To Back And Forward With popstate

The popstate event fires when a person navigates using the browser's own back or forward button which lets JavaScript respond by updating the visible page to match that new history entry.

![popstate fires when back or forward is pressed](../images/js-history-api/1789453925786-262849741.png)

*JavaScript can respond by updating the page to match that entry*

```javascript
// window.addEventListener("popstate", (event) => console.log("navigated to state:", event.state));
console.log("popstate fires in response to the browser's own back or forward button");
```

> **popstate Doesn't Fire For pushState Itself**
> 
> Calling pushState or replaceState directly never fires popstate on its own since that event is reserved specifically for actual back and forward navigation triggered by the user or code calling history.back or history.forward.

---

## 5. The State Object

Both pushState and replaceState accept a state object as their first argument and that same object is later handed back through event.state whenever popstate fires for that specific entry.

```javascript
// history.pushState({ scrollPosition: 400 }, "", "/article");
// event.state.scrollPosition would recover that value inside a popstate handler later
console.log("the state object passed to pushState is recovered later through event.state");
```

---

## 6. How Single Page Applications Use This

A single page application relies on pushState to make the URL change like a real page navigation while actually just swapping out content on the same already loaded page underneath.

![Single page applications fake multiple pages using pushState](../images/js-history-api/1789453926352-277686340.png)

*The underlying page itself is never actually reloaded*

> 💡 **An Analogy For The History API**
> 
> The History API is like relabeling the sign on a room's door without actually moving anyone or rebuilding the room itself. The address changes and is recorded as a new stop but the underlying space stays exactly where it already was.

---

## 7. Navigating Programmatically

history.back history.forward and history.go move through the history stack programmatically exactly as if the person had pressed the browser's own navigation buttons themselves.

```javascript
// history.back();      // equivalent to pressing the browser's back button
// history.forward();   // equivalent to pressing the browser's forward button
// history.go(-2);      // moves back two entries at once
console.log("back forward and go move through history exactly like the browser's own buttons");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| pushState(state and url) | adds a new history entry and updates the visible URL |
| replaceState(state and url) | overwrites the current entry instead of adding a new one |
| popstate event | fires when the user navigates with back or forward |
| event.state | recovers whatever state object was passed to pushState or replaceState |

---

## 9. Common Mistakes

- Expecting popstate to fire automatically right after calling pushState itself
- Forgetting pushState changes the URL but never updates the page's content on its own
- Confusing pushState and replaceState and adding unwanted extra history entries
- Storing something too large in the state object instead of just a small reference

---

## 10. Key Takeaways

- The History API changes a tab's URL and history without a full page reload
- pushState adds a new entry while replaceState overwrites the current one
- popstate fires specifically in response to the back or forward button
- A state object passed to pushState is recovered later through event.state
- Single page applications rely on this exact mechanism to fake multiple pages

