# Accessible Modals, Menus and Tabs

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/accessible-modals-menus-and-tabs

**Accessible Forms and Error Messages** helped people fill a page. Real apps also pop dialogs over the page and hide links inside menus and stack panels behind tabs. Each of these widgets carries a keyboard promise that users expect to work the same on every site.

![Four common widgets on the left with the keyboard behaviour each one promises on the right](../images/accessible-modals-menus-and-tabs/overview.png)

*Each widget has a fixed keyboard contract that users already know.*

We start with the reference that defines these contracts. Then we build modal dialogs and menus and tabs. We close with a Node script that runs a roving tabindex and a focus trap key by key.

---

## 1. Understanding the Terms

These words come up in every widget review.

- **APG:** The WAI ARIA Authoring Practices Guide with patterns and keyboard rules for common widgets.
- **Modal dialog:** A window over the page that blocks the page until it closes.
- **Focus trap:** Code that keeps Tab cycling inside one region.
- **Disclosure:** A button that shows or hides a block of content.
- **Roving tabindex:** Only one item in a group sits in the Tab order and arrows move between items.

> 💡 **Think of It Like This**
> 
> Think about buying a gold chain at a family jewellery shop in a small town.
> 
> The salesman puts one tray on the glass at a time. You say next or previous and he slides the next tray along. For the costly wedding set he takes you into a small room with a mirror and shuts the door. Inside you only look at those few pieces. When you say done he walks you back to the same stool at the counter.
> 
> **The trays are tabs and only one is ever on the glass. The small room is a modal dialog. Walking you back to your stool is returning focus.**

---

## 2. The APG as Your Reference

Do not invent keyboard behaviour for a widget.

The APG lists each pattern with its roles and states and the exact keys it must support. Screen reader users learn these patterns once and expect them everywhere.

> **Golden Rule**
> 
> Golden Rule: No ARIA is better than bad ARIA. A wrong role makes a screen reader promise keys your widget does not support.

---

## 3. Modal Dialogs

The native `dialog` element now does most of the work.

```html
<button id="pick" onclick="seats.showModal()">Pick seat</button>

<dialog id="seats" aria-labelledby="seats-title">
  <h2 id="seats-title">Choose your seat</h2>
  <button onclick="seats.close()">Close</button>
  <button>Confirm</button>
</dialog>
```

Calling `showModal()` makes the rest of the page inert and draws a backdrop. Escape closes it and focus goes back to the trigger in current browsers. A custom dialog needs `role="dialog"` with `aria-modal="true"` and `aria-labelledby` pointing at its heading. Then you build every behaviour below by hand.

![The dialog lifecycle from trigger press to focus moving inside and wrapping and then going back to the trigger](../images/accessible-modals-menus-and-tabs/dialog.png)

*Focus goes in on open and stays inside and comes back on close.*

Send focus to the first control or to the heading of a long dialog. Wrap Tab from the last control to the first and Shift Tab the other way. Lock background scroll with `overflow: hidden` on the body. The `inert` attribute came in **Keyboard Navigation and Focus Management** and a custom dialog sets it on the page behind.

---

## 4. Menus and Disclosures

Most site navigation is not a menu in the ARIA sense.

![A navigation disclosure compared with an application menu across four rows](../images/accessible-modals-menus-and-tabs/menus.png)

*Use a disclosure for links and save the menu role for app actions.*

A disclosure is a button with `aria-expanded` that shows a plain list of links. The `role="menu"` pattern copies desktop app menus. It turns off the reading of links and promises arrow keys. Use it only for action lists like a file menu in an editor.

A menu button follows these keys.

| Key | Expected behaviour |
|---|---|
| Enter or Space or Down arrow | Opens the menu and focuses the first item |
| Up arrow on the button | Opens the menu and focuses the last item |
| Down and Up arrows | Move between items and wrap at the ends |
| A letter key | Typeahead jumps to the next item with that letter |
| Escape | Closes the menu and returns focus to the button |

---

## 5. Tabs and Roving Tabindex

Tabs use three roles and a single tab stop.

