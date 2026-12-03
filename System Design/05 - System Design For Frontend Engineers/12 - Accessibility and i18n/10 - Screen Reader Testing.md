# Screen Reader Testing

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/screen-reader-testing

Your page can pass every automated check and still be impossible to use with a screen reader. The only way to know is to close your eyes and listen to it yourself.

![Four screen readers on the left with the browser each one should be tested with on the right](../images/screen-reader-testing/overview.png)

*Four readers and four pairs cover most real users.*

We cover which readers to test and their basic commands. Then come journey scripts and bug reports and a support matrix. A Node script plays the part of a screen reader.

---

## 1. Understanding the Terms

These words come up in every screen reader session.

- **Screen reader:** Software that reads the accessibility tree aloud and moves through it with keys or gestures.
- **Browse mode:** NVDA's name for reading the page like a document. JAWS calls it the virtual cursor.
- **Focus mode:** A mode where keys go straight to the control. JAWS calls it forms mode.
- **Elements list or rotor:** A menu that lists all headings or links or landmarks so users can jump to one.
- **Support matrix:** A table of the reader and browser pairs your team promises to test.

> 💡 **Think of It Like This**
> 
> Think about a music teacher in a small town checking a student's new harmonium. A tuner app on her phone says every reed is in tune.
> 
> Then she plays a full bhajan. One key sticks and the bellows wheeze. The app never noticed.
> 
> **The tuner app is your automated checker. Playing the whole song is screen reader testing. You need both but only one tells you how it feels to use.**

---

## 2. Why Automated Tools Are Not Enough

Tools check rules and humans check meaning.

Automated tools are often quoted to catch around a third to a half of real issues. A tool sees that a button has a name. It cannot tell that the name says Click here or that focus jumps to the footer after a dialog closes.

---

## 3. Readers and Pairs to Test

Each reader works best with one or two browsers.

NVDA is free and JAWS is paid and common in enterprises. VoiceOver and TalkBack come built in. TalkBack matters most in India since most phones here run Android.

| Reader | Start and stop | Next item | Jump lists | Activate |
|---|---|---|---|---|
| NVDA | Ctrl Alt N and Insert Q | Down arrow | Insert F7 for the elements list | Enter or Space |
| JAWS | Desktop shortcut and Insert F4 | Down arrow | Insert F6 for headings | Enter or Space |
| VoiceOver Mac | Cmd F5 | Ctrl Option Right arrow | Ctrl Option U for the rotor | Ctrl Option Space |
| VoiceOver iOS | Triple click the side button | Swipe right | Twist two fingers for the rotor | Double tap |
| TalkBack | Hold both volume keys | Swipe right | Reading controls menu | Double tap |

On NVDA and JAWS single keys jump around in browse mode. Press `H` for the next heading and `D` or `R` for the next landmark. Press `F` for the next form field. Shift with the same key goes back.

---

## 4. Browse Mode and Focus Mode

Windows readers switch between two ways of handling keys.

In browse mode the reader keeps arrows and letters for itself. On a text field it moves to focus mode and keys reach the page.

![The page starts in browse mode and the reader moves to focus mode on a text field and back on Escape](../images/screen-reader-testing/modes.png)

*Letters jump in browse mode and type in focus mode.*

This is why the patterns from **Accessible Modals, Menus and Tabs** matter. Correct roles tell the reader when to hand keys over.

---

## 5. Mobile Gestures

Phones replace keys with a small set of gestures.

Swipe right moves to the next item and swipe left goes back. Double tap activates the focused item. TalkBack reading controls and the iOS rotor let you jump by headings or links. Test on a real budget Android phone since emulators hide lag.

---

## 6. A Test Script per User Journey

A script finds the same bugs every release.

Write one script for each key journey like checkout. It builds on **Accessible Names and Labels** and **Accessible Forms and Error Messages** and **Live Regions for Dynamic Content**.

![Five questions to answer in a journey on the left with what you should hear to pass on the right](../images/screen-reader-testing/journey.png)

*Each step passes only if the right words are spoken.*

> **Golden Rule**
> 
> Golden Rule: Test with your monitor off or your phone screen curtain on. If you can peek you will fill gaps the user cannot.

---

## 7. Writing Bug Reports

A vague report like screen reader broken wastes a day.

Name the exact pair and write what was announced word for word.

![Five fields of a screen reader bug report on the left with an example entry for each on the right](../images/screen-reader-testing/bugreport.png)

*Exact words heard make a bug easy to reproduce.*

---

## 8. A Real Story: The Bus Pass App

A small startup in Haldwani built an app for monthly city bus passes that passed every automated scan.

Product manager Nirmala Pant hired Gunjan Karki for paid testing. Gunjan is blind and uses TalkBack every day. Frontend engineer Hemant Lohani sat beside her and took notes.

> 💡 **Step by Step**
> 
> - Gunjan reached Renew pass and heard no role. Double tap did nothing.
> - Hemant found a div with a click handler and swapped it for a native button.
> - The route picker gave no hint that it opened a list. He added the expanded state.
> - After paying she heard silence. A polite status region now reads Pass renewed.
> - Nirmala added TalkBack with Chrome to the support matrix and booked Gunjan for every major release.

![The Haldwani bus pass app showing three controls with what Gunjan heard and the fix for each](../images/screen-reader-testing/story.png)

*One hour of real testing found three blocking bugs.*

---

## 9. Simulating a Screen Reader in Node

This Node.js 18 script walks a small accessibility tree like a reader on next item. It prints the headings list and the landmarks list and then compares a div button with a real one.

