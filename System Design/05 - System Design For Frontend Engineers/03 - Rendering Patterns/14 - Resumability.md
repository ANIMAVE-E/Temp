# Resumability

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/resumability

Hydration has a cost that grows with the page. The browser downloads the code for every component and runs it all again just to learn where the event listeners go and what the state is. The server already knew all of that when it built the HTML. **Resumability** skips the replay. The server writes the state and the location of every listener into the HTML. The browser starts with a tiny loader and downloads a handler only when the user triggers it. The page picks up exactly where the server stopped.

![Hydration downloads code for every component and runs them again and attaches listeners one by one before the page responds. Resumability starts from HTML that already holds state and listeners. A tiny loader listens and the first tap fetches one small handler and the page responds](../images/resumability/overview.png)

*Hydration replays the server's work. Resumability reads the notes the server left.*

This lesson explains why hydration is a replay and how a resumable page starts without one. It shows what the code looks like and the rules that come with it. You will read how a housing project page in Gwalior made its EMI slider respond the moment the page appeared. A demo then resumes a tiny page from its HTML and compares the timing with hydration.

---

## 1. Understanding Resumability

These terms come up whenever people compare resumability with hydration.

- **Resumability:** Starting a server rendered page in the browser without running its components again. The browser continues from state and listener notes written into the HTML.
- **Replay:** What hydration does. It runs components a second time to rebuild state and listeners that the server had already worked out.
- **Serialization:** Writing state and references into the HTML as text so the browser can read them back.
- **Global loader:** A tiny inline script that catches events for the whole page and finds the right handler for each one.
- **Lazy boundary:** A marked point in the code where the build splits off a separate chunk. In Qwik a function name ending in `$` marks one.
- **Prefetching:** Downloading likely handler chunks in the background so the first tap does not wait on the network.

> 💡 **Think of It Like This**
> 
> Think about the shift change in a hospital ward at eight in the morning. The night nurse does not walk the day nurse to every bed to examine each patient again from the start. She writes a handover sheet. For each bed it has the patient's state and what to do if something happens. Give the fever medicine if the temperature crosses 101. Call the heart specialist on duty if the patient in bed 7 has chest pain.
> 
> The day nurse starts work the moment she has the sheet. When a bell rings she goes to that bed and reads its note and does exactly that. The specialist comes up only if that patient actually needs him.
> 
> **Examining every patient again is hydration. The handover sheet is the state and listener notes written into the HTML. Going only to the bed that rang is the global loader finding one handler. Calling the specialist only when needed is downloading a handler's code on the first tap.**

---

## 2. Why Hydration Is a Replay

After the HTML arrives a hydrating framework still needs three things before any button works.

1. **Listeners.** Which element runs which function on a click or an input.
2. **State.** The current values that the components hold.
3. **The component tree.** Which component owns which part of the DOM so an update lands in the right place.

The server knew all three while it rendered. It threw them away and sent only HTML. So the browser downloads the components and runs them again to rebuild the same three things. Earlier lessons cut this cost by hydrating later or hydrating less. Every hydrated part still replays its own components though. Resumability asks a different question. What if the server wrote those three things down?

![At startup full hydration runs every component again and islands run the components in each island while resumability runs a loader of about 1 KB. Full hydration fetches the whole page bundle early and islands fetch code for islands that wake while resumability fetches small handlers that are often prefetched. The first tap waits for the whole page or for its own island or simply runs one handler](../images/resumability/approaches.png)

*Each step cuts the startup work further. Resumability cuts it close to zero.*

---

## 3. How a Resumable Page Starts

Qwik is the best known framework built on this idea. Here is a simplified view of what its server sends. The real attribute values and state format are more compact.

```html
<input id="loan" type="range" value="4500000" on:input="emi_chunk.js#onLoanInput">
<p>EMI ₹<b>39052</b> a month</p>
<button on:click="plans_chunk.js#onTab">3 BHK</button>

<script type="qwik/json">{"loan":4500000,"emi":39052,"plan":"2 BHK"}</script>
<script>/* the inline loader of about 1 KB */</script>
```

1. The HTML paints like any server rendered page.
2. The inline loader adds one listener for each event type at the document level. No component code runs.
3. When the visitor interacts the loader reads the attribute on the target element. It names a chunk and a function inside it.
4. The loader imports that chunk and runs the function. State comes from the JSON in the page.
5. Only the parts of the DOM that depend on the changed state are updated. A component's own code downloads only if it has to render again.

