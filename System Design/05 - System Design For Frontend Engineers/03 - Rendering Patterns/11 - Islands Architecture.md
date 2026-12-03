# Islands Architecture

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/islands-architecture

Most pages on the web are mainly for reading. A blog post or a docs page or a news story is text and images with a handful of things that respond to taps. Yet many sites ship such pages as one JavaScript app and hydrate every paragraph. **Islands architecture** flips the starting point. The server renders the whole page to HTML and sends no JavaScript for it. Only the interactive widgets become **islands**. Each island loads its own small script and hydrates on its own while the rest of the page stays plain HTML.

![An essay page where the menu and essay text and related essays and footer are plain HTML. A search island wakes on load. An audio island and a comments island wake when they are seen](../images/islands-architecture/overview.png)

*A sea of plain HTML with a few interactive islands.*

This lesson explains what an island is and how it differs from one big app. It shows how islands get loaded and how they share state without sharing a tree. You will read how a literature magazine in Prayagraj cut the JavaScript on its essay pages by close to nine tenths. A demo then compares one app with islands on the same page and shows what happens when one widget crashes.

---

## 1. Understanding Islands Architecture

These terms come up in every discussion of islands.

- **Island:** One interactive widget on an otherwise static page. It has its own root and its own script and hydrates by itself.
- **Static HTML:** Everything that is not an island. It is rendered on the server or at build time and ships no JavaScript.
- **Client directive:** A marker on a component that turns it into an island and says when it should wake up.
- **Island loader:** A tiny script that watches each island's trigger and loads its code at the right moment.
- **Serializable props:** Data that can be written into the HTML as text so the island can read it in the browser. Functions do not qualify.
- **Shared store:** A small piece of state outside every island that several islands can read and change.

> 💡 **Think of It Like This**
> 
> Think about the roads of a city. Most of what a driver sees is painted or printed. Lane markings and zebra crossings and sign boards need no power and never break down.
> 
> Only a few busy junctions have live traffic signals. Each signal has its own controller box and its own timer. The city does not run one giant computer that must start before any road can be used. When one signal fails the policeman takes over at that junction and the rest of the city keeps moving.
> 
> **The painted roads and sign boards are the static HTML. Each traffic signal is an island with its own script. A busy junction that gets its signal first is an island that wakes on load. One giant computer for every road is a page that hydrates as one app. A broken signal that leaves the rest of the city alone is an island that crashes without taking the page down.**

---

## 2. Islands Compared With One Big App

The term was coined at Etsy in 2019. Jason Miller who created Preact wrote the idea up in 2020 and it spread from there. The core shift is in what a component does when you say nothing.

![In one app a component ships code and hydrates by default while in islands it is plain HTML with no code. One app hydrates one tree and islands hydrate one by one. One app shares state through props and context while islands need a small shared store. A crash in one app can take down the whole tree while an island breaks alone](../images/islands-architecture/compare.png)

*One app makes everything interactive unless you opt out. Islands make everything static unless you opt in.*

The last lesson showed how streaming sends HTML sooner. Islands attack a different cost. They decide how much JavaScript the page needs at all.

| Effect | Why It Happens |
|---|---|
| Less JavaScript | Static parts never ship their component code or their data as JSON |
| Shorter main thread tasks | Each island hydrates in its own small task |
| Faster first tap | The widget that matters can wake first without waiting for the rest |
| Contained failures | An island that throws breaks only its own root |
| Mix of frameworks | Each island can bring its own UI library though each one adds its runtime |

---

## 3. How an Island Gets Built and Loaded

Astro is the best known islands framework. Every component renders to HTML on the server and ships nothing to the browser unless it carries a client directive.

```html
---
import Layout from "../layouts/Layout.astro";
import SearchBox from "../components/SearchBox.jsx";
import AudioPlayer from "../components/AudioPlayer.jsx";
import Comments from "../components/Comments.jsx";
import PoetBio from "../components/PoetBio.astro";
const essay = await getEssay(Astro.params.slug);
---
<Layout title={essay.title}>
  <SearchBox client:load />
  <article set:html={essay.html} />
  <AudioPlayer client:visible src={essay.audioUrl} />
  <PoetBio poet={essay.poet} />
  <Comments client:visible essayId={essay.id} />
</Layout>
```

The article and the poet bio have no directive so they arrive as plain HTML. The other three become islands. Astro also offers `client:idle` and `client:media` for a media query and `client:only` for a widget that skips server rendering. Here is roughly what happens in the browser.

