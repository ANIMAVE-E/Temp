# Accessible Names and Labels

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/accessible-names-and-labels

**Semantic HTML and ARIA** showed that every node in the accessibility tree has a role and a name. The role usually comes free with the element. The name is where most real bugs live. A button that a screen reader announces only as button is a locked door with no sign on it.

![The parts a screen reader announces for one control on the left with an example for a newsletter button on the right](../images/accessible-names-and-labels/overview.png)

*Name first then role then description and state.*

We cover what the accessible name is and how the browser computes it. Then come descriptions and icon buttons and alt text and link text. We close with the label in name rule and a small Node checker.

---

## 1. Understanding the Terms

These words come up in every audit report.

- **Accessible name:** The short text that identifies a control in the accessibility tree.
- **Accessible description:** Extra hint text read after the name and the role.
- **Name computation:** The ordered rules a browser follows to pick the name.
- **Visually hidden text:** Text kept in the tree but moved off the screen with CSS.
- **Label in name:** The rule that the visible label must appear in the accessible name.

> 💡 **Think of It Like This**
> 
> Picture a substitute teacher taking roll call in a government school in a small village.
> 
> She reads names from the register and each child answers. One new boy joined last week and nobody wrote his name down. She can only point and say you there. His friends know his nickname but that helps nobody who reads the register.
> 
> **The accessible name is the name in the register. Without it the screen reader can only say button.**

---

## 2. Why Every Control Needs a Name

Two WCAG criteria make the name a hard requirement.

| Criterion | What it asks |
|---|---|
| 4.1.2 Name Role Value | Every control exposes a name and a role and its state to assistive tech |
| 2.5.3 Label in Name | The visible label text appears in the accessible name |
| 1.1.1 Non text Content | Images that carry meaning have a text alternative |
| 2.4.4 Link Purpose | The purpose of a link is clear from its text or its context |

Screen reader users hear the name and voice users speak it.

---

## 3. How the Browser Computes the Name

This short order covers nearly every real screen.

![The browser tries aria labelledby first then aria label then native labelling then text content and finally the title attribute](../images/accessible-names-and-labels/order.png)

*The first step that gives text wins.*

| Source | Typical use |
|---|---|
| `aria-labelledby` | Joins the text of one or more elements by id |
| `aria-label` | A plain string when no visible text exists |
| `label for` or `alt` | Native labels for inputs and images |
| `caption` or `legend` | Names for tables and fieldsets |
| Text content | Buttons and links and headings name themselves |
| `title` | Last resort and only shown on mouse hover |

Because `aria-labelledby` wins over everything it can hide good visible text. Use it only when another element already holds the right words.

---

## 4. Descriptions and Icon Buttons

A description adds detail and keeps the name short.

Point `aria-describedby` at the hint text and readers announce it after the name and role. Icon only buttons are where names go missing most often.

```html
<button type="button" aria-label="Search news">
  <svg aria-hidden="true" focusable="false"><use href="#search"></use></svg>
</button>

<button type="button">
  <svg aria-hidden="true" focusable="false"><use href="#share"></use></svg>
  <span class="sr-only">Share story</span>
</button>

<button type="button" aria-describedby="sub-hint">Subscribe</button>
<p id="sub-hint">Free every morning</p>
```

```css
.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  margin: -1px;
  overflow: hidden;
  clip: rect(0 0 0 0);
  white-space: nowrap;
  border: 0;
}
```

With `display: none` the text leaves the tree too. The `.sr-only` class hides it from the eye and keeps it in the tree.

> **Golden Rule**
> 
> Golden Rule: If a control shows no words on screen it still needs words in the tree. Check every icon button for a name before you ship.

---

## 5. Alt Text and Link Text

Images and links are the two places names go wrong most often.

![Four kinds of image on the left with what the alt attribute should hold for each on the right](../images/accessible-names-and-labels/alt.png)

*The alt depends on why the image is there.*

Skip phrases like image of or picture of because the role already says it. Leaving `alt` off makes some readers announce the file name. An empty `alt` tells them to skip the image on purpose.

Screen reader users often open a list of every link on the page. Ten entries that all say read more tell them nothing. Make the link text name the destination or use `aria-describedby` to point at the headline.

---

## 6. Label in Name for Voice Users

Voice control users click by saying what they see.

