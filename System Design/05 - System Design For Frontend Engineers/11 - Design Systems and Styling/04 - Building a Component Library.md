# Building a Component Library

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/building-a-component-library

A design system on paper does nothing until developers can import it. The component library is the part they actually touch. It turns tokens and rules into a Button that already knows its colours and its focus ring and its keyboard behaviour.

![An audit of existing screens leads to a token layer then primitives and core components then a typed tested package that product teams use](../images/building-a-component-library/overview.png)

*A library grows from real screens into a shared package.*

This lesson covers where to start and how to layer components. Then API rules and built in accessibility and styling from tokens. Then packaging and repo layout and testing and contribution rules.

---

## 1. Understanding the Terms

These words come up in every library planning meeting.

- **Primitive:** A tiny building block such as Box or Text or Stack with no product meaning.
- **Core component:** A reusable control such as Button or Modal with behaviour and states.
- **Pattern:** A larger piece built from core components such as a search bar.
- **Variant:** A named visual style of one component such as primary or ghost.
- **Tree shaking:** A bundler step that drops code an app never imports.

> 💡 **Think of It Like This**
> 
> Think about a sweet shop that makes everything from a few base mixes.
> 
> The khoya and the sugar syrup and the besan are prepared once each morning. Every barfi and laddoo on the counter starts from those same mixes. A new sweet is quick because the base is ready.
> 
> **The base mixes are your primitives. The sweets are your components. The counter is every product screen.**

---

## 2. Start From an Audit

Build what the product already needs and nothing more.

Take screenshots of every screen and group the controls you find. You may find eleven buttons and six date inputs. That count is your backlog. Ship the most repeated pieces first and skip the clever ones that appear on a single page.

> **Golden Rule**
> 
> Golden Rule: A component joins the library only after three real screens need it.

---

## 3. Layer the Library

Each layer uses only the layers below it.

![Four layers from design tokens at the bottom to primitives then core components then patterns with examples of each](../images/building-a-component-library/layers.png)

*Patterns sit on components which sit on primitives and tokens.*

Primitives keep spacing and type on the scale. Core components add states like hover and disabled. Patterns stay few because product teams often build those themselves.

---

## 4. API Design Rules

Consistency across components matters more than cleverness inside one.

**Component API Design** and **Polymorphic Components** covered the basics. At library scale these rules apply everywhere.

| Rule | Good | Avoid |
|---|---|---|
| Enums for styles | `variant="ghost"` | `isGhost` and `isPrimary` together |
| Same names everywhere | `size` on Button and Input | `size` here and `isLarge` there |
| Forward refs and rest props | Focus and test ids just work | A wrapper that swallows `aria` props |
| Polymorphism | `as` or `asChild` | A separate LinkButton copy |
| Both state modes | `value` or `defaultValue` | Controlled only |

Booleans clash because two can be true at once. An enum allows exactly one value. The controlled and uncontrolled idea comes from **Controlled vs Uncontrolled Components**.

---

## 5. Accessibility Built In

Every app inherits whatever the library gets wrong.

A Modal must trap focus and return it on close. A Select must work with arrow keys and announce the chosen option. Writing that yourself takes months. Tested headless libraries such as Radix or React Aria already handle keyboard and focus and ARIA. Wrap them with your tokens as shown in **Compound and Headless Components**.

---

## 6. Styling Reads Tokens Only

No raw hex codes or pixel values live inside components.

Each variant maps to token names such as `--color-action` and `--space-3`. Themes and dark mode then work without touching component code. The CSS approach you pick comes later in this module.

---

## 7. Packaging the Library

How you publish decides how small app bundles stay.

![Four package settings which are ESM with types and per component entry points and sideEffects for CSS and React as a peer dependency with the reason for each](../images/building-a-component-library/packaging.png)

*Small package choices protect every app bundle.*

If React is a normal dependency an app can end up with two copies and hooks stop working. Keep the library and a playground app in one monorepo as described in **Frontend Monorepos**. The playground imports the library exactly like a real app would.

---

## 8. Testing at Three Levels

A shared component needs stronger tests than app code.

![A pull request runs unit tests with Testing Library and axe accessibility checks and then visual regression before merge](../images/building-a-component-library/testing.png)

*Behaviour and accessibility and pixels are all checked.*

Testing Library checks behaviour the way a user sees it. axe catches missing labels and bad roles. Screenshot diffs catch a padding change that breaks forty screens.

---

## 9. Contribution and Deprecation

A library needs rules for growth and for removal.

- Open a proposal with the screens that need the component.
- A library owner reviews the API before code starts.
- Every new prop needs tests and a usage example.
- Deprecated props log a console warning and name the replacement.
- Removal waits one release so teams have time to move.

---

## 10. A Real Story: The Pichwai Studio

Nathdwara in Rajasthan is famous for pichwai paintings. A studio there sells prints online and runs a booking app for custom commissions.

Founder Ruchika Sanadhya noticed that the shop and the booking app looked like two brands. Developer Hitesh Dadhich counted fourteen button styles across three repos.

> 💡 **Step by Step**
> 
> - Lead Yashika Sukhwal audited both apps and listed the twelve most repeated controls.
> - Hitesh built Box and Text and Stack on the existing tokens.
> - Yashika wrapped Radix for Modal and Select so focus behaved correctly.
> - Hitesh replaced boolean props with `variant` and `size` enums.
> - The team shipped one ESM package with a separate entry for each component.

