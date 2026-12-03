# Controlled vs Uncontrolled Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/controlled-vs-uncontrolled-components

Every text box on a web page holds a value. The real question is who owns it. In a **controlled** component your code owns the value. It sits in state and the input only shows what state says. In an **uncontrolled** component the browser keeps the value inside the DOM and your code reads it when it needs it. Both styles are correct. Picking the wrong one for a field gives you a form that lags on every keystroke or a field that ignores what your code tells it.

![Controlled means state in your code holds the value and the input gets value and onChange so every key runs your code. Uncontrolled means the DOM element holds the value and defaultValue sets only the start so code reads it with a ref or FormData](../images/controlled-vs-uncontrolled-components/overview.png)

*Two answers to one question. Who owns the value in the field?*

This lesson shows how each style works and how they compare. It then goes past text boxes to tabs and accordions that can work both ways. You will read how a pump spares company in Rajkot built a dealer form that first lagged and then ignored a checkbox. A demo reproduces both problems with a fake input in plain JavaScript.

---

## 1. Understanding Controlled and Uncontrolled Components

These words come up whenever a team talks about forms and inputs.

- **Controlled component:** A component whose value comes from state or props that your code owns. It reports changes through an event and waits for your code to pass the new value back.
- **Uncontrolled component:** A component that keeps its own value. In a form that means the DOM keeps the text and your code reads it later.
- **Source of truth:** The one place that decides the current value. Every other place only shows a copy of it.
- **value and onChange:** The pair of props that makes a React input controlled. One says what to show and the other reports what the user typed.
- **defaultValue:** The starting text of an uncontrolled input. React uses it when the input first appears.
- **Ref:** A handle to the real DOM element. Code can read the current text through it at any moment.
- **FormData:** A browser API that collects every named field of a form into one object.

> 💡 **Think of It Like This**
> 
> Outside most district courts in India you will find typists at small tables under a tin roof. People come to them to prepare an affidavit. You speak a line and the typist types it. He fixes the spelling and writes the date in the proper format. He refuses to type a line that the court will not accept. Nothing reaches the paper unless he types it.
> 
> Inside the court office the clerk works another way. He hands you a printed form and a pen. You fill it on the bench in your own handwriting. The clerk does not watch each letter. He reads the whole form only when you hand it back at the counter.
> 
> **The typist is a controlled input. Your code hears every key and decides what appears. The printed form is an uncontrolled input. The browser keeps what was written and your code reads it at the end. A typist who stops listening leaves the paper blank. That is an input with a value and no onChange.**

---

## 2. How a Controlled Input Works

A controlled input runs a small loop on each keystroke. The browser never decides the text on its own.

![The user presses a key. onChange receives the new text. Your code stores it in state as it likes. The component renders again and the input shows the state value](../images/controlled-vs-uncontrolled-components/controlled-loop.png)

*Every key passes through your code before it reaches the screen.*

Here is a GSTIN field written this way. The handler turns each letter into a capital before it stores the text.

```js
function GstinField() {
  const [gstin, setGstin] = useState("");
  return (
    <input
      name="gstin"
      value={gstin}
      onChange={(e) => setGstin(e.target.value.toUpperCase())}
      maxLength={15}
    />
  );
}
```

Because your code sits between the key and the screen it can do things the browser cannot. It can format the text or block a wrong character. It can show an error while the user is still typing. Other parts of the screen can read the value and even change it.

The price is a render for each key. React fires `onChange` on every keystroke much like the DOM input event. It does not wait for the field to lose focus like the DOM change event does. One small field barely notices. A big form whose state sits at the top redraws everything below it on each key.

One trap catches almost everyone once. Pass `value` without `onChange` and the field turns read only. React puts the old value back after each key and prints a warning in development. Add the handler or switch to `defaultValue` or mark the field `readOnly` on purpose.

---

## 3. How an Uncontrolled Input Works

An uncontrolled input lets the browser do what it has always done. The DOM keeps the text and your code asks for it when it needs it.

```js
function DealerForm({ dealer, onSave }) {
  function handleSubmit(e) {
    e.preventDefault();
    const data = Object.fromEntries(new FormData(e.currentTarget));
    onSave(data);
  }
  return (
    <form onSubmit={handleSubmit}>
      <input name="company" defaultValue={dealer.company} required />
      <textarea name="address" defaultValue={dealer.address} required />
      <input name="pincode" defaultValue={dealer.pincode} pattern="[0-9]{6}" required />
      <button type="submit">Save</button>
    </form>
  );
}
```

