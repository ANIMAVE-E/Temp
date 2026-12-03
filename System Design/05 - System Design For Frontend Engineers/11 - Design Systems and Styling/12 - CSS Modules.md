# CSS Modules

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/css-modules

BEM asks every person to pick unique names by hand. CSS Modules hands that job to the build tool. You write a short name like `.title` and the build makes it unique for you.

![Plain class names become local hashed names with a JS lookup object](../images/css-modules/overview.png)

*The name you write stays short and the name the browser sees is unique.*

**Asset Pipelines for CSS and Images** touched on CSS Modules in one line. Here we go deep into the rewrite and the escape hatches. Then come TypeScript and theming and the trade offs.

---

## 1. Understanding the Terms

These words come up in every section below.

- **CSS Module:** A file named like `Button.module.css` where every class is local to that file.
- **Local class:** A class the build renames so no other file can match it.
- **Scoped name:** The generated name such as `Button_primary__fovc3` that reaches the browser.
- **Styles object:** The JS object that maps each original name to its scoped name.
- **composes:** A property that pulls another class into the same export.

> 💡 **Think of It Like This**
> 
> Think about roll numbers in a big school.
> 
> Every section has a boy called Rahul. The register writes each one as class 7B roll 14 while the teacher just calls Rahul in her room.
> 
> **CSS Modules work the same way. You say title inside your file and the build writes the full roll number.**

---

## 2. How the Rewrite Works

The loader reads your file at build time and produces two outputs.

```css
.primary {
  background: orange;
  color: white;
}

.title {
  font-weight: 700;
}
```

Each class is renamed from a hash of the file path and the class name. The JS side gets an object that maps each old name to its new one.

![The loader turns the Button module file into a static CSS file with hashed classes and a JS object that the component reads](../images/css-modules/pipeline.png)

*One source file becomes a stylesheet and a small lookup object.*

```js
import styles from "./Button.module.css";

export function Button({ children }) {
  return <button className={styles.primary}>{children}</button>;
}
```

The extracted CSS is a normal stylesheet and nothing runs in the browser. That is why CSS Modules has zero runtime cost.

> **Golden Rule**
> 
> Golden Rule: Treat class names in a module like local variables. Short and plain is fine because the build guarantees they are unique.

---

## 3. Escape Hatches and Reuse

A few features cover the cases where local by default gets in the way.

![Four features covering the global wrapper and composes and camelCase exports and name patterns](../images/css-modules/features.png)

*Each feature solves one gap in the local model.*

```css
:global(.app) .title {
  font-size: 20px;
}

:global(.react-datepicker) {
  border: none;
}

.primary {
  composes: base;
  composes: focusRing from "./shared.module.css";
  background: orange;
}
```

- **:global and :local.** Wrap a third party class or a root class in `:global()` and it stays untouched. `:local()` forces scoping inside a global block.
- **composes.** The export for `primary` becomes two or three class names joined by a space. It works with classes from the same file or another module file.
- **Limits of composes.** It only takes single class selectors and must come first in the rule. The final order of the composed rules depends on import order and not on where you wrote them.
- **camelCase option.** A class like `btn-large` becomes `styles.btnLarge` once you turn on the camelCase export in the loader.

---

## 4. Generated Names and TypeScript

Most tools let you choose the name pattern.

| Setting | Example output |
|---|---|
| Dev pattern with file and class | `Button_primary__fovc3` |
| Production short hash | `a8Xk2` |
| webpack css loader option | `localIdentName` in the modules config |
| Vite option | `css.modules.generateScopedName` |

Dev names show the owner file while short production names save bytes.

TypeScript does not know what a CSS file exports. A small declaration file fixes the import.

```typescript
declare module "*.module.css" {
  const styles: { readonly [key: string]: string };
  export default styles;
}
```

That typing accepts any key. A plugin like typescript plugin css modules or a generator like typed css modules writes a real type per file. Then `styles.primry` fails at compile time.

