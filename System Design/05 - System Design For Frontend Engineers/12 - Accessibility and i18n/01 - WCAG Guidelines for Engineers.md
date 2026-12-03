# WCAG Guidelines for Engineers

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/wcag-guidelines-for-engineers

This lesson opens the Accessibility and i18n module. **Motion and Animation Guidelines** already touched a few WCAG rules about movement. Now we step back and look at the whole standard. WCAG tells you what good looks like in testable terms.

![The four POUR principles of WCAG on the left with what each one asks of an engineer on the right](../images/wcag-guidelines-for-engineers/overview.png)

*Four principles sit at the top of WCAG.*

We cover who accessibility serves and how WCAG is organised. Then come levels and the new 2.2 criteria and the laws. We close with a checklist and the definition of done.

---

## 1. Understanding the Terms

These words come up all through this module.

- **WCAG:** Web Content Accessibility Guidelines published by the W3C.
- **POUR:** The four principles called Perceivable and Operable and Understandable and Robust.
- **Success criterion:** One testable rule with a number like 2.1.1 and a level.
- **Conformance level:** A is the floor and AA is the usual target while AAA is the strictest.
- **VPAT:** A standard template a vendor fills in to report how a product conforms.

> 💡 **Think of It Like This**
> 
> Think about a new government school building going up in Wardha.
> 
> The contractor does not guess how steep the ramp should be. The building rules fix the slope and the door width and the handrails. An inspector walks through with a checklist before the gates open.
> 
> **WCAG is that rule book for web pages. Your audit is the inspector's walk.**

---

## 2. Who Accessibility Serves

Disability is far more common than most teams assume.

- **Blind and low vision users** rely on screen readers and zoom and strong contrast.
- **Deaf and hard of hearing users** need captions and transcripts for audio.
- **Users with motor disabilities** use a keyboard or switch or voice instead of a mouse.
- **Users with cognitive differences** need plain language and predictable layouts.
- **Temporary and situational limits** include a broken arm or a phone in bright sunlight.

India counted over 2.6 crore people with disabilities in the 2011 census and the real number is higher today. Accessible screens also help everyone on a noisy train.

---

## 3. How WCAG Is Organised

WCAG is a tree that ends in rules you can test.

![WCAG 2.2 splits into four POUR principles then thirteen guidelines then numbered success criteria that each carry a level](../images/wcag-guidelines-for-engineers/structure.png)

*Principles hold guidelines and guidelines hold criteria.*

In 1.4.3 the first digit is principle one and the second is guideline four. The last digit is the criterion.

| Level | Meaning | Example |
|---|---|---|
| A | Basic barriers removed | Images have text alternatives |
| AA | Usual legal and business target | Body text contrast of 4.5 to 1 |
| AAA | Strictest and not always possible | Body text contrast of 7 to 1 |

Each level includes the ones below it. A page that meets AA must pass every A and AA criterion.

---

## 4. What Is New in WCAG 2.2

WCAG 2.2 became a W3C Recommendation in October 2023 and is the current version.

![Four criteria added in WCAG 2.2 with what an engineer must do for each one](../images/wcag-guidelines-for-engineers/new22.png)

*New criteria aimed at keyboard and touch and login.*

It also dropped 4.1.1 Parsing. A page that meets 2.2 AA also meets 2.1 AA.

---

## 5. Laws and Policies

Most rules around the world point back to WCAG at level AA.

| Region | Law or policy | What it means for you |
|---|---|---|
| India | Rights of Persons with Disabilities Act 2016 | Public services must be accessible |
| India | GIGW guidelines | Government sites follow WCAG at AA |
| United States | ADA and Section 508 | Courts and federal buyers expect WCAG AA |
| European Union | European Accessibility Act | In force from June 2025 for many products |

Indian banks and telecom firms now see accessibility clauses in tenders. Treat AA as the baseline.

---

## 6. An Engineer's Checklist

Six criteria catch a large share of real bugs.

| Criterion | Level | Quick check |
|---|---|---|
| 1.1.1 Non text Content | A | Every meaningful image and icon button has a text alternative |
| 1.4.3 Contrast | AA | Text reaches 4.5 to 1 and large text 3 to 1 |
| 2.1.1 Keyboard | A | Every action works with Tab and Enter and arrows |
| 2.4.7 Focus Visible | AA | The focused element always shows a clear ring |
| 3.3.2 Labels or Instructions | A | Inputs have visible labels and not just placeholders |
| 4.1.2 Name Role Value | A | Custom widgets expose a name and a role and a state |

