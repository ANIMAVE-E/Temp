# Dependency Injection in Frontend

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/dependency-injection-in-frontend

Most frontend code needs things it does not make itself. An API client to fetch data. A clock to read the time. An analytics tracker and a storage wrapper. When a hook imports these straight from a module it is welded to that one version. You cannot hand it a fake server in a test or sample data for a sales demo without editing it. **Dependency injection** turns this around. The code asks for what it needs and someone outside decides what to give it.

![Hard wired code imports the api module itself so tests reach the real server and demo mode needs checks everywhere. Injected code asks for the api from outside so tests hand in a fake and demo mode swaps one service set](../images/dependency-injection-in-frontend/overview.png)

*Same hook. The only change is who picks the services.*

This lesson explains what injection means in a frontend and the common ways to do it in React and other frameworks. It shows where the wiring should live and what not to inject. You will read how a chilli trading app in Guntur placed a demo bid on its live server and how injection made that impossible. A demo then runs one price board with three different service sets.

---

## 1. Understanding Dependency Injection

These words come up whenever a team talks about wiring services into a UI.

- **Dependency:** Anything code needs but does not create itself. An API client or a clock or a storage wrapper or an analytics tracker.
- **Hard wired dependency:** One the code imports directly from a fixed module. Only that one version can ever run.
- **Dependency injection:** Passing dependencies in from outside instead of reaching out for them. The code receives them as parameters or props or from context.
- **Contract:** The shape a dependency must have. In TypeScript it is usually an interface such as PriceApi with a getLots method.
- **Composition root:** The one place near the start of the app where real or fake services are built and handed down.
- **Fake:** A simple stand in that follows the same contract. Tests and demos use it instead of the real thing.
- **Service locator:** A shared registry where code looks up a service by name. It looks similar but hides what each piece of code needs.

> 💡 **Think of It Like This**
> 
> Think about a mobile phone. It needs a network to make calls but it does not build one inside itself. It has a SIM slot with a standard shape. You can put in a card from any operator and the phone works the same way.
> 
> Change your operator and you change the SIM and keep the phone. Travel abroad and you put in a local card. A repair shop checks a phone with its own spare SIM and never needs your number.
> 
> **The phone is your component. The network is a dependency. The slot is the contract. Each SIM card is one implementation and putting it in is the injection. The spare card at the repair shop is the fake you use in tests. The person who chooses which card goes in is the composition root.**

---

## 2. The Problem With Hard Wired Imports

Here is a hook written the usual way. It works fine in production.

```js
import { api } from "../lib/api";
import { track } from "../lib/analytics";

export function useLots(yardId) {
  const [lots, setLots] = useState([]);
  useEffect(() => {
    api.get(`/yards/${yardId}/lots`).then(setLots);
    track("lots_viewed", { yardId, at: Date.now() });
  }, [yardId]);
  return lots;
}
```

![PriceBoard uses the useLots hook. The hook imports api.js and calls Date.now and imports analytics.js. All three are fixed so only one version can ever run](../images/dependency-injection-in-frontend/hard-wired.png)

*The hook picked its own services. Nobody else gets a say.*

Now try three ordinary requests that every product gets sooner or later.

- **Test it.** The test must reach a real server or patch the module with a mocking tool.
- **Run a sales demo with no network.** Every place that calls the API needs a check for demo mode.
- **Ship to a second client who uses another analytics tool.** Every file that imports the tracker must change.

All three are the same problem. The hook chose for itself which API and which tracker and which clock to use. Injection moves that choice out of the hook.

---

## 3. Ways to Inject in the Frontend

Injection does not need a framework. Most of the time it is a parameter or a prop or a context value.

| Way | How It Looks | Good For | Watch Out |
|---|---|---|---|
| Function parameters | A store factory that takes api and clock | Stores and plain modules | Long parameter lists |
| Props | A PriceBoard that receives api as a prop | Leaf components and small trees | Passing it through many layers |
| Context | A provider at the top and a useServices hook below | App wide services in React | A new value object on each render |
| Framework injector | Angular providers and Vue provide with inject | Apps on those frameworks | Wiring that is hard to trace |

Angular has a full injector built in. A class marked with the Injectable decorator can be provided for the whole app or for one component subtree and read with the inject function. Vue offers provide and inject for handing values down a component tree. React has no separate injector. Context plays that role.

