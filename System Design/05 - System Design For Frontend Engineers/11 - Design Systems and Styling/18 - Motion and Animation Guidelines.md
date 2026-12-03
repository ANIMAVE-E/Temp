# Motion and Animation Guidelines

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/motion-and-animation-guidelines

**Icons, SVG Sprites and Icon Fonts** gave every component a shared set of pictures. Motion needs the same kind of shared rules. When each team picks its own durations and bounces the product feels cheap. A menu opens in 150 ms on one screen and 600 ms on the next.

![Four purposes of motion on the left with a typical interface example for each on the right](../images/motion-and-animation-guidelines/overview.png)

*Every animation should serve one clear purpose.*

We start with why motion exists and when to skip it. Then we build duration and easing tokens and plan choreography. Common patterns and accessibility follow. We close with Storybook docs and a review checklist.

---

## 1. Understanding the Terms

These words appear all through the lesson.

- **Duration:** How long one animation runs from start to end.
- **Easing:** The curve that maps elapsed time to visual progress.
- **Motion token:** A named duration or easing value stored with the other design tokens.
- **Choreography:** The order and timing of several elements that move together.
- **Stagger:** A small delay between items in a list so they arrive one after another.
- **Reduced motion:** An operating system setting exposed to CSS as `prefers-reduced-motion`.

> 💡 **Think of It Like This**
> 
> Think about a Kathak class in Raigarh before the annual show.
> 
> The guru does not let each student spin at their own speed. Everyone counts the same taal on the tabla. Twenty dancers then look like one group.
> 
> **Motion tokens are the taal. Components are the dancers who follow it.**

---

## 2. Why Motion Needs a Purpose

Good motion explains a change. Bad motion only decorates it.

- **Feedback:** A press state tells the user the tap was received.
- **Orientation:** A sheet that slides up shows where it came from and where it will go back.
- **Focus:** A gentle fade on a new item pulls the eye to what changed.
- **Brand:** One signature moment such as a logo reveal gives the product character.

Skip motion when it adds nothing. Data tables that refresh every few seconds should not slide. Repeated actions like typing should never wait for an animation.

---

## 3. Motion Tokens

Tokens turn taste into numbers that every component shares.

![Four duration tokens from instant at 100 ms to slow at 500 ms with the kind of element each one suits](../images/motion-and-animation-guidelines/tokens.png)

*Duration grows with distance and size.*

Small elements that move a short way get short durations. Large panels that cross the screen get longer ones. Easing tokens sit beside them as `cubic-bezier` values.

```css
:root {
  --motion-duration-instant: 100ms;
  --motion-duration-quick: 200ms;
  --motion-duration-moderate: 300ms;
  --motion-duration-slow: 500ms;
  --motion-ease-standard: cubic-bezier(0.4, 0, 0.2, 1);
  --motion-ease-enter: cubic-bezier(0, 0, 0.2, 1);
  --motion-ease-exit: cubic-bezier(0.4, 0, 1, 1);
  --motion-ease-emphasised: cubic-bezier(0.3, 0, 0, 1);
}
```

| Easing token | Feel | Use it for |
|---|---|---|
| Standard | Speeds up then slows down | Elements moving within the screen |
| Enter | Starts fast and settles gently | Things arriving like modals and toasts |
| Exit | Starts slow and leaves quickly | Things leaving the screen |
| Emphasised | Strong settle at the end | The rare hero moment |

**Design Tokens, Theming and Dark Mode** covered how tokens flow from design files to code. Motion tokens travel the same path. Some teams add spring tokens with stiffness and damping too.

---

## 4. Choreography

When several things move at once they need an order.

![Opening a sheet fades the backdrop first then slides the sheet with enter easing then staggers the rows while closing runs faster with exit easing](../images/motion-and-animation-guidelines/choreo.png)

*Parent first and children after with a quicker exit.*

1. Move the parent container before its children.
2. Stagger list items by 20 to 40 ms and cap the total so long lists do not crawl.
3. Make exits about a third faster than entries because the user has already decided to leave.

---

## 5. Common Patterns

Most products reuse the same handful of moves.

| Pattern | Duration | Easing and property |
|---|---|---|
| Hover and press | Instant | Standard on colour and a small scale |
| Modal or sheet enter | Moderate | Enter on transform and opacity |
| Modal or sheet exit | Quick | Exit on transform and opacity |
| Toast | Quick | Enter from the edge it lives on |
| Skeleton shimmer | About 1.5 s loop | Linear and stopped once data arrives |
| Page transition | Moderate | Cross fade with shared elements |

