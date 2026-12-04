# Environment Variables

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-environment-variables

Every value used so far in this course lived directly inside a script's own source code rather than coming from anywhere outside it.

An environment variable breaks that pattern entirely by letting configuration live outside a script's code so the exact same code can behave differently in different environments.

![Environment variables are set outside a script and exposed through process.env](../images/js-environment-variables/1789584272329-519672292.png)

*This lets the same code adapt to whichever environment it happens to run in*

---

## 1. Reading An Environment Variable

process.env exposes every environment variable currently set for a running script as a plain object where each key holds a string value.

![process.env is a plain object holding every environment variable as strings](../images/js-environment-variables/1789584276636-920196041.png)

*Every single value inside it is always a string regardless of what it represents*

```javascript
console.log(typeof process.env);
console.log(typeof process.env.PATH);
```

---

## 2. Setting A Variable Before Running A Script

An environment variable is typically set right before the node command itself which makes that value available inside process.env the moment the script starts.

```javascript
// MY_VALUE=hello node script.js
process.env.MY_VALUE = "hello";
console.log(process.env.MY_VALUE);
```

---

## 3. Providing A Fallback Default

The logical or operator provides a fallback value whenever an expected environment variable hasn't actually been set which keeps a script from crashing on a missing configuration value.

```javascript
let port = process.env.PORT || "3000";
console.log(port);
```

> 💡 **What Is An Environment Variable?**
> 
> An environment variable is a configuration value set outside a script's own source code and exposed inside Node through process.env. Every value read from process.env always arrives as a plain string.

---

## 4. Every Value Is Always A String

A numeric looking environment variable still arrives as a plain string which means a script needs to explicitly convert it before doing anything like real arithmetic on that value.

```javascript
process.env.MAX_USERS = "50";
console.log(typeof process.env.MAX_USERS);
let max = Number(process.env.MAX_USERS);
console.log(typeof max);
console.log(max + 10);
```

---

## 5. Configuring Different Environments

A single NODE_ENV variable commonly signals whether a script is currently running in development testing or production letting the exact same code branch its behavior accordingly.

![The same code branches its behavior based on an environment variable](../images/js-environment-variables/1789584278268-200464888.png)

*This lets one codebase adapt cleanly to development and production alike*

```javascript
process.env.NODE_ENV = "production";
if (process.env.NODE_ENV === "production") {
    console.log("running in production mode");
} else {
    console.log("running in development mode");
}
```

---

## 6. Why Secrets Belong In Environment Variables

A password or an API key hardcoded directly into source code gets committed and shared right alongside that code while an environment variable keeps that same secret entirely outside the codebase itself.

```javascript
let apiKey = process.env.API_KEY || "no key set";
console.log(typeof apiKey);
```

> **A .env File Holds Local Variables**
> 
> A local .env file commonly stores environment variables for development and a small library reads that file and loads its values into process.env before the rest of a script runs.

---

## 7. An Analogy For Environment Variables

An environment variable behaves like a sticky note attached to a room rather than written directly into a book so the exact same book can be read differently depending on which room holds it.

> 💡 **An Analogy For Environment Variables**
> 
> An environment variable is like a sticky note attached to a room rather than written permanently into a book. The exact same book gets read differently depending entirely on which room's sticky note happens to be nearby.

---

## 8. Listing Every Set Variable

Object.keys applied to process.env returns the name of every environment variable currently set which is a quick way to inspect exactly what an environment actually provides.

![Object.keys on process.env lists every currently set variable name](../images/js-environment-variables/1789584279620-80690360.png)

*This gives a quick way to inspect exactly what an environment provides*

```javascript
process.env.DEMO_ONE = "a";
process.env.DEMO_TWO = "b";
let names = Object.keys(process.env);
console.log(names.includes("DEMO_ONE"));
console.log(names.includes("DEMO_TWO"));
```

---

## 9. Common Mistakes

- Assuming a numeric looking environment variable is already a real number
- Hardcoding a secret directly into source code instead of an environment variable
- Forgetting to provide a fallback default for a variable that might not be set
- Committing a local .env file containing real secrets into source control

---

## 10. Key Takeaways

- process.env exposes every environment variable as a plain object of strings
- Environment variables let the same code adapt to different environments
- Every value read from process.env always arrives as a string
- A logical or provides a fallback default for a variable that might be missing
- Secrets belong in environment variables rather than hardcoded source code