Later lessons in this module cover each of these in depth.

> **Golden Rule**
> 
> Golden Rule: Native HTML elements pass most of these checks for free. Reach for a custom widget only when no native element fits.

---

## 7. A Real Story: The Loan Form That Failed Its Audit

A small fintech firm in Kurnool in Andhra Pradesh built the online loan portal for a district cooperative bank.

Product lead Mounika Kodali owned the tender. Frontend engineer Vamsi Yerramsetti built the form and tester Sireesha Gopisetti ran the audits.

> 💡 **Step by Step**
> 
> - The bank sent a renewal clause asking for WCAG 2.2 AA and a VPAT style report.
> - Sireesha audited the form with a keyboard and a screen reader and logged nine findings.
> - Mounika tagged each finding with its criterion and level so the team could see what blocked AA.
> - Vamsi fixed the four level A issues first and then the four AA issues.
> - Sireesha retested and the bank renewed the contract with the report attached.

![The Kurnool bank portal before and after fixing the slider and the PAN field label and the sticky chat banner](../images/wcag-guidelines-for-engineers/story.png)

*Three fixes moved the form closer to AA.*

---

## 8. Grouping Audit Findings in Node

This Node.js 18 script holds audit findings in memory and tags each one with a success criterion. It groups them by principle and level and reports whether the page meets A and AA.

```js
const criteria = {
  "1.1.1": { principle: "Perceivable", level: "A", name: "Non-text Content" },
  "1.3.1": { principle: "Perceivable", level: "A", name: "Info and Relationships" },
  "1.4.3": { principle: "Perceivable", level: "AA", name: "Contrast (Minimum)" },
  "1.4.11": { principle: "Perceivable", level: "AA", name: "Non-text Contrast" },
  "2.1.1": { principle: "Operable", level: "A", name: "Keyboard" },
  "2.4.7": { principle: "Operable", level: "AA", name: "Focus Visible" },
  "2.4.11": { principle: "Operable", level: "AA", name: "Focus Not Obscured (Minimum)" },
  "2.4.13": { principle: "Operable", level: "AAA", name: "Focus Appearance" },
  "2.5.7": { principle: "Operable", level: "AA", name: "Dragging Movements" },
  "2.5.8": { principle: "Operable", level: "AA", name: "Target Size (Minimum)" },
  "3.3.2": { principle: "Understandable", level: "A", name: "Labels or Instructions" },
  "3.3.8": { principle: "Understandable", level: "AA", name: "Accessible Authentication (Minimum)" },
  "4.1.2": { principle: "Robust", level: "A", name: "Name, Role, Value" },
};

const findings = [
  { id: "F1", sc: "1.1.1", where: "Aadhaar upload icon button", issue: "img has no alt text" },
  { id: "F2", sc: "1.4.3", where: "Grey helper text", issue: "contrast 3.1:1 needs 4.5:1" },
  { id: "F3", sc: "2.1.1", where: "Loan amount slider", issue: "works with mouse drag only" },
  { id: "F4", sc: "2.5.7", where: "Loan amount slider", issue: "no single pointer option" },
  { id: "F5", sc: "2.4.11", where: "Sticky chat banner", issue: "covers focused Submit button" },
  { id: "F6", sc: "2.5.8", where: "Close icon on tooltip", issue: "target is 16 by 16 px" },
  { id: "F7", sc: "3.3.2", where: "PAN number field", issue: "placeholder used as only label" },
  { id: "F8", sc: "4.1.2", where: "Custom yes or no toggle", issue: "div with no role or state" },
  { id: "F9", sc: "2.4.13", where: "Primary buttons", issue: "focus ring is 1 px thin" },
];

const order = ["Perceivable", "Operable", "Understandable", "Robust"];
const levels = ["A", "AA", "AAA"];

const grid = {};
for (const p of order) grid[p] = { A: 0, AA: 0, AAA: 0 };
for (const f of findings) {
  const c = criteria[f.sc];
  grid[c.principle][c.level] += 1;
}

console.log("WCAG 2.2 audit: loan application page");
console.log(`Findings: ${findings.length}`);
console.log("");
console.log("Principle".padEnd(16) + levels.map((l) => l.padStart(5)).join(""));
for (const p of order) {
  console.log(p.padEnd(16) + levels.map((l) => String(grid[p][l]).padStart(5)).join(""));
}
console.log("");

const failsAt = (lvl) => findings.filter((f) => criteria[f.sc].level === lvl);
const failA = failsAt("A");
const failAA = failsAt("AA");
const meetsA = failA.length === 0;
const meetsAA = meetsA && failAA.length === 0;
console.log(`Meets level A: ${meetsA ? "yes" : "no"} (${failA.length} failures)`);
console.log(`Meets level AA: ${meetsAA ? "yes" : "no"} (${failA.length + failAA.length} failures)`);
console.log(`AAA notes: ${failsAt("AAA").length} (not blocking for an AA target)`);
console.log("");

const rank = { A: 0, AA: 1 };
const blocking = [...failA, ...failAA].sort((x, y) => {
  const lv = rank[criteria[x.sc].level] - rank[criteria[y.sc].level];
  if (lv !== 0) return lv;
  return x.sc.localeCompare(y.sc, "en", { numeric: true });
});
console.log("Blocking issues for AA:");
for (const f of blocking) {
  const c = criteria[f.sc];
  console.log(`  ${f.id} [${c.level}] ${f.sc} ${c.name}`);
  console.log(`     ${f.where}: ${f.issue}`);
}
```

