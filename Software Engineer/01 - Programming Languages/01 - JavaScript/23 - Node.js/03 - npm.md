# npm

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-npm

Every JavaScript file written so far in this course stood entirely on its own without depending on any outside code someone else had already published.

Real projects rarely work that way since npm gives every Node project access to an enormous registry of packages other developers have already built and shared.

![npm is a registry a command line tool and a dependency manager combined](../images/js-npm/1789459431586-373205687.png)

*It ships bundled together with every standard Node.js installation*

---

## 1. What npm Actually Is

npm is the default package manager bundled with Node.js combining a public registry of published packages with a command line tool for installing and managing them.

```javascript
// npm --version
let { execSync } = require("child_process");
console.log(execSync("node -v").toString().trim());
```

---

## 2. Installing A Package

Running npm install followed by a package name downloads that package into a local node_modules folder and records it as a dependency inside package.json.

![Installing a package downloads it locally and records it in package.json](../images/js-npm/1789459432503-529703096.png)

*Both steps happen together from a single install command*

```javascript
// npm install lodash
let fakePackageJson = { name: "demo-app", dependencies: {} };
fakePackageJson.dependencies["lodash"] = "^4.17.21";
console.log(fakePackageJson.dependencies);
```

---

## 3. Semantic Versioning

npm packages follow a three part major minor and patch version scheme where each part signals a different size of change between one release and the next.

![A version number splits into major minor and patch parts](../images/js-npm/1789459433336-492423254.png)

*Each part signals a different scale of change between releases*

```javascript
let version = "4.17.21";
let [major, minor, patch] = version.split(".").map(Number);
console.log(major);
console.log(minor);
console.log(patch);
```

> 💡 **What Is npm?**
> 
> npm is the default package manager bundled with Node.js combining a public registry of published packages with a command line tool for installing and managing them. Semantic versioning then tracks how much each published release actually changed.

---

## 4. dependencies Versus devDependencies

Regular dependencies are needed whenever the application actually runs while devDependencies are only needed while developing such as a testing framework or a build tool.

![dependencies are needed at runtime while devDependencies are only needed while developing](../images/js-npm/1789459433903-437615935.png)

*npm still installs both by default in a normal development environment*

```javascript
let pkg = {
    dependencies: { express: "^4.18.0" },
    devDependencies: { jest: "^29.0.0" }
};
console.log(Object.keys(pkg.dependencies));
console.log(Object.keys(pkg.devDependencies));
```

---

## 5. Version Range Symbols

A caret allows updates that don't change the leftmost non zero number while a tilde only allows patch level updates keeping installs from drifting too far from what was originally tested.

```javascript
function allowsMinorUpdates(rangeSymbol) {
    return rangeSymbol === "^";
}
console.log(allowsMinorUpdates("^"));
console.log(allowsMinorUpdates("~"));
```

---

## 6. Running Scripts With npm run

A scripts field inside package.json maps short names to full shell commands so a teammate never needs to memorize the exact underlying command behind a task like starting or testing the app.

```javascript
// npm run start
let scripts = { start: "node index.js", test: "jest" };
console.log(scripts.start);
console.log(scripts.test);
```

> **npx Runs A Package Without A Permanent Install**
> 
> npx temporarily downloads and runs a package's command just once which is handy for a tool that's only needed occasionally rather than kept installed forever.

---

## 7. An Analogy For npm

npm behaves like a massive shared warehouse where any project can borrow exactly the tools it needs instead of every developer building each tool completely from scratch.

> 💡 **An Analogy For npm**
> 
> npm is like a massive shared warehouse holding tools other developers already built. A project simply borrows exactly the tools it needs instead of building every single one from scratch on its own.

---

## 8. Global Versus Local Installs

A local install places a package inside the current project's own node_modules folder while a global install makes a package's command available from any terminal location on the machine.

```javascript
// npm install -g some-cli-tool
function installLocation(isGlobal) {
    return isGlobal ? "available everywhere" : "available only in this project";
}
console.log(installLocation(true));
console.log(installLocation(false));
```

---

## 9. Common Mistakes

- Committing the node_modules folder to source control instead of just package.json
- Confusing a caret range with a tilde range and their different update behavior
- Installing a build tool as a regular dependency instead of a devDependency
- Forgetting npm run is required before a custom script name actually executes

---

## 10. Key Takeaways

- npm bundles a public package registry with a command line management tool
- Installing a package downloads it locally and records it inside package.json
- Semantic versioning splits a version into major minor and patch numbers
- dependencies are needed at runtime while devDependencies are only needed while developing
- A scripts field in package.json maps short names to full shell commands

