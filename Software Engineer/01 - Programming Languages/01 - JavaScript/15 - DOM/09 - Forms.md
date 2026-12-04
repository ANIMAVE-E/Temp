# Forms

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-forms

Earlier topics in this module covered elements broadly without focusing specifically on form fields and the values a person actually types into them.

Forms are where a page collects real input from a person and JavaScript reads and reacts to that input through a set of properties and events specific to form fields.

![A form's fields expose their current values to JavaScript](../images/js-forms/1789452626200-430548889.png)

*Reading and reacting to that input is what this topic covers*

---

## 1. Reading A Text Field's Value

A text input's value property always reflects whatever the person has currently typed and reading it gives the exact current string at that moment.

> 💡 **What Are Form Fields In The DOM?**
> 
> Form fields are input select and textarea elements that collect data from a person interacting with a page. Each one exposes its current state through JavaScript such as value for text or checked for a checkbox making it possible to read and react to user input directly.

```javascript
// nameInput.value gives the exact current text typed into that field
console.log("value always reflects exactly what a person has currently typed");
```

---

## 2. Different Field Types Expose Value Differently

A checkbox uses checked instead of value while a select element reads its currently chosen option meaning the exact property to check depends on the specific kind of field involved.

![Different field types expose their current state differently](../images/js-forms/1789452627060-171070453.png)

*Checking the wrong property for a given field type is a common mistake*

```javascript
// checkboxInput.checked gives true or false rather than a string value
// selectElement.value gives the currently selected option's value
console.log("checkboxes use checked while text fields and selects use value");
```

---

## 3. Reacting To Form Submission

The submit event fires when a form is actually submitted and calling preventDefault inside its handler stops the browser's default full page reload so JavaScript can handle the data instead.

![submit fires when a form is submitted](../images/js-forms/1789452627674-930703958.png)

*preventDefault stops the browser's default page reload*

```javascript
// form.addEventListener("submit", (event) => { event.preventDefault(); console.log("handled without reloading"); });
console.log("preventDefault stops the default full page reload on form submission");
```

---

## 4. Reading Every Field At Once With FormData

FormData collects every named field's current value from a form in one step which avoids manually reading each individual field one at a time.

```javascript
// const data = new FormData(form); const email = data.get("email");
console.log("FormData collects every named field's value from a form in one step");
```

---

## 5. Two Layers Of Validation

HTML itself provides built in validation attributes like required and a minlength while JavaScript can layer additional custom validation logic on top for rules HTML alone can't express.

![Built in HTML validation and custom JavaScript logic work together](../images/js-forms/1789452628223-327592324.png)

*Each layer covers a different kind of validation rule*

| Layer | Covers |
|---|---|
| Built in HTML attributes | simple rules like required minlength and a pattern |
| Custom JavaScript logic | anything more complex like comparing two related fields |

> 💡 **An Analogy For Form Handling**
> 
> A form is like a paper intake sheet handed to a receptionist rather than mailed off to be processed elsewhere. JavaScript reads what's written on it right away and can respond immediately instead of waiting on a full page reload.

---

## 6. Checking Validity Programmatically

checkValidity reports whether a field currently satisfies its built in HTML validation rules which lets JavaScript react to that result without waiting for an actual form submission attempt.

```javascript
function describeValidity(isValid) {
    return isValid ? "field passes its validation rules" : "field currently fails validation";
    // emailInput.checkValidity() would provide the real boolean here
}
console.log(describeValidity(true));
console.log(describeValidity(false));
```

---

## 7. Listening For Changes As They Happen

The input event fires every time a field's value changes as a person types which is useful for reacting live rather than waiting for the entire form to be submitted.

```javascript
// searchInput.addEventListener("input", (event) => console.log("current value:", event.target.value));
console.log("the input event fires on every single change as a person types");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| value | the current text in an input select or textarea |
| checked | whether a checkbox or radio button is currently selected |
| submit event with preventDefault | handles form submission without a full page reload |
| FormData | collects every named field's value from a form at once |

---

## 9. Common Mistakes

- Reading value on a checkbox instead of checked
- Forgetting preventDefault and letting the browser reload the page anyway
- Manually reading each field individually when FormData would collect them all at once
- Relying only on built in HTML validation for a rule that genuinely needs custom logic

---

## 10. Key Takeaways

- value reflects a text field's current content while checked reflects a checkbox's state
- The submit event combined with preventDefault handles submission without a full reload
- FormData collects every named field's value from a form in one convenient step
- Built in HTML validation and custom JavaScript logic work together as two layers
- checkValidity reports whether a field currently satisfies its validation rules

