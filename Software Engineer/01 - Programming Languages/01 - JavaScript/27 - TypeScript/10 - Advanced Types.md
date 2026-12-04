# Advanced Types

*JavaScript › TypeScript*

Source: https://algorithmxlr8.io/languages/javascript/module-27-typescript/js-advanced-types

Utility types showed TypeScript's own built in helpers deriving new types automatically from an existing one.

This closing topic goes one level deeper into the type level tools those utility types are actually built from since keyof mapped types and conditional types let a developer write similarly powerful type transformations by hand.

![Conditional types mapped types and more form TypeScript's most expressive tools](../images/js-advanced-types/1789587926371-522643030.png)

*These are exactly the tools built in utility types are themselves constructed from*

---

## 1. keyof Extracts An Object Type's Property Names

keyof applied to an object type produces a union of every one of that type's property names expressed as literal strings.

![keyof produces a union of an object type's property names as literal strings](../images/js-advanced-types/1789587927617-664798722.png)

*This lets a type expression reference exactly which keys an object actually has*

```javascript
// type User = { name: string; age: number };
// type UserKey = keyof User;
let userKeys = ["name", "age"];
function isUserKey(key) {
    return userKeys.includes(key);
}
console.log(isUserKey("name") === true);
console.log(isUserKey("email") === false);
```

---

## 2. Indexed Access Types

Writing a type followed by square brackets holding a specific key name extracts exactly that one property's own type from a larger object type.

```javascript
// type User = { name: string; age: number };
// type Age = User["age"];
let user = { name: "Maya", age: 30 };
let age = user["age"];
console.log(typeof age === "number");
```

---

## 3. The typeof Type Operator

TypeScript's own typeof used inside a type position extracts an existing value's inferred type rather than the plain JavaScript typeof which reports a runtime string instead.

```javascript
let config = { host: "localhost", port: 3000 };
// type Config = typeof config;
function useConfig(c) {
    return typeof c.host === "string" && typeof c.port === "number";
}
console.log(useConfig(config) === true);
```

> 💡 **What Do Advanced Types Add?**
> 
> Advanced type level tools like keyof mapped types and conditional types let a developer write powerful type transformations by hand. These same tools are exactly what TypeScript's own built in utility types are constructed from underneath.

---

## 4. Mapped Types

A mapped type loops over every key of an existing type transforming each property along the way which is exactly how Partial and Readonly are actually implemented internally.

![A mapped type loops over every key of an existing type transforming each one](../images/js-advanced-types/1789587928418-503776751.png)

*This looping mechanism is exactly how Partial and Readonly work internally*

```javascript
// type Flags<T> = { [K in keyof T]: boolean };
function toFlags(obj) {
    let flags = {};
    for (let key in obj) {
        flags[key] = Boolean(obj[key]);
    }
    return flags;
}
let flags = toFlags({ name: "Maya", age: 0 });
console.log(flags.name === true);
console.log(flags.age === false);
```

---

## 5. Conditional Types

A conditional type resolves to one of two result types based on whether one type extends another producing genuinely different output types depending purely on that condition.

![A conditional type resolves to different result types based on an extends check](../images/js-advanced-types/1789587929351-672116700.png)

*This lets a type expression itself branch the exact same way ordinary code does*

```javascript
// type IsString<T> = T extends string ? true : false;
function isStringValue(value) {
    return typeof value === "string";
}
console.log(isStringValue("hi") === true);
console.log(isStringValue(5) === false);
```

---

## 6. Template Literal Types

A template literal type builds new string literal types by combining existing ones inside backtick syntax the exact same way a normal template literal builds a runtime string.

```javascript
// type EventName = `on${Capitalize<string>}`;
function toEventName(name) {
    return "on" + name.charAt(0).toUpperCase() + name.slice(1);
}
console.log(toEventName("click") === "onClick");
```

---

## 7. The infer Keyword

infer used inside a conditional type captures part of a matched type as a brand new named type variable which ReturnType itself actually relies on internally to extract a function's return type.

| Utility | Built Using infer |
|---|---|
| ReturnType | captures a function's own return type |
| Parameters | captures a function's own parameter types |

> **This Concludes The JavaScript Course**
> 
> From the very first variable declaration through these final advanced TypeScript type tools this course has now covered the language end to end across every module.

---

## 8. An Analogy For Advanced Types

These advanced type tools behave like a set of precision instruments letting a skilled craftsperson shape something exactly right rather than settling for whatever the standard off the shelf tool alone could produce.

> 💡 **An Analogy For Advanced Types**
> 
> Advanced type tools are like a set of precision instruments letting a skilled craftsperson shape something exactly right. A standard off the shelf tool alone often cannot reach that same level of precise custom fit.

---

## 9. Common Mistakes

- Reaching for a hand rolled mapped type when a built in utility type already covers it
- Confusing TypeScript's typeof type operator with plain JavaScript's runtime typeof
- Writing an overly complex conditional type where a simpler union would suffice
- Forgetting these advanced type tools exist purely at compile time with no runtime cost

---

## 10. Key Takeaways

- keyof extracts a union of an object type's property names
- Indexed access types pull one specific property's type out of a larger type
- Mapped types loop over an existing type's keys transforming each property
- Conditional types resolve to different result types based on an extends check
- infer captures part of a matched type as a reusable named type variable

