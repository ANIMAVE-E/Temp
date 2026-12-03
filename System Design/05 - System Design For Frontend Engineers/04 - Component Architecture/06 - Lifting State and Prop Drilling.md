# Lifting State and Prop Drilling

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/lifting-state-and-prop-drilling

Sooner or later two components on one screen need the same value. A group size picker and a price summary both care about how many people are coming. If each keeps its own copy the two will disagree the first time something changes. The standard fix is to **lift the state** into a parent above both and pass it down. That fix has a cost of its own. The further up the state moves the more components it must pass through on the way down. Those long chains of hand offs are called **prop drilling**.

![BookingPage owns the rafters count. It passes the value and onChange to GroupPicker which shows and changes it. It passes rafters to PriceSummary and WaiverList which only read it](../images/lifting-state-and-prop-drilling/overview.png)

*One owner above the siblings that share a value.*

This lesson explains why copies drift apart and how to lift state in four steps. It covers how high to lift and when lifting turns into drilling. It then shows three ways out with the one most people forget first. You will read how a rafting company in Rishikesh sold trips for four to groups of six. A demo then rebuilds both of its bugs and both fixes in plain JavaScript.

---

## 1. Understanding Lifting State and Prop Drilling

These words come up whenever two parts of a screen share data.

- **Shared state:** A value that more than one component reads or changes.
- **Lifting state up:** Moving a value out of the components that use it and into a parent above them. The parent passes it down as props.
- **Closest common parent:** The lowest component in the tree that contains every component that needs the value.
- **Single source of truth:** The rule that each value has exactly one owner. Everyone else reads it from that owner.
- **Prop drilling:** Passing a prop through components that do not use it just to reach a deeper child.
- **Colocation:** Keeping state as close as possible to the components that use it.

> 💡 **Think of It Like This**
> 
> Picture a game of gully cricket in a narrow lane on a Sunday. At first each team keeps the score in its head. By the tenth over the batting side says 62 and the fielding side says 55. The game ends in an argument and not a result.
> 
> Next Sunday the boys draw a chalk scoreboard on the wall of the corner house. The wall faces the whole pitch. Nobody keeps a private score any more. A batter who hits a four calls it out and the scorer updates the wall. Everyone reads the same number.
> 
> One problem remains. A boy fielding far down the lane cannot see the wall. The score reaches him through the bowler and then mid on and then long on. None of them needs the number. They only pass it along. One slip and the fielder hears the wrong target.
> 
> **The private scores are copies of state in sibling components. The wall is state lifted into a parent that every player can see. The chain of fielders is prop drilling. Each fielder in the middle is a component that carries a prop it never reads.**

---

## 2. Why Copies Drift Apart

Copies look harmless because they start with the same value. They stay equal only until one of them changes.

![Before lifting GroupPicker holds a count of 6 while PriceSummary and WaiverList still hold 4. After lifting BookingPage owns rafters as 6 and all three children show 6](../images/lifting-state-and-prop-drilling/copies.png)

*Three copies drift apart. One owner keeps them in step.*

A plus button inside GroupPicker changes the picker's own count. The summary and the waiver list never hear about it. Developers often try to patch this with effects that copy the value from one component to another. That adds a render after every change and still leaves a moment where the screen disagrees with itself. The clean answer is to stop keeping copies at all.

---

## 3. Lifting State in Four Steps

Lifting state is a small refactor with a fixed recipe. The React docs describe the same idea.

1. Find every component that reads the value or changes it.
2. Find their closest common parent.
3. Move the state into that parent and delete every copy.
4. Pass the value down as a prop. Pass a callback down to whichever child changes it.

```js
function BookingPage({ trip }) {
  const [rafters, setRafters] = useState(4);
  return (
    <>
      <GroupPicker value={rafters} onChange={setRafters} />
      <PriceSummary rafters={rafters} perHead={trip.perHead} />
      <WaiverList count={rafters} />
    </>
  );
}
```

Notice that GroupPicker just became a controlled component. It shows the value it is given and reports changes upward. Lifting state and controlling a component are two views of the same move.

The next question is how high to lift. These signals help.

| Lift It When | Keep It Local When |
|---|---|
| Two components must show the same value | Only one component ever reads it |
| A parent must react to a change in a child | It is UI detail such as hover or an open menu |
| The value must survive when a child unmounts | It is fine for it to reset when the component goes away |

Lift to the closest common parent and stop there. Each level higher means more components redraw on every change. It also moves the code further from the components that use it.

---

## 4. When Lifting Turns Into Prop Drilling

