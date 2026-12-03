# Building Reusable Form Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/building-reusable-form-components

Open any school or bank or insurance app and you will find forms everywhere. Sign up and profile and address and payment and complaint. When every form is written by hand the same bugs return in new shapes. A label is not tied to its input. A phone rule accepts nine digits in one place and ten in another. An error appears at the top of a long page where nobody on a phone can see it. **Reusable form components** fix this at the source. You build a small form kit once and every form in the product is put together from its parts.

![Admission and fee concession and bus pass forms sit on top of useForm. Below it the field wiring ties labels and errors to inputs. TextField and DateField and SelectField sit over shared rules](../images/building-reusable-form-components/overview.png)

*Every form screen is a thin layer over one shared kit.*

This lesson splits a form kit into four parts and shows what each part owns and when an error should appear and what happens on Submit. You will read how a school software company in Jabalpur rebuilt four parent forms on one kit. A demo then runs a tiny kit in plain JavaScript.

---

## 1. Understanding Form Kits

These words come up whenever a team builds forms from shared parts.

- **Input primitive:** A thin wrapper over a native input or select. It adds the product's look and passes every other attribute through.
- **Field wiring:** Code that links a label and an input and a hint and an error with ids so assistive technology reads them as one unit.
- **Accessible name:** The text a screen reader announces for a control. For an input it usually comes from a label tied to it.
- **Validation rule:** A small function that takes a value and returns an error message when the value is wrong.
- **Schema:** The list of fields in one form with the rules for each of them.
- **Touched:** A flag that says the user has visited a field and left it. Most kits wait for it before showing an error.
- **Form hook:** A hook such as useForm that keeps the values and errors and touched flags of a whole form and runs the submit.

> 💡 **Think of It Like This**
> 
> Think about the OMR answer sheets used in board exams and entrance tests across India. One press prints sheets for many exams and each exam picks the blocks it needs. One wants a roll number and a booklet series. Another wants a centre code.
> 
> Yet every block follows the same rules. The label is printed above the bubbles. A short line asks you to fill each bubble fully with a blue or black ball pen. The scanner reads every sheet the same way and flags a badly filled block the same way. Nobody draws new bubbles for a new exam.
> 
> **The printed block is the Field wiring. The bubbles are the input primitives. A shared rule is the line about filling bubbles fully. The scanner is the form hook. Each exam choosing its blocks is a schema.**

---

## 2. The Four Parts of a Form Kit

Each part has one job. None of them knows the business of a particular form.

| Part | Its Job | It Must Not |
|---|---|---|
| Input primitives | The look of input and select and textarea | Swallow native attributes such as inputMode or autoComplete |
| Field wiring | Tie the label and hint and error to the input | Decide when an error is shown |
| Shared rules | Return one clear message for one bad value | Know which form they run in |
| Form hook | Track values and errors and touched flags and run the submit | Draw anything on the screen |

A useful test is to ask who would change a piece of code. A designer changes the primitives. An accessibility fix lands in the wiring. A screen changes only when its own fields change.

- **What the Kit Owns**: Label wiring and error display. The common rules for mobile numbers and dates and required fields. Focus on the first field with an error. Blocking a second submit while one is running.
- **What Each Form Owns**: Which fields appear and in what order. The layout of the page. Rules that belong to one business case such as a sibling discount. The API call that saves the data.

---

## 3. Building the Field Wiring

The wiring is the heart of the kit. Get it right once and every form gets proper labels and readable errors without extra work.

![The label points at the input id. The input carries aria-invalid when the value fails. The ids of the hint and the error are listed in aria-describedby](../images/building-reusable-form-components/field-anatomy.png)

*Four elements and three ids turn into one field a screen reader understands.*

Here the wiring is a small hook. Every field type in the kit calls it so the ids are built the same way everywhere.

