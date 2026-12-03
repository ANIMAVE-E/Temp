# Source Maps

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/source-maps

Transpiling and minification turned your code into one dense line of short names. A report that says `t is undefined` at column 48213 tells you nothing. A source map is the file that walks that position back to your real code.

![The minified bundle is one long line of short names that points to its map file while the map lists sources and names and mappings and is read only by debugging tools](../images/source-maps/overview.png)

*The bundle runs for users and the map serves debugging tools.*

This lesson opens a map file and decodes its mappings by hand. We see how DevTools and error trackers use it. Then we pick a production setup and tune the build settings.

---

## 1. Understanding Source Map Terms

These words show up in every bundler config and tracker dashboard.

- **Generated file:** The bundle the browser runs such as app.min.js.
- **Original source:** The file you wrote before any tool touched it.
- **Segment:** One link from a spot in the generated file to a spot in a source.
- **VLQ:** Variable length quantity. A way to write small numbers as a few Base64 letters.
- **Symbolication:** Turning a minified stack trace into original files and names.
- **Debug ID:** A unique ID stamped into both the bundle and its map so they always match.

> 💡 **Think of It Like This**
> 
> Many Indian universities put a dummy number on each answer sheet before it goes for checking. The examiner sees only that code and never the roll number.
> 
> The exam cell keeps a locked register that turns each dummy number back into a real roll number. Results still reach the right student.
> 
> **The minified bundle is the coded sheet. The source map is the locked register and only trusted people should hold it.**

---

## 2. What Is Inside a Map File

A source map is a plain JSON file that sits next to the bundle.

```json
{
  "version": 3,
  "file": "app.min.js",
  "sources": ["src/price.js", "src/cart.js"],
  "names": ["addGst", "amount", "cartTotal", "cart"],
  "mappings": "AAAO,SAASA,EAAOC,GACrB,OAAOA,EAAO,WCAT,SAASC,EAAUC,GACxB,OAAOH,EAAOG,EAAK",
  "sourcesContent": ["export function addGst(amount) {...}", "import { addGst } ..."]
}
```

The `sources` list holds file paths and `names` holds the original identifiers. An optional `sourcesContent` field embeds the full original code so tools never fetch sources by path.

The bundle finds its map through a comment on its last line. A server can send the `SourceMap` response header instead and leave the file clean.

```plaintext
//# sourceMappingURL=app.min.js.map

SourceMap: /assets/app.min.js.map
```

---

## 3. Reading the Mappings String

The mappings string packs every link into a few letters.

Each `;` starts a new line of the generated file. Each `,` starts a new segment on that line. A segment holds one, four or five numbers written in Base64 VLQ.

![A segment holds the generated column then the source index then the original line and column and finally an optional name index](../images/source-maps/segment.png)

*Five numbers link one token back to its source.*

Every number is stored as a change from the previous segment so most values fit in one letter. Each Base64 letter carries five bits of value and a sixth bit says more letters follow. The lowest bit of the result is the sign. That is why `C` means 1 and `D` means minus 1.

---

## 4. How Tools Turn a Stack Trace Back

DevTools and error trackers follow the same short lookup.

![The tool takes the line and column from the error then finds the map and decodes that line and takes the last segment at or before the column to show the original file and line and name](../images/source-maps/lookup.png)

*The lookup finds the closest segment to the left.*

DevTools loads the map in the Sources panel and lets you set breakpoints in your real files. Trackers in the Sentry style do this on their servers. They receive the raw minified stack and rewrite every frame with the map you uploaded.

Stack traces count columns from 1 but maps count from 0.

---

## 5. Choosing a Production Setup

The real question is who should be able to read your source.

![No maps keep traces vague while hidden maps give readable traces only inside the tracker and public maps give readable traces to anyone along with your original code](../images/source-maps/choices.png)

*Hidden maps give you readable traces without publishing source.*

Public maps are easy but hand your code and comments to anyone curious. Hidden maps are the usual middle path. The build writes the map but leaves out the URL comment. A CI step uploads the maps to the tracker and then deletes them before deploy.

> **Golden Rule**
> 
> Golden Rule: Build maps for every production release. Decide who sees them but never ship blind.

---

## 6. Build Settings and Their Cost

Each bundler gives you a few switches.

