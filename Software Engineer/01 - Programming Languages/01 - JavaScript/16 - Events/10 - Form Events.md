# Form Events

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-form-events

The forms topic back in Module 15 covered reading a field's value and handling basic submission without going deep into the specific events involved.

This topic focuses specifically on the family of events forms and their individual fields fire including several that behave quite differently from what their names might suggest.

![Forms and fields fire their own dedicated family of events](../images/js-form-events/1789453427522-760683498.png)

*Several of them behave quite differently from what their names suggest*

---

## 1. The input Event

input fires on a text field every single time its value changes as a person types which makes it ideal for reacting live to what's currently in the field.

> 💡 **What Are Form Events?**
> 
> Form events are events like input change submit focus and blur that fire in response to interacting with a form or its individual fields. Several sound similar but fire at genuinely different moments which matters a lot for choosing the right one for a given situation.

```javascript
// searchInput.addEventListener("input", (event) => console.log("live value:", event.target.value));
console.log("input fires on every single keystroke as a text field's value changes");
```

---

## 2. input Versus change

change fires only once a field loses focus after its value actually changed rather than on every keystroke which makes it better suited for reacting after a person has finished editing.

![input fires constantly while change fires only once editing finishes](../images/js-form-events/1789453428338-940462899.png)

*Choosing the right one depends on exactly when a reaction is needed*

```javascript
// nameInput.addEventListener("change", (event) => console.log("finished editing with:", event.target.value));
console.log("change fires once focus leaves the field after its value actually changed");
```

---

## 3. focus And blur

focus fires the moment a field becomes the currently active one and blur fires the moment it stops being active which together bracket exactly when a person is actively interacting with that specific field.

![focus and blur bracket exactly when a field is actively being used](../images/js-form-events/1789453428921-284038482.png)

*Neither one bubbles the way many other events do*

```javascript
// emailInput.addEventListener("focus", () => console.log("field became active"));
// emailInput.addEventListener("blur", () => console.log("field lost focus"));
console.log("focus and blur bracket exactly when a field is actively being interacted with");
```

---

## 4. The reset Event

reset fires when a form's fields are cleared back to their original default values whether that happens through a reset button or programmatically calling the form's own reset method.

```javascript
// form.addEventListener("reset", () => console.log("form fields cleared back to their defaults"));
console.log("reset fires when a form's fields are cleared back to their original defaults");
```

---

## 5. The invalid Event

invalid fires on a field that fails its own built in HTML validation rules and calling preventDefault on it suppresses the browser's own default error message bubble letting custom validation feedback take over instead.

![invalid fires when a field fails its built in validation rules](../images/js-form-events/1789453429472-784699254.png)

*preventDefault on it suppresses the browser's own default error bubble*

```javascript
// emailInput.addEventListener("invalid", (event) => { event.preventDefault(); console.log("custom validation message shown instead"); });
console.log("preventDefault on invalid suppresses the browser's own default error bubble");
```

> **invalid Doesn't Bubble By Default**
> 
> Since invalid doesn't bubble a listener needs to be attached directly to each individual field rather than relying on delegation from a parent form the way many other events allow.

---

## 6. Combining Events For A Complete Validation Flow

A realistic form often combines several of these events together such as showing live feedback on input validating fully on change and handling the overall submission separately.

> 💡 **An Analogy For Form Events**
> 
> Form events are like different stages of a conversation rather than one single moment. input is like hearing every word as someone speaks while change is like waiting until they've finished a full sentence before responding.

---

## 7. The submit Event Revisited

submit fires on the form itself rather than any individual field and is the natural place to run one final complete validation pass before actually sending a form's data anywhere.

```javascript
// form.addEventListener("submit", (event) => { event.preventDefault(); console.log("final validation pass runs here before sending data"); });
console.log("submit fires on the form itself as the natural place for one final validation pass");
```

---

## 8. A Quick Reference Table

| Event | Fires |
|---|---|
| input | on every single change to a field's value as it happens |
| change | once a field loses focus after its value actually changed |
| focus and blur | when a field becomes active or stops being active |
| invalid | when a field fails its own built in HTML validation rules |

---

## 9. Common Mistakes

- Using change when input's live reaction on every keystroke was actually needed
- Assuming focus and blur bubble the way click and many other events do
- Forgetting invalid doesn't bubble and needs a listener on each individual field
- Not calling preventDefault on invalid when a custom validation message is meant to replace it

---

## 10. Key Takeaways

- input fires on every single change while change fires only once editing finishes
- focus and blur bracket exactly when a field is actively being interacted with
- reset fires when a form's fields are cleared back to their original defaults
- invalid fires when a field fails its built in validation and doesn't bubble
- A realistic validation flow often combines several of these events together

