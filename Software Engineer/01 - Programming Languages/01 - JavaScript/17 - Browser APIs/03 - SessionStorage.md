# SessionStorage

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-sessionstorage

localStorage in the previous topic persists indefinitely until something explicitly removes it or clears it entirely.

sessionStorage shares that exact same API but is scoped to a single tab's lifetime instead which makes it the better fit for data that genuinely shouldn't outlive that one browsing session.

![sessionStorage shares localStorage's API with a shorter lifetime](../images/js-sessionstorage/1789453687452-1268172.png)

*It only lasts for a single tab rather than indefinitely*

---

## 1. The Same API As localStorage

setItem getItem removeItem and clear all work exactly the same way on sessionStorage as they do on localStorage since the two share an identical interface.

> 💡 **What Is sessionStorage?**
> 
> sessionStorage is a browser API sharing the exact same key value interface as localStorage but scoped to a single tab's lifetime. Data stored through it exists only for that specific tab and disappears completely once that tab is closed.

```javascript
// sessionStorage.setItem("draftText", "unsaved content");
// let draft = sessionStorage.getItem("draftText");
console.log("sessionStorage shares the exact same setItem and getItem interface as localStorage");
```

---

## 2. Data Disappears When The Tab Closes

Unlike localStorage which survives indefinitely sessionStorage data is permanently gone the moment its specific tab is closed even if that same page is reopened again later.

![sessionStorage data disappears when its tab closes](../images/js-sessionstorage/1789453688297-207586279.png)

*Reopening the same page later starts with completely empty storage*

---

## 3. Each Tab Has Its Own Separate sessionStorage

Opening the same page in two separate tabs gives each one its own completely independent sessionStorage even though both tabs are viewing the exact same origin.

![Every tab gets its own separate sessionStorage](../images/js-sessionstorage/1789453688898-638221811.png)

*This holds true even for two tabs on the exact same page*

```javascript
console.log("two tabs viewing the same page each have their own separate sessionStorage");
```

> **A Duplicated Tab Inherits Its sessionStorage**
> 
> Duplicating an existing tab through the browser's own tab menu is a specific exception where the new tab actually starts with a copy of the original tab's sessionStorage data.

---

## 4. Scoped Per Origin And Per Tab

sessionStorage inherits the same per origin scoping localStorage has but adds an additional layer of isolation per individual tab on top of that.

![sessionStorage adds per tab isolation on top of per origin scoping](../images/js-sessionstorage/1789453689482-185589877.png)

*Both restrictions apply together rather than one replacing the other*

---

## 5. When sessionStorage Is The Better Choice

Data that genuinely shouldn't persist beyond a single browsing session such as an in progress multi step form fits sessionStorage far better than localStorage which would linger indefinitely instead.

```javascript
function saveStepProgress(currentStep) {
    // sessionStorage.setItem("formStep", String(currentStep));
    console.log("saving step", currentStep, "for just this tab's session");
}
saveStepProgress(2);
```

> 💡 **An Analogy For sessionStorage**
> 
> sessionStorage is like a sticky note left on a specific desk for the duration of a single work shift rather than a filing cabinet that stays stocked indefinitely. Once that shift ends the note is simply gone.

---

## 6. sessionStorage Also Only Stores Strings

Exactly like localStorage sessionStorage only ever stores plain strings which means JSON.stringify and JSON.parse are still needed for anything beyond a simple string value.

```javascript
let progress = { step: 2, completed: false };
let serialized = JSON.stringify(progress);
// sessionStorage.setItem("progress", serialized);
console.log("sessionStorage still requires JSON.stringify for anything beyond a plain string");
```

---

## 7. Refreshing A Tab Keeps sessionStorage Intact

Reloading the same tab doesn't clear sessionStorage since the data survives a refresh and only actually disappears once that specific tab is closed entirely.

```javascript
console.log("refreshing a tab keeps sessionStorage intact since only closing the tab clears it");
```

---

## 8. A Quick Reference Table

| Aspect | localStorage | sessionStorage |
|---|---|---|
| Lifetime | persists until explicitly removed | lasts only for a single tab's lifetime |
| Shared across tabs | yes across every tab on the same origin | no each tab has its own separate storage |
| API | setItem getItem removeItem clear | identical setItem getItem removeItem clear |

---

## 9. Common Mistakes

- Using localStorage for data that genuinely shouldn't outlive a single tab's session
- Assuming sessionStorage is shared between two separate tabs on the same page
- Forgetting sessionStorage data is gone permanently once its tab actually closes
- Expecting a duplicated tab's sessionStorage inheritance to apply to a freshly opened one too

---

## 10. Key Takeaways

- sessionStorage shares the exact same API as localStorage
- Its data only lasts for a single tab's lifetime rather than persisting indefinitely
- Each tab has its own completely separate sessionStorage even on the same origin
- Duplicating a tab is the one exception that carries sessionStorage over
- It fits data that genuinely shouldn't outlive a single browsing session

