# Semantic HTML and ARIA

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/semantic-html-and-aria

**WCAG Guidelines for Engineers** gave us the rule book and criterion 4.1.2 asked every control to expose a name and a role and a state. This lesson shows where those come from. Most of them come free when you pick the right HTML element. ARIA fills the gaps when no element fits.

![The four properties of an accessibility tree node on the left with what a screen reader user hears for each on the right](../images/semantic-html-and-aria/overview.png)

*Every node in the tree carries these four facts.*

We start with the accessibility tree. Then come native elements and landmarks and headings. After that we cover ARIA and its five rules. We close with DevTools and a small Node linter.

---

## 1. Understanding the Terms

Keep these words close for the rest of the module.

- **Semantic HTML:** Elements chosen for what they mean and not for how they look.
- **Accessibility tree:** A parallel tree the browser builds from the DOM for assistive tech.
- **Role:** What a node is such as button or link or heading.
- **Landmark:** A region role like main or navigation that users can jump to.
- **ARIA:** Accessible Rich Internet Applications. Attributes that add or change roles and states and properties.

> 💡 **Think of It Like This**
> 
> Think about a large shopping mall in Kochi with a directory board at every lift.
> 
> Each shop has a printed name board. A visitor with low vision asks the guard to read the boards aloud. One shop hung no board and only painted its front. The guard walks past it because nothing says what it is.
> 
> **Semantic HTML is the printed board. ARIA is a paper sign taped on when the board is missing.**

---

## 2. The Accessibility Tree

Screen readers never read your pixels or your CSS classes.

![The DOM becomes an accessibility tree which the platform API exposes to a screen reader that announces the name and role](../images/semantic-html-and-aria/pipeline.png)

*From markup to speech in four steps.*

The browser drops plain divs and spans that carry no meaning. It keeps a role and a name and any state or value for the rest. NVDA and VoiceOver and TalkBack all query this tree. If a node is missing from the tree it is invisible to them.

---

## 3. Native Elements Do the Work

Native elements bring a role and keyboard support and states with zero extra code.

| Element | What you get for free |
|---|---|
| `button` | Role button and Tab focus and Enter or Space to click |
| `a` with `href` | Role link and Enter to follow and a spot in history |
| `input type="checkbox"` | Role checkbox and a checked state that Space toggles |
| `select` | Arrow key picking and a value the reader announces |
| `details` and `summary` | A disclosure with an expanded state built in |
| `dialog` with `showModal` | Focus moves inside and Escape closes it |

A `div` with a click handler gets none of these. It has no role and takes no focus and ignores Enter. To match one button you must add a role and a `tabindex` and key handlers by hand.

> **Golden Rule**
> 
> Golden Rule: If a native element can do the job then use it. Every custom widget is a promise to rebuild what the browser already gave you.

---

## 4. Landmarks and Headings

Screen reader users skim a page by landmark and by heading level.

![Five HTML sectioning elements on the left with the landmark role each one maps to on the right](../images/semantic-html-and-aria/landmarks.png)

*Sectioning elements map straight to landmarks.*

A `form` or `section` becomes a landmark only once it has an accessible name. Keep one `main` per page so the skip shortcut lands in one place.

- Use one `h1` for the page topic.
- Go from `h2` to `h3` without skipping a level.
- Pick the level for structure and set the size with CSS.
- Use `ul` and `ol` so readers announce the item count.
- Give data tables `th` cells with `scope` so each cell is read with its header.

---

## 5. ARIA as a Repair Tool

It changes only what the tree reports and never how the element behaves.

ARIA has three kinds of attributes. Roles say what a node is. States change often like expanded or checked. Properties change rarely like which element describes this one. Adding `role="button"` gives no focus and no click on Enter. You still write all of that yourself.

![The five rules of ARIA use on the left with a practical example of each on the right](../images/semantic-html-and-aria/rules.png)

*Five rules from the W3C guide to using ARIA.*

