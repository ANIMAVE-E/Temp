# What Is a Design System

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/what-is-a-design-system

Open any growing product and count its buttons. You will often find six blues and four corner styles and three spinners. Nobody planned that mess. It grew one screen at a time. A design system is how teams stop it. This lesson opens the Design Systems and Styling module.

![Principles lead to design tokens then components then patterns and finally docs and governance keep the system alive](../images/what-is-a-design-system/overview.png)

*A design system stacks rules and parts from values down to daily upkeep.*

This lesson is the big picture. It covers what a design system is and its layers. Then the shared source of truth and costs and benefits and famous examples. Then build or adopt and ownership and how to measure success.

---

## 1. Understanding the Terms

These four words get mixed up all the time.

- **Style guide:** A document of brand rules like logo use and colours and tone of voice.
- **UI kit:** A set of ready drawings in a design tool such as Figma.
- **Component library:** Reusable coded parts like Button and Modal that developers import.
- **Design system:** All of the above plus the rules for using them and the people who own them.

A component library is a product. A design system is a product plus a process and a team.

> 💡 **Think of It Like This**
> 
> Think of the Kendriya Vidyalaya schools across India.
> 
> Every school follows one syllabus and one uniform and the same textbooks. A student who moves from Jammu to Kochi sits in a class that feels familiar. A central office decides when the syllabus changes and every school follows the change.
> 
> **The uniform and textbooks are the components. The syllabus is the rules and the central office is governance.**

---

## 2. The Layers of a Design System

Each layer builds on the one below it.

![Principles and tokens and components and patterns and documentation each shown with a small example](../images/what-is-a-design-system/layers.png)

*Every layer has a concrete example that teams can point to.*

Foundations are colour and type and spacing and elevation. Tokens give each of them a name like color primary. The next lesson goes deep on tokens. Later lessons cover scales and the component library and docs.

---

## 3. One Source of Truth for Design and Code

The system fails when Figma says one thing and the code says another.

![One token file feeds both the Figma library and the code library and both produce screens that look the same](../images/what-is-a-design-system/truth.png)

*Designers and developers read the same values from one place.*

Teams keep tokens in one file and sync them to both sides. A Figma Button maps to one coded Button with the same name and variants. A designer handoff then says Button primary large and not a hex code.

> **Golden Rule**
> 
> Golden Rule: If a value lives in two places it will drift. Keep one source and generate the rest.

---

## 4. Benefits and Costs

A design system is an investment with real upfront cost.

| Benefits | Costs |
|---|---|
| Consistent screens across teams and apps | A team must own it and fund it every quarter |
| Faster feature work since parts already exist | The first release is slower while parts are built |
| Accessibility built once into each part | Every change now needs review and versioning |
| A redesign becomes a token change | A rigid system that blocks teams gets ignored |

Small teams with one app may only need a shared folder of components. The full system pays off once many teams build screens.

---

## 5. Famous Public Examples

You can study these for free and interviewers often name them.

- **Material Design by Google:** Deep guidance on motion and elevation and layout.
- **Apple Human Interface Guidelines:** Platform rules for iOS and macOS more than a code library.
- **Atlassian Design System:** Tokens and components shared by Jira and Confluence.
- **Shopify Polaris:** Strong content and voice rules for the merchant admin.
- **GitHub Primer:** Open source tokens and React parts behind github.com.

---

## 6. Build Your Own or Adopt One

Most teams today do neither fully. They mix.

| Choice | When it fits |
|---|---|
| Adopt a styled library like MUI | Internal tools where a stock look is fine |
| Headless library plus your styling | Radix or React Aria handle focus and keyboard while you own the look |
| Build everything yourself | Large companies with a strong brand and a funded team |

Headless parts save months of accessibility work. **Compound and Headless Components** showed how that split works.

---

## 7. Who Owns the System

Ownership decides whether the system grows or rots.

![Central and federated and hybrid ownership models with who builds parts and the main risk of each](../images/what-is-a-design-system/ownership.png)

*Most mature companies settle on the hybrid model.*

**Shared Design System Across Teams** showed one system spread across micro frontends. The same ownership choices apply here.

---

## 8. Measuring Success

If you cannot show numbers the budget will vanish.

- **Adoption:** The share of screens or imports that use system components.
- **One off components:** The count of custom buttons and cards should fall each quarter.
- **Time saved:** Design and build time for a standard screen before and after.
- **Quality:** Fewer accessibility bugs and fewer visual bug reports.

---

## 9. A Real Story: The Toy Store With Fourteen Buttons

Kinnal in Karnataka is known for painted wooden toys. A small store there sells them online across India.

Founder Pavitra Hadimani wanted a festival redesign in one week. Developer Shivaraj Chitragar found fourteen button styles across nine screens.

> 💡 **Step by Step**
> 
> - Lead Shashikala Kammar listed every button and card and input in the app.
> - Shivaraj grouped look alikes by role and found seven real components.
> - Shashikala put colours and spacing into one token file shared with Figma.
> - Shivaraj built the seven parts on a headless library with focus rings built in.
> - Screens moved over one at a time and adoption was tracked each week.
> - The festival theme shipped as one token change in a single day.

![The Kinnal store went from fourteen buttons to one Button and from a two week redesign to one day](../images/what-is-a-design-system/story.png)

*Grouping duplicates and sharing tokens made the redesign quick.*

Two sprints later most screens used system parts and keyboard users could finally reach every button.