![The Nathdwara studio went from fourteen button copies and a leaky modal and four day pages to one Button and a correct modal and pages in under two days](../images/building-a-component-library/story.png)

*One library made both apps look and behave alike.*

Customers now see one brand from browsing to booking.

---

## 11. Resolving Variants and Checking APIs

This Node.js 18 script builds a tiny variant resolver for a Button with defaults and compound variants. It rejects a bad variant and then checks three component APIs for inconsistent prop names.

```js
const variants = (config) => (props = {}) => {
  const chosen = { ...config.defaults, ...props };
  const classes = [config.base];
  for (const [key, options] of Object.entries(config.variants)) {
    const value = chosen[key];
    if (!(value in options)) {
      const allowed = Object.keys(options).join(", ");
      throw new Error(`Button: invalid ${key} "${value}". Use one of: ${allowed}`);
    }
    classes.push(options[value]);
  }
  for (const rule of config.compound) {
    const { className, ...when } = rule;
    if (Object.entries(when).every(([k, v]) => chosen[k] === v)) classes.push(className);
  }
  return classes.join(" ");
};

const button = variants({
  base: "btn",
  variants: {
    variant: { primary: "btn-primary", secondary: "btn-secondary", ghost: "btn-ghost", danger: "btn-danger" },
    size: { sm: "btn-sm", md: "btn-md", lg: "btn-lg" },
  },
  defaults: { variant: "primary", size: "md" },
  compound: [
    { variant: "ghost", size: "sm", className: "btn-ghost-tight" },
    { variant: "danger", size: "lg", className: "btn-danger-bold" },
  ],
});

console.log("Resolved Button classes");
const cases = [{}, { size: "sm" }, { variant: "ghost", size: "sm" }, { variant: "danger", size: "lg" }, { variant: "secondary", size: "lg" }];
for (const props of cases) {
  console.log(`  ${JSON.stringify(props).padEnd(36)} ${button(props)}`);
}

console.log("");
console.log("Invalid prop check");
try {
  button({ variant: "pink" });
} catch (err) {
  console.log(`  ${err.message}`);
}

const components = [
  { name: "Button", props: ["variant", "size", "disabled", "asChild"] },
  { name: "Input", props: ["size", "disabled", "invalid"] },
  { name: "Badge", props: ["variant", "isLarge", "isDisabled"] },
];

const rules = [
  { bad: "isLarge", good: "size" },
  { bad: "isDisabled", good: "disabled" },
  { bad: "isPrimary", good: "variant" },
];

console.log("");
console.log("API consistency check");
let issues = 0;
for (const c of components) {
  const found = rules.filter((r) => c.props.includes(r.bad));
  if (found.length === 0) {
    console.log(`  ${c.name.padEnd(7)} ok`);
    continue;
  }
  for (const r of found) {
    issues++;
    console.log(`  ${c.name.padEnd(7)} uses ${r.bad} so rename it to ${r.good}`);
  }
}
console.log(`  ${issues} issues in ${components.length} components`);
```

Save it as library.mjs and run `node library.mjs` to see this output.

```plaintext
Resolved Button classes
  {}                                   btn btn-primary btn-md
  {"size":"sm"}                        btn btn-primary btn-sm
  {"variant":"ghost","size":"sm"}      btn btn-ghost btn-sm btn-ghost-tight
  {"variant":"danger","size":"lg"}     btn btn-danger btn-lg btn-danger-bold
  {"variant":"secondary","size":"lg"}  btn btn-secondary btn-lg

Invalid prop check
  Button: invalid variant "pink". Use one of: primary, secondary, ghost, danger

API consistency check
  Button  ok
  Input   ok
  Badge   uses isLarge so rename it to size
  Badge   uses isDisabled so rename it to disabled
  2 issues in 3 components
```

Compound classes appear only for the exact pairs listed. The check flags Badge for `isLarge` and `isDisabled`.

---

## 12. Common Mistakes

These show up in most first libraries.

- **Building from a wish list.** Half the components never get used.
- **Boolean style props.** Two flags can be true together.
- **Hand rolled focus logic.** Keyboard users get stuck in modals.
- **One giant entry file.** Apps ship the whole library.
- **React as a dependency.** Duplicate copies break hooks.
- **Silent removals.** Teams wake up to broken builds.

---

## 13. Interview Questions

These come up when a design round touches shared UI.

| Question | Short Answer |
|---|---|
| Where do you start a component library? | Audit real screens and build the most repeated controls first. |
| Why enums over booleans for variants? | An enum allows one value while booleans can conflict. |
| How do you keep a library accessible? | Wrap tested headless libraries and run axe in CI. |
| How do you keep app bundles small? | ESM with one entry file per component and correct sideEffects. |
| Why is React a peer dependency? | So every app has one React copy and hooks keep working. |

---

## 14. Quick Revision

Here is the lesson in a few lines.

- Start from an audit of real screens.
- Layer tokens then primitives then components then patterns.
- Use enums and the same prop names everywhere.
- Forward refs and pass rest props.
- Get accessibility from tested headless libraries.
- Ship typed ESM with one entry per component.
- Test behaviour and accessibility and pixels.
- Deprecate with warnings before removal.

The next lesson is **Documenting Components with Storybook**.