![The visitor drags the EMI slider. One global listener catches the event and reads the on:input attribute on the slider. If that chunk is not cached the small handler chunk is fetched. The handler runs with state from the HTML and only the EMI text on screen changes](../images/resumability/tap.png)

*The first interaction pays for one small chunk and no more.*

Startup cost no longer grows with the size of the page. A page with ten widgets and a page with a hundred both start by running the same small loader.

---

## 4. Writing Resumable Code

In Qwik the dollar sign tells the build where to split. Every function that ends in `$` becomes its own lazily loaded chunk.

```js
import { component$, useSignal } from "@builder.io/qwik";
import { monthlyEmi } from "./emi";

export const EmiCalculator = component$(() => {
  const loan = useSignal(4500000);
  const emi = useSignal(monthlyEmi(4500000, 8.5, 240));
  return (
    <div>
      <input
        type="range" min="1000000" max="10000000" step="100000" value={loan.value}
        onInput$={(event, el) => {
          loan.value = Number(el.value);
          emi.value = monthlyEmi(loan.value, 8.5, 240);
        }}
      />
      <p>EMI ₹{emi.value} a month</p>
    </div>
  );
});
```

The handler is split into its own chunk. It reaches the two signals through the state the server wrote into the page. That only works because everything a `$` function captures must be serializable. Strings and numbers and plain objects and arrays and signals are fine. A class instance such as an `Intl.NumberFormat` created in the component body cannot be written into HTML. Create it inside the handler instead.

- **Hydration Mindset**: Code runs early and holds live objects in memory. Closures can capture anything because the browser rebuilds them all at startup.
- **Resumable Mindset**: Code runs late and only when needed. Anything a handler captures must survive being written to text and read back.

---

## 5. Costs and Trade Offs

Resumability removes the startup replay. It does not remove every cost.

| Concern | What Happens | What to Do |
|---|---|---|
| The first tap on a slow network | The handler chunk may not be cached yet | Prefetch likely chunks once the page has painted |
| Bigger HTML | Serialized state rides along in the page | Keep state small and avoid sending whole records |
| Serialization rules | Captured class instances and live objects fail | Capture plain values and create objects inside handlers |
| Ecosystem | Libraries written for React do not resume | Check that the widgets you need exist or can be wrapped |
| Many tiny chunks | Each first interaction may mean a request | Let the build group chunks that are used together |

Qwik prefetches the chunks a page is likely to need in the background so a first interaction rarely waits. Turn it off and the network delay comes straight back on the first interaction.

> **Golden Rule**
> 
> Resumability moves the cost from startup to the first interaction. Prefetch the handlers that visitors use most so that cost stays invisible.

---

## 6. A Real Story: The EMI Slider That Ignored Every Drag

Gwalior is known for its hilltop fort and its long music tradition. A builder there sells flats in a new housing project on the edge of the city. Most buyers find it through video ads that open a single project page on budget phones.

The page was rendered on the server with React and hydrated in full. It had a photo gallery and floor plan tabs and an EMI calculator and a site visit form and a long list of questions and answers. All of it shipped about 350 KB of JavaScript. Visitors dragged the EMI slider and nothing moved for more than three seconds. Many thought the page was broken and left. Founder Rajat Bhadoria asked frontend developer Sonal Tomar to make the page respond at once without giving up server rendering.

Sonal rebuilt the page in Qwik. Her first build failed with a serialization error. The EMI handler captured an `Intl.NumberFormat` created in the component body and Qwik could not write that object into the HTML.

> 💡 **Step by Step**
> 
> - She created the rupee formatter inside the handler so the closure captured only plain numbers.
> - She kept the loan amount and the chosen plan and the open tab in signals so the server wrote them into the page.
> - She confirmed that the only script running at startup was the inline loader.
> - She tested the first drag on a slow 3G profile with prefetching off. It waited about 400 ms for its chunk.
> - She left prefetching on so the slider and tab handlers downloaded in the background after the first paint. The first drag then answered at once.
> - She turned the questions and answers into plain details elements that open and close with no JavaScript at all.

![JavaScript run at startup fell from about 350 KB to a loader of about 1 KB. The EMI slider responded right after first paint instead of after about 3.5 s. Code downloaded for a typical visit fell from about 350 KB to about 30 KB. Ad visitors who left within 5 s fell from about 45 to about 20 out of every 100](../images/resumability/story.png)

*The page stopped rebuilding itself before it would listen.*

Site visit bookings from ads went up the following month. Most visitors never opened the site visit form so its code was never downloaded for them.

---

