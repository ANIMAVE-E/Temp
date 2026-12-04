# Proxy

*JavaScript › Advanced JavaScript*

Source: https://algorithmxlr8.io/languages/javascript/module-21-advanced-javascript/js-proxy

Every object covered throughout this course so far behaved in exactly the standard predictable way JavaScript defines for reading and writing a property.

Proxy makes that behavior itself fully customizable since it wraps an object and lets code intercept fundamental operations like reading or writing a property before they actually happen.

![Proxy wraps an object and intercepts operations performed on it](../images/js-proxy/1789458116329-563507011.png)

*This lets code customize behavior JavaScript normally handles automatically*

---

## 1. What A Proxy Actually Is

A Proxy wraps a target object and lets a handler object define custom behavior for fundamental operations like reading or writing one of its properties.

> 💡 **What Is A Proxy?**
> 
> A Proxy wraps a target object with a handler object defining custom traps for fundamental operations like reading or writing a property. Code interacting with the Proxy triggers these traps instead of the default behavior and this lets a program intercept and customize how an object actually behaves.

---

## 2. Creating A Proxy

new Proxy takes a target object and a handler object where the handler defines traps intercepting specific operations performed on that target.

![A Proxy needs both a target object and a handler object](../images/js-proxy/1789458117797-787143235.png)

*The handler defines exactly which operations get intercepted*

```javascript
let target = { name: "Maya" };
let handler = {};
let proxy = new Proxy(target, handler);
console.log(proxy.name); // an empty handler simply passes operations straight through
```

---

## 3. The get And set Traps

The get trap intercepts reading a property and the set trap intercepts writing one which are by far the two most commonly used traps in real code.

![get intercepts reads while set intercepts writes](../images/js-proxy/1789458117197-313586909.png)

*These are the two most commonly used traps in practice*

```javascript
let target = { name: "Maya" };
let handler = {
    get(obj, prop) {
        console.log("reading property:", prop);
        return obj[prop];
    },
    set(obj, prop, value) {
        console.log("writing property:", prop, "to", value);
        obj[prop] = value;
        return true;
    },
};
let proxy = new Proxy(target, handler);
console.log(proxy.name);
proxy.name = "Alex";
```

---

## 4. A Practical Validation Example

A set trap that rejects an invalid value before it's actually assigned is a genuinely common real use for Proxy since it enforces a rule at the exact moment a property is written.

![Validation logging and default values are common real Proxy uses](../images/js-proxy/1789458118382-679632688.png)

*Each one relies on intercepting an operation before it actually completes*

```javascript
let handler = {
    set(obj, prop, value) {
        if (prop === "age" && typeof value !== "number") {
            throw new TypeError("age must be a number");
        }
        obj[prop] = value;
        return true;
    },
};
let user = new Proxy({}, handler);
user.age = 30;
console.log(user.age);
try {
    user.age = "not a number";
} catch (err) {
    console.log(err.message);
}
```

---

## 5. Providing A Default Value With get

A get trap returning a fallback value when a property doesn't actually exist on the target lets a Proxy provide sensible defaults without the target object needing every possible key predefined.

```javascript
let withDefaults = new Proxy({}, {
    get(obj, prop) {
        return prop in obj ? obj[prop] : "default value";
    },
});
console.log(withDefaults.anything);
withDefaults.set = "actual value";
console.log(withDefaults.set);
```

> **Proxy Traps Have Many More Options**
> 
> Beyond get and set a handler can also define traps for deleting a property checking existence with in and several other fundamental operations though get and set cover the overwhelming majority of real use cases.

---

## 6. Reflect Often Pairs With Proxy

A trap commonly needs to actually perform the original operation after its custom logic runs and Reflect covered in the very next topic provides the standard way to do exactly that.

```javascript
let handler = {
    get(obj, prop) {
        console.log("intercepted read of", prop);
        return Reflect.get(obj, prop); // performs the original default read operation
    },
};
let proxy = new Proxy({ value: 42 }, handler);
console.log(proxy.value);
```

> 💡 **An Analogy For Proxy**
> 
> A Proxy is like a receptionist standing in front of an office intercepting every visitor before they actually reach the person inside. The receptionist can log a visit deny entry or simply wave someone straight through to the real destination.

---

## 7. Logging Every Access For Debugging

Wrapping an object in a Proxy that logs every single read is a genuinely useful debugging technique for tracking down exactly where and when a specific property actually gets accessed.

```javascript
let accessLog = [];
let tracked = new Proxy({ count: 0 }, {
    get(obj, prop) {
        accessLog.push(prop);
        return obj[prop];
    },
});
tracked.count;
tracked.count;
console.log(accessLog);
```

---

## 8. A Quick Reference Table

| Piece | Purpose |
|---|---|
| new Proxy(target and handler) | creates a wrapped object with customizable behavior |
| get trap | intercepts reading a property |
| set trap | intercepts writing a property |
| Reflect | performs the original default operation inside a trap |

---

## 9. Common Mistakes

- Forgetting a set trap must return true to signal a successful write
- Not using Reflect to perform the original operation when a trap still needs it
- Assuming every property access anywhere automatically goes through a Proxy
- Adding validation logic so heavy it noticeably slows down every single property access

---

## 10. Key Takeaways

- A Proxy wraps a target object with a handler defining custom traps
- get intercepts reading a property while set intercepts writing one
- Common uses include validation logging and providing default values
- Reflect provides the standard way to perform the original operation inside a trap
- A Proxy customizes fundamental behavior JavaScript normally handles automatically

