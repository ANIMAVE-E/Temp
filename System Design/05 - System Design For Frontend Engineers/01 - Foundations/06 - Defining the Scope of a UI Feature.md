# Defining the Scope of a UI Feature

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/defining-the-scope-of-a-ui-feature

Every UI feature can grow forever. A notifications panel can have settings and filters and grouping and sounds and email digests. A design round has 45 minutes and a real project has a deadline. **Scope** is the line you draw between what you will design now and what you will not. Draw it early and out loud and the rest of the work has a shape. Skip it and you spend the round chasing every idea that comes up.

![Three buckets for a notifications panel. In scope holds the bell with an unread count and the panel with the latest items and tapping to open and mark read. Later holds loading older items and grouping similar ones. Out of scope holds the settings page and how the server sends a push and apps for Android and iOS](../images/defining-the-scope-of-a-ui-feature/overview.png)

*Three buckets. Only the first one gets designed in depth.*

This lesson shows how to pick out the core flow of a feature and how to sort every other idea into in scope or later or out. You will see what a scope box looks like on a whiteboard. Then you will read about a gate entry app that kept growing until it missed its launch. A small JavaScript demo at the end sorts a feature list and checks it against a time budget.

---

## 1. Understanding Scope

These words help you talk about scope clearly with an interviewer or a product manager.

- **Scope:** The agreed set of things you will design or build in the time you have.
- **In scope:** Parts you will design in depth with components and data and states.
- **Later list:** Ideas you mention once so the design leaves room for them. You do not design them now.
- **Out of scope:** Parts you openly leave out. They may be real features but not for this round or this release.
- **Core flow:** The shortest path through the feature that delivers its main value to the user.
- **Scope creep:** Small additions that pile up until the work can no longer finish on time.

> 💡 **Think of It Like This**
> 
> Think about the painter who comes to quote for your flat before Diwali. He does not start mixing paint at the door. He walks through every room with you and agrees on the job.
> 
> Your two bedrooms and the hall get painted this week. The kitchen wall has damp so it waits until the waterproofing is done. The outer wall of the building belongs to the society and is not his job at all.
> 
> If you skip that walk the job never ends. Every day you point at one more wall and one more door. The painter is busy for a month and your guests arrive to a half painted hall.
> 
> **This week is in scope. The kitchen is the later list. The outer wall is out of scope. The walk through is the conversation you have before you design.**

---

## 2. Why Scope Comes Before Design

Scope sits right after the clarifying questions and right before the component tree. It turns the answers you collected into a short promise.

- **No Scope**: The candidate designs the panel and then the settings page and then email digests. Each part gets five shallow minutes. When the interviewer asks how the unread count stays correct across two tabs there is no time left to answer well.
- **Clear Scope**: The candidate writes six items in scope and three out. Every minute goes to those six. The unread count across tabs gets a real answer because nothing else is competing for the time.

A narrow design with real depth beats a wide design with none. Interviewers score depth. They rarely reward breadth that stays on the surface.

---

## 3. Find the Core Flow First

The core flow is the spine of the feature. Ask what a user must be able to do for the feature to be worth shipping at all.

![The bell shows 3 unread. The panel opens with the latest 20. The user taps one to open the linked post. The item is marked read and the count drops](../images/defining-the-scope-of-a-ui-feature/core-flow.png)

*The core flow of a notifications panel in four steps.*

Everything on this path starts in scope. That includes the states around each step and not only the happy path.

| Step on the Core Flow | States You Must Design |
|---|---|
| Bell shows the unread count | Zero unread and a large count such as 99 plus |
| Panel opens with the latest items | Loading and empty and failed to load |
| Tap opens the linked item | Item deleted or no longer allowed |
| Item is marked read | Marking fails on a bad network and must try again |

These states are where real users get stuck. Designing them is part of the core flow and never an extra.

---

## 4. A Simple Filter for Every Other Idea

Once the core flow is fixed new ideas will keep arriving. Run each one through three quick questions.

![A feature idea is checked. If it is on the core flow it is in scope. If not and the interviewer asked for it then it is also in scope. If not and it shapes the design it goes on the later list and is mentioned once. Otherwise it is out of scope](../images/defining-the-scope-of-a-ui-feature/filter.png)

*Three questions sort any idea into one of the three buckets.*

Here is the filter applied to ideas for the notifications panel.