Lifting has a side effect. The higher the owner sits the longer the path down to the components that read the value.

![BookingPage owns rafters and coupon. BookingLayout and SidePanel and TripCard each pass them on without using them. Only PriceSummary at the bottom reads them](../images/lifting-state-and-prop-drilling/drilling.png)

*Three components carry data they never read.*

Passing a prop down two or three levels is normal. It is explicit and easy to trace. Trouble starts when the path is long and the components in the middle never read what they carry.

- **Every middle API grows.** SidePanel now accepts rafters and a coupon even though it only draws a column.
- **Every new value touches many files.** Adding one prop means editing each component on the path.
- **Branches get missed.** When the path splits for phone and desktop one branch can quietly drop the prop.
- **Middle components stop being reusable.** A layout that demands booking data cannot serve another page.

---

## 5. Three Ways Out of Prop Drilling

The right fix depends on what the middle components do with the props.

![If the middle components only lay things out pass elements as children or slots. If many distant readers need a value that rarely changes put it in context. Otherwise keep passing props or use a store](../images/lifting-state-and-prop-drilling/fixes.png)

*The answer depends on the middle of the tree.*

The first option is the one people forget. If the middle components only arrange things the owner can build the final element itself. It then passes that element down as children or a slot. The data skips the middle with no new tool at all.

```js
function BookingPage({ trip }) {
  const [rafters, setRafters] = useState(4);
  const [coupon, setCoupon] = useState("");
  const summary = (
    <PriceSummary rafters={rafters} perHead={trip.perHead} coupon={coupon} />
  );
  return (
    <BookingLayout
      main={<GroupPicker value={rafters} onChange={setRafters} />}
      side={<TripCard trip={trip}>{summary}</TripCard>}
    />
  );
}
```

BookingLayout now takes two slots and places them. It knows nothing about rafters or coupons. The React docs give the same order of advice. Before reaching for context try plain props and then try passing JSX as children.

- **Context**: Good for values that many distant components read and that rarely change. The logged in user and the language are classic examples. Every reader redraws when the value changes so it is a poor home for a coupon typed letter by letter.
- **A Store Library**: Tools such as Redux and Zustand keep state outside the tree. Any component can subscribe to the slice it needs. They suit app wide state with many writers. The State Management module covers them in depth.

> **Golden Rule**
> 
> Lift state only as high as the lowest parent that covers every reader. When props start passing through components that never read them pass elements down instead of data.

---

## 6. A Real Story: The Raft Booked for Four

Rishikesh in Uttarakhand is where many people from north India try white water rafting for the first time. A rafting company there takes bookings on its website. College groups and office teams pick a trip and a date and the number of rafters. Every rafter must also sign a safety waiver before getting into the raft.

Frontend developer Manish Rawat built the booking page from three parts. GroupPicker had plus and minus buttons and kept the count in its own state. PriceSummary read the count once from the link when the page loaded. WaiverList did the same and drew one waiver form per rafter.

A group of six friends opened a link that a colleague had shared for four. They tapped plus twice and the picker showed six. The summary still showed ₹3,000 for four people and there were only four waiver forms. They paid and turned up at the river on a busy Saturday. Operations head Ankita Semwal had two rafters with no waiver and no payment. It had happened a dozen times that month.

Manish lifted the count into BookingPage and the mismatch stopped. A month later marketing asked for coupon codes. The coupon lived next to the count in BookingPage. To reach PriceSummary it travelled through BookingLayout and SidePanel and TripCard. On phones the layout used MobileTripCard instead and nobody added the coupon there. Phone users typed GANGA10 and the summary kept the full price. Many closed the page before reaching payment where the discount would have shown up.

> 💡 **Step by Step**
> 
> - Manish listed every component between BookingPage and PriceSummary and wrote down what each one actually read.
> - SidePanel read nothing and only wrapped TripCard in a div. It was deleted.
> - BookingLayout now took two slots called main and side and placed them in a grid.
> - BookingPage built the PriceSummary element itself with the count and the coupon.
> - TripCard and MobileTripCard took the summary as children instead of price props.
> - No context was added because the coupon had one reader and changes with every key.

![BookingLayout carried four data props and now only places two slots. SidePanel carried three and was deleted. TripCard carried a coupon it never read and now takes the summary as children. MobileTripCard left out the coupon and now takes the summary as children. PriceSummary got its props from four levels up and is now built by the page that owns the data](../images/lifting-state-and-prop-drilling/story-fix.png)

*The middle of the tree stopped carrying booking data.*

Phone and desktop now render the same summary element so a branch cannot drop a prop again. A later festive discount touched two files instead of five. Groups arriving at the river matched their bookings again.