| Tool | Setting | Result |
|---|---|---|
| webpack | `devtool: "source-map"` | Full map plus URL comment |
| webpack | `devtool: "hidden-source-map"` | Full map with no comment |
| webpack dev | `devtool: "eval-cheap-module-source-map"` | Fast rebuilds with line level detail |
| Vite | `build.sourcemap: true` | Map plus URL comment |
| Vite | `build.sourcemap: "hidden"` | Map with no comment |

Maps are not free. A full map is often two to four times the bundle size and adds real build time. Cheap modes skip column detail to stay fast in development.

Maps also come in chains. TypeScript and Babel and the minifier each make one. Every tool must merge the incoming map or the final map points at a middle step. Debug IDs fix the other weak spot. The bundler stamps one ID into the bundle and its map so the tracker never pairs a bundle with a map from another deploy.

---

## 7. A Real Story: The Bid That Failed Quietly

Kolar in Karnataka runs one of the largest tomato markets in the country. A local startup built a web app where traders bid on lots before the morning auction.

Founder Raghavendra Byregowda got angry calls when bids failed on some phones. Developer Shwetha Muniraju saw only `t is undefined` in the tracker.

> 💡 **Step by Step**
> 
> - Shwetha found that maps were turned off to save build time.
> - She set `build.sourcemap` to `"hidden"` in the Vite config.
> - Lead Bhavya Chikkanna added a CI step that uploads maps with debug IDs and deletes them.
> - The next crash showed `placeBid` in bidForm.tsx line 88 reading a missing lot price.
> - Shwetha fixed the null check and shipped it the same morning.

![The mandi bidding app moved from no production maps and vague minified errors to hidden maps in the tracker that showed placeBid in bidForm.tsx so fixes took about an hour](../images/source-maps/story.png)

*Hidden maps turned a guessing game into a one hour fix.*

---

## 8. Decoding a Map in Node

This script decodes VLQ by hand and maps a minified stack back to its sources. It needs Node.js 18 or newer and no packages.

