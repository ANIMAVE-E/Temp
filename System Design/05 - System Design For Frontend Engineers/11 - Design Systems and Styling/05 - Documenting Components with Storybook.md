# Documenting Components with Storybook

*System Design For Frontend Engineers › Design Systems and Styling*

Source: https://algorithmxlr8.io/frontend-system-design/documenting-components-with-storybook

A component nobody can find does not get used. A component nobody understands gets copied and changed. Your library from **Building a Component Library** only pays off when developers can see every state of every component and learn how to use it in a minute.

![Stories written next to components feed controls and autodocs then addons and tests then a static Storybook for every pull request so teams trust the right component](../images/documenting-components-with-storybook/overview.png)

*Stories turn into docs and tests and a shared site.*

This lesson covers stories and the Component Story Format. Then args and controls and autodocs and MDX pages. Then decorators and addons and stories as tests. Last comes publishing and writing docs people actually read.

---

## 1. Understanding the Terms

Storybook has a small vocabulary worth learning first.

- **Story:** One rendered state of a component such as a disabled Button.
- **CSF:** Component Story Format. A plain ES module that describes stories.
- **Args:** The props a story passes to the component.
- **Controls:** A panel that edits args live in the browser.
- **Decorator:** A wrapper that renders around every story.
- **Play function:** Code that clicks and types inside a story after it renders.

> 💡 **Think of It Like This**
> 
> Think about a saree showroom in your town.
> 
> The shopkeeper does not describe a saree in words. He unfolds it and drapes it and shows the border under the light. You see the real thing in every way it can be worn.
> 
> **Each draped saree is a story. The showroom shelf is Storybook. The shopkeeper explaining which saree suits a wedding is your docs page.**

---

## 2. Why Docs Decide Adoption

Developers pick whatever is fastest to find.

If finding the library Button takes ten minutes a developer writes a new one in five. Good docs make the right choice the easy choice. They also answer questions before anyone asks in chat.

> **Golden Rule**
> 
> Golden Rule: A component without a story does not exist for the rest of the company.

---

## 3. Component Story Format

A story file is just JavaScript that Storybook reads.

![A CSF file has a default export called meta with title and component and shared args and argTypes plus one named export per story that holds only the args that differ](../images/documenting-components-with-storybook/csf.png)

*Meta holds shared settings while each named export is one state.*

```typescript
import type { Meta, StoryObj } from "@storybook/react";
import { Button } from "./Button";

const meta: Meta<typeof Button> = {
  title: "Components/Button",
  component: Button,
  args: { variant: "primary", size: "md", children: "Book now" },
  argTypes: { variant: { control: "select" } },
  tags: ["autodocs"],
};
export default meta;

type Story = StoryObj<typeof Button>;

export const Primary: Story = {};
export const Ghost: Story = { args: { variant: "ghost", children: "Cancel" } };
export const Disabled: Story = { args: { disabled: true, children: "Sold out" } };
```

Storybook merges meta args with story args. Story args win. Unit tests can import the same stories too.

---

## 4. Controls and Autodocs

Readers learn faster by playing than by reading.

Controls turn each arg into a dropdown or a text box or a toggle. A designer can try a long Hindi label or a tiny size without touching code. The `autodocs` tag builds a docs page from your stories and your TypeScript prop types. Each prop gets its type and default and the comment you wrote above it.

---

## 5. MDX Pages for Guidance

Generated tables explain props but not judgement.

MDX mixes Markdown with live stories. Use it for the parts a props table cannot show.

| Section | What it says |
|---|---|
| When to use | Primary Button for the one main action on a screen |
| When not to use | Navigation belongs to a link and not a Button |
| Good and bad use | Two stories side by side with a short reason |
| Accessibility notes | Keyboard keys and the label a screen reader hears |
| Content guidelines | Verb first labels in two or three words |
| Design link | The matching Figma frame for designers |

---

## 6. Decorators and Addons

Real components need context and extra tools.