For page changes the View Transitions API can cross fade two DOM states for you. You wrap the update in `document.startViewTransition` and style the snapshots with CSS. **Animation Performance** already explained which properties stay cheap so we do not repeat it here.

---

## 6. Accessibility of Motion

Some users get dizzy or sick from large movement on screen.

![When the user prefers reduced motion the component swaps its full slide for a short opacity cross fade and drops parallax and loops](../images/motion-and-animation-guidelines/reduced.png)

*Reduced motion means less movement and not zero feedback.*

```css
.sheet {
  transition: transform var(--motion-duration-moderate) var(--motion-ease-enter),
    opacity var(--motion-duration-moderate) var(--motion-ease-enter);
}

@media (prefers-reduced-motion: reduce) {
  .sheet {
    transition: opacity var(--motion-duration-instant) var(--motion-ease-standard);
  }
}
```

- **WCAG 2.3.3 Animation from Interactions:** Users must be able to turn off motion that a click or scroll triggers.
- **WCAG 2.2.2 Pause Stop Hide:** Anything that moves for over 5 seconds needs a pause control.
- **WCAG 2.3.1 Three Flashes:** Nothing may flash more than three times in one second.

> **Golden Rule**
> 
> Golden Rule: The reduced set keeps feedback and drops travel. Swap slides for cross fades and remove parallax and auto playing loops.

---

## 7. A Real Story: The Booking Sheet That Bounced

A startup in Chikmagalur in Karnataka runs a web app for booking coffee estate homestays.

Designer Kavana Poonacha owned the design system. Developer Akarsh Chengappa built the booking flow and support lead Pradyumna Devaiah read guest complaints.

> 💡 **Step by Step**
> 
> - Pradyumna forwarded a review from a guest who felt dizzy scrolling the room gallery.
> - Akarsh found three bounce curves and durations from 250 to 800 ms across the flow.
> - Kavana defined four duration tokens and four easing tokens in the token file.
> - Akarsh added a reduced motion block to each component and a pause button to the offer banner.
> - Pradyumna saw the dizziness complaints stop within a month.

![The Chikmagalur homestay app before and after moving to motion tokens with a reduced motion set and a pausable banner](../images/motion-and-animation-guidelines/story.png)

*Tokens and a reduced set fixed three screens at once.*

---

## 8. Easing and Duration in Node

This Node.js 18 script defines motion tokens and solves a cubic bezier curve. It picks a duration from travel distance and builds the final transition strings.

```js
const motion = {
  duration: { instant: 100, quick: 200, moderate: 300, slow: 500 },
  easing: {
    standard: [0.4, 0, 0.2, 1],
    enter: [0, 0, 0.2, 1],
    exit: [0.4, 0, 1, 1],
    emphasised: [0.3, 0, 0, 1],
  },
};

function bezierAxis(t, p1, p2) {
  const u = 1 - t;
  return 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t;
}

function bezierSlope(t, p1, p2) {
  const u = 1 - t;
  return 3 * u * u * p1 + 6 * u * t * (p2 - p1) + 3 * t * t * (1 - p2);
}

function cubicBezier([x1, y1, x2, y2]) {
  return function ease(x) {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 8; i++) {
      const err = bezierAxis(t, x1, x2) - x;
      if (Math.abs(err) < 1e-7) return bezierAxis(t, y1, y2);
      const slope = bezierSlope(t, x1, x2);
      if (Math.abs(slope) < 1e-6) break;
      t -= err / slope;
    }
    let lo = 0;
    let hi = 1;
    t = x;
    for (let i = 0; i < 60; i++) {
      const value = bezierAxis(t, x1, x2);
      if (Math.abs(value - x) < 1e-7) break;
      if (value < x) lo = t;
      else hi = t;
      t = (lo + hi) / 2;
    }
    return bezierAxis(t, y1, y2);
  };
}

const css = ([a, b, c, d]) => `cubic-bezier(${a}, ${b}, ${c}, ${d})`;

console.log("Step 1: easing tokens");
for (const [name, points] of Object.entries(motion.easing)) {
  console.log(`  ${name.padEnd(11)} ${css(points)}`);
}

console.log("\nStep 2: progress at five points of time");
const standard = cubicBezier(motion.easing.standard);
const enter = cubicBezier(motion.easing.enter);
console.log("  time   standard   enter");
for (const x of [0, 0.25, 0.5, 0.75, 1]) {
  console.log(`  ${x.toFixed(2)}   ${standard(x).toFixed(3).padStart(8)}   ${enter(x).toFixed(3).padStart(5)}`);
}

function pickDuration(distance) {
  if (distance <= 16) return "instant";
  if (distance <= 120) return "quick";
  if (distance <= 400) return "moderate";
  return "slow";
}

console.log("\nStep 3: duration from travel distance");
const components = [
  { name: "button press", distance: 2, kind: "standard" },
  { name: "toast", distance: 72, kind: "enter" },
  { name: "bottom sheet", distance: 360, kind: "enter" },
  { name: "side drawer", distance: 640, kind: "exit" },
];
for (const c of components) {
  const token = pickDuration(c.distance);
  console.log(`  ${c.name.padEnd(13)} ${String(c.distance).padStart(3)} px  ${token.padEnd(8)} ${motion.duration[token]} ms`);
}

function transitionFor(component, reduced) {
  if (reduced) {
    return `opacity ${motion.duration.instant}ms ${css(motion.easing.standard)}`;
  }
  const ms = motion.duration[pickDuration(component.distance)];
  const curve = css(motion.easing[component.kind]);
  return `transform ${ms}ms ${curve}, opacity ${ms}ms ${curve}`;
}

console.log("\nStep 4: transition for the bottom sheet");
const sheet = components[2];
console.log(`  normal  ${transitionFor(sheet, false)}`);
console.log(`  reduced ${transitionFor(sheet, true)}`);
```

