# Default Export

*JavaScript › Modules*

Source: https://algorithmxlr8.io/languages/javascript/module-10-modules/js-default-export

The previous topic covered named exports in full depth and that's the kind of export a module can have any number of.

This topic covers the other kind called the default export and it's the single main thing a module offers and the one previewed only briefly back when export itself was first introduced.

![A default export represents one module's single main offering](../images/js-default-export/1789369584407-350555911.png)

*It doesn't need curly braces or a matching name on import at all*

---

## 1. What A Default Export Actually Is

A default export marks a single value as a module's main offering and is importable under any name the importing file chooses rather than one fixed name that has to match.

> 💡 **What Is A Default Export?**
> 
> A default export is the one value a module designates as its primary export using the default keyword. Unlike a named export it isn't tied to a specific fixed name and an importing file is free to call it whatever makes sense in that file.

---

## 2. Writing A Default Export

Adding default after the export keyword marks that specific value as the module's default whether it's a function or a class or a plain value.

```javascript
export default class Calculator {
    add(a, b) {
        return a + b;
    }
}
```

---

## 3. A Module Can Only Have One Default Export

Attempting to write a second default export in the same file produces a syntax error immediately since a module can only designate a single value as its primary offering.

![A hard limit similar to the constructor rule covered in an earlier module](../images/js-default-export/1789369585270-395803240.png)

*There's no ambiguity about which export a plain import statement should reach for*

```javascript
export default class Calculator {}
// a second export default line here would be a syntax error
```

---

## 4. Importing A Default Export Under Any Name

Importing a default export never requires matching a specific name since the importing file simply chooses whatever local name makes the most sense for its own code.

![Total freedom on the importing side](../images/js-default-export/1789369585897-745589436.png)

*This is the exact opposite of the strict name matching required for named imports*

```javascript
// import Calculator from "./Calculator.js";
// import MyCalc from "./Calculator.js"; // equally valid, any name works

class Calculator {}
let calc = new Calculator(); // standing in for either import above
console.log(calc);
```

---

## 5. Exporting A Value Or Function As Default

A default export isn't limited to classes since a plain function or even a plain value can be marked as a module's default the exact same way.

```javascript
export default function greet(name) {
    console.log("Hello, " + name);
}
```

---

## 6. Default Export With A Separate Declaration

A value can be declared normally first and marked as the default export afterward in a separate line rather than combining both in one single statement.

```javascript
function greet(name) {
    console.log("Hello, " + name);
}

export default greet;
```

> **Both styles are equally valid**
> 
> Combining the declaration and the default export into one line or keeping them separate comes down entirely to preference since neither one behaves any differently at runtime.

---

## 7. When A Default Export Is The Right Fit

A default export fits naturally whenever a file's entire purpose is one single class or function and that's the opposite situation from the several related pieces a named export set fits better.

![One clear main thing per file](../images/js-default-export/1789369586480-44216969.png)

*This is a common and deliberate contrast to what named exports are meant for*

> 💡 **An Analogy For A Default Export**
> 
> A default export is like the main dish on a restaurant's menu that comes with its own house name but a customer is still free to order it and call it whatever they like at their own table. Named exports are more like individually labeled side dishes that keep their specific names no matter who orders them.

---

## 8. Re Exporting A Default

Re exporting another module's default export using the pattern briefly covered back in the export topic needs a slightly different syntax since default isn't a real name to reference directly.

```javascript
// export { default } from "./Calculator.js";
// export { default as Calculator } from "./Calculator.js"; // giving it a real local name
```

---

## 9. Common Mistakes

- Trying to write more than one default export in the same file
- Wrapping a default import in curly braces the way a named import requires
- Forgetting that a default export's local import name has nothing to do with how it was originally named
- Reaching for a default export when a module actually offers several separate related pieces better suited to named exports

---

## 10. Key Takeaways

- A default export marks the single main value a module offers using the default keyword
- A module can only ever have one default export
- A default import never needs curly braces and can be given any local name
- A default export can be a class or a function or a plain value declared separately or inline
- Default exports fit files whose entire purpose is one single main thing

