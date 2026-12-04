# Attributes

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-attributes

Earlier topics in this module mentioned setAttribute in passing while focused mainly on creating updating and removing whole elements.

This topic looks specifically at attributes themselves since reading and writing them correctly is a common task that comes up constantly once real elements are involved.

![An HTML attribute becomes accessible through JavaScript](../images/js-attributes/1789452418366-695532854.png)

*Reading and writing attributes correctly matters throughout real DOM work*

---

## 1. The Core Attribute Methods

getAttribute setAttribute and hasAttribute together cover reading writing and checking for the existence of any attribute by its exact string name.

> 💡 **What Are DOM Attributes?**
> 
> DOM attributes are the name value pairs written directly in an element's HTML markup such as id class or src. JavaScript can read write and remove them through methods like getAttribute and setAttribute regardless of whether that attribute is one of the common well known ones.

![getAttribute setAttribute and hasAttribute cover the core cases](../images/js-attributes/1789452419160-92248206.png)

*Together they manage any attribute purely by its string name*

```javascript
// let src = image.getAttribute("src") reads the current src attribute
// image.setAttribute("src", "new.jpg") writes a new value
// let exists = image.hasAttribute("alt") checks whether alt is present at all
console.log("getAttribute setAttribute and hasAttribute together cover most attribute work");
```

---

## 2. Removing An Attribute Entirely

removeAttribute deletes an attribute completely rather than just setting it to an empty string which matters for attributes whose mere presence changes behavior regardless of value.

```javascript
// button.removeAttribute("disabled") removes the attribute entirely re enabling the button
console.log("removeAttribute deletes the attribute rather than setting it to an empty string");
```

> **Boolean Attributes Care About Presence Not Value**
> 
> An attribute like disabled or checked is considered true simply by being present at all regardless of what string value it's set to which makes removeAttribute the correct way to actually turn it off.

---

## 3. Attributes Versus DOM Properties

An HTML attribute sets an element's initial state while the matching DOM property reflects its current live state and the two can drift apart once a user actually interacts with the page.

![Attributes represent initial state while properties reflect live state](../images/js-attributes/1789452419793-501584548.png)

*The two can drift apart after real user interaction happens*

```javascript
// input.getAttribute("value") stays whatever the original HTML said
// input.value reflects whatever the user has actually typed right now
console.log("an attribute reflects initial HTML state while a property reflects live current state");
```

---

## 4. Custom Data Attributes

An attribute prefixed with data dash is specifically reserved for storing custom information on an element and JavaScript accesses these through the dataset property using camelCase names.

![data dash attributes are accessible through dataset](../images/js-attributes/1789452420395-375540014.png)

*This is the standard sanctioned way to attach custom data to an element*

```javascript
// <div data-user-id="42"> becomes accessible as element.dataset.userId
// element.dataset.userId = "99" would update the data-user-id attribute directly
console.log("dataset exposes every data dash attribute using camelCase property names");
```

> 💡 **An Analogy For Attributes**
> 
> An HTML attribute is like a label printed on a shipping box describing its original contents while the matching DOM property is more like checking what's actually inside the box right now. The label and the real contents can disagree once the box has been opened and used.

---

## 5. Toggling An Attribute Based On A Condition

Deciding whether to set or remove an attribute usually comes down to a simple condition check and this pattern shows up constantly for things like disabling a button while a request is in progress.

```javascript
function updateButtonState(isLoading) {
    // if (isLoading) button.setAttribute("disabled", "");
    // else button.removeAttribute("disabled");
    console.log("loading state is now:", isLoading);
}
updateButtonState(true);
updateButtonState(false);
```

---

## 6. Getting Every Attribute An Element Has

The attributes property exposes every attribute currently on an element as a special collection which is useful when the exact set of attributes isn't known in advance.

```javascript
// Array.from(element.attributes).forEach((attr) => console.log(attr.name, attr.value))
console.log("the attributes property exposes every current attribute as a collection");
```

---

## 7. Attribute Names Are Case Insensitive In HTML

HTML attribute names are matched case insensitively which means getAttribute and setAttribute treat a name like dataId and dataid identically even though that same distinction matters for a regular JavaScript object key.

```javascript
console.log("HTML attribute names are case insensitive unlike a plain JavaScript object's own property keys");
```

---

## 8. A Quick Reference Table

| Method Or Property | Purpose |
|---|---|
| getAttribute and setAttribute | read and write any attribute by its exact name |
| hasAttribute | checks whether an attribute is present at all |
| removeAttribute | deletes an attribute entirely |
| dataset | accesses every data dash attribute using camelCase names |

---

## 9. Common Mistakes

- Confusing an attribute's original value with a property's current live value
- Setting a boolean attribute to an empty string instead of removing it entirely
- Forgetting dataset uses camelCase while the actual HTML attribute uses dashes
- Reaching for setAttribute when a direct property assignment would be simpler and clearer

---

## 10. Key Takeaways

- getAttribute setAttribute and hasAttribute cover reading writing and checking any attribute
- removeAttribute deletes an attribute entirely rather than setting an empty value
- An attribute reflects initial HTML state while a matching property reflects live state
- Custom data dash attributes are accessed through dataset using camelCase names
- Toggling an attribute based on a condition is a common everyday pattern