```html
<div role="tablist" aria-label="Bus type">
  <button role="tab" id="t1" aria-selected="true" aria-controls="p1" tabindex="0">Seater</button>
  <button role="tab" id="t2" aria-selected="false" aria-controls="p2" tabindex="-1">Sleeper</button>
</div>
<div role="tabpanel" id="p1" aria-labelledby="t1">...</div>
```

Only the selected tab gets `tabindex="0"` and the rest get minus one. That is roving tabindex. A list of twelve tabs costs the user one Tab press and not twelve.

![Four keys used on a tablist on the left with what each one does on the right](../images/accessible-modals-menus-and-tabs/tabkeys.png)

*Tab enters and leaves the list while arrows move inside it.*

With automatic activation an arrow press selects the tab and shows its panel. Pick that when panels are already loaded. With manual activation arrows only move focus and Enter or Space selects. Pick it when each panel fetches data.

---

## 6. Use a Tested Headless Library

Writing these widgets by hand is slow and easy to get wrong.

Radix and React Aria and Headless UI ship tested dialogs and menus and tabs with no styles attached. They handle focus traps and typeahead across browsers and screen readers. We met the idea in **Compound and Headless Components**.

---

## 7. A Real Story: The Bus Site That Lost Its Seat

A small bus booking startup in Karimganj in Assam sold seats on night buses to Silchar and Guwahati.

Product lead Sanchita Mazumder heard from a blind college student who could not finish a booking. Frontend engineer Chiranjib Laskar owned the search page and tester Mrinmoy Bhowmik ran screen reader checks.

> 💡 **Step by Step**
> 
> - Mrinmoy opened the seat picker and pressed Tab five times.
> - Focus slipped out of the dialog onto bus cards hidden behind the backdrop.
> - The top menu used the menu role so his screen reader stopped reading its links.
> - Chiranjib moved the seat picker to a native dialog that sends focus back to Pick seat.
> - He turned the top menu into a disclosure and gave the bus type tabs roving tabindex.
> - Sanchita saw the student book a seat to Guwahati the same week.

![The Karimganj bus site before and after fixing the seat dialog and the top menu and the bus type tabs](../images/accessible-modals-menus-and-tabs/story.png)

*Three widget fixes let a blind student book alone.*

---

## 8. Simulating Tabs and a Focus Trap in Node

This Node.js 18 script runs two small state machines. The first moves a roving tabindex across four tabs. The second traps focus in a dialog and sends it back on Escape.

```js
const tabs = ["Seater", "Sleeper", "AC Sleeper", "Volvo"];

function tabState(active) {
  return tabs.map((name, i) => ({
    name,
    tabindex: i === active ? 0 : -1,
    selected: i === active,
  }));
}

function nextTab(active, key) {
  const last = tabs.length - 1;
  if (key === "ArrowRight") return active === last ? 0 : active + 1;
  if (key === "ArrowLeft") return active === 0 ? last : active - 1;
  if (key === "Home") return 0;
  if (key === "End") return last;
  return active;
}

function printTabs(label, active) {
  const row = tabState(active)
    .map((t) => `${t.name}[${t.tabindex}${t.selected ? " sel" : ""}]`)
    .join("  ");
  console.log(`${label.padEnd(11)} ${row}`);
}

console.log("Tabs with roving tabindex");
let active = 0;
printTabs("start", active);
for (const key of ["ArrowRight", "ArrowRight", "End", "Home", "ArrowLeft"]) {
  active = nextTab(active, key);
  printTabs(key, active);
}
console.log(`Tab stops in the tablist: ${tabState(active).filter((t) => t.tabindex === 0).length}`);

console.log("");
console.log("Modal focus trap");

const page = { focused: "Pick seat button", scrollLocked: false, backgroundInert: false };
const dialog = ["Close button", "Seat 14 checkbox", "Seat 15 checkbox", "Confirm button"];
let trigger = null;
let index = -1;
let open = false;

function openDialog() {
  trigger = page.focused;
  open = true;
  index = 0;
  page.focused = dialog[index];
  page.scrollLocked = true;
  page.backgroundInert = true;
  console.log(`open        focus ${page.focused}  trigger saved ${trigger}`);
  console.log(`            scroll locked ${page.scrollLocked}  background inert ${page.backgroundInert}`);
}

function press(key) {
  if (!open) return;
  if (key === "Escape") {
    open = false;
    page.focused = trigger;
    page.scrollLocked = false;
    page.backgroundInert = false;
    console.log(`${key.padEnd(11)} dialog closed  focus back to ${page.focused}`);
    return;
  }
  const last = dialog.length - 1;
  let note = "";
  if (key === "Tab") {
    if (index === last) note = "  wrapped to first";
    index = index === last ? 0 : index + 1;
  }
  if (key === "Shift Tab") {
    if (index === 0) note = "  wrapped to last";
    index = index === 0 ? last : index - 1;
  }
  page.focused = dialog[index];
  console.log(`${key.padEnd(11)} focus ${page.focused}${note}`);
}

openDialog();
for (const key of ["Tab", "Tab", "Tab", "Tab", "Shift Tab", "Shift Tab", "Escape"]) press(key);
console.log(`final       focus ${page.focused}  scroll locked ${page.scrollLocked}`);
```

