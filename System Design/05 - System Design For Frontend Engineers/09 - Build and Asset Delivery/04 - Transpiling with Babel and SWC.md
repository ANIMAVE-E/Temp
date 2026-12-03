# Transpiling with Babel and SWC

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/transpiling-with-babel-and-swc

You write modern JavaScript with JSX and TypeScript. Browsers understand none of the types and none of the JSX. Some older ones also choke on new syntax like optional chaining. A transpiler sits between your editor and the bundle and turns your code into code the browser can run.

![A transpiler parses source into tokens and an AST and then plugins rewrite matching nodes and then it prints new code with a source map](../images/transpiling-with-babel-and-swc/overview.png)

*Parse into a tree and transform it and print it back out.*

This lesson explains the parse and transform and generate loop. It covers syntax lowering and type stripping and Babel presets. It shows why SWC and esbuild are so much faster and why a type checker is still needed. A team from Unjha shows the trade offs and a tiny transformer proves the idea.

---

## 1. Understanding Transpiler Terms

These words come up in every build config.

- **Transpiler:** A tool that turns source code into other source code at a similar level.
- **AST:** The abstract syntax tree. A tree where every node is one piece of syntax like a call or an import.
- **Syntax lowering:** Rewriting new syntax into older syntax that does the same thing.
- **Preset:** A named bundle of Babel plugins that you switch on together.
- **Helper:** A small function the transpiler injects to support lowered code.
- **Source map:** A file that maps each output position back to your original line.

> 💡 **Think of It Like This**
> 
> A court clerk in a district office gets a petition written in modern office English. The old registry only accepts the formal format from decades ago.
> 
> The clerk reads each sentence and rewrites the parts the registry cannot accept. He leaves the rest alone and keeps a note of which line came from where.
> 
> **The transpiler is that clerk. The note he keeps is the source map.**

---

## 2. Parse and Transform and Generate

Every real transpiler runs the same three steps.

The parser reads text into tokens and then into an AST. Plugins walk the tree and replace nodes they care about. A plugin for optional chaining looks only for optional member nodes. The generator prints the final tree back to text and writes a source map so stack traces point at your real files.

Working on a tree is what makes this safe. A text search for `?.` would also hit strings and comments. A tree knows exactly what each piece is.

---

## 3. Lowering Versus Stripping

Transpilers do two quite different jobs.

![Syntax lowering rewrites optional chaining and class fields and async functions into older forms while stripping deletes types and turns JSX into function calls for every browser](../images/transpiling-with-babel-and-swc/kinds.png)

*Lowering depends on targets and stripping is always needed.*

Lowering depends on which browsers you support. Stripping types and compiling JSX is needed for every browser because no browser runs them. That is why a modern target can drop most lowering but never drops JSX.

---

## 4. Babel Presets and Plugins

Babel does nothing by itself and only runs the plugins you give it.

![A babel config lists presets where preset env lowers syntax for targets and preset react turns JSX into calls and preset typescript strips types and single plugins add one rewrite](../images/transpiling-with-babel-and-swc/presets.png)

*Presets group plugins so you do not list fifty of them.*

```json
{
  "presets": [
    ["@babel/preset-env", { "targets": "defaults", "bugfixes": true }],
    ["@babel/preset-react", { "runtime": "automatic" }],
    "@babel/preset-typescript"
  ]
}
```

Babel runs plugins before presets and runs presets from last to first. So TypeScript is stripped before JSX and syntax are handled. Its plugin ecosystem is the main reason teams still keep it for custom rewrites.

---

## 5. Why SWC and esbuild Are Faster

Babel is written in JavaScript and runs on one thread.

![Babel is written in JavaScript with a huge plugin set and SWC is written in Rust and used by Next.js and esbuild is written in Go and used by Vite 7 and library builds](../images/transpiling-with-babel-and-swc/tools.png)

*Native tools trade plugin reach for raw speed.*

