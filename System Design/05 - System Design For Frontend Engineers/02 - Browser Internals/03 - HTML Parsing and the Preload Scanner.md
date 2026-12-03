# HTML Parsing and the Preload Scanner

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/html-parsing-and-the-preload-scanner

The HTML of a page reaches the browser as a stream of bytes. The browser does not wait for the whole file. It reads from the top and builds the DOM as the bytes arrive. Most of the time this goes smoothly. Then the parser meets a classic script and has to stop until that script has downloaded and run. A second helper inside the browser keeps those pauses from wasting time. It is called the **preload scanner** and it reads ahead to start downloads early. Many slow pages are slow because they hide their most important files from it.

![The main parser builds the DOM in order and stops at a classic script and waits for it to download and run. Meanwhile the preload scanner reads ahead in the raw HTML and spots images and scripts and styles and starts their downloads early](../images/html-parsing-and-the-preload-scanner/overview.png)

*Two readers of the same HTML. One builds. One fetches ahead.*

This lesson walks through how HTML becomes a DOM and why scripts pause that work. It explains what the preload scanner can and cannot see. You will read how a saree store in Varanasi halved the time to its main photo by moving one image back into plain HTML. A JavaScript demo builds a tiny DOM and then times a page load with the scanner off and on.

---

## 1. Understanding HTML Parsing

These words come up whenever people talk about how HTML is read.

- **Character encoding:** The rule that turns bytes into letters. Almost every page today uses UTF-8.
- **Tokenizer:** The step that cuts the text into pieces such as a start tag or an end tag or a run of text.
- **Tree construction:** The step that turns tokens into elements and hangs them in the right place in the DOM.
- **Main parser:** The parser that builds the real DOM in document order. It runs on the main thread.
- **Preload scanner:** A lighter reader that skims the raw HTML ahead of the main parser and starts downloads. It builds no DOM and runs no scripts.
- **Late discovered file:** A file the browser learns about only after a script runs or a stylesheet is parsed.

> 💡 **Think of It Like This**
> 
> Think about a house going up in your lane. The mason builds strictly from the drawing. Wall by wall and in the order it is drawn. When the drawing says wait for the roof slab to cure he stops and waits.
> 
> A sharp helper does not sit idle with him. He flips ahead in the drawing and sees the window frames and the floor tiles and the doors. He calls the hardware shop and orders them now so they arrive before the mason needs them.
> 
> The helper can only order what is printed in the drawing. If the owner later phones the mason and asks for a skylight the helper never saw it coming. It gets ordered late and the house waits.
> 
> **The drawing is the HTML. The mason is the main parser and the slab wait is a classic script. The helper is the preload scanner. The skylight asked for on a phone call is a file that only JavaScript knows about.**

---

## 2. From Bytes to the DOM

The HTML standard describes parsing in a fixed set of stages. Every browser follows the same rules so the same markup gives the same tree everywhere.

![Bytes such as 3C 70 3E 48 69 become the characters of a p tag with Hi. The tokenizer turns those into a start tag p and the text Hi. They become a p element and a text node. In the DOM the p hangs under body with Hi inside](../images/html-parsing-and-the-preload-scanner/stages.png)

*Five stages from raw bytes to a tree.*

