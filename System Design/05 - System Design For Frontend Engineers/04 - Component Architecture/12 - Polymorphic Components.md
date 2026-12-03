# Polymorphic Components

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/polymorphic-components

A design system usually has one Button. Yet many things that look like buttons are really links. A Text component may need to be a page heading in one place and a paragraph in another. A **polymorphic component** keeps one look and lets the caller choose which element it renders. The styles stay the same. The element underneath decides what the browser and screen readers and search engines allow users to do with it.

![One Button style in the primary variant renders as a button element for Apply now. It renders as an a element with an href for viewing the job page and as a router Link for saved jobs](../images/polymorphic-components/overview.png)

*One look on top. The right element underneath.*

This lesson explains why the element matters as much as the look. It covers the as prop and the asChild pattern and how TypeScript keeps the props honest. It ends with the traps that make polymorphism go wrong. You will read how a jobs portal in Durgapur shipped job cards that nobody could open in a new tab. A demo then renders one Button as several elements and checks what each one supports.

---

## 1. Understanding Polymorphic Components

These words come up whenever one component can render as different elements.

- **Polymorphic component:** A component that renders a different element or component based on a prop while keeping the same styles.
- **as prop:** A prop that names the element to render such as a or h2 or a router Link.
- **asChild:** A pattern made popular by Radix. The component renders no element of its own and merges its props onto its single child.
- **Slot:** The Radix helper that does that merging. It has nothing to do with the named slots from the last lesson.
- **Semantics:** What an element means to the browser and to assistive technology. A link goes somewhere. A button does something.
- **Accessible role:** What a screen reader announces an element as such as link or button or heading.

> 💡 **Think of It Like This**
> 
> Think about the ID cards at a large office. Every card has the same design with the same lanyard and logo and photo layout. A new joinee and a visitor and a security supervisor all wear one. The chip inside is what differs. A staff card opens the main doors. A supervisor card also opens the server room. A visitor card opens nothing on its own.
> 
> Now imagine a visitor chip printed into the staff design. Everyone who sees it expects it to open doors. The person holding it gets stuck at the first gate.
> 
> **The card design is the shared style. The chip is the element underneath. A polymorphic component lets you choose the right chip for each job while keeping one design. A button and a link can look alike but only the right one opens the right doors.**

---

## 2. Why the Element Matters

Two controls can look identical and behave very differently. Here is what the browser gives each element for free.

| Behaviour | Link With href | Button | div With onClick |
|---|---|---|---|
| Reachable with the Tab key | Yes | Yes | No |
| Activated by the Enter key | Yes | Yes | No |
| Activated by the Space key | No | Yes | No |
| Opens in a new tab on middle click | Yes | No | No |
| Shows Copy link on right click | Yes | No | No |
| Followed by search engines | Yes | No | No |
| Announced by a screen reader as | Link | Button | Plain text |
| Honours the disabled attribute | No | Yes | No |

Google says it can follow links only when they are a elements with an href. A div can be patched with a role and a tabindex and key handlers. That is a lot of work to rebuild what a real element already does.

![Ask whether the click changes the URL. If yes render a link with a real href. If no render a button that runs an action. Both use the same Button styles](../images/polymorphic-components/decide.png)

*The job decides the element. The design decides the look.*

---

## 3. The as Prop

The most common approach is a prop that names the element to render.

```js
function Button({ as: Component = "button", variant = "primary", className = "", ...rest }) {
  const defaults = Component === "button" ? { type: "button" } : {};
  return <Component {...defaults} {...rest} className={`btn btn-${variant} ${className}`} />;
}

<Button onClick={applyNow}>Apply now</Button>
<Button as="a" href="/jobs/2381">Welder at a rolling mill</Button>
<Button as={Link} to="/saved">Saved jobs</Button>
```

Notice that the safe type button is added only when the element really is a button. styled-components and Chakra UI accept an as prop in the same way. MUI calls the same idea the component prop.

Text components use the same trick for headings.