SWC is written in Rust and esbuild in Go. Both compile to native machine code and spread files across every CPU core. They also do fewer passes over the tree. The result is often 20 to 70 times faster than Babel on the same project.

| Framework | Default transpiler |
|---|---|
| Next.js | SWC unless a Babel config file is present |
| Vite 7 and older | esbuild for TS and JSX in dev and build |
| Vite 8 | Oxc through the Rolldown bundler |
| Vite with the React SWC plugin | SWC for JSX and fast refresh |
| Create React App and old webpack | babel loader |

> **Golden Rule**
> 
> Golden Rule: These tools strip types and never check them. Run `tsc --noEmit` in CI or a broken type ships to production with a green build.

---

## 6. What to Transpile and What It Costs

Every lowered feature adds bytes.

Lowering an async function pulls in the regenerator runtime. Lowering classes and spread adds small helpers like `_classCallCheck` to each file unless you share them through `@babel/plugin-transform-runtime`. Old targets can add 20 to 30 percent to a bundle. The next lesson shows how to pick targets with care.

Most of `node_modules` ships already compiled. Keep it out of the transpile step and add back only the few packages that publish modern syntax. Running every dependency through Babel makes builds slow and can lower code twice.

```js
export default {
  module: {
    rules: [
      {
        test: /\.[jt]sx?$/,
        exclude: /node_modules\/(?!(nanoid|query-string)\/)/,
        use: "swc-loader"
      }
    ]
  }
};
```

---

## 7. A Real Story: The Spice Auction App

Unjha in North Gujarat hosts one of the largest cumin markets in Asia. A local startup built a web app where traders follow live auction lots and place bids from their phones.

Founder Kirit Modi asked why each deploy was this slow. Developer Rehan Memon found that Babel ran over all of `node_modules` with targets set for very old browsers.

> 💡 **Step by Step**
> 
> - Rehan switched the loader from Babel to SWC and kept the same targets at first.
> - He excluded `node_modules` except two packages that shipped modern syntax.
> - Lead Sushant Raval raised targets to match real trader phones from analytics.
> - Three type errors reached production because SWC never checks types.
> - Sushant added `tsc --noEmit` as a required CI step.

![Before the fix builds took about 95 seconds and the bundle was 310 KB and after the switch builds took 9 seconds and the bundle was 240 KB with no type errors once CI ran the checker](../images/transpiling-with-babel-and-swc/story.png)

*Faster builds and a smaller bundle with types still checked.*

---

## 8. A Tiny Transformer in JavaScript

This demo tokenizes three lines and rewrites optional chaining and the power operator. It needs Node.js 18 or newer and no packages.