![A voice user says click Subscribe but the button name is Join our newsletter so nothing happens until the name starts with the visible text](../images/accessible-names-and-labels/voice.png)

*The spoken word must match the name.*

Put the visible text first. A button showing Subscribe can be named Subscribe to the newsletter but not Join our newsletter. For names in another language set the `lang` attribute on that element. A Kannada label inside an English page then gets the right voice and pronunciation.

---

## 7. A Real Story: The News App Full of Silent Buttons

A small media startup in Raichur in Karnataka ran a local news app and website for farmers and traders.

Product owner Pavithra Shettar got a call from a retired teacher on TalkBack who could not share a story. Frontend engineer Pruthvi Kumbar owned the home page and tester Ranjitha Kalburgi ran screen reader checks.

> 💡 **Step by Step**
> 
> - Ranjitha swiped through the header with TalkBack and heard button then button with no names.
> - She opened the links list and found ten entries that all said Read more.
> - Pruthvi added `aria-label` to the icon buttons and rewrote the story photo alt text.
> - He made each headline the link and started the newsletter button name with Subscribe.
> - Pavithra sent the new build to the teacher who shared the crop prices story that evening.

![The Raichur news app before and after naming its icon buttons and fixing photo alt text and replacing repeated read more links](../images/accessible-names-and-labels/story.png)

*Three naming fixes made the home page usable.*

---

## 8. Computing Names in Node

This Node.js 18 script keeps elements in memory with an id lookup. It runs the order from section 3 and prints each name with its source. Then it flags empty names and missing alt and title only names. Repeated generic links and label mismatches are flagged too.

```js
const elements = [
  { id: "h-weather", tag: "h2", text: "Raichur weather" },
  { id: "sub-hint", tag: "p", text: "Free every morning" },
  { id: "btn-search", tag: "button", text: "", attrs: {} },
  { id: "btn-share", tag: "button", text: "", attrs: { "aria-label": "Share story" } },
  { id: "btn-sub", tag: "button", text: "Subscribe", attrs: { "aria-label": "Join our newsletter", "aria-describedby": "sub-hint" } },
  { id: "btn-more", tag: "button", text: "More", attrs: { "aria-labelledby": "btn-more h-weather" } },
  { id: "lbl-city", tag: "label", text: "Your city", attrs: { for: "in-city" } },
  { id: "in-city", tag: "input", text: "", attrs: {} },
  { id: "img-logo", tag: "img", text: "", attrs: { alt: "Raichur Daily home" } },
  { id: "img-fort", tag: "img", text: "", attrs: {} },
  { id: "img-line", tag: "img", text: "", attrs: { alt: "" } },
  { id: "link-1", tag: "a", text: "Read more", attrs: { href: "/fort" } },
  { id: "link-2", tag: "a", text: "Read more", attrs: { href: "/rain" } },
  { id: "link-3", tag: "a", text: "Crop prices today", attrs: { href: "/crops" } },
  { id: "btn-help", tag: "button", text: "", attrs: { title: "Help" } },
];

const byId = new Map(elements.map((e) => [e.id, e]));
const interactive = new Set(["button", "a", "input", "img"]);
const nameFromText = new Set(["button", "a", "h2", "label", "p"]);
const generic = new Set(["read more", "click here", "more", "here"]);

const clean = (s) => s.replace(/\s+/g, " ").trim();

function accessibleName(el) {
  const a = el.attrs ?? {};
  if (a["aria-labelledby"]) {
    const parts = a["aria-labelledby"].split(" ").map((id) => byId.get(id)).filter(Boolean).map((r) => r.text);
    const name = clean(parts.join(" "));
    if (name) return { name, source: "aria-labelledby" };
  }
  if (a["aria-label"] && clean(a["aria-label"])) return { name: clean(a["aria-label"]), source: "aria-label" };
  if (el.tag === "input") {
    const label = elements.find((e) => e.tag === "label" && e.attrs?.for === el.id);
    if (label) return { name: clean(label.text), source: "label for" };
  }
  if (el.tag === "img" && "alt" in a) return { name: clean(a.alt), source: a.alt === "" ? "alt empty" : "alt" };
  if (nameFromText.has(el.tag) && clean(el.text)) return { name: clean(el.text), source: "text content" };
  if (a.title) return { name: clean(a.title), source: "title" };
  return { name: "", source: "none" };
}

function description(el) {
  const ids = el.attrs?.["aria-describedby"];
  if (!ids) return "";
  return clean(ids.split(" ").map((id) => byId.get(id)?.text ?? "").join(" "));
}

const rows = elements.filter((e) => interactive.has(e.tag)).map((el) => ({ el, ...accessibleName(el), desc: description(el) }));

console.log("Computed names");
for (const r of rows) {
  const shown = r.name ? `"${r.name}"` : "(empty)";
  const desc = r.desc ? ` desc "${r.desc}"` : "";
  console.log(`${r.el.id.padEnd(10)} ${r.el.tag.padEnd(6)} ${shown.padEnd(30)} from ${r.source}${desc}`);
}

const problems = [];
for (const r of rows) {
  const { el, name, source } = r;
  if ((el.tag === "button" || el.tag === "a" || el.tag === "input") && !name) problems.push(`${el.id}: ${el.tag} has no accessible name`);
  if (el.tag === "img" && source === "none") problems.push(`${el.id}: img has no alt attribute`);
  if (source === "title") problems.push(`${el.id}: name comes only from title`);
  const visible = clean(el.text).toLowerCase();
  if (visible && name && !name.toLowerCase().startsWith(visible)) problems.push(`${el.id}: visible "${el.text}" is not at the start of name "${name}"`);
}
const linkCounts = new Map();
for (const r of rows.filter((x) => x.el.tag === "a")) {
  const key = r.name.toLowerCase();
  if (generic.has(key)) linkCounts.set(key, [...(linkCounts.get(key) ?? []), r.el.attrs.href]);
}
for (const [text, hrefs] of linkCounts) if (hrefs.length > 1) problems.push(`links: "${text}" used ${hrefs.length} times for ${hrefs.join(" and ")}`);

console.log("");
console.log(`Problems found: ${problems.length}`);
problems.forEach((p, i) => console.log(`${i + 1}. ${p}`));
```

