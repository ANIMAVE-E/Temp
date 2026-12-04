# Input Validation

*JavaScript › Security*

Source: https://algorithmxlr8.io/languages/javascript/module-26-security/js-input-validation

XSS and prototype pollution both traced back to the exact same root cause of untrusted input reaching code that never checked it carefully first.

Input validation is that missing check since confirming data actually matches what a program genuinely expects before processing it closes off an enormous share of real security vulnerabilities.

![Input validation checks whether data matches what's expected before processing continues](../images/js-input-validation/1789586736245-536705154.png)

*Rejecting anything that doesn't match closes off a huge share of real vulnerabilities*

---

## 1. What Input Validation Actually Checks

Validation confirms an input's type length format and range all match what a specific piece of code genuinely expects to receive before that code ever actually runs on it.

```javascript
function isValidAge(input) {
    let age = Number(input);
    return Number.isInteger(age) && age >= 0 && age <= 120;
}
console.log(isValidAge("25") === true);
console.log(isValidAge("-5") === false);
console.log(isValidAge("abc") === false);
```

---

## 2. Allowlisting Versus Denylisting

An allowlist accepts only input matching a known safe pattern while a denylist instead blocks only input matching a known bad pattern and an allowlist is almost always the safer of the two.

![An allowlist accepts only known safe patterns while a denylist blocks known bad ones](../images/js-input-validation/1789586737750-500816924.png)

*An allowlist is almost always the safer strategy since it defaults to rejecting the unknown*

```javascript
function allowlistUsername(input) {
    return /^[a-zA-Z0-9_]{3,20}$/.test(input);
}
console.log(allowlistUsername("maya_92") === true);
console.log(allowlistUsername("<script>") === false);
```

---

## 3. Validating An Email Format

A reasonably strict pattern confirming an email's basic shape catches an obviously malformed value early rather than letting it flow deeper into an application untouched.

```javascript
function isValidEmail(input) {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(input);
}
console.log(isValidEmail("maya@example.com") === true);
console.log(isValidEmail("not an email") === false);
```

> 💡 **What Is Input Validation?**
> 
> Input validation confirms data matches what a program genuinely expects in type length format and range before processing continues. An allowlist accepting only known safe patterns is almost always safer than a denylist.

---

## 4. Client Side Validation Alone Is Never Enough

Client side validation only improves user experience by catching obvious mistakes early since a determined attacker can trivially bypass it and send whatever raw data they actually want directly to a server.

![Client side validation only improves user experience while server side actually enforces security](../images/js-input-validation/1789586738906-148481033.png)

*A server must always validate again since client side checks are trivially bypassed*

```javascript
function serverSideCheck(input) {
    return typeof input === "string" && input.length <= 100;
}
console.log(serverSideCheck("a".repeat(200)) === false);
```

---

## 5. Validating Numeric Ranges And Types

Confirming a value is genuinely the expected type and falls within an acceptable range prevents downstream code from ever receiving something wildly outside what it was actually designed to handle.

```javascript
function isValidQuantity(input) {
    return typeof input === "number" && Number.isInteger(input) && input > 0 && input <= 1000;
}
console.log(isValidQuantity(5) === true);
console.log(isValidQuantity(-1) === false);
console.log(isValidQuantity(1.5) === false);
```

---

## 6. Input Validation As A Security Foundation

Careful input validation prevents an XSS payload from ever entering a system and blocks a prototype pollution key before it ever reaches a merge function which is exactly why it underpins so much of security work overall.

![Input validation is a foundation underpinning many other specific security defenses](../images/js-input-validation/1789586740599-945964972.png)

*It prevents dangerous payloads from ever entering a system in the first place*

| Vulnerability | How Validation Helps |
|---|---|
| XSS | rejects input containing dangerous markup |
| Prototype pollution | rejects dangerous keys like __proto__ |

> **Validate At Every Trust Boundary**
> 
> Any point where data crosses from an untrusted source into trusted code deserves its own validation check rather than relying on a single check performed somewhere far upstream.

---

## 7. Validating An Entire Object's Shape

Checking every expected field on an incoming object together confirms the whole payload matches its required shape rather than validating just one field in isolation while ignoring the rest.

```javascript
function isValidUser(input) {
    return typeof input === "object" && input !== null &&
        typeof input.name === "string" &&
        typeof input.age === "number" &&
        input.age >= 0;
}
console.log(isValidUser({ name: "Maya", age: 30 }) === true);
console.log(isValidUser({ name: "Maya" }) === false);
```

---

## 8. An Analogy For Input Validation

Input validation behaves like a security checkpoint confirming every item entering a building actually matches what's allowed rather than assuming everything arriving is automatically safe.

> 💡 **An Analogy For Input Validation**
> 
> Input validation is like a security checkpoint confirming every item entering a building actually matches what's allowed. Nothing gets waved through automatically simply because it arrived at the door.

---

## 9. Common Mistakes

- Trusting client side validation as the only check an application performs
- Using a denylist that misses a pattern the original author never anticipated
- Validating a value's format while forgetting to check its actual length or range
- Skipping validation at an internal boundary just because data already passed one earlier check

---

## 10. Key Takeaways

- Input validation confirms data matches what a program genuinely expects
- An allowlist accepting known safe patterns is almost always safer than a denylist
- Client side validation only improves experience and never replaces a server side check
- Type length format and range all deserve their own explicit validation
- Input validation underpins many other specific security defenses across a system

