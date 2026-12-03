# Functional and Non Functional Requirements for UI

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/functional-and-non-functional-requirements-for-ui

Every UI feature has two kinds of requirements. The first kind says what the screen must offer. A patient picks a doctor and a slot and pays. The second kind says how well it must do it. The slots appear within three seconds on a cheap phone and every button works with a keyboard. Most teams write the first list carefully and forget the second. Yet users judge a product mostly by the second list.

![Functional requirements say what it does. A patient picks a doctor and a free slot and pays and sees a confirmation. Non functional requirements say how well it does it. Slots appear within 3 s on 4G and every action works with a keyboard and the layout survives text at double size](../images/functional-and-non-functional-requirements-for-ui/overview.png)

*What it does on the left. How well on the right.*

This lesson explains both kinds of requirements and how to write them for a UI feature. You will learn to turn vague words like fast into numbers you can test. Then you will read about a booking app that passed every test and still failed its patients. A small JavaScript checker at the end shows why a feature is not done until both lists pass.

---

## 1. Understanding the Two Kinds

These words come up whenever a team talks about requirements.

- **Requirement:** A statement the finished feature must satisfy. If it is not met the work is unfinished.
- **Functional requirement:** Something the user can do or the screen must show. It is about behaviour.
- **Non functional requirement:** A quality the feature must have such as speed or accessibility or security. It is about how well the behaviour works.
- **Measurable:** Written with a number or a clear test so two people agree on whether it passed.
- **Target:** The number a quality must reach such as three seconds or zero keyboard failures.
- **Budget:** A hard limit on something that slows the page such as kilobytes of JavaScript.

> 💡 **Think of It Like This**
> 
> Think about buying a ceiling fan for your shop. Every fan in the showroom spins and moves air. That is the functional requirement and they all meet it.
> 
> Then summer comes. One fan hums loudly and wobbles at top speed. When the voltage drops in the evening it slows to a crawl. The other fan stays silent and steady and keeps turning on low voltage.
> 
> Both fans did the basic job of a fan. Only one did it well. You find out the difference after you have paid and fixed it to the ceiling.
> 
> **Spinning is the functional requirement. Quiet and steady on low voltage are the non functional ones. Users feel the second kind every single day.**

---

## 2. Functional Requirements: What the UI Does

Functional requirements describe the feature from the user's side. Write each one as something a person can do or see.

1. A patient can search for a doctor by name or speciality.
2. A patient can see free slots for the next seven days.
3. A patient can hold a slot while paying.
4. A patient sees a confirmation with the doctor and the time.
5. A patient gets an SMS reminder before the visit.

Each line starts with the user and a verb. Each one can be checked with a yes or no. Keep the list to the in scope items from the previous lesson. Four to six lines is enough for a design round.

---

## 3. Non Functional Requirements: How Well It Works

Quality requirements fall into a few families. Not every family matters for every feature but you should think through all of them.

| Family | The Question It Asks | Example for a Booking Screen |
|---|---|---|
| Performance | How fast does it load and respond? | Slots on screen in under 3 s over 4G |
| Accessibility | Can everyone use it? | Keyboard and screen reader users can finish every step |
| Reliability | What happens when things fail? | A failed payment never loses the held slot silently |
| Offline | Does anything work without a signal? | Upcoming visits stay readable offline |
| Security and privacy | What must stay safe? | Card details never touch browser storage |
| Language support | Which languages and scripts appear? | Tamil and English labels fit every button |
| Device support | Which screens and browsers count? | Works from a small phone to a clinic desktop |

The next lesson covers devices and networks and browsers in depth. Here it is enough to know they belong on the quality list.

---

## 4. Make Every Quality Measurable

Words like fast and accessible feel clear until two people argue about them. A number ends the argument.

![Vague words become measurable targets. Fast becomes slots visible within 3 s on a 4G phone. Accessible becomes every action works with keyboard only. Work offline becomes booked visits readable with no signal. Secure becomes no card details kept in browser storage](../images/functional-and-non-functional-requirements-for-ui/measurable.png)

*Swap every vague word for a number or a clear test.*

A measurable target also tells you what to design. Three seconds on a 4G phone rules out a heavy bundle on first load. Keyboard only rules out clickable boxes that are not real buttons. The number shapes the architecture before you draw a single component.

> **Golden Rule**
> 
> If a quality has no number then nobody can tell whether it passed. Give every quality on the list a target and say where you will measure it.

