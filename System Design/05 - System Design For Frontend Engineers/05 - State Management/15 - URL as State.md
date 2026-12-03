# URL as State

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/url-as-state

Some state belongs to the page more than to any component. Which category is picked and how the list is sorted and which item is open and where the map is centred. Users expect that view to survive a reload and to come back when they press Back. They also expect a link they share to show the same view to a friend. Keeping those values in component state breaks all three. Treating the **URL as state** means the address bar holds the view. The screen reads from it and every change writes back to it.

![The address bar stores the view. The app parses and checks every value and the screen renders from that view. When the user picks a filter or moves the map the app writes a clean link with push or replace](../images/url-as-state/overview.png)

*The URL is read on every render and written on every change.*

This lesson explains which values belong in the URL and which part of the URL each one goes in. It covers push and replace and how to parse and write links safely. A tourist map for Hampi shows what goes wrong when the URL is ignored and again when it is used carelessly. The demo parses messy links and writes clean ones and replays a minute of map use.

---

## 1. Understanding URL State

These words come up whenever state lives in a link.

- **Path:** The part after the domain such as `/monuments/vittala-temple`. It usually names the thing the page is about.
- **Query string:** The part after the question mark such as `?cat=temple&zoom=16`. It holds named values called search params.
- **Hash:** The part after the # sign. The browser never sends it to the server.
- **History entry:** One step in the browser's back and forward list for the tab.
- **pushState and replaceState:** Browser methods that change the URL without a reload. The first adds an entry and the second swaps the current one.
- **popstate:** The event the page receives after Back or Forward takes the user to another entry.
- **Canonical link:** The single agreed way to write a given view so equal views give equal URLs.

> 💡 **Think of It Like This**
> 
> A student is stuck on a sum the night before an exam and messages a friend for help. She does not write the one I was stuck on. She writes NCERT Class 10 Maths exercise 4.2 question 5. Her friend opens his own copy and lands on the same sum.
> 
> She leaves out what does not matter. Nobody needs the pages she flipped while searching. If she sends a question number that does not exist her friend notices and starts at the top of the exercise. Her rough work stays in her own notebook and never goes into the message.
> 
> **The book and exercise and question number are the URL. Anyone with the reference reaches the same place just as anyone with a link sees the same screen. Skipping the pages she flipped is like replacing the history entry for tiny steps. The friend checking the number is parsing and validating the link. The rough work in her notebook is state that never belongs in a URL.**

---

## 2. What Belongs in the URL

One question sorts most values. If a friend opened this link should they see this? Then ask whether the value is safe to show and small enough to read.

![A value that a shared link should not show stays in component state. Secret or personal values stay out of the URL. A large value goes in as an id with the data kept elsewhere. Everything else goes in the URL](../images/url-as-state/decide.png)

*Three questions decide whether a value goes in the address bar.*

| Value | In the URL? | Reason |
|---|---|---|
| Category and sort order | Yes | Friends who open the link expect the same list |
| Search text | Yes after the user pauses | People share searches |
| The open monument | Yes in the path | It is what the page is about |
| Map centre and zoom | Yes and rounded | A guide wants to share the exact spot |
| Hover and open menus | No | Nobody expects a link to open a dropdown |
| Login tokens and phone numbers | Never | URLs land in history and server logs and screenshots |
| A half filled form | No | It is form state until the user submits |

---

## 3. Path or Query or Hash

Each part of a URL has its own job. Putting a value in the right part keeps links readable and lets the server do its share.

| Part | Example | Use It For |
|---|---|---|
| Path | /monuments/vittala-temple | Which thing the page is about |
| Query string | ?cat=temple&sort=name | How to filter or sort or show it |
| Hash | #timings | A spot inside the page such as a section |

The server receives the path and the query string. Server rendering can use both to build the right page on the first request. The hash stays in the browser so it suits only things the server never needs.

---

## 4. Push or Replace

Every write to the URL is either a new step in history or an edit of the current one. Getting this choice right is what keeps the Back button useful.

| Change | Method | Why |
|---|---|---|
| Open a monument | Push | Back should return to the map |
| Pick a category or a page | Push | A clear choice the user may want to undo with Back |
| Pan or zoom the map | Replace | One drag makes many tiny steps |
| Type in the search box | Replace after a short pause | One entry per letter buries real history |
| Fix a bad value from an old link | Replace | Clean the address without adding a step |

