# CSSOM and Render Blocking CSS

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/cssom-and-render-blocking-css

HTML tells the browser what is on the page. CSS tells it how each piece should look. The browser turns every stylesheet into a tree of rules called the **CSSOM**. It will not paint the page until that tree is complete for every stylesheet in the head. This is what people mean by **render blocking CSS**. It protects users from a flash of ugly unstyled content. It also means a slow or bloated stylesheet keeps the whole screen blank.

![HTML arrives and the DOM grows while it parses. A stylesheet in the head becomes the CSSOM only after the whole file is read. The two meet when styles are worked out per element and then the first paint happens](../images/cssom-and-render-blocking-css/overview.png)

*The DOM can grow bit by bit. The CSSOM cannot.*

This lesson shows how the CSSOM is built and why the browser refuses to paint with half of it. It explains which stylesheets block and which do not and why the import rule is a trap. You will read how a flower delivery store in Madurai cut its blank screen time in half. A JavaScript demo runs a tiny cascade and then times the first paint for two sets of stylesheets.

---

## 1. Understanding the CSSOM

These terms explain almost everything about how CSS affects loading.

- **CSSOM:** The CSS Object Model. A tree of style rules the browser builds from every stylesheet and style tag.
- **Cascade:** The rules that decide which declaration wins when several target the same element.
- **Specificity:** A score for each selector. An id beats a class and a class beats a tag name.
- **Inheritance:** Some properties such as colour and font flow from a parent element down to its children.
- **Render blocking:** A file the browser must finish before it paints anything.
- **FOUC:** A flash of unstyled content. The page shows raw HTML for a moment and then jumps into its real design.
- **Media attribute:** A condition on a stylesheet link such as print or a minimum screen width.

> 💡 **Think of It Like This**
> 
> Think about the annual day function at a school. Class 4 is about to go on stage for a dance. The teacher in charge has three notices about costumes. The school notice says every child wears white. The class notice says the front row wears yellow scarves. A late note from the dance teacher says the girl in the centre wears a red scarf.
> 
> The teacher cannot dress anyone after reading only the first notice. The next one might change it. So she reads all three and only then dresses the children.
> 
> The curtain stays closed until the whole class is ready. Opening it with children in the wrong colours and changing them on stage would look far worse than a short wait. A notice about costumes for next week's photo session does not hold the curtain at all.
> 
> **The notices are your stylesheets and together they form the CSSOM. Later and more specific notices winning is the cascade. The closed curtain is render blocking. The photo session notice is a stylesheet whose media does not match.**

---

## 2. How the CSSOM Is Built

CSS goes through the same early stages as HTML. Bytes become characters and then tokens. The tokens become rules with selectors and declarations. All the rules from every stylesheet land in one CSSOM.

There is one big difference. The DOM is useful while it is still growing. A half built CSSOM is not. A rule near the end of a file can override a rule near the top. So the browser cannot trust any style until it has read the whole file.

![After reading the button rule the button would be grey. After the buy class rule it would be blue. After the more specific button.buy rule it becomes orange. A second buy class rule leaves it orange](../images/cssom-and-render-blocking-css/cascade.png)

*Paint after any early rule and the button shows the wrong colour.*

For ordinary author styles the winner is picked in a fixed order.

1. **Importance.** A declaration marked important beats a normal one.
2. **Specificity.** Among the rest the more specific selector wins.
3. **Order.** When specificity ties the rule that appears later wins.

Once the CSSOM is ready the browser combines it with the DOM. It works out the final style of every element and then moves on to layout and paint.

---

## 3. Why CSS Blocks Rendering

Browsers could paint the raw HTML first and restyle it when the CSS arrives. Users would then see text in the default font jump into columns and colours a moment later. That flash is FOUC. It also wastes work because the browser has to lay out and paint the page twice.

So modern browsers wait. Every stylesheet linked in the head holds back painting until it has downloaded and been parsed. A single stylesheet that takes two seconds on a weak network means two seconds of blank screen.

- **Render Blocking**: Holds back painting. The DOM keeps growing and scripts after it still wait. Every stylesheet in the head that matches the screen works this way.
- **Parser Blocking**: Stops the HTML parser itself. Classic scripts are the usual cause. A stylesheet does not stop the parser but it does make the next classic script wait until it is ready.

That last point is easy to miss. A classic script might ask for the computed style of an element. So the browser will not run the script until every stylesheet above it is ready. A slow stylesheet followed by a script therefore delays parsing as well as painting.