---

## 5. Theming and Tool Support

Modules scope class names but they do not share Sass variables or values across files.

The clean answer is CSS custom properties. Define them once on `:root` or on a theme class and read them in any module.

```css
:global(:root) {
  --brand: #e85d04;
}

:global(.dark) {
  --brand: #ffb703;
}

.primary {
  background: var(--brand);
}
```

Flip the `dark` class on the body and every module follows. For dynamic values set a custom property through an inline style.

Support comes out of the box. Vite treats any `.module.css` file as a module. webpack does it through `css-loader` with the modules option. Next.js supports it with no config at all.

---

## 6. A Real Story: The Safari Cards That Swapped Fonts

Chhindwara in Madhya Pradesh is a gateway to Pench tiger reserve. A startup there runs a booking site for safaris and lodges.

Founder Nirupama Bhalerao noticed lodge card titles shrinking whenever the safari widget loaded. Developer Yashwant Thakare found three global `.title` rules from three teams.

> 💡 **Step by Step**
> 
> - Yashwant moved each card style into its own module file such as `LodgeCard.module.css`.
> - Every `.title` got a scoped name and the font clash stopped on the next build.
> - Lead Lalitha Gopinath replaced the copied dark colours with custom properties on the root.
> - Release builds used short hashes and the end to end tests broke on day one.
> - Lalitha switched every test to `data-testid` attributes so class names could change freely.

![The Chhindwara safari site before and after moving to CSS Modules](../images/css-modules/story.png)

*Scoping fixed the clash and custom properties fixed the theme.*

---

## 7. A Tiny CSS Modules Compiler in Node

This Node.js 18 script compiles two in memory module files that both define `.title` and `.primary`. It leaves `:global(.app)` untouched and resolves `composes` into extra class names.

```js
import { createHash } from "node:crypto";

const files = {
  "src/Button.module.css": `.base {
  padding: 8px 16px;
}
.primary {
  composes: base;
  background: orange;
}
.title {
  font-weight: 700;
}`,
  "src/Card.module.css": `:global(.app) .title {
  font-size: 20px;
}
.primary {
  composes: base from "./Button.module.css";
  border: 1px solid orange;
}`,
};

const scopedName = (file, cls) => {
  const hash = createHash("sha256").update(`${file}:${cls}`).digest("base64url").slice(0, 5);
  const name = file.split("/").pop().replace(".module.css", "");
  return `${name}_${cls}__${hash}`;
};

const resolvePath = (from, rel) => {
  const dir = from.split("/").slice(0, -1);
  for (const part of rel.split("/")) {
    if (part === "..") dir.pop();
    else if (part !== ".") dir.push(part);
  }
  return dir.join("/");
};

const compile = (file) => {
  const source = files[file];
  const locals = new Set();
  const selectors = source.replace(/:global\([^)]*\)/g, "").replace(/^\s*composes:.*$/gm, "");
  for (const m of selectors.matchAll(/\.([a-zA-Z][\w-]*)/g)) locals.add(m[1]);
  const exports = {};
  for (const cls of locals) exports[cls] = [scopedName(file, cls)];

  let current = null;
  const lines = [];
  for (const line of source.split("\n")) {
    const open = line.match(/\.([a-zA-Z][\w-]*)\s*\{$/);
    if (open) current = open[1];
    const comp = line.match(/^\s*composes:\s*([\w\s]+?)(?:\s+from\s+"([^"]+)")?;$/);
    if (comp) {
      for (const cls of comp[1].trim().split(/\s+/)) {
        const target = comp[2] ? resolvePath(file, comp[2]) : file;
        exports[current].push(scopedName(target, cls));
      }
      continue;
    }
    const parts = line.split(/(:global\([^)]*\))/);
    lines.push(
      parts
        .map((part) =>
          part.startsWith(":global(")
            ? part.slice(8, -1)
            : part.replace(/\.([a-zA-Z][\w-]*)/g, (all, cls) => (locals.has(cls) ? `.${scopedName(file, cls)}` : all)),
        )
        .join(""),
    );
  }
  const mapping = Object.fromEntries(Object.entries(exports).map(([k, v]) => [k, v.join(" ")]));
  return { css: lines.join("\n"), mapping };
};

const results = {};
for (const file of Object.keys(files)) {
  results[file] = compile(file);
  console.log(`== ${file} rewritten CSS ==`);
  console.log(results[file].css);
  console.log(`== ${file} exported styles ==`);
  console.log(JSON.stringify(results[file].mapping, null, 2));
  console.log("");
}

const button = results["src/Button.module.css"].mapping;
const card = results["src/Card.module.css"].mapping;
console.log("Button title vs Card title:", button.title, "vs", card.title);
console.log("Same .title in both files collides:", button.title === card.title);
console.log("Card primary class list:", `class="${card.primary}"`);
```

