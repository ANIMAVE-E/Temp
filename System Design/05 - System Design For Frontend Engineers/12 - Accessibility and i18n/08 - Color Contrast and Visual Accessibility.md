# Color Contrast and Visual Accessibility

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/color-contrast-and-visual-accessibility

A page can pass every keyboard test and still fail people who cannot see it well. Light grey text and red versus green badges lock out more users than most teams expect.

![Four groups of users who struggle with weak visuals on the left and what helps each group on the right](../images/color-contrast-and-visual-accessibility/overview.png)

*Visual accessibility helps far more people than screen reader users.*

We cover the WCAG contrast rules for text and for UI parts and the rule against colour alone. Then we cover resizing and reflow. We finish with a Node script that checks colour pairs by role and simulates colour blindness.

---

## 1. Understanding the Terms

These words come up in every visual audit.

- **Contrast ratio:** How far apart two colours are in brightness. It runs from 1 to 1 for identical colours up to 21 to 1 for black on white.
- **Large text:** Text at least 24px or at least 18.66px when bold. It gets a lower contrast bar.
- **Non text contrast:** Contrast for the parts of the interface that are not words. Borders and focus rings and icons count.
- **Colour vision deficiency:** Trouble telling some hues apart. Deuteranopia mixes up red and green.
- **Reflow:** Content that rearranges into one column on a narrow screen instead of scrolling sideways.

> 💡 **Think of It Like This**
> 
> Think about a private bus pulling into a highway stop at noon. Its destination is painted in thin red letters on an orange board.
> 
> An elderly man squints in the glare and cannot read it. Then the conductor leans out and shouts the town name and the route number is painted large in black on white.
> 
> **The faint board is poor contrast. The shout and the big number are the extra cues that never depend on colour or perfect eyesight.**

---

## 2. Who Benefits and Why It Matters

Visual accessibility is not a niche concern.

About 1 in 12 men and 1 in 200 women have some colour vision deficiency. Many more have low vision or older eyes. A delivery agent reading your app in May sunlight is also a low vision user for that moment.

---

## 3. The Contrast Thresholds

WCAG sets different bars for text and for interface parts.

![Four kinds of screen content on the left with the minimum contrast ratio for each on the right](../images/color-contrast-and-visual-accessibility/thresholds.png)

*Pick the bar that matches the role of the colour.*

Criterion 1.4.3 Contrast Minimum is level AA. Normal text needs 4.5 to 1 and large text needs 3 to 1. Criterion 1.4.6 Contrast Enhanced is level AAA and asks for 7 to 1. Criterion 1.4.11 Non Text Contrast asks for 3 to 1 on input borders and focus indicators and icons and chart parts.

In **Design Tokens, Theming and Dark Mode** we computed the ratio from relative luminance and checked token pairs in CI. The new idea here is role. The same grey can pass as an icon and fail as body text.

| Case | Rule |
|---|---|
| Disabled button | Exempt from contrast. Still make the disabled state clear in other ways. |
| Placeholder text | Not exempt. It must meet the normal text bar and never replace a label. |
| Logos | Exempt. Brand marks have no minimum. |
| Text over a photo | Measure against the lightest part behind it. Add a solid scrim or overlay. |

---

## 4. Never Use Colour Alone

Criterion 1.4.1 Use of Color is level A and catches many dashboards.

> **Golden Rule**
> 
> Golden Rule: Colour may support meaning but must never carry it alone. Pair every colour signal with an icon or text or a pattern.

![Four designs that rely on colour alone on the left with a version that adds a second cue on the right](../images/color-contrast-and-visual-accessibility/colouralone.png)

*A second cue keeps the meaning when hue is lost.*

Links inside a paragraph need an underline. Charts need direct labels or markers so a colour blind analyst can still read them.

```css
.status { display: inline-flex; gap: 0.25rem; }
.status--failed::before { content: "✕"; }
.status--paid::before { content: "✓"; }
.prose a { text-decoration: underline; text-underline-offset: 2px; }
:focus-visible { outline: 3px solid #111111; outline-offset: 2px; }
```

---

## 5. Resize and Reflow and Spacing and Hover

Four more criteria protect users who change how text looks.

![Four WCAG criteria about resizing and reflow and spacing and hover content with what must still work for each](../images/color-contrast-and-visual-accessibility/layout.png)

*The layout must survive whatever the user does to the text.*

Size text in rem as covered in **Spacing, Typography and Layout Scales** so 200 percent zoom just works. At 320 CSS pixels wide the page must fit one column without sideways scrolling.

