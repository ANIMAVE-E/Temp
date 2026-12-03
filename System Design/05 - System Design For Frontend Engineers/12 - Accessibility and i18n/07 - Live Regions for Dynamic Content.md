# Live Regions for Dynamic Content

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/live-regions-for-dynamic-content

A sighted user sees the cart badge tick up or a toast slide in. A screen reader user hears nothing because focus never moved. Live regions are how a page speaks up about these changes without stealing focus.

![Four screen changes on the left with what a live region should announce for each on the right](../images/live-regions-for-dynamic-content/overview.png)

*Every silent change on screen needs a short spoken line.*

We cover the WCAG rule behind status messages and the politeness levels and the built in roles. Then we look at the golden rule of mounting and at repeated messages and at flooding. We finish with a Node script that models an announcer step by step.

---

## 1. Understanding the Terms

These words appear in every live region review.

- **Live region:** A part of the page that a screen reader watches and reads aloud when its content changes.
- **Status message:** A change in content that tells the user about a result or progress or an error without moving focus.
- **Politeness:** How urgently the screen reader reads the change. Set with `aria-live`.
- **Atomic:** Whether the whole region is read or only the part that changed. Set with `aria-atomic`.
- **Announcer:** A small shared service that owns the live regions and decides what gets said.

> 💡 **Think of It Like This**
> 
> Think about a grandfather in a village courtyard listening to a cricket match on a transistor radio.
> 
> The commentator waits for a ball to finish before telling him that fine leg has moved squarer. When a wicket falls the commentator breaks in mid sentence to shout that the batter is out. If the radio is switched on after the ball is bowled he misses that ball for good.
> 
> **Calm field updates are polite announcements. The wicket shout is assertive. Switching the radio on first is rendering the live region before its text changes.**

---

## 2. The Problem and WCAG 4.1.3

WCAG has a success criterion just for these changes.

Criterion 4.1.3 Status Messages is at level AA. It says a status message must be announced by assistive technology without receiving focus. In **Keyboard Navigation and Focus Management** we used a live region to announce a route change in a single page app. Here we look at the full toolkit.

---

## 3. Politeness and Built In Roles

You pick how loud a region is with one attribute or one role.

`aria-live="polite"` waits until the user stops typing or the current speech ends. `aria-live="assertive"` cuts in right away. Use it only for urgent errors like a failed payment. `aria-live="off"` is the default and says nothing.

![Four live roles or settings on the left with how each one speaks on the right](../images/live-regions-for-dynamic-content/roles.png)

*Prefer the role that already carries the right politeness.*

Roles bundle these settings. `role="status"` is polite and `role="alert"` is assertive. `role="log"` is polite and suits chat where new lines are appended at the end. The `timer` and `marquee` roles are off by default and you will rarely need them.

```html
<div id="cart-status" role="status" aria-atomic="true"></div>
<div id="pay-error" role="alert"></div>
<ul id="chat" role="log" aria-label="Chat with support"></ul>
```

`aria-atomic="true"` reads the whole region so 3 items in cart is heard in full. Without it some screen readers read only the changed word. `aria-relevant` picks which changes count such as additions or removals.

---

## 4. The Golden Rule of Mounting

Most broken live regions fail on this single point.

> **Golden Rule**
> 
> Golden Rule: The live region must exist in the DOM before its text changes. Render it empty at page load and only change its text later.

![An empty region renders first and the screen reader watches it and then text changes and gets spoken](../images/live-regions-for-dynamic-content/golden.png)

*Mount empty first and change the text second.*

A toast component that mounts with its message already inside is often silent. The screen reader never saw an empty region turn into a full one. Keep one polite and one assertive region in the app shell and send every message through them.

Screen readers also skip a change when the new text equals the old text. To say Added to cart twice you clear the region and then write the message again after about 100 milliseconds.

---

## 5. Do Not Flood the User

Too many announcements are as bad as none.

![Four noisy sources of announcements on the left with a calmer version of each on the right](../images/live-regions-for-dynamic-content/flood.png)

*Debounce and batch so each line carries real news.*

Never announce each keystroke or each progress percent. Wait for typing to pause for about 500 milliseconds and then say the final count. A toast also needs time. If it vanishes in three seconds the speech may be cut off. Keep it on screen for at least six seconds and pause the timer on hover or focus.

Sometimes an announcement is the wrong tool.