No state changes and nothing renders while the dealer types. The browser also checks `required` and `pattern` when the dealer presses Save. If a rule fails the submit event never fires. A ref works too when you need one value at a specific moment such as on blur.

Some inputs can only be uncontrolled. A file input is the common example. Code may clear its value but can never write a file path into it. So React always leaves a file input to the browser.

---

## 4. The Two Styles Side by Side

Neither style wins in general. Each one wins on different questions.

| Question | Controlled | Uncontrolled |
|---|---|---|
| Who holds the value | State in your code | The DOM element |
| How code reads it | From the state variable | Through a ref or FormData |
| Renders while typing | One for each key | None |
| Format or block characters live | Easy inside onChange | Awkward without touching the DOM |
| Other code sets the value | Change the state | Not reliable once the user has typed |
| Reset to a fresh start | Put the start value back in state | Reset the form or give a new key |

- **Where Controlled Fits**: Fields that format as you type such as GSTIN or phone. A Save button that turns on only when two fields agree. Shipping fields that a checkbox can fill. Search text that drives a results list.
- **Where Uncontrolled Fits**: A long form that is read once on submit. File inputs. A third party editor that manages its own DOM. A simple form where the built in browser checks are enough.

---

## 5. Beyond Inputs: Tabs and Accordions

The same two words apply to any component with a value that changes. A Tabs component can remember the active tab itself. It can also let the parent own that choice.

```js
function Tabs({ value, defaultValue, onValueChange, children }) {
  const [inner, setInner] = useState(defaultValue);
  const isControlled = value !== undefined;
  const active = isControlled ? value : inner;

  function select(next) {
    if (!isControlled) setInner(next);
    onValueChange?.(next);
  }

  return <TabList active={active} onSelect={select}>{children}</TabList>;
}
```

Libraries such as Radix UI give their Tabs the same three props. A caller who passes `defaultValue` gets tabs that simply work. A caller who passes `value` takes full charge and can switch tabs from anywhere.

One rule keeps this sane. A component must not switch modes while it is on screen. React warns when an input changes from uncontrolled to controlled. The usual cause is a value that starts as undefined while data loads and becomes a string later. Write `value={name ?? ""}` so the field is controlled from its first render.

---

## 6. Choosing Between Them

Two questions about each field are usually enough.

![If other code sets the value use a controlled field. If the screen must react while the user types use a controlled field with its state close to the field. Otherwise use an uncontrolled field and read it on submit](../images/controlled-vs-uncontrolled-components/choose.png)

*Ask about each field and not about the whole form.*

The words close to the field matter. A controlled field whose state lives in a small component of its own redraws only that component. The same field with its state at the top of a big form redraws the whole form.

> **Golden Rule**
> 
> Control a field when your code must see it or change it while the user types. Leave every other field to the browser and read it once on submit.

---

## 7. A Real Story: The Dealer Form That Fought Back

Rajkot in Saurashtra is known for small engineering units that make parts for engines and pumps. A spares company there sells to pump dealers across Gujarat. New dealers sign up through a form in the dealer app. It has forty two fields for company details and bank details and two addresses.

Frontend developer Hardik Vaghela built every field as controlled with one state object at the top of the form. Each field also ran its own checks when it rendered. Dealers fill the form on budget Android phones at their shop counters. There the letters appeared in bursts half a second late. The profiler showed that each key redrew the form and all forty two fields.

A teammate made every field uncontrolled to stop the lag. Typing became instant. Two weeks later product manager Komal Trivedi started getting calls from dealers whose parts went to an old shop. The form had a Same as billing checkbox. Ticking it changed the default value of each shipping field. A dealer who had typed a shipping address first and then ticked the box saw no change. The browser keeps what a person typed and ignores a new starting value. The old address went to the server.

![The dealer sign up form had 42 fields. Its first build controlled every field from one state object so each key redrew the whole form. A quick fix made every field uncontrolled so ticking Same as billing changed nothing](../images/controlled-vs-uncontrolled-components/story-bug.png)

*Both extremes failed in their own way.*

Komal gave Hardik a week to fix the form properly.

