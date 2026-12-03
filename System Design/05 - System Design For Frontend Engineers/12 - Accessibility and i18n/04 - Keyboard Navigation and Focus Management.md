# Keyboard Navigation and Focus Management

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/keyboard-navigation-and-focus-management

**Accessible Names and Labels** gave every control words a screen reader can say. Now the user has to reach those controls. Many people move through a page one stop at a time with the keyboard alone.

![Four groups of keyboard users on the left with what each group needs from the page on the right](../images/keyboard-navigation-and-focus-management/overview.png)

*Keyboard access serves far more people than most teams expect.*

We cover the WCAG rules and the keys people use. Then come tab order and tabindex and visible focus. We close with skip links and focus in single page apps and a small Node script that computes the tab sequence.

---

## 1. Understanding the Terms

These words show up in every keyboard audit.

- **Focus:** The one element that receives key presses right now.
- **Tab order:** The sequence of elements that Tab visits.
- **Focus indicator:** The visible ring or outline around the focused element.
- **Keyboard trap:** A spot that focus can enter but never leave with the keyboard.
- **Skip link:** A link at the top that jumps past the header to the main content.

> 💡 **Think of It Like This**
> 
> Picture an invigilator in a board exam hall checking hall tickets.
> 
> She walks bench by bench in seat number order and points at each student she checks. One student wrote seat one on his ticket to go first so she crosses the hall and back. Another bench sits behind a pillar and she misses it.
> 
> **Focus is her pointing finger. The tab order is her walk. Seat numbers out of order or hidden benches break both.**

---

## 2. The WCAG Rules for Keyboard Use

Five success criteria set the baseline.

| Criterion | What it asks |
|---|---|
| 2.1.1 Keyboard | Every function works with the keyboard alone |
| 2.1.2 No Keyboard Trap | Focus can always move away with standard keys |
| 2.4.3 Focus Order | Focus moves in an order that keeps meaning |
| 2.4.7 Focus Visible | The focused element shows a visible indicator |
| 2.4.11 Focus Not Obscured | Sticky bars never fully hide the focused element |

Users expect the same few keys on every site.

![Four keys or key groups on the left with what each one does on a web page on the right](../images/keyboard-navigation-and-focus-management/keys.png)

*Tab moves between controls and arrows move inside widgets.*

Use a real `button` element and Enter and Space work for free. A clickable `div` gets none of it.

---

## 3. Tab Order and Tabindex

The browser builds the tab order from the DOM and not from the screen.

CSS grid or flex order can move a box on screen while its place in the markup stays put. Keep the visual order and the DOM order the same.

![Four tabindex cases on the left with how each one changes the tab order on the right](../images/keyboard-navigation-and-focus-management/tabindex.png)

*Use zero and minus one and leave positive values alone.*

Use `tabindex="0"` only on a custom widget with a role and key handlers. Use `tabindex="-1"` on a heading or panel you plan to focus from script.

> **Golden Rule**
> 
> Golden Rule: Fix the order in the markup and never with positive tabindex. One positive value forces you to number every control after it.

---

## 4. Visible Focus Styles

A keyboard user with no focus ring is clicking in the dark.

```css
button:focus {
  outline: none;
}

:focus-visible {
  outline: 3px solid #111111;
  outline-offset: 2px;
  box-shadow: 0 0 0 5px #facc15;
}

html {
  scroll-padding-top: 72px;
}
```

The first rule is the classic bug and you should never ship `outline: none` without a replacement. The `:focus-visible` selector shows the ring for keyboard focus and hides it after a mouse click. Give the ring a contrast of at least 3 to 1 against the colours around it. The `scroll-padding-top` rule stops a sticky header covering the focused field.

---

## 5. Skip Links and the Inert Attribute

These two tools shorten the walk and fence off the background.

```html
<a class="skip-link" href="#main">Skip to main content</a>
<header>...</header>
<main id="main" tabindex="-1">...</main>
<div class="page" inert>...</div>
```

The skip link sits first in the DOM and appears on focus. It spares a switch user thirty header links on every page. The `inert` attribute removes a whole subtree from focus and from the accessibility tree. Set it on the page behind an open overlay. Focus traps inside dialogs and returning focus to the trigger get their own treatment in **Accessible Modals, Menus and Tabs**.

---

## 6. Focus in Single Page Apps

A full page load resets focus to the top but a client side route change does not.

