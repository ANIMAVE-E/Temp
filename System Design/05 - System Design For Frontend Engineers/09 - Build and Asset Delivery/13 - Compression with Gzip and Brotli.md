# Compression with Gzip and Brotli

*System Design For Frontend Engineers › Build and Asset Delivery*

Source: https://algorithmxlr8.io/frontend-system-design/compression-with-gzip-and-brotli

Minification already removed spaces and shortened names. Compression is the next layer and it works on the bytes that travel over the network. The two stack because a minified file still repeats the same words again and again.

![Text files like JS and CSS and HTML and JSON are full of repeated patterns and shrink by 70 to 90 percent while media files are already packed and should be sent as they are](../images/compression-with-gzip-and-brotli/overview.png)

*Text compresses well and media does not.*

This lesson shows why text shrinks so much and how the browser and server agree on a format. We compare gzip and Brotli and look at dynamic and static compression. Then we cover what to skip and how to check it.

---

## 1. Understanding Compression Terms

These words show up in every response header you inspect.

- **Gzip:** The old format every browser and server supports.
- **Brotli:** A newer format from Google that usually gives smaller files for text.
- **Content negotiation:** The browser lists formats it can read and the server picks one.
- **Compression level:** A number that trades CPU time for a smaller file.
- **Pre compression:** Compressing files once at build time.
- **Transferred size:** The bytes that crossed the network after compression.

> 💡 **Think of It Like This**
> 
> Picture a munim in a Gondal wholesale shop writing his khata. He writes "Sugar 50 kg from Patel Traders" once.
> 
> On the next ten lines he just writes a ditto mark under it. The page holds the same facts with far less ink.
> 
> **Compression does the same. It writes a repeat once and then points back to it.**

---

## 2. Why Text Compresses So Well

Code and JSON repeat themselves all the time.

Any bundle has `function` and `return` and `className` hundreds of times. JSON repeats the same keys for every item in a list. Both gzip and Brotli start with an LZ77 step. It swaps a repeated run of bytes for a short pointer back to the first copy.

Then Huffman coding gives common symbols the shortest bit codes. Random data has no repeats and no common symbols. So it barely shrinks at all.

---

## 3. How the Browser and Server Agree

Each request lists formats and the server answers with one.

![The browser says it accepts br and gzip and the server sends the Brotli copy when it has one or the gzip copy otherwise and the browser expands it before use](../images/compression-with-gzip-and-brotli/negotiate.png)

*The request lists formats and the response names the one used.*

Every request carries `Accept-Encoding: gzip, deflate, br, zstd`. The server picks one and labels the reply with `Content-Encoding: br`. Then the browser expands it before parsing.

The server must also send `Vary: Accept-Encoding`. This tells every cache that the same URL has several stored versions. Without it a CDN may hand a Brotli file to an old client that cannot read it.

```plaintext
Content-Type: application/javascript
Content-Encoding: br
Vary: Accept-Encoding
```

---

## 4. Gzip vs Brotli vs Zstandard

Brotli wins on size for text and gzip wins on support.

| Point | Gzip | Brotli |
|---|---|---|
| Typical JS and CSS size | Baseline | 15 to 25 percent smaller |
| Built in dictionary | No | Yes with common web words |
| Browser rule | Works on HTTP and HTTPS | Only sent over HTTPS |
| Slowest level | Level 9 and still quick | Level 11 and quite slow |

Brotli ships with a dictionary of strings that appear on many websites. So even small files get a head start.

Zstandard is the newest option. Chrome and Firefox now accept `zstd`. It compresses fast at good ratios which suits dynamic responses. Keep Brotli and gzip as the main pair until support is wider.

---

## 5. Dynamic vs Static Compression

The level you choose depends on when the work happens.

![Dynamic compression runs on every request at a low level and fits HTML and API responses while static pre compression runs once in the build at max level and fits hashed JS and CSS](../images/compression-with-gzip-and-brotli/modes.png)

