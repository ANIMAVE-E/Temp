# Accessible Forms and Error Messages

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/accessible-forms-and-error-messages

**Keyboard Navigation and Focus Management** made sure people can reach every control. Forms are where they actually do something with those controls. Sign up and checkout are where screen reader users most often give up.

![Four needs of a person filling a form with what an accessible form gives for each](../images/accessible-forms-and-error-messages/overview.png)

*A good form helps people fill it and helps them recover from mistakes.*

We cover the WCAG rules and then labels and groups and mobile keyboards. The second half is about errors people can find and fix. We end with OTP inputs and a Node script that builds every error attribute.

---

## 1. Understanding the Terms

Keep these words handy for the rest of the lesson.

- **Visible label:** Text on screen that names a field and stays there.
- **Fieldset and legend:** A wrapper and its caption that name a group of related inputs.
- **Inline error:** A message right next to the field that has the problem.
- **Error summary:** A box at the top that lists every problem with links to the fields.
- **Autocomplete token:** A value such as `email` that tells the browser what to autofill.

> 💡 **Think of It Like This**
> 
> Think about a cash deposit slip at a bank counter in a small town.
> 
> Every box has a printed name beside it. When you get something wrong the cashier does not tear the slip up. She ticks each wrong box and notes the fix beside it. She writes two boxes need fixing at the top and hands it back with your writing intact.
> 
> **The printed names are labels. The ticks with notes are inline errors. The line at the top is the error summary.**

---

## 2. The WCAG Rules for Forms

Seven success criteria cover most form work.

| Criterion | What it asks |
|---|---|
| 1.3.1 Info and Relationships | Labels and groups are tied to fields in code |
| 1.3.5 Identify Input Purpose | Personal fields carry the right autocomplete token |
| 3.3.1 Error Identification | The field in error is named and the problem is in text |
| 3.3.2 Labels or Instructions | Every field has a label or clear instructions |
| 3.3.3 Error Suggestion | The message says how to fix the problem when known |
| 3.3.4 Error Prevention | Legal and money forms allow review or undo before sending |
| 3.3.7 Redundant Entry | Do not ask for the same detail twice in one flow |

---

## 3. Labels and Groups and Required Fields

Every field needs a label that stays on screen.

A placeholder is not a label. It disappears once the user types and its grey text often fails contrast. The wiring came in **Accessible Names and Labels**. Here the rule is to show the label above the box and keep it there.

```html
<label for="mobile">Mobile number *</label>
<input id="mobile" type="tel" required autocomplete="tel">

<fieldset>
  <legend>Delivery slot *</legend>
  <input type="radio" id="am" name="slot" required>
  <label for="am">Morning</label>
  <input type="radio" id="pm" name="slot">
  <label for="pm">Evening</label>
</fieldset>
```

The legend gives the radios their question. Without it the user hears Morning with no idea what it answers. Wrap checkbox sets the same way.

The `required` attribute tells assistive tech the field is mandatory. Show a visible star too and explain it once at the top.

---

## 4. Mobile Keyboards and Autofill

Most Indian users fill forms on a phone.

| Field | Markup to use |
|---|---|
| Full name | type text with autocomplete name |
| Email | type email with autocomplete email |
| Mobile number | type tel with autocomplete tel |
| PIN code | inputmode numeric with autocomplete postal code |
| OTP | inputmode numeric with autocomplete one time code |

Prefer `inputmode="numeric"` over `type="number"` on PIN codes and OTPs since a number input adds spinner arrows. Tokens like `one-time-code` let the phone fill the value in one tap.

---

## 5. Error Messages People Can Use

An error has to say what is wrong and how to fix it.

Mobile number must have 10 digits is a good message. Invalid input is not.

![The four parts of one accessible field on the left with the reason for each on the right](../images/accessible-forms-and-error-messages/anatomy.png)

*Every field in error carries text and an icon and two attributes.*

```html
<label for="pin">PIN code *</label>
<input id="pin" inputmode="numeric" autocomplete="postal-code"
  aria-invalid="true" aria-describedby="pin-error" value="76802">
<p id="pin-error" class="field-error">
  <svg aria-hidden="true">...</svg>
  Error: PIN code must have 6 digits and you entered 5
</p>
```

With `aria-invalid="true"` the screen reader says invalid entry. The described by link reads the message right after the label. An icon and the word Error mean nobody depends on the red border alone.

> **Golden Rule**
> 
> Golden Rule: Validate on blur or on submit and never on every keystroke. Shouting that an email is wrong after one letter is noise for everyone.