```typescript
export interface Services {
  api: {
    getLots(yardId: string): Promise<Lot[]>;
    placeBid(lotId: string, rupeesPerQuintal: number): Promise<void>;
  };
  clock: { now(): number };
  analytics: { track(event: string, data?: object): void };
}

const ServicesContext = createContext<Services | null>(null);

export function ServicesProvider({ services, children }: { services: Services; children: ReactNode }) {
  return <ServicesContext.Provider value={services}>{children}</ServicesContext.Provider>;
}

export function useServices(): Services {
  const services = useContext(ServicesContext);
  if (!services) throw new Error("useServices must be used inside ServicesProvider");
  return services;
}
```

The context starts as null on purpose. A screen rendered without a provider fails loudly instead of quietly falling back to the real API. The hook now asks for its services instead of importing them.

```typescript
export function useLots(yardId: string) {
  const { api, analytics, clock } = useServices();
  const [lots, setLots] = useState<Lot[]>([]);
  useEffect(() => {
    api.getLots(yardId).then(setLots);
    analytics.track("lots_viewed", { yardId, at: clock.now() });
  }, [api, analytics, clock, yardId]);
  return lots;
}
```

---

## 4. The Composition Root

Injection only helps if the choice is made in one place. In a frontend that place is usually the entry file that mounts the app.

```typescript
function createServices(mode: "live" | "demo"): Services {
  if (mode === "demo") {
    const clock = fixedClock("2026-01-15T10:00:00+05:30");
    return { api: createDemoApi(sampleLots, clock), clock, analytics: { track() {} } };
  }
  return { api: createHttpApi("/api"), clock: { now: () => Date.now() }, analytics: createTracker() };
}

const services = createServices(import.meta.env.VITE_APP_MODE === "demo" ? "demo" : "live");

createRoot(document.getElementById("root")!).render(
  <ServicesProvider services={services}>
    <App />
  </ServicesProvider>
);
```

![main.tsx picks the live services with the HTTP api and a real clock or the demo services with sample lots and a fixed clock. Tests build their own fakes. The chosen services go into ServicesProvider and screens read them with useServices](../images/dependency-injection-in-frontend/wiring.png)

*One place decides. Every screen just asks.*

The services object is built once outside render. The provider value never changes so no screen redraws because of it. That is what keeps this use of context cheap. Context is a poor home for values that change many times a second. Services hardly ever change.

Tests use the same provider with fakes.

```typescript
test("shows the lots of a yard", async () => {
  const api = { getLots: async () => [{ id: "T-7", variety: "Teja", bags: 60 }], placeBid: async () => {} };
  render(
    <ServicesProvider services={{ api, clock: { now: () => 0 }, analytics: { track() {} } }}>
      <LotList yardId="guntur" />
    </ServicesProvider>
  );
  expect(await screen.findByText("Teja")).toBeInTheDocument();
});
```

---

## 5. What to Inject and What to Import

Injection adds a little wiring to every service. Spend it only where a second version will really exist.

![Inject the API client and the clock and random ids and analytics and logging and storage and feature flags. Import date and price formatting and pure maths such as best bid and small string helpers and constants and types](../images/dependency-injection-in-frontend/inject-or-import.png)

*Inject what touches the outside world. Import the rest.*

- **Module Mocking**: Jest and Vitest can swap a module during a test with jest.mock or vi.mock. It is quick for tests. It cannot give you a demo build or a second client at runtime and it ties every test to file paths.
- **Injection**: The swap happens through a contract that the app itself uses. The same seam serves tests and demo mode and a partner build. It costs one provider and one hook.

A global registry that any file can query by name is the service locator from the terms list. It works but you can no longer see what a hook needs by reading it. A typed hook such as useServices keeps the needs visible and gives you autocomplete.

> **Golden Rule**
> 
> Inject what talks to the outside world or changes between runs. Import what is pure. Decide which version runs in one place at the start of the app.

---

## 6. A Real Story: The Demo Bid That Went Live

Guntur in Andhra Pradesh has one of the largest chilli markets in the country. In the season lorries loaded with dried chilli queue outside the market yard from early morning. A startup there built a web app for commission agents. Agents list lots and traders bid in rupees per quintal from phones and tablets.

The app's hooks imported a shared api module and an analytics module and called Date.now directly. Tests for the price board ran against the staging server and failed whenever staging was down or prices had moved. Then sales head Venkat Alapati wanted a demo mode to pitch the app to agents in other markets. Developer Bhavana Nallapati added a DEMO flag and wrapped calls in checks across thirty one files.

During a pitch at the Khammam yard Venkat placed a demo bid from his tablet. The place bid call was the one check that had been missed. The bid reached the live server and sat against a real lot for about four minutes before an agent noticed and called the office.

Tech lead Kiran Movva paused new features for a week.