| Idea | Bucket | Why |
|---|---|---|
| Live badge for new notifications | In scope | The interviewer asked about it |
| Load older items on scroll | Later | The API should return a cursor so this is easy to add |
| Group five likes into one row | Later | It changes how list items are shaped |
| Mark all as read | Out | Small and does not change the design |
| Notification settings page | Out | A separate screen with its own design |
| How the server sends push messages | Out | Backend work and not part of this round |

The later list does real work. Mentioning that older items will load on scroll lets you shape the API with a cursor today. You spend one sentence on it and the design is ready for it.

---

## 5. Scoping in the Interview Room

In an interview the scope should take about a minute to write and a minute to agree.

1. Say the goal of the feature in one sentence.
2. List the in scope items in the order of the core flow.
3. Add the later list and the out of scope list underneath.
4. Ask the interviewer if this matches what they want to discuss.
5. Keep the box on the board and point to it when a new idea comes up.

Here is what that box might look like for the notifications panel.

```plaintext
SCOPE: Notifications panel on the web app

Goal
  A signed in user sees what is new and opens it in one tap

In scope
  Bell with unread count
  Panel with the latest 20 notifications
  Tap opens the linked item and marks it read
  Loading, empty and error states
  New notifications appear live while the tab is open

Later (mentioned, not designed)
  Load older notifications on scroll
  Group similar notifications

Out of scope
  Notification settings
  How the server sends push messages
  Native mobile apps
```

The interviewer may move one item across the line. That is fine and it is the point. You now know exactly where the depth is expected.

> **Golden Rule**
> 
> Scope is a promise and not a wall. When the interviewer adds something then ask what it replaces or move a later item out.

---

## 6. A Real Story: The Gate App That Missed Diwali

Ahmedabad has thousands of gated housing societies. A startup there sells an app that handles maintenance bills and notices and visitor entry for them.

Founder Hetal Shah asked frontend lead Nirav Patel to build visitor entry before the Diwali rush of deliveries. The plan was three weeks. Every weekly demo went well and every demo ended with one more idea.

![Week 1 was visitor entry. Week 2 added visitor photos. Week 3 added a number plate reader. Week 4 added a usage dashboard. Week 5 added guard languages. By week 6 nothing had shipped](../images/defining-the-scope-of-a-ui-feature/creep.png)

*Each addition sounded small. Together they filled six weeks.*

Diwali came and went. Guards at the gates still wrote names in paper registers. The team had built half of five features and all of none.

Nirav stopped the next demo and wrote a scope box with Hetal on a single sheet.

> 💡 **Step by Step**
> 
> - He wrote the goal in one line. A guard gets a resident's answer for a visitor in under a minute.
> - He listed every requested feature on the same sheet.
> - He kept only what that goal needed. Guard entry and the resident request and the answer on the guard screen and a timeout.
> - He moved photos and frequent visitor passes to the later list.
> - He moved the number plate reader and the dashboard out with one line of reason each.
> - Hetal signed off and they agreed that any new idea must swap out an existing one.

The flow they shipped was short enough to fit on a sticky note.

![The guard types the visitor name and flat number. The resident gets a request. If they answer within two minutes the guard screen shows approved or denied. If not the guard screen says call the resident](../images/defining-the-scope-of-a-ui-feature/cut.png)

*The whole first release. One path and one timeout.*

It went live twelve days later. Within a month most societies on the app had dropped their paper registers. Visitor photos shipped the following month with no rush at all.

---

## 7. Sort a Feature List in JavaScript

This demo runs the three question filter over eleven ideas for the notifications panel. Then it checks whether the in scope items fit a 30 minute design budget.

The code needs Node.js 18 or newer and uses no packages.

