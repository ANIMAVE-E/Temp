# Composition over Inheritance in UI

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/composition-over-inheritance-in-ui

Many developers come to frontend work from Java or C# where class inheritance is the first tool for reuse. A UI built that way grows towers of components. A BaseCard becomes a ProductCard and then a DiscountedProductCard and then a FeaturedDiscountedProductCard. Every new mix of features asks for another subclass. **Composition** takes the opposite road. You build small pieces and put them together like parts laid out on a table. Modern UI frameworks are designed around this idea.

![On the inheritance side BaseCard sits at the top and LotCard extends it. AuctionLotCard extends that and FeaturedAuctionLotCard adds one more level. On the composition side a Card takes children with LotSummary inside and AuctionTimer in the bottom slot and FeaturedRibbon in the top slot](../images/composition-over-inheritance-in-ui/overview.png)

*A tower of classes on one side and a set of parts on the other.*

This lesson explains why inheritance hurts in UI code and the three main ways to compose instead. It shows how to share behaviour through hooks and the few places where inheritance is still fine. You will read how a tea marketplace in Siliguri lost the price on its featured cards. A demo then builds the same cards both ways and counts what each approach needs.

---

## 1. Understanding Composition and Inheritance

These words come up whenever a team argues about how to reuse UI code.

- **Inheritance:** A class extends a parent class and gets its behaviour. It can then override parts of it.
- **Composition:** A component is built by placing other components inside it or around it.
- **Containment:** A component that does not know its content ahead of time and simply renders whatever children it receives.
- **Specialization:** A specific component that renders a general one with some props already filled in.
- **Slot:** A named place inside a component where the caller can put content such as a header or a footer.
- **Fragile base class:** A parent class that cannot be changed safely because many child classes depend on how it works inside.

> 💡 **Think of It Like This**
> 
> Walk into a photo framing shop near the market. The owner does not design a new frame for every photo that comes in. He keeps a wall of frames and a stack of mounts and sheets of glass. A wedding photo goes into a gold frame with a cream mount. A school certificate goes into a plain black frame. The frame does not care what sits inside it. It only knows how to hold something.
> 
> Now picture a shop that made a WeddingPhotoFrame first. Then a GoldWeddingPhotoFrame built on top of it. Then a GoldWeddingPhotoFrameWithMount on top of that. A customer walks in with a certificate and wants a gold frame. The shop has nothing that fits.
> 
> **The frame is a container component that takes children. The mount and the glass are small pieces you add around the content. A gold frame for a wedding photo is just a frame with that photo placed inside. That is composition. A tower of special frames is inheritance.**

---

## 2. Why Inheritance Hurts in UI

Inheritance looks tidy on day one. The problems arrive as the product adds features.

- **Mixes explode.** Each optional feature doubles the number of possible cards. A class tree needs a class for every mix someone wants to show.
- **Only one parent.** A JavaScript class can extend at most one other class at a time. A card that needs features from two branches has nowhere to go.
- **The fragile base class problem.** A change in BaseCard ripples into every subclass. Nobody can say which screens it breaks without testing all of them.
- **Behaviour hides across levels.** To understand the bottom class you read four files and track which method overrides which.
- **Overrides forget the parent.** A subclass replaces a method and skips the parent's version. Whatever the parent drew there silently disappears.

![With 3 optional features inheritance needs 8 classes while composition needs 5 pieces. With 4 features it is 16 classes against 6 pieces. With 5 features it is 32 classes against 7 pieces](../images/composition-over-inheritance-in-ui/explosion.png)

*Classes double with each feature. Pieces grow by one.*

This advice is old. The 1994 book Design Patterns already told programmers to favour object composition over class inheritance. The older React documentation went further for UI. It said Facebook used React in thousands of components and had not found a case where it would recommend component inheritance hierarchies.

---

## 3. Three Ways to Compose

Almost every composition you write is one of three moves or a mix of them.