```js
const BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

function decodeVlq(text) {
  const values = [];
  let value = 0;
  let shift = 0;
  for (const ch of text) {
    const digit = BASE64.indexOf(ch);
    value += (digit & 31) << shift;
    if (digit & 32) {
      shift += 5;
    } else {
      values.push(value & 1 ? -(value >>> 1) : value >>> 1);
      value = 0;
      shift = 0;
    }
  }
  return values;
}

const minified = "function a(t){return t.toFixed(2)}function b(n){return a(n.subtotal)}";

const map = {
  version: 3,
  file: "app.min.js",
  sources: ["src/price.js", "src/cart.js"],
  names: ["addGst", "amount", "cartTotal", "cart"],
  mappings: "AAAO,SAASA,EAAOC,GACrB,OAAOA,EAAO,WCAT,SAASC,EAAUC,GACxB,OAAOH,EAAOG,EAAK",
  sourcesContent: [
    "export function addGst(amount) {\n  return amount.toFixed(2);\n}",
    'import { addGst } from "./price.js";\nexport function cartTotal(cart) {\n  return addGst(cart.subtotal);\n}',
  ],
};

function parseMappings(mappings) {
  const lines = [];
  const state = [0, 0, 0, 0];
  mappings.split(";").forEach((line) => {
    let genCol = 0;
    const segments = [];
    for (const part of line.split(",").filter(Boolean)) {
      const v = decodeVlq(part);
      genCol += v[0];
      const seg = { genCol };
      if (v.length >= 4) {
        state[0] += v[1];
        state[1] += v[2];
        state[2] += v[3];
        Object.assign(seg, { source: state[0], line: state[1], col: state[2] });
      }
      if (v.length === 5) {
        state[3] += v[4];
        seg.name = state[3];
      }
      segments.push(seg);
    }
    lines.push(segments);
  });
  return lines;
}

const lines = parseMappings(map.mappings);

console.log("VLQ samples");
for (const s of ["A", "C", "D", "O", "rB", "WCAT"]) {
  console.log(`  ${s.padEnd(5)} -> [${decodeVlq(s).join(", ")}]`);
}

console.log("\nDecoded segments for line 1 of app.min.js");
console.log("  gen col | source        | line:col | name");
for (const seg of lines[0]) {
  const name = seg.name === undefined ? "" : map.names[seg.name];
  const token = minified.slice(seg.genCol).match(/^\w+/);
  console.log(`  ${String(seg.genCol).padStart(7)} | ${map.sources[seg.source].padEnd(13)} | ${`${seg.line + 1}:${seg.col + 1}`.padEnd(8)} | ${name || "-"}${token && name ? ` (was ${token[0]})` : ""}`);
}

function lookup(line, column) {
  const segments = lines[line - 1];
  let found = null;
  for (const seg of segments) {
    if (seg.genCol <= column - 1) found = seg;
    else break;
  }
  return found;
}

const stack = [
  "TypeError: Cannot read properties of undefined (reading 'toFixed')",
  "    at a (app.min.js:1:22)",
  "    at b (app.min.js:1:56)",
];

console.log("\nMinified stack");
for (const row of stack) console.log(`  ${row}`);

console.log("\nOriginal stack");
console.log(`  ${stack[0]}`);
for (const row of stack.slice(1)) {
  const [, fn, line, column] = row.match(/at (\w+) \(app\.min\.js:(\d+):(\d+)\)/);
  const seg = lookup(Number(line), Number(column));
  const fnSeg = lookup(Number(line), minified.indexOf(`function ${fn}(`) + 10);
  const file = map.sources[seg.source];
  const token = minified.slice(Number(column) - 1).match(/^\w+/)[0];
  const code = map.sourcesContent[seg.source].split("\n")[seg.line].trim();
  console.log(`    at ${map.names[fnSeg.name]} (${file}:${seg.line + 1}:${seg.col + 1})`);
  console.log(`       ${code}   minified ${token} was ${map.names[seg.name]}`);
}
```

Run it with `node sourcemap.mjs` after saving it as sourcemap.mjs.

```plaintext
VLQ samples
  A     -> [0]
  C     -> [1]
  D     -> [-1]
  O     -> [7]
  rB    -> [-21]
  WCAT  -> [11, 1, 0, -9]

Decoded segments for line 1 of app.min.js
  gen col | source        | line:col | name
        0 | src/price.js  | 1:8      | -
        9 | src/price.js  | 1:17     | addGst (was a)
       11 | src/price.js  | 1:24     | amount (was t)
       14 | src/price.js  | 2:3      | -
       21 | src/price.js  | 2:10     | amount (was t)
       23 | src/price.js  | 2:17     | -
       34 | src/cart.js   | 2:8      | -
       43 | src/cart.js   | 2:17     | cartTotal (was b)
       45 | src/cart.js   | 2:27     | cart (was n)
       48 | src/cart.js   | 3:3      | -
       55 | src/cart.js   | 3:10     | addGst (was a)
       57 | src/cart.js   | 3:17     | cart (was n)
       59 | src/cart.js   | 3:22     | -

Minified stack
  TypeError: Cannot read properties of undefined (reading 'toFixed')
      at a (app.min.js:1:22)
      at b (app.min.js:1:56)

Original stack
  TypeError: Cannot read properties of undefined (reading 'toFixed')
    at addGst (src/price.js:2:10)
       return amount.toFixed(2);   minified t was amount
    at cartTotal (src/cart.js:3:10)
       return addGst(cart.subtotal);   minified a was addGst
```

Each frame lands on the exact original line and the short `t` becomes `amount` again.

---

## 9. Common Mistakes

These cost teams hours of debugging.

- **Uploading maps from a different build.** Every frame points at the wrong line.
- **Public maps by accident.** Your full source sits on the CDN for anyone.
- **Breaking the chain.** One tool ignores the incoming map and traces stop at compiled code.
- **Turning maps off to speed up builds.** You save minutes and lose days later.

---

## 10. Interview Questions

These come up when the talk turns to production debugging.

| Question | Short Answer |
|---|---|
| What is a source map? | A JSON file that maps generated positions back to original code. |
| How does a bundle find its map? | The `sourceMappingURL` comment or the `SourceMap` header. |
| What is in one segment? | Generated column and source index and original line and column and an optional name. |
| Why VLQ and relative values? | Small numbers fit in one or two letters. |
| How do you hide source in production? | Hidden maps uploaded to the tracker and kept off the CDN. |
| What problem do debug IDs solve? | They pair a bundle with the exact map from the same build. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- A map has `version` and `sources` and `names` and `mappings`.
- `sourcesContent` embeds the original code when you need it.
- The URL comment or the `SourceMap` header links bundle to map.
- Mappings use `;` per line and `,` per segment with relative VLQ numbers.
- Tools pick the last segment at or before the column.
- Hidden maps plus tracker upload is the usual production choice.
- Maps cost size and build time and must survive each tool in the chain.
- Debug IDs keep each bundle paired with its own map.

The next lesson **Build Performance and Caching** wins back the build time that maps and other steps take.
