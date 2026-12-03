# Critical Rendering Path

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/critical-rendering-path

The last few lessons each looked at one piece of a page load. The HTML parser and the CSSOM and the scripts that stop the parser. Every page has a **critical rendering path** that puts those pieces in one line. It is the chain of steps the browser must finish before it can paint the first pixels. It also names the files that stand on that chain. Anything on the path delays the first paint. Anything off it does not. Most work on first load speed comes down to making this path short and light.

![HTML becomes the DOM and blocking CSS becomes the CSSOM. Classic scripts pause the parser. The DOM and CSSOM combine into a render tree of visible nodes with their styles. Layout finds the size and position of every box and then paint draws the first pixels](../images/critical-rendering-path/overview.png)

*Two trees and three steps stand between the bytes and the first pixels.*

This lesson walks through each step of the path and shows which nodes reach the render tree. It introduces three numbers you can count for any page and shrink one at a time. You will read how a footwear brand in Kanpur cut its first paint from nearly four seconds to just over one for a monsoon sale. A JavaScript demo counts the three numbers for three versions of the same page.

---

## 1. Understanding the Critical Rendering Path

A few terms carry this whole topic.

- **Critical rendering path:** The steps from receiving HTML to painting the first pixels.
- **Critical resource:** A file that can block the first paint. The HTML itself and blocking stylesheets and parser blocking scripts.
- **Render tree:** The visible nodes of the DOM paired with their computed styles. Chrome calls it the layout tree.
- **Layout:** The step that works out the exact size and position of every box for the current screen width.
- **Paint:** The step that fills in pixels for text and colours and borders and images.
- **Critical path length:** The number of round trips that must happen one after another before the first paint.

> 💡 **Think of It Like This**
> 
> Think about a tea stall outside a railway station that opens at five in the morning. The owner cannot sell the first cup until three things are ready. The stove is lit and there is milk and there are tea leaves. Everything else can wait. The biscuit jars and the newspaper rack can be sorted while the first customers sip.
> 
> A smart owner keeps that list short. He keeps a day of tea leaves at the stall so there is no trip to the wholesaler at dawn. If the milk must come from a dairy that first needs a call to the supplier he is making two trips one after another before anyone gets tea.
> 
> **The things needed for the first cup are your critical resources. The number of trips made one after another is the critical path length. How much he carries on those trips is the critical bytes. The biscuit jars are images and deferred scripts that load after the first paint.**

---

## 2. The Five Steps

Every first paint follows the same order. The browser can overlap some of the work but it cannot skip a step.

1. **Build the DOM.** The parser reads the HTML as it streams in. Classic scripts pause it.
2. **Build the CSSOM.** Every blocking stylesheet must download and be parsed in full.
3. **Build the render tree.** The browser walks the DOM and keeps only what will be drawn. It attaches the computed style to each node.
4. **Layout.** It works out where every box goes based on the width of the screen.
5. **Paint.** It fills in the pixels and the result is put on the screen.

Layout needs a width to work with. On phones that width comes from the viewport meta tag. Without it mobile browsers lay the page out as if the screen were 980 px wide and then shrink it. Every mobile page should carry this line in its head.

```html
<meta name="viewport" content="width=device-width, initial-scale=1">
```

---

## 3. What Goes into the Render Tree

The render tree is not a copy of the DOM. It holds only what takes part in drawing the page.

![Visible elements such as h1 and img go into the render tree. So do elements with visibility hidden and pseudo elements such as before. The head and script and meta tags are left out. So are elements with display none and every child of a display none parent](../images/critical-rendering-path/render-tree.png)

*The DOM is everything in the HTML. The render tree is only what gets drawn.*

Three ways of hiding an element look the same to a user. The browser treats them very differently.

| CSS | In the Render Tree | Takes Up Space | Can Be Clicked |
|---|---|---|---|
| display: none | No | No | No |
| visibility: hidden | Yes | Yes | No |
| opacity: 0 | Yes | Yes | Yes |

This matters for design. An invisible element with opacity zero can still catch taps meant for a button underneath it. A hidden panel with display none costs nothing in layout until you show it.

---

## 4. How the Files Depend on Each Other