```js
<Text as="h1" size="xl">Jobs in Durgapur</Text>
<Text as="h2" size="md">Welding and fabrication</Text>
<Text as="p" size="xl">2,381 openings this week</Text>
```

Keep the size and the element as two separate props. Screen reader users often move through a page by its headings. The heading level should follow the outline of the page and not how big the text needs to look.

---

## 4. Typing the as Prop

Without types a polymorphic component accepts anything. A caller can pass an href to a button or forget the href on a link. TypeScript can tie the allowed props to the chosen element.

```typescript
type ButtonProps<C extends React.ElementType> = {
  as?: C;
  variant?: "primary" | "secondary";
} & Omit<React.ComponentPropsWithoutRef<C>, "as" | "variant">;

function Button<C extends React.ElementType = "button">({ as, variant = "primary", ...rest }: ButtonProps<C>) {
  const Component = as ?? "button";
  return <Component className={`btn btn-${variant}`} {...rest} />;
}

<Button as="a" href="/jobs/2381">View job</Button>;
<Button href="/jobs/2381">View job</Button>;
```

The first call compiles. The second fails because a button element has no href attribute. The cost is that these generic types are hard to read and their error messages run to many lines. Many teams allow only a short list of elements such as button and a and their router Link.

---

## 5. The asChild Pattern

Radix and libraries built on it such as shadcn/ui take a different route. Instead of naming the element you pass it in as the only child.

```js
import { Slot } from "@radix-ui/react-slot";

function Button({ asChild = false, variant = "primary", ...rest }) {
  const Component = asChild ? Slot : "button";
  return <Component className={`btn btn-${variant}`} {...rest} />;
}

<Button asChild>
  <Link href="/jobs/2381">Welder at a rolling mill</Link>
</Button>
```

![A Button with asChild brings the btn class and a tracking onClick. The Link child brings its href and its own onClick. Slot merges the props into one a element with both classes and both handlers](../images/polymorphic-components/aschild.png)

*The child stays the real element and gains the Button's props.*

- **The as Prop**: The component renders the element you name. Its props must be typed against that element. It reads simply in JSX but the types get heavy.
- **asChild**: You render the real element yourself so it keeps its own props and types. Classes and handlers from both sides are merged. It suits router links and components from other libraries.

---

## 6. Where Polymorphism Goes Wrong

Changing the element does not change what every other prop means. Some props only make sense on one element.

| Trap | What Happens | Fix |
|---|---|---|
| disabled on a link | The a element has no disabled attribute so the link still works | Drop the href and mark it disabled with ARIA or render a button |
| A default type on every element | On a link type is only a hint about the file it points to | Add type button only when the element is a button |
| A clickable div through as | No focus and no keyboard and no role | Use a real button or link |
| Heading level chosen by size | The page outline jumps from h1 to h4 | Keep size and level as separate props |
| A custom component that drops props | The class or the ref never reaches the element | Make the target pass extra props through |

> **Golden Rule**
> 
> Choose the element by what the control does and the look by what the design needs. A link goes somewhere and a button does something no matter how either one looks.

---

## 7. A Real Story: The Job Cards Nobody Could Open in a New Tab

Durgapur in West Bengal is an industrial town built around a steel plant. A jobs portal there lists openings for ITI technicians and machine operators and welders across eastern India. Many job seekers browse it on cheap phones. Many others use desktops at cyber cafes where they compare a dozen jobs in one sitting.

Every job card ended with the design system Button labelled View job. Its onClick called the router to change the page. On screen it looked perfect. Job seekers at cyber cafes tried to middle click five jobs into tabs and nothing opened. They went back and forth and lost their place in the list each time. A user who relies on a screen reader found the list of links on the page empty. The job pages also appeared in Google far less often than the category pages.

Developer Payel Banerjee tried a quick fix. She put the btn class on plain a tags across the job list. Apply now on the job page became a link too. It took a disabled prop for closed jobs but a link ignores disabled. Candidates kept applying to jobs that had already closed.