| Attribute | What it tells the user |
|---|---|
| `aria-expanded` | A toggle has its panel open or closed |
| `aria-controls` | Which element this control opens |
| `aria-current` | This link is the current page or step |
| `aria-hidden` | Skip this subtree in the tree |
| `aria-describedby` | Extra hint text read after the name |

Yearly scans of popular home pages find more errors on pages that use ARIA. No ARIA is better than bad ARIA.

---

## 6. A Real Story: The Mock Test Nobody Could Answer

A small ed tech firm in Palakkad in Kerala ran online mock tests for state job exam aspirants.

Product owner Anagha Kunnath got an email from a blind aspirant who could not pick a single answer. Frontend engineer Sreerag Mangalath owned the test screen and tester Nimisha Edathil used NVDA every day.

> 💡 **Step by Step**
> 
> - Nimisha opened the test with NVDA and found the answer options were silent divs that Tab skipped.
> - She pressed the landmark key and heard only a banner and a footer with no main region.
> - Sreerag swapped the divs for radio inputs inside a fieldset and wrapped the test in one main.
> - He fixed the heading jump and turned the question list into a labelled nav with the current question marked.
> - Anagha sent the fixed build to the aspirant who finished a full mock test that weekend.

![The Palakkad exam portal before and after fixing the answer options and the question list and the page outline](../images/semantic-html-and-aria/story.png)

*Three semantic fixes made the test usable.*

---

## 7. Building a Tiny Accessibility Tree in Node

This Node.js 18 script holds a simplified DOM in memory. It maps tags to implicit roles and lets explicit roles win. It prunes hidden subtrees and names buttons and links from their text. Four lint rules run last.

```js
const h = (tag, attrs = {}, ...children) => ({ tag, attrs, children });

const page = h("body", {},
  h("header", {},
    h("h1", {}, "Mock Test 12"),
    h("nav", { "aria-label": "Sections" },
      h("ul", {},
        h("li", {}, h("a", { href: "/q/1", "aria-current": "page" }, "Question 1")),
        h("li", {}, h("a", { href: "/q/2" }, "Question 2"))))),
  h("div", { class: "content" },
    h("h3", {}, "Question 1"),
    h("p", {}, "Which river flows through Palakkad?"),
    h("div", { class: "option", onclick: "pick(1)" }, "Bharathapuzha"),
    h("button", { type: "button", "aria-expanded": "false" }, "Show hint"),
    h("div", { "aria-hidden": "true" },
      h("span", {}, "Decor"),
      h("a", { href: "/help" }, "Help")),
    h("div", { role: "button", tabindex: "0" }, "Submit answer")),
  h("footer", {}, h("p", {}, "Exam portal")));

const implicitRoles = {
  header: "banner", nav: "navigation", main: "main", footer: "contentinfo", aside: "complementary",
  button: "button", ul: "list", li: "listitem", h1: "heading", h2: "heading", h3: "heading",
  h4: "heading", p: "paragraph", input: "textbox", select: "combobox", table: "table",
};

const nameFromContent = new Set(["button", "link", "heading"]);

const textOf = (node) => typeof node === "string" ? node : node.children.map(textOf).join(" ").trim();

const roleOf = (node) => {
  if (node.attrs.role) return node.attrs.role;
  if (node.tag === "a") return node.attrs.href ? "link" : null;
  return implicitRoles[node.tag] ?? null;
};

const build = (node) => {
  if (typeof node === "string") return [];
  if (node.attrs["aria-hidden"] === "true") return [];
  const kids = node.children.flatMap(build);
  const role = roleOf(node);
  if (!role) return kids;
  const out = { role, children: kids };
  const name = node.attrs["aria-label"] ?? (nameFromContent.has(role) ? textOf(node) : "");
  if (name) out.name = name;
  if (role === "heading") out.level = Number(node.tag.slice(1));
  const states = Object.entries(node.attrs).filter(([k]) => ["aria-expanded", "aria-current"].includes(k));
  if (states.length) out.states = states.map(([k, v]) => `${k.slice(5)}=${v}`).join(" ");
  return [out];
};

const print = (nodes, depth = 0) => {
  for (const n of nodes) {
    const parts = [n.role];
    if (n.level) parts.push(`level ${n.level}`);
    if (n.name) parts.push(`"${n.name}"`);
    if (n.states) parts.push(`[${n.states}]`);
    console.log(`${"  ".repeat(depth)}${parts.join(" ")}`);
    print(n.children, depth + 1);
  }
};

const focusable = (node) => typeof node !== "string" &&
  ((node.tag === "a" && node.attrs.href) || node.tag === "button" || node.attrs.tabindex !== undefined);

const walk = (node, fn) => {
  if (typeof node === "string") return;
  fn(node);
  node.children.forEach((c) => walk(c, fn));
};

const issues = [];
let hasMain = false;
let lastLevel = 0;
walk(page, (node) => {
  if (roleOf(node) === "main") hasMain = true;
  if (node.attrs.onclick && !node.attrs.role && node.attrs.tabindex === undefined)
    issues.push(`clickable ${node.tag} "${textOf(node)}" has no role and no tabindex`);
  if (/^h[1-6]$/.test(node.tag)) {
    const level = Number(node.tag[1]);
    if (lastLevel && level > lastLevel + 1) issues.push(`heading "${textOf(node)}" jumps from h${lastLevel} to h${level}`);
    lastLevel = level;
  }
  if (node.attrs["aria-hidden"] === "true") {
    walk(node, (inner) => {
      if (focusable(inner)) issues.push(`aria-hidden hides focusable ${inner.tag} "${textOf(inner)}"`);
    });
  }
});
if (!hasMain) issues.push("page has no main landmark");

console.log("Accessibility tree");
print(build(page));
console.log("");
console.log(`Issues found: ${issues.length}`);
issues.forEach((issue, i) => console.log(`${i + 1}. ${issue}`));
```