The path gets longer when files wait for each other. Here is a small sale page with the three usual kinds of file.

```html
<!doctype html>
<html lang="en">
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="/css/sale.css">
  <script src="/js/app.js"></script>
</head>
<body>
  <h1>Monsoon Sale</h1>
  <img src="/img/loafers.jpg" alt="Brown leather loafers">
</body>
</html>
```

The HTML takes one round trip. The browser finds the stylesheet and the script together and fetches both in parallel. That is a second round trip. The script also waits for the stylesheet before it runs. The image is not critical because the browser can paint text before any image arrives. Small changes move the numbers a lot.

| Version of the Page | Critical Resources | Round Trips |
|---|---|---|
| HTML only | 1 | 1 |
| HTML and the stylesheet | 2 | 2 |
| HTML and the stylesheet and a classic script | 3 | 2 |
| Same page with defer on the script | 2 | 2 |
| Small CSS inlined and the script deferred | 1 | 1 |
| Stylesheet that imports another stylesheet | 3 | 3 |

- **On the Path**: The HTML and every stylesheet that matches the screen and every classic script in the head. The first paint waits for each one.
- **Off the Path**: Images and fonts and deferred or async scripts and stylesheets whose media does not match. They still load but the first paint does not wait.

Fonts behave a little differently. They are off the path for the first paint but text that uses them may stay invisible for a short time while they load. The font loading lesson in the Performance module covers that.

---

## 5. Three Numbers to Shrink

You can describe the path of any page with three numbers. Each one has its own set of fixes.

![Critical resources are the files that must arrive before the first paint and are cut with defer and async and media. Critical bytes are the total size of those files and are cut with minify and compress and removing unused rules. Critical path length is the round trips that must happen one after another and is cut by removing import chains and redirects](../images/critical-rendering-path/metrics.png)

*Count all three. Shrink whichever one is biggest first.*

A useful rule of thumb comes from how new connections start. The server can send only about 14 KB of compressed data in the first round trip. If the HTML and any inlined CSS for the top of the page fit in that budget the browser can start rendering after a single trip. That is why teams inline a small slice of CSS and load the rest without blocking. The critical CSS lesson later in the course shows how to pick that slice.

> **Golden Rule**
> 
> Every file on the critical path needs a reason to be there. If it is not needed for the first screen move it off the path.

---

## 6. A Real Story: The Monsoon Sale Page

Kanpur has made leather goods for more than a century. A footwear brand there sells loafers and sandals directly to customers online. Its biggest sale of the year starts with the monsoon.

Marketing head Nidhi Bajpai sent an SMS with a sale link to two hundred thousand past customers. Most of them opened it on budget phones over 4G. The landing page took about 3.9 s to show anything and many taps ended in a closed tab before the first shoe appeared.

Frontend developer Saurabh Awasthi did not start with the images. He wrote down the critical path first. Six files stood on it with about 230 KB between them. The longest chain was three round trips because styles.css imported offers.css. jQuery and a slider plugin and an analytics script sat in the head as classic scripts.

> 💡 **Step by Step**
> 
> - He merged offers.css into styles.css so the import chain was gone. The path dropped to two round trips.
> - He added defer to jQuery and the slider and async to analytics. Five critical files became two.
> - He removed CSS rules the sale page never used. The stylesheet shrank from 120 KB to about 34 KB.
> - He inlined about 6 KB of CSS for the top of the page and loaded the rest without blocking. The HTML became the only critical file.
> - He measured first contentful paint on the same budget phone before and after every change.

![Critical resources went from six files to the HTML alone. Critical bytes went from about 230 KB to about 40 KB. Round trips went from three in a row to one. First paint on 4G went from about 3.9 s to about 1.3 s](../images/critical-rendering-path/story.png)

*Same design and same products. A much shorter path to the first pixel.*

The sale page now painted in about 1.3 s on the same phone. The hero photo of the loafers still took longer to arrive. That is a largest contentful paint problem and it gets its own lesson in the Performance module. The first screen had stopped being blank and Nidhi saw far fewer closed tabs.

---

## 7. Count the Critical Path in Code

