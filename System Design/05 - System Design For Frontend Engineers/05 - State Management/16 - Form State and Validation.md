# Form State and Validation

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/form-state-and-validation

A form looks like a few boxes and a button. Behind it sits a small state machine. It tracks what the user typed and what was loaded at the start and which fields the user has visited. It also tracks which rules fail and whether a check or a submit is running. Validation happens in several places too. Some rules run in the browser on every key and some need a lookup on a server and the backend has the final word on all of them. **Form state and validation** is the design of that state and of where each rule runs.

![Stored state holds initial values from the server and the values the user typed and the touched fields and async and server errors by field. Worked out from them are the dirty fields and the errors from rules and the errors shown on touched fields and whether the form is ready to submit](../images/form-state-and-validation/overview.png)

*Store the few facts. Work out everything else from them.*

This lesson covers what a form should store and what it should work out. It explains the layers of validation and how to run cross field and conditional rules and async checks without races. It shows how to put server errors back on the right field and how dirty tracking protects unsaved work. The lesson on reusable form components already covered field wiring and when to show an error. Here the focus is the state underneath. A marketplace onboarding silk weavers in Bhagalpur shows the bugs and a demo replays them.

---

## 1. Understanding Form State

These words come up in every form library.

- **Initial values:** What the form held when it opened. For an edit form they come from the server.
- **Dirty:** A field whose current value differs from its initial value. A form is dirty when any field is.
- **Touched:** A field the user has visited and left. It decides whether an error is shown yet.
- **Sync rule:** A check that can run at once on the value in memory such as a format or a length.
- **Async rule:** A check that needs a request such as whether a GSTIN is registered.
- **Cross field rule:** A rule that compares two or more fields such as two account numbers that must match.
- **Server error:** A field problem that only the backend could find and sent back with the reply.

> 💡 **Think of It Like This**
> 
> Think about writing a cheque for school fees. Before you hand it over you check it yourself. The date is filled and the school's name is spelt right and you have signed it. The amount in words must match the amount in figures. A cheque where they differ comes back however neat it looks.
> 
> Some checks only the bank can make. Is there enough money in the account? Does the signature match the bank's records? If the cheque bounces it returns with a memo that names one exact reason. You fix that one thing and keep the rest.
> 
> **Checking the blanks and the date yourself is client validation. Words matching figures is a cross field rule. The balance and signature checks are the server's final say. The memo with one reason is a server error placed on one field. Fixing only that part is keeping every other value the user typed.**

---

## 2. Store Little and Work Out the Rest

Most form bugs come from storing a value that should have been worked out. A stored error stays after the user fixes the value. A stored dirty flag forgets to turn off when the user types the old value back.

```js
const form = {
  initial: { shop: "", gstRegistered: "yes", gstin: "", state: "Bihar" },
  values: { shop: "Tussar House", gstRegistered: "yes", gstin: "10ABCDE1234F1Z5", state: "Bihar" },
  touched: new Set(["shop", "gstin"]),
  fieldErrors: { gstin: null },
  status: "idle",
};

const dirtyFields = Object.keys(form.values).filter((k) => form.values[k] !== form.initial[k]);
const ruleErrors = runRules(schema, form.values);
```

Only five things are stored. Dirty fields and rule errors and whether the form can submit are worked out on every render. The `fieldErrors` slot holds only what rules cannot know. That means async results and server replies and each one is cleared when its field changes. Libraries keep the same split. React Hook Form exposes `isDirty` and `dirtyFields` and `touchedFields` and `errors` on its `formState`.

---

## 3. Layers of Validation

No single place can check everything. Each layer catches what it can as early and as cheaply as it can.

![Browser checks from input attributes come first. Then shared schema rules per field and cross field and conditional rules. Async lookups such as GSTIN come next and server checks have the final say](../images/form-state-and-validation/layers.png)

*Cheap checks run early. The server always checks again.*