| Technique | What It Means | Example |
|---|---|---|
| Containment | A general box renders whatever it is given as children or in slots | Card and Dialog and Panel |
| Specialization | A specific component renders a general one with some parts fixed | AuctionCard renders Card with a timer in the bottom slot |
| Combining pieces | Small single job parts are placed into slots as needed | A ribbon and a badge in the top slot of one Card |

Here are all three in React. The Card knows nothing about tea or auctions.

```js
function Card({ top, bottom, children }) {
  return (
    <article className="card">
      {top && <header>{top}</header>}
      {children}
      {bottom && <footer>{bottom}</footer>}
    </article>
  );
}

function AuctionCard({ lot, children }) {
  return <Card bottom={<AuctionTimer lot={lot} />}>{children}</Card>;
}

<Card
  top={<><FeaturedRibbon /><OrganicBadge /></>}
  bottom={<AuctionTimer lot={lot} />}
>
  <LotSummary lot={lot} />
</Card>
```

The last call builds a featured organic lot on auction with no new component at all. Each piece goes to its place.

![FeaturedRibbon and OrganicBadge go into the top slot. LotSummary goes into the body as children. AuctionTimer goes into the bottom slot. Together they make one Card on the screen](../images/composition-over-inheritance-in-ui/slots.png)

*Each piece goes into a slot and the Card holds them together.*

Vue and web components use slots for the same idea. Angular calls it content projection. Later lessons in this module cover slots and compound components and render props in more depth.

---

## 4. Sharing Logic Without a Base Class

Teams often reach for a base class to share behaviour and not looks. A countdown or click tracking or a data fetch ends up in BaseCard so every subclass gets it. Composition handles that too.

- **Logic in a Base Class**: Every card extends BaseCard to get the countdown. A card that needs a countdown but a different layout must still join the family tree. Changing the countdown risks every subclass.
- **Logic in a Function or Hook**: The countdown lives in a useCountdown hook or a plain function. Any component calls it when it needs it. Nothing else changes and no family tree is required.

> **Golden Rule**
> 
> Reuse UI by placing components inside other components. Reuse logic by calling functions and hooks. Neither needs a class tree.

---

## 5. When Inheritance Is Still Fine

Composition first does not mean inheritance never. The platform itself asks for it in a few places.

- Custom elements must extend HTMLElement or one of its subclasses.
- React error boundaries are still written as class components that extend Component.
- A thin shared base in a non UI layer such as an API error type can be reasonable.

Each of these is one shallow level that a platform or library expects. Trouble starts when your own visual components form chains three or four levels deep.

---

## 6. A Real Story: The Featured Card With No Price

Siliguri in north Bengal is the trading gateway for tea from Darjeeling and the Dooars. A startup there runs a marketplace where tea gardens list lots and wholesale buyers across India buy them or bid on them.

The buyer web app was first built years ago with React class components by a team that came from Java. Every lot card extended a BaseCard. LotCard added the grade. AuctionLotCard added a countdown. OrganicLotCard added a badge. FeaturedAuctionLotCard sat at the bottom of a four level chain.

![BaseCard is extended by LotCard. LotCard is extended by AuctionLotCard and by OrganicLotCard. FeaturedAuctionLotCard extends AuctionLotCard and drops the price by overriding the footer. A lot that is organic and featured and on auction has no single parent that fits](../images/composition-over-inheritance-in-ui/story-bug.png)

*Two problems from one class tree.*

Before the second flush season tech lead Pema Lepcha's team was asked to feature organic lots that were also on auction. No class had all three features and a class can extend only one parent. Developer Rinku Sarkar copied OrganicLotCard into a new class and pasted the countdown code into it. In the same week buyers reported that featured auction cards showed no price. FeaturedAuctionLotCard had overridden the footer to add a Bid now button and never called the parent's footer. The price lived in that footer.

Pema stopped all new card classes and asked Rinku to rebuild the cards by composition.

> 💡 **Step by Step**
> 
> - They wrote one Card that takes children plus a top slot and a bottom slot.
> - The name and weight and grade and price moved into LotSummary which every card renders as its children.
> - The countdown became AuctionTimer and the badge became OrganicBadge and the ribbon became FeaturedRibbon.
> - Each screen chose which pieces to place in which slot.
> - The countdown logic moved into a useCountdown hook so the timer and the checkout page shared it.
> - The five card classes were deleted one by one as screens moved to the new Card.