*Compress live at low levels and ahead of time at max levels.*

Dynamic compression happens on each request. Brotli 11 can take long enough to slow the reply. So servers use Brotli 4 to 6 or gzip 6 for HTML and API data.

Static files are different. A hashed bundle never changes so you can spend seconds on it once. Plugins for Vite and webpack write `app.4f1a.js.br` and `app.4f1a.js.gz` next to each file. Nginx with `brotli_static on` and `gzip_static on` serves them directly.

> **Golden Rule**
> 
> Golden Rule: Pre compress hashed assets at max level during the build. Use low levels only for responses made on the fly.

---

## 6. What Not to Compress

Some bytes cannot shrink any further.

![If a response is already a packed media format or smaller than about 1 KB send it without compression and otherwise compress it with Brotli or gzip as the browser asked](../images/compression-with-gzip-and-brotli/decide.png)

*Skip packed media and tiny replies.*

JPEG and PNG and WebP and AVIF are compressed by their own format. So are WOFF2 fonts and video. Running gzip over them wastes CPU and often adds a few bytes. SVG is text though so it should be compressed.

Tiny replies under about 1 KB rarely gain anything. The format header can make them larger. CDNs like Cloudflare and CloudFront compress text for you. Check their settings before adding your own layer.

---

## 7. A Real Story: The Saree Site That Felt Heavy

Tenali in Andhra Pradesh has many family run saree shops. A local startup sells their sarees online.

Founder Ramakrishna Gogineni heard that pages took nine seconds on village 3G. Developer Sravani Yarlagadda opened DevTools. The main bundle showed 900 KB in both the transferred and size columns.

> 💡 **Step by Step**
> 
> - Sravani ran `curl` with Brotli accepted and saw no `Content-Encoding` header.
> - She added a build plugin that wrote `.br` and `.gz` files at max level.
> - She turned on static serving in Nginx and added `Vary: Accept-Encoding`.
> - Lead Phani Kommineni removed a rule that gzipped every product photo.
> - He set the CDN to compress HTML and API data at a low level.

![The saree site moved from a raw 900 KB bundle and gzipped photos to a Brotli bundle near 190 KB and photos sent as is so the page loaded in under four seconds on 3G](../images/compression-with-gzip-and-brotli/story.png)

*Pre compression cut the bundle and freed the server.*

---

## 8. Measuring Gzip and Brotli in Node

This script builds a bundle and a JSON list and random bytes that stand in for a photo. It needs Node.js 18 or newer and no packages.

```js
import { gzipSync, brotliCompressSync, constants } from "node:zlib";

function seeded(seed) {
  let state = seed >>> 0;
  return () => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return state;
  };
}

const rand = seeded(42);
const letters = "abcdefghijklmnopqrstuvwxyz";
const word = (n) => Array.from({ length: n }, () => letters[(rand() >>> 24) % 26]).join("");

const parts = [];
for (let i = 0; i < 400; i++) {
  const fn = word(2);
  const key = word(3);
  parts.push(`function ${fn}${i}(e,t){const ${key}=e.${word(4)}||${rand() % 900};return t.createElement("div",{className:"${word(5)}",onClick:()=>e.onSelect(${key})},e.${word(3)});}`);
}
const bundle = parts.join("\n");

const cities = ["Tenali", "Guntur", "Vijayawada", "Ongole", "Eluru"];
const items = [];
for (let i = 0; i < 300; i++) {
  items.push({ id: 1000 + i, name: `Saree design ${word(4)}`, city: cities[rand() % cities.length], price: 1200 + (rand() % 4000), inStock: rand() % 3 !== 0 });
}
const json = JSON.stringify({ items });

const image = Buffer.alloc(40000);
for (let i = 0; i < image.length; i++) image[i] = rand() >>> 24;

const tiny = '{"ok":true,"count":3}';

const files = [
  ["bundle.js", Buffer.from(bundle)],
  ["products.json", Buffer.from(json)],
  ["photo.jpg (random)", image],
  ["ping.json (tiny)", Buffer.from(tiny)],
];

const brotli = (buf, quality) =>
  brotliCompressSync(buf, {
    params: {
      [constants.BROTLI_PARAM_QUALITY]: quality,
      [constants.BROTLI_PARAM_SIZE_HINT]: buf.length,
    },
  });

const pad = (v, n) => String(v).padStart(n);
const saving = (from, to) => `${(((from - to) / from) * 100).toFixed(1)}%`;

console.log("file                 original  gzip 9  br 11  gzip saves  br saves");
for (const [name, buf] of files) {
  const g = gzipSync(buf, { level: 9 }).length;
  const b = brotli(buf, 11).length;
  console.log(`${name.padEnd(20)} ${pad(buf.length, 8)} ${pad(g, 7)} ${pad(b, 6)} ${pad(saving(buf.length, g), 11)} ${pad(saving(buf.length, b), 9)}`);
}

console.log("");
console.log("bundle.js at each level");
const js = files[0][1];
for (const level of [1, 6, 9]) console.log(`  gzip ${level}    ${pad(gzipSync(js, { level }).length, 6)} bytes`);
for (const quality of [4, 11]) console.log(`  brotli ${pad(quality, 2)} ${pad(brotli(js, quality).length, 6)} bytes`);
```