```js
function useFieldIds({ hint, error }) {
  const id = useId();
  const hintId = hint ? `${id}-hint` : undefined;
  const errorId = error ? `${id}-error` : undefined;
  return {
    id,
    hintId,
    errorId,
    inputProps: {
      id,
      "aria-describedby": [hintId, errorId].filter(Boolean).join(" ") || undefined,
      "aria-invalid": error ? true : undefined,
    },
  };
}

function TextField({ label, hint, error, ...rest }) {
  const f = useFieldIds({ hint, error });
  return (
    <div className="field">
      <label htmlFor={f.id}>{label}</label>
      <input {...rest} {...f.inputProps} />
      {hint && <p id={f.hintId} className="field-hint">{hint}</p>}
      {error && <p id={f.errorId} className="field-error">{error}</p>}
    </div>
  );
}
```

Three details do the real work. The label uses `htmlFor` so a tap on the label focuses the input and a screen reader uses the label as the field's name. The hint and the error are listed in `aria-describedby` so they are read after the name. Finally `aria-invalid` tells assistive technology that the value failed a check.

The `...rest` spread matters too. A phone field built on TextField can still pass `type="tel"` and `inputMode="numeric"` and `autoComplete="tel"`. Phones then show the number pad and offer the saved number.

Keep the error as text right under its own field. Red borders help sighted users but colour alone carries no meaning for a screen reader or a colour blind parent.

---

## 4. Rules Written Once

Validation rules are plain functions. Each takes a value and returns a message when it is wrong. Kept outside components they give every form the same check and the same words.

```js
export const rules = {
  required: (what) => (v) => (v?.trim() ? null : `Enter the ${what}`),
  mobile: () => (v) =>
    /^[6-9]\d{9}$/.test(v.replace(/\s/g, "")) ? null : "Enter a 10 digit mobile number",
  maxLength: (n) => (v) => (v.length <= n ? null : `Use ${n} characters or fewer`),
};

export const busPassSchema = {
  stop: { label: "Bus stop", rules: [rules.required("bus stop")] },
  parentMobile: { label: "Parent mobile", rules: [rules.required("mobile number"), rules.mobile()] },
};
```

Indian mobile numbers have ten digits and begin with 6 or 7 or 8 or 9. That check now lives in one file and one edit would fix every form. Write each message as an instruction. Enter a 10 digit mobile number tells the parent what to fix. Invalid input tells them nothing. Libraries such as Zod and Yup express the same idea as a schema object. The idea matters more than the library.

Rules decide what is wrong. The kit also has to decide when to say it.

| When to Check | What Goes Well | What Goes Wrong |
|---|---|---|
| When the user leaves the field | The user has finished a thought | A fixed error stays until the next blur |
| Only on submit | Nothing interrupts typing | All the bad news arrives at the end |
| On leave first and then on every key | Quiet while typing and quick to clear | A little more state to track |

![A fresh field stays quiet while the user types. Leaving it marks it touched and checks it. After that every key checks it again so the error clears once the value is fixed](../images/building-reusable-form-components/timing.png)

*Quiet on the first pass. Quick to forgive after that.*

Most good kits use the last row. Nobody sees an error halfway through a number. Once an error shows it clears the moment the tenth digit arrives.

---

## 5. The Form Hook and the Submit

The hook holds the state of the whole form so no screen has to rebuild it. Errors are worked out from the values on each render instead of being stored twice.

```js
function useForm(schema, onSave) {
  const names = Object.keys(schema);
  const [values, setValues] = useState(() => Object.fromEntries(names.map((n) => [n, ""])));
  const [touched, setTouched] = useState({});
  const [submitting, setSubmitting] = useState(false);
  const errors = checkAll(schema, values);

  const field = (name) => ({
    name,
    label: schema[name].label,
    value: values[name],
    error: touched[name] ? errors[name] : undefined,
    onChange: (e) => setValues((old) => ({ ...old, [name]: e.target.value })),
    onBlur: () => setTouched((old) => ({ ...old, [name]: true })),
  });

  async function handleSubmit(e) {
    e.preventDefault();
    if (submitting) return;
    const formEl = e.currentTarget;
    setTouched(Object.fromEntries(names.map((n) => [n, true])));
    const firstBad = names.find((n) => errors[n]);
    if (firstBad) return formEl.elements.namedItem(firstBad)?.focus();
    setSubmitting(true);
    try {
      await onSave(values);
    } finally {
      setSubmitting(false);
    }
  }

  return { field, handleSubmit, submitting };
}
```

