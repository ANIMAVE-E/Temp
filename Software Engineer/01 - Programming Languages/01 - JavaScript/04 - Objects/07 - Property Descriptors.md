# Property Descriptors

*JavaScript › Objects*

Source: https://algorithmxlr8.io/languages/javascript/module-4-objects/js-property-descriptors

Every property on an object carries more information than just its value even though that extra information stays invisible during normal everyday use.

That hidden information is called a property descriptor and this topic covers what it contains along with how to read and change it directly for the rare situations that actually call for it.

![Every property has hidden metadata behind it](../images/js-property-descriptors/1789283803389-948213754.png)

*This metadata controls exactly how that property is allowed to behave*

---

## 1. What A Property Descriptor Actually Is

A property descriptor is an object describing a property's value along with a few flags that control whether it can be changed or listed or reconfigured.

> 💡 **What Is A Property Descriptor?**
> 
> A property descriptor is the internal object JavaScript keeps for every property and it holds its value along with a set of flags that decide how that property behaves. Most of the time these flags stay invisible and simply default to their normal permissive settings.

---

## 2. Reading A Property's Descriptor

Object.getOwnPropertyDescriptor reveals the full descriptor behind any given property on an object.

```javascript
let user = { name: "Asha" };
let descriptor = Object.getOwnPropertyDescriptor(user, "name");

console.log(descriptor);
// { value: 'Asha', writable: true, enumerable: true, configurable: true }
```

---

## 3. The Three Main Flags

Every descriptor carries three boolean flags controlling exactly what's allowed to happen to that property afterward.

![Three separate switches controlling three separate behaviors](../images/js-property-descriptors/1789283804260-142170039.png)

*Each flag can be toggled completely independently of the other two*

| Flag | What It Controls |
|---|---|
| writable | Whether the property's value can be reassigned |
| enumerable | Whether the property shows up in a for in loop or Object.keys |
| configurable | Whether the property can be deleted or its descriptor changed later |

---

## 4. Default Flag Values

A property added the normal way through an object literal or a plain assignment gets all three flags set to true automatically.

![Two very different starting points](../images/js-property-descriptors/1789283804945-478614291.png)

*Object.defineProperty requires you to opt in explicitly to the permissive defaults*

```javascript
let user = { name: "Asha" };
console.log(Object.getOwnPropertyDescriptor(user, "name"));
// writable true, enumerable true, configurable true, all the friendly defaults
```

---

## 5. Changing A Descriptor With Object.defineProperty

Object.defineProperty lets you set a property's value and its flags explicitly rather than relying on the usual defaults.

```javascript
let user = {};
Object.defineProperty(user, "name", {
    value: "Asha",
    writable: false,
    enumerable: true,
    configurable: false
});

console.log(user.name); // Asha
user.name = "Raj";      // silently ignored in non strict code
console.log(user.name); // still Asha
```

> **Object.defineProperty defaults every unspecified flag to false**
> 
> Unlike a normal property assignment any flag you leave out of the descriptor object passed to defineProperty falls back to false rather than true and that catches people off guard the first time they use it.

---

## 6. Making A Property Non Enumerable

Setting enumerable to false hides a property from for in loops and Object.keys and JSON.stringify while still leaving it fully readable through direct dot or bracket access.

```javascript
let user = { name: "Asha" };
Object.defineProperty(user, "internalId", {
    value: "abc123",
    enumerable: false
});

console.log(Object.keys(user)); // [ 'name' ], internalId is hidden from this list
console.log(user.internalId);   // abc123, still directly readable
```

---

## 7. Practical Use Cases

![Each flag maps to a specific real world need](../images/js-property-descriptors/1789283805645-937534295.png)

*Most everyday code never touches these directly since the defaults already cover typical needs*

> 💡 **An Analogy For Property Descriptors**
> 
> A plain property is like an unlocked drawer anyone can open and refill freely. Adjusting a property's descriptor is like installing a specific lock on that drawer and choosing separately whether it can be refilled or whether it even shows up on the list of drawers in the room at all.

---

## 8. Object.freeze Uses Descriptors Under The Hood

Object.freeze locks down every property on an object in one single call by setting writable and configurable to false across the board and gives a quick way to protect a whole object without configuring every flag by hand.

```javascript
let settings = Object.freeze({ theme: "dark" });

settings.theme = "light"; // silently ignored in non strict code
console.log(settings.theme); // dark, the frozen object never changed
```

---

## 9. Common Mistakes

- Assuming a property added through Object.defineProperty gets the same friendly defaults as a normal assignment
- Forgetting that writable false silently ignores an assignment instead of throwing an error in non strict code
- Setting configurable to false and then being unable to change that flag again later since that change requires configurable to still be true
- Reaching for property descriptors constantly when the simple default behavior would already do the job

---

## 10. Key Takeaways

- Every property carries a descriptor holding its value alongside writable and enumerable and configurable flags
- A normally assigned property gets all three flags set to true by default
- Object.defineProperty defaults every unspecified flag to false rather than true
- enumerable false hides a property from loops and Object.keys while still keeping it directly readable
- configurable false locks a property's descriptor in place and blocks further changes to those flags