Save it as wcag.mjs and run `node wcag.mjs` to see this output.

```plaintext
WCAG 2.2 audit: loan application page
Findings: 9

Principle           A   AA  AAA
Perceivable         1    1    0
Operable            1    3    1
Understandable      1    0    0
Robust              1    0    0

Meets level A: no (4 failures)
Meets level AA: no (8 failures)
AAA notes: 1 (not blocking for an AA target)

Blocking issues for AA:
  F1 [A] 1.1.1 Non-text Content
     Aadhaar upload icon button: img has no alt text
  F3 [A] 2.1.1 Keyboard
     Loan amount slider: works with mouse drag only
  F7 [A] 3.3.2 Labels or Instructions
     PAN number field: placeholder used as only label
  F8 [A] 4.1.2 Name, Role, Value
     Custom yes or no toggle: div with no role or state
  F2 [AA] 1.4.3 Contrast (Minimum)
     Grey helper text: contrast 3.1:1 needs 4.5:1
  F5 [AA] 2.4.11 Focus Not Obscured (Minimum)
     Sticky chat banner: covers focused Submit button
  F4 [AA] 2.5.7 Dragging Movements
     Loan amount slider: no single pointer option
  F6 [AA] 2.5.8 Target Size (Minimum)
     Close icon on tooltip: target is 16 by 16 px
```

Eight findings block AA while the thin focus ring only matters for AAA. A failures come first because they block every level.

---

## 9. Conformance Claims and the Definition of Done

A claim says which pages meet which level of which version.

A good claim names WCAG 2.2 AA and lists the pages tested and the date. Enterprise buyers often ask for a VPAT style report that marks every criterion as supported or partial or not supported.

![A story moves from design checks to semantic build to a keyboard and screen reader pass and an automated CI scan before it counts as done](../images/wcag-guidelines-for-engineers/done.png)

*Accessibility checks sit inside every story.*

1. Make a keyboard pass part of every pull request.
2. Fail the CI build on new scan issues.
3. Book a manual audit before each major release.

---

## 10. Common Mistakes

These show up in almost every first audit.

- **Treating accessibility as a final phase.** Fixes cost far more after launch.
- **Trusting scanners alone.** They catch only part of real failures.
- **Adding ARIA everywhere.** Wrong ARIA is worse than none at all.
- **Removing focus outlines.** Keyboard users lose their place at once.

---

## 11. Interview Questions

Expect these when a round touches accessibility.

| Question | Short Answer |
|---|---|
| What does POUR mean? | Perceivable and Operable and Understandable and Robust. |
| What are the three levels? | A then AA then AAA with each including the one below. |
| Which level do teams target? | AA because laws and contracts ask for it. |
| Name a WCAG 2.2 addition. | Target size of at least 24 by 24 CSS pixels. |
| Why test with a keyboard? | Many users never touch a mouse. |
| What is a VPAT? | A report of how a product meets each criterion. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Accessibility serves permanent and temporary and situational needs.
- WCAG 2.2 from the W3C is current.
- POUR principles hold guidelines that hold success criteria.
- AA is the usual legal and business target.
- WCAG 2.2 added focus and drag and target and login rules.
- Indian and US and EU rules mostly point to WCAG AA.
- Put accessibility checks in the definition of done.

The next lesson is **Semantic HTML and ARIA**.