Save it as widgets.mjs and run `node widgets.mjs` to see this output.

```plaintext
Tabs with roving tabindex
start       Seater[0 sel]  Sleeper[-1]  AC Sleeper[-1]  Volvo[-1]
ArrowRight  Seater[-1]  Sleeper[0 sel]  AC Sleeper[-1]  Volvo[-1]
ArrowRight  Seater[-1]  Sleeper[-1]  AC Sleeper[0 sel]  Volvo[-1]
End         Seater[-1]  Sleeper[-1]  AC Sleeper[-1]  Volvo[0 sel]
Home        Seater[0 sel]  Sleeper[-1]  AC Sleeper[-1]  Volvo[-1]
ArrowLeft   Seater[-1]  Sleeper[-1]  AC Sleeper[-1]  Volvo[0 sel]
Tab stops in the tablist: 1

Modal focus trap
open        focus Close button  trigger saved Pick seat button
            scroll locked true  background inert true
Tab         focus Seat 14 checkbox
Tab         focus Seat 15 checkbox
Tab         focus Confirm button
Tab         focus Close button  wrapped to first
Shift Tab   focus Confirm button  wrapped to last
Shift Tab   focus Seat 15 checkbox
Escape      dialog closed  focus back to Pick seat button
final       focus Pick seat button  scroll locked false
```

Exactly one tab holds tabindex zero after every key. Left arrow from the first tab wraps to Volvo. Inside the dialog Tab wraps to Close and Shift Tab wraps to Confirm. Escape puts focus back on Pick seat.

---

## 9. Common Mistakes

These show up in most widget audits.

- **Menu role on site navigation.** Links stop behaving like links.
- **Not returning focus on close.** Focus drops to the top of the page.
- **Every tab in the Tab order.** Users press Tab many times to reach the panel.
- **A dialog with no name.** The screen reader announces only dialog.

---

## 10. Interview Questions

Expect these when a design round includes overlays or tabbed screens.

| Question | Short Answer |
|---|---|
| What does showModal give you? | Inert background and Escape to close and a backdrop. |
| Where does focus go after a dialog closes? | Back to the element that opened it. |
| Menu role or disclosure for site navigation? | A disclosure button with plain links. |
| What is roving tabindex? | One item has tabindex zero and arrows move it. |
| Automatic or manual tab activation? | Automatic for loaded panels and manual for slow ones. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Follow the APG for roles and keys and never invent your own.
- Prefer the native dialog with showModal and name it with a heading.
- Move focus in and trap Tab and close on Escape and go back to the trigger.
- Use a disclosure for navigation and the menu role only for app actions.
- Tabs get one tab stop with arrows and Home and End.
- Reach for Radix or React Aria or Headless UI before writing your own.

The next lesson is **Live Regions for Dynamic Content**.
