# preventDefault

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-preventdefault

Every listener covered so far in this module reacted to an event without changing what the browser itself would normally do in response to it.

preventDefault stops exactly that automatic browser behavior letting JavaScript take full control over what happens next instead of accepting the browser's built in default.

![preventDefault stops an event's default browser behavior](../images/js-preventdefault/1789453133354-845245813.png)

*The event itself still fires and bubbles completely normally*

---

## 1. What preventDefault Actually Does

preventDefault is a method on the event object that stops the browser's built in default action for that event from happening while leaving everything else about the event completely unchanged.

> 💡 **What Is preventDefault?**
> 
> preventDefault is a method called on an event object that stops the browser's default action for that specific event from happening. The event itself still fires and any other listener still runs since preventDefault only cancels the browser's own built in behavior.

---

## 2. Common Default Behaviors Worth Stopping

Several everyday events carry their own default browser behavior and preventDefault is commonly used specifically to override exactly these.

![Several everyday events carry their own default browser behavior](../images/js-preventdefault/1789453134176-121993325.png)

*preventDefault is commonly reached for specifically with these*

| Event | Default Behavior |
|---|---|
| submit on a form | reloads or navigates the page |
| click on a link | navigates to the link's href |
| contextmenu | opens the browser's built in right click menu |

---

## 3. Preventing A Form's Default Submission

Calling preventDefault inside a submit handler stops the page from reloading which lets JavaScript send the form's data itself and handle the response without losing the page's current state.

```javascript
// form.addEventListener("submit", (event) => { event.preventDefault(); console.log("handled without reloading"); });
console.log("preventDefault stops a form's default page reload on submission");
```

---

## 4. preventDefault Versus stopPropagation

preventDefault and stopPropagation solve two completely different problems since one cancels the browser's own default action while the other stops an event from continuing to bubble or capture at all.

![preventDefault and stopPropagation do genuinely different jobs](../images/js-preventdefault/1789453134775-591099896.png)

*Confusing the two is a very common mistake worth avoiding*

> **They Can Be Used Together Or Independently**
> 
> A single handler can call preventDefault stopPropagation both or neither since the two methods control completely separate aspects of how an event behaves and don't depend on each other.

---

## 5. Not Every Event Can Be Prevented

An event's cancelable property reports whether calling preventDefault on it will actually have any effect since some events have no default behavior to cancel in the first place.

![cancelable reports whether preventDefault will actually do anything](../images/js-preventdefault/1789453135326-450997946.png)

*Calling it on a non cancelable event simply has no effect*

```javascript
function tryPrevent(event) {
    console.log(event.type, "cancelable:", event.cancelable);
}
tryPrevent({ type: "submit", cancelable: true });
tryPrevent({ type: "scroll", cancelable: false });
```

> 💡 **An Analogy For preventDefault**
> 
> preventDefault is like intercepting an automatic reflex before it actually happens rather than letting it play out on its own. The situation is still noticed and responded to but the usual automatic reaction never actually occurs.

---

## 6. Preventing A Link's Default Navigation

Calling preventDefault on a link's click event stops the browser from navigating anywhere which is commonly used for a link that should trigger JavaScript behavior instead of a genuine page change.

```javascript
// link.addEventListener("click", (event) => { event.preventDefault(); console.log("handled without navigating"); });
console.log("preventDefault stops a link's default navigation to its href");
```

---

## 7. Checking Whether preventDefault Was Already Called

defaultPrevented reports whether preventDefault has already been called on an event which is useful when several listeners might independently decide whether to cancel the same default behavior.

```javascript
function checkStatus(event) {
    console.log("default already prevented:", event.defaultPrevented);
}
checkStatus({ defaultPrevented: false });
checkStatus({ defaultPrevented: true });
```

---

## 8. A Quick Reference Table

| Situation | Effect Of preventDefault |
|---|---|
| submit on a form | stops the default page reload or navigation |
| click on a link | stops navigation to the link's href |
| contextmenu | stops the browser's built in right click menu from opening |
| A non cancelable event | has no effect at all |

---

## 9. Common Mistakes

- Confusing preventDefault with stopPropagation since they solve different problems
- Calling preventDefault on an event that isn't actually cancelable and expecting an effect
- Forgetting the event itself still fires and bubbles normally after preventDefault runs
- Preventing a form's default submission without providing any actual alternative handling

---

## 10. Key Takeaways

- preventDefault stops an event's default browser behavior specifically
- The event still fires and bubbles normally since only the default action is cancelled
- preventDefault and stopPropagation solve genuinely different problems
- cancelable reports whether calling preventDefault will actually have any effect
- Common uses include stopping a form's reload or a link's default navigation