```js
const DESIGN_BUDGET_MINUTES = 30;

const FEATURES = [
  { name: "Bell with unread count", core: true, minutes: 4 },
  { name: "List of latest notifications", core: true, minutes: 6 },
  { name: "Open the linked item", core: true, minutes: 3 },
  { name: "Mark as read on open", core: true, minutes: 3 },
  { name: "Loading, empty and error states", core: true, minutes: 4 },
  { name: "New ones appear live", asked: true, minutes: 6 },
  { name: "Load older on scroll", shapesDesign: true, minutes: 5 },
  { name: "Group similar notifications", shapesDesign: true, minutes: 6 },
  { name: "Mark all as read", minutes: 2 },
  { name: "Notification settings page", minutes: 8 },
  { name: "Sending push from the server", minutes: 10 },
];

function bucketOf(feature) {
  if (feature.core) return { bucket: "in", reason: "on the core flow" };
  if (feature.asked) return { bucket: "in", reason: "interviewer asked for it" };
  if (feature.shapesDesign) return { bucket: "later", reason: "mention it so the design leaves room" };
  return { bucket: "out", reason: "not needed for this round" };
}

const buckets = { in: [], later: [], out: [] };
for (const feature of FEATURES) {
  const { bucket, reason } = bucketOf(feature);
  buckets[bucket].push({ ...feature, reason });
}

for (const name of ["in", "later", "out"]) {
  console.log(`${name.toUpperCase()} (${buckets[name].length})`);
  for (const f of buckets[name]) console.log(`  ${f.name.padEnd(32)} ${String(f.minutes).padStart(2)} min  ${f.reason}`);
}

const used = buckets.in.reduce((sum, f) => sum + f.minutes, 0);
const everything = FEATURES.reduce((sum, f) => sum + f.minutes, 0);
console.log(`\nIn scope needs ${used} of ${DESIGN_BUDGET_MINUTES} design minutes ${used <= DESIGN_BUDGET_MINUTES ? "and fits" : "and does not fit"}`);
console.log(`Designing everything would need ${everything} minutes`);
```

Save the file as scope_triage.mjs and run `node scope_triage.mjs` in a terminal.

```plaintext
IN (6)
  Bell with unread count            4 min  on the core flow
  List of latest notifications      6 min  on the core flow
  Open the linked item              3 min  on the core flow
  Mark as read on open              3 min  on the core flow
  Loading, empty and error states   4 min  on the core flow
  New ones appear live              6 min  interviewer asked for it
LATER (2)
  Load older on scroll              5 min  mention it so the design leaves room
  Group similar notifications       6 min  mention it so the design leaves room
OUT (3)
  Mark all as read                  2 min  not needed for this round
  Notification settings page        8 min  not needed for this round
  Sending push from the server     10 min  not needed for this round

In scope needs 26 of 30 design minutes and fits
Designing everything would need 57 minutes
```

Here is what each part of the code does.

1. **FEATURES.** Eleven ideas with flags for core flow and interviewer request and design impact plus a rough time cost.
2. **bucketOf.** The filter from section 4. It returns a bucket and a short reason.
3. **buckets.** Groups every idea into in or later or out.
4. **The budget check.** Adds up the minutes for in scope items and compares them with everything.

The six in scope items need 26 minutes and fit. Designing all eleven ideas would need 57 minutes which is more than the whole round. The filter is what makes depth possible.

Try these changes yourself to see the line move.

1. Mark the settings page as asked and see the budget stop fitting.
2. Set the design budget to 20 minutes and decide which in scope item you would move to later.
3. Add a reason field for out items so each one has a line you could say aloud.

---

## 8. Common Mistakes

These mistakes make scope fuzzy even when everyone means well.

- Never saying the scope aloud and hoping the interviewer guesses it.
- Designing only the happy path and calling the states extra.
- Saying everything is in scope to look ambitious.
- Leaving out something the interviewer clearly cares about.
- Adding every new idea without removing anything.
- Throwing away later items instead of letting them shape the API.

> **Golden Rule**
> 
> A short scope designed in depth beats a long one designed on the surface. Cut early so you can go deep.

---

## 9. Interview Questions

These questions check whether scoping is clear to you.

| Question | Short Answer |
|---|---|
| What is scope in a design round? | The agreed set of things you will design in depth in the time you have. |
| What is the core flow? | The shortest path through the feature that delivers its main value. |
| Are loading and error states part of scope? | Yes. They belong to every step on the core flow. |
| What goes on the later list? | Ideas that shape the design so you mention them once without designing them. |
| What do you do when the interviewer adds a feature? | Accept it and ask what it replaces or move a later item out. |
| Why not design everything? | Depth is what gets scored and there is never time for depth everywhere. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Scope is the line between what you design now and what you do not.
- Pick the core flow first and put it in scope with all its states.
- Sort every other idea into in scope or later or out.
- Later items get one sentence so the design leaves room for them.
- Write the scope box on the board and get a yes.
- Treat new requests as swaps and not as additions.

The next lesson **Functional and Non Functional Requirements for UI** shows how to describe what the in scope features must do and how well they must do it.
