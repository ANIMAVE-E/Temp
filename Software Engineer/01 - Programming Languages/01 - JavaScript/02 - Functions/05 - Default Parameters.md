# Default Parameters

*JavaScript › Functions*

Source: https://algorithmxlr8.io/languages/javascript/module-2-functions/js-default-parameters

Not every caller of a function has something meaningful to pass for every parameter and a function shouldn't just fall apart when that happens.

Default parameters exist exactly for that situation letting a function fill in a sensible fallback value on its own instead of working with undefined.

![The problem default parameters solve](../images/js-default-parameters/1789280719720-944243551.png)

*An undefined value slipping through a function is a common source of bugs that a default value prevents*

---

## 1. What A Default Parameter Actually Is

A default parameter is a value written directly into a function's definition that gets used automatically whenever the caller doesn't supply one.

> 💡 **What Is A Default Parameter?**
> 
> A default parameter is a fallback value assigned right in the parameter list using an equals sign such as name equals Guest inside the parentheses. It only kicks in when the corresponding argument is missing or explicitly undefined.

---

## 2. Basic Syntax

A default value is written directly after the parameter name using an equals sign.

![How the default kicks in only when needed](../images/js-default-parameters/1789280720603-972682967.png)

*Passing a real value always wins over the default*

```javascript
function greet(name = "Guest") {
    console.log("Hello " + name + "!");
}

greet("Asha"); // Hello Asha!
greet();       // Hello Guest!
```

---

## 3. Life Before Default Parameters

Older code achieved the same result manually by checking whether the parameter was undefined and assigning a fallback inside the function body. Default parameters do the same job with far less code.

```javascript
// the old manual way
function greetOld(name) {
    name = name === undefined ? "Guest" : name;
    console.log("Hello " + name + "!");
}

// the modern way
function greetNew(name = "Guest") {
    console.log("Hello " + name + "!");
}
```

---

## 4. Multiple Parameters Can Each Have Defaults

Every parameter in a function can carry its own independent default value.

```javascript
function createUser(name = "Guest", role = "member", active = true) {
    console.log(name, role, active);
}

createUser();                  // Guest member true
createUser("Raj");             // Raj member true
createUser("Raj", "admin");    // Raj admin true
```

---

## 5. Only undefined Triggers The Default

A default value only activates when the argument is missing entirely or explicitly passed as undefined. Passing null or 0 or an empty string counts as a real value and skips the default completely.

![What actually counts as missing](../images/js-default-parameters/1789280721569-975620025.png)

*Only undefined triggers a default and every other falsy value is treated as intentional*

```javascript
function setVolume(level = 50) {
    console.log(level);
}

setVolume();          // 50, uses the default
setVolume(undefined); // 50, uses the default
setVolume(0);         // 0, a real value even though it's falsy
setVolume(null);      // null, also a real value
```

> **This trips up a lot of people coming from other languages**
> 
> A default parameter checks specifically for undefined and not for falsy values in general so 0 and an empty string and false all count as intentionally passed arguments rather than missing ones.

---

## 6. A Default Can Reference An Earlier Parameter

A default value is allowed to use an earlier parameter in the same list since those have already been assigned by the time later defaults are evaluated.

![Defaults can only look backward not forward](../images/js-default-parameters/1789280722218-238419919.png)

*A parameter's default can't reach a parameter listed after it because that one doesn't have a value yet*

```javascript
function createRectangle(width, height = width) {
    console.log(width + " x " + height);
}

createRectangle(5);     // 5 x 5
createRectangle(5, 10); // 5 x 10
```

---

## 7. A Default Value Can Be An Expression

A default doesn't have to be a plain literal. It can be a function call or a small calculation that only runs when actually needed.

```javascript
function logMessage(message, timestamp = Date.now()) {
    console.log(message, timestamp);
}

logMessage("Server started"); // timestamp filled in fresh on this call
```

> 💡 **An Analogy For Default Parameters**
> 
> A default parameter is like a coffee order that automatically comes with regular milk unless you specifically ask for oat milk instead. The barista doesn't refuse to make the drink just because you didn't mention milk at all and instead they just fall back to the standard choice.

---

## 8. A Side Effect On Function.length

Every function has a length property reporting how many parameters it declares but that count stops at the first parameter with a default value. Parameters after that point aren't counted either even without their own defaults.

```javascript
function noDefaults(a, b, c) {}
console.log(noDefaults.length); // 3

function withDefault(a, b = 1, c) {}
console.log(withDefault.length); // 1, counting stops right before b
```

> **This rarely matters day to day**
> 
> Function.length shows up mostly in older utility libraries that inspect a callback's arity to decide how to call it and it's worth knowing about even though most everyday code never touches it directly.

---

## 9. Common Mistakes

- Expecting a default to kick in for 0 or an empty string when only undefined actually triggers it
- Placing a parameter with a default before required parameters and confusing the call order
- Assuming a default expression runs once when the file loads rather than fresh on every call that needs it
- Forgetting that a later parameter's default can't reference an earlier parameter that hasn't been declared yet

---

## 10. Key Takeaways

- A default parameter fills in a fallback value whenever the corresponding argument is missing or undefined
- Only undefined triggers a default while every other value including 0 and null counts as intentional
- A default can reference an earlier parameter in the same list but never a later one
- A default value can be an expression or a function call that runs fresh on each call that needs it