The first stage needs the right encoding. If the browser guesses wrong and finds the real one later it may have to throw its work away and start again. The standard asks you to declare the charset within the first 1024 bytes of the file. Sending it in the `Content-Type` response header is even safer.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Red Katan Silk Saree</title>
```

The parser is also very forgiving. Broken markup never stops the page. The standard spells out exactly how each mistake is repaired.

| What You Write | What the Parser Builds |
|---|---|
| A page with no html or head or body tags | All three elements anyway |
| A p tag that is never closed before the next p | Two sibling paragraphs |
| Table rows with no tbody | A tbody around the rows |
| A div end tag while a p is still open | The p is closed first and then the div |

Forgiving does not mean free. The DOM you get can differ from the markup you meant to write. That is a common source of layout surprises and of hydration errors later in this course.

---

## 3. Why Scripts Stop the Parser

A classic script without async or defer can change the very HTML the parser is reading. Old code still calls `document.write` to inject markup right where the script sits. Any script can also read or change the DOM built so far. So the parser cannot safely go on until the script has downloaded and run.

Every pause like this leaves the network idle unless someone else finds work for it. On a phone over 4G a single script in the head can hold the parser for a second or more. The lessons on render blocking CSS and on async and defer cover how to remove these pauses. This lesson is about the helper that makes them cheaper.

---

## 4. How the Preload Scanner Works

While the main parser is stuck the preload scanner skims the HTML that has already arrived. It looks only for tags that name a file and asks the network to fetch them right away. By the time the parser reaches those tags the files are often already downloaded.

- **Main Parser**: Reads every token in order and builds the real DOM. Runs scripts and waits for them. It is exact but it can be held up.
- **Preload Scanner**: Skims ahead for file names in tags and starts downloads. Builds nothing and runs nothing. It is fast but it only sees what is written in the markup.

Its blind spot is anything that is not a plain tag in the HTML.

![The scanner can see img tags with src or srcset and stylesheet links and script tags with a src and preload links in the head. It cannot see images added by JavaScript or lazy images that keep the address in data src or background images and fonts named inside CSS](../images/html-parsing-and-the-preload-scanner/sees.png)

*If the file name is not in the markup the scanner cannot fetch it.*

This blind spot hits hardest in apps rendered only on the client. Their HTML is often an empty root div and one script tag. The scanner finds that one script and no other file. Every image and font waits until the JavaScript downloads and runs and draws the page.

Two more traps sit close by. An image with `loading="lazy"` waits until layout shows that it is near the screen. That is right for photos far down a page and wrong for the main photo at the top. When a key file truly cannot live in the markup you can still name it for the scanner with a preload link.

```html
<link rel="preload" href="/img/festive-banner.jpg" as="image">
<link rel="preload" href="/fonts/brand.woff2" as="font" type="font/woff2" crossorigin>
```

Fonts need the `crossorigin` attribute even on your own host. Without it the preloaded copy does not match the real request and the font downloads twice. Resource hints get a full lesson in the Performance module.

> **Golden Rule**
> 
> Put every file the first screen needs in the HTML as a plain tag. The preload scanner can only fetch what it can read.

---

## 5. A Real Story: The Saree Photo That Came Last

Varanasi has been weaving silk for centuries. A family run store there sells handwoven Banarasi sarees online to buyers across India and abroad. Most buyers arrive on phones from Instagram and Google search.

Founder Aditya Pandey noticed that buyers on mobile left the product page far more often than buyers on laptops. Frontend developer Shruti Mishra ran the page through Lighthouse on a slow 4G profile. The largest element was the main saree photo and it took about 4.2 s to appear.

The waterfall in the DevTools Network panel told the story. The photo request started only after three scripts had finished. Its Initiator column pointed to the gallery script and not to the HTML. The gallery component wrote each photo address into a data src attribute and copied it into src after it started. The preload scanner never had a chance to see it.

> 💡 **Step by Step**
> 
> - She rendered the first saree photo on the server as a plain img tag with src and srcset.
> - She removed the lazy attribute from that first photo and kept it on every photo below it.
> - The festive banner was a background image inside the CSS. She preloaded it from the head.
> - She checked the waterfall again. The photo now started in the first group of requests with the HTML as its initiator.

![The first saree photo moved from being set by the gallery script from data src to a real img tag in the HTML. The lazy attribute moved from every photo to only the photos below the first. The festive banner moved from a CSS background to a preload in the head. The main photo on 4G went from about 4.2 s to about 2.1 s](../images/html-parsing-and-the-preload-scanner/story.png)

*No image got smaller. It was simply found sooner.*

The main photo now appeared in about 2.1 s on the same test. The gallery still worked as before for every other photo. Aditya saw fewer mobile buyers leaving the page within a week.

---

## 6. Build a Tiny DOM and Time the Scanner

This demo has two parts. First it tokenizes one line of HTML and builds a small tree with one of the real repair rules. Then it loads a product page with the scanner off and on and prints when each file starts and finishes.

The code needs Node.js 18 or newer and uses no packages.

```js
function tokenize(html) {
  const tokens = [];
  for (const m of html.matchAll(/<\/(\w+)>|<(\w+)([^>]*)>|([^<]+)/g)) {
    if (m[1]) tokens.push({ type: "end", name: m[1] });
    else if (m[2]) tokens.push({ type: "start", name: m[2], attrs: m[3].trim() });
    else tokens.push({ type: "text", text: m[4] });
  }
  return tokens;
}