1. The server renders every component to HTML.
2. Around each island it writes a wrapper element that names the island's script and holds its props as text and its trigger.
3. A tiny loader script watches those triggers.
4. When a trigger fires the loader imports that island's code and hydrates only that wrapper.

![The server sends HTML with island markers. A tiny loader watches each trigger. If an island's trigger has not fired it stays plain HTML. Once it fires only that island's code is imported and only that element is hydrated](../images/islands-architecture/loader.png)

*Each island wakes alone and touches nothing else on the page.*

Here is a simplified view of one wrapper. The real attribute names in Astro are a little different.

```html
<astro-island component-url="/_astro/Comments.js" client="visible" props='{"essayId":"e_812"}'>
  <section class="comments">
    <h2>14 comments</h2>
  </section>
</astro-island>
```

Deno's Fresh framework uses the same idea. Any component placed in its islands folder ships to the browser and everything else stays on the server.

---

## 4. How Islands Talk to Each Other

Islands are separate roots. Props and context cannot flow from one island to another because there is no shared tree above them.

| Need | Approach | Example |
|---|---|---|
| Two islands show the same value | A small shared store | A Save button and the saved count in the header |
| State must survive a reload or a shared link | The URL | The active tab or a search filter |
| One island tells others that something happened | A custom DOM event | The audio player announces that playback started |

Astro's own docs suggest Nano Stores for the first need. The store lives in a plain module that both islands import.

```js
import { atom } from "nanostores";
import { useStore } from "@nanostores/react";

export const savedEssays = atom([]);

export function SaveButton({ essayId }) {
  const saved = useStore(savedEssays);
  const isSaved = saved.includes(essayId);
  const toggle = () => savedEssays.set(isSaved ? saved.filter((id) => id !== essayId) : [...saved, essayId]);
  return <button onClick={toggle}>{isSaved ? "Saved" : "Save for later"}</button>;
}

export function SavedCount() {
  return <a href="/saved">Saved ({useStore(savedEssays).length})</a>;
}
```

Props passed to an island must survive being written into the HTML as text. Numbers and strings and plain objects are fine. A callback function is not. Static content can still go inside an island as children because it is rendered on the server first.

---

## 5. When Islands Fit and When They Do Not

Islands shine when most of the page is for reading and a few parts respond to the user.

- **Good Fit**: Blogs and docs and news sites and marketing pages and many product pages. Most of the screen is content and only a few widgets need code.
- **Poor Fit**: Dashboards and editors and chat apps. Nearly everything on screen is interactive and shares state so you end up with one huge island anyway.

Moving between pages is usually a normal page load. That keeps each page light but any state inside an island resets unless you keep it in the URL or in storage. A site can mix both styles too. The public pages can use islands while a logged in area runs as a single page app.

> **Golden Rule**
> 
> Start every page as plain HTML and turn a widget into an island only when it truly needs code. Give each island the latest trigger that still feels instant to the user.

---

## 6. A Real Story: The Poetry Magazine That Shipped Every Paragraph

Prayagraj has a long history with Hindi literature and many well known poets and writers lived there. A small online magazine in the city publishes essays and poems with audio recordings of poets reading their work. Most readers are older people who open essays from WhatsApp groups on budget phones.

The site was built with a static site generator that rendered every page to HTML and then hydrated the whole page as a React app. An essay page shipped about 380 KB of JavaScript. Typing in the search box felt stuck for the first few seconds. Editor Anupam Tripathi also had a stranger complaint. On some essays with no comments the entire page went blank a moment after it appeared. A bug in the comments widget threw an error and with no error boundary React removed the whole tree.

Frontend developer Garima Shukla moved the site to Astro. Her first attempt wrapped the whole essay layout in one React component with `client:load` out of habit. Nothing improved because it was still one big app.

> 💡 **Step by Step**
> 
> - She listed what a reader could actually touch. That meant the search box and font size buttons and a Save button with its count in the header and the audio player and the comments.
> - She rendered the essay text and the poet bio and related essays and the footer as plain HTML with no directive.
> - She hydrated the search box and font buttons on load and the audio player and comments only when they came into view.
> - She passed each island only the ids it needed instead of the whole essay as JSON.
> - She put the Save button and the saved count in the header on one small shared store.
> - She fixed the comments bug and added an error boundary inside that island anyway.