> 💡 **Step by Step**
> 
> - Kiran listed every outside service the screens used. There were four of them. The API and the clock and analytics and local storage.
> - Each one got a small TypeScript interface plus a live version and a demo version.
> - Both sets were built in main.tsx and one of them was passed to a single ServicesProvider.
> - Hooks read their services through useServices and Bhavana deleted every DEMO check.
> - The demo API kept bids in memory and contained no network code at all.
> - Tests wrapped screens in the same provider with fakes and a fixed clock.

![Before the change 31 files checked a DEMO flag and one missed check sent a live bid. Tests failed when staging was down. After the change one provider gets live or demo services and the demo api has no network code. Tests use fakes and a fixed clock](../images/dependency-injection-in-frontend/story.png)

*The demo build no longer contains a way to reach the live server.*

The demo build could not reach the live server any more because nothing in it knew the address. Price board tests stopped failing on bad staging days and ran in seconds. A few months later a cold storage firm asked for a branded copy with its own analytics tool. The team wrote one new tracker and changed one line in main.tsx.

---

## 7. One Board and Three Service Sets in JavaScript

This demo replays the story without React. It runs the hard wired board with a DEMO flag first. Then it builds one price board from injected services and runs it with a demo set and a test set and a partner tracker.

The code needs Node.js 18 or newer and uses no packages.

```js
const at = (text) => Date.parse(`${text}:00+05:30`);
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const liveServer = {
  log: [],
  lots: [{ id: "L-118", variety: "Teja", bags: 60, bestBid: 21400, lastBidAt: at("2026-01-15T09:40") }],
};
const liveApi = {
  async getLots(yard) {
    liveServer.log.push(`GET /yards/${yard}/lots`);
    return liveServer.lots.map((l) => ({ ...l }));
  },
  async placeBid(lotId, amount) {
    liveServer.log.push(`POST /lots/${lotId}/bids ${amount}`);
  },
};

const DEMO_LOTS = [{ id: "D-1", variety: "Teja", bags: 25, bestBid: 20000, lastBidAt: at("2026-01-15T09:30") }];
const TEST_LOTS = [{ id: "T-7", variety: "Teja", bags: 60, bestBid: 21400, lastBidAt: at("2026-01-15T09:40") }];

const DEMO = true;
const hardWired = {
  async show(yard) {
    const lots = DEMO ? DEMO_LOTS : await liveApi.getLots(yard);
    return lots.map((l) => `${l.id} ${l.variety} ${l.bags} bags best ${rupees(l.bestBid)}`);
  },
  async bid(lotId, amount) {
    await liveApi.placeBid(lotId, amount);
  },
};

function createPriceBoard({ api, clock, analytics }) {
  const minutesAgo = (t) => Math.round((clock.now() - t) / 60000);
  return {
    async show(yard) {
      const lots = await api.getLots(yard);
      analytics.track("board_viewed", { yard });
      return lots.map((l) => `${l.id} ${l.variety} ${l.bags} bags best ${rupees(l.bestBid)}  ${minutesAgo(l.lastBidAt)} min ago`);
    },
    async bid(lotId, amount) {
      await api.placeBid(lotId, amount);
      analytics.track("bid_placed", { lotId, amount });
    },
  };
}

const fixedClock = (text) => ({ now: () => at(text) });

function createDemoApi(seed, clock) {
  const lots = seed.map((l) => ({ ...l }));
  return {
    async getLots() {
      return lots.map((l) => ({ ...l }));
    },
    async placeBid(lotId, amount) {
      const lot = lots.find((l) => l.id === lotId);
      if (amount > lot.bestBid) Object.assign(lot, { bestBid: amount, lastBidAt: clock.now() });
    },
  };
}

function createServices(mode, extra = {}) {
  if (mode === "live") return { api: liveApi, clock: { now: () => Date.now() }, analytics: { track: (name) => liveServer.log.push(`EVENT ${name}`) }, ...extra };
  const clock = fixedClock("2026-01-15T10:00");
  if (mode === "demo") return { api: createDemoApi(DEMO_LOTS, clock), clock, analytics: { track() {} }, ...extra };
  const events = [];
  return { api: createDemoApi(TEST_LOTS, clock), clock, analytics: { track: (name) => events.push(name) }, events, ...extra };
}

console.log("1. Hard wired board with a DEMO flag");
console.log(`   shows        ${(await hardWired.show("guntur"))[0]}`);
await hardWired.bid("D-1", 20500);
console.log(`   demo bid     D-1 for ${rupees(20500)}`);
console.log(`   live server  ${liveServer.log.join(" | ")}`);

console.log("\n2. Board with the demo services injected");
const demo = createPriceBoard(createServices("demo"));
console.log(`   shows        ${(await demo.show("khammam"))[0]}`);
await demo.bid("D-1", 20500);
console.log(`   demo bid     D-1 for ${rupees(20500)}`);
console.log(`   shows        ${(await demo.show("khammam"))[0]}`);
console.log(`   live server  still ${liveServer.log.length} entry`);

console.log("\n3. Board with test services and a recording tracker");
const testServices = createServices("test");
const tested = createPriceBoard(testServices);
console.log(`   shows        ${(await tested.show("guntur"))[0]}`);
await tested.bid("T-7", 21600);
console.log(`   after bid    ${(await tested.show("guntur"))[0]}`);
console.log(`   events       ${testServices.events.join(", ")}`);

console.log("\n4. Partner build swaps only the tracker");
const sent = [];
const partner = createPriceBoard(createServices("demo", { analytics: { track: (name, data) => sent.push(`${name} ${JSON.stringify(data)}`) } }));
await partner.show("guntur");
await partner.bid("D-1", 20800);
sent.forEach((line) => console.log(`   partner      ${line}`));
```