A screen now only lists its fields and says what to do on save.

```js
function BusPassForm() {
  const form = useForm(busPassSchema, saveBusPass);
  return (
    <form onSubmit={form.handleSubmit} noValidate>
      <TextField {...form.field("stop")} />
      <TextField {...form.field("parentMobile")} type="tel" inputMode="numeric" autoComplete="tel" />
      <button type="submit" disabled={form.submitting}>Apply for the pass</button>
    </form>
  );
}
```

The `noValidate` attribute turns off the browser's own error bubbles so parents see one consistent set of messages. The submit path below is the same for every form in the product.

![On Submit the hook ignores the tap if a request is running. Otherwise it touches and checks every field. With an error it shows all errors and focuses the first. With none it turns off the button and sends](../images/building-reusable-form-components/submit-flow.png)

*One submit path for every form in the product.*

Moving focus matters most on phones. On a long form the first error is often scrolled out of sight. Focus brings it into view and a screen reader reads its label and message together. React Hook Form and Formik give you this hook ready made. React Hook Form keeps inputs uncontrolled by default and reads them through refs. Formik keeps the values in React state. Your field wiring and rules can sit on top of either one.

> **Golden Rule**
> 
> Put every label and error and rule in the kit once. A form screen should only list the fields it needs and say what happens on save.

---

## 6. A Real Story: The Submit Button That Did Nothing

Jabalpur sits on the Narmada and is known for the marble rocks at Bhedaghat. A software company there sells a school management app to about sixty private schools in the region. Parents use it on their phones for four forms. There is a nursery admission form and a fee concession request and a school bus pass and a leave note.

Four developers had built the four forms over three years. Every admission season the school offices got the same calls. Parents said the Submit button did nothing. In fact the form had found an error and shown it at the top of a long page that was off screen. The bus pass form accepted a nine digit mobile number so the SMS with the pass never reached some parents. A father in Katni who uses a screen reader wrote that the admission form read every box as edit text with no name. None of its labels were tied to their inputs.

Product manager Shraddha Chouksey asked frontend developer Aakash Soni to stop fixing the forms one by one.

> 💡 **Step by Step**
> 
> - Aakash built TextField and DateField and SelectField on one useFieldIds hook so every label and hint and error was tied to its input.
> - He moved the mobile rule and the age rule and the required rule into one rules file with plain instructions as messages.
> - A new useForm hook checked a field when the parent left it and then on every key until it was fixed.
> - On submit the hook touched every field and moved focus to the first one with an error.
> - The button turned off while a request was running so a double tap sent one request.
> - Each of the four forms became a schema and a short layout file.

![Before the change the four forms were built four ways. The bus pass took nine digits and errors hid at the top and labels were loose. After it one kit with one mobile rule sits under all four. Focus jumps to the first broken field and every label is tied](../images/building-reusable-form-components/story.png)

*Same four forms. One kit underneath.*

The rewrite took two sprints. The next admission season brought far fewer calls about a dead Submit button. No form could save a short number any more. The father in Katni now heard Date of birth and the age message read out together. A fifth form for sports day later took Aakash one afternoon.

---

## 7. A Tiny Form Kit in JavaScript

This demo builds a small form kit with no React and no DOM. Two forms share one mobile rule and you can see when an error appears. A submit with gaps comes next along with the markup the wiring produces. A double tap on Submit closes the run.

The code needs Node.js 18 or newer and uses no packages.