![JavaScript on an essay page fell from about 380 KB to about 45 KB. Hydration went from every paragraph and the footer to a handful of small islands. The search box worked after about 1.3 s instead of about 4 s on a budget phone. A comments error used to blank the whole page and now only the comments stop working](../images/islands-architecture/story.png)

*The essay text never needed JavaScript. Now it ships none.*

Most readers never scroll down to the comments. For them the comments code is never downloaded at all.

---

## 7. Compare One App With Islands in Code

This demo models a smaller essay page on a budget phone. Each part has code size and props size and hydration work. It hydrates the page as one app and then as islands with their triggers. It also shows what a crash in the comments widget does each time.

The code needs Node.js 18 or newer and uses no packages.

```js
const NET = { rttMs: 160, kbPerMs: 0.2 };
const CPU_MS_PER_KB = 1.4;
const RUNTIME_KB = 45;
const HTML_PAINTED = 700;
const FIRES_AT = { load: HTML_PAINTED, idle: 1800, "seen:audio": 2600, "seen:comments": 9000 };

const PARTS = [
  { name: "search box", codeKb: 14, propsKb: 0, workMs: 25, island: "load" },
  { name: "font size buttons", codeKb: 3, propsKb: 0, workMs: 5, island: "load" },
  { name: "poem text", codeKb: 6, propsKb: 16, workMs: 140, island: null },
  { name: "audio player", codeKb: 22, propsKb: 1, workMs: 30, island: "seen:audio" },
  { name: "poet bio", codeKb: 4, propsKb: 3, workMs: 35, island: null },
  { name: "related essays", codeKb: 8, propsKb: 4, workMs: 60, island: null },
  { name: "newsletter form", codeKb: 6, propsKb: 0, workMs: 10, island: "idle" },
  { name: "comments", codeKb: 28, propsKb: 6, workMs: 90, island: "seen:comments", throws: true },
  { name: "footer", codeKb: 4, propsKb: 1, workMs: 15, island: null },
];

function hydrate(startAt, parts, withRuntime) {
  const kb = parts.reduce((n, p) => n + p.codeKb + p.propsKb, withRuntime ? RUNTIME_KB : 0);
  const arrived = Math.round(startAt + NET.rttMs + kb / NET.kbPerMs);
  const taskMs = Math.round(kb * CPU_MS_PER_KB + parts.reduce((n, p) => n + p.workMs, 0));
  return { kb, taskMs, readyAt: arrived + taskMs, crashed: parts.some((p) => p.throws) };
}

function report(rows, searchReady, crashNote) {
  const kb = rows.reduce((n, r) => n + r.kb, 0);
  const work = rows.reduce((n, r) => n + r.taskMs, 0);
  const longest = Math.max(...rows.map((r) => r.taskMs));
  console.log(`   search box works at ${searchReady} ms`);
  console.log(`   JavaScript at load ${rows[0].kb} KB  in total ${kb} KB  main thread ${work} ms  longest task ${longest} ms`);
  console.log(`   if comments throw while hydrating: ${crashNote}\n`);
}

function oneApp() {
  console.log("A. The whole page hydrates as one app");
  const row = hydrate(HTML_PAINTED, PARTS, true);
  console.log(`   load      all ${PARTS.length} parts with runtime and page data  ${row.kb} KB  ready at ${row.readyAt} ms  task ${row.taskMs} ms`);
  report([row], row.readyAt, "no error boundary so React unmounts the tree and the whole page goes blank");
}

function islands() {
  console.log("B. Islands with static HTML everywhere else");
  const groups = new Map();
  for (const part of PARTS.filter((p) => p.island)) groups.set(part.island, [...(groups.get(part.island) ?? []), part]);
  const order = [...groups.keys()].sort((a, b) => FIRES_AT[a] - FIRES_AT[b]);
  const rows = [];
  let busyUntil = HTML_PAINTED;
  let searchReady = null;
  for (const trigger of order) {
    const parts = groups.get(trigger);
    const row = hydrate(Math.max(FIRES_AT[trigger], busyUntil), parts, rows.length === 0);
    busyUntil = row.readyAt;
    rows.push(row);
    if (parts.some((p) => p.name === "search box")) searchReady = row.readyAt;
    const status = row.crashed ? "failed alone" : `ready at ${row.readyAt} ms`;
    console.log(`   ${trigger.padEnd(14)} ${parts.map((p) => p.name).join(" + ").padEnd(30)} ${String(row.kb).padStart(3)} KB  ${status}  task ${row.taskMs} ms`);
  }
  console.log(`   never          ${PARTS.filter((p) => !p.island).map((p) => p.name).join(" + ")} stay plain HTML`);
  report(rows, searchReady, "only the comments island breaks and every other island keeps working");
}

console.log(`Essay page on a budget phone. HTML painted at ${HTML_PAINTED} ms. Audio player seen at ${FIRES_AT["seen:audio"]} ms. Comments seen at ${FIRES_AT["seen:comments"]} ms\n`);
oneApp();
islands();
```

