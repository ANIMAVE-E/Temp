# Minification and Dead Code Elimination

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/minification-and-dead-code-elimination

The last lesson split one app into a modern build and a legacy build. Whichever build you ship still carries comments and long names. It also carries debug code that never runs for real users. Minification rewrites the code into fewer bytes and dead code elimination deletes the parts that can never run.

![Minification drops comments and shortens local names while dead code removal swaps build flags for values and deletes branches that never run](../images/minification-and-dead-code-elimination/overview.png)

*Two jobs that run in the same tool at build time.*

This lesson covers what a minifier changes and how build flags remove whole branches. It explains side effects and pure annotations and the common tools. A team from Jalna shows what a missing flag costs and a small script runs every step.

---

## 1. Understanding Minification Terms

These words show up in every bundler config and build log.

- **Minification:** Rewriting code into fewer bytes with the same behaviour.
- **Mangling:** Renaming local variables and parameters to short names like `a` and `b`.
- **Compress pass:** A rewrite such as constant folding or inlining a value used once.
- **Dead code:** Code that can never run or whose result nobody reads.
- **Define:** A build option that swaps an expression like `process.env.NODE_ENV` for a fixed string.
- **Side effect:** Anything code does beyond returning a value such as writing to the window or the console.

> 💡 **Think of It Like This**
> 
> Old Indian telegrams were charged by the word. A family wrote ARRIVING MONDAY TRAIN NINE and lost nothing that mattered.
> 
> Nobody sent news about a wedding that had already been called off. That part was cut before it reached the post office.
> 
> **Minification is the short telegram wording. Dead code elimination is leaving out news that no longer applies.**

---

## 2. What a Minifier Does

A minifier parses your code into a tree and prints it back in a smaller form.

![Source is parsed into a tree then folded and inlined then local names are mangled and the code is printed with no whitespace](../images/minification-and-dead-code-elimination/pipeline.png)

*A minifier works on the syntax tree and not on raw text.*

| Step | Example |
|---|---|
| Whitespace and comments | Line breaks and notes disappear |
| Constant folding | 60 * 60 becomes 3600 |
| Inlining | A value used once is written in place |
| Unreachable code | Lines after a return are removed |
| Mangling | runningTotal becomes c |

Mangling only touches local names. Exported names and object properties stay as they are. Property mangling exists but it breaks code that reads keys from JSON or from another bundle. Use it only for names with a strict prefix rule.

---

## 3. Build Flags and Dead Branches

Most dead code in a real bundle comes from flags that are fixed at build time.

```js
if (process.env.NODE_ENV !== "production") {
  validateProps(props);
  console.warn("Slow render", name);
}
```

![Define swaps in production and folding turns the check into false so the minifier deletes the branch](../images/minification-and-dead-code-elimination/define.png)

*Define and folding work together to delete debug code.*

Vite and webpack set this define for you in production mode. React and many libraries wrap their warnings in this check. When the flag is missing those warnings ship to every user.

> **Golden Rule**
> 
> Golden Rule: A flag only removes code if the bundler replaces it with a literal. A value read at runtime keeps both branches in the bundle.

---

## 4. Side Effects and Pure Annotations

A minifier only removes code when it can prove that nothing else depends on it.

![An unused module is skipped when sideEffects is false and an unused call is dropped when marked pure and otherwise kept](../images/minification-and-dead-code-elimination/sideeffects.png)

*Tools need a promise of no side effects before deleting code.*

Setting `"sideEffects": false` in `package.json` tells the bundler that importing a file does nothing on its own. A CSS import does have a side effect so list those files in an array instead. The `/*#__PURE__*/` comment before a call tells the minifier that the call is safe to drop when its result is unused. Babel and TypeScript add it to compiled class code for this reason.

---

## 5. Tools for JavaScript CSS and HTML

Every major bundler ships with a minifier and most teams never pick one by hand.

| Tool | Where you meet it |
|---|---|
| Terser | Default in webpack and the most mature output |
| esbuild | Default in Vite and much faster than Terser |
| SWC minify | Used by Next.js and written in Rust |
| Oxc minifier | A newer Rust option used by Rolldown |
| Lightning CSS | Minifies CSS and lowers syntax for targets |
| HTML minifier terser | Trims HTML and inline scripts |

---

## 6. Minification Versus Compression

These two are often confused but they stack.

Minification changes the code itself at build time. Compression with Gzip or Brotli shrinks the bytes on the wire and the browser expands them again. A minified file still compresses well. A later lesson covers compression in detail.