| Layer | Runs | Catches | Example |
|---|---|---|---|
| Input attributes | In the browser | Empty and wrong type and too long | required and maxlength and type email |
| Schema rules | In the browser and on the server | Wrong format for one field | A GSTIN must have 15 characters |
| Cross field rules | In the browser and on the server | Fields that disagree | Confirm account number must match |
| Async lookups | A request while typing | Facts held elsewhere | Is this GSTIN registered? |
| Server checks | On submit | Everything and the business rules | This IFSC has no branch |

Input attributes such as `required` and `pattern` feed the browser's constraint validation API. Each input then has a `validity` object and `setCustomValidity` adds your own message. Teams that turn off the browser bubbles with `noValidate` can still read `validity` in code.

Schema rules are best written once and shared with the backend. A schema library such as Zod lets both sides run the same object.

```typescript
export const sellerSchema = z
  .object({
    shop: z.string().trim().min(1, "Enter the shop name"),
    gstRegistered: z.enum(["yes", "no"]),
    gstin: z.string().optional(),
    account: z.string().regex(/^\d+$/, "Use digits only"),
    confirmAccount: z.string(),
    ifsc: z.string().regex(/^[A-Z]{4}0[A-Z0-9]{6}$/, "Enter the 11 character IFSC"),
  })
  .refine((d) => d.account === d.confirmAccount, {
    message: "Account numbers do not match",
    path: ["confirmAccount"],
  });
```

The `path` option puts the cross field error on the confirm field so the user sees it under the right box. Conditional fields need one more rule. A field that is hidden must skip its rules and stay out of the payload. A GSTIN box hidden because the seller is not registered must not block the submit with an error nobody can see.

---

## 4. Async Checks Without Races

An async rule sends a request while the user is still editing. Replies can come back in any order.

![A check for the value ending Z4 takes 900 ms and says not found. A check for the value ending Z5 takes 300 ms and says active at 500 ms. When the old reply arrives the field no longer holds Z4 so the old reply is dropped](../images/form-state-and-validation/race.png)

*A reply counts only if the field still holds the value it checked.*

- **Run sync rules first.** Do not ask the server about a GSTIN that is not even 15 characters.
- **Wait for a pause.** Send the check after the user stops typing for a few hundred milliseconds.
- **Tag each reply.** Keep the value it checked and drop it when the field has moved on.
- **Show a checking state.** Never block typing while a check runs.
- **Check again on submit.** The server repeats the lookup because the browser result may be old.

---

## 5. Server Errors Back on the Field

The server will find problems the client cannot. A good API answers with a 422 status and an error for each field.

```json
{
  "message": "Please fix the highlighted fields",
  "errors": {
    "ifsc": "No branch found for this IFSC",
    "account": "This account is already linked to another shop"
  }
}
```

The client copies each message into `fieldErrors` under the same name. It keeps every value and moves focus to the first field with an error. A message with no field such as a locked account goes in a banner above the form. React Hook Form does this with `setError`. What the client must never do is clear the form or show only something went wrong.

- **Generic Failure**: One toast that says something went wrong. The user cannot tell which field to fix. Some apps even reset the form and the user types everything again.
- **Field Errors**: Each message sits under its own field and every value stays. Focus moves to the first problem. The user fixes one box and submits again.

---

## 6. Dirty Tracking and Unsaved Work

Dirty state answers two questions. Is there anything to save? Will leaving lose work?

- **Disable Save while clean.** Nothing changed so nothing should be sent.
- **Reset after a save.** The saved values become the new initial values. In React Hook Form that is `reset(savedValues)`.
- **Warn before leaving.** Listen for `beforeunload` only while the form is dirty. Browsers show their own generic message and ignore custom text.
- **Guard in app links too.** A router blocker such as `useBlocker` in React Router catches navigation that never unloads the page.

> **Golden Rule**
> 
> Store only the facts that rules cannot work out. Derive everything else from them. The server checks everything again and its errors go back on the exact field.

