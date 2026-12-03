# Estimating Data Size and Payloads on the Client

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/estimating-data-size-and-payloads-on-the-client

A designer hands you a screen with a list of cards. Most developers start building at once. A frontend designer asks one more question first. How many bytes will this screen pull over the network and how much memory will it hold on the phone? A rough answer takes a minute and changes real decisions. It decides how many items to fetch and which fields to send and how big each image should be. You never need the exact number. You need the right size within a factor of two or three.

![Bytes per item times items per response gives the raw text payload. Compression shrinks the text. Images at display width are added on top. The total turns into time on the target phone](../images/estimating-data-size-and-payloads-on-the-client/overview.png)

*Five quick steps turn a list of fields into a load time.*

This lesson gives you the handful of numbers worth remembering and a fixed way to estimate any payload. It also explains why memory is a separate budget from bytes on the network. You will read how a news app in Bhubaneswar cut its home screen data to a small fraction of what it was. A JavaScript demo at the end measures a real JSON feed with gzip and Brotli and checks a whiteboard guess against it.

---

## 1. Understanding the Numbers

A few words make every size conversation easier.

- **Byte:** The basic unit of data size. One English letter or digit takes one byte in UTF-8 text.
- **KB and MB:** Roughly a thousand bytes and a million bytes. Some tools count 1,024 and some count 1,000. For an estimate the difference never matters.
- **Raw size:** How big a response is before compression.
- **Transfer size:** The bytes that actually cross the network after compression. The DevTools Network panel can show both sizes.
- **Compression:** Gzip and Brotli shrink text before it leaves the server. The browser unpacks it on arrival.
- **Decoded size:** The memory an image takes once the browser turns the file into pixels.
- **Back of the envelope estimate:** A rough calculation you can do on the whiteboard in under a minute.

> 💡 **Think of It Like This**
> 
> Think about packing one suitcase for ten days at your native place. Nobody measures every shirt. You know a folded shirt takes about one brick of space and a pair of shoes takes three. You count and in a minute you know whether the bag will close.
> 
> Vacuum bags help with the clothes. Squeeze the air out and a pile of shirts takes a third of the space. Shoes and a steel tiffin box do not shrink at all because they hold no air.
> 
> You also pack what you need on the first evening right on top. Nobody wants to empty the whole bag on a railway platform to find a toothbrush.
> 
> **Counting shirts is the estimate. Vacuum bags are gzip and Brotli. They shrink text a lot and do almost nothing for images that are already compressed. The things on top are the first screen of data and the rest can wait.**

---

## 2. Numbers Worth Remembering

You only need a few numbers. These cover most estimates in an interview and they are rough on purpose.

| Thing | Rough Size | Why It Matters |
|---|---|---|
| One English letter or digit | 1 byte | Most JSON keys and ids are plain English |
| One Odia or Tamil or Hindi character | 3 bytes in UTF-8 | Regional language text costs about three times more before compression |
| One English word with its space | About 6 bytes | A 30 word summary is close to 200 bytes |
| An ISO date and time string | About 25 bytes | Every item in a feed usually carries one |
| One image URL | 60 to 100 bytes | Cheap to send. The image behind it is not |
| A thumbnail about 320 px wide | 10 to 30 KB | Often larger than all the JSON on the screen |
| A photo straight from a phone camera | A few MB | Never belongs on a list screen |
| Gzip on JSON | Often a quarter of the raw size | Repeated keys and words squeeze well |

Two of these rows surprise people the most. Text in Indian scripts is three times heavier than English before compression. A single thumbnail can outweigh the entire JSON response for a screen.

---

## 3. Estimating a Payload Step by Step

Estimate in the same order every time and say each step out loud. The interviewer can follow your thinking and correct an assumption early.

1. List only the fields the screen actually shows.
2. Give each field a rough byte count including its key name.
3. Multiply by the number of items in one response.
4. Shrink the text by the compression you expect.
5. Add the images at the size they are displayed. They do not shrink further.
6. Turn bytes into time with your target profile. Time is one round trip plus size divided by bandwidth.

Here is what that looks like on a whiteboard for a news feed card.

```plaintext
Feed card (one item)
  id             20 bytes
  title          75 bytes   about 9 words
  summary       210 bytes   about 30 words
  category       20 bytes
  publishedAt    40 bytes
  thumbnail      65 bytes   one URL
  total        ≈ 430 bytes

20 cards       ≈ 8.6 KB raw   ≈ 2 KB with gzip
6 thumbnails   ≈ 6 × 18 KB  =  108 KB
Weak 4G        0.3 s + 110 KB ÷ 150 KB/s  ≈  1 s
```