This demo counts the three numbers for the three versions of the sale page from the story. It uses a simple weak 4G model with 300 ms per round trip and 200 KB per second once the connection is open.

The code needs Node.js 18 or newer and uses no packages.

```js
const RTT_MS = 300;
const KB_PER_SECOND = 200;

const VERSIONS = [
  {
    name: "A. Sale page as shipped",
    files: [
      { file: "index.html", kb: 32, kind: "html" },
      { file: "styles.css", kb: 90, kind: "css", from: "index.html" },
      { file: "offers.css", kb: 30, kind: "css", from: "styles.css" },
      { file: "jquery.js", kb: 30, kind: "js", from: "index.html" },
      { file: "slider.js", kb: 25, kind: "js", from: "index.html" },
      { file: "analytics.js", kb: 20, kind: "js", from: "index.html" },
      { file: "hero.jpg", kb: 180, kind: "img", from: "index.html" },
    ],
  },
  {
    name: "B. One stylesheet and scripts deferred",
    files: [
      { file: "index.html", kb: 32, kind: "html" },
      { file: "styles.css", kb: 120, kind: "css", from: "index.html" },
      { file: "jquery.js", kb: 30, kind: "js", from: "index.html", load: "defer" },
      { file: "slider.js", kb: 25, kind: "js", from: "index.html", load: "defer" },
      { file: "analytics.js", kb: 20, kind: "js", from: "index.html", load: "async" },
      { file: "hero.jpg", kb: 180, kind: "img", from: "index.html" },
    ],
  },
  {
    name: "C. Small CSS inlined and the rest loaded later",
    files: [
      { file: "index.html", kb: 38, kind: "html" },
      { file: "styles.css", kb: 28, kind: "css", from: "index.html", media: "print then all" },
      { file: "jquery.js", kb: 30, kind: "js", from: "index.html", load: "defer" },
      { file: "slider.js", kb: 25, kind: "js", from: "index.html", load: "defer" },
      { file: "analytics.js", kb: 20, kind: "js", from: "index.html", load: "async" },
      { file: "hero.jpg", kb: 180, kind: "img", from: "index.html" },
    ],
  },
];

function whyCritical(f) {
  if (f.kind === "html") return "the page itself";
  if (f.kind === "css" && !f.media) return "render blocking stylesheet";
  if (f.kind === "js" && !f.load) return "parser blocking script";
  return null;
}

function analyse(files) {
  const byName = new Map(files.map((f) => [f.file, f]));
  const depth = (f) => (f.from ? depth(byName.get(f.from)) + 1 : 1);
  const critical = files.map((f) => ({ ...f, why: whyCritical(f), trips: depth(f) })).filter((f) => f.why);
  const kb = critical.reduce((sum, f) => sum + f.kb, 0);
  const trips = Math.max(...critical.map((f) => f.trips));
  const estimate = trips * RTT_MS + Math.round((kb / KB_PER_SECOND) * 1000);
  return { critical, kb, trips, estimate };
}

console.log(`Weak 4G model: ${RTT_MS} ms per round trip and ${KB_PER_SECOND} KB per second once the connection is open.`);
const summary = [];
for (const v of VERSIONS) {
  const { critical, kb, trips, estimate } = analyse(v.files);
  summary.push([v.name.slice(0, 2), critical.length, kb, trips, estimate]);
  console.log(`\n${v.name}`);
  for (const f of critical) console.log(`   ${f.file.padEnd(14)}${`${f.kb} KB`.padStart(7)}   trip ${f.trips}   ${f.why}`);
  const skipped = v.files.filter((f) => !whyCritical(f)).map((f) => f.file);
  console.log(`   not critical: ${skipped.join(" ")}`);
}

console.log(`\n${"version".padEnd(10)}${"files".padStart(6)}${"KB".padStart(6)}${"trips".padStart(7)}${"rough first paint".padStart(20)}`);
for (const [name, count, kb, trips, ms] of summary) {
  console.log(`${name.padEnd(10)}${String(count).padStart(6)}${String(kb).padStart(6)}${String(trips).padStart(7)}${`${ms} ms`.padStart(20)}`);
}
```