## 7. Resume a Tiny Page in Code

This demo renders a small piece of the project page on a pretend server with listener attributes and a JSON state block. A pretend browser then resumes from that HTML without running any component. It handles three interactions by reading attributes and loading only the chunks it needs. Last it compares startup timing with hydration.

The code needs Node.js 18 or newer and uses no packages.

```js
const NET = { rttMs: 150, kbPerMs: 0.2 };
const CPU_MS_PER_KB = 1.4;
const HTML_PAINTED = 800;
const TAP_AT = 1500;

const emi = (loan, ratePct, months) => {
  const r = ratePct / 1200;
  return Math.round((loan * r * (1 + r) ** months) / ((1 + r) ** months - 1));
};

const CHUNKS = {
  "emi.js#onLoan": { kb: 4, run: (state, value) => { state.loan = Number(value); state.emi = emi(state.loan, state.rate, state.months); } },
  "plans.js#onTab": { kb: 3, run: (state, value) => { state.plan = value; } },
  "visit.js#onBook": { kb: 6, run: (state, value) => { state.visitDay = value; } },
};

function serverRender() {
  const state = { loan: 4500000, rate: 8.5, months: 240, plan: "2 BHK", visitDay: null };
  state.emi = emi(state.loan, state.rate, state.months);
  return [
    `<input id="loan" type="range" value="${state.loan}" on:input="emi.js#onLoan">`,
    `<p>EMI <b data-bind="emi">${state.emi}</b> a month</p>`,
    `<button on:click="plans.js#onTab" value="3 BHK">3 BHK</button> <b data-bind="plan">${state.plan}</b>`,
    `<script type="state/json">${JSON.stringify(state)}</script>`,
  ].join("\n");
}

function resume(html) {
  const state = JSON.parse(html.match(/<script type="state\/json">(.*)<\/script>/)[1]);
  const loaded = new Set();
  let dom = html;
  const dispatch = (elementId, eventName, value) => {
    const tag = dom.split("\n").find((line) => line.includes(`on:${eventName}=`) && (line.includes(`id="${elementId}"`) || line.includes(`value="${elementId}"`)));
    const ref = tag.match(new RegExp(`on:${eventName}="([^"]+)"`))[1];
    const fetched = loaded.has(ref) ? 0 : CHUNKS[ref].kb;
    loaded.add(ref);
    CHUNKS[ref].run(state, value);
    dom = dom.replace(/<b data-bind="(\w+)">[^<]*<\/b>/g, (_, key) => `<b data-bind="${key}">${state[key]}</b>`);
    console.log(`  ${eventName} on ${elementId}  attribute says ${ref}  fetched ${fetched} KB  screen now: ${dom.match(/EMI <b[^>]*>(\d+)/)[1]} EMI and ${state.plan}`);
  };
  return { dispatch, kbLoaded: () => [...loaded].reduce((n, r) => n + CHUNKS[r].kb, 0) };
}

const download = (kb) => NET.rttMs + kb / NET.kbPerMs;
const run = (kb) => kb * CPU_MS_PER_KB;

function timings() {
  const bundleKb = 180;
  const rerenderMs = 300;
  const hydrated = Math.round(HTML_PAINTED + download(bundleKb) + run(bundleKb) + rerenderMs);
  console.log(`A. Hydration downloads ${bundleKb} KB and runs every component again`);
  console.log(`  page responds from ${hydrated} ms so a tap at ${TAP_AT} ms gets no answer for ${hydrated - TAP_AT} ms\n`);

  const loaderReady = Math.round(HTML_PAINTED + run(1));
  const cold = Math.round(TAP_AT + download(CHUNKS["emi.js#onLoan"].kb) + run(CHUNKS["emi.js#onLoan"].kb));
  console.log(`B. Resumability with a 1 KB loader inlined in the HTML`);
  console.log(`  loader listens from ${loaderReady} ms`);
  console.log(`  without prefetch the tap at ${TAP_AT} ms waits for its chunk and answers at ${cold} ms`);

  const allKb = Object.values(CHUNKS).reduce((n, c) => n + c.kb, 0);
  const prefetched = Math.round(HTML_PAINTED + download(allKb));
  const warm = Math.round(TAP_AT + run(CHUNKS["emi.js#onLoan"].kb));
  console.log(`  with prefetch all ${allKb} KB of handlers sit in the cache by ${prefetched} ms and the tap answers at ${warm} ms\n`);
}

