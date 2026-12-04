# JSON

*JavaScript › HTTP & APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-18-http-apis/js-json

Headers in the previous topic mentioned Content-Type describing a body's format without explaining that format itself in any depth.

JSON is by far the most common format for that body and this topic looks at exactly how JavaScript converts between real objects and JSON's own text representation.

![JSON is a text format for representing structured data](../images/js-json/1789455003321-743477897.png)

*It's the near universal format for a modern API's request and response bodies*

---

## 1. What JSON Actually Is

JSON stands for JavaScript Object Notation and it's a lightweight text format for representing structured data using the same basic shapes as JavaScript objects and arrays.

> 💡 **What Is JSON?**
> 
> JSON is a lightweight text format for representing structured data using object and array shapes similar to JavaScript's own. Despite its name it's language independent and every major programming language provides a way to convert between JSON text and its own native data structures.

```javascript
let jsonText = '{"name":"Maya","age":30}';
console.log(typeof jsonText);
```

---

## 2. Converting To JSON With stringify

JSON.stringify takes a JavaScript value and converts it into its JSON text representation which is exactly the format needed for a request body sent over the network.

![JSON.stringify converts a JavaScript value into JSON text](../images/js-json/1789455004096-257062106.png)

*This is exactly the format a request body needs to actually send*

```javascript
let user = { name: "Maya", age: 30, active: true };
let jsonText = JSON.stringify(user);
console.log(jsonText);
console.log(typeof jsonText);
```

---

## 3. Converting From JSON With parse

JSON.parse does the reverse conversion taking a JSON text string and turning it back into a real JavaScript value that can be worked with normally.

![JSON.parse converts JSON text back into a JavaScript value](../images/js-json/1789455004698-176477173.png)

*This is exactly what turns a response body back into a usable object*

```javascript
let jsonText = '{"name":"Maya","age":30}';
let user = JSON.parse(jsonText);
console.log(user.name);
console.log(typeof user);
```

---

## 4. What JSON Cannot Represent

A handful of JavaScript values have no equivalent in JSON at all and JSON.stringify either silently drops them or converts them in a way that loses information.

![Several JavaScript values have no true JSON equivalent](../images/js-json/1789455005263-563137053.png)

*stringify either drops these or converts them lossily*

```javascript
let data = {
    name: "Maya",
    greet: function () { return "hello"; },
    nothing: undefined,
    id: Symbol("unique"),
};
console.log(JSON.stringify(data));
```

> **Functions Symbols And Undefined Disappear Silently**
> 
> JSON.stringify simply omits a function undefined or symbol valued property from its output entirely rather than throwing an error which can be a surprising source of missing data if not expected.

---

## 5. Pretty Printing With Indentation

JSON.stringify accepts an optional third argument specifying an indentation amount which produces nicely formatted readable output instead of one long compact line.

```javascript
let user = { name: "Maya", age: 30 };
console.log(JSON.stringify(user, null, 2));
```

---

## 6. A Parse Error On Invalid JSON

Passing a malformed string to JSON.parse throws a SyntaxError which means parsing data from an untrusted source such as a network response should generally be wrapped in a try catch block.

```javascript
try {
    JSON.parse("not valid json at all");
} catch (err) {
    console.log(err.name);
}
```

> 💡 **An Analogy For JSON**
> 
> JSON is like a universal shipping crate format that any warehouse in the world knows how to pack and unpack regardless of what system that warehouse actually runs internally. The crate's shape stays the same even though what's inside came from very different places.

---

## 7. Filtering Properties With A Replacer

JSON.stringify's optional second argument accepts an array of property names to include or a function deciding what to keep which is useful for excluding sensitive fields from a serialized object.

```javascript
let user = { name: "Maya", email: "maya@example.com", password: "secret123" };
let safeJson = JSON.stringify(user, ["name", "email"]);
console.log(safeJson);
```

---

## 8. A Quick Reference Table

| Method | Direction |
|---|---|
| JSON.stringify | JavaScript value to JSON text |
| JSON.parse | JSON text back to a JavaScript value |
| Third argument to stringify | controls pretty printed indentation |
| A malformed string to parse | throws a SyntaxError |

---

## 9. Common Mistakes

- Assuming JSON.stringify preserves functions or undefined valued properties
- Forgetting JSON.parse throws on genuinely malformed input
- Calling JSON.parse on a value that's already a real JavaScript object
- Not wrapping JSON.parse in a try catch when parsing untrusted network data

---

## 10. Key Takeaways

- JSON is a lightweight text format for representing structured data
- JSON.stringify converts a JavaScript value into its JSON text form
- JSON.parse converts JSON text back into a usable JavaScript value
- Functions undefined and symbols have no true JSON equivalent and disappear
- A malformed string passed to JSON.parse throws a SyntaxError