```js
const source = [
  "const city = order?.address?.city;",
  "const area = side ** 2;",
  "const total = (price + tax) ** qty;",
];

function tokenize(line) {
  const re = /\s*(\?\.|\*\*|[A-Za-z_$][\w$]*|\d+|[()+;=.])/y;
  const tokens = [];
  let m;
  while (re.lastIndex < line.length && (m = re.exec(line))) tokens.push(m[1]);
  return tokens;
}

function readOperand(tokens, i) {
  if (tokens[i] === "(") {
    let depth = 0;
    let j = i;
    do {
      if (tokens[j] === "(") depth++;
      if (tokens[j] === ")") depth--;
      j++;
    } while (depth > 0);
    return { text: tokens.slice(i, j).join(" ").replace(/\( /g, "(").replace(/ \)/g, ")"), end: j };
  }
  return { text: tokens[i], end: i + 1 };
}

let tempCount = 0;

function lowerChain(tokens) {
  const out = [];
  let i = 0;
  while (i < tokens.length) {
    if (/^[A-Za-z_$]/.test(tokens[i]) && tokens[i + 1] === "?.") {
      let expr = tokens[i];
      i++;
      while (tokens[i] === "?." || tokens[i] === ".") {
        const op = tokens[i];
        const prop = tokens[i + 1];
        if (op === "?.") {
          const t = `_t${++tempCount}`;
          expr = `(${t} = ${expr}) === null || ${t} === void 0 ? void 0 : ${t}.${prop}`;
        } else {
          expr = `${expr}.${prop}`;
        }
        i += 2;
      }
      out.push(expr);
    } else {
      out.push(tokens[i]);
      i++;
    }
  }
  return out;
}

function lowerPower(tokens) {
  const out = [];
  let i = 0;
  while (i < tokens.length) {
    const left = readOperand(tokens, i);
    if (tokens[left.end] === "**") {
      const right = readOperand(tokens, left.end + 1);
      out.push(`Math.pow(${left.text}, ${right.text})`);
      i = right.end;
    } else {
      out.push(tokens[i]);
      i++;
    }
  }
  return out;
}

function generate(tokens) {
  return tokens.join(" ").replace(/ ;/g, ";");
}

const temps = [];
const output = source.map((line) => {
  const before = tempCount;
  const result = generate(lowerPower(lowerChain(tokenize(line))));
  for (let n = before + 1; n <= tempCount; n++) temps.push(`_t${n}`);
  return result;
});
if (temps.length) output.unshift(`var ${temps.join(", ")};`);

const inText = source.join("\n");
const outText = output.join("\n");

console.log("Tokens for line 1:");
console.log(tokenize(source[0]).join(" | "));
console.log("");
console.log("Input (ES2020):");
console.log(inText);
console.log("");
console.log("Output (older syntax):");
console.log(outText);
console.log("");
const a = Buffer.byteLength(inText);
const b = Buffer.byteLength(outText);
console.log(`Input size:  ${a} bytes`);
console.log(`Output size: ${b} bytes`);
console.log(`Growth:      ${(((b - a) / a) * 100).toFixed(1)}%`);
```

Save it as transform.mjs and run `node transform.mjs` in a terminal.

```plaintext
Tokens for line 1:
const | city | = | order | ?. | address | ?. | city | ;

Input (ES2020):
const city = order?.address?.city;
const area = side ** 2;
const total = (price + tax) ** qty;

Output (older syntax):
var _t1, _t2;
const city = (_t2 = (_t1 = order) === null || _t1 === void 0 ? void 0 : _t1.address) === null || _t2 === void 0 ? void 0 : _t2.city;
const area = Math.pow(side, 2);
const total = Math.pow((price + tax), qty);

Input size:  94 bytes
Output size: 222 bytes
Growth:      136.2%
```

Two short property reads became a long chain of null checks with temp variables. The output more than doubled. Real tools use a full AST and not a flat token list. Babel and SWC produce almost the same output for these lines.

---

## 9. Common Mistakes

These cost teams build time and bundle size.

- **Trusting a green build for types.** SWC and esbuild skip type checks.
- **Transpiling all of node_modules.** Builds crawl and some code gets lowered twice.
- **Targeting ancient browsers out of habit.** Helpers and regenerator bloat every chunk.
- **Keeping a stray Babel config.** Next.js quietly falls back to the slow path.

---

## 10. Interview Questions

Expect these in any build tooling round.

| Question | Short Answer |
|---|---|
| What are the steps of a transpiler? | Parse to an AST and transform nodes and generate code with a source map. |
| Lowering versus stripping? | Lowering rewrites new syntax for old targets and stripping removes types and JSX. |
| Why is SWC faster than Babel? | Native Rust code on many threads with fewer passes. |
| Does SWC check TypeScript? | No. Run tsc with noEmit as a separate step. |
| Why exclude node_modules? | Packages ship compiled code and a second pass is slow. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- A transpiler parses and transforms and generates code with a source map.
- Lowering depends on targets and JSX and type stripping never go away.
- Babel presets bundle plugins for env and React and TypeScript.
- SWC and esbuild are native and many times faster.
- Type stripping is not type checking.
- Over lowering adds helpers and regenerator code to every bundle.

The next lesson **Polyfills and Browser Targets** shows how to choose targets and add only the runtime features each browser lacks.
