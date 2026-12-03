# Component API Design

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/component-api-design

The props a component accepts are its public API. Other developers meet that API in their editor's autocomplete and guess how the component works from the names they see. They rarely read its code. A good API makes the right use easy and the wrong use hard or even impossible to write. A poor one leaks its insides and lets callers combine options that contradict each other. When one shared component is used in hundreds of places its API decides how many bugs those places can have.

![Data and options and content go into a component through its API. Events come out and extra attributes such as aria and data attributes pass through to the element](../images/component-api-design/overview.png)

*Everything a caller can send in or get out is part of the API.*

This lesson covers the principles behind a good component API. It shows why a set of boolean props turns into a trap and how variants fix it. It looks at events and safe defaults and how to change an API without breaking every caller. You will read how a shared Button in a Warangal agritech company placed duplicate orders. A demo then compares the old and new Button in code.

---

## 1. Understanding Component APIs

These words come up whenever a team designs props for a shared component.

- **Component API:** Everything a caller can pass in or receive back. That means props and callbacks and children.
- **Prop surface:** The full list of props a component accepts. A smaller surface is easier to learn and harder to misuse.
- **Variant:** One prop that picks between a fixed set of looks or behaviours such as primary or danger.
- **Event prop:** A callback such as onSelect that the component calls when something happens.
- **Default value:** What a prop means when the caller leaves it out.
- **Pass through:** Extra props that the component hands on unchanged to the element it renders.
- **Breaking change:** A change to the API that makes existing callers fail or behave differently.

> 💡 **Think of It Like This**
> 
> Look at the knob on a gas stove. It turns through a few clear positions such as off and high flame and low flame. You cannot pick high and low at the same moment because there is only one knob. It always starts at off. On many stoves you must push the knob in before it turns so the risky action takes a deliberate move.
> 
> The knob also works the same way on almost every stove. You can cook in a friend's kitchen without reading a manual.
> 
> Now picture a stove with three separate switches marked high and low and simmer. Someone flips two of them together. Nobody knows what flame comes out.
> 
> **One knob with fixed positions is a variant prop. Starting at off is the safe default choice. Push to turn is making risky behaviour explicit. Working the same on every stove is following the names people already know.**

---

## 2. What a Good API Looks Like

Most good component APIs follow the same handful of principles. Each one is easiest to see next to a weak version.

| Principle | Weak API | Strong API |
|---|---|---|
| Small surface | Twenty five props for every possible case | A few props plus children for the rest |
| Names from the caller's view | isBtnPrimaryStyle and showRedBg | variant set to primary or danger |
| Impossible states cannot be written | primary and danger can both be on | One variant prop with one value |
| Safe defaults | Type left to the browser default of submit | Type defaults to button |
| Familiar shapes | onClickHandler and handleChange mixed together | onX for every event just like the DOM |
| Platform first | aria-label and data attributes are dropped | Extra attributes reach the real element |

Notice that most rows are about what the caller cannot get wrong. A component used in three apps by twenty developers gets every possible combination of props sooner or later.

---

## 3. Booleans Turn Into Traps

Boolean props feel simple when you add the first one. Each new one doubles the number of combinations a caller can write.

![Six boolean props such as primary and danger and small give 64 combinations and 40 of them clash. One variant and one size and one loading flag give 24 combinations and every one is valid](../images/component-api-design/booleans.png)

*Same features. Far fewer ways to get it wrong.*

Group booleans that cannot be true together into one prop with named values. TypeScript can then reject a wrong value before the code ever runs.

```typescript
type ButtonProps = {
  variant?: "primary" | "secondary" | "danger" | "plain";
  size?: "sm" | "md" | "lg";
  loading?: boolean;
  type?: "button" | "submit";
  onClick?: (event: React.MouseEvent<HTMLButtonElement>) => void;
  children: React.ReactNode;
} & Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, "type">;
```

A boolean is still fine when it really is on or off and does not clash with anything. Loading and disabled are good examples. The trap is a group of booleans that describe one choice.

---

## 4. Events and Defaults

Two smaller decisions shape how pleasant a component is to use every day.

- **Name events like the platform.** Use onSelect and onClose and onChange. Callers already know the onX pattern from the DOM.
- **Send useful values.** A date picker should call onChange with the chosen date and not a raw click event. Pick one style and keep it across the library.
- **Never change what the caller passed.** Report the new value through the event and let the owner decide.
- **Pick the safest common defaults.** In HTML a button with no type inside a form submits that form. A shared Button should default to type button and make submit a deliberate choice.
- **Let one prop imply another when it should.** A loading button should also be disabled so a second tap does nothing.

> **Golden Rule**
> 
> Design props so the wrong combination cannot be written at all. A rule in the docs gets missed. A type that rejects the value does not.

---

## 5. Escape Hatches Without Leaks

No shared component can predict every need. A good API leaves a few controlled ways out.