Save it as a11y.mjs and run `node a11y.mjs` to see this output.

```plaintext
Accessibility tree
banner
  heading level 1 "Mock Test 12"
  navigation "Sections"
    list
      listitem
        link "Question 1" [current=page]
      listitem
        link "Question 2"
heading level 3 "Question 1"
paragraph
button "Show hint" [expanded=false]
button "Submit answer"
contentinfo
  paragraph

Issues found: 4
1. heading "Question 1" jumps from h1 to h3
2. clickable div "Bharathapuzha" has no role and no tabindex
3. aria-hidden hides focusable a "Help"
4. page has no main landmark
```

The clickable answer is missing from the tree entirely. The hidden Help link is gone too even though it still takes focus. A real screen reader user hits the same walls.

---

## 8. Inspecting the Tree in DevTools

You can see the real tree in any modern browser.

1. Open Chrome DevTools and pick the Elements panel.
2. Open the Accessibility pane to see the computed role and name and states.
3. Turn on the full page accessibility tree view to browse every node.

---

## 9. Common Mistakes

These turn up in code reviews again and again.

- **Clickable divs and spans.** They miss focus and keyboard and role.
- **Role on the wrong element.** A heading turned into a button loses its place in the outline.
- **Hiding focusable content.** `aria-hidden` on a link leaves a silent tab stop.
- **Headings picked for size.** An `h4` chosen for its font breaks the outline.

---

## 10. Interview Questions

These come up whenever a design round touches accessibility.

| Question | Short Answer |
|---|---|
| What is the accessibility tree? | A tree of role and name and state built from the DOM for assistive tech. |
| Why prefer a button over a div? | Focus and keyboard and role come built in. |
| Does a role add behaviour? | No. It only changes what the tree reports. |
| When is aria hidden harmful? | When the hidden subtree still contains focusable elements. |
| What is the first rule of ARIA? | Use a native element if one exists. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Screen readers read the accessibility tree and not pixels.
- Native elements bring role and focus and keys for free.
- Landmarks and a clean heading outline let users skim.
- ARIA repairs semantics and never adds behaviour.
- Follow the five rules and check the tree in DevTools.

The next lesson is **Accessible Names and Labels**.
