# Thinking in Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/thinking-in-components

The last module ended at the level of a whole page. This module goes one level down into the page itself. Every modern UI framework asks you to build screens out of components. Writing a component is easy. Deciding where one component ends and the next begins is the real skill. Get the boundaries right and a feature change touches one small file. Get them wrong and every change becomes a gamble on the whole screen.

![A booking screen split into components. AppHeader at the top. TractorCard and PriceBreakdown side by side. SlotPicker and OperatorToggle below them. ConfirmButton at the bottom](../images/thinking-in-components/overview.png)

*One booking screen split into pieces that each have one job.*

This lesson shows what makes a good component and how to spot components in a design. It covers how big a component should be and the levels components usually sit at. You will read how a farm machine rental app in Karnal split one huge booking screen. A short demo then builds three screens from small components and checks one of them on its own.

---

## 1. Understanding Components

These words come up whenever people talk about splitting a screen.

- **Component:** A piece of UI with its own markup and style and behaviour. It takes inputs and draws one part of the screen.
- **Responsibility:** The one job a component does. Showing a machine card is one job. Working out a price is another.
- **Boundary:** The edge of a component. Inputs come in and events go out. Everything else stays inside.
- **Granularity:** How big each component is. It ranges from one huge screen file to one tiny file per HTML tag.
- **Cohesion:** How closely the parts inside a component belong together. High cohesion means everything inside serves the same job.
- **Reuse:** Using the same component on more than one screen with different inputs.

> 💡 **Think of It Like This**
> 
> Think about how Indian Railways puts a train together. Coaches come out of factories in a few standard designs. There is the sleeper coach and the AC three tier coach and the pantry car and the luggage van. Each coach has one job and is built and tested on its own.
> 
> Every coach joins the next through a standard coupling. That small agreed joint is why a pantry car can run with one train this week and another train next week. When one coach develops a fault the railway detaches it and puts in a spare. The rest of the train still leaves on time.
> 
> Nobody builds a separate coach for every berth either. That would give you a thousand couplings and no train.
> 
> **A screen is the train and each component is a coach with one job. The coupling is the small set of inputs and events a component exposes. A screen built as one welded piece cannot swap out a broken part. A coach for every berth is the opposite mistake.**

---

## 2. What Makes a Good Component

Good components share a handful of qualities. Each one also has a warning sign that is easy to spot in a code review.

| Quality | What It Means | Warning Sign |
|---|---|---|
| One job | You can describe it in one short sentence | The description needs the word and three times |
| Clear inputs | Everything it needs arrives as inputs | It reads globals or reaches into other components |
| Hidden insides | Callers do not know how it works inside | A parent pokes at its internal markup |
| Named for its role | The name says what it is in the product | Names like LeftBox or Wrapper2 |
| Works alone | You can draw it with sample inputs and see it | It only works inside one particular page |

The React docs page called Thinking in React gives the same advice. It suggests breaking the UI into a hierarchy of components and using the single responsibility principle to decide the split. Tools such as Storybook exist for the last row. They let a team render every component alone with sample inputs.

---

## 3. Spotting Components in a Design

Start from the design file or a rough sketch of the screen. Draw a box around anything that matches one of these signals.

1. **It repeats.** Anything that appears more than once such as a card in a list is a component.
2. **It has its own job.** A price summary does a different job from a date picker even when they sit side by side.
3. **It changes for its own reason.** Prices change when the business changes its rules. The date picker changes when the design team changes it.
4. **It loads or fails on its own.** A block that waits for its own data needs its own loading and error state.
5. **Another team owns it.** A shared header owned by a platform team should be its own component.

Look again at the booking screen at the top of this lesson. The card repeats on the search screen. The price changes for business reasons. The slot picker changes for design reasons. Each signal points to a separate box.

---

## 4. How Big Should a Component Be

Both extremes hurt. The goal is the middle of this range.

![Too big means one file runs the whole screen and every change risks every feature. About right means each box has one clear job and a change touches one or two boxes. Too small means a component for every tag and five files to follow one plain label](../images/thinking-in-components/granularity.png)