---

## 7. Lifting and Drilling in Plain JavaScript

This demo uses plain functions as components. It replays the sibling copies and the lifted count first. Then it drills the coupon through the tree on desktop and phone and counts the props that pass through without being read. Last it builds the summary in the page and passes it down as an element.

The code needs Node.js 18 or newer and uses no packages.

```js
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const TRIP = { name: "Morning rafting trip", perHead: 750 };
const COUPONS = { GANGA10: 0.1 };

function siblingCopies(startCount, taps) {
  const picker = { count: startCount };
  const summary = { count: startCount };
  const waivers = { count: startCount };
  for (let i = 0; i < taps; i++) picker.count++;
  return { picker: picker.count, price: summary.count * TRIP.perHead, forms: waivers.count };
}

function liftedToPage(startCount, taps) {
  let rafters = startCount;
  const setRafters = (n) => (rafters = n);
  const GroupPicker = ({ value, onChange }) => ({ shown: value, plus: () => onChange(value + 1) });
  const PriceSummary = ({ count }) => count * TRIP.perHead;
  const WaiverList = ({ count }) => count;
  const render = () => ({
    picker: GroupPicker({ value: rafters, onChange: setRafters }),
    price: PriceSummary({ count: rafters }),
    forms: WaiverList({ count: rafters }),
  });
  for (let i = 0; i < taps; i++) render().picker.plus();
  const page = render();
  return { picker: page.picker.shown, price: page.price, forms: page.forms };
}

console.log("1. A group of six opens a link for four and taps plus twice");
for (const [label, run] of [["copies in each sibling", siblingCopies], ["state lifted to the page", liftedToPage]]) {
  const r = run(4, 2);
  console.log(`   ${label.padEnd(26)}picker ${r.picker}   price ${rupees(r.price).padEnd(7)} waiver forms ${r.forms}`);
}

let seen = [];
function component(name, uses, render) {
  return (props) => {
    const data = Object.keys(props).filter((k) => !["children", "side"].includes(k));
    seen.push({ name, data, uses });
    return render(props);
  };
}

const DrilledSummary = component("PriceSummary", ["rafters", "perHead", "coupon"], ({ rafters, perHead, coupon }) => Math.round(rafters * perHead * (1 - (COUPONS[coupon] ?? 0))));
const TripCard = component("TripCard", ["trip"], ({ trip, rafters, coupon }) => DrilledSummary({ rafters, perHead: trip.perHead, coupon }));
const MobileTripCard = component("MobileTripCard", ["trip"], ({ trip, rafters }) => DrilledSummary({ rafters, perHead: trip.perHead }));
const SidePanel = component("SidePanel", [], (props) => TripCard(props));
const DrilledLayout = component("BookingLayout", ["mobile"], ({ mobile, ...props }) => (mobile ? MobileTripCard(props) : SidePanel(props)));

const ORDER = ["BookingLayout", "SidePanel", "TripCard", "MobileTripCard", "PriceSummary"];
function table(rows) {
  const merged = new Map();
  for (const r of rows) {
    const m = merged.get(r.name) ?? { data: new Set(), uses: r.uses };
    r.data.forEach((k) => m.data.add(k));
    merged.set(r.name, m);
  }
  let passed = 0;
  console.log(`   ${"Component".padEnd(16)}${"Data props it receives".padEnd(28)}Reads itself`);
  for (const name of ORDER.filter((n) => merged.has(n))) {
    const { data, uses } = merged.get(name);
    passed += [...data].filter((k) => !uses.includes(k)).length;
    console.log(`   ${name.padEnd(16)}${([...data].join(" ") || "none").padEnd(28)}${uses.join(" ") || "none"}`);
  }
  console.log(`   Props carried by components that never read them: ${passed}`);
}

console.log("\n2. Coupon GANGA10 drilled down through the tree for 6 rafters");
seen = [];
for (const mobile of [false, true]) {
  const total = DrilledLayout({ mobile, trip: TRIP, rafters: 6, coupon: "GANGA10" });
  console.log(`   ${mobile ? "phone  " : "desktop"}  summary shows ${rupees(total)}`);
}
console.log("");
table(seen);

const Summary = component("PriceSummary", ["rafters", "perHead", "coupon"], ({ rafters, perHead, coupon }) => Math.round(rafters * perHead * (1 - (COUPONS[coupon] ?? 0))));
const Card = component("TripCard", ["trip"], ({ trip, children }) => children);
const MobileCard = component("MobileTripCard", ["trip"], ({ trip, children }) => children);
const Layout = component("BookingLayout", [], ({ side }) => side);

function BookingPage({ mobile, rafters, coupon }) {
  const summary = Summary({ rafters, perHead: TRIP.perHead, coupon });
  const card = mobile ? MobileCard({ trip: TRIP, children: summary }) : Card({ trip: TRIP, children: summary });
  return Layout({ side: card });
}

console.log("\n3. Same page with the summary built by the page and passed as an element");
seen = [];
for (const mobile of [false, true]) {
  const total = BookingPage({ mobile, rafters: 6, coupon: "GANGA10" });
  console.log(`   ${mobile ? "phone  " : "desktop"}  summary shows ${rupees(total)}`);
}
console.log("");
table(seen);
```