const html = serverRender();
console.log("HTML sent by the server");
console.log(html.split("\n").map((l) => `  ${l}`).join("\n"));
console.log();
console.log("Browser resumes from that HTML and runs no component code");
const page = resume(html);
page.dispatch("loan", "input", "6000000");
page.dispatch("loan", "input", "5000000");
page.dispatch("3 BHK", "click", "3 BHK");
console.log(`  handler code downloaded in total ${page.kbLoaded()} KB and visit.js was never needed\n`);
timings();
```

Save the file as resume_page.mjs and run `node resume_page.mjs` in a terminal.

```plaintext
HTML sent by the server
  <input id="loan" type="range" value="4500000" on:input="emi.js#onLoan">
  <p>EMI <b data-bind="emi">39052</b> a month</p>
  <button on:click="plans.js#onTab" value="3 BHK">3 BHK</button> <b data-bind="plan">2 BHK</b>
  <script type="state/json">{"loan":4500000,"rate":8.5,"months":240,"plan":"2 BHK","visitDay":null,"emi":39052}</script>

Browser resumes from that HTML and runs no component code
  input on loan  attribute says emi.js#onLoan  fetched 4 KB  screen now: 52069 EMI and 2 BHK
  input on loan  attribute says emi.js#onLoan  fetched 0 KB  screen now: 43391 EMI and 2 BHK
  click on 3 BHK  attribute says plans.js#onTab  fetched 3 KB  screen now: 43391 EMI and 3 BHK
  handler code downloaded in total 7 KB and visit.js was never needed

A. Hydration downloads 180 KB and runs every component again
  page responds from 2402 ms so a tap at 1500 ms gets no answer for 902 ms

B. Resumability with a 1 KB loader inlined in the HTML
  loader listens from 801 ms
  without prefetch the tap at 1500 ms waits for its chunk and answers at 1676 ms
  with prefetch all 13 KB of handlers sit in the cache by 1015 ms and the tap answers at 1506 ms
```

Here is what each part of the code does.

1. **emi.** The standard monthly instalment formula for a loan.
2. **CHUNKS.** Three handler chunks with their sizes. Each one changes the state it receives.
3. **serverRender.** Writes the HTML with on:input and on:click attributes and the state as JSON.
4. **resume.** Reads the JSON back and handles each event by finding the attribute and loading its chunk once. It then updates only the bound text.
5. **timings.** Compares when the page first responds under hydration and under resumability with and without prefetching.

The first slider move fetches 4 KB and the second fetches nothing because the chunk is already loaded. The tab click fetches 3 KB. The visit chunk is never needed so it never downloads. In the timing runs hydration leaves a tap at 1500 ms unanswered for 902 ms. Resumability without prefetching answers at 1676 ms because it waits for one small chunk. With prefetching it answers at 1506 ms.

Try these changes yourself.

1. Raise rttMs to 600 for a weak network and compare the cold and warm taps.
2. Add a dispatch for the visit button and give it a matching attribute.
3. Double the bundle size for hydration and see how much later the page responds.

---

## 8. Common Mistakes

These mistakes cancel much of what resumability offers.

- Capturing class instances or live objects inside a handler.
- Turning off prefetching and then blaming the framework for a slow first tap.
- Putting large records into state that only the server needs.
- Running heavy work at the top of a component instead of inside a handler.
- Wrapping many React widgets that each hydrate and bring the replay back.
- Assuming resumability makes every interaction instant on a cold cache.

---

## 9. Interview Questions

These questions check whether you can explain resumability and compare it with hydration.

| Question | Short Answer |
|---|---|
| What is resumability? | Starting a server rendered page without running its components again by reading state and listeners from the HTML. |
| Why is hydration called a replay? | It runs the components again to rebuild listeners and state that the server already had. |
| What runs at startup in Qwik? | Only a tiny inline loader that listens for events at the document level. |
| How does the loader find a handler? | It reads an attribute on the target element that names a chunk and a function. |
| What must a handler's captured values be? | Serializable so they can be written into the HTML and read back. |
| What is the main cost of resumability? | The first interaction may wait for a chunk unless it was prefetched. |
| How is it different from islands? | Islands still hydrate each island. Resumability does not hydrate at all. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Hydration replays components to rebuild listeners and state and the tree.
- Resumability writes that information into the HTML instead.
- A tiny loader catches events and loads one handler at a time.
- Functions ending in a dollar sign become separate chunks in Qwik.
- Everything a handler captures must be serializable.
- Prefetch likely handlers to keep the first interaction fast.

The next lesson **Edge Rendering** moves server rendering closer to the user by running it in data centres around the world.