| Choice | When it fits |
|---|---|
| Announce | The user should stay put. Cart counts and saved notes and new results fit here. |
| Move focus | The user must act next. A dialog or the error summary from **Accessible Forms and Error Messages** fits here. |

---

## 6. A Real Story: The Grocery App That Went Quiet

A grocery delivery startup in Ambikapur in Chhattisgarh delivered atta and dal and vegetables across Surguja district.

Product lead Nilima Ekka got a call from a blind retired teacher who kept ordering the wrong amount. Frontend engineer Rupesh Minj owned the shop pages and tester Abhilasha Tirkey checked them with TalkBack.

> 💡 **Step by Step**
> 
> - Abhilasha tapped Add to cart and TalkBack said nothing at all.
> - Rupesh found that the toast mounted its region with the text already inside.
> - He moved one empty polite region into the app shell and sent toasts through it.
> - Typing in search now read every count so he added a 500 millisecond debounce.
> - A second pack of atta gave the same text so he cleared the region before writing it.
> - Nilima heard from the teacher that her next order arrived exactly right.

![The Ambikapur grocery app before and after fixing the toast and the search count and the repeated message](../images/live-regions-for-dynamic-content/story.png)

*Three announcer fixes made every cart change audible.*

---

## 7. Modelling an Announcer in Node

This Node.js 18 script runs on a fake clock. It mounts regions and debounces search counts and lets an assertive error cut ahead. It also drops a toast whose region came too late and repeats a message by clearing first.

```js
const SPEAK_MS = 800;
const DEBOUNCE_MS = 500;
const CLEAR_GAP_MS = 100;

const regions = new Map();
const queue = [];
const timers = [];
const timeline = [];
const stats = { spoken: 0, dropped: 0, ignored: 0, cut: 0, debounced: 0 };
let now = 0;
let speaking = null;
let userBusyUntil = 0;
let searchTimer = null;

const log = (text) => timeline.push(`${String(now).padStart(5)} ms  ${text}`);

const at = (t, fn) => {
  const timer = { t, fn, seq: timers.length, cancelled: false };
  timers.push(timer);
  return timer;
};

const mount = (id, politeness, initialText = "") => {
  regions.set(id, { politeness, text: initialText });
  if (!initialText) {
    log(`mount ${id} region (${politeness}) empty`);
    return;
  }
  log(`mount ${id} region (${politeness}) with "${initialText}" inside`);
  log(`  drop "${initialText}" because the region was not there before`);
  stats.dropped++;
};

const speak = (item) => {
  speaking = item;
  stats.spoken++;
  log(`  SAY [${item.politeness}] "${item.text}"`);
  at(now + SPEAK_MS, () => {
    if (speaking !== item) return;
    speaking = null;
    pump();
  });
};

const pump = () => {
  if (speaking || queue.length === 0) return;
  const next = queue[0];
  if (next.politeness === "polite" && now < userBusyUntil) {
    at(userBusyUntil, pump);
    return;
  }
  queue.shift();
  speak(next);
};

const enqueue = (item) => {
  if (item.politeness === "assertive") {
    queue.unshift(item);
    if (speaking && speaking.politeness === "polite") {
      log(`  cut "${speaking.text}" for an assertive message`);
      stats.cut++;
      speaking = null;
    }
  } else {
    queue.push(item);
    log(`  queue [polite] "${item.text}"`);
  }
  pump();
};

const setText = (id, text) => {
  const region = regions.get(id);
  if (!region) {
    log(`drop "${text}" because ${id} does not exist`);
    stats.dropped++;
    return;
  }
  if (region.text === text) {
    log(`ignore "${text}" because the text did not change`);
    stats.ignored++;
    return;
  }
  region.text = text;
  if (text === "") {
    log(`clear ${id} region`);
    return;
  }
  log(`set ${id} region to "${text}"`);
  enqueue({ text, politeness: region.politeness });
};

const typing = (until) => {
  userBusyUntil = until;
  log(`user starts typing until ${until} ms`);
};

const searchCount = (n) => {
  if (searchTimer) {
    searchTimer.cancelled = true;
    stats.debounced++;
  }
  log(`search results change to ${n} and wait ${DEBOUNCE_MS} ms`);
  searchTimer = at(now + DEBOUNCE_MS, () => {
    searchTimer = null;
    setText("status", `${n} results for atta`);
  });
};

const announceAgain = (id, text) => {
  setText(id, "");
  at(now + CLEAR_GAP_MS, () => setText(id, text));
};

at(0, () => {
  mount("status", "polite");
  mount("alert", "assertive");
  typing(900);
});
at(100, () => searchCount(120));
at(250, () => searchCount(48));
at(400, () => searchCount(12));
at(550, () => searchCount(9));
at(1200, () => mount("toast", "polite", "Added to cart"));
at(1300, () => setText("status", "Atta 5 kg added to cart"));
at(1400, () => setText("alert", "Payment failed. Card declined"));
at(3200, () => setText("status", "Atta 5 kg added to cart"));
at(3400, () => announceAgain("status", "Atta 5 kg added to cart"));

while (true) {
  const live = timers.filter((x) => !x.cancelled);
  if (live.length === 0) break;
  live.sort((a, b) => a.t - b.t || a.seq - b.seq);
  const timer = live[0];
  timer.cancelled = true;
  now = timer.t;
  timer.fn();
}

console.log("Announcement timeline");
for (const line of timeline) console.log(line);
console.log("");
console.log(`spoken ${stats.spoken} | dropped ${stats.dropped} | ignored ${stats.ignored} | cut ${stats.cut} | debounced ${stats.debounced}`);
```