A decorator wraps stories in the theme provider or a router or a query client. Put it on the meta for one component or in the preview file for all of them.

- **a11y addon:** Runs axe on the open story and lists each violation.
- **Viewport addon:** Shows the story at phone and tablet widths.
- **Interactions addon:** Steps through a play function one action at a time.

---

## 7. Stories as Tests

Every story is already a test fixture.

![One story file feeds play function interaction tests and a11y checks with axe and then screenshot comparison against a baseline before the test runner decides the pull request](../images/documenting-components-with-storybook/tests.png)

*Write a story once and test it three ways.*

A play function clicks the Disabled Button and asserts that nothing happened. The test runner opens every story in a headless browser and fails on a broken play function or an axe error. Chromatic or Playwright screenshots catch pixel changes.

---

## 8. Publishing Storybook

Docs on one laptop help nobody.

Run `storybook build` to get a static site. Deploy it for every pull request as described in **Preview Deployments** and post the link in the PR. Deploy main as the official docs site.

![Static Storybook for each pull request goes to reviewers and the main build goes to product teams while Chromatic or Playwright snapshots go to designers for approval](../images/documenting-components-with-storybook/publish.png)

*Each build target serves a different reader.*

Docs stay in sync because stories live next to the component in the same folder. A prop change that breaks a story breaks the build. Stale docs fail loudly.

---

## 9. A Real Story: The Plaque Makers' Portal

Molela in Rajasthan is known for terracotta plaques of folk deities. A studio there sells plaques online and runs a wholesale portal for temple trusts and hotels.

Founder Bhanwari Kumhar saw three date pickers appear in one month. Developer Tejpal Dholia admitted he never knew the library already had one.

> 💡 **Step by Step**
> 
> - Lead Ambika Sompura added Storybook to the library repo with one story file per component.
> - Tejpal wrote Primary and Ghost and Disabled stories and turned on autodocs.
> - Ambika added MDX pages with when to use and do and do not examples.
> - Tejpal added a theme decorator and the a11y addon and fixed five label errors.
> - The team deployed a static Storybook for every PR and for main.

![The Molela studio moved from asking in chat and three new date pickers and local review to a searchable Storybook site and no new copies and preview links in each pull request](../images/documenting-components-with-storybook/story.png)

*Visible docs stopped duplicate components.*

New developers now open the Storybook link on day one.

---

## 10. Composing Stories in Plain Node

This Node.js 18 script holds a CSF style module in memory. It merges meta args into each story and renders each one as text. Then it runs a fake play function on the Disabled story and prints a props table from argTypes.