---

## 6. The Error Summary on Submit

Inline messages are easy to miss on a long form.

![On submit the form shows the summary and moves focus to it and its links lead to each field](../images/accessible-forms-and-error-messages/submit.png)

*Focus goes to the summary first and each link leads to a field.*

Give the summary a heading and `tabindex="-1"` and focus it after submit. Each link points to an input id and lands focus inside that field.

Keep every value the user typed. Clearing the form after one mistake loses customers fast. Announcing errors without moving focus belongs to **Live Regions for Dynamic Content**.

---

## 7. Accessible OTP Inputs

The OTP screen is the last step of most Indian sign ups and often the most broken.

![One OTP field compared with six separate boxes](../images/accessible-forms-and-error-messages/otp.png)

*One field is the safe choice and six boxes need extra work.*

With six boxes add a fieldset and legend and spread pasted digits across the boxes. Keep `one-time-code` on the first box so SMS autofill still works.

---

## 8. A Real Story: The Seed Shop That Lost Its Farmers

A small agri startup in Bargarh in Odisha sold paddy seed and fertiliser through a mobile website.

Product lead Swagatika Tripathy saw half of all sign ups drop on the details page. Frontend engineer Satyabrata Bhoi owned the form and Subhasree Mohapatra ran support.

> 💡 **Step by Step**
> 
> - Subhasree logged a call from a farmer who heard only edit text on every field.
> - Satyabrata found placeholders used as labels and a full keyboard on the PIN field.
> - A wrong mobile number turned the border red and wiped every field after submit.
> - He added visible labels and autocomplete tokens and an error summary that took focus.
> - He swapped the six OTP boxes for one field with `one-time-code` on it.
> - Swagatika watched the drop on the details page fall to one in five within a month.

![The Bargarh seed shop form before and after the fixes](../images/accessible-forms-and-error-messages/story.png)

*Three form fixes brought farmers back to the sign up page.*

---

## 9. Building Error Attributes in Node

This Node.js 18 script validates one sign up with five fields. It builds messages and attributes for each field and the summary links. Then it reports where focus goes.

```js
const fields = [
  { id: "name", label: "Full name", hint: null, autocomplete: "name", type: "text" },
  { id: "mobile", label: "Mobile number", hint: "mobile-hint", autocomplete: "tel", type: "tel" },
  { id: "email", label: "Email", hint: null, autocomplete: "email", type: "email" },
  { id: "pin", label: "PIN code", hint: null, autocomplete: "postal-code", type: "text", inputmode: "numeric" },
  { id: "terms", label: "I agree to the terms", hint: null, autocomplete: null, type: "checkbox" },
];

const submission = {
  name: "Kanhu Bisoi",
  mobile: "98610 2345",
  email: "kanhu.gmail.com",
  pin: "76802",
  terms: false,
};

const rules = {
  name: (v) => {
    const s = v.trim();
    if (s === "") return "Enter your full name";
    if (s.length < 2) return "Full name must have at least 2 letters";
    return null;
  },
  mobile: (v) => {
    const d = v.replace(/[\s-]/g, "").replace(/^(\+91|0)/, "");
    if (d === "") return "Enter your mobile number";
    if (!/^\d+$/.test(d)) return "Mobile number can only have digits";
    if (d.length !== 10) return `Mobile number must have 10 digits and you entered ${d.length}`;
    if (!/^[6-9]/.test(d)) return "Mobile number must start with 6, 7, 8 or 9";
    return null;
  },
  email: (v) => {
    const s = v.trim();
    if (s === "") return "Enter your email address";
    if (!s.includes("@")) return "Email must have an @ like name@example.com";
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(s)) return "Email must look like name@example.com";
    return null;
  },
  pin: (v) => {
    const s = v.trim();
    if (s === "") return "Enter your 6 digit PIN code";
    if (!/^\d+$/.test(s)) return "PIN code can only have digits";
    if (s.length !== 6) return `PIN code must have 6 digits and you entered ${s.length}`;
    if (s[0] === "0") return "PIN code cannot start with 0";
    return null;
  },
  terms: (v) => (v === true ? null : "Tick the box to agree to the terms"),
};

const errors = [];
const attrs = [];
for (const f of fields) {
  const msg = rules[f.id](submission[f.id]);
  const errorId = `${f.id}-error`;
  const describedby = [f.hint, msg ? errorId : null].filter(Boolean).join(" ");
  attrs.push({
    id: f.id,
    invalid: msg ? "true" : "false",
    describedby: describedby || "none",
    autocomplete: f.autocomplete ?? "none",
    type: f.type,
    inputmode: f.inputmode ?? "",
  });
  if (msg) errors.push({ id: f.id, label: f.label, errorId, msg });
}

const pad = (s, n) => String(s).padEnd(n);

console.log("Field attributes");
for (const a of attrs) {
  const extra = a.inputmode ? ` inputmode=${a.inputmode}` : "";
  console.log(`  ${pad(a.id, 7)} aria-invalid=${pad(a.invalid, 6)} aria-describedby=${pad(a.describedby, 24)} type=${a.type}${extra} autocomplete=${a.autocomplete}`);
}

console.log("");
console.log("Inline messages");
for (const e of errors) console.log(`  #${pad(e.errorId, 13)} "Error: ${e.msg}"`);