![Pushing on every change gives eighteen entries with fifteen of them for pans and zooms. Replacing for pan and zoom gives three entries. They are the map as moved and then temples only and then the Vittala temple](../images/url-as-state/history.png)

*Push for choices and replace for small steps.*

Calling `pushState` or `replaceState` does not fire `popstate`. That event arrives only when the user goes Back or Forward. A router listens for it and renders the view stored in the URL it lands on.

---

## 5. Reading and Writing Links Safely

A URL is user input. People edit links and chat apps cut them short and old links outlive the features they pointed at. Read every value as if it might be wrong.

- **Parse with defaults.** A missing or broken value falls back to a sensible default instead of breaking the page.
- **Check ranges and lists.** Clamp zoom to the levels the map supports and accept only known categories.
- **Leave out defaults.** The plain map should have the plain URL with nothing extra.
- **Write in a fixed order.** Equal views then give equal links which helps caching and comparing.
- **Round long numbers.** Four decimal places of latitude are about eleven metres and plenty for a map.

```js
function useMapView() {
  const [params, setParams] = useSearchParams();
  const view = useMemo(() => parseView(params), [params]);
  const setView = (patch, { replace = false } = {}) =>
    setParams(serializeView({ ...view, ...patch }), { replace });
  return [view, setView];
}

const [view, setView] = useMapView();
setView({ cat: "temple" });
setView({ zoom: 17 }, { replace: true });
```

This uses React Router where `setSearchParams` takes a replace option. In the Next.js App Router `useSearchParams` only reads and you write with `router.push` or `router.replace`. The idea is the same in both. The parsed URL is the only copy of the view. Copying it into `useState` creates a second copy that drifts the moment the user presses Back.

- **State Mirrored From the URL**: A useState copy plus an effect to sync it both ways. Back and Forward and pasted links can leave the two out of step. More code and more bugs.
- **State Derived From the URL**: Parse the URL on every render and write changes straight to it. Back and Forward and reloads all work for free. One copy and nothing to sync.

Security matters too. Show URL values as text and never inject them as HTML. Never redirect to an address taken from a query param without checking it against a list of allowed paths.

> **Golden Rule**
> 
> If a shared link should show it then it lives in the URL. Parse every value with a default and push for choices and replace for small steps.

---

## 6. A Real Story: The Map That Forgot the Stone Chariot

Hampi in Karnataka holds the ruins of the Vijayanagara capital. A startup in nearby Hosapete runs a web map for tourists and licensed guides. Visitors filter monuments by category and open one to read its history and timings. Guides send map links to tour groups in chat before they meet.

In the first version the selected monument and the category and the map position all lived in component state. A guide would centre the map on the stone chariot at the Vittala temple and share the link. Tourists opened it and saw the whole of Hampi at the default zoom and called to ask where to go.

A quick fix wrote everything into the URL with a push on every change. Now one minute of dragging the map left dozens of history entries and tourists pressed Back again and again to leave. Links mangled in chat showed a blank grey map because the zoom read as NaN. The category chips also kept their own copy in state so after Back the chips said temples while the list showed everything.

Founder Veeresh Naik asked frontend developer Sushma Gowda to rebuild the map state around the URL properly.

> 💡 **Step by Step**
> 
> - Sushma moved the open monument into the path and kept category and sort and map position in the query string.
> - A single parse function gave every value a fallback. Zoom was clamped to the map's range and unknown categories were dropped.
> - Writes left out default values and used a fixed order. Coordinates were rounded to four decimal places.
> - Panning and zooming used replace. Opening a monument or picking a category used push.
> - The search box wrote its text with replace after the user paused for 300 ms.
> - She deleted every useState copy of these values so components read only the parsed URL.

![Before the fix shared links opened all of Hampi and every drag added a history entry. Bad values showed a blank map and the URL and state drifted apart. After it links open the exact monument and pan and zoom replace the entry. Every value is parsed with a default and the URL is the only copy](../images/url-as-state/story.png)

*Same map. The address bar became the source of truth.*

Guides could now share the exact spot and tourists landed on it. One Back press after panning returned to the previous page. Calls to guides asking where the link pointed stopped almost completely.

