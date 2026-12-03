# Hydration Mismatch and How to Avoid It

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/hydration-mismatch-and-how-to-avoid-it

Hydration rests on one promise. The browser's first render must produce exactly the same output as the server did. Only then can the framework reuse every server node and simply attach listeners. When the two renders differ you get a **hydration mismatch**. React logs an error and often throws away the server HTML and renders that part again in the browser. The page flickers and becomes usable later. Some differences are never fixed at all. Almost every mismatch comes from a short list of causes and each one has a simple fix.

![The server renders with its clock in UTC and the HTML says Closed for now. The browser renders with its clock in IST and expects Open now. If both renders match the server nodes are reused. If not React throws the HTML away and renders again](../images/hydration-mismatch-and-how-to-avoid-it/overview.png)

*Two renders with different inputs give two different answers.*

This lesson explains what React does when the two renders disagree and why it matters. It covers the usual causes and the fix for each one. You will read how a food ordering startup in Mangaluru showed every restaurant as closed at lunch time for a split second. A demo then renders the same listing on a pretend server and a pretend browser and compares them line by line.

---

## 1. Understanding Hydration Mismatch

These terms come up whenever a team debugs a hydration error.

- **Hydration mismatch:** A difference between the HTML the server sent and what the browser produces on its first pass.
- **Render inputs:** Everything a component reads while rendering. That means props and state and context but also the clock and the time zone and the locale and random numbers.
- **Deterministic render:** A render that gives the same output whenever it gets the same inputs.
- **Second pass:** Rendering the server version first and switching to browser only content right after hydration.
- **suppressHydrationWarning:** A React prop that silences the warning for one element whose text cannot match.
- **Recoverable error:** An error React handles by rendering again in the browser instead of crashing the page.

> 💡 **Think of It Like This**
> 
> Think about a board exam where the question paper comes in two sets. Set A and Set B have the same questions in a different order. The press prints the set code on top of every paper. Later an examiner marks each answer book against an answer key.
> 
> Suppose she picks up the key for Set A while the student wrote Set B. A careful examiner notices that the first few answers make no sense. She throws out her marking and starts again with the right key and the result comes out late. A careless one never notices and gives marks to answers the student never wrote.
> 
> The real fix is not a sharper examiner. It is making sure the press and the examiner both read the same set code from the paper itself.
> 
> **The printed paper is the server HTML and the answer key is what the browser renders first. Marking the paper is hydration. Starting again is React rendering the page again in the browser. Marks on the wrong answers are event handlers attached to the wrong elements. Reading the set code from the paper is sending the same inputs to the server and the browser.**

---

## 2. What React Does When Renders Disagree

React does not check every detail of the server HTML because that would make hydration slow. It reacts differently to different kinds of mismatch.

| Kind of Difference | What React Does | What the User Notices |
|---|---|---|
| Different text | Since React 18 it throws away the server HTML up to the nearest Suspense boundary and renders that part again in the browser | A flicker and a page that responds later. With no boundary the whole page renders twice |
| Extra or missing elements | The same as different text | The same as different text |
| Different attribute values | Warns in development and makes no promise to fix them | A class or a disabled state that can stay wrong |

React's own documentation calls mismatches bugs. At best they slow the page down. At worst event handlers end up attached to the wrong elements. React 19 makes them easier to find because it logs a single error with a diff of what did not match. In production you can pass an `onRecoverableError` callback to `hydrateRoot` and send these errors to your error tracker.

---

## 3. Where Mismatches Come From

A component that reads only its props renders the same everywhere. Trouble starts when it reads something that differs between a server and a phone.

| Cause | Example in Code | Why the Renders Differ |
|---|---|---|
| The clock | new Date() or Date.now() during render | Time passes between the server render and the browser render |
| Time zone and locale | toLocaleString() with no time zone given | The server often runs in UTC while users are in IST |
| Random values and counters | Math.random() or a module level id counter | Each run draws a new number and a server counter keeps counting across requests |
| Browser only checks | typeof window or localStorage read during render | The server takes one branch and the browser takes the other |
| Invalid HTML nesting | A div inside a p or a link inside a link | The browser's parser repairs the HTML into a different tree |
| Data that changed | The browser fetches fresh data before its first render | A price or stock count moved between the two renders |
| Browser extensions | Translators and grammar tools that edit the page | They change the DOM before React hydrates it |

Invalid nesting surprises people the most because the code looks harmless. A `p` element cannot contain a `div`. The parser closes the paragraph as soon as it sees the div start.

