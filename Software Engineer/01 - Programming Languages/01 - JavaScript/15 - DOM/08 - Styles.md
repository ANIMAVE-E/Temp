# Styles

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-styles

classList in the previous topic handled changing an element's appearance through predefined CSS classes.

The style property offers a more direct route by letting JavaScript read and write individual CSS properties straight onto an element without needing a class defined anywhere at all.

![element.style reads and writes inline CSS directly](../images/js-styles/1789452556532-262069607.png)

*No predefined class is needed for this direct approach*

---

## 1. What The Style Property Actually Is

Every element has a style property representing its own inline CSS and setting a property on that object applies the equivalent inline style rule immediately.

> 💡 **What Is The Style Property?**
> 
> The style property is an object on every DOM element representing its inline CSS styles. Setting a property on it such as color or fontSize applies that exact style directly to the element immediately without needing a class or external stylesheet rule at all.

```javascript
// card.style.backgroundColor = "lightblue" applies an inline background color immediately
console.log("setting a style property applies that inline CSS rule directly to the element");
```

---

## 2. CSS Property Names Become CamelCase

A CSS property written with a dash in a stylesheet becomes a camelCase property name on the style object since a dash isn't valid inside a plain JavaScript identifier.

![A dashed CSS property becomes camelCase in JavaScript](../images/js-styles/1789452557291-745128556.png)

*This conversion applies to every multi word CSS property*

```javascript
// element.style.fontSize = "18px" corresponds to the CSS property font-size
// element.style.marginTop = "10px" corresponds to the CSS property margin-top
console.log("dashed CSS property names become camelCase on the style object");
```

---

## 3. Style Versus classList

Reaching for style directly makes sense for a one off dynamic value like a calculated position while classList fits better for toggling a predefined visual state that's already described in a stylesheet.

![Two different approaches for changing an element's appearance](../images/js-styles/1789452557858-688108838.png)

*Each one fits a genuinely different kind of situation*

| Approach | Fits Best When |
|---|---|
| element.style | a dynamic one off value like a calculated width |
| classList | toggling a predefined visual state already in a stylesheet |

---

## 4. Removing An Inline Style

Setting a style property to an empty string removes that specific inline style entirely letting whatever the stylesheet originally specified take back over.

```javascript
// card.style.backgroundColor = "" removes the inline override letting the stylesheet's rule apply again
console.log("assigning an empty string removes that specific inline style");
```

---

## 5. Reading The Actual Rendered Style With getComputedStyle

The style property only reflects an element's own inline styles and getComputedStyle is needed instead to read the final rendered value including anything that came purely from a stylesheet.

![getComputedStyle reads the truly final rendered style](../images/js-styles/1789452558411-585805250.png)

*This includes styles from a stylesheet not just inline ones*

```javascript
// let computed = getComputedStyle(card); computed.color reads the truly final rendered color
console.log("getComputedStyle reads the final rendered style including stylesheet rules");
```

> **The Style Property Alone Can Be Misleading**
> 
> Reading element.style.color directly only shows an inline value and returns an empty string for anything set purely through a stylesheet even though the element still visually has that color applied.

---

## 6. Setting Several Style Properties At Once

Setting cssText replaces an element's entire inline style string in one assignment which is convenient when several related properties all need to change together.

```javascript
// card.style.cssText = "color: white; background-color: navy; padding: 10px;"
console.log("cssText replaces the whole inline style string in a single assignment");
```

> 💡 **An Analogy For The Style Property**
> 
> The style property is like painting a single object by hand rather than assigning it to a category that already has a defined color scheme. It's direct and immediate but doesn't scale the same way a reusable predefined style does.

---

## 7. Setting CSS Custom Properties

A CSS custom property starting with two dashes can be set through setProperty since it doesn't map to a normal camelCase name the way a regular CSS property does.

```javascript
// card.style.setProperty("--theme-color", "coral") sets a custom CSS property
console.log("setProperty handles CSS custom properties that don't fit a regular camelCase name");
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| element.style.property | reads or writes a single inline CSS property directly |
| An empty string assignment | removes that specific inline style override |
| getComputedStyle | reads the final rendered style including stylesheet rules |
| cssText | replaces the entire inline style string at once |

---

## 9. Common Mistakes

- Forgetting CSS dashed property names become camelCase on the style object
- Reading element.style directly and expecting it to show stylesheet driven values
- Reaching for inline style changes when a predefined toggled class would be clearer
- Overwriting cssText entirely when only one small property actually needed to change

---

## 10. Key Takeaways

- The style property reads and writes an element's own inline CSS directly
- Dashed CSS property names become camelCase property names in JavaScript
- classList fits better than style for toggling a predefined visual state
- getComputedStyle reads the truly final rendered style including stylesheet rules
- cssText replaces an element's entire inline style string in one assignment