- **A Healthy Escape Hatch**: Attributes like aria-label and data-testid pass through to the button element. A className is allowed for layout such as margins. The ref reaches the real element so a parent can focus it.
- **A Leak**: Callers pass innerSpinnerColor and iconWrapperStyle. They reach into the internal markup. Every change inside the component now breaks someone outside it.

In React 19 function components receive ref as a normal prop. Older versions need forwardRef to do the same job. Either way callers should get the real element and nothing inside it.

---

## 6. Changing an API Without Breaking Callers

A shared API changes over time. Callers should get time to move.

![Add the new prop next to the old one. The old prop still works with a warning in development. A script rewrites most call sites. The old prop is removed in the next major version](../images/component-api-design/deprecation.png)

*Give callers a path and a deadline.*

The warning tells each developer exactly which prop to use instead. The script handles the boring renames. The major version number signals to every team that something was removed.

---

## 7. A Real Story: The Button That Ordered Twice

Warangal in Telangana sits among fields of cotton and chilli and rice. An agritech startup there sells seeds and fertiliser to village dealers through a dealer app. It also runs a farmer app and an internal admin panel. All three share one component library that frontend lead Lavanya Goud maintains.

Over two years the library's Button had grown eleven boolean props. They included primary and secondary and danger and small and large and loading. Developer Sai Charan Rao used it to build the dealer order form. Then the kharif sowing rush began and dealers placed hundreds of orders a day on patchy village networks.

Three bugs appeared in the same week.

![An untyped button inside the order form submitted half filled orders. The loading flag on Place order still allowed a double tap to place two orders. Passing primary and danger together gave a red button in one app and a blue one in another](../images/component-api-design/story-bug.png)

*Each bug came from something the old API allowed.*

The Add another product button had no type so the browser treated it as submit. Dealers sent orders for one bag of seed and no fertiliser. The loading flag added a spinner but left the button enabled. A dealer on a slow network tapped twice and got two deliveries. One screen passed primary and danger together and its colour depended on which stylesheet loaded last. Lavanya decided to fix the API and not each call site.

> 💡 **Step by Step**
> 
> - She searched all three apps and listed every Button prop with how often it was used.
> - The look booleans became one variant prop and the size booleans became one size prop. Both were typed as unions.
> - Type now defaulted to button so submit had to be requested on purpose.
> - Loading now disabled the button and set aria busy for screen readers.
> - Any aria-label or data attribute now reached the real element.
> - The old props kept working for one release with a warning in development. A small script rewrote most call sites.

![Old Button had primary and secondary and danger booleans and small and large booleans. New Button has a variant with one of four values and a size of sm or md or lg. Type now defaults to button. Loading also disables and sets aria busy. Extra attributes pass through](../images/component-api-design/story-fix.png)

*Each old prop and what replaced it.*

Duplicate orders stopped in the next release. The colour bug disappeared because the clashing combination could no longer be written. The Button went from eleven boolean props to two option props and one loading flag.

---

## 8. The Old and New Button in Code

This demo builds both versions of the Button as plain functions. It counts the combinations each API allows. Then it replays the three bugs from the story against both.

The code needs Node.js 18 or newer and uses no packages.

```js
const LOOKS = ["primary", "secondary", "danger"];
const SIZES = ["small", "large"];
const OLD_FLAGS = [...LOOKS, ...SIZES, "loading"];

function oldCombos() {
  let total = 0;
  let meaningful = 0;
  for (let mask = 0; mask < 2 ** OLD_FLAGS.length; mask++) {
    const props = Object.fromEntries(OLD_FLAGS.map((f, i) => [f, Boolean(mask & (1 << i))]));
    total++;
    const looks = LOOKS.filter((f) => props[f]).length;
    const sizes = SIZES.filter((f) => props[f]).length;
    if (looks <= 1 && sizes <= 1) meaningful++;
  }
  return { total, meaningful };
}

const VARIANTS = ["primary", "secondary", "danger", "plain"];
const NEW_SIZES = ["sm", "md", "lg"];
const newCombos = () => ({ total: VARIANTS.length * NEW_SIZES.length * 2, meaningful: VARIANTS.length * NEW_SIZES.length * 2 });

function OldButton(props) {
  return {
    type: props.type,
    disabled: Boolean(props.disabled),
    className: OLD_FLAGS.filter((f) => props[f]).join(" "),
  };
}

function NewButton({ variant = "secondary", size = "md", loading = false, disabled = false, type = "button", ...rest }) {
  return { ...rest, type, disabled: disabled || loading, className: `btn btn-${variant} btn-${size}`, "aria-busy": loading };
}

function clickInsideForm(el) {
  const type = el.type ?? "submit";
  return type === "submit" ? `type ${el.type ?? "missing so the browser uses submit"}  -> half filled order sent` : `type ${type}  -> new product row added`;
}

function doubleTap(render) {
  let orders = 0;
  let loading = false;
  for (let tap = 0; tap < 2; tap++) {
    const el = render(loading);
    if (el.disabled) continue;
    orders++;
    loading = true;
  }
  return orders;
}

console.log("Combinations a caller can write");
for (const [label, c] of [["Old boolean props", oldCombos()], ["New variant props", newCombos()]]) {
  console.log(`  ${label.padEnd(19)}${String(c.total).padStart(3)} combinations  ${String(c.meaningful).padStart(3)} meaningful  ${String(c.total - c.meaningful).padStart(3)} contradict each other`);
}

console.log("\nAdd another product button inside the order form");
console.log(`  Old Button  ${clickInsideForm(OldButton({ secondary: true }))}`);
console.log(`  New Button  ${clickInsideForm(NewButton({}))}`);

console.log("\nDealer taps Place order twice on a slow network");
console.log(`  Old Button  loading only adds a spinner      -> ${doubleTap((loading) => OldButton({ primary: true, loading }))} orders`);
console.log(`  New Button  loading also disables the button -> ${doubleTap((loading) => NewButton({ variant: "primary", loading }))} order`);

console.log("\nThe same intent written with each API");
console.log(`  Old <Button primary danger>    class "${OldButton({ primary: true, danger: true }).className}"  colour depends on CSS order`);
console.log(`  New <Button variant="danger">  class "${NewButton({ variant: "danger" }).className}"`);

console.log("\nExtra attributes reach the element");
console.log(`  New ${JSON.stringify(NewButton({ variant: "plain", "aria-label": "Remove urea", "data-row": 3 }))}`);
```

