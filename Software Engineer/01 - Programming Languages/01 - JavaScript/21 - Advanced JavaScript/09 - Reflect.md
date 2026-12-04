# Reflect

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-reflect

Proxy in the previous topic mentioned Reflect briefly as the standard way to perform an operation's original default behavior from inside a trap.

This topic covers Reflect directly since it's a built in object providing methods for the exact same fundamental operations a Proxy handler can intercept.

![Reflect provides methods for fundamental object operations](../images/js-reflect/1789458320915-775627483.png)

*These mirror the exact same operations a Proxy trap can intercept*

---

## 1. What Reflect Actually Is

Reflect is a built in object offering static methods for fundamental operations like reading a property or checking whether a key exists rather than relying on ordinary syntax to perform them.

> 💡 **What Is Reflect?**
> 
> Reflect is a built in object providing static methods for fundamental operations such as reading a property or setting one or checking whether a key exists. Its methods correspond directly to the exact same operations Proxy traps intercept since the two are designed to work naturally together.

---

## 2. Reflect Methods Mirror Proxy Traps

Every common Reflect method corresponds directly to a Proxy trap of the exact same name which is a deliberate design choice rather than a coincidence.

![Reflect methods correspond directly to Proxy trap names](../images/js-reflect/1789458321714-431495225.png)

*This close correspondence is exactly why the two are designed together*

| Reflect Method | Corresponding Proxy Trap |
|---|---|
| Reflect.get | the get trap |
| Reflect.set | the set trap |
| Reflect.deleteProperty | the deleteProperty trap |
| Reflect.has | the has trap |

---

## 3. Reflect Versus Ordinary Syntax

Reflect.get performs the exact same read Ordinary property access syntax would but as an explicit function call which is exactly what a Proxy trap needs when delegating to default behavior.

![Ordinary syntax and Reflect perform the exact same underlying operation](../images/js-reflect/1789458322315-614573146.png)

*Reflect simply expresses that same operation as a function call instead*

```javascript
let obj = { name: "Maya" };
console.log(obj.name);
console.log(Reflect.get(obj, "name")); // performs the exact same read as obj.name
```

---

## 4. Why Reflect Pairs Naturally With Proxy

A Proxy trap running custom logic often still needs to actually perform the original default operation afterward and Reflect is exactly the standard tool built for doing that cleanly.

![A trap runs custom logic then Reflect performs the default operation](../images/js-reflect/1789458322932-985507734.png)

*This combination is exactly why the two exist together*

```javascript
let handler = {
    set(obj, prop, value) {
        console.log("setting", prop, "to", value);
        return Reflect.set(obj, prop, value); // performs the actual default write
    },
};
let proxy = new Proxy({}, handler);
proxy.name = "Alex";
console.log(proxy.name);
```

---

## 5. Checking Property Existence With Reflect.has

Reflect.has performs the exact same check the in operator already does but as an explicit function call consistent with every other Reflect method's own style.

```javascript
let obj = { name: "Maya" };
console.log(Reflect.has(obj, "name"));
console.log("name" in obj); // the exact same check using the in operator instead
```

---

## 6. Deleting A Property With Reflect.deleteProperty

Reflect.deleteProperty removes a property and returns a boolean reporting success which is a slightly more consistent alternative to the delete operator's own less predictable return behavior.

```javascript
let obj = { name: "Maya" };
let success = Reflect.deleteProperty(obj, "name");
console.log(success);
console.log(obj.name);
```

> **Reflect Methods Consistently Return A Value**
> 
> Every Reflect method returns something meaningful and predictable such as a boolean for success which is more consistent than some of the older operators and methods it effectively mirrors.

---

## 7. Reflect Is Not A Constructor

Unlike Proxy Reflect is never called with new since every single one of its methods is a plain static function called directly on the Reflect object itself.

```javascript
console.log(typeof Reflect.get); // function
console.log(typeof Reflect); // object, and it's never instantiated with new
```

> 💡 **An Analogy For Reflect**
> 
> Reflect is like a standardized toolkit offering one dedicated tool for each specific job rather than relying on a mix of different everyday gestures like typing a period or using the delete key. Every tool behaves consistently and predictably the same way every time.

---

## 8. A Quick Reference Table

| Method | Purpose |
|---|---|
| Reflect.get | reads a property the same way ordinary syntax would |
| Reflect.set | writes a property returning a boolean for success |
| Reflect.has | checks property existence the same way the in operator does |
| Reflect.deleteProperty | removes a property returning a boolean for success |

---

## 9. Common Mistakes

- Calling Reflect with new even though it's never meant to be a constructor
- Forgetting a Proxy trap should typically delegate to Reflect for default behavior
- Assuming Reflect methods do something fundamentally different from ordinary syntax
- Not checking the boolean a Reflect method returns to confirm an operation succeeded

---

## 10. Key Takeaways

- Reflect provides static methods for the exact same fundamental operations Proxy traps intercept
- Reflect.get and Reflect.set perform the same reads and writes ordinary syntax would
- A Proxy trap commonly delegates to the matching Reflect method for default behavior
- Reflect methods consistently return a meaningful predictable value
- Reflect is never called with new since every method is a plain static function