```js
const rules = {
  required: (label) => (v) => (String(v ?? "").trim() ? null : `Enter the ${label}`),
  mobile: () => (v) => (/^[6-9]\d{9}$/.test(String(v).replace(/\s/g, "")) ? null : "Enter a 10 digit mobile number"),
  ageOn: (onDate, min, max) => (v) => {
    if (!v) return null;
    const [y, m, d] = v.split("-").map(Number);
    const [ty, tm, td] = onDate.split("-").map(Number);
    const age = ty - y - (tm < m || (tm === m && td < d) ? 1 : 0);
    return age >= min && age <= max ? null : `Child must be ${min} to ${max} years old on ${onDate}`;
  },
};

function createForm(schema) {
  const names = Object.keys(schema);
  const values = Object.fromEntries(names.map((n) => [n, ""]));
  const touched = {};
  const errors = {};
  let submitting = false;

  const check = (name) => {
    errors[name] = null;
    for (const rule of schema[name].rules) {
      const msg = rule(values[name]);
      if (msg) {
        errors[name] = msg;
        break;
      }
    }
  };

  return {
    values,
    change(name, value) {
      values[name] = value;
      if (touched[name]) check(name);
    },
    blur(name) {
      touched[name] = true;
      check(name);
    },
    fieldProps(name) {
      const id = `f-${name}`;
      const error = touched[name] ? errors[name] : null;
      const describedBy = [schema[name].hint && `${id}-hint`, error && `${id}-error`].filter(Boolean).join(" ");
      return {
        label: `<label for="${id}">${schema[name].label}</label>`,
        input: `<input id="${id}" name="${name}"${error ? ' aria-invalid="true"' : ""}${describedBy ? ` aria-describedby="${describedBy}"` : ""}>`,
        error,
      };
    },
    async submit(send) {
      if (submitting) return { status: "ignored because a submit is running" };
      names.forEach((n) => {
        touched[n] = true;
        check(n);
      });
      const firstBad = names.find((n) => errors[n]);
      if (firstBad) return { status: "blocked", focus: `f-${firstBad}`, errors: names.filter((n) => errors[n]).map((n) => `${n}: ${errors[n]}`) };
      submitting = true;
      const reply = await send({ ...values });
      submitting = false;
      return { status: "sent", reply };
    },
  };
}

const admission = createForm({
  child: { label: "Child's full name", rules: [rules.required("child's name")] },
  dob: { label: "Date of birth", hint: "As written on the birth certificate", rules: [rules.required("date of birth"), rules.ageOn("2026-06-01", 3, 6)] },
  parentMobile: { label: "Parent mobile", hint: "We send the admission SMS here", rules: [rules.required("mobile number"), rules.mobile()] },
});
const busPass = createForm({
  stop: { label: "Bus stop", rules: [rules.required("bus stop")] },
  parentMobile: { label: "Parent mobile", rules: [rules.required("mobile number"), rules.mobile()] },
});

console.log("1. One mobile rule shared by two forms");
for (const [label, form] of [["admission", admission], ["bus pass ", busPass]]) {
  form.change("parentMobile", "98260 1234");
  form.blur("parentMobile");
  console.log(`   ${label}  98260 1234  ->  ${form.fieldProps("parentMobile").error}`);
}

console.log("\n2. When the error shows up");
const fresh = createForm({ parentMobile: { label: "Parent mobile", rules: [rules.mobile()] } });
const steps = [["type", "98"], ["blur"], ["type", "98260"], ["type", "9826012345"]];
for (const [action, text] of steps) {
  if (action === "type") fresh.change("parentMobile", text);
  else fresh.blur("parentMobile");
  const shown = fresh.fieldProps("parentMobile").error ?? "no error shown";
  console.log(`   ${(action === "type" ? `types ${text}` : "leaves the field").padEnd(18)}  ${shown}`);
}

console.log("\n3. Parent presses Submit with gaps");
admission.change("child", "Ira Tiwari");
admission.change("dob", "2019-03-14");
const blocked = await admission.submit(async () => "unused");
console.log(`   status ${blocked.status}  focus moves to #${blocked.focus}`);
blocked.errors.forEach((e) => console.log(`   ${e}`));

console.log("\n4. What the invalid field renders");
const props = admission.fieldProps("dob");
console.log(`   ${props.label}`);
console.log(`   ${props.input}`);