![React rendered a p element holding a div. The browser built an empty p element and then the div as a sibling and then a second empty p](../images/hydration-mismatch-and-how-to-avoid-it/nesting.png)

*The HTML parser repairs invalid nesting before React ever sees it.*

React expected one paragraph with a div inside. The DOM holds three separate elements. React warns about invalid nesting in development and that warning is worth fixing on sight.

---

## 4. Fixes for Each Cause

First decide whether the difference is a bug or something you actually want.

![If server and browser should not differ embed the time and data in the page. If they should differ and it is only one small text value silence that one element on purpose. Otherwise render it in a second pass](../images/hydration-mismatch-and-how-to-avoid-it/fix.png)

*Most mismatches need the same inputs. A few need a second pass.*

Most mismatches are bugs and the fix is to give both renders the same inputs. Send the request time and the data from the server inside the page. Name the time zone and locale outright instead of trusting the machine.

```js
const istTime = new Intl.DateTimeFormat("en-IN", {
  timeZone: "Asia/Kolkata",
  hour: "numeric",
  minute: "2-digit",
});

function OpenBadge({ restaurant, now }) {
  return <span>{isOpen(restaurant, now) ? "Open now" : `Opens ${istTime.format(restaurant.opensAt)}`}</span>;
}
```

Here `now` comes from the embedded page data on the first render in both places. For ids that must match use `useId`. React builds the id from the component's position in the tree so the server and the browser agree.

```js
function PincodeField() {
  const id = useId();
  return (
    <>
      <label htmlFor={id}>Pincode</label>
      <input id={id} inputMode="numeric" />
    </>
  );
}
```

Some content really should differ such as a relative time or something read from local storage. Render the server version first and switch after hydration.

```js
function useHydrated() {
  const [hydrated, setHydrated] = useState(false);
  useEffect(() => setHydrated(true), []);
  return hydrated;
}

function DeliveryTime({ minutes, readyAt }) {
  const hydrated = useHydrated();
  return <span>{hydrated ? `Arrives by ${istTime.format(readyAt)}` : `Arrives in about ${minutes} min`}</span>;
}
```

This second pass costs one more render. Keep both versions about the same size so nothing jumps on screen. For a single timestamp whose text can never match you may add `suppressHydrationWarning` to that one element. It only covers that element and not its children. Treat it as an escape hatch and not a fix.

- **Same Inputs**: The right fix for nearly every mismatch. Both renders read the same time and data and zone so the output matches and nothing renders twice.
- **Second Pass**: For content that must differ in the browser. The server version shows first and the browser version replaces it right after hydration.

> **Golden Rule**
> 
> Render first in the browser with exactly the inputs the server used. Anything that depends on the browser waits until after hydration.

---

## 5. A Real Story: Closed at Lunch Time

Mangaluru on the Karnataka coast is known for its seafood and its ghee roast. A startup there takes food orders for local restaurants. Its listing page was rendered on the server with React and showed an Open now badge and an Order button for each restaurant.

Customers began sending screenshots. At lunch every restaurant showed Closed for a moment and then flipped to Open. Late at night the reverse happened and closed kitchens flashed Open. On budget phones the listing also took about a second longer to respond to taps. The error tracker received thousands of hydration errors a day. Founder Varun Pai asked frontend developer Akshatha Rao to find out why.

She found that the server containers ran in UTC because nobody had set a time zone. The badge code read the hour from `new Date()`. At half past twelve in Mangaluru the server thought it was seven in the morning. The browser knew better and the two renders disagreed. With no Suspense boundary React rendered the whole listing a second time on every visit.

> 💡 **Step by Step**
> 
> - She wrote the time zone into the code as Asia/Kolkata for every time calculation instead of trusting the machine.
> - She sent the request time inside the page data so the first render on the phone used the same moment as the server.
> - She added an effect that rechecked the open status every minute after hydration so a page left open still changed at closing time.
> - She replaced a module level id counter in the filter chips with useId.
> - She rendered the delivery time as an estimate on the server and the exact clock time after hydration.
> - She sent recoverable errors to the error tracker and added a test that hydrates every page with the server set to UTC.

![The server time zone went from UTC by accident to IST written in the code. The first render went from each side reading its own clock to both reading the time sent in the page. Hydration errors per day fell from about 9,000 to under 10. The listing became usable on a budget phone at about 2.1 s instead of about 3.2 s](../images/hydration-mismatch-and-how-to-avoid-it/story.png)

*The bug was a time zone. The cost was a second render on every visit.*

The flicker stopped the same day. The new test failed twice in the next month on fresh mismatches before any customer saw them.

---