> 💡 **Step by Step**
> 
> - He listed all forty two fields and asked two questions about each one. Does other code set it? Must the screen react while the dealer types?
> - Thirty six fields answered no to both. They became uncontrolled and the form read them once with FormData on submit.
> - GSTIN stayed controlled inside its own small component so it could show capitals and a live format check.
> - The PIN code field stayed controlled so a valid six digit code could fill the city and state.
> - The four shipping fields became controlled because the checkbox fills them.
> - Checks on the uncontrolled fields moved to blur and submit with the required and pattern attributes.

![Thirty six plain fields are uncontrolled and read once on submit. GSTIN is controlled in its own box for capitals and a live format check. PIN code is controlled because it fills the city and state. The four shipping fields are controlled because the checkbox fills them](../images/controlled-vs-uncontrolled-components/story-fix.png)

*Each field got the mode its job needs.*

Typing an address went from forty three renders per key to none. The GSTIN field now redraws only itself. The checkbox fills the shipping fields every time no matter what the dealer typed before. Wrong deliveries caused by the sign up form stopped.

---

## 8. Both Styles in Plain JavaScript

This demo builds a fake input that follows the browser rule about typed text. It wires the input up both ways and replays the story. It also shows the read only trap and counts renders for the whole form.

The code needs Node.js 18 or newer and uses no packages.

```js
class Field {
  constructor(name) {
    this.name = name;
    this.value = "";
    this.defaultValue = "";
    this.dirty = false;
    this.onInput = null;
  }
  setDefault(text) {
    this.defaultValue = text;
    if (!this.dirty) this.value = text;
  }
  type(text) {
    for (const ch of text) {
      this.value += ch;
      this.dirty = true;
      this.onInput?.(this.value);
    }
  }
}

function controlled(field, initial, onChange) {
  const box = { state: initial, renders: 0 };
  const render = () => {
    box.renders++;
    field.value = box.state;
  };
  box.setState = (next) => {
    box.state = next;
    render();
  };
  field.onInput = (typed) => {
    if (onChange) onChange(typed, box.setState);
    else field.value = box.state;
  };
  render();
  return box;
}

function uncontrolled(field, initial) {
  field.setDefault(initial);
  return field;
}

const GSTIN = "24aaacr1234k1z5";
console.log(`1. Dealer types ${GSTIN} into the GSTIN field`);
const g1 = new Field("gstin");
const gBox = controlled(g1, "", (typed, setState) => setState(typed.toUpperCase()));
g1.type(GSTIN);
console.log(`   controlled with toUpperCase  shows ${g1.value}  renders ${gBox.renders}`);
const g2 = uncontrolled(new Field("gstin"), "");
g2.type(GSTIN);
console.log(`   uncontrolled                 shows ${g2.value}  renders 0`);

console.log("\n2. Dealer types Rajkot into a city field");
const city = new Field("city");
controlled(city, "", null);
city.type("Rajkot");
console.log(`   value but no onChange        shows "${city.value}"`);
const city2 = new Field("city");
controlled(city2, "", (typed, setState) => setState(typed));
city2.type("Rajkot");
console.log(`   value and onChange           shows "${city2.value}"`);

const BILLING = "Plot 14 Industrial Estate";
console.log("\n3. Dealer types Shed 3 as shipping and then ticks Same as billing");
const s1 = uncontrolled(new Field("shipping"), "");
s1.type("Shed 3");
s1.setDefault(BILLING);
console.log(`   uncontrolled                 shows "${s1.value}"`);
const s2 = uncontrolled(new Field("shipping"), BILLING);
console.log(`   uncontrolled with a new key  shows "${s2.value}"`);
const s3 = new Field("shipping");
const s3Box = controlled(s3, "", (typed, setState) => setState(typed));
s3.type("Shed 3");
s3Box.setState(BILLING);
console.log(`   controlled                   shows "${s3.value}"`);

const FIELDS = 42;
function makeForm(design) {
  let renders = 0;
  const fields = Array.from({ length: FIELDS }, (_, i) => ({ name: ["gstin", "address"][i] ?? `field${i}`, controlled: design === "top" || i === 0 }));
  const renderField = () => renders++;
  const renderForm = () => {
    renders++;
    fields.forEach(renderField);
  };
  const typeInto = (name, text) => {
    const field = fields.find((f) => f.name === name);
    renders = 0;
    for (const _ of text) {
      if (design === "top") renderForm();
      else if (field.controlled) renderField();
    }
    return renders;
  };
  return typeInto;
}
console.log(`\n4. Renders in a ${FIELDS} field form`);
for (const [design, label] of [["top", "all controlled at the top"], ["mixed", "mixed with GSTIN kept close"]]) {
  const typeInto = makeForm(design);
  console.log(`   ${label.padEnd(29)}address ${String(typeInto("address", BILLING)).padStart(4)}   GSTIN ${String(typeInto("gstin", GSTIN)).padStart(4)}`);
}

console.log("\n5. Uncontrolled fields read once on submit");
const company = uncontrolled(new Field("company"), "");
company.type("Saurashtra Pump Spares");
const address = uncontrolled(new Field("address"), "");
address.type(BILLING);
const pincode = uncontrolled(new Field("pincode"), "");
pincode.type("360003");
const data = Object.fromEntries([company, address, pincode, g1].map((f) => [f.name, f.value]));
console.log(`   ${JSON.stringify(data)}`);
```