![A middle click on View job opened nothing. The screen reader list of links was empty. Google reading the job list found no links to follow. Apply on a closed job still worked because the link ignored the disabled prop](../images/polymorphic-components/story-bug.png)

*Every problem came from the element and not from the styles.*

Frontend lead Sourav Mondal decided the Button needed to know which element it was.

> 💡 **Step by Step**
> 
> - He added an as prop to Button. It rendered a button by default and added type button only for buttons.
> - Every View job became a Button rendered as the router Link with a real href to the job page.
> - The link text became the job title instead of forty copies of View job.
> - Apply now went back to a real button because it sends an application and does not change the URL.
> - A Button rendered as a link with disabled set now dropped its href and set role link with aria-disabled.
> - Types tied props to the chosen element so an href on a plain Button failed to compile.

Job seekers could open as many jobs in tabs as they liked. The screen reader list of links now showed every job title. Closed jobs showed a disabled button that could not be pressed. Over the next two months more job pages started appearing in search results.

---

## 8. One Button and Many Elements in JavaScript

This demo renders the Button from the story in seven ways. A small model of browser rules then reports what each rendered element supports. The model follows the table in section 2. It is not a real browser.

The code needs Node.js 18 or newer and uses no packages.

```js
const BASE = "btn btn-primary";
const goTo = (url) => ({ handler: `go to ${url}` });

function NaiveButton({ as = "button", ...rest }) {
  return { tag: as, attrs: { type: "button", class: BASE, ...rest } };
}

function Button({ as = "button", disabled = false, href, ...rest }) {
  const attrs = { class: BASE, ...rest };
  if (as === "button") return { tag: "button", attrs: { type: "button", ...attrs, ...(disabled ? { disabled: true } : {}) } };
  if (disabled) return { tag: as, attrs: { ...attrs, role: "link", "aria-disabled": "true" } };
  return { tag: as, attrs: { ...attrs, ...(href ? { href } : {}) } };
}

function behaviour({ tag, attrs }) {
  const link = tag === "a" && "href" in attrs;
  const button = tag === "button";
  const off = button && attrs.disabled === true;
  return {
    announced: off ? "disabled button" : attrs["aria-disabled"] ? `disabled ${attrs.role}` : link ? "link" : button ? "button" : "plain text",
    tab: (link || button) && !off ? "yes" : "no",
    keys: off ? "none" : link ? "Enter" : button ? "Enter Space" : "none",
    click: off ? "blocked" : link ? `opens ${attrs.href}` : attrs.onClick ? attrs.onClick.handler : "does nothing",
    newTab: link ? "yes" : "no",
    crawl: link ? "yes" : "no",
  };
}

function html({ tag, attrs }) {
  const parts = Object.entries(attrs).map(([k, v]) => (k === "onClick" ? "onclick" : v === true ? k : `${k}="${v}"`));
  return `<${[tag, ...parts].join(" ")}>`;
}

const CASES = [
  ["View job before", NaiveButton({ onClick: goTo("/jobs/2381") })],
  ["View job as div", NaiveButton({ as: "div", onClick: goTo("/jobs/2381") })],
  ["View job after", Button({ as: "a", href: "/jobs/2381" })],
  ["Apply now", Button({ onClick: { handler: "sends the application" } })],
  ["Closed job naive", NaiveButton({ as: "a", href: "/jobs/1977/apply", disabled: true })],
  ["Closed job link", Button({ as: "a", href: "/jobs/1977/apply", disabled: true })],
  ["Closed job button", Button({ disabled: true, onClick: { handler: "sends the application" } })],
];

for (const [label, el] of CASES) {
  const b = behaviour(el);
  console.log(`${label.padEnd(18)} ${html(el)}`);
  console.log(`${"".padEnd(18)} announced ${b.announced.padEnd(16)} Tab ${b.tab.padEnd(4)} keys ${b.keys.padEnd(12)} new tab ${b.newTab.padEnd(4)} crawlable ${b.crawl}`);
  console.log(`${"".padEnd(18)} click ${b.click}\n`);
}
```