---

## 7. Parse and Write Links in JavaScript

This demo reads the Hampi map view from a query string and writes it back. It feeds the parser links that people really share and writes the same view from two objects with different key order. Finally it replays a minute on the map with two history strategies.

The code needs Node.js 18 or newer and uses no packages.

```js
const DEFAULTS = { cat: "all", sort: "distance", zoom: 14, lat: 15.335, lng: 76.46 };
const CATS = ["all", "temple", "bazaar", "palace", "tank"];
const SORTS = ["distance", "name"];
const LIMITS = { zoom: [10, 18], lat: [15.2, 15.45], lng: [76.35, 76.55] };

function parse(search) {
  const q = new URLSearchParams(search);
  const pick = (name, allowed) => (allowed.includes(q.get(name)) ? q.get(name) : DEFAULTS[name]);
  const num = (name, clamp) => {
    const raw = q.get(name);
    const n = raw === null || raw.trim() === "" ? NaN : Number(raw);
    const [min, max] = LIMITS[name];
    if (!Number.isFinite(n)) return DEFAULTS[name];
    if (clamp) return Math.min(max, Math.max(min, n));
    return n < min || n > max ? DEFAULTS[name] : n;
  };
  return { cat: pick("cat", CATS), sort: pick("sort", SORTS), zoom: Math.round(num("zoom", true)), lat: num("lat"), lng: num("lng") };
}

function serialize(state) {
  const q = new URLSearchParams();
  for (const key of Object.keys(DEFAULTS)) {
    const value = key === "lat" || key === "lng" ? Number(state[key].toFixed(4)) : state[key];
    if (value !== DEFAULTS[key]) q.set(key, String(value));
  }
  const text = q.toString();
  return text ? `?${text}` : "";
}

const show = (s) => `cat ${s.cat}  sort ${s.sort}  zoom ${s.zoom}  lat ${s.lat}  lng ${s.lng}`;

console.log("1. Reading links that people really share");
for (const link of ["?cat=temple&zoom=16", "?cat=Temples&zoom=abc", "?zoom=40&lat=99", "?sort=name&utm_source=chat", ""]) {
  console.log(`   ${(link || "(empty)").padEnd(28)} ${show(parse(link))}`);
}

console.log("\n2. Writing one clean link");
const a = { cat: "temple", sort: "distance", zoom: 16, lat: 15.33512345, lng: 76.4631 };
const b = { lng: 76.4631, lat: 15.33512345, zoom: 16, sort: "distance", cat: "temple" };
console.log(`   state a             ${serialize(a)}`);
console.log(`   same state, b       ${serialize(b)}`);
console.log(`   default view        ${serialize(DEFAULTS) || "(nothing to add)"}`);
console.log(`   round trip equal    ${serialize(parse(serialize(a))) === serialize(a)}`);

function createHistory(first) {
  const entries = [first];
  let index = 0;
  return {
    push(url) {
      entries.splice(index + 1);
      entries.push(url);
      index++;
    },
    replace(url) {
      entries[index] = url;
    },
    entries: () => entries.slice(0, index + 1),
  };
}

const session = [
  ...Array.from({ length: 12 }, (_, i) => ({ kind: "pan", lat: 15.335 + (i + 1) * 0.001 })),
  ...[15, 16, 17].map((zoom) => ({ kind: "zoom", zoom })),
  { kind: "category", cat: "temple" },
  { kind: "open", path: "/monuments/vittala-temple" },
];

function replay(chooseMethod) {
  let path = "/map";
  let state = { ...DEFAULTS };
  const history = createHistory(path);
  for (const step of session) {
    if (step.kind === "pan") state = { ...state, lat: step.lat };
    if (step.kind === "zoom") state = { ...state, zoom: step.zoom };
    if (step.kind === "category") state = { ...state, cat: step.cat };
    if (step.kind === "open") path = step.path;
    history[chooseMethod(step)](path + serialize(state));
  }
  return history.entries();
}

console.log("\n3. One minute on the map: 12 pans and 3 zooms then a category and a monument");
const pushAll = replay(() => "push");
const mixed = replay((step) => (step.kind === "pan" || step.kind === "zoom" ? "replace" : "push"));
console.log(`   push on every change      ${String(pushAll.length).padStart(2)} entries   ${pushAll.length} Back presses to leave`);
console.log(`   replace for pan and zoom  ${String(mixed.length).padStart(2)} entries   ${mixed.length} Back presses to leave`);
console.log("\n   entries with replace for pan and zoom");
mixed.forEach((url, i) => console.log(`   ${i + 1}. ${url}`));
```