---

## 10. An Audit That Finds Duplicates

This Node.js 18 script scans components found across screens. It groups look alikes by role and look. Then it prints how many one offs collapse and the adoption per screen.

```js
const found = [
  { screen: "Home", name: "PrimaryButton", role: "action", look: "filled" },
  { screen: "Cart", name: "BlueButton", role: "action", look: "filled" },
  { screen: "Checkout", name: "BtnMain", role: "action", look: "filled" },
  { screen: "Profile", name: "SaveBtn", role: "action", look: "filled" },
  { screen: "Cart", name: "GhostLink", role: "action", look: "outline" },
  { screen: "Orders", name: "OutlineBtn", role: "action", look: "outline" },
  { screen: "Home", name: "ProductTile", role: "card", look: "media" },
  { screen: "Search", name: "ItemCard", role: "card", look: "media" },
  { screen: "Orders", name: "OrderBox", role: "card", look: "plain" },
  { screen: "Checkout", name: "TextField", role: "input", look: "text" },
  { screen: "Profile", name: "NameInput", role: "input", look: "text" },
  { screen: "Search", name: "SearchBar", role: "input", look: "search" },
  { screen: "Home", name: "PromoRibbon", role: "banner", look: "promo" },
];

const systemNames = {
  "action/filled": "Button variant primary",
  "action/outline": "Button variant secondary",
  "card/media": "Card with image",
  "card/plain": "Card plain",
  "input/text": "TextInput",
  "input/search": "TextInput type search",
  "banner/promo": "Banner",
};

const groups = new Map();
for (const c of found) {
  const key = `${c.role}/${c.look}`;
  if (!groups.has(key)) groups.set(key, []);
  groups.get(key).push(c);
}

console.log(`Scanned ${found.length} components across ${new Set(found.map((c) => c.screen)).size} screens`);
console.log("");

let collapsed = 0;
for (const [key, items] of [...groups].sort((a, b) => b[1].length - a[1].length || a[0].localeCompare(b[0]))) {
  const names = items.map((c) => c.name).join(", ");
  console.log(`${systemNames[key].padEnd(26)} <- ${items.length} found: ${names}`);
  collapsed += items.length - 1;
}

const systemCount = groups.size;
console.log("");
console.log(`One off variants before: ${found.length}`);
console.log(`System components after: ${systemCount}`);
console.log(`Duplicates removed: ${collapsed}`);

const migrated = new Set(["PrimaryButton", "BlueButton", "BtnMain", "ProductTile", "ItemCard", "TextField", "NameInput", "GhostLink"]);
const screens = [...new Set(found.map((c) => c.screen))];
console.log("");
console.log("Adoption by screen after the first sprint");
let total = 0;
let done = 0;
for (const s of screens) {
  const onScreen = found.filter((c) => c.screen === s);
  const used = onScreen.filter((c) => migrated.has(c.name)).length;
  total += onScreen.length;
  done += used;
  console.log(`${s.padEnd(9)} ${used}/${onScreen.length} use system components (${Math.round((used / onScreen.length) * 100)}%)`);
}
console.log(`Overall adoption: ${done}/${total} = ${Math.round((done / total) * 100)}%`);
```

Save it as audit.mjs and run `node audit.mjs` to see this output.

```plaintext
Scanned 13 components across 6 screens

Button variant primary     <- 4 found: PrimaryButton, BlueButton, BtnMain, SaveBtn
Button variant secondary   <- 2 found: GhostLink, OutlineBtn
Card with image            <- 2 found: ProductTile, ItemCard
TextInput                  <- 2 found: TextField, NameInput
Banner                     <- 1 found: PromoRibbon
Card plain                 <- 1 found: OrderBox
TextInput type search      <- 1 found: SearchBar

One off variants before: 13
System components after: 7
Duplicates removed: 6

Adoption by screen after the first sprint
Home      2/3 use system components (67%)
Cart      2/2 use system components (100%)
Checkout  2/2 use system components (100%)
Profile   1/2 use system components (50%)
Orders    0/2 use system components (0%)
Search    1/2 use system components (50%)
Overall adoption: 8/13 = 62%
```

Thirteen parts became seven. Orders still sits at zero so it is the next screen to move.

---

## 11. Common Mistakes

These sink many first attempts.

- **Calling a Figma kit a system.** Without code and owners it drifts within months.
- **Building in a corner.** A system made without product teams is a system nobody uses.
- **Too rigid too early.** Teams fork parts when there is no way to extend them.
- **No metrics.** Leaders cut the team because nobody showed adoption.

---

## 12. Interview Questions

These open most design system rounds.

| Question | Short Answer |
|---|---|
| How is a design system different from a component library? | The library is the code. The system adds tokens and docs and rules and owners. |
| What are the main layers? | Principles and tokens and foundations and components and patterns and docs and governance. |
| Would you build or adopt? | Usually a headless library for behaviour plus your own tokens and styling. |
| Who should own it? | A hybrid model with a core team and reviewed contributions from product teams. |
| How do you measure success? | Adoption share and fewer one off parts and time saved per screen. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- A design system is parts plus rules plus people.
- Layers run from principles to tokens to components to patterns to governance.
- Keep one source of truth for Figma and code.
- It costs a team and a slow start but pays off across many teams.
- Mix a headless library with your own styling.
- Prefer hybrid ownership and track adoption.

The next lesson is **Design Tokens, Theming and Dark Mode**.