![After a route change the app moves focus to the new heading and announces the page title so the next Tab starts at the top of main](../images/keyboard-navigation-and-focus-management/route.png)

*Move focus and announce the change on every route.*

Otherwise focus stays on a link that no longer exists and screen reader users hear nothing. Put `tabindex="-1"` on the new heading and focus it once the content renders. Then set the document title and update a polite live region.

---

## 7. A Real Story: The Auction Site That Jumped Around

A small agri tech firm in Bhusawal in Maharashtra ran a web auction where traders bid on banana lots from nearby farms.

Operations lead Tanushree Wadekar heard from a trader with a wrist injury who bid only by keyboard. Frontend engineer Revati Bhangale owned the lots page and tester Saee Khairnar ran keyboard checks.

> 💡 **Step by Step**
> 
> - Saee unplugged her mouse and pressed Tab on the lots page.
> - Focus went to the chat button at the bottom and then to Bid now before the header.
> - She could not see where focus sat because a reset file removed every outline.
> - Revati deleted the positive tabindex values and added a `:focus-visible` ring.
> - She moved the filter panel first in the markup so focus matched the screen.
> - Tanushree sent the build to the trader and he bid alone the next morning.

![The Bhusawal auction site before and after removing positive tabindex and restoring the focus ring and fixing the filter panel order](../images/keyboard-navigation-and-focus-management/story.png)

*Three keyboard fixes made the lots page usable.*

---

## 8. Computing the Tab Sequence in Node

This Node.js 18 script holds a page in DOM order with tabindex and disabled and hidden flags. It computes the browser tab sequence and flags positive values and backward jumps. Then it simulates a route change.

```js
const elements = [
  { id: "skip", tag: "a", label: "Skip to main content", tabindex: null, pos: { row: 0, col: 0 } },
  { id: "logo", tag: "a", label: "Home", tabindex: null, pos: { row: 1, col: 0 } },
  { id: "nav-lots", tag: "a", label: "Today lots", tabindex: null, pos: { row: 1, col: 1 } },
  { id: "nav-help", tag: "a", label: "Help", tabindex: null, pos: { row: 1, col: 2 } },
  { id: "bid-now", tag: "button", label: "Bid now", tabindex: 2, pos: { row: 4, col: 1 } },
  { id: "title", tag: "h1", label: "Banana lots", tabindex: -1, pos: { row: 2, col: 0 } },
  { id: "search", tag: "input", label: "Search lots", tabindex: null, pos: { row: 3, col: 1 } },
  { id: "filter", tag: "button", label: "Filter by grade", tabindex: null, pos: { row: 3, col: 0 } },
  { id: "card", tag: "div", label: "Lot card", tabindex: 0, pos: { row: 4, col: 0 } },
  { id: "old-bid", tag: "button", label: "Closed bid", tabindex: null, disabled: true, pos: { row: 4, col: 2 } },
  { id: "drawer", tag: "button", label: "Close drawer", tabindex: null, hidden: true, pos: { row: 5, col: 0 } },
  { id: "chat", tag: "button", label: "Chat with us", tabindex: 1, pos: { row: 6, col: 2 } },
  { id: "footer", tag: "a", label: "Contact", tabindex: null, pos: { row: 6, col: 0 } },
];

const nativeFocusable = new Set(["a", "button", "input", "select", "textarea"]);

function inSequence(el) {
  if (el.disabled || el.hidden) return false;
  if (el.tabindex !== null && el.tabindex < 0) return false;
  return el.tabindex !== null || nativeFocusable.has(el.tag);
}

function tabSequence(list) {
  const usable = list.map((el, dom) => ({ el, dom })).filter(({ el }) => inSequence(el));
  const positive = usable.filter(({ el }) => el.tabindex > 0).sort((a, b) => a.el.tabindex - b.el.tabindex || a.dom - b.dom);
  const rest = usable.filter(({ el }) => !(el.tabindex > 0));
  return [...positive, ...rest].map(({ el }) => el);
}

const sequence = tabSequence(elements);

console.log("Tab sequence");
sequence.forEach((el, i) => {
  const ti = el.tabindex === null ? "native" : `tabindex ${el.tabindex}`;
  console.log(`${String(i + 1).padStart(2)}. ${el.id.padEnd(9)} ${el.tag.padEnd(7)} ${ti.padEnd(11)} row ${el.pos.row} col ${el.pos.col}`);
});

console.log("");
console.log("Skipped");
for (const el of elements) {
  if (inSequence(el)) continue;
  const why = el.disabled ? "disabled" : el.hidden ? "hidden" : "tabindex -1";
  console.log(`   ${el.id.padEnd(9)} ${why}`);
}

console.log("");
console.log("Problems");
const problems = [];
for (const el of elements) {
  if (el.tabindex > 0) problems.push(`${el.id} uses positive tabindex ${el.tabindex} and jumps the queue`);
  if (el.tabindex === 0 && !nativeFocusable.has(el.tag)) problems.push(`${el.id} is a ${el.tag} made focusable and needs a role and key handling`);
}
const reading = (el) => el.pos.row * 100 + el.pos.col;
for (let i = 1; i < sequence.length; i++) {
  const from = sequence[i - 1];
  const to = sequence[i];
  if (reading(to) < reading(from)) problems.push(`step ${i + 1} jumps back on screen from ${from.id} to ${to.id}`);
}
problems.forEach((p) => console.log(`   ${p}`));
console.log(`   ${problems.length} problems`);

console.log("");
console.log("Route change to /lots/grade-a");
let active = elements.find((e) => e.id === "bid-now");
console.log(`   before  focus on ${active.id}`);
const target = elements.find((e) => e.tag === "h1");
if (target.tabindex === -1) {
  active = target;
  console.log(`   after   focus on ${active.id} "${active.label}" via tabindex -1`);
  console.log(`   live region says "Banana lots grade A page loaded"`);
}
const next = sequence[sequence.findIndex((el) => elements.indexOf(el) > elements.indexOf(active) && !(el.tabindex > 0))];
console.log(`   next Tab goes to ${next.id}`);
```