Save it as announcer.mjs and run `node announcer.mjs` to see this output.

```plaintext
Announcement timeline
    0 ms  mount status region (polite) empty
    0 ms  mount alert region (assertive) empty
    0 ms  user starts typing until 900 ms
  100 ms  search results change to 120 and wait 500 ms
  250 ms  search results change to 48 and wait 500 ms
  400 ms  search results change to 12 and wait 500 ms
  550 ms  search results change to 9 and wait 500 ms
 1050 ms  set status region to "9 results for atta"
 1050 ms    queue [polite] "9 results for atta"
 1050 ms    SAY [polite] "9 results for atta"
 1200 ms  mount toast region (polite) with "Added to cart" inside
 1200 ms    drop "Added to cart" because the region was not there before
 1300 ms  set status region to "Atta 5 kg added to cart"
 1300 ms    queue [polite] "Atta 5 kg added to cart"
 1400 ms  set alert region to "Payment failed. Card declined"
 1400 ms    cut "9 results for atta" for an assertive message
 1400 ms    SAY [assertive] "Payment failed. Card declined"
 2200 ms    SAY [polite] "Atta 5 kg added to cart"
 3200 ms  ignore "Atta 5 kg added to cart" because the text did not change
 3400 ms  clear status region
 3500 ms  set status region to "Atta 5 kg added to cart"
 3500 ms    queue [polite] "Atta 5 kg added to cart"
 3500 ms    SAY [polite] "Atta 5 kg added to cart"

spoken 4 | dropped 1 | ignored 1 | cut 1 | debounced 3
```

Four search counts produced one spoken line at 1050 ms. The late toast was dropped and the payment error cut the polite count. The second Added to cart was ignored until the region was cleared.

---

## 8. Common Mistakes

These turn up in most audits of dynamic pages.

- **Mounting the region with its message.** Nothing gets read.
- **Assertive for everything.** Users get cut off mid sentence all day.
- **Announcing every keystroke.** The user cannot hear their own typing.
- **Testing only in one browser.** Support differs across NVDA and VoiceOver and TalkBack.

Test on NVDA in Windows and VoiceOver on Mac and iPhone and TalkBack on Android since each one behaves a little differently.

---

## 9. Interview Questions

Expect these when a design has toasts or chat or live search.

| Question | Short Answer |
|---|---|
| Which WCAG rule covers status messages? | Criterion 4.1.3 at level AA. |
| Polite or assertive for a cart update? | Polite. Keep assertive for urgent errors. |
| Why is a new toast sometimes silent? | Its region was not in the page before the text. |
| How do you repeat the same message? | Clear the region and write it again after a short delay. |
| When do you move focus instead? | When the user must act next as in a dialog. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Changes without focus movement are silent unless a live region speaks them.
- WCAG 4.1.3 requires status messages to be announced.
- Use status for polite news and alert for urgent errors and log for chat.
- Render regions empty at load and then change the text.
- Clear and rewrite to repeat a message and debounce noisy counts.
- Give toasts enough time and test on NVDA and VoiceOver and TalkBack.

The next lesson is **Color Contrast and Visual Accessibility**.