function buildTree(tokens) {
  const root = { name: "body", children: [] };
  const stack = [root];
  for (const t of tokens) {
    if (t.type === "start") {
      if (t.name === "p" && stack.at(-1).name === "p") stack.pop();
      const node = { name: t.name, children: [] };
      stack.at(-1).children.push(node);
      stack.push(node);
    } else if (t.type === "end") {
      const at = stack.map((n) => n.name).lastIndexOf(t.name);
      if (at > 0) stack.length = at;
    } else {
      stack.at(-1).children.push({ name: `"${t.text}"`, children: [] });
    }
  }
  return root;
}

const printTree = (node, depth = 0) => {
  console.log(`   ${"  ".repeat(depth)}${node.name}`);
  for (const child of node.children) printTree(child, depth + 1);
};

const SNIPPET = `<div class="card"><h2>Katan Silk</h2><p>Handwoven<p>₹8,500</div>`;
const tokens = tokenize(SNIPPET);
console.log("1. Tokens from one line of HTML");
for (const t of tokens) {
  const detail = t.type === "text" ? `"${t.text}"` : `${t.name}${t.attrs ? ` ${t.attrs}` : ""}`;
  console.log(`   ${t.type.padEnd(6)}${detail}`);
}
console.log("\n   The tree built from them. The second p closed the first one");
printTree(buildTree(tokens));

const PAGE = `<html>
<head>
<link rel="stylesheet" href="/css/site.css">
<script src="/js/vendor.js"></script>
<script src="/js/app.js"></script>
</head>
<body>
<h1>Red Katan Silk Saree</h1>
<img src="/img/saree-front.jpg" alt="Front view">
<img data-src="/img/saree-pallu.jpg" class="lazy" alt="Pallu">
<script src="/js/reviews.js"></script>
<p>Handwoven in Varanasi</p>
</body>
</html>`;

const FETCH_MS = {
  "/css/site.css": 300,
  "/js/vendor.js": 600,
  "/js/app.js": 500,
  "/img/saree-front.jpg": 700,
  "/img/saree-pallu.jpg": 700,
  "/js/reviews.js": 400,
};
const RUN_MS = { "/js/vendor.js": 150, "/js/app.js": 100, "/js/reviews.js": 50 };
const PARSE_MS_PER_LINE = 5;

const scan = (markup) => [...markup.matchAll(/<(?:img|script)[^>]*\ssrc="([^"]+)"|<link rel="stylesheet" href="([^"]+)"/g)].map((m) => m[1] ?? m[2]);

function loadPage(useScanner) {
  const fetches = new Map();
  const start = (url, at, by) => {
    if (!fetches.has(url)) fetches.set(url, { at, done: at + FETCH_MS[url], by });
  };
  const lines = PAGE.split("\n");
  const styles = [];
  let t = 0;
  lines.forEach((line, i) => {
    t += PARSE_MS_PER_LINE;
    const [url] = scan(line);
    if (!url) return;
    start(url, t, "parser");
    if (url.endsWith(".css")) styles.push(url);
    if (!line.startsWith("<script")) return;
    if (useScanner) for (const ahead of scan(lines.slice(i + 1).join("\n"))) start(ahead, t, "scanner");
    const ready = Math.max(t, fetches.get(url).done, ...styles.map((s) => fetches.get(s).done));
    t = ready + RUN_MS[url];
  });
  start("/img/saree-pallu.jpg", t, "app.js");
  return { fetches, parsed: t };
}

for (const useScanner of [false, true]) {
  const { fetches, parsed } = loadPage(useScanner);
  console.log(`\n${useScanner ? "3" : "2"}. Product page with the preload scanner ${useScanner ? "on" : "off"}`);
  console.log(`   ${"file".padEnd(24)}${"found by".padEnd(10)}${"starts".padStart(8)}${"done".padStart(8)}`);
  for (const [url, f] of fetches) {
    console.log(`   ${url.padEnd(24)}${f.by.padEnd(10)}${`${f.at} ms`.padStart(8)}${`${f.done} ms`.padStart(8)}`);
  }
  console.log(`   parsing finished at ${parsed} ms and the front photo was ready at ${fetches.get("/img/saree-front.jpg").done} ms`);
}
```

Save the file as preload_scanner.mjs and run `node preload_scanner.mjs` in a terminal.

```plaintext
1. Tokens from one line of HTML
   start div class="card"
   start h2
   text  "Katan Silk"
   end   h2
   start p
   text  "Handwoven"
   start p
   text  "₹8,500"
   end   div

   The tree built from them. The second p closed the first one
   body
     div
       h2
         "Katan Silk"
       p
         "Handwoven"
       p
         "₹8,500"