Save the file as inject_board.mjs and run `node inject_board.mjs` in a terminal.

```plaintext
1. Hard wired board with a DEMO flag
   shows        D-1 Teja 25 bags best ₹20,000
   demo bid     D-1 for ₹20,500
   live server  POST /lots/D-1/bids 20500

2. Board with the demo services injected
   shows        D-1 Teja 25 bags best ₹20,000  30 min ago
   demo bid     D-1 for ₹20,500
   shows        D-1 Teja 25 bags best ₹20,500  0 min ago
   live server  still 1 entry

3. Board with test services and a recording tracker
   shows        T-7 Teja 60 bags best ₹21,400  20 min ago
   after bid    T-7 Teja 60 bags best ₹21,600  0 min ago
   events       board_viewed, bid_placed, board_viewed

4. Partner build swaps only the tracker
   partner      board_viewed {"yard":"guntur"}
   partner      bid_placed {"lotId":"D-1","amount":20800}
```

Here is what each part of the code does.

1. **liveApi and liveServer.** Stand in for the real backend. Every call that reaches them is written to a log.
2. **hardWired.** The old board. It checks the DEMO flag when showing lots but not when placing a bid.
3. **createPriceBoard.** The new board. It receives api and clock and analytics and never imports them.
4. **createDemoApi.** An in memory API that keeps bids in a local list.
5. **createServices.** The composition root. It returns a live or demo or test set and lets a caller replace one service.

The hard wired board sends the demo bid to the live server. The injected board takes the same bid in memory and the live log stays at one entry. A fixed clock makes the minutes ago text exact so a test can assert on it. The partner build changes only the tracker and the rest of the board is untouched.

Try these changes yourself.

1. Add a storage service and make the board remember the last yard a user opened.
2. Move the clock forward by an hour in the test set and check the minutes ago text.
3. Call createPriceBoard without analytics and make it fail with a clear message.

---

## 8. Common Mistakes

These mistakes show up in most codebases that grow a test suite or a second build.

- Importing the API client inside hooks and components so nothing can swap it.
- Spreading a demo or test flag through many files instead of swapping the services once.
- Building the services object inside render so the provider value changes every time.
- Giving the context a default value that quietly uses the real API when no provider is present.
- Injecting pure helpers that will never have a second version.
- Hiding needs behind a global lookup table of services.

---

## 9. Interview Questions

These questions check whether you can explain injection in frontend terms.

| Question | Short Answer |
|---|---|
| What is dependency injection? | Code receives the things it depends on from outside instead of creating or importing them itself. |
| How do you inject in React? | Props or parameters for small cases. A context provider with a typed hook for app wide services. |
| What is a composition root? | The one place near the entry of the app where real or fake services are built and passed down. |
| Why not just use jest.mock? | It works only inside tests and ties them to file paths. It cannot give you a demo mode or a partner build. |
| Do services in context cause extra renders? | Not if the services object is created once and never replaced. |
| What should you not inject? | Pure functions such as formatting and price maths. They never need a second version. |
| How do Angular and Vue handle it? | Angular has a built in injector with providers and the inject function. Vue has provide and inject. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A dependency is anything code needs but does not build itself.
- Hard wired imports allow only one version to run.
- Injection passes services in through parameters or props or context.
- One composition root decides between live and demo and test sets.
- Build the services once so the provider value stays stable.
- Inject what touches the outside world and import plain helpers.

The next lesson **Plugin Architecture for UI** shows how an app can let separate teams add features through fixed extension points.
