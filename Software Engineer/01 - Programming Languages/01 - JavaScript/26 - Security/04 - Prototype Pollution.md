# Prototype Pollution

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-prototype-pollution

The prototype chain covered in an earlier module explained how every plain object quietly inherits from Object.prototype by default.

Prototype pollution abuses exactly that shared inheritance since injecting a malicious key into Object.prototype itself corrupts every single object across an entire running program at once.

![Untrusted input reaching a careless merge function can modify Object.prototype itself](../images/js-prototype-pollution/1789586643271-641327616.png)

*Every single object in the entire program shares and is affected by that same prototype*

---

## 1. Why Object.prototype Is So Dangerous To Pollute

Every plain object created without special handling ultimately inherits from the exact same shared Object.prototype which is precisely why corrupting it has such an enormous blast radius.

![Every plain object ultimately inherits from the exact same shared Object.prototype](../images/js-prototype-pollution/1789586644388-401118373.png)

*Corrupting that one shared prototype affects every single object at once*

```javascript
let obj = {};
console.log(Object.getPrototypeOf(obj) === Object.prototype);
```

---

## 2. A Minimal Pollution Example

Directly assigning a property onto Object.prototype demonstrates exactly how that single change instantly becomes visible on every other plain object in the program.

```javascript
Object.prototype.isAdmin = true;
let randomObject = {};
console.log(randomObject.isAdmin === true);
delete Object.prototype.isAdmin;
```

---

## 3. How A Careless Merge Function Gets Exploited

A recursive merge function copying keys from an untrusted object without checking for __proto__ can let an attacker's crafted input reach all the way up to Object.prototype itself.

![An unchecked merge function can let a __proto__ key reach Object.prototype directly](../images/js-prototype-pollution/1789586645242-181358090.png)

*Checking for that dangerous key explicitly blocks the pollution before it happens*

```javascript
function unsafeMerge(target, source) {
    for (let key in source) {
        if (typeof source[key] === "object" && source[key] !== null) {
            if (typeof target[key] !== "object" || target[key] === null) target[key] = {};
            unsafeMerge(target[key], source[key]);
        } else {
            target[key] = source[key];
        }
    }
    return target;
}
let malicious = JSON.parse('{"__proto__": {"polluted": true}}');
unsafeMerge({}, malicious);
console.log(({}).polluted === true);
delete Object.prototype.polluted;
```

> 💡 **What Is Prototype Pollution?**
> 
> Prototype pollution injects a malicious key into Object.prototype itself which every plain object shares by inheritance. A careless recursive merge function copying an untrusted __proto__ key is the most common way this actually happens.

---

## 4. Defending With An Explicit Key Check

Explicitly rejecting dangerous keys like __proto__ constructor and prototype before copying anything closes off the most common path an attacker would actually use to reach Object.prototype.

![Object.create null and explicit dangerous key checks are two real defense patterns](../images/js-prototype-pollution/1789586646288-411631481.png)

*Both approaches close off the path an attacker would actually use to pollute*

```javascript
function safeMerge(target, source) {
    let dangerous = ["__proto__", "constructor", "prototype"];
    for (let key in source) {
        if (dangerous.includes(key)) continue;
        if (typeof source[key] === "object" && source[key] !== null) {
            if (typeof target[key] !== "object" || target[key] === null) target[key] = {};
            safeMerge(target[key], source[key]);
        } else {
            target[key] = source[key];
        }
    }
    return target;
}
let malicious = JSON.parse('{"__proto__": {"polluted": true}}');
safeMerge({}, malicious);
console.log(({}).polluted === undefined);
```

---

## 5. Using Object.create(null) For A Prototype Free Object

An object created with Object.create(null) has no prototype at all which means it can never be affected by prototype pollution since it never inherits from Object.prototype in the first place.

```javascript
let safeObject = Object.create(null);
console.log(Object.getPrototypeOf(safeObject) === null);
console.log(safeObject.toString === undefined);
```

---

## 6. Where Untrusted Input Typically Enters

JSON.parse on request body data and a query string parser are two of the most common entry points where an attacker's crafted __proto__ payload actually first reaches application code.

| Entry Point | Risk |
|---|---|
| JSON.parse on user submitted data | high if merged unsafely afterward |
| A query string or form field parser | high if merged unsafely afterward |

> **Newer JavaScript Also Freezes Built Ins Sometimes**
> 
> Object.freeze applied to Object.prototype itself blocks any further modification entirely though this needs to be done deliberately since it isn't the default behavior.

---

## 7. Using Map Instead Of A Plain Object For Untrusted Keys

A Map stores its keys completely separate from any prototype chain which means a key literally named __proto__ behaves as nothing more than an ordinary harmless string there.

```javascript
let safeMap = new Map();
safeMap.set("__proto__", { polluted: true });
console.log(({}).polluted === undefined);
console.log(safeMap.get("__proto__").polluted === true);
```

---

## 8. An Analogy For Prototype Pollution

Prototype pollution behaves like tampering with a shared master template used to print every single form in a building rather than damaging just one individual copy.

> 💡 **An Analogy For Prototype Pollution**
> 
> Prototype pollution is like tampering with a shared master template used to print every single form in a building. Damaging that one master template corrupts every future copy rather than just a single individual form.

---

## 9. Common Mistakes

- Writing a recursive merge function without ever checking for dangerous keys
- Assuming JSON.parse alone is safe when the real risk comes from what happens after
- Forgetting Object.create(null) objects lack familiar methods like toString
- Trusting a deep clone or merge utility without confirming it actually guards against this

---

## 10. Key Takeaways

- Prototype pollution corrupts Object.prototype which every plain object shares
- A careless recursive merge is the most common way pollution actually happens
- Explicitly rejecting __proto__ constructor and prototype blocks the common path
- Object.create(null) creates an object immune to prototype pollution entirely
- Untrusted JSON input merged carelessly is the typical real world entry point