2. Product page with the preload scanner off
   file                    found by    starts    done
   /css/site.css           parser       15 ms  315 ms
   /js/vendor.js           parser       20 ms  620 ms
   /js/app.js              parser      775 ms 1275 ms
   /img/saree-front.jpg    parser     1395 ms 2095 ms
   /js/reviews.js          parser     1405 ms 1805 ms
   /img/saree-pallu.jpg    app.js     1870 ms 2570 ms
   parsing finished at 1870 ms and the front photo was ready at 2095 ms

3. Product page with the preload scanner on
   file                    found by    starts    done
   /css/site.css           parser       15 ms  315 ms
   /js/vendor.js           parser       20 ms  620 ms
   /js/app.js              scanner      20 ms  520 ms
   /img/saree-front.jpg    scanner      20 ms  720 ms
   /js/reviews.js          scanner      20 ms  420 ms
   /img/saree-pallu.jpg    app.js      970 ms 1670 ms
   parsing finished at 970 ms and the front photo was ready at 720 ms
```

Here is what each part of the code does.

1. **tokenize.** Cuts HTML into start tags and end tags and text with one regular expression.
2. **buildTree.** Keeps a stack of open elements. A new p closes an open p and an end tag closes everything opened inside it.
3. **scan.** The pretend preload scanner. It finds src and stylesheet href values in markup and skips data src on purpose.
4. **loadPage.** Walks the page line by line. At every classic script it can run the scanner over the rest of the HTML and then waits for the script and any stylesheet above it.

![With the scanner off the main parser finds the front photo after two scripts and its download starts at 1395 ms and it is ready at 2095 ms. With the scanner on it is found at the first script and starts at 20 ms and is ready at 720 ms](../images/html-parsing-and-the-preload-scanner/timeline.png)

*The same files and the same network. Only the start time moved.*

Parsing also finishes sooner with the scanner on. The later scripts are already downloaded when the parser reaches them so it only waits for them to run. The pallu photo starts late in both runs because only app.js knows its address. That is the exact trap the Varanasi store fell into.

Try these changes yourself.

1. Change the pallu image to use src instead of data src and watch the scanner find it.
2. Give vendor.js a download time of 1500 ms and compare how much the scanner saves now.
3. Add a line with a preload link for the pallu image and extend scan so it reads preload links too.

---

## 7. Common Mistakes

These mistakes hide files from the preload scanner or slow the parser down.

- Setting the main image from JavaScript instead of writing it into the HTML.
- Putting lazy loading on the first image of the page.
- Using a CSS background for the hero image without a preload link.
- Shipping an empty root div so nothing but the bundle can be found early.
- Declaring the charset late or not at all.
- Preloading fonts without the crossorigin attribute.

---

## 8. Interview Questions

These questions check whether you can explain how HTML turns into a DOM.

| Question | Short Answer |
|---|---|
| What are the stages of HTML parsing? | Bytes become characters and then tokens and then nodes that are placed into the DOM tree. |
| Why does a classic script stop the parser? | It may write markup with document.write or change the DOM so the parser must wait for it to run. |
| What is the preload scanner? | A light parser that reads ahead in the raw HTML and starts downloads while the main parser is blocked. |
| What can the preload scanner not find? | Files named only in JavaScript or CSS such as injected images and background images and fonts. |
| Why is lazy loading the hero image a mistake? | Lazy images wait for layout so the most important image starts late. |
| How do you help the scanner find a late file? | Write it as a plain tag in the HTML or add a preload link in the head. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- The browser parses HTML as it streams in and builds the DOM step by step.
- Bytes become characters and tokens and nodes and then the DOM.
- The parser repairs broken markup by fixed rules from the standard.
- Classic scripts pause the parser because they can change what it reads.
- The preload scanner reads ahead and starts downloads for files named in tags.
- Files named only in JavaScript or CSS are found late unless you preload them.

The next lesson **CSSOM and Render Blocking CSS** follows the stylesheets the parser finds and shows why they hold back the first paint.