Save the file as polymorphic_button.mjs and run `node polymorphic_button.mjs` in a terminal.

```plaintext
View job before    <button type="button" class="btn btn-primary" onclick>
                   announced button           Tab yes  keys Enter Space  new tab no   crawlable no
                   click go to /jobs/2381

View job as div    <div type="button" class="btn btn-primary" onclick>
                   announced plain text       Tab no   keys none         new tab no   crawlable no
                   click go to /jobs/2381

View job after     <a class="btn btn-primary" href="/jobs/2381">
                   announced link             Tab yes  keys Enter        new tab yes  crawlable yes
                   click opens /jobs/2381

Apply now          <button type="button" class="btn btn-primary" onclick>
                   announced button           Tab yes  keys Enter Space  new tab no   crawlable no
                   click sends the application

Closed job naive   <a type="button" class="btn btn-primary" href="/jobs/1977/apply" disabled>
                   announced link             Tab yes  keys Enter        new tab yes  crawlable yes
                   click opens /jobs/1977/apply

Closed job link    <a class="btn btn-primary" role="link" aria-disabled="true">
                   announced disabled link    Tab no   keys none         new tab no   crawlable no
                   click does nothing

Closed job button  <button type="button" class="btn btn-primary" onclick disabled>
                   announced disabled button  Tab no   keys none         new tab no   crawlable no
                   click blocked
```

Here is what each part of the code does.

1. **NaiveButton.** Puts type button and every prop on whatever element it is given.
2. **Button.** Adds type only to buttons. A disabled link loses its href and is marked disabled through ARIA.
3. **behaviour.** Applies the browser rules for focus and keys and new tabs and crawling and disabled.
4. **html.** Prints the element as a tag so you can see every attribute that reached it.
5. **CASES.** The job card and Apply now and closed job cases from the story.

The old View job is a button that changes the URL. It cannot open in a new tab and nothing can crawl it. As a div it also loses the Tab key and every key. As a link it gains new tabs and crawling. The naive closed job link still opens the apply page even with disabled on it. The fixed versions are announced as disabled and do nothing when pressed.

Try these changes yourself.

1. Pass as set to h2 to Button and add a rule to behaviour that announces it as a heading.
2. Remove the disabled branch from Button and see the closed job link open again.
3. Add a case for a link with target set to _blank and print a warning that it opens a new tab.

---

## 9. Common Mistakes

These mistakes come from treating the element as a styling detail.

- Using a button with an onClick that only changes the URL.
- Turning a div into a button through the as prop.
- Passing disabled to a link and expecting it to stop working.
- Adding type button to every element the component renders.
- Picking heading levels by font size.
- Letting as accept any element when only three are ever needed.

---

## 10. Interview Questions

These questions check whether you know why the element under a component matters.

| Question | Short Answer |
|---|---|
| What is a polymorphic component? | A component that keeps its styles but renders a different element chosen by the caller. |
| When should a button be a link? | When clicking it changes the URL. Links support new tabs and copying and crawling. |
| What is the as prop? | A prop that names the element or component to render such as a or h2 or a router Link. |
| What does asChild do? | The component renders no element of its own and merges its props onto its single child. |
| How do you type an as prop? | Make the component generic over the element type and take props from ComponentPropsWithoutRef of that type. |
| How do you disable a link? | Remove the href and set role link with aria-disabled. Or render a disabled button instead. |
| Why keep heading level and text size apart? | The level should follow the page outline that screen reader users rely on. The size is only about looks. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A polymorphic component keeps one look and lets the caller pick the element.
- Links go somewhere and buttons do something.
- The as prop names the element. asChild merges props onto a child you render.
- Type the props against the chosen element and keep the allowed list short.
- Some props such as disabled and type only make sense on one element.
- Choose heading levels by the page outline and not by size.

The next lesson **Error Boundaries** shows how to stop one broken component from taking down the whole screen.