Save the file as lift_and_drill.mjs and run `node lift_and_drill.mjs` in a terminal.

```plaintext
1. A group of six opens a link for four and taps plus twice
   copies in each sibling    picker 6   price ₹3,000  waiver forms 4
   state lifted to the page  picker 6   price ₹4,500  waiver forms 6

2. Coupon GANGA10 drilled down through the tree for 6 rafters
   desktop  summary shows ₹4,050
   phone    summary shows ₹4,500

   Component       Data props it receives      Reads itself
   BookingLayout   mobile trip rafters coupon  mobile
   SidePanel       trip rafters coupon         none
   TripCard        trip rafters coupon         trip
   MobileTripCard  trip rafters coupon         trip
   PriceSummary    rafters perHead coupon      rafters perHead coupon
   Props carried by components that never read them: 10

3. Same page with the summary built by the page and passed as an element
   desktop  summary shows ₹4,050
   phone    summary shows ₹4,050

   Component       Data props it receives      Reads itself
   BookingLayout   none                        none
   TripCard        trip                        trip
   MobileTripCard  trip                        trip
   PriceSummary    rafters perHead coupon      rafters perHead coupon
   Props carried by components that never read them: 0
```

Here is what each part of the code does.

1. **siblingCopies.** Gives each sibling its own count. The plus taps change only the picker.
2. **liftedToPage.** Keeps one count in the page. GroupPicker calls onChange and every child renders from the same value.
3. **component.** Records which data props each component receives and which it reads itself.
4. **DrilledLayout and its children.** The drilled tree from the story where MobileTripCard forgets the coupon.
5. **BookingPage.** Builds the summary once and passes it down as children and a slot.
6. **table.** Prints each component with its props and counts the ones carried without being read.

The copies leave the price at ₹3,000 for six rafters while the lifted version shows ₹4,500. The drilled tree shows ₹4,050 on desktop and the full ₹4,500 on a phone. Ten props are carried by components that ignore them. The composed page shows the discount on both and carries nothing it does not use.

Try these changes yourself.

1. Add a pickup point that changes the price and count how many components each design must edit.
2. Pass the coupon in MobileTripCard and see the phone line match the desktop line.
3. Add a second reader of the coupon such as a banner and decide whether context is now worth it.

---

## 8. Common Mistakes

These mistakes show up whenever a screen grows past a few components.

- Keeping a copy of shared data in each sibling and syncing them with effects.
- Lifting every piece of state to the top of the app before anything needs it.
- Passing a value through five components that never read it.
- Reaching for context to skip only one or two levels.
- Splitting a drilled path for phone and desktop and updating only one branch.
- Copying a lifted prop back into the child's state so the two drift apart again.

---

## 9. Interview Questions

These questions check whether you can place shared state with good reasons.

| Question | Short Answer |
|---|---|
| What does lifting state up mean? | Moving shared state up to the lowest parent above every component that needs it. That parent passes it down with a callback to change it. |
| Why not keep a copy in each component? | Copies drift apart. One owner keeps every part of the screen in agreement. |
| How high should you lift? | Only to the closest common parent. Higher means more redraws and code far from its users. |
| What is prop drilling? | Passing props through components that do not use them just to reach a deeper child. |
| Is prop drilling always bad? | No. Two or three explicit levels are fine and easy to trace. |
| How do you fix drilling without context? | Build the element in the owner and pass it down as children or a slot. |
| When is context the right fix? | When many distant components read a value that changes rarely. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Copies of shared state in siblings drift apart.
- Lift it to the lowest parent above every reader and pass it down.
- The child that changes it becomes a controlled component.
- Long chains of components that only carry props are prop drilling.
- Pass elements as children or slots before you reach for context.
- Use context for rare changes with many readers and a store for app wide state.

The next lesson **Container, Presentational and Hooks Patterns** looks at separating the code that fetches and manages data from the code that draws it.