---

## 4. What Blocks and What Does Not

Not every stylesheet delays the screen. The media attribute decides.

![A stylesheet link in the head with no media holds the first paint. So does a link whose media query matches this screen and a file pulled in by import from a blocking file. A link with media print does not hold it. Nor does a link whose media query does not match this screen or a stylesheet added later by script](../images/cssom-and-render-blocking-css/blocks.png)

*The browser still downloads non matching stylesheets. It just does not wait for them.*

```html
<link rel="stylesheet" href="/css/main.css">
<link rel="stylesheet" href="/css/print.css" media="print">
<link rel="stylesheet" href="/css/desktop.css" media="(min-width: 1024px)">
<link rel="stylesheet" href="/css/reviews.css" media="print" onload="this.media='all'">
```

The first file blocks everywhere. The print file never blocks the screen. The desktop file blocks only on wide screens. The last line is a well known pattern. The file starts as a print stylesheet so it does not block. When it finishes loading its media switches to all and the styles apply.

Rules wrapped in a media query inside a file do not help on their own. A print.css linked with no media attribute still blocks the screen even if every rule inside it is for print. Lighthouse lists the files that hold the first paint. Chromium browsers also expose `renderBlockingStatus` on each resource timing entry.

```js
performance.getEntriesByType("resource")
  .filter((r) => r.renderBlockingStatus === "blocking")
  .map((r) => r.name);
```

> **Golden Rule**
> 
> Keep the CSS that blocks the first paint small and served from your own host. Everything else should load without holding the screen.

---

## 5. The Import Trap

The import rule lets one CSS file pull in another. It looks tidy. On the critical path it is slow.

![With an import chain the HTML arrives and main.css downloads and is parsed. Only then do theme.css and carousel.css start downloading and the first paint waits for them. With separate link tags all three files download together and the first paint comes sooner](../images/cssom-and-render-blocking-css/imports.png)

*Each level of import adds at least one more round trip.*

The browser cannot know about an imported file until it has downloaded and parsed the file that imports it. The preload scanner cannot help either because the import lives inside CSS and not in the HTML. Every level of nesting adds a full trip to the server before the first paint. Use separate link tags in the HTML or better still bundle the files at build time.

---

## 6. A Real Story: The Jasmine Store That Showed a White Screen

Madurai is famous for its jasmine. A startup there sells fresh jasmine strings and festival garlands with same day delivery across Tamil Nadu. Most orders come from phones in the early morning before temple visits and weddings.

Founder Senthil Murugan saw that nearly half the visitors from WhatsApp links left before the page appeared. Frontend developer Meenakshi Sundaram opened the site on a mid range phone over 4G. The screen stayed white for about 3.4 s even though the HTML arrived in under a second.

Lighthouse listed seven stylesheets that held the first paint. The Coverage panel in DevTools showed that most of the framework CSS was never used on the product page.

> 💡 **Step by Step**
> 
> - main.css pulled in three more files with import rules. She replaced the chain with one bundle built at deploy time.
> - She removed the framework rules the site never used. Blocking CSS dropped from about 190 KB to about 38 KB.
> - print.css and desktop.css had no media attribute. She added media print and a minimum width query.
> - The reviews widget styles sat lower on the page. She loaded them with the print swap trick so they no longer blocked.

![Before the fix seven files held the first paint with about 190 KB of blocking CSS. Print and desktop rules were linked with no media and reviews styles blocked in the head. First paint on 4G took about 3.4 s. After the fix one bundled file of about 38 KB held the paint and the other files loaded without blocking. First paint took about 1.6 s](../images/cssom-and-render-blocking-css/story.png)

*Fewer and smaller blocking files. A much shorter blank screen.*

The first paint on the same phone dropped to about 1.6 s. The design did not change at all. Fewer morning visitors left before the jasmine photos showed up.

---

## 7. Run a Tiny Cascade and Time the Paint

This demo has two parts. First it builds a small CSSOM and styles a Buy Now button after each rule to show why partial CSS paints the wrong thing. Then it times the first paint on a phone for the stylesheets before and after the fix.

The code needs Node.js 18 or newer and uses no packages.