---

## 7. A Real Story: The Weaver Who Typed It Three Times

Bhagalpur in Bihar is known as the Silk City for its tussar silk. A marketplace startup there helps local weavers sell sarees and stoles online. New sellers fill an onboarding form with their shop name and GST details and bank account. Most do it on budget phones over a weak signal.

Founder Amitabh Choudhary noticed that many weavers started the form and few finished it. The support team heard the same stories. A weaver pasted her GSTIN and fixed one character. An old not found reply then arrived and blocked the form although the number was right. Weavers who chose not registered for GST could not submit at all because the hidden GSTIN box still had to be valid. When the server rejected an IFSC the app showed something went wrong and cleared every field. One weaver typed the whole form three times. Another lost it by pressing Back by mistake.

He asked frontend developer Rashmi Kumari to rebuild the form state.

> 💡 **Step by Step**
> 
> - Rashmi kept only five stored pieces of form state like the ones in section 2. Everything else was worked out on each render.
> - Rules moved into one Zod schema that the backend also ran. A refine rule put the account mismatch on the confirm field.
> - Hidden fields skipped their rules and were left out of the payload.
> - The GSTIN check ran only after the format passed and after a 400 ms pause. Each reply carried the value it checked and was dropped if the field had changed.
> - A 422 reply placed each message on its field and kept every value. Focus moved to the first error.
> - A leave warning turned on while the form was dirty and the router asked before in app navigation.

![Before the fix an old GSTIN reply blocked the form and a hidden field still had to be valid. Server errors cleared the form and Back lost a half filled form. After it replies are checked against the field and hidden fields skip rules and payload. Errors land on the field with values kept and a leave warning shows while the form is dirty](../images/form-state-and-validation/story.png)

*Same fields. Better state underneath them.*

Far more weavers now finished onboarding on the first attempt. Complaints about retyping stopped. The backend still caught a few bad IFSC codes and weavers fixed them in seconds because the message sat right under the box.

---

## 8. Replay the Onboarding Form in JavaScript

This demo builds the Bhagalpur form state in plain JavaScript. It fills the form with a mismatched account number and then changes the state and the GST choice. It races two GSTIN checks and then handles a 422 reply and a save.

The code needs Node.js 18 or newer and uses no packages.