Save the file as url_state.mjs and run `node url_state.mjs` in a terminal.

```plaintext
1. Reading links that people really share
   ?cat=temple&zoom=16          cat temple  sort distance  zoom 16  lat 15.335  lng 76.46
   ?cat=Temples&zoom=abc        cat all  sort distance  zoom 14  lat 15.335  lng 76.46
   ?zoom=40&lat=99              cat all  sort distance  zoom 18  lat 15.335  lng 76.46
   ?sort=name&utm_source=chat   cat all  sort name  zoom 14  lat 15.335  lng 76.46
   (empty)                      cat all  sort distance  zoom 14  lat 15.335  lng 76.46

2. Writing one clean link
   state a             ?cat=temple&zoom=16&lat=15.3351&lng=76.4631
   same state, b       ?cat=temple&zoom=16&lat=15.3351&lng=76.4631
   default view        (nothing to add)
   round trip equal    true

3. One minute on the map: 12 pans and 3 zooms then a category and a monument
   push on every change      18 entries   18 Back presses to leave
   replace for pan and zoom   3 entries   3 Back presses to leave

   entries with replace for pan and zoom
   1. /map?zoom=17&lat=15.347
   2. /map?cat=temple&zoom=17&lat=15.347
   3. /monuments/vittala-temple?cat=temple&zoom=17&lat=15.347
```

Here is what each part of the code does.

1. **DEFAULTS and LIMITS.** The plain view of the map and the allowed range for each number.
2. **parse.** Reads each param with `URLSearchParams`. A bad category or zoom gets the default and a zoom out of range is clamped.
3. **serialize.** Writes params in the order of DEFAULTS and rounds coordinates and skips any value that equals its default value.
4. **createHistory.** A small history list with push and replace that behaves like the browser's.
5. **replay.** Runs twelve pans and three zooms and a category and a monument with the method chosen for each step.

The broken links all open a working map. An unknown tracking param is ignored. Both objects give the same URL and parsing that URL gives it back unchanged. Pushing on every change leaves eighteen entries while replacing for pan and zoom leaves three.

Try these changes yourself.

1. Add a search param `q` and decide what its default should be.
2. Remove the rounding and see how long the link for state a becomes.
3. Push once when the map stops moving and count the entries again.

---

## 8. Common Mistakes

These mistakes break shared links or the Back button.

- Keeping filters and the open item only in component state.
- Pushing a history entry for every key press or map drag.
- Trusting URL values without parsing and checking them.
- Copying URL values into component state and syncing by hand.
- Writing default values and random key orders into every link.
- Putting tokens or personal data in the query string.

---

## 9. Interview Questions

These questions check whether you can design state that lives in the address bar.

| Question | Short Answer |
|---|---|
| Which values belong in the URL? | Values a shared link or a reload should bring back. Filters and sort and page and the open item are typical. |
| What should never go in the URL? | Secrets and personal data. URLs end up in history and logs and screenshots. |
| When do you use replace instead of push? | For many small steps such as typing or dragging a map. Push is for clear choices the user may undo with Back. |
| Does pushState fire popstate? | No. popstate fires only when the user moves through history. |
| Why parse URL params with defaults? | Links get edited and cut short. A bad value should fall back and not break the page. |
| Why not mirror URL values in useState? | Two copies drift apart after Back or a pasted link. Deriving from the URL keeps one source of truth. |
| Path or query string for a selected item? | The path when the item is what the page is about. The query string for how it is filtered or shown. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Put a value in the URL when a shared link or reload should bring it back.
- Use the path for the thing and the query string for how to view it.
- Push for clear choices and replace for small frequent steps.
- Parse every param with a default and check its range.
- Write links in a fixed order and skip default values.
- Read the view from the URL instead of keeping a second copy.

The next lesson **Form State and Validation** covers the values and errors and flags a form tracks and how to check input on the client and the server.