```js
const meta = {
  title: "Components/Button",
  component: "Button",
  args: { variant: "primary", size: "md", label: "Book now", disabled: false },
  argTypes: {
    variant: { type: "enum", options: ["primary", "secondary", "ghost"], description: "Visual style" },
    size: { type: "enum", options: ["sm", "md", "lg"], description: "Height and padding" },
    label: { type: "string", description: "Text inside the button" },
    disabled: { type: "boolean", description: "Blocks clicks and dims the button" },
  },
};

const stories = {
  Primary: { args: {} },
  Ghost: { args: { variant: "ghost", label: "Cancel" } },
  Disabled: {
    args: { disabled: true, label: "Sold out" },
    play: ({ render, click }) => {
      const before = render();
      const after = click();
      return [
        { check: "button shows Sold out", pass: before.includes("Sold out") },
        { check: "click does nothing", pass: after === before },
        { check: "aria-disabled is set", pass: before.includes("aria-disabled") },
      ];
    },
  },
};

const renderButton = (args, clicks) => {
  const flags = args.disabled ? " aria-disabled" : "";
  return `[${args.variant}/${args.size}] ${args.label}${flags} clicks=${clicks}`;
};

const composeStory = (name, story) => {
  const args = { ...meta.args, ...story.args };
  let clicks = 0;
  const render = () => renderButton(args, clicks);
  const click = () => {
    if (!args.disabled) clicks += 1;
    return render();
  };
  return { name, id: `${meta.title.toLowerCase().replace("/", "-")}--${name.toLowerCase()}`, args, render, click, play: story.play };
};

console.log(`Stories for ${meta.title}`);
const composed = Object.entries(stories).map(([name, story]) => composeStory(name, story));
for (const s of composed) {
  const own = Object.keys(stories[s.name].args);
  console.log(`  ${s.id.padEnd(28)} ${s.render()}`);
  console.log(`  ${"".padEnd(28)} overrides: ${own.length ? own.join(", ") : "none"}`);
}

console.log("");
console.log("Play function for Disabled");
const target = composed.find((s) => s.play);
const results = target.play(target);
for (const r of results) console.log(`  ${r.pass ? "PASS" : "FAIL"}  ${r.check}`);
console.log(`  ${results.filter((r) => r.pass).length} of ${results.length} checks passed`);

console.log("");
console.log("Props table");
const rows = Object.entries(meta.argTypes).map(([name, t]) => [
  name,
  t.type === "enum" ? t.options.join(" or ") : t.type,
  String(meta.args[name]),
  t.description,
]);
const header = ["Name", "Type", "Default", "Description"];
const widths = header.map((h, i) => Math.max(h.length, ...rows.map((r) => r[i].length)));
const line = (cells) => `| ${cells.map((c, i) => c.padEnd(widths[i])).join(" | ")} |`;
console.log(line(header));
console.log(`| ${widths.map((w) => "-".repeat(w)).join(" | ")} |`);
for (const r of rows) console.log(line(r));
```

Save it as stories.mjs and run `node stories.mjs` to see this output.

```plaintext
Stories for Components/Button
  components-button--primary   [primary/md] Book now clicks=0
                               overrides: none
  components-button--ghost     [ghost/md] Cancel clicks=0
                               overrides: variant, label
  components-button--disabled  [primary/md] Sold out aria-disabled clicks=0
                               overrides: disabled, label

Play function for Disabled
  PASS  button shows Sold out
  PASS  click does nothing
  PASS  aria-disabled is set
  3 of 3 checks passed

Props table
| Name     | Type                          | Default  | Description                       |
| -------- | ----------------------------- | -------- | --------------------------------- |
| variant  | primary or secondary or ghost | primary  | Visual style                      |
| size     | sm or md or lg                | md       | Height and padding                |
| label    | string                        | Book now | Text inside the button            |
| disabled | boolean                       | false    | Blocks clicks and dims the button |
```

Primary overrides nothing and still gets all the meta values. The props table comes from the same argTypes that drive the controls.

---

## 11. Common Mistakes

These turn Storybook into a dusty corner.

- **Only the happy state.** Error and long text stay hidden.
- **Props tables with no guidance.** Readers still pick the wrong component.
- **Stories outside the component folder.** They drift and nobody notices.
- **Missing decorators.** Stories crash without the theme or router.
- **A Storybook nobody deploys.** Docs exist only on one laptop.
- **Stories never run in CI.** Broken states ship quietly.

---

## 12. Interview Questions

These come up when a round touches design systems.

| Question | Short Answer |
|---|---|
| What is a story? | One rendered state of a component with fixed args. |
| How does CSF work? | A default export meta plus one named export per story. |
| How do story args combine with meta? | Storybook merges them and story args win. |
| Why use MDX pages? | For usage guidance and examples of right and wrong use. |
| How can stories act as tests? | Play functions and axe checks and screenshots run by the test runner. |
| How do you keep docs current? | Keep stories next to code and build Storybook in CI. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Docs decide whether teams use the library.
- A story is one rendered state.
- CSF has a meta default export and named stories.
- Controls and autodocs come from args and types.
- MDX pages hold guidance and Figma links.
- Decorators supply theme and router context.
- Stories double as interaction and a11y and visual tests.
- Publish Storybook for every PR and main.

The next lesson is **Component Library Versioning**.