This math takes less than a minute and it already tells a story. Once trimmed and compressed the JSON is tiny. Images carry nearly all the weight.

![Twenty cards as JSON with gzip come to about 2 KB. Six thumbnails at 320 px wide come to about 108 KB. Six full photos at 1600 px wide come to about 1 MB](../images/estimating-data-size-and-payloads-on-the-client/first-screen.png)

*Trimmed JSON is tiny. Images decide most of the bytes.*

This pattern repeats on most screens. Once the JSON is lean it is rarely the problem. Images and JavaScript bundles usually are.

---

## 4. Memory Is a Separate Budget

Bytes on the network are only half the cost. Once data arrives it lives in the phone's memory and a budget phone has very little to spare.

- **Images:** A decoded image takes about width × height × 4 bytes. Each pixel stores red and green and blue and transparency.
- **Parsed data:** JSON turns into JavaScript objects and strings. The copy in memory is usually larger than the text that arrived.
- **DOM nodes:** Each card may create 20 or 30 elements. A list of 1,000 cards means tens of thousands of nodes and every layout gets slower.
- **Caches:** A cache with no limit keeps growing for as long as the tab stays open.

Images are the biggest surprise. The file size tells you nothing about the memory size.

![A full photo file of about 180 KB decodes to 1600 by 900 pixels and takes about 5.8 MB of memory. A thumbnail file of about 18 KB decodes to 320 by 180 pixels and takes about 0.23 MB](../images/estimating-data-size-and-payloads-on-the-client/memory.png)

*A small file can still be a big image in memory.*

So size every image for the slot it fills. A slot 320 px wide needs a 320 px image and a 640 px version for sharp screens. Anything larger costs data on the way in and memory once it lands.

---

## 5. How Estimates Change the Design

An estimate only matters if it changes a decision. This table shows how the numbers turn into choices.

| What the Estimate Shows | Design Decision |
|---|---|
| A list response over 100 KB | Page it at about 20 items and fetch more on scroll |
| Most bytes sit in detail fields | Send small cards in the list and the full item from a detail call |
| Text responses travel raw | Turn on gzip or Brotli at the server or the CDN |
| Images outweigh the JSON fifty times | Serve thumbnails at display width and load them as they scroll into view |
| Users read in an Indian script | Estimate with real text and not English test data |
| A cache keeps growing | Cap it to a fixed number such as the last 50 items |

In an interview the numbers also make your answer sound grounded. Compare these two ways of answering the same question.

- **Without Numbers**: We should paginate the feed because it might be big. We could also compress it. Images should probably be smaller.
- **With Numbers**: One card is about 430 bytes so 20 cards are under 10 KB raw and about 2 KB compressed. Six thumbnails are about 108 KB. So the images are where I will spend my effort.

> **Golden Rule**
> 
> Estimate before you optimise. A one minute calculation shows which bytes matter and which ones are not worth your time.

---

## 6. A Real Story: The News App That Ate the Data Pack

Bhubaneswar is the capital of Odisha. An Odia news startup there runs a web app that most readers open from a home screen shortcut. Many of them live in small towns across the state and read on budget phones with daily data packs.

The home feed had been built quickly. One response carried fifty full articles with the whole story text and the author's bio and the tags. The test data was English so the response looked modest. Real stories were in Odia and every letter took three bytes. The feed came to about 780 KB and the server sent it with no compression at all.

Images were worse. Every card showed the full 1600 px photo squeezed into a slot 360 px wide. All fifty photos started downloading the moment the page opened. Readers wrote in that the app was the biggest data user on their phones. The home screen took more than ten seconds to fill on weak 4G. On 2 GB phones the tab often reloaded during a long scroll.

Editor in chief Debasish Panda asked frontend developer Subhashree Mohanty to fix it before the state election results week. She did not start with code. She started with a marker and the whiteboard.

> 💡 **Step by Step**
> 
> - She wrote out one feed card field by field. The screen showed six fields while the response sent eleven including the full story text.
> - The feed now returns 20 cards with six fields each. Story text and the author bio moved to the article call.
> - Backend developer Prakash Nayak found why JSON was never compressed. Their nginx server compressed HTML by default but JSON only when listed in gzip_types. One line fixed it.
> - Every photo now has versions 320 px and 640 px wide. Each card picks one with srcset to match the screen.
> - Images below the first screen load only as the reader scrolls near them.
> - She added two budgets to the release checklist. The feed stays under 10 KB compressed and the first screen stays under 200 KB in total.