```js
const page = {
  role: "document",
  children: [
    { role: "banner", name: "Site header", children: [{ role: "link", name: "Home" }] },
    { role: "navigation", name: "Main", children: [{ role: "button", name: "Menu", expanded: false }] },
    {
      role: "main",
      children: [
        { role: "heading", level: 1, name: "Pay water bill" },
        { role: "textbox", name: "Consumer number", required: true },
        { role: "checkbox", name: "Save for next time", checked: true },
        { role: "heading", level: 2, name: "Recent bills" },
        { role: "link", name: "October bill" },
        { role: "button", name: "Pay now" },
      ],
    },
    { role: "contentinfo", name: "Footer", children: [{ role: "link", name: "Help" }] },
  ],
};

const LANDMARKS = new Set(["banner", "navigation", "main", "contentinfo"]);

const speak = (node) => {
  const parts = [];
  if (node.name) parts.push(node.name);
  if (node.role === "heading") parts.push(`heading level ${node.level}`);
  else if (node.role === "textbox") parts.push("edit text");
  else if (LANDMARKS.has(node.role)) parts.push(`${node.role} landmark`);
  else if (node.role && node.role !== "generic") parts.push(node.role);
  if ("expanded" in node) parts.push(node.expanded ? "expanded" : "collapsed");
  if ("checked" in node) parts.push(node.checked ? "checked" : "not checked");
  if (node.required) parts.push("required");
  return parts.join(", ");
};

const flatten = (node, out = []) => {
  if (node.role !== "document") out.push(node);
  for (const child of node.children ?? []) flatten(child, out);
  return out;
};

const items = flatten(page);

console.log("Next item reading (like the down arrow):");
items.forEach((node, i) => console.log(`  ${String(i + 1).padStart(2)}. ${speak(node)}`));

console.log("\nHeadings list (like the elements list or rotor):");
items.filter((n) => n.role === "heading").forEach((n) => console.log(`  H${n.level} ${n.name}`));

console.log("\nLandmarks list:");
items.filter((n) => LANDMARKS.has(n.role)).forEach((n) => console.log(`  ${n.role}${n.name ? ` (${n.name})` : ""}`));

const buggy = { role: "generic", name: "", text: "Pay now", focusable: false };
const fixed = { role: "button", name: "Pay now", focusable: true };

const check = (label, node) => {
  const spoken = node.name ? speak(node) : node.text;
  const problems = [];
  if (node.role !== "button") problems.push("no button role");
  if (!node.focusable) problems.push("not in Tab order");
  console.log(`  ${label.padEnd(26)} "${spoken}" ${problems.length ? `FAIL (${problems.join(" and ")})` : "PASS"}`);
};

console.log("\nPay button check:");
check("div with a click handler", buggy);
check("native button element", fixed);
```

Save it as reader.mjs and run `node reader.mjs` to see this output.

```plaintext
Next item reading (like the down arrow):
   1. Site header, banner landmark
   2. Home, link
   3. Main, navigation landmark
   4. Menu, button, collapsed
   5. main landmark
   6. Pay water bill, heading level 1
   7. Consumer number, edit text, required
   8. Save for next time, checkbox, checked
   9. Recent bills, heading level 2
  10. October bill, link
  11. Pay now, button
  12. Footer, contentinfo landmark
  13. Help, link

Headings list (like the elements list or rotor):
  H1 Pay water bill
  H2 Recent bills

Landmarks list:
  banner (Site header)
  navigation (Main)
  main
  contentinfo (Footer)

Pay button check:
  div with a click handler   "Pay now" FAIL (no button role and not in Tab order)
  native button element      "Pay now, button" PASS
```

Each line speaks the name then the role then the state. The div speaks only its text and misses the Tab order. That is what Gunjan heard.

---

## 10. Involving Disabled Users and a Support Matrix

Your own testing is a start and never the finish.

Daily screen reader users find problems you never notice. Pay them fairly and include them in research from the first prototype. Keep a support matrix listing each pair you promise to test. A common baseline is NVDA with Chrome plus VoiceOver with Safari on iOS and TalkBack with Chrome.

---

## 11. Common Mistakes

These show up again and again in audits.

- **Testing only VoiceOver on a Mac.** Most Indian users are on Android with TalkBack.
- **Peeking at the screen.** You fill in what was never announced.
- **Tabbing only.** Real users read with arrows and jump by headings.
- **Reports without the spoken text.** Nobody can reproduce them.

---

## 12. Interview Questions

Expect these when a panel asks how you verify accessibility.

| Question | Short Answer |
|---|---|
| Why test manually if tools exist? | Tools catch about a third to a half of issues and miss meaning. |
| Which pairs would you test in India? | TalkBack with Chrome first and then NVDA with Chrome and VoiceOver with Safari. |
| What is browse mode? | The reader keeps keys for reading and jumping until focus enters a field. |
| How do users skim a page? | They jump by headings and landmarks or open the elements list or rotor. |
| What goes in a screen reader bug? | Reader and browser with versions plus steps and heard versus expected. |
| Who should test besides engineers? | Paid testers who use screen readers every day. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Automated tools find only part of the issues and manual testing finds the rest.
- Test NVDA and JAWS on Windows plus VoiceOver on Apple and TalkBack on Android.
- Learn next item and H and landmarks and form fields and the elements list.
- Browse mode reads the page and focus mode types into controls.
- On phones swipe right for next and double tap to activate.
- Run a script per journey and report the exact words heard.
- Pay disabled users to test and keep a support matrix.

The next lesson is **Automated Accessibility Testing**.
