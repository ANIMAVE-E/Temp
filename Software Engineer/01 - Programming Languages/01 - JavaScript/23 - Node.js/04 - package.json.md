# package.json

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-packagejson

npm covered installing packages and running scripts without looking closely at the file actually driving both of those behaviors.

package.json is that exact file since every Node project keeps one at its root describing the project's identity its dependencies and the commands available for it.

![package.json describes a project's identity dependencies and scripts](../images/js-packagejson/1789459496104-137200569.png)

*Every Node project keeps this single file at its root*

---

## 1. The Core Identifying Fields

A handful of fields like name version and description identify a package uniquely which matters especially once a project gets published to the public npm registry.

![A handful of core fields identify a package uniquely](../images/js-packagejson/1789459497287-790324936.png)

*These matter most once a project gets published to the registry*

```javascript
let pkg = {
    name: "demo-app",
    version: "1.0.0",
    description: "a sample project"
};
console.log(pkg.name);
console.log(pkg.version);
```

---

## 2. Parsing package.json With JSON

Since package.json is simply valid JSON text JSON.parse reads it into a plain JavaScript object exactly the same way any other JSON data would be parsed.

```javascript
let raw = '{"name": "demo-app", "version": "2.1.0"}';
let pkg = JSON.parse(raw);
console.log(pkg.name);
console.log(pkg.version);
```

---

## 3. The main Field As An Entry Point

The main field tells Node exactly which file to load whenever something requires the package by its plain name rather than a specific file path inside it.

![The main field points require toward the package's actual entry file](../images/js-packagejson/1789459497837-850077413.png)

*Without it Node falls back to looking for an index.js file by default*

```javascript
let pkg = { name: "demo-app", main: "src/index.js" };
console.log(pkg.main);
```

> 💡 **What Is package.json?**
> 
> package.json is a JSON file at the root of every Node project describing its identity dependencies and available scripts. The main field inside it also tells Node exactly which file loads when the package is required by name.

---

## 4. The scripts Field In Depth

Every key inside scripts becomes a command runnable through npm run followed by that key with a few conventional names like start and test even skipping the run keyword entirely.

```javascript
let pkg = {
    scripts: {
        start: "node index.js",
        test: "jest",
        build: "webpack --mode production"
    }
};
console.log(Object.keys(pkg.scripts));
```

---

## 5. The engines Field

An engines field records which Node version a project expects to run on which helps catch a mismatched environment early before something breaks in a more confusing way later.

```javascript
let pkg = { engines: { node: ">=18.0.0" } };
console.log(pkg.engines.node);
```

---

## 6. package-lock.json Pins Exact Versions

While package.json lists loose version ranges package-lock.json records the exact version actually installed so two separate installs stay identical instead of silently drifting apart.

![package.json allows a version range while package-lock.json pins an exact version](../images/js-packagejson/1789459498403-242078207.png)

*This keeps installs identical across different machines and different times*

```javascript
let lockEntry = { name: "lodash", version: "4.17.21", resolved: "registry-url" };
console.log(lockEntry.version);
```

> **Commit The Lock File**
> 
> package-lock.json should be committed to source control right alongside package.json since it's exactly what keeps every teammate's install reproducible.

---

## 7. An Analogy For package.json

package.json behaves like an identification card and instruction manual for a project bundled together listing exactly who it is what it needs and how to run it.

> 💡 **An Analogy For package.json**
> 
> package.json is like an identification card and an instruction manual bundled into one document. It lists exactly who the project is what it needs to run and which commands are available for operating it.

---

## 8. The private Field

Setting private to true guards a package from ever accidentally being published to the public registry which matters most for internal projects never meant to be shared.

```javascript
let pkg = { name: "internal-app", private: true };
console.log(pkg.private);
```

---

## 9. Common Mistakes

- Editing node_modules directly instead of package.json and reinstalling
- Forgetting to commit package-lock.json alongside package.json
- Writing invalid JSON syntax like a trailing comma that breaks the entire file
- Assuming the main field always points to index.js even when it's set differently

---

## 10. Key Takeaways

- package.json describes a project's identity dependencies and scripts
- Being plain JSON it parses with the exact same JSON.parse used anywhere else
- The main field tells Node which file loads when the package is required by name
- The scripts field maps short command names to full shell commands
- package-lock.json pins exact versions keeping installs reproducible across machines