console.log("\n5. Fixed values and a double tap on Submit");
admission.change("dob", "2021-08-02");
admission.change("parentMobile", "98260 12345");
const server = async (data) => `saved ${data.child} born ${data.dob}`;
const [first, second] = await Promise.all([admission.submit(server), admission.submit(server)]);
console.log(`   first tap   ${first.status}  ${first.reply}`);
console.log(`   second tap  ${second.status}`);
```

Save the file as form_kit.mjs and run `node form_kit.mjs` in a terminal.

```plaintext
1. One mobile rule shared by two forms
   admission  98260 1234  ->  Enter a 10 digit mobile number
   bus pass   98260 1234  ->  Enter a 10 digit mobile number

2. When the error shows up
   types 98            no error shown
   leaves the field    Enter a 10 digit mobile number
   types 98260         Enter a 10 digit mobile number
   types 9826012345    no error shown

3. Parent presses Submit with gaps
   status blocked  focus moves to #f-dob
   dob: Child must be 3 to 6 years old on 2026-06-01
   parentMobile: Enter a 10 digit mobile number

4. What the invalid field renders
   <label for="f-dob">Date of birth</label>
   <input id="f-dob" name="dob" aria-invalid="true" aria-describedby="f-dob-hint f-dob-error">

5. Fixed values and a double tap on Submit
   first tap   sent  saved Ira Tiwari born 2021-08-02
   second tap  ignored because a submit is running
```

Here is what each part of the code does.

1. **rules.** Three shared rules. Each returns a message for a bad value and nothing for a good one.
2. **createForm.** Keeps values and touched flags and errors. It checks a field on blur and then on every change.
3. **fieldProps.** Builds the label and input markup with aria-invalid and aria-describedby.
4. **submit.** Touches every field and returns the first one with an error to focus. A flag ignores a second submit while one is running.

Both forms reject the nine digit number with the same words. The fresh field stays quiet while 98 is typed and speaks only after the parent leaves it. Submit is blocked and focus goes to the date of birth because Ira would be seven on 1 June. The double tap sends one request.

Try these changes yourself.

1. Add a rule that the child's name holds only letters and spaces and type a digit into it.
2. Change the age window to 2 to 5 and pick a date of birth that passes.
3. Remove the submitting flag and watch the second tap send a second request.

---

## 8. Common Mistakes

These mistakes show up in most products with many forms.

- Copying an old form and editing it instead of building a kit.
- Using placeholder text as the only label. It vanishes as soon as the user types.
- Showing an error on the first key press in a fresh field.
- Marking errors with colour only or with text that is not tied to its field.
- A field component that drops native attributes such as inputMode and autoComplete.
- Putting a rule that belongs to one form inside the shared kit.

---

## 9. Interview Questions

These questions check whether you can design a kit and not just one form.

| Question | Short Answer |
|---|---|
| What goes into a reusable form kit? | Input primitives and the code that wires labels and errors. Then shared rules and a hook for the form state. |
| How do you tie an error message to its input? | Give the message an id and list it in aria-describedby on the input. Set aria-invalid when the value fails. |
| When should a field show its error? | After the user leaves it once. From then on check on every key so the error clears quickly. |
| What should happen when Submit finds errors? | Touch every field and show all errors and move focus to the first field with an error. |
| Why not use the placeholder as the label? | It disappears while typing and is not a dependable accessible name. |
| How do you stop a double submit? | Track a submitting flag and disable the button and ignore the handler while a request runs. |
| Which rules belong in the shared kit? | Only rules that many forms share. A rule for one business case belongs in that form's schema. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A form kit has primitives and wiring and rules and a form hook.
- The wiring ties the label and hint and error to the input with ids.
- Rules are small functions that return a clear instruction.
- Check a field after the first blur and then on every key.
- On submit touch every field and focus the first one with an error.
- Turn off Submit while a request is running.

The next lesson **Dependency Injection in Frontend** shows how components receive services such as an API client instead of importing them directly.