*Aim for the middle column.*

These signals help you decide whether to split a piece out or leave it inside its parent.

| Split It Out When | Keep It Inside When |
|---|---|
| It repeats on this screen or another one | It appears once and is only a few lines |
| It has state or logic of its own | It is plain markup with no behaviour |
| It changes for a different reason than its parent | It always changes together with its parent |
| It needs its own loading or error state | Splitting would mean passing ten values through a wrapper |

- **The God Component**: One file draws the whole screen and holds all its logic. Every developer edits it in every sprint. A change to the date picker can break the price because both share the same variables.
- **Wrapper Soup**: Every div became a component. A plain label passes through five files before it reaches the screen. Nobody can find where anything actually happens.

Do not make something reusable before a second screen needs it. A common rule of thumb is the rule of three. Write it once. Copy it the second time if you must. Pull out a shared component the third time when you can see what really varies.

> **Golden Rule**
> 
> If you cannot describe what a component does in one short sentence it is doing too much. Split it along that sentence.

---

## 5. Four Levels of Components

Most codebases end up with components at four rough levels. Knowing the levels helps you decide what each component may know.

![A Button is a primitive that knows nothing about the business. A TractorCard is a composite that knows one kind of thing. A BookingForm is a section that runs one user task. OwnerEarnings is a screen that fills a whole route](../images/thinking-in-components/levels.png)

*Each level knows a little more about the business than the one before it.*

A Button knows nothing about tractors. A TractorCard knows about machines but nothing about bookings. A screen knows everything about one route. Keeping business rules out of primitives is what lets the same Button work in the farmer app and the owner app. A later lesson on layered frontend architecture builds on this idea.

---

## 6. A Real Story: The Booking Screen Nobody Wanted to Touch

Karnal in Haryana sits in the middle of wheat and paddy country. Many small farmers there cannot afford a tractor of their own. They rent one by the hour from an owner in a nearby village.

A Karnal startup built an app for those rentals. Farmers search for a machine and book a slot. Owners see their bookings and earnings in a second app. Frontend developer Mohit Dahiya wrote the booking screen in three weeks before the wheat harvest. It was one file of about 1,600 lines. It drew the machine card and the slot picker and the price and the confirm button. All of them shared one set of local variables.

When the owner app needed the same card and price a teammate copied about 300 lines into it. Before the paddy season product manager Neha Rana asked for a new option. Farmers could hire a driver with the machine for ₹200 an hour. Mohit added it to the booking screen. Nobody remembered the copy in the owner app.

![The driver charge was added to a 1,600 line BookingScreen. Three hundred lines had been copied into OwnerEarnings with its own price math. Farmers paid ₹4,400 while owners saw ₹3,600](../images/thinking-in-components/story-before.png)

*One change and two copies of the same math.*

Farmers paid ₹4,400 for four hours while owners saw earnings of ₹3,600 for the same booking. Owners rang the support line and accused the company of keeping the driver money. In the same week a small change to the slot picker reset the driver option because both used one shared variable. Mohit asked for one sprint to split the screen before anyone added another feature.

> 💡 **Step by Step**
> 
> - He printed the booking screen and drew a box around each part that had its own job.
> - He wrote one sentence for each box. Any box whose sentence needed the word and twice was split again.
> - The price math moved into PriceBreakdown with hours and rate and the driver choice as inputs.
> - TractorCard now took a machine and an action label so both apps could use it with different buttons.
> - SlotPicker got its own component with the day and hours as inputs. It no longer shared variables with the price.
> - The copied 300 lines were deleted from the owner app and the same components went in their place.
> - Small checks for PriceBreakdown were written that ran without any screen around them.

Here is how the two apps looked after the split. Both screens lean on the same pieces.

![A grid of components and screens. PriceBreakdown and TractorCard are used by both the farmer booking screen and the owner earnings screen. SlotPicker is used only by the booking screen](../images/thinking-in-components/story-after.png)