Save the file as controlled_inputs.mjs and run `node controlled_inputs.mjs` in a terminal.

```plaintext
1. Dealer types 24aaacr1234k1z5 into the GSTIN field
   controlled with toUpperCase  shows 24AAACR1234K1Z5  renders 16
   uncontrolled                 shows 24aaacr1234k1z5  renders 0

2. Dealer types Rajkot into a city field
   value but no onChange        shows ""
   value and onChange           shows "Rajkot"

3. Dealer types Shed 3 as shipping and then ticks Same as billing
   uncontrolled                 shows "Shed 3"
   uncontrolled with a new key  shows "Plot 14 Industrial Estate"
   controlled                   shows "Plot 14 Industrial Estate"

4. Renders in a 42 field form
   all controlled at the top    address 1075   GSTIN  645
   mixed with GSTIN kept close  address    0   GSTIN   15

5. Uncontrolled fields read once on submit
   {"company":"Saurashtra Pump Spares","address":"Plot 14 Industrial Estate","pincode":"360003","gstin":"24AAACR1234K1Z5"}
```

Here is what each part of the code does.

1. **Field.** A fake input with a value and a starting value. Typing marks it dirty and a dirty field ignores later starting values just like a real browser.
2. **controlled.** Keeps the value in a state box. Each typed key goes through onChange and a render writes the state back to the field.
3. **uncontrolled.** Sets only the default and lets the field keep its own text.
4. **makeForm.** Counts renders for typing into the forty two field form under both designs.

The controlled GSTIN shows capitals and rendered sixteen times. That is one first render plus one per key. The field with a value and no onChange stays empty. After Shed 3 is typed the uncontrolled shipping field ignores the billing address. A fresh field with a new key picks it up and the controlled one takes it at once. The mixed form spends 15 renders where the old one spent 1,720.

Try these changes yourself.

1. Add a digits only rule to a controlled PIN code field and type a space in the middle.
2. Raise FIELDS to 80 and compare the two render counts again.
3. Remove the toUpperCase call and see that both GSTIN lines now match.

---

## 9. Common Mistakes

These mistakes show up in almost every codebase with forms.

- Controlling every field of a long form from one state object at the top.
- Passing value without onChange and wondering why the field will not accept text.
- Starting a controlled value as undefined while data loads.
- Changing defaultValue later and expecting the field to follow it.
- Reading a controlled field through a ref instead of from its state.
- Trying to set the value of a file input from code.

---

## 10. Interview Questions

These questions check whether you can explain the choice and not just name the two styles.

| Question | Short Answer |
|---|---|
| What is a controlled component? | Its value comes from state or props and changes only through an event that your code handles. |
| What is an uncontrolled component? | It keeps its own value. In a form the DOM holds the text and code reads it with a ref or FormData. |
| What happens if you pass value without onChange? | The field becomes read only and React warns in development. |
| Why can a controlled form feel slow? | Each key renders the owner of the state. If the owner is a big form the whole form redraws. |
| How do you give an uncontrolled field a new starting value? | Change its key so React mounts a fresh element with the new default. |
| How can one component support both modes? | Accept value and defaultValue and onValueChange. Use the prop when value is defined and inner state when it is not. |
| Which input is always uncontrolled in React? | A file input. Code cannot write a file path into it so the browser keeps the value. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Controlled means your code owns the value and the input shows it.
- Uncontrolled means the DOM owns the value and code reads it when needed.
- Controlled fields can format and check text live but render on each key.
- Uncontrolled fields are cheap and pair well with FormData and browser checks.
- Decide field by field and keep controlled state close to its field.
- Never switch a component between the two modes while it is on screen.

The next lesson **Lifting State and Prop Drilling** looks at where shared state should live when two components need the same value.