Save it as motion.mjs and run `node motion.mjs` to see this output.

```plaintext
Step 1: easing tokens
  standard    cubic-bezier(0.4, 0, 0.2, 1)
  enter       cubic-bezier(0, 0, 0.2, 1)
  exit        cubic-bezier(0.4, 0, 1, 1)
  emphasised  cubic-bezier(0.3, 0, 0, 1)

Step 2: progress at five points of time
  time   standard   enter
  0.00      0.000   0.000
  0.25      0.237   0.578
  0.50      0.776   0.839
  0.75      0.959   0.964
  1.00      1.000   1.000

Step 3: duration from travel distance
  button press    2 px  instant  100 ms
  toast          72 px  quick    200 ms
  bottom sheet  360 px  moderate 300 ms
  side drawer   640 px  slow     500 ms

Step 4: transition for the bottom sheet
  normal  transform 300ms cubic-bezier(0, 0, 0.2, 1), opacity 300ms cubic-bezier(0, 0, 0.2, 1)
  reduced opacity 100ms cubic-bezier(0.4, 0, 0.2, 1)
```

At a quarter of the time enter easing has covered 58 percent of the distance while standard has covered 24 percent. That early speed makes entries feel responsive.

---

## 9. Documenting and Reviewing Motion

Rules only stick when people can see them and check them.

**Documenting Components with Storybook** showed how stories become living docs. Add a Motion page that plays each token side by side. Give each animated component a reduced motion toggle.

- **Token only:** Lint flags raw millisecond values and raw curves in component CSS.
- **Purpose stated:** The pull request says which of the four purposes the motion serves.
- **Reduced set:** A reviewer checks the component with reduced motion turned on.
- **Loops controlled:** Anything over 5 seconds has a pause control.

---

## 10. Common Mistakes

These appear in almost every early design system.

- **Raw values in components.** Durations drift and the product feels uneven.
- **Same speed for entry and exit.** Closing feels slow and sticky.
- **Bounce on everything.** Playful curves turn tiring by the tenth use.
- **Reduced motion means none.** Users lose feedback that a fade could give.

---

## 11. Interview Questions

Expect these when a round covers design systems.

| Question | Short Answer |
|---|---|
| Why have motion tokens? | Shared durations and curves keep every screen consistent. |
| How do you pick a duration? | Longer for bigger elements that travel farther. |
| Which easing suits an entry? | Ease out so it arrives fast and settles. |
| Why are exits faster? | The user already chose to leave. |
| What does reduced motion change? | Slides become short fades and loops stop. |
| Which WCAG rules apply? | 2.3.3 and 2.2.2 and the three flashes rule. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Motion serves feedback and orientation and focus and brand.
- Skip motion on frequent and repeated actions.
- Use four duration tokens from 100 to 500 ms.
- Enter eases out and exit eases in.
- Move parents first and stagger children a little.
- Reduced motion keeps fades and drops travel and loops.
- Pause anything over 5 seconds and never flash fast.
- Show tokens in Storybook and lint raw values.

The Design Systems and Styling module ends here. The next lesson is **WCAG Guidelines for Engineers**.