```js
const GSTIN = /^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/;
const IFSC = /^[A-Z]{4}0[A-Z0-9]{6}$/;
const STATE_CODES = { Bihar: "10", Jharkhand: "20" };

const rules = {
  shop: (v) => (v.trim() ? null : "Enter the shop name"),
  gstin: (v, all) => {
    if (!GSTIN.test(v)) return "Enter the 15 character GSTIN";
    const code = v.slice(0, 2);
    return code === STATE_CODES[all.state] ? null : `GSTIN is for state code ${code} and not ${all.state}`;
  },
  account: (v) => (/^\d+$/.test(v) ? null : "Use digits only"),
  confirmAccount: (v, all) => (v === all.account ? null : "Account numbers do not match"),
  ifsc: (v) => (IFSC.test(v) ? null : "Enter the 11 character IFSC"),
};
const visible = (name, values) => name !== "gstin" || values.gstRegistered === "yes";

function createForm(initial) {
  let start = { ...initial };
  let values = { ...initial };
  let touched = new Set();
  let extra = {};
  const errors = () => {
    const out = {};
    for (const [name, rule] of Object.entries(rules)) {
      if (!visible(name, values)) continue;
      const message = rule(values[name], values) ?? extra[name];
      if (message) out[name] = message;
    }
    return out;
  };
  return {
    change(name, value) {
      values = { ...values, [name]: value };
      touched.add(name);
      delete extra[name];
    },
    setFieldError(name, message) {
      extra[name] = message;
      touched.add(name);
    },
    errors,
    shown: () => Object.fromEntries(Object.entries(errors()).filter(([name]) => touched.has(name))),
    dirty: () => Object.keys(values).filter((k) => values[k] !== start[k]),
    payload: () => Object.fromEntries(Object.entries(values).filter(([k]) => visible(k, values) && k !== "confirmAccount")),
    saved() {
      start = { ...values };
      touched = new Set();
      extra = {};
    },
    value: (name) => values[name],
  };
}

const list = (items) => (items.length ? items.join(" and ") : "none");
const report = (form) => {
  console.log(`   dirty fields     ${list(form.dirty())}`);
  const shown = Object.entries(form.shown());
  console.log(`   errors shown     ${shown.length || "none"}`);
  shown.forEach(([name, message]) => console.log(`      ${name.padEnd(15)} ${message}`));
};

const form = createForm({ shop: "", gstRegistered: "yes", gstin: "", state: "Bihar", account: "", confirmAccount: "", ifsc: "" });

console.log("1. A fresh form");
report(form);
console.log(`   errors waiting   ${Object.keys(form.errors()).length} fields fail but none is touched yet`);

console.log("\n2. The weaver fills it in");
form.change("shop", "Tussar House");
form.change("gstin", "10ABCDE1234F1Z5");
form.change("account", "50100234567890");
form.change("confirmAccount", "50100234567809");
form.change("ifsc", "ABCD0001234");
report(form);

console.log("\n3. Cross field and conditional rules");
form.change("confirmAccount", "50100234567890");
form.change("state", "Jharkhand");
report(form);
form.change("gstRegistered", "no");
console.log("   after choosing not registered for GST");
report(form);
console.log(`   payload keys     ${Object.keys(form.payload()).join(" ")}`);
form.change("gstRegistered", "yes");
form.change("state", "Bihar");

console.log("\n4. Two GSTIN checks race");
const registry = { "10ABCDE1234F1Z5": "active" };
const timeline = [];
const check = (gstin, sentAt, takes) => timeline.push({ at: sentAt + takes, gstin, status: registry[gstin] ?? "not found" });
const typed = [
  { at: 0, gstin: "10ABCDE1234F1Z4", takes: 900 },
  { at: 200, gstin: "10ABCDE1234F1Z5", takes: 300 },
];
typed.forEach((t) => check(t.gstin, t.at, t.takes));
const events = [
  ...typed.map((t) => ({ at: t.at, text: `typed ...${t.gstin.slice(-3)} and sent a check`, typed: t.gstin })),
  ...timeline.map((r) => ({ at: r.at, text: `reply for ...${r.gstin.slice(-3)} says ${r.status}`, reply: r })),
].sort((a, b) => a.at - b.at);
let naive = "idle";
let guarded = "idle";
let field = "";
console.log(`   ${"ms".padEnd(5)} ${"event".padEnd(34)} ${"naive".padEnd(11)} guarded`);
for (const e of events) {
  if (e.typed) {
    field = e.typed;
    naive = guarded = "checking";
  } else {
    naive = e.reply.status;
    if (e.reply.gstin === field) guarded = e.reply.status;
  }
  console.log(`   ${String(e.at).padEnd(5)} ${e.text.padEnd(34)} ${naive.padEnd(11)} ${guarded}`);
}

console.log("\n5. The server says no with a 422");
const reply = { status: 422, errors: { ifsc: "No branch found for this IFSC" } };
Object.entries(reply.errors).forEach(([name, message]) => form.setFieldError(name, message));
report(form);
console.log(`   values kept      ifsc ${form.value("ifsc")} and shop ${form.value("shop")}`);

console.log("\n6. The weaver fixes the IFSC and the save succeeds");
form.change("ifsc", "ABCD0004321");
form.saved();
report(form);
```

Save the file as form_state.mjs and run `node form_state.mjs` in a terminal.