Save the file as critical_path.mjs and run `node critical_path.mjs` in a terminal.

```plaintext
Weak 4G model: 300 ms per round trip and 200 KB per second once the connection is open.

A. Sale page as shipped
   index.html      32 KB   trip 1   the page itself
   styles.css      90 KB   trip 2   render blocking stylesheet
   offers.css      30 KB   trip 3   render blocking stylesheet
   jquery.js       30 KB   trip 2   parser blocking script
   slider.js       25 KB   trip 2   parser blocking script
   analytics.js    20 KB   trip 2   parser blocking script
   not critical: hero.jpg

B. One stylesheet and scripts deferred
   index.html      32 KB   trip 1   the page itself
   styles.css     120 KB   trip 2   render blocking stylesheet
   not critical: jquery.js slider.js analytics.js hero.jpg

C. Small CSS inlined and the rest loaded later
   index.html      38 KB   trip 1   the page itself
   not critical: styles.css jquery.js slider.js analytics.js hero.jpg

version    files    KB  trips   rough first paint
A.             6   227      3             2035 ms
B.             2   152      2             1360 ms
C.             1    38      1              490 ms
```

Here is what each part of the code does.

1. **VERSIONS.** Three versions of the page. Each file has a size and a kind and the file that pulls it in.
2. **whyCritical.** Marks the HTML and blocking stylesheets and classic scripts as critical. Everything else is off the path.
3. **depth.** Follows the chain of who pulled in whom. A file found by the HTML is trip 2 and a file imported by that file is trip 3.
4. **analyse.** Adds up the critical files and bytes and the longest chain. Then it makes a rough first paint estimate.

![Version A as shipped has 6 files and 227 KB over 3 round trips with a rough first paint of 2035 ms. Version B with one stylesheet and scripts deferred has 2 files and 152 KB over 2 round trips and 1360 ms. Version C with small CSS inlined and the rest later has 1 file and 38 KB in 1 round trip and 490 ms](../images/critical-rendering-path/versions.png)

*Each version removes something from the path. None of them removes a feature.*

The estimate leaves out connection setup and server time so real numbers are higher. The order of the three versions holds anyway. Notice that the hero image is never critical in any version. It still matters for how fast the page feels. It just does not hold the first paint.

Try these changes yourself.

1. Make offers.css import a third file in version A and watch the trips go to four.
2. Remove the defer from slider.js in version C and see the file count rise again.
3. Change RTT_MS to 50 to mimic home fibre and compare how much the round trips matter now.

---

## 8. Common Mistakes

These mistakes keep the critical path longer than it needs to be.

- Optimising images first while blocking CSS and scripts hold the first paint.
- Chaining stylesheets so files are found one round trip at a time.
- Leaving classic scripts in the head that the first screen does not need.
- Shipping a large stylesheet when the first screen uses a small part of it.
- Forgetting the viewport meta tag so phones lay out a desktop width page.
- Hiding tappable elements with opacity zero and catching taps by accident.

---

## 9. Interview Questions

These questions check whether you can explain and shorten the path.

| Question | Short Answer |
|---|---|
| What is the critical rendering path? | The steps from HTML bytes to the first pixels. The browser builds the DOM and CSSOM and the render tree and then runs layout and paint. |
| What is a critical resource? | A file that can block the first paint. The HTML and blocking CSS and classic scripts. |
| What is left out of the render tree? | Nodes that are not drawn such as head and script tags and elements with display none. |
| What three numbers describe the path? | Critical resources and critical bytes and critical path length in round trips. |
| Is an image on the critical path? | No. The browser can paint before images arrive though images still affect largest contentful paint. |
| Why keep the first response near 14 KB? | A new connection can send only about that much in its first round trip. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- The path runs from DOM and CSSOM to render tree and layout and paint.
- Critical resources are the HTML and blocking CSS and classic scripts.
- The render tree holds only nodes that are drawn with their styles.
- Count critical resources and critical bytes and round trips.
- Use defer and async and media and inlining to move files off the path.
- Import chains and redirects add round trips one after another.

The next lesson **Reflow vs Repaint and Layout Thrashing** looks at what happens when the page changes after that first paint.