---

## 7. Names in Error Reports

Short names save bytes and also hide what broke.

A production error like `e is not a function` tells you nothing. Some code reads `fn.name` or a class name at runtime for logging or dependency lookup. Terser has `keep_fnames` and `keep_classnames` and esbuild has `keepNames` for these cases. To read stack traces you still need source maps. A later lesson covers those.

---

## 8. A Real Story: The Seed Catalogue That Shipped Its Warnings

Jalna in Maharashtra is a large hub for seed companies. A local startup runs a web app where farm dealers order cotton and soybean seed packets before the monsoon sowing season.

Founder Snehal Kharat heard that the order page took ages on dealers' phones. Developer Pranav Dhage opened the network tab and saw a 1.9 MB main bundle.

> 💡 **Step by Step**
> 
> - Pranav found a custom esbuild script that never set minify or define.
> - The chart library shipped its development build with every warning inside.
> - He turned on minify and defined NODE_ENV as production.
> - The main bundle dropped to about 640 KB with no code changes.
> - Lead Manasi Ghuge saw mangled names in error reports and added source map upload.

![The bundle fell from about 1.9 MB with a development chart build to about 640 KB with the production build and source maps](../images/minification-and-dead-code-elimination/story.png)

*Two lines of config cut two thirds of the bundle.*

---

## 9. A Tiny Minifier in JavaScript

This demo runs each step on a short function and prints the bytes after every pass. It needs Node.js 18 or newer and no packages.

```js
const slash = "/";
const star = "*";
const lineMark = slash + slash;
const blockOpen = slash + star;
const blockClose = star + slash;

const source = [
  `${blockOpen} Cart total helper for the checkout page ${blockClose}`,
  "function cartTotal(items, couponCode) {",
  `  ${lineMark} add up every line in the cart`,
  "  let runningTotal = 0;",
  "  for (const item of items) {",
  "    runningTotal += item.price * item.qty;",
  "  }",
  "  if (process.env.NODE_ENV !== \"production\") {",
  "    console.log(\"debug total\", runningTotal);",
  "  }",
  "  const discount = couponCode === \"DIWALI10\" ? runningTotal / 10 : 0;",
  "  return runningTotal - discount;",
  "}",
  "export { cartTotal };",
].join("\n");

function stripComments(code) {
  let out = "";
  let i = 0;
  let quote = null;
  while (i < code.length) {
    const ch = code[i];
    const two = code.slice(i, i + 2);
    if (quote) {
      out += ch;
      if (ch === quote) quote = null;
      i++;
    } else if (ch === "\"") {
      quote = ch;
      out += ch;
      i++;
    } else if (two === blockOpen) {
      i = code.indexOf(blockClose, i + 2) + 2;
    } else if (two === lineMark) {
      while (i < code.length && code[i] !== "\n") i++;
    } else {
      out += ch;
      i++;
    }
  }
  return out.split("\n").filter((line) => line.trim() !== "").join("\n");
}

function applyDefine(code, defines) {
  let out = code;
  for (const [key, value] of Object.entries(defines)) out = out.split(key).join(value);
  return out;
}

function foldConstants(code) {
  return code.replace(/"(\w+)" (!==|===) "(\w+)"/g, (m, a, op, b) => String(op === "===" ? a === b : a !== b));
}

function dropDeadBranches(code) {
  const marker = "if (false) {";
  let out = code;
  let start = out.indexOf(marker);
  while (start !== -1) {
    let depth = 0;
    let end = start + marker.length - 1;
    for (; end < out.length; end++) {
      if (out[end] === "{") depth++;
      if (out[end] === "}") depth--;
      if (depth === 0) break;
    }
    const lineStart = out.lastIndexOf("\n", start) + 1;
    out = out.slice(0, lineStart) + out.slice(end + 2);
    start = out.indexOf(marker);
  }
  return out;
}

function mangleLocals(code, locals) {
  let out = code;
  const short = "abcdefghijklmnopqrstuvwxyz";
  locals.forEach((name, i) => {
    out = out.replace(new RegExp(`(?<![.\\w"])${name}\\b`, "g"), short[i]);
  });
  return out;
}

function collapseWhitespace(code) {
  return code
    .split("\n")
    .map((line) => line.trim())
    .join("")
    .replace(/\s*([{}()[\];,=+*?:<>!\/-])\s{0,}/g, "$1")
    .replace(/;}/g, "}");
}

const bytes = (s) => Buffer.byteLength(s, "utf8");