```plaintext
1. A fresh form
   dirty fields     none
   errors shown     none
   errors waiting   4 fields fail but none is touched yet

2. The weaver fills it in
   dirty fields     shop and gstin and account and confirmAccount and ifsc
   errors shown     1
      confirmAccount  Account numbers do not match

3. Cross field and conditional rules
   dirty fields     shop and gstin and state and account and confirmAccount and ifsc
   errors shown     1
      gstin           GSTIN is for state code 10 and not Jharkhand
   after choosing not registered for GST
   dirty fields     shop and gstRegistered and gstin and state and account and confirmAccount and ifsc
   errors shown     none
   payload keys     shop gstRegistered state account ifsc

4. Two GSTIN checks race
   ms    event                              naive       guarded
   0     typed ...1Z4 and sent a check      checking    checking
   200   typed ...1Z5 and sent a check      checking    checking
   500   reply for ...1Z5 says active       active      active
   900   reply for ...1Z4 says not found    not found   active

5. The server says no with a 422
   dirty fields     shop and gstin and account and confirmAccount and ifsc
   errors shown     1
      ifsc            No branch found for this IFSC
   values kept      ifsc ABCD0001234 and shop Tussar House

6. The weaver fixes the IFSC and the save succeeds
   dirty fields     none
   errors shown     none
```

Here is what each part of the code does.

1. **rules.** Sync and cross field rules. The GSTIN rule checks the format and then that its first two digits match the chosen state.
2. **visible.** Hides the GSTIN field when the seller is not registered.
3. **createForm.** Keeps the typed values and a starting copy and the touched set and outside errors. Errors and dirty fields are worked out on demand.
4. **payload.** Sends only visible fields and leaves out the confirm field.
5. **The race.** Two checks on a fake clock. The guarded version drops a reply whose value no longer matches the field.

The fresh form fails four rules but shows nothing because nothing is touched. The mismatch error sits on the confirm field. GSTIN numbers for Bihar start with 10 so picking Jharkhand puts an error on the GSTIN. Choosing not registered removes that error and drops the GSTIN from the payload. The naive check ends on not found while the guarded one stays active. The 422 message lands on the IFSC with every value kept and the save clears all dirty fields.

Try these changes yourself.

1. Type the old account number back and check that the field is no longer dirty.
2. Add a PIN code rule for six digits and leave the field empty.
3. Make the second GSTIN check slower than the first and see both versions agree.

---

## 9. Common Mistakes

These mistakes make forms lose data or block users for no reason.

- Storing errors and dirty flags instead of working them out from values.
- Validating hidden fields and sending them in the payload.
- Trusting the last async reply instead of the one for the current value.
- Showing a generic failure and clearing the form on a server error.
- Forgetting to reset initial values after a successful save.
- Checking rules only in the browser and skipping them on the server.

---

## 10. Interview Questions

These questions check whether you can design the state behind a form.

| Question | Short Answer |
|---|---|
| What should form state store? | What the user typed and what was loaded and which fields were visited. Also errors from async checks or the server. The rest is worked out. |
| How do you know a form is dirty? | Compare current values with initial values. Typing the old value back makes it clean again. |
| Where does validation run? | In the browser for quick feedback and always again on the server which has the final say. |
| How do you show a cross field error? | Run the rule on the whole form and attach the message to the field the user should fix. |
| How do you avoid async validation races? | Debounce and tag each reply with the value it checked. Drop replies for older values. |
| What do you do with a 422 reply? | Put each message on its field and keep all values. Focus the first error and show general errors in a banner. |
| How do you protect unsaved work? | Warn with beforeunload while dirty and block in app navigation with a router guard. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Store typed values and loaded values and visited fields and outside errors.
- Work out dirty fields and rule errors on every render.
- Validate in layers and let the server check everything again.
- Hidden fields skip their rules and stay out of the payload.
- Drop any async reply that was checking an older value.
- Map server errors to fields and keep every value the user typed.

The next lesson **Undo and Redo** shows how to keep a history of changes so users can step back and forward through their edits.