## 6. Compare Two Renders in Code

This demo renders a restaurant listing twice. One render pretends to be a server in UTC with a busy id counter. The other pretends to be a phone in IST that renders 1.8 seconds later. It compares the output line by line and says how React would react. Then it applies the fixes one at a time.

The code needs Node.js 18 or newer and uses no packages.

```js
const REQUEST_AT = Date.UTC(2026, 10, 5, 7, 0, 0);
const RESTAURANT = { name: "Coastal Ghee Roast House", opensMin: 11 * 60, closesMin: 23 * 60 };

const minutesOfDay = (ms, timeZone) => {
  const parts = new Intl.DateTimeFormat("en-GB", { timeZone, hour: "2-digit", minute: "2-digit", hourCycle: "h23" }).formatToParts(new Date(ms));
  const get = (type) => Number(parts.find((x) => x.type === type).value);
  return get("hour") * 60 + get("minute");
};
const clockText = (ms, timeZone) => new Intl.DateTimeFormat("en-IN", { timeZone, hour: "numeric", minute: "2-digit" }).format(new Date(ms));

function renderListing(env, { useOwnClock, idsFromCounter, estimateAfterHydration, hydrated = false }) {
  const now = useOwnClock ? env.clockNow : env.page.now;
  const timeZone = useOwnClock ? env.timeZone : env.page.timeZone;
  let position = 0;
  const nextId = () => (idsFromCounter ? `filter-${++env.counter}` : `filter-r${++position}`);
  const mins = minutesOfDay(now, timeZone);
  const open = mins >= RESTAURANT.opensMin && mins < RESTAURANT.closesMin;
  const showEstimate = !estimateAfterHydration || hydrated;
  return [
    ["badge", "text", open ? "Open now" : "Closed. Opens 11 am"],
    ["order button", "attribute", open ? "enabled" : "disabled"],
    ["veg filter", "attribute", `id=${nextId()}`],
    ["offers filter", "attribute", `id=${nextId()}`],
    ["delivery", "text", showEstimate ? `Arrives by ${clockText(now + 35 * 60000, timeZone)}` : "Arrives in about 35 min"],
  ];
}

function hydrate(title, options, server, browser) {
  const html = renderListing(server, options);
  const first = renderListing(browser, options);
  console.log(title);
  console.log(`   ${"node".padEnd(15)}${"kind".padEnd(11)}${"server HTML".padEnd(24)}browser first render`);
  const count = { text: 0, attribute: 0 };
  html.forEach(([node, kind, value], i) => {
    const same = value === first[i][2];
    if (!same) count[kind]++;
    console.log(`   ${node.padEnd(15)}${kind.padEnd(11)}${value.padEnd(24)}${first[i][2].padEnd(24)}${same ? "" : "MISMATCH"}`);
  });
  if (count.text) console.log(`   ${count.text} text and ${count.attribute} attribute mismatches. With no Suspense boundary React throws the server HTML away and renders the whole page again`);
  else if (count.attribute) console.log(`   ${count.attribute} attribute mismatches that React only warns about so the server values can stay in the DOM`);
  else console.log("   no mismatches so React reuses every server node");
  if (options.estimateAfterHydration) console.log(`   after hydration the browser renders again and shows: ${renderListing(browser, { ...options, hydrated: true })[4][2]}`);
  console.log("");
}

const page = { now: REQUEST_AT, timeZone: "Asia/Kolkata" };
const makeServer = () => ({ clockNow: REQUEST_AT, timeZone: "UTC", counter: 56, page });
const makeBrowser = () => ({ clockNow: REQUEST_AT + 1800, timeZone: "Asia/Kolkata", counter: 0, page });

console.log(`${RESTAURANT.name} opens 11 am to 11 pm. Request at ${clockText(REQUEST_AT, "UTC")} UTC which is ${clockText(REQUEST_AT, "Asia/Kolkata")} in Mangaluru\n`);

hydrate("A. Each side uses its own clock and time zone and a module level id counter", { useOwnClock: true, idsFromCounter: true, estimateAfterHydration: false }, makeServer(), makeBrowser());
hydrate("B. Both sides read the time and zone embedded in the page", { useOwnClock: false, idsFromCounter: true, estimateAfterHydration: false }, makeServer(), makeBrowser());
hydrate("C. Embedded time and zone plus ids from tree position plus the estimate after hydration", { useOwnClock: false, idsFromCounter: false, estimateAfterHydration: true }, makeServer(), makeBrowser());
```

Save the file as mismatch_check.mjs and run `node mismatch_check.mjs` in a terminal.