Save the file as essay_islands.mjs and run `node essay_islands.mjs` in a terminal.

```plaintext
Essay page on a budget phone. HTML painted at 700 ms. Audio player seen at 2600 ms. Comments seen at 9000 ms

A. The whole page hydrates as one app
   load      all 9 parts with runtime and page data  171 KB  ready at 2364 ms  task 649 ms
   search box works at 2364 ms
   JavaScript at load 171 KB  in total 171 KB  main thread 649 ms  longest task 649 ms
   if comments throw while hydrating: no error boundary so React unmounts the tree and the whole page goes blank

B. Islands with static HTML everywhere else
   load           search box + font size buttons  62 KB  ready at 1287 ms  task 117 ms
   idle           newsletter form                  6 KB  ready at 2008 ms  task 18 ms
   seen:audio     audio player                    23 KB  ready at 2937 ms  task 62 ms
   seen:comments  comments                        34 KB  failed alone  task 138 ms
   never          poem text + poet bio + related essays + footer stay plain HTML
   search box works at 1287 ms
   JavaScript at load 62 KB  in total 125 KB  main thread 335 ms  longest task 138 ms
   if comments throw while hydrating: only the comments island breaks and every other island keeps working
```

Here is what each part of the code does.

1. **NET and CPU_MS_PER_KB.** How fast the phone downloads and how long it spends on each KB of script.
2. **PARTS.** Each part of the page with its code and props size and its island trigger. Static parts have no trigger.
3. **hydrate.** Downloads and runs a group of parts and returns the size and task length and finish time.
4. **oneApp.** Hydrates every part in one go with the runtime.
5. **islands.** Groups islands by trigger and hydrates each group when its trigger fires. Static parts are skipped.

One app makes the search box wait until 2364 ms and runs one task of 649 ms. Islands make it work at 1287 ms with only 62 KB at load. The essay text and bio and related list and footer never ship any code. The crash line shows the other gain. In one app a throw with no error boundary blanks the whole page. As islands only the comments stop working.

Try these changes yourself.

1. Move the comments trigger to load and watch the load group grow.
2. Mark the poem text as an island and see how much its props cost.
3. Set seen:comments to 99999 for a reader who never scrolls down.

---

## 8. Common Mistakes

These mistakes turn islands back into one big app.

- Wrapping the whole layout in one island with a load trigger.
- Passing the full article or product as props when the island needs one id.
- Using a load trigger for every island instead of visible or idle.
- Mixing three UI libraries on one page and paying for three runtimes.
- Expecting React context to reach from one island into another.
- Forgetting that island state resets when the reader opens another page.

---

## 9. Interview Questions

These questions check whether you can explain islands and decide when to use them.

| Question | Short Answer |
|---|---|
| What is islands architecture? | A page rendered as static HTML where only interactive widgets ship code and hydrate one by one. |
| How is it different from progressive hydration? | Progressive hydration still hydrates every part in the end. Islands never ship code for static parts. |
| How do islands share state? | Through a small store outside every island or the URL or custom DOM events. |
| Why must island props be serializable? | They are written into the HTML as text and read back in the browser. Functions cannot survive that. |
| What happens when one island throws? | Only that island's root breaks and the rest of the page keeps working. |
| When are islands a poor choice? | When most of the screen is interactive and shares state such as an editor or a dashboard. |
| How would you pick a trigger for each island? | Load for what users touch first and visible or idle for the rest. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Islands make every component plain HTML unless it opts in to JavaScript.
- Each island has its own root and script and trigger.
- A tiny loader wakes each island when its trigger fires.
- Islands share state through a store or the URL or events.
- Props must be serializable and a crash stays inside one island.
- Islands fit content pages and struggle with app like screens.

The next lesson **React Server Components** shows how React itself lets components run only on the server and send no code to the browser.
