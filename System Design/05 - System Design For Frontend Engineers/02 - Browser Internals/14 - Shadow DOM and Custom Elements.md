# Shadow DOM and Custom Elements

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/shadow-dom-and-custom-elements

Most components only exist inside the framework that built them. A React button cannot be dropped into an Angular page or a WordPress site. The browser has its own component model that works everywhere. **Custom elements** let you define a new HTML tag with its own behaviour. **Shadow DOM** gives that tag a private tree of markup and styles that the page's CSS cannot reach and that never leaks out. Together they are called web components. They matter most when your component must live inside pages you do not control.

![A hotel page with its own theme CSS contains a stay-booking custom element. The element has a shadow root attached. Inside it are private styles and private markup with a form and buttons and a slot for content the page passes in. Page rules stop at the shadow root](../images/shadow-dom-and-custom-elements/overview.png)

*The page sees one tag and nothing behind it.*

This lesson explains how to define a custom element and when its lifecycle callbacks run. It shows what crosses the shadow boundary and how events are retargeted on the way out. It also covers the gaps that need a plan. You will read how a booking widget used by hotels in Udaipur stopped breaking on every new website. A demo then models how an event travels out of a shadow root.

---

## 1. Understanding Web Components

These words come up whenever people talk about browser native components.

- **Custom element:** A tag you define yourself backed by a JavaScript class that extends HTMLElement. Its name must contain a hyphen.
- **Shadow DOM:** A hidden DOM tree attached to an element. Its markup and styles are scoped to it.
- **Shadow root:** The top node of that hidden tree.
- **Host:** The element the shadow root is attached to. The page sees only the host.
- **Light DOM:** The normal children that the page puts inside the host.
- **Slot:** A placeholder in the shadow tree where light DOM children are shown.
- **Part:** An inner element the component exposes so the page may style it.

> 💡 **Think of It Like This**
> 
> Walk into a large electronics store and you will often find a phone brand's own corner inside it. The brand brings its own counters and lights and posters. The store's yellow price boards stop at the edge of that corner. The brand's blue signs never spread to the TV aisle.
> 
> Some things still pass through. The store's air conditioning and music reach inside the corner. The brand also agrees to a few things the store may set such as the colour of the festival sale stickers.
> 
> When a customer buys a phone there the store's billing system records a sale from the brand corner. It does not record which salesperson inside the corner helped.
> 
> **The brand corner is a custom element with a shadow root. The edge of the corner is the shadow boundary. Air conditioning and music are inherited styles. The sale stickers are the variables and parts a component exposes. The bill naming only the corner is event retargeting.**

---

## 2. Defining a Custom Element

A custom element is a class plus one call to register its tag name.