Run it with `node compress.mjs` after saving it as compress.mjs.

```plaintext
file                 original  gzip 9  br 11  gzip saves  br saves
bundle.js               51039   10946   7738       78.6%     84.8%
products.json           25191    3440   2591       86.3%     89.7%
photo.jpg (random)      40000   40033  40004       -0.1%     -0.0%
ping.json (tiny)           21      41     25      -95.2%    -19.0%

bundle.js at each level
  gzip 1     11293 bytes
  gzip 6     10982 bytes
  gzip 9     10946 bytes
  brotli  4  10643 bytes
  brotli 11   7738 bytes
```

Brotli 11 beats gzip 9 by about a quarter on the bundle and the JSON. The random photo and the tiny reply both grow. Brotli 4 lands close to gzip which is why live servers use it.

In the browser open the Network panel and compare the transferred column with the resource size. You can also run this command.

```bash
curl -sI -H "Accept-Encoding: br, gzip" https://example.com/assets/app.4f1a.js
```

---

## 9. Common Mistakes

These slip into many deploys.

- **Forgetting `Vary: Accept-Encoding`.** A cache may serve the wrong format to a client.
- **Brotli 11 on live responses.** Each reply waits on heavy CPU work.
- **Compressing images and fonts.** The server works hard for zero gain.
- **Compressing twice.** The origin and the CDN both encode and the browser gets garbage.
- **Skipping minification because of compression.** The two stack and you need both.

---

## 10. Interview Questions

These come up when the talk turns to page weight.

| Question | Short Answer |
|---|---|
| Why does text compress well? | LZ77 replaces repeats and Huffman shortens common symbols. |
| How does the server pick a format? | It reads `Accept-Encoding` and replies with `Content-Encoding`. |
| Why send `Vary: Accept-Encoding`? | So caches keep one copy per format. |
| Why is Brotli smaller? | A built in web dictionary and better modeling. |
| Dynamic or static compression? | Low levels live and max levels at build time. |
| What should you never compress? | JPEG and WebP and AVIF and WOFF2 and video. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Text shrinks 70 to 90 percent because it repeats itself.
- The browser sends `Accept-Encoding` and the server answers with `Content-Encoding`.
- Always add `Vary: Accept-Encoding` for caches.
- Brotli is usually 15 to 25 percent smaller than gzip and needs HTTPS.
- Zstandard is arriving in browsers for fast dynamic compression.
- Pre compress hashed assets at max level during the build.
- Skip media formats and replies under about 1 KB.
- Compare transferred and resource size in DevTools or use `curl`.

The next lesson **Source Maps** shows how to read errors from this minified and compressed code.