Save the file as button_api.mjs and run `node button_api.mjs` in a terminal.

```plaintext
Combinations a caller can write
  Old boolean props   64 combinations   24 meaningful   40 contradict each other
  New variant props   24 combinations   24 meaningful    0 contradict each other

Add another product button inside the order form
  Old Button  type missing so the browser uses submit  -> half filled order sent
  New Button  type button  -> new product row added

Dealer taps Place order twice on a slow network
  Old Button  loading only adds a spinner      -> 2 orders
  New Button  loading also disables the button -> 1 order

The same intent written with each API
  Old <Button primary danger>    class "primary danger"  colour depends on CSS order
  New <Button variant="danger">  class "btn btn-danger btn-md"

Extra attributes reach the element
  New {"aria-label":"Remove urea","data-row":3,"type":"button","disabled":false,"className":"btn btn-plain btn-md","aria-busy":false}
```

Here is what each part of the code does.

1. **oldCombos.** Walks every on and off mix of the six old booleans and counts the ones that do not clash.
2. **OldButton.** Joins whatever flags are on into a class name and leaves the type to the browser.
3. **NewButton.** Takes a variant and a size with safe defaults. Loading also disables. Extra props pass through untouched.
4. **clickInsideForm.** Applies the HTML rule that an untyped button submits its form.
5. **doubleTap.** Taps twice while the first order is still loading and counts the orders placed.

The old API lets a caller write 40 combinations that mean nothing clear. The new one has no such combinations at all. The form and double tap bugs vanish because the defaults changed and not because callers got more careful. The last line shows aria-label and a data attribute reaching the element.

Try these changes yourself.

1. Add a fullWidth boolean to OLD_FLAGS and see how the combination count grows.
2. Make NewButton accept an href and render a link instead of a button when the caller passes one.
3. Remove the loading check from disabled in NewButton and watch the double tap come back.

---

## 9. Common Mistakes

These mistakes make shared components harder to use with every release.

- Adding a boolean prop for every new look until they start to clash.
- Naming props after the implementation such as showRedBg instead of the intent.
- Leaving the button type to the browser inside forms.
- Showing a loading spinner without blocking a second tap.
- Dropping aria and data attributes that callers pass in.
- Exposing internal parts through props like iconWrapperStyle.
- Removing or renaming a prop in a minor release with no warning.

---

## 10. Interview Questions

These questions check whether you can design props that other developers can trust.

| Question | Short Answer |
|---|---|
| What is a component API? | Everything a caller can pass in or get back. That means props and callbacks and children. |
| Why are many boolean props a problem? | Each one doubles the combinations and many of them contradict each other. |
| How do you replace clashing booleans? | Use one variant prop with a fixed set of named values typed as a union. |
| What should a shared Button default its type to? | Button. Submit should be a deliberate choice because it submits the form. |
| How should events be named? | onX like onSelect and onClose so they match the DOM. |
| What is a healthy escape hatch? | Passing extra attributes and the ref through to the real element. |
| How do you remove an old prop safely? | Keep it working with a warning and rewrite call sites. Then remove it in a major version. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Props are the public API of a component.
- Keep the surface small and name props from the caller's view.
- Turn clashing booleans into one variant prop.
- Pick safe defaults such as type button and loading that disables.
- Pass extra attributes and the ref through but never expose the insides.
- Change an API with warnings and a major version and never by surprise.

The next lesson **Composition over Inheritance in UI** shows how to build richer components by combining small ones instead of extending a base component.
