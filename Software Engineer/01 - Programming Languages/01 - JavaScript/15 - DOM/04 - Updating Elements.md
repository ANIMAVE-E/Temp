# Updating Elements

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-updating-elements

Creating elements in the previous topic covered building brand new content that didn't exist before.

Updating elements is about changing something that's already sitting on the page whether that's its text an attribute or a form field's current value.

![Updating changes an element already present on the page](../images/js-updating-elements/1789452288241-748263999.png)

*The visible page reflects that change immediately*

---

## 1. Replacing An Element's Text Content

Assigning a new value to textContent completely replaces whatever text was there before with the new plain text string given.

> 💡 **What Does Updating An Element Mean?**
> 
> Updating an element means changing something about an element already present in the DOM rather than creating something new. This includes replacing its text content changing an attribute or updating a form field's current value while the element itself stays the same.

```javascript
// heading.textContent = "Updated Title" replaces whatever text was there before
console.log("textContent assignment fully replaces existing text content");
```

---

## 2. textContent Versus innerHTML For Updates

The same safety consideration from creating elements applies here too since textContent always treats new content as plain text while innerHTML parses it as real markup.

![textContent stays plain text while innerHTML parses markup](../images/js-updating-elements/1789452289397-771816215.png)

*The same security consideration applies when updating as when creating*

```javascript
// card.innerHTML = "<strong>Updated</strong> content" replaces existing content with parsed markup
console.log("innerHTML on an existing element replaces its entire current content with parsed markup");
```

---

## 3. Updating An Attribute

setAttribute changes an existing attribute's value exactly the same way it sets a brand new one and getAttribute reads whatever value currently sits there.

![setAttribute getAttribute and removeAttribute manage an attribute fully](../images/js-updating-elements/1789452290032-169467726.png)

*Together they cover reading changing and removing any attribute*

```javascript
// image.setAttribute("src", "new-photo.jpg") updates the image's existing src attribute
// let current = image.getAttribute("src") reads whatever value is currently set
console.log("setAttribute updates an existing attribute the same way it creates a new one");
```

---

## 4. Updating A Form Field's Value

An input element's value property reflects whatever text currently sits in that field and assigning to it programmatically updates what the user actually sees typed there.

![value reflects and controls a form field's current content](../images/js-updating-elements/1789452290630-484114240.png)

*Setting it programmatically updates the visible field right away*

```javascript
// searchInput.value = "" clears whatever the user had typed in a search field
console.log("assigning to value directly updates a form field's visible content");
```

---

## 5. Updating Multiple Attributes At Once

A single element often needs several related changes together and grouping those updates in one place keeps the logic behind a particular state change easy to follow.

```javascript
function markAsActive(element) {
    // element.classList.add("active");
    // element.setAttribute("aria-selected", "true");
    // element.tabIndex = 0;
    console.log("grouping related updates together keeps state changes easy to follow");
}
markAsActive({});
```

> 💡 **An Analogy For Updating Elements**
> 
> Updating an element is like repainting a room that already exists rather than building an entirely new one from scratch. The room's structure and location stay exactly the same while its appearance changes.

---

## 6. Reading Before Updating

Many updates depend on an element's current state which means reading a property or attribute first is often the natural first step before deciding exactly how to change it.

```javascript
function toggleLabel(currentText) {
    return currentText === "Show" ? "Hide" : "Show";
    // button.textContent = toggleLabel(button.textContent) would apply the new label
}
console.log(toggleLabel("Show")); // Hide
```

---

## 7. Batching Updates To Avoid Layout Thrashing

Reading a layout related property immediately after writing one can force the browser to recalculate layout repeatedly which is a real performance cost worth avoiding by grouping reads together separately from writes.

```javascript
function badPattern(elements) {
    // reading offsetHeight right after writing style forces repeated layout recalculation
    // elements.forEach((el) => { el.style.height = "100px"; console.log(el.offsetHeight); });
    console.log("interleaving reads and writes like this can trigger layout thrashing in a real browser");
}
badPattern([]);
```

---

## 8. A Quick Reference Table

| Piece | What It Updates |
|---|---|
| textContent | an element's plain text content |
| innerHTML | an element's content parsed as real markup |
| setAttribute | an existing or new attribute's value |
| value | a form field's currently displayed content |

---

## 9. Common Mistakes

- Using innerHTML for a simple text update when textContent would be safer
- Forgetting an update to value only affects what the field currently shows not its default
- Making several separate updates when grouping them together would read more clearly
- Updating an attribute without first reading its current value when that value actually mattered

---

## 10. Key Takeaways

- Updating an element changes something about content already on the page
- textContent and innerHTML both replace existing content but differ in safety
- setAttribute and getAttribute together manage an existing attribute's value
- A form field's value property reflects and controls its currently displayed content
- Reading an element's current state is often the natural first step before updating it