![The feed response went from 50 full articles at 780 KB raw to 20 cards at about 6 KB gzipped. Photos on open went from 50 full photos at about 9 MB to 6 thumbnails at about 110 KB. Memory per photo went from about 5.8 MB to under 1 MB](../images/estimating-data-size-and-payloads-on-the-client/story.png)

*Every number moved by a large factor and no feature was removed.*

On the team's 2 GB test phone the home screen now filled in about two seconds on weak 4G. One open of the app used about 150 KB instead of nearly 10 MB. Reloads during scrolling stopped. The bytes had simply been going to places no reader could see.

---

## 7. Measure a Payload in JavaScript

This demo builds a fake news feed and measures it the way the network would carry it. It also checks the whiteboard guess for one card against the real number.

The code needs Node.js 18 or newer and uses no packages. Gzip and Brotli come from the zlib module that ships with Node.

```js
import { brotliCompressSync, gzipSync } from "node:zlib";

const WORDS = ["city", "rain", "farmers", "council", "market", "river", "school", "budget", "festival", "temple", "road", "power", "water", "police", "court", "hospital", "students", "exam", "cricket", "team", "minister", "village", "district", "price", "rice", "fish", "bridge", "bus", "train", "flood", "cyclone", "coast", "port", "new", "plan", "report", "local", "week", "morning", "officials", "said", "after", "before", "will", "open", "close", "start", "late", "early", "crowd"];
const CATEGORIES = ["State", "City", "Sports", "Business", "Weather", "Education"];

let seed = 42;
const next = () => (seed = (Math.imul(seed, 1103515245) + 12345) >>> 0) >>> 16;
const pick = (list) => list[next() % list.length];
const words = (n) => Array.from({ length: n }, () => pick(WORDS)).join(" ");

const article = (i) => ({
  id: `art_${10400 + i}`,
  title: words(9),
  summary: words(30),
  body: words(700),
  author: { id: `au_${i % 4}`, name: "City Desk", bio: words(40) },
  category: pick(CATEGORIES),
  publishedAt: new Date(Date.UTC(2026, 10, 4, 5, i * 7)).toISOString(),
  thumbnail: `https://img.example.com/art_${10400 + i}/thumb-320.webp`,
  photo: `https://img.example.com/art_${10400 + i}/full-1600.jpg`,
  tags: [pick(WORDS), pick(WORDS), pick(WORDS)],
  views: next() % 90000,
});

const toCard = (a) => ({ id: a.id, title: a.title, summary: a.summary, category: a.category, publishedAt: a.publishedAt, thumbnail: a.thumbnail });

const bytes = (text) => Buffer.byteLength(text, "utf8");
const kb = (n) => `${(n / 1024).toFixed(1)} KB`;
const measure = (value) => {
  const text = JSON.stringify(value);
  return { raw: bytes(text), gzip: gzipSync(text).length, brotli: brotliCompressSync(text).length };
};

console.log("1. Characters are not bytes");
for (const word of ["Bhubaneswar", "ଭୁବନେଶ୍ୱର"]) {
  console.log(`  ${word.padEnd(12)} ${String([...word].length).padStart(2)} characters  ${String(bytes(word)).padStart(2)} bytes`);
}

const articles = Array.from({ length: 50 }, (_, i) => article(i));
const cards = articles.slice(0, 20).map(toCard);

const GUESS = { id: 20, title: 75, summary: 210, category: 20, publishedAt: 40, thumbnail: 65 };
const guess = Object.values(GUESS).reduce((sum, n) => sum + n, 0);
console.log("\n2. Guess first and then measure");
console.log(`  guess     ${guess} bytes per card   ${kb(guess * 20)} for 20 cards`);
console.log(`  measured  ${Math.round(measure(cards).raw / 20)} bytes per card   ${kb(measure(cards).raw)} for 20 cards`);

console.log("\n3. What the feed sends");
console.log(`  ${"response".padEnd(18)}${"raw".padStart(10)}${"gzip".padStart(10)}${"brotli".padStart(10)}`);
const full = measure(articles);
const small = measure(cards);
for (const [name, m] of [["50 full articles", full], ["20 cards", small]]) {
  console.log(`  ${name.padEnd(18)}${kb(m.raw).padStart(10)}${kb(m.gzip).padStart(10)}${kb(m.brotli).padStart(10)}`);
}