Users may raise line height to 1.5 and letter spacing to 0.12em. Fixed height cards then hide words. A tooltip must close on Escape and stay open while the pointer moves onto it. It must also stay until the user leaves.

APCA is a newer contrast method being explored for WCAG 3. It weighs font size and weight. Audits today still use the WCAG 2 ratio.

---

## 6. A Real Story: The Gas Booking App With Silent Colours

A startup in Khandwa in Madhya Pradesh built an app for LPG distributors to take refill bookings.

Product lead Keerti Mandloi saw many repeat bookings from people whose refill was already paid. Frontend engineer Yatin Silawat owned the booking list and designer Vandana Mukati ran the visual audit.

> 💡 **Step by Step**
> 
> - Vandana turned on deuteranopia emulation in the DevTools Rendering tab and the two dots looked the same.
> - Yatin added a cross or a tick and the words Failed or Paid beside every dot.
> - The DevTools contrast picker showed the placeholder at 2.54 to 1 so he added a real label above the field.
> - The pale input border at 1.47 to 1 was darkened to pass 3 to 1.
> - White offer text sat on a bright kitchen photo so Vandana added a dark scrim behind it.
> - An axe scan came back clean and repeat bookings dropped within two weeks.

![The Khandwa gas booking app before and after fixing status colours and the input field and the offer banner](../images/color-contrast-and-visual-accessibility/story.png)

*Three visual fixes stopped the duplicate bookings.*

---

## 7. Checking Colours in Node

This Node.js 18 script checks colour pairs against the threshold for their role. It then simulates deuteranopia on the red and green status colours with a standard matrix.

```js
const THRESHOLDS = {
  "body text": 4.5,
  "large text": 3,
  "UI border": 3,
  "icon": 3,
};

const hexToRgb = (hex) => {
  const n = parseInt(hex.slice(1), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
};

const toLinear = (c8) => {
  const c = c8 / 255;
  return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
};

const toSrgb8 = (lin) => {
  const v = Math.min(1, Math.max(0, lin));
  const c = v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055;
  return Math.round(c * 255);
};

const luminance = (hex) => {
  const [r, g, b] = hexToRgb(hex).map(toLinear);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};

const contrast = (fg, bg) => {
  const a = luminance(fg);
  const b = luminance(bg);
  const [hi, lo] = a > b ? [a, b] : [b, a];
  return (hi + 0.05) / (lo + 0.05);
};

const pairs = [
  { role: "body text", fg: "#767676", bg: "#FFFFFF", note: "grey paragraph" },
  { role: "body text", fg: "#9CA3AF", bg: "#FFFFFF", note: "placeholder text" },
  { role: "body text", fg: "#FFFFFF", bg: "#FACC15", note: "white on yellow button" },
  { role: "large text", fg: "#8A8A8A", bg: "#FFFFFF", note: "24px heading" },
  { role: "UI border", fg: "#D1D5DB", bg: "#FFFFFF", note: "input border" },
  { role: "UI border", fg: "#6B7280", bg: "#FFFFFF", note: "darker input border" },
  { role: "icon", fg: "#16A34A", bg: "#FFFFFF", note: "green tick icon" },
  { role: "icon", fg: "#FACC15", bg: "#FFFFFF", note: "yellow warning icon" },
];

console.log("Contrast check by role");
let failed = 0;
for (const p of pairs) {
  const ratio = contrast(p.fg, p.bg);
  const need = THRESHOLDS[p.role];
  const ok = ratio >= need;
  if (!ok) failed += 1;
  console.log(
    `  ${ok ? "PASS" : "FAIL"}  ${p.role.padEnd(10)}  ${p.fg} on ${p.bg}  ${ratio.toFixed(2).padStart(5)} : 1  needs ${need} : 1  ${p.note}`
  );
}
console.log(`  ${pairs.length - failed} passed and ${failed} failed`);

const DEUTAN = [
  [0.367322, 0.860646, -0.227968],
  [0.280085, 0.672501, 0.047413],
  [-0.01182, 0.04294, 0.968881],
];

const simulateDeutan = (hex) => {
  const lin = hexToRgb(hex).map(toLinear);
  const out = DEUTAN.map((row) => row[0] * lin[0] + row[1] * lin[1] + row[2] * lin[2]);
  return "#" + out.map(toSrgb8).map((v) => v.toString(16).padStart(2, "0").toUpperCase()).join("");
};

const toLab = (hex) => {
  const [r, g, b] = hexToRgb(hex).map(toLinear);
  const x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  const y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  const z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  const f = (t) => (t > 216 / 24389 ? Math.cbrt(t) : (24389 / 27 * t + 16) / 116);
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
};

const deltaE = (h1, h2) => {
  const a = toLab(h1);
  const b = toLab(h2);
  return Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
};

const red = "#DC2626";
const green = "#16A34A";
const redSim = simulateDeutan(red);
const greenSim = simulateDeutan(green);
const before = deltaE(red, green);
const after = deltaE(redSim, greenSim);

console.log("");
console.log("Deuteranopia check for status colours");
console.log(`  Failed  ${red} becomes ${redSim}`);
console.log(`  Paid    ${green} becomes ${greenSim}`);
console.log(`  Colour difference before  ${before.toFixed(1)}`);
console.log(`  Colour difference after   ${after.toFixed(1)}`);
console.log(`  Difference kept  ${Math.round((after / before) * 100)} percent`);
console.log(`  Contrast between the two after  ${contrast(redSim, greenSim).toFixed(2)} : 1`);
console.log(after / before < 0.25 ? "  Verdict  hard to tell apart so add an icon and a text label" : "  Verdict  still distinct");
```