---

## 5. Different Products Stress Different Qualities

You cannot give every quality top priority. Pick the two or three that matter most for this product and say why.

![A news article page cares most about fast first load and search engine reach. A chat screen cares about instant send and working offline. A money transfer form cares about security and accessibility. A photo editor in the browser cares about smooth drag at 60 frames a second](../images/functional-and-non-functional-requirements-for-ui/priority.png)

*The prompt decides which qualities lead.*

Saying this out loud is a strong signal in an interview. It shows that you know trade offs exist. A chat screen can accept a slightly heavier first load if sending feels instant. A news page cannot.

---

## 6. Writing Both Lists in the Interview

In a design round both lists fit in one corner of the board. Write them right after scope and before the component tree.

```plaintext
FUNCTIONAL
  1. Search doctors by name or speciality
  2. See free slots for the next 7 days
  3. Hold a slot and pay
  4. See a confirmation with doctor and time

NON FUNCTIONAL (top three first)
  1. Slots visible within 3 s on a mid range phone over 4G
  2. Every action works with keyboard and screen reader
  3. Layout survives text at 200% and Tamil labels
  4. Less than 170 KB of JavaScript on first load
  5. Upcoming visits readable offline
```

Notice that each quality line has a number or a clear test. Notice also that the top three come first. When time runs short you design for those and mention the rest.

---

## 7. A Real Story: Every Test Passed and Patients Still Called

A health tech startup in Chennai builds appointment booking for clinics across Tamil Nadu. Patients book a doctor on the web and get an SMS with the time.

Frontend developer Karthik Subramanian built the booking flow in a month. QA lead Divya Raghavan tested every functional requirement and every test passed. The launch went out on a Monday.

By Friday the clinics reported more phone calls and not fewer. Elderly patients had large text turned on and the slot grid broke into a mess. A screen reader user could not choose a slot at all because the slots were clickable boxes and not buttons. At clinics in small towns the page took nine seconds to show anything. Tamil labels spilled out of buttons that were sized for English.

![Every functional test passed. Pick a doctor and pick a slot and pay and confirm and the SMS all passed. Real patients saw the slot grid break with large text and a screen reader could not choose a slot. The page took 9 s at a town clinic and Tamil labels spilled out of buttons](../images/functional-and-non-functional-requirements-for-ui/story.png)

*Four passed tests. Four failures that no test was checking.*

Nothing on the functional list was broken. The team had simply never written the second list. Divya and Karthik sat down and wrote it with numbers.

> 💡 **Step by Step**
> 
> - Slots must be visible within three seconds on a mid range phone over 4G. Karthik moved the payment code into a chunk that loads only after a slot is chosen.
> - Every action must work with a keyboard and a screen reader. Each slot became a real button with a label such as Dr Lakshmi Monday 10:30.
> - The layout must survive text at 200%. The grid switched to a flexible list on narrow screens.
> - Tamil and English labels must fit every button. Buttons grew with their text instead of using a fixed width.
> - Divya added each target to her test sheet so a release could not ship without them.

Every target now goes through the same loop before a release.

![Write the quality with a number. Design for that number. Measure on a real cheap phone. If the target is met ship it. If not fix the design and measure again](../images/functional-and-non-functional-requirements-for-ui/loop.png)

*Write the number and design for it and measure it and only then ship.*

Three weeks later phone calls to the clinics had fallen back below their old level. Online bookings from patients over sixty went up the most.

---

## 8. Check Both Lists in JavaScript

This demo models the booking feature from the story. It checks the functional list and the quality targets for two builds. One is the launch build and one is the build after the fixes.

The code needs Node.js 18 or newer and uses no packages.