Save it as taborder.mjs and run `node taborder.mjs` to see this output.

```plaintext
Tab sequence
 1. chat      button  tabindex 1  row 6 col 2
 2. bid-now   button  tabindex 2  row 4 col 1
 3. skip      a       native      row 0 col 0
 4. logo      a       native      row 1 col 0
 5. nav-lots  a       native      row 1 col 1
 6. nav-help  a       native      row 1 col 2
 7. search    input   native      row 3 col 1
 8. filter    button  native      row 3 col 0
 9. card      div     tabindex 0  row 4 col 0
10. footer    a       native      row 6 col 0

Skipped
   title     tabindex -1
   old-bid   disabled
   drawer    hidden

Problems
   bid-now uses positive tabindex 2 and jumps the queue
   card is a div made focusable and needs a role and key handling
   chat uses positive tabindex 1 and jumps the queue
   step 2 jumps back on screen from chat to bid-now
   step 3 jumps back on screen from bid-now to skip
   step 8 jumps back on screen from search to filter
   6 problems

Route change to /lots/grade-a
   before  focus on bid-now
   after   focus on title "Banana lots" via tabindex -1
   live region says "Banana lots grade A page loaded"
   next Tab goes to search
```

The two positive values grab steps one and two. The filter button sits left of search on screen but comes after it in the DOM. After the route change the next Tab lands on search because focus starts from the heading.

---

## 9. Testing with the Keyboard

The fastest audit costs nothing.

1. Unplug the mouse or push it out of reach.
2. Press Tab through the whole page and watch the ring at every stop.
3. Open every menu and overlay and close each one with Escape.

---

## 10. Common Mistakes

These show up in almost every first keyboard audit.

- **Removing outlines with no replacement.** Keyboard users lose their place.
- **Positive tabindex values.** Focus jumps across the page.
- **CSS order that differs from DOM order.** Focus moves against the eye.
- **Leaving focus behind on route change.** Users never learn the page changed.

---

## 11. Interview Questions

Expect these when a design round asks about accessibility.

| Question | Short Answer |
|---|---|
| What decides the tab order? | DOM order plus any positive tabindex which goes first. |
| Tabindex zero versus minus one? | Zero joins the Tab order and minus one allows script focus only. |
| Why avoid positive tabindex? | It breaks the natural order and is hard to maintain. |
| How do you style focus well? | Use focus visible with a ring of at least 3 to 1 contrast. |
| What should happen on route change? | Focus moves to the new heading and the change is announced. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Every function must work with the keyboard and without traps.
- Tab order follows the DOM so match it to the visual order.
- Use zero and minus one for tabindex and never positive values.
- Style focus visible and never drop the outline without a replacement.
- Add a skip link and use inert behind overlays.
- Move focus to the new heading after a route change.

The next lesson is **Accessible Forms and Error Messages**.