console.log("");
const word = errors.length === 1 ? "problem" : "problems";
console.log(`Error summary heading: "There are ${errors.length} ${word} with your details"`);
errors.forEach((e, i) => console.log(`  ${i + 1}. <a href="#${e.id}">${e.msg}</a>`));

console.log("");
console.log("Focus");
if (errors.length) {
  console.log("  moves to #error-summary (tabindex -1)");
  console.log(`  link 1 sends focus to #${errors[0].id}`);
  console.log(`  document title becomes "Error: Sign up form"`);
} else {
  console.log("  moves to the success page heading");
}

console.log("");
console.log("Kept values");
for (const f of fields) {
  const v = submission[f.id];
  console.log(`  ${pad(f.id, 7)} ${typeof v === "boolean" ? (v ? "checked" : "unchecked") : JSON.stringify(v)}`);
}
console.log(`  ${errors.length} of ${fields.length} fields need fixing and nothing was cleared`);
```

Save it as formcheck.mjs and run `node formcheck.mjs` to see this output.

```plaintext
Field attributes
  name    aria-invalid=false  aria-describedby=none                     type=text autocomplete=name
  mobile  aria-invalid=true   aria-describedby=mobile-hint mobile-error type=tel autocomplete=tel
  email   aria-invalid=true   aria-describedby=email-error              type=email autocomplete=email
  pin     aria-invalid=true   aria-describedby=pin-error                type=text inputmode=numeric autocomplete=postal-code
  terms   aria-invalid=true   aria-describedby=terms-error              type=checkbox autocomplete=none

Inline messages
  #mobile-error  "Error: Mobile number must have 10 digits and you entered 9"
  #email-error   "Error: Email must have an @ like name@example.com"
  #pin-error     "Error: PIN code must have 6 digits and you entered 5"
  #terms-error   "Error: Tick the box to agree to the terms"

Error summary heading: "There are 4 problems with your details"
  1. <a href="#mobile">Mobile number must have 10 digits and you entered 9</a>
  2. <a href="#email">Email must have an @ like name@example.com</a>
  3. <a href="#pin">PIN code must have 6 digits and you entered 5</a>
  4. <a href="#terms">Tick the box to agree to the terms</a>

Focus
  moves to #error-summary (tabindex -1)
  link 1 sends focus to #mobile
  document title becomes "Error: Sign up form"

Kept values
  name    "Kanhu Bisoi"
  mobile  "98610 2345"
  email   "kanhu.gmail.com"
  pin     "76802"
  terms   unchecked
  4 of 5 fields need fixing and nothing was cleared
```

The mobile field keeps its hint id and adds the error id after it. Every typed value survives.

---

## 10. Common Mistakes

These turn up in nearly every form audit.

- **Placeholder used as the label.** The name vanishes once typing starts.
- **Red border as the only error sign.** Colour blind and screen reader users miss it.
- **Wiping the form after an error.** People leave rather than type it all again.

---

## 11. Interview Questions

These come up when a design round reaches the checkout or sign up form.

| Question | Short Answer |
|---|---|
| Why is a placeholder not a label? | It disappears on typing and often fails contrast. |
| How do you link an error to a field? | Give it an id and point the input at it with aria describedby. |
| When should validation run? | On blur or on submit and never on each keystroke. |
| What happens to focus after a failed submit? | It moves to an error summary with links to each field. |
| How do you build an accessible OTP input? | One numeric field with the one time code token. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Every field has a visible label and placeholders never replace it.
- Group radios and checkboxes with a fieldset and a legend.
- Pick the right input type and inputmode and autocomplete token.
- Errors say what is wrong and how to fix it with text and an icon.
- On submit focus the error summary and keep every value typed.

The next lesson is **Accessible Modals, Menus and Tabs**.