const PHONE = { kbPerSec: 150, rttMs: 300 };
const time = (n) => `${((PHONE.rttMs + (n / 1024 / PHONE.kbPerSec) * 1000) / 1000).toFixed(1)} s`;
console.log(`\n4. Time on weak 4G (${PHONE.kbPerSec} KB per second and ${PHONE.rttMs} ms round trip)`);
for (const [name, n] of [
  ["50 full articles raw", full.raw],
  ["20 cards with gzip", small.gzip],
  ["6 thumbnails of 18 KB", 6 * 18 * 1024],
  ["6 full photos of 180 KB", 6 * 180 * 1024],
]) console.log(`  ${name.padEnd(26)}${time(n).padStart(7)}`);

console.log("\n5. File size is not memory size");
for (const [name, w, h] of [["thumbnail 320 x 180", 320, 180], ["full photo 1600 x 900", 1600, 900]]) {
  console.log(`  ${name.padEnd(24)}${(w * h * 4 / 1e6).toFixed(2)} MB once decoded`);
}
```

Save the file as payload_size.mjs and run `node payload_size.mjs` in a terminal.

```plaintext
1. Characters are not bytes
  Bhubaneswar  11 characters  11 bytes
  ଭୁବନେଶ୍ୱର     9 characters  27 bytes

2. Guess first and then measure
  guess     430 bytes per card   8.4 KB for 20 cards
  measured  415 bytes per card   8.1 KB for 20 cards

3. What the feed sends
  response                 raw      gzip    brotli
  50 full articles    260.4 KB   51.0 KB   45.0 KB
  20 cards              8.1 KB    2.0 KB    1.6 KB

4. Time on weak 4G (150 KB per second and 300 ms round trip)
  50 full articles raw        2.0 s
  20 cards with gzip          0.3 s
  6 thumbnails of 18 KB       1.0 s
  6 full photos of 180 KB     7.5 s

5. File size is not memory size
  thumbnail 320 x 180     0.23 MB once decoded
  full photo 1600 x 900   5.76 MB once decoded
```

Here is what each part of the code does.

1. **WORDS and next.** A word list and a fixed seed so the fake text is the same on every run.
2. **article and toCard.** A full article with eleven fields and the six field card that the feed needs.
3. **measure.** Counts the raw bytes of the JSON and its size after gzip and Brotli.
4. **time.** Adds the round trip to the download time on the weak 4G profile.
5. **The last block.** Width times height times four bytes for each decoded image.

The guess of 430 bytes per card landed within 4 percent of the measured 415. That is the whole point of estimating. Fifty full articles came to 260 KB raw and about 51 KB with gzip. Twenty cards came to just 2 KB. Six full photos took 7.5 s on weak 4G while six thumbnails took 1 s. Exact byte counts can differ a little between Node versions.

Try these changes yourself to build your feel for sizes.

1. Add the body field to toCard and watch the card size jump before you rerun the guess.
2. Raise the summary to 60 words and write your guess down before you run the code.
3. Change the thumbnail size to 640 by 360 and check how much memory it needs once decoded.

---

## 8. Common Mistakes

These mistakes make screens heavy without anyone noticing until users complain.

- Testing with English placeholder text when users read in another script.
- Sending every field of an item to a list that shows five of them.
- Serving one large photo for every slot on every screen.
- Assuming compression is on without checking the response headers.
- Counting only bytes on the network and forgetting decoded image memory.
- Chasing exact numbers in an interview when a rough one leads to the same decision.

---

## 9. Interview Questions

These questions check whether you can put rough numbers on a screen.

| Question | Short Answer |
|---|---|
| How do you estimate a list payload? | Multiply the size of one item by the items per response. Then apply compression and add images at display size. |
| How many bytes does an Odia or Tamil character take? | Three bytes in UTF-8 against one for an English letter. |
| What is the difference between raw size and transfer size? | Raw size is before compression. Transfer size is what crosses the network. |
| Why does gzip barely help images? | JPEG and WebP files are already compressed so little is left to squeeze. |
| How much memory does a decoded image take? | About width × height × 4 bytes no matter how small the file is. |
| How do you turn bytes into time? | Add one round trip to the size divided by the bandwidth of the target profile. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Estimate payloads in under a minute and aim for the right size and not the exact one.
- Multiply one item by the item count to get raw text. Compression shrinks it to about a quarter.
- Indian script text costs three bytes per character before compression.
- Images usually outweigh the JSON and gzip does not shrink them.
- A decoded image needs four bytes of memory for every pixel.
- Every estimate should end in a decision about fields or pages or image sizes.

The next lesson **Thinking in Trade Offs on the Frontend** shows how to weigh choices like these against each other and explain why you picked one.