The organic featured auction card became one short block of JSX. The price could not disappear again because no card replaced the summary. Later the team added a sold out state. It was one new piece and not four new classes.

---

## 7. Both Approaches in JavaScript

This demo builds the tea cards twice. First it uses the class tree from the story. Then it uses a Card with slots and small pieces. Each card is printed as lines of text so you can see exactly what a buyer would see.

The code needs Node.js 18 or newer and uses no packages.

```js
const lot = { name: "Lot 214 Darjeeling second flush", kg: 40, garden: "a Kurseong garden", grade: "FTGFOP1", perKg: 1850, closesIn: "2 h 10 m" };
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

class BaseCard {
  constructor(lot) {
    this.lot = lot;
  }
  header() {
    return [this.lot.name];
  }
  body() {
    return [`${this.lot.kg} kg from ${this.lot.garden}`];
  }
  footer() {
    return [`${rupees(this.lot.perKg)} per kg`];
  }
  render() {
    return [...this.header(), ...this.body(), ...this.footer()];
  }
}

class LotCard extends BaseCard {
  body() {
    return [...super.body(), `Grade ${this.lot.grade}`];
  }
}

class AuctionLotCard extends LotCard {
  footer() {
    return [...super.footer(), `Bidding closes in ${this.lot.closesIn}`];
  }
}

class OrganicLotCard extends LotCard {
  header() {
    return ["[Organic]", ...super.header()];
  }
}

class FeaturedAuctionLotCard extends AuctionLotCard {
  header() {
    return ["* Featured", ...super.header()];
  }
  footer() {
    return [`Bidding closes in ${this.lot.closesIn}`, "( Bid now )"];
  }
}

const CLASSES = [
  [LotCard, []],
  [AuctionLotCard, ["auction"]],
  [OrganicLotCard, ["organic"]],
  [FeaturedAuctionLotCard, ["auction", "featured"]],
];

const Card = ({ top = [], children, bottom = [] }) => [...top, ...children, ...bottom];
const LotSummary = ({ lot }) => [lot.name, `${lot.kg} kg from ${lot.garden}`, `Grade ${lot.grade}`, `${rupees(lot.perKg)} per kg`];
const FeaturedRibbon = () => ["* Featured"];
const OrganicBadge = () => ["[Organic]"];
const AuctionTimer = ({ lot }) => [`Bidding closes in ${lot.closesIn}`, "( Bid now )"];
const PIECES = ["Card", "LotSummary", "FeaturedRibbon", "OrganicBadge", "AuctionTimer"];

function composedCard(features) {
  return Card({
    top: [...(features.includes("featured") ? FeaturedRibbon() : []), ...(features.includes("organic") ? OrganicBadge() : [])],
    children: LotSummary({ lot }),
    bottom: features.includes("auction") ? AuctionTimer({ lot }) : [],
  });
}

function inheritedCard(features) {
  const match = CLASSES.find(([, has]) => has.length === features.length && features.every((f) => has.includes(f)));
  return match ? { name: match[0].name, lines: new match[0](lot).render() } : null;
}

const hasPrice = (lines) => (lines.some((l) => l.includes("per kg")) ? "price shown" : "PRICE MISSING");
const print = (lines) => lines.forEach((l) => console.log(`      ${l}`));

const WANTED = [
  ["Featured lot on auction", ["auction", "featured"]],
  ["Organic featured lot on auction", ["organic", "auction", "featured"]],
];

console.log("Inheritance");
for (const [label, features] of WANTED) {
  const card = inheritedCard(features);
  if (!card) {
    console.log(`  ${label}: no class has exactly these features`);
    continue;
  }
  console.log(`  ${label} with ${card.name}: ${hasPrice(card.lines)}`);
  print(card.lines);
}

console.log("\nComposition");
for (const [label, features] of WANTED) {
  const lines = composedCard(features);
  console.log(`  ${label}: ${hasPrice(lines)}`);
  print(lines);
}

console.log("\nCards needed so every mix of features can be shown");
console.log("  features   classes with inheritance   pieces with composition");
for (const n of [3, 4, 5]) {
  console.log(`  ${String(n).padStart(8)}   ${String(2 ** n).padStart(24)}   ${String(n + 2).padStart(23)}`);
}
console.log(`  Pieces used above: ${PIECES.join(", ")}`);
```