Save it as contrast.mjs and run `node contrast.mjs` to see this output.

```plaintext
Contrast check by role
  PASS  body text   #767676 on #FFFFFF   4.54 : 1  needs 4.5 : 1  grey paragraph
  FAIL  body text   #9CA3AF on #FFFFFF   2.54 : 1  needs 4.5 : 1  placeholder text
  FAIL  body text   #FFFFFF on #FACC15   1.53 : 1  needs 4.5 : 1  white on yellow button
  PASS  large text  #8A8A8A on #FFFFFF   3.45 : 1  needs 3 : 1  24px heading
  FAIL  UI border   #D1D5DB on #FFFFFF   1.47 : 1  needs 3 : 1  input border
  PASS  UI border   #6B7280 on #FFFFFF   4.83 : 1  needs 3 : 1  darker input border
  PASS  icon        #16A34A on #FFFFFF   3.30 : 1  needs 3 : 1  green tick icon
  FAIL  icon        #FACC15 on #FFFFFF   1.53 : 1  needs 3 : 1  yellow warning icon
  4 passed and 4 failed

Deuteranopia check for status colours
  Failed  #DC2626 becomes #8F801B
  Paid    #16A34A becomes #958951
  Colour difference before  122.4
  Colour difference after   21.1
  Difference kept  17 percent
  Contrast between the two after  1.13 : 1
  Verdict  hard to tell apart so add an icon and a text label
```

The same light grey fails as placeholder text and the yellow icon fails on white. Under deuteranopia the red and green keep only 17 percent of their difference and their contrast drops to 1.13 to 1. An icon plus a word fixes it.

---

## 8. Common Mistakes

These show up in most visual audits.

- **Grey placeholder as the only label.** It fails contrast and vanishes on typing.
- **Red and green status with no text.** Colour blind users see two identical dots.
- **Faint focus rings.** They fail non text contrast.
- **Fixed height containers.** Zoom and text spacing make words spill or hide.
- **Tooltips that vanish on pointer move.** Users with magnifiers can never read them.

---

## 9. Interview Questions

Expect these whenever a design review touches colour or theming.

| Question | Short Answer |
|---|---|
| What contrast does body text need? | 4.5 to 1 at AA and 7 to 1 at AAA. |
| What counts as large text? | 24px or 18.66px bold with a lower bar. |
| What does 1.4.11 cover? | Input outlines and focus indicators and meaningful icons. |
| How do you show status for colour blind users? | Add an icon and a text label beside the colour. |
| Is placeholder text exempt? | No. Only disabled controls and logos are exempt. |
| What does reflow at 320px mean? | One column with no sideways scrolling at that width. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Low vision and colour blind and older users and people in sunlight all need contrast.
- Body text wants 4.5 and large text wants 3 at level AA while AAA asks for 7.
- Non text parts like input outlines and icons must reach 3 as well.
- Never use colour alone and put a scrim behind text on photos.
- Support 200 percent zoom and 320px reflow and spacing overrides.
- Hover content must be dismissible and hoverable and persistent.
- APCA is under study for WCAG 3 while audits use the WCAG 2 ratio.

The next lesson is **Reduced Motion and User Preferences**.