```js
const sheet = new CSSStyleSheet();
sheet.replaceSync(`
  :host { display: block; border: 1px solid var(--stay-border, #d4d4d4); padding: 16px; }
  button { background: var(--stay-accent, #0f766e); color: white; width: auto; }
  ::slotted([slot="title"]) { font-weight: 700; }
`);

class StayBooking extends HTMLElement {
  static observedAttributes = ["hotel-id"];

  constructor() {
    super();
    const root = this.attachShadow({ mode: "open" });
    root.adoptedStyleSheets = [sheet];
    root.innerHTML = `
      <slot name="title"><strong>Book your stay</strong></slot>
      <form>
        <input type="date" name="checkIn" required />
        <input type="number" name="nights" min="1" value="1" />
        <button part="book-button">Check rooms</button>
      </form>`;
    root.querySelector("form").addEventListener("submit", (event) => {
      event.preventDefault();
      const data = new FormData(event.target);
      event.target.dispatchEvent(new CustomEvent("booking-request", {
        bubbles: true,
        composed: true,
        detail: { hotelId: this.getAttribute("hotel-id"), checkIn: data.get("checkIn"), nights: Number(data.get("nights")) },
      }));
    });
  }

  connectedCallback() {
    this.loadRates();
  }

  disconnectedCallback() {
    this.controller?.abort();
  }

  attributeChangedCallback(name, oldValue, newValue) {
    if (oldValue !== null && oldValue !== newValue) this.loadRates();
  }

  loadRates() {
    this.controller?.abort();
    this.controller = new AbortController();
    fetch(`/api/rates?hotel=${this.getAttribute("hotel-id")}`, { signal: this.controller.signal });
  }
}

customElements.define("stay-booking", StayBooking);
```

The page then uses it like any other tag.

```html
<stay-booking hotel-id="lake-palace-12">
  <span slot="title">Lake view rooms from ₹4,200</span>
</stay-booking>
```

![The parser meets an unknown stay-booking tag. It waits as an undefined element until define runs. Then the constructor attaches the shadow root. connectedCallback starts fetches and timers and disconnectedCallback aborts and cleans up. attributeChangedCallback runs whenever an observed attribute changes](../images/shadow-dom-and-custom-elements/lifecycle.png)

*Set up in the constructor. Start work when connected. Clean up when removed.*

- **constructor:** Call super first. Attaching a shadow root here is fine. Do not add attributes or children to the host itself.
- **connectedCallback:** Runs each time the element is inserted into the document. Start fetches and timers here.
- **disconnectedCallback:** Runs when it is removed. Abort requests and remove global listeners here.
- **attributeChangedCallback:** Runs for attributes listed in observedAttributes. Attributes are always strings so pass objects as properties instead.

Tags in the HTML before `define` runs are upgraded later. The CSS selector `stay-booking:not(:defined)` lets you reserve space for them so nothing jumps when the script arrives.

---

## 3. Shadow DOM and Style Scoping

`attachShadow` creates the private tree. In open mode the page can still reach it through `element.shadowRoot`. In closed mode that property hides the tree from page code.

![Crossing the boundary are inherited properties like color and font and CSS variables and page rules that use part on exposed parts and composed events going out. Stopped at the boundary are page selectors such as button or btn and shadow styles leaking out and ids used by labels and aria references and querySelector calls made from the page](../images/shadow-dom-and-custom-elements/boundary.png)

*The boundary blocks selectors. It does not block inheritance.*

Inheritance surprises many people. A page that sets `color` or `font-family` on the body still changes text in the shadow tree. Selectors are what stop at the boundary. The component has a small set of styling hooks.

| Hook | Who Writes It | What It Does |
|---|---|---|
| :host | The component | Styles the custom element itself |
| :host([compact]) | The component | Styles the host when it carries an attribute |
| ::slotted(span) | The component | Styles top level light DOM children shown in a slot |
| var(--stay-accent) | The page sets it and the component reads it | Lets the page theme the component |
| ::part(book-button) | The page | Styles an inner element marked with a part attribute |

Slotted children stay in the light DOM. The page's own CSS styles them as usual. The slot only decides where they appear. Sharing one `CSSStyleSheet` through `adoptedStyleSheets` means a hundred widgets on a page use one parsed stylesheet instead of a hundred copies.

> **Golden Rule**
> 
> Expose a few variables and parts on purpose. Everything else inside the shadow root is private and can change without breaking any page.

---

## 4. Events Across the Boundary

Events from the shadow tree are retargeted on the way out. Listeners outside see the host as the target and never the inner element.

![The Book button sits in the shadow tree and listeners there see the button. If the event is not composed it stops at the shadow root. If it is composed listeners outside see stay-booking as the target](../images/shadow-dom-and-custom-elements/events.png)

*Inside listeners see the real element. Outside listeners see the host.*

Clicks and key presses from the browser are composed so they always reach the page. A CustomEvent is not composed unless you say so. Dispatched from an inner element without `composed: true` it never gets out. Dispatching it on the host itself avoids the question because the host lives in the page's tree.

- **Shadow DOM Fits**: Embeddable widgets on other people's sites. Design system pieces shared across React and Angular and plain pages. Small leaf components such as a date picker or a rating control.
- **Shadow DOM Gets in the Way**: Pages that must restyle every detail with global CSS. Forms and labels that cross the boundary. Pages that rely on server rendered HTML with no JavaScript.

---

## 5. Gaps to Plan For

The boundary that protects a component also cuts some normal page connections.

| Gap | What Happens | What to Do |
|---|---|---|
| Forms | Inputs in a shadow tree are not sent with an outer form | Set static formAssociated to true and use attachInternals to give the element a form value |
| Labels and ARIA | ids behind the boundary cannot be referenced from outside | Keep a label and its control on the same side of the boundary |
| Server rendering | A shadow root normally exists only after JavaScript runs | Use declarative shadow DOM with a template element and the shadowrootmode attribute |
| Rich data | Attributes are always strings | Pass objects and arrays as properties |
| Security | Closed mode only hides shadowRoot from other scripts | Never treat shadow DOM as a security boundary |

---

## 6. A Real Story: The Booking Widget That Broke on Every New Website

Udaipur is full of heritage hotels and lake view guesthouses. A startup there sells them a booking engine. Each hotel pastes a script tag and a small block of markup into its own website. Those websites are built by dozens of different local agencies on different themes.

Founder Lokesh Paliwal saw about thirty support tickets a month about a broken widget. On one site the theme's rules for buttons and inputs made the date picker invisible. On another the widget's own `.btn` and `.container` classes restyled the hotel's menu. Every hotel that wanted its brand colour got a custom file of CSS overrides.

Frontend developer Kritika Sisodia rebuilt the widget as a custom element named `stay-booking` with a shadow root.

> 💡 **Step by Step**
> 
> - She moved all widget markup and styles into the shadow root. Theme selectors could no longer reach the form. Widget classes could no longer reach the page.
> - She exposed one CSS custom property for the accent colour and one part for the main button. Hotels set their brand with two lines of CSS.
> - She let hotels pass their own heading through a named slot so it used the hotel's fonts.
> - She found that the hotels' analytics never heard booking requests. The event was dispatched from the inner form without the composed flag. She added `composed: true`.
> - She asked agencies to add a `:not(:defined)` rule with a fixed height so the page did not jump when the script loaded.

![Theme rules for button and input used to break the date picker and now cannot reach the form. Widget classes used to restyle the hotel page and now stay inside. Hotel branding moved from copied CSS overrides to one accent variable and one part. Booking analytics never reached the hotel page and now arrive as a composed event with details. Broken widget tickets fell from about 30 a month to about 2](../images/shadow-dom-and-custom-elements/story.png)

*Same widget and same hotels. Now the styles stay on their own side.*

A few hotels still wanted to restyle the input borders. Kritika added a second part for the inputs instead of opening the whole tree. Within a quarter the widget ran on more than a hundred hotel sites with no custom CSS files at all.

---

## 7. Model an Event Leaving a Shadow Root

Node.js has no DOM so this demo models the event path rules. It builds a page with a stay-booking host and a shadow root with a form and a button. Then it dispatches three events from the button and prints what each listener sees as the target.

The code needs Node.js 18 or newer and uses no packages.

```js
function node(name, parent = null) {
  return { name, parent, shadowRoot: null, host: null };
}

function attachShadow(host) {
  const root = node("#shadow-root");
  root.host = host;
  host.shadowRoot = root;
  return root;
}

const documentNode = node("document");
const body = node("body", documentNode);
const page = node("div#hotel-page", body);
const widget = node("stay-booking", page);
const shadow = attachShadow(widget);
const form = node("form", shadow);
const button = node("button#book", form);

const rootOf = (n) => {
  let r = n;
  while (r.parent) r = r.parent;
  return r;
};

function isShadowIncludingAncestor(a, b) {
  for (let n = b; n; n = n.parent ?? n.host) if (n === a) return true;
  return false;
}

function retarget(target, listener) {
  let t = target;
  while (rootOf(t).host && !isShadowIncludingAncestor(rootOf(t), listener)) t = rootOf(t).host;
  return t;
}

function eventPath(target, composed) {
  const path = [];
  for (let n = target; n; ) {
    path.push(n);
    if (n.host) {
      if (!composed) break;
      n = n.host;
    } else n = n.parent;
  }
  return path;
}

function dispatch(title, target, { composed, detail }) {
  console.log(title);
  const path = eventPath(target, composed);
  for (const listener of path) console.log(`   ${listener.name.padEnd(16)}sees target ${retarget(target, listener).name}`);
  if (!path.includes(page)) console.log("   the page heard nothing");
  else if (detail) console.log(`   the page reads detail ${JSON.stringify(detail)}`);
  console.log("");
}

dispatch("1. A click on the Book button (browser click events are composed)", button, { composed: true });
dispatch("2. booking-request with bubbles true and composed false", button, { composed: false });
dispatch("3. booking-request with bubbles true and composed true", button, { composed: true, detail: { room: "lake-view", nights: 2 } });
```

Save the file as shadow_events.mjs and run `node shadow_events.mjs` in a terminal.

```plaintext
1. A click on the Book button (browser click events are composed)
   button#book     sees target button#book
   form            sees target button#book
   #shadow-root    sees target button#book
   stay-booking    sees target stay-booking
   div#hotel-page  sees target stay-booking
   body            sees target stay-booking
   document        sees target stay-booking

2. booking-request with bubbles true and composed false
   button#book     sees target button#book
   form            sees target button#book
   #shadow-root    sees target button#book
   the page heard nothing

3. booking-request with bubbles true and composed true
   button#book     sees target button#book
   form            sees target button#book
   #shadow-root    sees target button#book
   stay-booking    sees target stay-booking
   div#hotel-page  sees target stay-booking
   body            sees target stay-booking
   document        sees target stay-booking
   the page reads detail {"room":"lake-view","nights":2}
```

Here is what each part of the code does.

1. **node and attachShadow.** Build a small tree where the shadow root points back to its host.
2. **eventPath.** Walks up from the target. At a shadow root it jumps to the host only when the event is composed.
3. **retarget.** Replaces the target with the host for any listener outside the shadow tree.
4. **dispatch.** Prints the target each listener sees and whether the page heard the event.

In run 1 the click reaches the document and every listener from the host outward sees stay-booking. In run 2 the custom event stops at the shadow root and the page never hears it. That was the analytics bug in Udaipur. In run 3 the event gets out and the page reads its detail. The page never learns which inner button was pressed.

Try these changes yourself.

1. Change run 3 to dispatch from the form instead of the button and compare the targets.
2. Dispatch the custom event on the widget itself with composed false and see that the page still hears it.
3. Nest a second custom element in the shadow tree and dispatch from within it.

---

## 8. Common Mistakes

These mistakes cause most web component bugs.

- Adding attributes or children to the host inside the constructor.
- Firing a custom event from an inner element and forgetting composed.
- Passing objects through attributes and receiving the text `[object Object]`.
- Expecting page CSS to style the inside of a shadow root.
- Forgetting that inherited properties such as color still flow in.
- Pointing a label or aria attribute at an id on the other side of the boundary.

---

## 9. Interview Questions

These questions check whether you can design a component that lives inside any page.

| Question | Short Answer |
|---|---|
| What are web components? | Custom elements plus shadow DOM. Your own tag with a private tree of markup and styles. |
| Why must a custom element name contain a hyphen? | So it can never clash with a built in HTML tag. |
| What crosses the shadow boundary? | Inherited properties and CSS variables and rules on exposed parts. |
| What is event retargeting? | Listeners outside a shadow root see the host as the target instead of the inner element. |
| What does composed do? | It lets an event fired in a shadow tree travel out to the page. |
| Where should fetches start and stop? | Start in connectedCallback and abort in disconnectedCallback. |
| Is a closed shadow root secure? | No. It hides shadowRoot from page code but is not a security boundary. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A custom element is a class registered under a hyphenated tag name.
- Shadow DOM gives that element private markup and styles.
- Selectors stop at the boundary but inherited properties pass through.
- Theme components with CSS custom properties and parts.
- Events are retargeted to the host and custom events need composed.
- Plan for forms and labels and server rendering and rich data.

The next lesson **Memory Leaks and Garbage Collection in SPAs** shows why a long running page slowly fills up with memory and how to find what is holding on to it.