Save the file as compose_cards.mjs and run `node compose_cards.mjs` in a terminal.

```plaintext
Inheritance
  Featured lot on auction with FeaturedAuctionLotCard: PRICE MISSING
      * Featured
      Lot 214 Darjeeling second flush
      40 kg from a Kurseong garden
      Grade FTGFOP1
      Bidding closes in 2 h 10 m
      ( Bid now )
  Organic featured lot on auction: no class has exactly these features

Composition
  Featured lot on auction: price shown
      * Featured
      Lot 214 Darjeeling second flush
      40 kg from a Kurseong garden
      Grade FTGFOP1
      ₹1,850 per kg
      Bidding closes in 2 h 10 m
      ( Bid now )
  Organic featured lot on auction: price shown
      * Featured
      [Organic]
      Lot 214 Darjeeling second flush
      40 kg from a Kurseong garden
      Grade FTGFOP1
      ₹1,850 per kg
      Bidding closes in 2 h 10 m
      ( Bid now )

Cards needed so every mix of features can be shown
  features   classes with inheritance   pieces with composition
         3                          8                         5
         4                         16                         6
         5                         32                         7
  Pieces used above: Card, LotSummary, FeaturedRibbon, OrganicBadge, AuctionTimer
```

Here is what each part of the code does.

1. **BaseCard and its subclasses.** The class tree from the story. Each level overrides header or body or footer.
2. **CLASSES.** Which features each card class covers.
3. **Card and the pieces.** A container with top and bottom slots plus four small pieces with one job each.
4. **composedCard.** Places pieces into slots for any mix of features.
5. **inheritedCard.** Looks for a class with exactly the wanted features and renders it if one exists.

The inherited featured auction card shows no price because its footer override skipped the parent. The organic lot that is featured and on auction has no class at all. The composed version renders both mixes with the price in place. The last table shows the growth. Each extra feature doubles the classes but adds just one piece.

Try these changes yourself.

1. Add a SoldOutStamp piece and show a sold out organic lot without a single new class component.
2. Fix FeaturedAuctionLotCard by calling the parent footer and watch the price come back.
3. Add a fourth feature to WANTED and count how many classes the tree would need now.

---

## 8. Common Mistakes

These mistakes usually come from habits formed in class based languages.

- Building a BaseCard and extending it for every new look.
- Copying a subclass to get a new mix of features.
- Overriding a render method and forgetting what the parent drew.
- Sharing logic through a base class instead of a function or hook.
- Making a container that inspects its children instead of just placing them.
- Adding a boolean prop for each piece when a slot would work just as well.

---

## 9. Interview Questions

These questions check whether you can explain the choice and not just repeat the rule.

| Question | Short Answer |
|---|---|
| What does composition over inheritance mean in UI? | Build components by placing smaller components inside them instead of extending a base component. |
| Why do inheritance trees grow so fast? | Every new feature doubles the mixes and each mix needs its own class. |
| What is the fragile base class problem? | A change in the parent breaks child classes that depend on how it works inside. |
| What are containment and specialization? | Containment renders whatever children it gets. Specialization renders a general component with some parts fixed. |
| How do you reuse logic if there is no base class? | Put it in a plain function or a custom hook that any component can call. |
| Where is inheritance still normal on the frontend? | Custom elements that extend HTMLElement and React error boundaries written as classes. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Inheritance trees need a class for every mix of features.
- Composition builds any mix from a small set of pieces.
- Containment and specialization and slots are the main tools.
- Share logic through functions and hooks and not base classes.
- Keep inheritance to the shallow places the platform requires.

The next lesson **Controlled vs Uncontrolled Components** looks at who owns the value inside an input and how that choice shapes a component.