```plaintext
Coastal Ghee Roast House opens 11 am to 11 pm. Request at 7:00 am UTC which is 12:30 pm in Mangaluru

A. Each side uses its own clock and time zone and a module level id counter
   node           kind       server HTML             browser first render
   badge          text       Closed. Opens 11 am     Open now                MISMATCH
   order button   attribute  disabled                enabled                 MISMATCH
   veg filter     attribute  id=filter-57            id=filter-1             MISMATCH
   offers filter  attribute  id=filter-58            id=filter-2             MISMATCH
   delivery       text       Arrives by 7:35 am      Arrives by 1:05 pm      MISMATCH
   2 text and 3 attribute mismatches. With no Suspense boundary React throws the server HTML away and renders the whole page again

B. Both sides read the time and zone embedded in the page
   node           kind       server HTML             browser first render
   badge          text       Open now                Open now                
   order button   attribute  enabled                 enabled                 
   veg filter     attribute  id=filter-57            id=filter-1             MISMATCH
   offers filter  attribute  id=filter-58            id=filter-2             MISMATCH
   delivery       text       Arrives by 1:05 pm      Arrives by 1:05 pm      
   2 attribute mismatches that React only warns about so the server values can stay in the DOM

C. Embedded time and zone plus ids from tree position plus the estimate after hydration
   node           kind       server HTML             browser first render
   badge          text       Open now                Open now                
   order button   attribute  enabled                 enabled                 
   veg filter     attribute  id=filter-r1            id=filter-r1            
   offers filter  attribute  id=filter-r2            id=filter-r2            
   delivery       text       Arrives in about 35 min Arrives in about 35 min 
   no mismatches so React reuses every server node
   after hydration the browser renders again and shows: Arrives by 1:05 pm
```

Here is what each part of the code does.

1. **minutesOfDay and clockText.** Read the time of day in a named time zone with Intl so the result does not depend on the machine.
2. **renderListing.** Renders five pieces of the listing. The options decide which clock and zone it reads and how it makes ids and whether the delivery time waits for hydration.
3. **hydrate.** Renders on both sides and compares each piece. It counts text and attribute mismatches separately because React treats them differently.
4. **makeServer and makeBrowser.** The two environments. They differ in clock and time zone and id counter but share the embedded page data.

Run A gets every piece wrong. The server says closed at half past twelve and every id is off by 56. Run B reads the time and zone from the page so the text matches. The ids still differ and React only warns about those. Labels may keep working because both came from the server. Anything the browser renders later with the new id will point at an element that does not exist. Run C fixes the ids and moves the exact delivery time to after hydration so every node is reused.

Try these changes yourself.

1. Set REQUEST_AT to 18:00 UTC and see which way the badge is wrong now.
2. Give the browser a clock 40 minutes ahead in run B and see whether the delivery text still matches.
3. Start the server counter at 0 and watch the id mismatches vanish in run A. A real server never resets that counter between requests.

---

## 7. Common Mistakes

These mistakes cause most hydration errors in real apps.

- Formatting dates without naming the zone and the locale.
- Reading the current time or a random number during render.
- Making ids from a counter kept at module level.
- Reading window or localStorage during the first render.
- Nesting a div inside a p or a link inside a link.
- Putting suppressHydrationWarning everywhere to hide the errors.

---

## 8. Interview Questions

These questions check whether you can explain mismatches and fix them.

| Question | Short Answer |
|---|---|
| What is a hydration mismatch? | The first render in the browser differs from the server HTML it is trying to reuse. |
| What does React do on a text mismatch? | Since React 18 it renders the nearest Suspense boundary again in the browser. With no boundary that means the whole page. |
| Does React fix attribute mismatches? | No promise. It warns in development and the server value can stay in the DOM. |
| Why is the time zone a common cause? | Servers often run in UTC while users are in local time so dates render differently. |
| How do you get matching ids? | Use useId which builds ids from the tree position on both sides. |
| When is a second pass the right fix? | When content must depend on the browser such as local storage or a relative time. |
| What is suppressHydrationWarning for? | Silencing one element whose text can never match. It does not cover children. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Hydration needs the first browser render to match the server HTML.
- Text mismatches make React render that part again in the browser.
- Attribute mismatches may never be fixed.
- The usual causes are clocks and time zones and random ids and browser only checks.
- Invalid nesting and changed data and extensions cause the rest.
- Feed the server and the browser the same inputs and use a second pass for browser only content.

The next lesson **Streaming SSR and Suspense** shows how the server can send a page in pieces so users see the top before the slow parts are ready.