const steps = [
  ["Strip comments", (c) => stripComments(c)],
  ["Replace define", (c) => applyDefine(c, { "process.env.NODE_ENV": "\"production\"" })],
  ["Fold constants", (c) => foldConstants(c)],
  ["Drop if false block", (c) => dropDeadBranches(c)],
  ["Mangle local names", (c) => mangleLocals(c, ["items", "couponCode", "runningTotal", "item", "discount"])],
  ["Collapse whitespace", (c) => collapseWhitespace(c)],
];

console.log("Source:");
console.log(source);
console.log("");

const start = bytes(source);
let code = source;
console.log(`${"Step".padEnd(22)}${"Bytes".padStart(6)}${"Saved".padStart(7)}`);
console.log(`${"Original".padEnd(22)}${String(start).padStart(6)}${"0".padStart(7)}`);
for (const [label, run] of steps) {
  const before = bytes(code);
  code = run(code);
  console.log(`${label.padEnd(22)}${String(bytes(code)).padStart(6)}${String(before - bytes(code)).padStart(7)}`);
  if (label === "Drop if false block") {
    console.log("");
    console.log("After dead code removal:");
    console.log(code);
    console.log("");
  }
}

console.log("");
console.log("Minified:");
console.log(code);
console.log("");
console.log(`Total: ${start} bytes to ${bytes(code)} bytes (${((1 - bytes(code) / start) * 100).toFixed(1)}% smaller)`);
```

Save it as minify.mjs and run `node minify.mjs` in a terminal.

```plaintext
Source:
/* Cart total helper for the checkout page */
function cartTotal(items, couponCode) {
  // add up every line in the cart
  let runningTotal = 0;
  for (const item of items) {
    runningTotal += item.price * item.qty;
  }
  if (process.env.NODE_ENV !== "production") {
    console.log("debug total", runningTotal);
  }
  const discount = couponCode === "DIWALI10" ? runningTotal / 10 : 0;
  return runningTotal - discount;
}
export { cartTotal };

Step                   Bytes  Saved
Original                 446      0
Strip comments           365     81
Replace define           357      8
Fold constants           333     24
Drop if false block      268     65

After dead code removal:
function cartTotal(items, couponCode) {
  let runningTotal = 0;
  for (const item of items) {
    runningTotal += item.price * item.qty;
  }
  const discount = couponCode === "DIWALI10" ? runningTotal / 10 : 0;
  return runningTotal - discount;
}
export { cartTotal };

Mangle local names       175     93
Collapse whitespace      126     49

Minified:
function cartTotal(a,b){let c=0;for(const d of a){c+=d.price*d.qty}const e=b==="DIWALI10"?c/10:0;return c-e}export{cartTotal};

Total: 446 bytes to 126 bytes (71.7% smaller)
```

The debug branch was 65 bytes and vanished only after define and folding turned its test into a literal. Mangling saved the most here. The exported `cartTotal` and the properties `price` and `qty` kept their names. The output is 72 percent smaller and does the same work.

---

## 10. Common Mistakes

These show up often in real projects.

- **Custom build scripts with no define.** Development builds of libraries reach users.
- **Reading flags at runtime.** Both branches stay in the bundle.
- **Marking a package side effect free when it is not.** Global CSS or polyfills disappear.
- **Turning on property mangling everywhere.** JSON keys and APIs stop matching.
- **Shipping minified code with no source maps.** Error reports become guesswork.

---

## 11. Interview Questions

Expect these when an interviewer asks how you would shrink a bundle.

| Question | Short Answer |
|---|---|
| What does a minifier change? | Whitespace and comments and local names plus compress passes like folding. |
| Why not mangle properties? | Keys from JSON or other bundles would stop matching. |
| How does NODE_ENV remove code? | Define swaps in a literal and folding makes the branch unreachable. |
| What does sideEffects false do? | Lets the bundler skip unused modules from that package. |
| What is a PURE annotation? | A hint that an unused call can be dropped safely. |
| Minification or compression? | Both since they stack and do different jobs. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Minifiers strip whitespace and comments and mangle local names.
- Compress passes fold constants and inline values and remove unreachable lines.
- Define replaces build flags so debug branches vanish.
- The sideEffects field and PURE hints let tools delete unused code.
- Terser and esbuild and SWC and Oxc handle JavaScript and Lightning CSS handles CSS.
- Keep names where code reads them and ship source maps for debugging.

The next lesson **Vite and Native ESM Dev Servers** shows how a dev server skips bundling while you work.