Save it as names.mjs and run `node names.mjs` to see this output.

```plaintext
Computed names
btn-search button (empty)                        from none
btn-share  button "Share story"                  from aria-label
btn-sub    button "Join our newsletter"          from aria-label desc "Free every morning"
btn-more   button "More Raichur weather"         from aria-labelledby
in-city    input  "Your city"                    from label for
img-logo   img    "Raichur Daily home"           from alt
img-fort   img    (empty)                        from none
img-line   img    (empty)                        from alt empty
link-1     a      "Read more"                    from text content
link-2     a      "Read more"                    from text content
link-3     a      "Crop prices today"            from text content
btn-help   button "Help"                         from title

Problems found: 5
1. btn-search: button has no accessible name
2. btn-sub: visible "Subscribe" is not at the start of name "Join our newsletter"
3. img-fort: img has no alt attribute
4. btn-help: name comes only from title
5. links: "read more" used 2 times for /fort and /rain
```

The More button joins two ids into one useful name. An empty alt on the divider line is correct and raises nothing. Subscribe fails voice users even though it has a name.

---

## 9. Checking Names in DevTools

The browser shows the real computed name for any element.

1. Select the element in the Chrome Elements panel.
2. Open the Accessibility pane and read the Name field.
3. Look at the list under it to see which source won and which were skipped.

---

## 10. Common Mistakes

These appear in almost every first naming audit.

- **Icon buttons with no text.** They are announced only as button.
- **Relying on title.** Touch and keyboard users never see it.
- **An aria label that contradicts the screen.** Voice users cannot click it.
- **Hiding label text with display none.** The text leaves the tree with it.

---

## 11. Interview Questions

Expect these when a design round touches accessibility.

| Question | Short Answer |
|---|---|
| What is an accessible name? | The text that identifies a control in the accessibility tree. |
| Which source wins first? | aria labelledby then aria label then native labels then text. |
| Name versus description? | The name identifies and the description adds a hint read after. |
| How do you name an icon button? | Use aria label or visually hidden text inside it. |
| When is alt empty? | When the image is decorative and should be skipped. |
| What is label in name? | The visible text should start the accessible name for voice users. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Every control needs a name under WCAG 4.1.2.
- The browser checks labelledby then label then native sources then text then title.
- Icon buttons need an aria label or visually hidden text.
- Alt text describes purpose and decorative images get an empty alt.
- Link text should make sense in a list of links.
- The visible label should start the accessible name.

The next lesson is **Keyboard Navigation and Focus Management**.