*One home for the price math and two screens that share it.*

Later that season the company added a diesel surcharge for long bookings. It was one change in PriceBreakdown and one new check. Both apps showed the same total from the first day. Complaints about earnings stopped.

---

## 7. Components as Functions in JavaScript

In React a component is a function that takes inputs and returns UI. Vue and Svelte and Angular describe components in their own ways but the idea is the same. This demo uses plain functions that return lines of text so it runs with no framework. It builds three screens from the same small components and checks PriceBreakdown on its own.

The code needs Node.js 18 or newer and uses no packages.

```js
const registry = new Map();
let screen = "";

function component(name, job, render) {
  registry.set(name, { job, screens: new Set() });
  return (props) => {
    registry.get(name).screens.add(screen);
    return render(props);
  };
}

const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const Badge = component("Badge", "shows a short status word", ({ text }) => `[${text}]`);

const Button = component("Button", "shows one action", ({ label }) => `( ${label} )`);

const TractorCard = component("TractorCard", "shows one machine and its rate", ({ machine, action }) => [
  `${machine.name} ${Badge({ text: machine.free ? "Free today" : "Booked" })}`,
  `  ${rupees(machine.perHour)} per hour from ${machine.village}`,
  `  ${Button({ label: action })}`,
]);

const PriceBreakdown = component("PriceBreakdown", "turns hours and options into a total", ({ hours, perHour, operator }) => {
  const rent = hours * perHour;
  const driver = operator ? hours * 200 : 0;
  const lines = [`Rent ${hours} h x ${rupees(perHour)} = ${rupees(rent)}`];
  if (operator) lines.push(`Operator ${hours} h x ₹200 = ${rupees(driver)}`);
  lines.push(`Total ${rupees(rent + driver)}`);
  return { lines, total: rent + driver };
});

const SlotPicker = component("SlotPicker", "lets the farmer pick a day and hours", ({ day, hours }) => `Day ${day} for ${hours} hours`);

const MACHINES = [
  { id: 1, name: "Tractor 45 HP", perHour: 900, village: "Gharaunda", free: true },
  { id: 2, name: "Tractor 50 HP with rotavator", perHour: 1200, village: "Nilokheri", free: false },
];

function render(name, draw) {
  screen = name;
  console.log(name);
  for (const line of draw().flat()) console.log(`  ${line}`);
  console.log("");
}

render("Farmer search screen", () => MACHINES.map((m) => TractorCard({ machine: m, action: "Book" })));

render("Farmer booking screen", () => [
  TractorCard({ machine: MACHINES[0], action: "Change machine" }),
  SlotPicker({ day: "14 Apr", hours: 4 }),
  PriceBreakdown({ hours: 4, perHour: 900, operator: true }).lines,
  Button({ label: "Confirm booking" }),
]);

render("Owner earnings screen", () => [
  TractorCard({ machine: MACHINES[0], action: "Edit listing" }),
  PriceBreakdown({ hours: 4, perHour: 900, operator: true }).lines,
]);

screen = "checks";
const CASES = [
  { hours: 4, perHour: 900, operator: false, want: 3600 },
  { hours: 4, perHour: 900, operator: true, want: 4400 },
  { hours: 0, perHour: 1200, operator: true, want: 0 },
];
console.log("PriceBreakdown checked on its own");
for (const c of CASES) {
  const got = PriceBreakdown(c).total;
  console.log(`  ${`${c.hours} h at ${rupees(c.perHour)}`.padEnd(14)} operator ${c.operator ? "yes" : "no "}  ${rupees(got).padEnd(7)} ${got === c.want ? "ok" : "WRONG"}`);
}

console.log("\nComponent       Job                                     Used on");
for (const [name, info] of registry) {
  const screens = [...info.screens].filter((s) => s !== "checks").map((s) => s.replace(" screen", ""));
  console.log(`${name.padEnd(16)}${info.job.padEnd(40)}${screens.join(", ")}`);
}
```

