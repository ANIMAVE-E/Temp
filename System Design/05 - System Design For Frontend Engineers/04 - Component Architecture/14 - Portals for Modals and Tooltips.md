# Portals for Modals and Tooltips

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/portals-for-modals-and-tooltips

Modals and tooltips and dropdown menus share one problem. They must appear above everything else on the page. The component that opens them usually sits deep inside cards and scroll areas and animated containers. Any of those parents can clip the overlay or trap it under another part of the page. A **portal** solves that problem. It renders a component's output into a different DOM node such as one at the end of body while the component stays in its usual place in the React tree.

![ListingPage shows the car grid. CarCard owns the open state and TestDriveModal sits under it in the React tree. Through createPortal the modal's DOM goes to a node at the end of body](../images/portals-for-modals-and-tooltips/overview.png)

*The modal belongs to the card in React. Its DOM lives at the end of body.*

This lesson explains why overlays get trapped and how a portal frees them. It covers what stays the same inside a portal and how to build an accessible modal and tooltip on top of one. It also looks at the native dialog element and the Popover API. You will read how a used car marketplace in Chhatrapati Sambhajinagar shipped a test drive form that opened squeezed into a single card. A demo then models the clipping and the layers and the click bug from that story.

---

## 1. Understanding Portals

These words come up whenever a team builds overlays.

- **Overlay:** Any UI that floats above the page such as a modal or a tooltip or a dropdown menu or a toast.
- **Portal:** A way to render children into a DOM node outside the parent component's DOM.
- **Portal root:** The DOM node that receives portal content. Often a div at the end of body.
- **Stacking context:** A group of elements that is layered as one unit. A z-index only competes with others inside the same group.
- **Containing block:** The box an element is positioned and sized against. For position fixed it is normally the viewport.
- **Top layer:** A browser layer above the whole page. A dialog opened with showModal and an open popover are drawn there.

> 💡 **Think of It Like This**
> 
> Think about a mobile repair shop deep inside a narrow lane of the old city. A poster on its own wall is hidden by parked scooters and the awning of the shop next door. So the owner rents a hoarding at the main crossing where everyone can see it.
> 
> The hoarding stands far from the shop but it is still the shop's ad. It shows the shop's own prices and offers. Anyone who calls the number on it reaches the shop counter and not the company that owns the hoarding.
> 
> **The hoarding is a portal. The poster hidden by scooters is a modal clipped by its parent. The shop's prices on the hoarding are context that still reaches portal content. A call that rings the shop is an event that bubbles back to the component that rendered the portal.**

---

## 2. Why Overlays Get Trapped

An overlay rendered inside a card inherits every limit of that card. Three CSS rules cause most of the trouble.

![overflow hidden for round corners cuts the modal at the card edges. A transform for a hover lift makes position fixed follow the card. A stacking context below the header means even z-index 9999 still paints underneath](../images/portals-for-modals-and-tooltips/traps.png)

*Each parent rule traps the overlay in a different way.*

| CSS on an Ancestor | Effect on an Overlay Inside It |
|---|---|
| overflow hidden or auto | Clips the overlay to the ancestor's box when the overlay is positioned inside it |
| overflow x set to auto | The y direction can no longer be visible so a tooltip above the item is clipped too |
| transform or filter | Becomes the containing block for position fixed so a fixed modal sizes to the card |
| opacity below 1 or a transform or position with a z-index | Starts a new stacking context so inner z-index values only compete inside it |

Raising the z-index again cannot fix any of these. The overlay has to leave the parent in the DOM.

---

## 3. How a Portal Works

React provides `createPortal` in react-dom. It takes the content and the DOM node to put it in.

```js
function TestDriveModal({ car, onClose }) {
  const [container, setContainer] = useState(null);
  useEffect(() => setContainer(document.getElementById("portal-root")), []);
  if (!container) return null;

  return createPortal(
    <div className="backdrop">
      <div role="dialog" aria-modal="true" aria-labelledby="td-title" className="modal">
        <h2 id="td-title">Book a test drive for {car.name}</h2>
        <TestDriveForm car={car} onDone={onClose} />
      </div>
    </div>,
    container
  );
}
```

The container is looked up after the component mounts. On the server there is no document. Rendering the portal only in the browser keeps server rendering and hydration simple.

Only the DOM position changes. Everything else behaves as if the modal still sat inside CarCard.

- **What Moves**: The DOM nodes. CSS from the card no longer clips or traps the overlay. Page styles and the portal root's own styles now apply instead.
- **What Stays**: The React tree. Props and state and context still flow from CarCard. Events from inside the portal bubble up through CarCard and its parents in React even though the DOM parents are different.

That last point surprises people. A click handler on the card receives clicks from inside its portal modal. Code that checks the DOM with `contains` sees the opposite. To the DOM the modal is not inside the card at all.

![The React parents of a tap on a time slot are the SlotOption row then the SlotMenu portal then the TestDriveModal dialog then the CarCard with the button. The DOM parents are the li slot option then the ul slot menu then the div portal root then the body element](../images/portals-for-modals-and-tooltips/trees.png)

*React sees the modal as a parent of the tap. The DOM does not.*

---

## 4. Building an Accessible Modal

A portal only moves the modal. It does nothing for keyboard and screen reader users. The WAI ARIA dialog pattern lists what a modal owes them.

1. Give the dialog role dialog and aria-modal true and a label from its title.
2. Move focus inside when it opens. The first field or the title is a good target.
3. Keep Tab and Shift Tab cycling inside the dialog.
4. Close it on Escape and through a visible close button.
5. Return focus to the button that opened it when it closes.
6. Make the page behind it unreachable. The `inert` attribute on the main app container does exactly that.

Browsers now offer native help. A dialog opened with `showModal` is drawn in the top layer above every z-index. The rest of the page becomes inert and Escape closes it. The Popover API puts lighter overlays such as menus and tips in the top layer too. An auto popover closes on Escape or on a click outside it. Both work in all major browsers and the Popover API reached all of them in 2024.

```html
<dialog id="test-drive" aria-labelledby="td-title">
  <h2 id="td-title">Book a test drive</h2>
  <form method="dialog"><button>Close</button></form>
</dialog>

<button type="button" popovertarget="emi-help">EMI details</button>
<div id="emi-help" popover>About 14,200 a month for 36 months</div>
```

Native elements remove most of the z-index work. Design systems still often use portals because they give full control over animation and nesting and older browser support.

---

## 5. Tooltips and Floating Menus

A tooltip in a portal has lost its parent so it must work out its own position.

![Measure the trigger with its rectangle. If there is room above place the tooltip above or else flip it below. Keep it inside the viewport edges. Measure again on scroll and resize](../images/portals-for-modals-and-tooltips/tooltip.png)

*Position from the trigger and flip when there is no room.*

- **Measure.** Read the trigger's rectangle with getBoundingClientRect and place the tooltip from it.
- **Flip and shift.** Move it below when there is no room above and keep it inside the screen edges. Floating UI is a popular library for this maths.
- **Show on hover and focus.** Keyboard users must see it too. Escape should hide it.
- **Link it to the trigger.** Give it role tooltip and point the trigger's aria-describedby at its id.
- **Let people read it.** WCAG asks that content shown on hover or focus can be dismissed and hovered and stays until the user moves away.

Closing a menu on an outside click needs care with portals. A dropdown inside a modal is often a portal of its own. A `contains` check on the modal's DOM node calls a tap on that dropdown outside. Mark taps through React's own bubbling instead because it does pass through nested portals.

```js
function useCloseOnOutsidePress(onClose) {
  const pressedInside = useRef(false);
  useEffect(() => {
    function onDocumentPress() {
      if (!pressedInside.current) onClose();
      pressedInside.current = false;
    }
    document.addEventListener("pointerdown", onDocumentPress);
    return () => document.removeEventListener("pointerdown", onDocumentPress);
  }, [onClose]);
  return { onPointerDownCapture: () => { pressedInside.current = true; } };
}
```

> **Golden Rule**
> 
> Move overlays out of their parents in the DOM and keep them inside their owners in React. Then give every overlay its keyboard and focus rules before anyone ships it.

---

## 6. A Real Story: The Test Drive Form Inside a Car Photo

Chhatrapati Sambhajinagar is the largest city in the Marathwada region of Maharashtra and many people still call it Aurangabad. A used car marketplace there lists cars from dealers across Marathwada. Buyers browse a grid of car cards and book a test drive from the card itself.

Each card had rounded photo corners through overflow hidden and lifted slightly on hover through a transform. Developer Siddhesh Deshpande rendered the Book a test drive modal inside the card with position fixed. When a buyer clicked the button the card was in its hover state. The transform made the card the containing block so the modal sized itself to the card. Overflow hidden then cut it at the card edges. Buyers saw half a form squeezed into the card.

Siddhesh raised the modal's z-index to 9999. It now slid under the sticky header because the card's transform had started its own stacking context. In the Similar cars carousel the EMI tooltips were cut off as well. The carousel used horizontal scrolling and that clipped anything poking above it.

Frontend lead Rutuja Kale moved every overlay into a portal. Testing then found one more bug. The time slot dropdown inside the modal was a portal of its own. Picking a slot closed the whole modal because the outside click check used the DOM.

> 💡 **Step by Step**
> 
> - She added one portal root div at the end of body for modals and menus and tooltips.
> - TestDriveModal rendered through createPortal and still read the buyer's city from context.
> - Focus moved to the first field on open and returned to the Book button on close. Escape closed it and the app behind it became inert.
> - Tooltips measured their trigger and flipped below when there was no room above. They measured again on scroll and resize.
> - The outside click check moved to a flag set by React's own event bubbling.
> - Overlay layers got a short z-index scale for the header and menus and modals and toasts.

The form opened full size in the middle of the screen above the header. The EMI tooltips showed in full inside the carousel. Picking a time slot no longer closed the modal.

---

## 7. Overlays in JavaScript

This demo models the browser rules from the story with plain objects. It does not use a real DOM. It checks how much of the modal is visible inside the card and through a portal. It compares which layer wins over the header. It replays the time slot tap with both outside click checks and places a tooltip near three different edges.

The code needs Node.js 18 or newer and uses no packages.

```js
const VIEWPORT = { x: 0, y: 0, w: 1280, h: 800 };

function el(name, props = {}, children = []) {
  const node = { name, ...props, children, parent: null };
  for (const c of children) c.parent = node;
  return node;
}

function intersect(a, b) {
  const x = Math.max(a.x, b.x);
  const y = Math.max(a.y, b.y);
  const w = Math.min(a.x + a.w, b.x + b.w) - x;
  const h = Math.min(a.y + a.h, b.y + b.h) - y;
  return { x, y, w: Math.max(0, w), h: Math.max(0, h) };
}

function containingBlock(node) {
  for (let p = node.parent; p; p = p.parent) if (p.transform) return p;
  return null;
}

function placeFixed(modal) {
  const cb = containingBlock(modal);
  const box = cb ? cb.rect : VIEWPORT;
  const rect = { x: box.x + (box.w - modal.w) / 2, y: box.y + (box.h - modal.h) / 2, w: modal.w, h: modal.h };
  let visible = intersect(rect, VIEWPORT);
  if (cb) {
    for (let p = modal.parent; p; p = p.parent) {
      if (p.overflow === "hidden") visible = intersect(visible, p.rect);
      if (p === cb) break;
    }
  }
  return { cb: cb ? cb.name : "viewport", visible };
}

const makesLayer = (n) => Boolean(n.transform) || n.position === "fixed" || n.position === "sticky" || (n.position === "relative" && n.z !== undefined);

function layerOf(node) {
  const chain = [];
  for (let p = node; p.parent; p = p.parent) chain.unshift(p);
  const outer = chain.find(makesLayer);
  return { by: outer.name, z: outer.z ?? 0 };
}

const header = el("Header", { position: "sticky", z: 20 });
const modalInCard = el("TestDriveModal", { position: "fixed", z: 9999, w: 480, h: 520 });
const card = el("CarCard", { rect: { x: 40, y: 260, w: 300, h: 380 }, overflow: "hidden", transform: "translateY(-4px)" }, [modalInCard]);
const grid = el("ListingGrid", { rect: { x: 0, y: 200, w: 1280, h: 1400 } }, [card]);
const modalInPortal = el("TestDriveModal", { position: "fixed", z: 30, w: 480, h: 520 });
const portalRoot = el("portal-root", {}, [modalInPortal]);
el("body", { rect: VIEWPORT }, [header, grid, portalRoot]);

console.log("1. Book a test drive modal with position fixed");
for (const [label, modal] of [["Rendered inside the card ", modalInCard], ["Rendered through a portal", modalInPortal]]) {
  const r = placeFixed(modal);
  console.log(`   ${label}  containing block ${r.cb.padEnd(9)} visible ${r.visible.w} x ${r.visible.h} of ${modal.w} x ${modal.h}`);
}

console.log(`\n2. Which one paints over the sticky header with z-index ${header.z}`);
for (const [label, modal] of [["Modal z-index 9999 inside the card", modalInCard], ["Modal z-index 30 in the portal root", modalInPortal]]) {
  const layer = layerOf(modal);
  const top = layer.z > layerOf(header).z ? "over the header" : "under the header";
  console.log(`   ${label.padEnd(36)} layer set by ${layer.by.padEnd(15)} at z ${String(layer.z).padEnd(3)}  ${top}`);
}

const domPath = ["li.slot-option", "ul.slot-menu", "div#portal-root", "body"];
const reactPath = ["SlotOption", "SlotMenu", "TestDriveModal", "CarCard", "ListingPage"];
console.log("\n3. Tapping a time slot in a menu that is its own portal inside the modal");
console.log(`   DOM parents of the tap      ${domPath.join(" > ")}`);
console.log(`   React parents of the tap    ${reactPath.join(" > ")}`);
const domInside = domPath.includes("div.modal");
const reactInside = reactPath.includes("TestDriveModal");
console.log(`   Check with modal.contains   ${domInside ? "inside so the modal stays open" : "outside so the modal closes"}`);
console.log(`   Check with React bubbling   ${reactInside ? "inside so the modal stays open" : "outside so the modal closes"}`);

function placeTooltip(trigger, tip, gap = 8) {
  const above = trigger.y - gap - tip.h;
  const side = above >= 0 ? "above" : "below";
  const y = side === "above" ? above : trigger.y + trigger.h + gap;
  const x = Math.min(Math.max(trigger.x + trigger.w / 2 - tip.w / 2, 8), VIEWPORT.w - tip.w - 8);
  return { side, x, y };
}

console.log("\n4. EMI tooltip of 240 x 64 placed from the trigger's rectangle");
const TRIGGERS = [
  ["Chip in the middle", { x: 600, y: 420, w: 90, h: 28 }],
  ["Chip under the header", { x: 600, y: 70, w: 90, h: 28 }],
  ["Chip at the right edge", { x: 1210, y: 420, w: 60, h: 28 }],
];
for (const [label, trigger] of TRIGGERS) {
  const t = placeTooltip(trigger, { w: 240, h: 64 });
  console.log(`   ${label.padEnd(24)} ${t.side.padEnd(6)} at x ${String(t.x).padStart(4)}  y ${String(t.y).padStart(3)}`);
}
```

Save the file as portals_demo.mjs and run `node portals_demo.mjs` in a terminal.

```plaintext
1. Book a test drive modal with position fixed
   Rendered inside the card   containing block CarCard   visible 300 x 380 of 480 x 520
   Rendered through a portal  containing block viewport  visible 480 x 520 of 480 x 520

2. Which one paints over the sticky header with z-index 20
   Modal z-index 9999 inside the card   layer set by CarCard         at z 0    under the header
   Modal z-index 30 in the portal root  layer set by TestDriveModal  at z 30   over the header

3. Tapping a time slot in a menu that is its own portal inside the modal
   DOM parents of the tap      li.slot-option > ul.slot-menu > div#portal-root > body
   React parents of the tap    SlotOption > SlotMenu > TestDriveModal > CarCard > ListingPage
   Check with modal.contains   outside so the modal closes
   Check with React bubbling   inside so the modal stays open

4. EMI tooltip of 240 x 64 placed from the trigger's rectangle
   Chip in the middle       above  at x  525  y 348
   Chip under the header    below  at x  525  y 106
   Chip at the right edge   above  at x 1032  y 348
```

Here is what each part of the code does.

1. **containingBlock.** Walks up the parents and returns the first one with a transform. With none the viewport is used.
2. **placeFixed.** Centres the modal in its containing block and clips it by any overflow hidden parent on the way.
3. **layerOf.** Finds the outermost parent that starts a stacking context. Its z-index decides the layer.
4. **domPath and reactPath.** The two chains of parents for a tap on a time slot.
5. **placeTooltip.** Puts the tooltip above the trigger or flips it below and keeps it inside the screen.

Inside the card only 300 by 380 of the 480 by 520 modal is visible. Through the portal all of it is. The z-index 9999 modal loses to the header because the card set its layer at 0. The portal modal wins with only 30. The DOM check calls the slot tap outside while React bubbling calls it inside. The last block shows one flip below and one shift away from the right edge.

Try these changes yourself.

1. Remove the transform from the card and see the modal escape the card even without a portal.
2. Give the header a z-index of 40 and find the smallest modal z-index that still wins.
3. Add a left edge trigger at x 4 and check that the tooltip stays on screen.

---

## 8. Common Mistakes

These mistakes show up in almost every first attempt at overlays.

- Fighting clipping with ever larger z-index values.
- Rendering a fixed modal inside a parent that has a transform.
- Moving a modal into a portal and forgetting focus and Escape and inert.
- Closing menus on outside clicks with a DOM contains check across nested portals.
- Calling document during server rendering to find the portal root.
- Tooltips that appear on hover but never on keyboard focus.

---

## 9. Interview Questions

These questions check whether you can build overlays that work everywhere.

| Question | Short Answer |
|---|---|
| What is a portal? | A way to render a component's output into another DOM node while it stays in the same place in the React tree. |
| Why does a modal need a portal? | Parents with overflow or transform or their own stacking context can clip it or trap it under other content. |
| Does context work inside a portal? | Yes. The portal is still part of the React tree so props and state and context flow as usual. |
| How do events bubble from a portal? | Through the React parents and not the DOM parents. |
| What must an accessible modal do? | Label itself and move focus inside and trap Tab and close on Escape and return focus and make the page behind inert. |
| How do you position a tooltip in a portal? | Measure the trigger and place the tooltip from it. Flip and shift it to stay on screen and update on scroll and resize. |
| What do native dialog and popover give you? | They render in the top layer above every z-index. A modal dialog also makes the rest of the page inert and closes on Escape. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Overflow and transforms and stacking contexts trap overlays inside their parents.
- A portal moves the DOM output to another node and keeps the React tree.
- Context still flows and events bubble through React parents.
- A modal needs a label and focus moves and Escape and an inert background.
- Tooltips measure their trigger and flip and shift to stay on screen.
- Native dialog and popover use the top layer and save a lot of z-index work.

The next lesson **Building Reusable Form Components** shows how to design inputs and fields and validation that every form in an app can share.