Save it as modules.mjs and run `node modules.mjs` to see this output.

```plaintext
== src/Button.module.css rewritten CSS ==
.Button_base__0N4uk {
  padding: 8px 16px;
}
.Button_primary__fovc3 {
  background: orange;
}
.Button_title__OyIlD {
  font-weight: 700;
}
== src/Button.module.css exported styles ==
{
  "base": "Button_base__0N4uk",
  "primary": "Button_primary__fovc3 Button_base__0N4uk",
  "title": "Button_title__OyIlD"
}

== src/Card.module.css rewritten CSS ==
.app .Card_title__XN9Cw {
  font-size: 20px;
}
.Card_primary__Uwx6n {
  border: 1px solid orange;
}
== src/Card.module.css exported styles ==
{
  "title": "Card_title__XN9Cw",
  "primary": "Card_primary__Uwx6n Button_base__0N4uk"
}

Button title vs Card title: Button_title__OyIlD vs Card_title__XN9Cw
Same .title in both files collides: false
Card primary class list: class="Card_primary__Uwx6n Button_base__0N4uk"
```

Both files define `title` and still get different names. The card's `primary` export carries the button's `base` class too.

---

## 8. Pros, Cons and Common Mistakes

CSS Modules trades a little flexibility for safety.

| Pros | Cons |
|---|---|
| No name collisions between files | Dynamic styles need custom properties or inline styles |
| Styles sit next to the component | Overriding a child component from a parent is awkward |
| Delete the folder and the CSS goes too | Composes order can surprise you |
| Plain CSS with zero runtime | Hashed names are unstable for tests and analytics |

- **Wrapping everything in :global.** Then you are back to global CSS with extra steps.
- **Targeting hashed names in tests.** Use data attributes or roles instead.
- **Deep child selectors across components.** Pass a `className` prop instead.

---

## 9. When to Choose CSS Modules

Pick based on how the team writes styles.

![Which styling approach fits which kind of team](../images/css-modules/choose.png)

*Match the tool to how the team likes to write styles.*

---

## 10. Interview Questions

These come up when a round turns to styling at scale.

| Question | Short Answer |
|---|---|
| How do CSS Modules avoid collisions? | The build renames every class from a hash of file and name. |
| Do they cost anything at runtime? | No. They compile to a static CSS file and a small object. |
| How do you style a third party class? | Wrap it in the global pseudo selector. |
| How do you share a theme across modules? | CSS custom properties on the root or a theme class. |
| How do you get type safety? | A declaration file or a plugin that writes types per module. |
| Why avoid hashed names in tests? | They change between builds so tests should use data attributes. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Every class in a `.module.css` file is local and gets a hashed name.
- The import returns an object such as `styles.primary`.
- It is plain CSS extracted at build time so the runtime cost is zero.
- Use `:global()` to opt out and `composes` to reuse.
- Theme with custom properties and type with a declaration file or a plugin.
- Vite and webpack and Next.js support it out of the box.

The next lesson is **CSS in JS and Its Runtime Cost**.