Save the file as components.mjs and run `node components.mjs` in a terminal.

```plaintext
Farmer search screen
  Tractor 45 HP [Free today]
    ₹900 per hour from Gharaunda
    ( Book )
  Tractor 50 HP with rotavator [Booked]
    ₹1,200 per hour from Nilokheri
    ( Book )

Farmer booking screen
  Tractor 45 HP [Free today]
    ₹900 per hour from Gharaunda
    ( Change machine )
  Day 14 Apr for 4 hours
  Rent 4 h x ₹900 = ₹3,600
  Operator 4 h x ₹200 = ₹800
  Total ₹4,400
  ( Confirm booking )

Owner earnings screen
  Tractor 45 HP [Free today]
    ₹900 per hour from Gharaunda
    ( Edit listing )
  Rent 4 h x ₹900 = ₹3,600
  Operator 4 h x ₹200 = ₹800
  Total ₹4,400

PriceBreakdown checked on its own
  4 h at ₹900    operator no   ₹3,600  ok
  4 h at ₹900    operator yes  ₹4,400  ok
  0 h at ₹1,200  operator yes  ₹0      ok

Component       Job                                     Used on
Badge           shows a short status word               Farmer search, Farmer booking, Owner earnings
Button          shows one action                        Farmer search, Farmer booking, Owner earnings
TractorCard     shows one machine and its rate          Farmer search, Farmer booking, Owner earnings
PriceBreakdown  turns hours and options into a total    Farmer booking, Owner earnings
SlotPicker      lets the farmer pick a day and hours    Farmer booking
```

Here is what each part of the code does.

1. **component.** Wraps a render function and records which screen used it. Real frameworks do not need this wrapper. It only exists to print the table at the end.
2. **Badge and Button.** Primitives that know nothing about tractors.
3. **TractorCard.** A composite that shows one machine. The action label is an input so each screen picks its own button.
4. **PriceBreakdown.** The price math in one place. It returns the lines to show and the total.
5. **render.** Draws one screen from the output of its components.

Look at the owner earnings screen. It shows the same ₹4,400 as the farmer booking screen because both call the same PriceBreakdown. The three checks run without any screen at all. The last table is the component list you would sketch in an interview. Each name has one job and you can see where it is reused.

Try these changes yourself.

1. Add a surcharge of ₹50 an hour for bookings over six hours inside PriceBreakdown and add a check for it.
2. Add a Badge for machines that need a deposit and notice that only TractorCard changes.
3. Merge SlotPicker and PriceBreakdown into one function and see how hard it becomes to check the price alone.

---

## 8. Common Mistakes

These mistakes show up in real codebases and in interview sketches alike.

- Splitting the screen by layout regions such as LeftColumn instead of by job.
- Building one huge screen component with a plan to split it later.
- Wrapping every div in its own component until a plain label passes through five files.
- Making a component generic before a second screen needs it.
- Copying a component into another screen instead of reusing it.
- Putting business rules such as prices inside primitives like Button.

---

## 9. Interview Questions

These questions check whether you can split a screen with good reasons.

| Question | Short Answer |
|---|---|
| What is a component? | A piece of UI with its own markup and style and behaviour that takes inputs and draws part of the screen. |
| How do you decide where to split a screen? | Split along jobs. Parts that repeat or change for their own reason or load on their own get their own component. |
| What is a god component? | One component that runs a whole screen so every change risks every feature. |
| Can components be too small? | Yes. If following one label means opening five files the split went too far. |
| When should you make a component reusable? | When a second or third real use appears and you can see what varies. |
| Why keep business rules out of primitives? | So the same Button or Badge works in every product without changes. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- See a screen as pieces that each have one job.
- A good component has clear inputs and hidden insides and a name from the product.
- Split when something repeats or changes for its own reason or loads on its own.
- Avoid both the god component and wrapper soup.
- Reuse after a real need appears and not before.
- Primitives know nothing about the business while screens know the most.

The next lesson **Props vs State vs Context** looks at the three ways data reaches a component and when to use each one.