```js
const CSS = `
button { background: grey; color: white }
.buy { background: blue }
button.buy { background: orange }
.buy { background: green; padding: 12px }
`;

function parseCss(text) {
  return [...text.matchAll(/([^{}]+)\{([^}]*)\}/g)].map(([, selector, body], order) => ({
    selector: selector.trim(),
    order,
    declarations: body.split(";").map((d) => d.split(":").map((x) => x.trim())).filter(([k, v]) => k && v),
  }));
}

function specificity(selector) {
  const ids = (selector.match(/#\w+/g) ?? []).length;
  const classes = (selector.match(/\.\w+/g) ?? []).length;
  const tags = /^[a-z]/.test(selector) ? 1 : 0;
  return [ids, classes, tags];
}

function matches(selector, el) {
  const tag = selector.match(/^[a-z]+/)?.[0];
  const classes = (selector.match(/\.\w+/g) ?? []).map((c) => c.slice(1));
  return (!tag || tag === el.tag) && classes.every((c) => el.classes.includes(c));
}

const beats = (a, b) => {
  for (let i = 0; i < 3; i++) if (a.spec[i] !== b.spec[i]) return a.spec[i] > b.spec[i];
  return a.order > b.order;
};

function computeStyle(rules, el) {
  const winners = {};
  for (const rule of rules) {
    if (!matches(rule.selector, el)) continue;
    const spec = specificity(rule.selector);
    for (const [prop, value] of rule.declarations) {
      const entry = { value, spec, order: rule.order };
      if (!winners[prop] || beats(entry, winners[prop])) winners[prop] = entry;
    }
  }
  return Object.fromEntries(Object.entries(winners).map(([k, v]) => [k, v.value]));
}

const rules = parseCss(CSS);
const button = { tag: "button", classes: ["buy"] };

console.log("1. The Buy Now button styled after reading only part of the CSSOM");
rules.forEach((rule, i) => {
  const style = computeStyle(rules.slice(0, i + 1), button);
  const spec = specificity(rule.selector).join(",");
  console.log(`   after rule ${i + 1}  ${rule.selector.padEnd(12)} specificity ${spec}   background ${style.background}`);
});
console.log(`   final style ${JSON.stringify(computeStyle(rules, button))}`);

const PHONE = { media: "screen", width: 390 };

function mediaMatches(media = "all", device = PHONE) {
  if (media === "all" || media === "screen") return true;
  if (media === "print") return false;
  const min = media.match(/min-width:\s*(\d+)px/);
  if (min) return device.width >= Number(min[1]);
  const max = media.match(/max-width:\s*(\d+)px/);
  if (max) return device.width <= Number(max[1]);
  return true;
}

const HTML_ARRIVES = 900;
const STYLE_AND_PAINT = 60;

function firstPaint(sheets) {
  const done = new Map();
  const rows = [];
  for (const s of sheets) {
    const at = s.importedBy ? done.get(s.importedBy) : HTML_ARRIVES;
    done.set(s.file, at + s.ms);
    const blocks = !s.later && mediaMatches(s.media) && (!s.importedBy || rows.find((r) => r.file === s.importedBy).blocks);
    rows.push({ ...s, at, end: at + s.ms, blocks });
  }
  const paint = Math.max(HTML_ARRIVES, ...rows.filter((r) => r.blocks).map((r) => r.end)) + STYLE_AND_PAINT;
  return { rows, paint };
}

const BEFORE = [
  { file: "main.css", ms: 700 },
  { file: "theme.css", ms: 600, importedBy: "main.css" },
  { file: "carousel.css", ms: 650, importedBy: "main.css" },
  { file: "print.css", ms: 500 },
  { file: "desktop.css", ms: 550 },
  { file: "reviews.css", ms: 600 },
];

const AFTER = [
  { file: "main.css", ms: 800 },
  { file: "print.css", ms: 500, media: "print" },
  { file: "desktop.css", ms: 550, media: "(min-width: 1024px)" },
  { file: "reviews.css", ms: 600, later: true },
];

for (const [name, sheets] of [["before", BEFORE], ["after", AFTER]]) {
  const { rows, paint } = firstPaint(sheets);
  console.log(`\n${name === "before" ? "2" : "3"}. Stylesheets ${name} the fix on a phone 390 px wide`);
  console.log(`   ${"file".padEnd(14)}${"media".padEnd(22)}${"blocks paint".padEnd(14)}${"starts".padStart(8)}${"done".padStart(8)}`);
  for (const r of rows) {
    const media = r.later ? "print then all" : r.importedBy ? `imported by ${r.importedBy.replace(".css", "")}` : r.media ?? "all";
    console.log(`   ${r.file.padEnd(14)}${media.padEnd(22)}${(r.blocks ? "yes" : "no").padEnd(14)}${`${r.at} ms`.padStart(8)}${`${r.end} ms`.padStart(8)}`);
  }
  console.log(`   first paint can happen at ${paint} ms`);
}
```