```js
const FUNCTIONAL = [
  "Patient picks a doctor",
  "Patient picks a free slot",
  "Patient pays and sees a confirmation",
  "Patient gets an SMS with the time",
];

const NON_FUNCTIONAL = [
  { text: "Slots visible on a mid range phone over 4G", max: 3000, unit: "ms" },
  { text: "Feedback after tapping a slot", max: 200, unit: "ms" },
  { text: "Actions that fail with a keyboard only", max: 0, unit: "" },
  { text: "Text size the layout survives", min: 200, unit: "%" },
  { text: "JavaScript sent on first load", max: 170, unit: "KB" },
];

function check(title, functionalPassed, measured) {
  console.log(title);
  const fPass = functionalPassed.filter(Boolean).length;
  console.log(`  functional      ${fPass} of ${FUNCTIONAL.length} pass`);
  let nPass = 0;
  NON_FUNCTIONAL.forEach((req, i) => {
    const value = measured[i];
    const ok = req.max !== undefined ? value <= req.max : value >= req.min;
    if (ok) nPass++;
    const target = req.max !== undefined ? `<= ${req.max}${req.unit}` : `>= ${req.min}${req.unit}`;
    console.log(`  ${ok ? "PASS" : "FAIL"}  ${req.text.padEnd(44)} measured ${String(value + req.unit).padStart(7)}  target ${target}`);
  });
  const done = fPass === FUNCTIONAL.length && nPass === NON_FUNCTIONAL.length;
  console.log(`  non functional  ${nPass} of ${NON_FUNCTIONAL.length} pass`);
  console.log(`  feature done: ${done ? "yes" : "no"}\n`);
}

check("Launch build", [true, true, true, true], [9200, 140, 3, 130, 410]);
check("After the fixes", [true, true, true, true], [2600, 120, 0, 200, 150]);
```

Save the file as requirements_check.mjs and run `node requirements_check.mjs` in a terminal.

```plaintext
Launch build
  functional      4 of 4 pass
  FAIL  Slots visible on a mid range phone over 4G   measured  9200ms  target <= 3000ms
  PASS  Feedback after tapping a slot                measured   140ms  target <= 200ms
  FAIL  Actions that fail with a keyboard only       measured       3  target <= 0
  FAIL  Text size the layout survives                measured    130%  target >= 200%
  FAIL  JavaScript sent on first load                measured   410KB  target <= 170KB
  non functional  1 of 5 pass
  feature done: no

After the fixes
  functional      4 of 4 pass
  PASS  Slots visible on a mid range phone over 4G   measured  2600ms  target <= 3000ms
  PASS  Feedback after tapping a slot                measured   120ms  target <= 200ms
  PASS  Actions that fail with a keyboard only       measured       0  target <= 0
  PASS  Text size the layout survives                measured    200%  target >= 200%
  PASS  JavaScript sent on first load                measured   150KB  target <= 170KB
  non functional  5 of 5 pass
  feature done: yes
```

Here is what each part of the code does.

1. **FUNCTIONAL.** The four actions a patient must be able to finish.
2. **NON_FUNCTIONAL.** Five qualities. Each one has a target written as a maximum or a minimum with a unit.
3. **check.** Counts passing functional items and compares every measured value with its target.
4. **The two runs.** Real looking numbers from the launch build and from the build after the fixes.

The launch build passes all four functional items and only one of five qualities. The checker says the feature is not done. That matches what the clinics felt. The second build passes everything and only then is the feature done.

Try these changes yourself to see how strict targets behave.

1. Set the first measured value in the second run to 3100 and watch the feature fail again.
2. Add a target for the time to show the confirmation after payment.
3. Change the JavaScript budget to 120 KB and decide what you would remove to meet it.

---

## 9. Common Mistakes

These mistakes leave the second list empty or useless.

- Writing only what the feature does and nothing about how well.
- Using words like fast and smooth with no number attached.
- Giving every quality top priority so none of them leads.
- Testing qualities only on a new laptop and office WiFi.
- Treating accessibility as a nice extra instead of a requirement.
- Writing targets once and never measuring them again.

---

## 10. Interview Questions

These questions check whether the two kinds of requirements are clear to you.

| Question | Short Answer |
|---|---|
| What is a functional requirement? | Something the user can do or the screen must show. |
| What is a non functional requirement? | A quality such as speed or accessibility or security that says how well it works. |
| How do you make fast measurable? | Give a number and a condition such as under 3 s on a 4G phone. |
| Why pick only two or three top qualities? | Qualities trade against each other and the product decides which ones lead. |
| Which qualities lead for a chat screen? | Instant send and working offline. |
| When is a UI feature done? | When both the functional list and the quality targets pass. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Functional requirements say what the UI does.
- Non functional requirements say how well it does it.
- Write functional items as a user and a verb.
- Give every quality a number or a clear test.
- Pick the top two or three qualities for this product and say why.
- A feature is done only when both lists pass.

The next lesson **Device, Network and Browser Constraints** looks closely at the phones and networks and browsers that decide many of these targets.
