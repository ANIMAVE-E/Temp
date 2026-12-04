# Function Factory

*JavaScript › Closures*

Source: https://algorithmxlr8.io/languages/javascript/module-6-closures/js-function-factory

Closures already showed how a returned function can remember variables from the function that created it. A function factory takes that exact idea and turns it into a deliberate and reusable design pattern.

This topic focuses specifically on writing factories well and covers configuration options and validation and a couple of realistic use cases you'll actually run into.

![The shape every function factory follows](../images/js-function-factory/1789289404905-791035940.png)

*Configuration goes in and a customized function comes back out*

---

## 1. What A Function Factory Actually Is

A function factory is a function whose entire job is producing other functions and each one is customized based on whatever arguments the factory itself received.

> 💡 **What Is A Function Factory?**
> 
> A function factory is a function that returns a new function and that returned function's behavior is shaped by the arguments passed into the factory. Each call to the factory produces its own independent closure over those arguments.

---

## 2. A Simple Example

A factory generating a greeting function for a specific language shows the core pattern clearly.

```javascript
function createGreeter(greeting) {
    return function(name) {
        return greeting + " " + name + "!";
    };
}

let greetInEnglish = createGreeter("Hello");
let greetInSpanish = createGreeter("Hola");

console.log(greetInEnglish("Asha")); // Hello Asha!
console.log(greetInSpanish("Raj"));  // Hola Raj!
```

---

## 3. Why Use A Factory Instead Of Writing Each Function By Hand

Writing every variation of a function manually repeats the same underlying logic each time while a factory generates every variation from a single shared blueprint that only needs to be written and tested once.

![One blueprint replaces many repeated functions](../images/js-function-factory/1789289405998-426246134.png)

*This is the entire practical payoff of the pattern*

---

## 4. Factories With Multiple Parameters

A factory can accept several parameters at once and gives the functions it generates more than one dimension of customization.

```javascript
function createValidator(minLength, maxLength) {
    return function(value) {
        return value.length >= minLength && value.length <= maxLength;
    };
}

let isValidUsername = createValidator(3, 20);
console.log(isValidUsername("ab"));        // false
console.log(isValidUsername("Asha"));      // true
```

---

## 5. Accepting An Options Object Instead

Once a factory needs several optional settings accepting a single options object with default values often reads more clearly than a long list of separate parameters.

![A cleaner shape for several optional settings](../images/js-function-factory/1789289406684-213537165.png)

*This scales better as the number of configuration choices grows*

```javascript
function createFormatter(options = {}) {
    let prefix = options.prefix || "";
    let suffix = options.suffix || "";

    return function(value) {
        return prefix + value + suffix;
    };
}

let formatPrice = createFormatter({ prefix: "$" });
console.log(formatPrice("50")); // $50
```

---

## 6. Validating Configuration Inside The Factory

Checking the factory's own arguments before returning anything catches a bad configuration immediately rather than letting it silently produce a broken function.

```javascript
function createDivider(divisor) {
    if (divisor === 0) {
        throw new Error("divisor cannot be zero");
    }
    return function(number) {
        return number / divisor;
    };
}

let divideByFive = createDivider(5);
console.log(divideByFive(20)); // 4
```

> **Fail fast at the factory level rather than inside the generated function**
> 
> Catching a bad configuration the moment the factory runs is much easier to debug than discovering it only when the generated function is finally called somewhere far away in the codebase.

---

## 7. A Realistic Use Case: Event Handlers

A factory generating event handlers can bake in details specific to each handler without repeating the same setup code for every single one.

![Removing repetition from a common real world task](../images/js-function-factory/1789289407299-208661846.png)

*Each generated handler still behaves independently despite sharing the same factory*

```javascript
function createClickLogger(label) {
    return function() {
        console.log("Clicked: " + label);
    };
}

let logSaveClick = createClickLogger("Save button");
let logCancelClick = createClickLogger("Cancel button");

logSaveClick();   // Clicked: Save button
logCancelClick(); // Clicked: Cancel button
```

> 💡 **An Analogy For Function Factories**
> 
> A function factory is like a custom cake mold that accepts a chosen flavor before it's used. Every cake that comes out of that mold shares the same shape but tastes exactly like whatever flavor was poured in at the very start.

---

## 8. Factory Versus Plain Function Versus Class

A function factory sits alongside a couple of other tools that solve similar problems and picking the right one usually comes down to how much state and behavior actually needs bundling together.

| Tool | Best Fit |
|---|---|
| A plain function with a parameter | A single simple behavior with no need to remember state between calls |
| A function factory | Generating several customized functions that each remember their own configuration |
| A class covered in a later module | Bundling multiple related pieces of state and behavior together as one object |

---

## 9. Common Mistakes

- Writing many nearly identical functions by hand when a single factory would cover every case
- Forgetting to validate a factory's own arguments and letting a bad configuration slip through silently
- Overusing factories for cases where a plain function with a parameter would already be simple enough
- Confusing a factory function with the functions it actually generates when debugging

---

## 10. Key Takeaways

- A function factory is a function whose job is producing other customized functions
- Each call to a factory creates its own independent closure over whatever arguments it received
- An options object often reads more clearly than a long list of separate parameters
- Validating a factory's arguments early catches bad configuration before it becomes a harder to trace bug later
- Event handler generation is a realistic everyday use case for the factory pattern