Save the file as render_blocking.mjs and run `node render_blocking.mjs` in a terminal.

```plaintext
1. The Buy Now button styled after reading only part of the CSSOM
   after rule 1  button       specificity 0,0,1   background grey
   after rule 2  .buy         specificity 0,1,0   background blue
   after rule 3  button.buy   specificity 0,1,1   background orange
   after rule 4  .buy         specificity 0,1,0   background orange
   final style {"background":"orange","color":"white","padding":"12px"}

2. Stylesheets before the fix on a phone 390 px wide
   file          media                 blocks paint    starts    done
   main.css      all                   yes             900 ms 1600 ms
   theme.css     imported by main      yes            1600 ms 2200 ms
   carousel.css  imported by main      yes            1600 ms 2250 ms
   print.css     all                   yes             900 ms 1400 ms
   desktop.css   all                   yes             900 ms 1450 ms
   reviews.css   all                   yes             900 ms 1500 ms
   first paint can happen at 2310 ms

3. Stylesheets after the fix on a phone 390 px wide
   file          media                 blocks paint    starts    done
   main.css      all                   yes             900 ms 1700 ms
   print.css     print                 no              900 ms 1400 ms
   desktop.css   (min-width: 1024px)   no              900 ms 1450 ms
   reviews.css   print then all        no              900 ms 1500 ms
   first paint can happen at 1760 ms
```

Here is what each part of the code does.

1. **parseCss.** Splits the CSS into rules with a selector and a list of declarations.
2. **specificity and beats.** Score each selector by ids and classes and tags. Ties go to the later rule.
3. **computeStyle.** Applies the cascade to one element and keeps the winning value for each property.
4. **mediaMatches.** Decides whether a media condition matches a phone that is 390 px wide.
5. **firstPaint.** Starts every linked file when the HTML arrives and every imported file when its parent is done. Paint waits for the last blocking file.

In the first part the colour changes three times before the CSSOM is complete. In the second part the imported files start only at 1600 ms and push the paint to 2310 ms. After the fix only main.css blocks and the paint can happen at 1760 ms. The other files still download but nobody waits for them.

Try these changes yourself.

1. Add a rule with an id selector for the button and see it win over every class rule.
2. Change the phone width to 1280 and watch desktop.css start blocking again.
3. Make theme.css import another file and count how far the paint moves.

---

## 8. Common Mistakes

These mistakes keep screens blank for longer than they need to be.

- Chaining stylesheets with import rules.
- Linking print or desktop styles with no media attribute.
- Shipping a whole CSS framework when the page uses a small part of it.
- Loading below the fold widget styles as blocking files in the head.
- Placing a slow stylesheet right before a classic script and blocking the parser too.
- Keeping blocking CSS on a separate host that needs a new connection.

---

## 9. Interview Questions

These questions check whether you can explain how CSS affects the first paint.

| Question | Short Answer |
|---|---|
| What is the CSSOM? | A tree of style rules built from all the CSS. It is combined with the DOM to work out each element's style. |
| Why is CSS render blocking? | Later rules can override earlier ones. Painting early would show the wrong styles and cause a flash of unstyled content. |
| Is CSS parser blocking? | Not directly. A classic script after a stylesheet waits for it so the parser ends up waiting too. |
| How do you stop a stylesheet from blocking? | Give it a media query that does not match or load it with the print swap pattern. Inline the small critical part. |
| Why avoid the import rule? | Each imported file is found only after its parent is parsed so every level adds a round trip. |
| Does a print stylesheet still download? | Yes. It downloads at low priority but the first paint does not wait for it. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- The browser builds the CSSOM from every stylesheet and style tag.
- A partial CSSOM is useless because later rules can override earlier ones.
- Stylesheets in the head that match the screen hold the first paint.
- Classic scripts wait for stylesheets above them so CSS can delay parsing too.
- Media attributes and the print swap keep extra CSS off the critical path.
- Import chains add round trips and hide files from the preload scanner.

The next lesson **Parser Blocking Scripts, async and defer** looks at the scripts that stop the parser and the attributes that set it free.
