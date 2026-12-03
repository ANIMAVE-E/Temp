# Container, Presentational and Hooks Patterns

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/container-presentational-and-hooks-patterns

Every component that shows data does two jobs. It gets the data and it draws it. When both jobs live in one function the drawing cannot be reused with other data. It also cannot be checked without a network. Two well known patterns pull the jobs apart. The **container and presentational** split gives each job its own component. The **hooks pattern** moves the data job into a function that the component calls. Interviewers like this topic because it shows whether you think about reuse and testing or only about getting one screen to work.

![A mixed OrderTable fetches and sorts and draws in one block. The container split has a container fetch the data while OrderTable only draws. The hooks pattern has a useOrders hook fetch the data while OrderTable only draws](../images/container-presentational-and-hooks-patterns/overview.png)

*Three ways to arrange the same two jobs.*

This lesson shows what goes wrong when both jobs share a component and how the container split fixes it. It explains why hooks replaced most containers and where the old idea still helps today. You will read how a knitwear exporter in Tiruppur copied one table three times and lost a warning on two of the copies. A demo then draws one table from three data sources and checks it with no network at all.

---

## 1. Understanding the Patterns

These words come up whenever a team talks about splitting data from drawing.

- **Presentational component:** A component that only draws what it gets through props. It may keep small UI state such as an open menu but it never fetches data.
- **Container component:** A component that fetches data and holds state and then renders a presentational component with props. It draws little or nothing itself.
- **Smart and dumb components:** Older names for containers and presentational components.
- **Custom hook:** A function whose name starts with use and that calls other hooks. It lets a component reuse stateful logic without an extra component.
- **Separation of concerns:** Keeping code that changes for different reasons in different places.
- **Story:** A saved example of a component with fixed props. Tools such as Storybook render each story on its own.

> 💡 **Think of It Like This**
> 
> Think about the TV in a living room fifteen years ago. The screen only showed pictures. A set top box sat on the shelf below it. The box held the subscription and tuned the channel and fetched the programme guide. A cable carried the picture up to the screen. Because the screen knew nothing about channels it could show a DTH box one day and a laptop the next.
> 
> Today most homes have a smart TV. The box has left the shelf. The same work now happens in an app that runs on the TV. The app is still separate from the screen and it can be installed on any other smart TV. There is simply no extra box and no extra cable.
> 
> **The screen is a presentational component. The set top box is a container that fetches and decides and then hands over the picture. The app on the smart TV is a custom hook. The logic stays separate and reusable but it no longer needs its own box in the tree.**

---

## 2. The Problem With Mixing Both Jobs

Here is the kind of component most screens start with. It fetches and sorts and draws in one place.

```js
function OrderTable() {
  const [orders, setOrders] = useState([]);
  const [sortKey, setSortKey] = useState("ship");
  useEffect(() => {
    fetch("/api/orders").then((r) => r.json()).then(setOrders);
  }, []);
  const rows = [...orders].sort(byKey(sortKey));
  return (
    <table>
      <SortableHeader sortKey={sortKey} onSort={setSortKey} />
      {rows.map((o) => <OrderRow key={o.style} order={o} />)}
    </table>
  );
}
```

It works well on one screen. The trouble starts when a second screen wants the same table with different data.

- **Reuse breaks.** A screen with another API must copy the whole component and change one line.
- **Checking it alone gets hard.** Storybook or a unit test needs a fake network before it can draw a single row.
- **States hide.** Loading and error handling sit inside the fetch code and each copy handles them its own way.
- **Fixes multiply.** A change to how rows look must be repeated in every copy.

---

## 3. Container and Presentational Components

Dan Abramov described this split in a 2015 article that many React teams adopted. Pull the data job out into a container. Leave behind a presentational component that only draws.

![The Orders API feeds OrderTableContainer which fetches and holds state. It passes rows and status down to OrderTable which draws what it gets. OrderTable reports onSort back up to the container](../images/container-presentational-and-hooks-patterns/container-flow.png)

*Data flows down as props and events flow back up.*

```js
function OrderTableContainer() {
  const [state, setState] = useState({ status: "loading", rows: [] });
  const [sortKey, setSortKey] = useState("ship");
  useEffect(() => {
    fetch("/api/orders")
      .then((r) => r.json())
      .then((rows) => setState({ status: "done", rows }))
      .catch(() => setState({ status: "error", rows: [] }));
  }, []);
  return <OrderTable {...state} sortKey={sortKey} onSort={setSortKey} />;
}

function OrderTable({ status, rows, sortKey, onSort }) {
  if (status === "loading") return <LoadingRow />;
  if (status === "error") return <ErrorRow />;
  return (
    <table>
      <SortableHeader sortKey={sortKey} onSort={onSort} />
      {[...rows].sort(byKey(sortKey)).map((o) => <OrderRow key={o.style} order={o} />)}
    </table>
  );
}
```

OrderTable no longer knows where orders come from. Any screen can feed it. A story can pass sample rows for each state. The table below sums up who does what.

| Concern | Container | Presentational |
|---|---|---|
| Fetching data | Yes | Never |
| Holding data state | Yes | Only small UI state |
| Markup and styles | Little or none | All of it |
| Where its inputs come from | APIs and stores | Props only |
| Checked on its own | Needs a fake API | Sample props are enough |
| Reused across screens | Rarely | Often |

---

## 4. The Hooks Pattern

Hooks arrived in React 16.8 in early 2019. A custom hook can hold exactly the logic a container holds. The screen calls the hook and renders the presentational component directly.

```js
function useOrders(url) {
  const [state, setState] = useState({ status: "loading", rows: [] });
  useEffect(() => {
    fetch(url)
      .then((r) => r.json())
      .then((rows) => setState({ status: "done", rows }))
      .catch(() => setState({ status: "error", rows: [] }));
  }, [url]);
  return state;
}

function FactoryOrders() {
  const orders = useOrders("/api/orders");
  const [sortKey, setSortKey] = useState("ship");
  return <OrderTable {...orders} sortKey={sortKey} onSort={setSortKey} />;
}
```

The split is the same as before. Data logic lives apart from the drawing. What goes away is the extra component in the tree.

![With a container the FactoryOrders screen renders OrderTableContainer which fetches and forwards to OrderTable. With a hook the FactoryOrders screen calls useOrders and renders OrderTable directly](../images/container-presentational-and-hooks-patterns/trees.png)

*Same separation with one less layer.*

In 2019 Abramov added a note to the top of his article. He wrote that he no longer suggests splitting components this way. His main reason for the split had been to keep complex stateful logic apart from the rest. Hooks let him do that without an arbitrary division.

- **Container Component**: Adds a component to the tree for each data source. Data reaches the view through props. Several containers around one view must nest inside each other. It was the standard approach before hooks.
- **Custom Hook**: Adds no component to the tree. It returns data that the screen passes on. One screen can call several hooks side by side with no nesting. The next lesson covers writing them well.

---

## 5. Where the Split Still Helps

Hooks removed the need for most container components. The idea behind them is very much alive.

- **Design system components are presentational.** A shared Button or Table should never fetch. It takes props and draws.
- **Server Components bring back the container shape.** A server component fetches data and passes it as props to a client component that handles clicks.
- **A thin screen is a container in all but name.** A route component that calls two hooks and renders presentational pieces is the same idea in modern form.
- **Wrappers still appear around legacy code.** Older Redux apps used `connect` to generate containers. A later lesson covers wrappers like that.

> **Golden Rule**
> 
> Keep data fetching out of the components that draw. Whether the data lives in a hook or a container matters far less than keeping the drawing free of it.

---

## 6. A Real Story: The Order Table Copied Three Times

Tiruppur in Tamil Nadu is often called the knitwear capital of India. Hundreds of units there stitch T shirts and innerwear for buyers abroad. A knitwear exporter there runs three screens on the same order data. Merchandisers in the office track every order. Overseas buyers log into a portal to see their own orders. Supervisors on the stitching floor carry tablets that show open orders even when the factory WiFi drops.

Frontend developer Yamuna Selvaraj built OrderTable for the office first. It fetched orders inside the component and sorted and drew them. When the buyer portal needed the same table a teammate copied the file and changed the fetch. The floor tablet got a third copy that read from a local cache.

Before the summer shipping rush merchandising head Bharath Ganesan asked for late orders in red. An order is late when its ship date has passed and it is not fully stitched. Yamuna added the check to the office table. The two copies never got it. Floor supervisors kept stitching orders that were on time while two late ones waited. A buyer saw nothing wrong until the shipment missed its vessel.

![The office OrderTable had the fetch inside and was copied twice. The buyer portal copy had the buyer API inside and the floor tablet copy had the cache inside. Only the office table showed late orders in red while both copies showed them as normal](../images/container-presentational-and-hooks-patterns/story-bug.png)

*Three copies and one fix.*

A second problem showed up the same month. The design team wanted to review a new table layout in Storybook. The table could not render there without a running API because the fetch lived inside it.

> 💡 **Step by Step**
> 
> - Yamuna drew a line through OrderTable between getting the data and drawing it.
> - The drawing half became a presentational OrderTable that takes status and rows and an onSort event. The late check moved into it.
> - Her first plan was one container per screen. A senior colleague suggested hooks so the screens would not gain an extra layer.
> - useFactoryOrders and useBuyerOrders and useCachedOrders each returned a status and rows.
> - Each screen called its own hook and rendered the same OrderTable. The two copies were deleted.
> - Stories passed sample rows for the loading and empty and late states so designers could review them without an API.

![The factory office uses useFactoryOrders. The buyer portal uses useBuyerOrders. The floor tablet uses useCachedOrders. All three render one OrderTable that holds the late check](../images/container-presentational-and-hooks-patterns/story-fix.png)

*Three data sources and one table.*

Late orders turned red on all three screens because there was now only one table. When the office later wanted a column for the dyeing batch it was one change in one file. Designers now review table changes in Storybook before any developer touches an API.

---

## 7. One Table and Three Sources in JavaScript

This demo has no framework. Components are plain functions that return lines of text and the data sources are small async functions. It first runs the three copied tables from the story. Then it runs one presentational OrderTable fed by each source. Last it checks OrderTable with sample props and no network.

The code needs Node.js 18 or newer and uses no packages.

```js
const TODAY = "2026-03-10";
const ORDERS = [
  { style: "TS-4410", buyer: "B-OSL", qty: 1200, stitched: 1200, ship: "2026-03-05" },
  { style: "TS-4411", buyer: "B-OSL", qty: 800, stitched: 520, ship: "2026-03-08" },
  { style: "PL-2207", buyer: "B-LDS", qty: 3000, stitched: 900, ship: "2026-03-20" },
  { style: "PL-2209", buyer: "B-LDS", qty: 1500, stitched: 1100, ship: "2026-03-09" },
];

const factoryApi = async () => ORDERS;
const buyerApi = async (buyer) => ORDERS.filter((o) => o.buyer === buyer);
const floorCache = async () => ORDERS.filter((o) => o.stitched < o.qty);

const isLate = (o) => o.ship < TODAY && o.stitched < o.qty;
const line = (o, late) => `${o.style}  ${o.buyer}  ${String(o.stitched).padStart(4)} of ${String(o.qty).padEnd(4)}  ships ${o.ship.slice(5)}${late ? "  LATE" : ""}`;

async function FactoryOrderTable() {
  const rows = await factoryApi();
  return rows.map((o) => line(o, isLate(o)));
}

async function BuyerOrderTable({ buyer }) {
  const rows = await buyerApi(buyer);
  return rows.map((o) => line(o, false));
}

async function FloorOrderTable() {
  const rows = await floorCache();
  return rows.map((o) => line(o, false));
}

function OrderTable({ status, rows }) {
  if (status === "loading") return ["Loading orders"];
  if (status === "error") return ["Could not load orders. Pull to retry"];
  if (rows.length === 0) return ["No open orders"];
  return rows.map((o) => line(o, isLate(o)));
}

async function loadOrders(source) {
  try {
    return { status: "done", rows: await source() };
  } catch {
    return { status: "error", rows: [] };
  }
}

function print(title, lines) {
  const late = lines.filter((l) => l.endsWith("LATE")).length;
  console.log(`   ${title}  (${late} marked late)`);
  for (const l of lines) console.log(`     ${l}`);
}

const SCREENS = [
  ["Factory office", factoryApi, () => FactoryOrderTable()],
  ["Buyer portal B-LDS", () => buyerApi("B-LDS"), () => BuyerOrderTable({ buyer: "B-LDS" })],
  ["Floor tablet", floorCache, () => FloorOrderTable()],
];

console.log(`Today is ${TODAY}. Late means past the ship date and not fully stitched.\n`);
console.log("1. Three copied tables with the fetch inside each one");
for (const [title, , mixed] of SCREENS) print(title, await mixed());

console.log("\n2. One OrderTable with a separate data source per screen");
for (const [title, source] of SCREENS) print(title, OrderTable(await loadOrders(source)));

console.log("\n3. OrderTable checked with sample props and no network at all");
const SAMPLES = [
  ["loading", { status: "loading", rows: [] }],
  ["error", { status: "error", rows: [] }],
  ["empty", { status: "done", rows: [] }],
  ["one late row", { status: "done", rows: [ORDERS[1]] }],
];
for (const [name, props] of SAMPLES) console.log(`   ${name.padEnd(14)}${OrderTable(props).join(" | ")}`);
```

Save the file as order_tables.mjs and run `node order_tables.mjs` in a terminal.

```plaintext
Today is 2026-03-10. Late means past the ship date and not fully stitched.

1. Three copied tables with the fetch inside each one
   Factory office  (2 marked late)
     TS-4410  B-OSL  1200 of 1200  ships 03-05
     TS-4411  B-OSL   520 of 800   ships 03-08  LATE
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09  LATE
   Buyer portal B-LDS  (0 marked late)
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09
   Floor tablet  (0 marked late)
     TS-4411  B-OSL   520 of 800   ships 03-08
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09

2. One OrderTable with a separate data source per screen
   Factory office  (2 marked late)
     TS-4410  B-OSL  1200 of 1200  ships 03-05
     TS-4411  B-OSL   520 of 800   ships 03-08  LATE
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09  LATE
   Buyer portal B-LDS  (1 marked late)
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09  LATE
   Floor tablet  (2 marked late)
     TS-4411  B-OSL   520 of 800   ships 03-08  LATE
     PL-2207  B-LDS   900 of 3000  ships 03-20
     PL-2209  B-LDS  1100 of 1500  ships 03-09  LATE

3. OrderTable checked with sample props and no network at all
   loading       Loading orders
   error         Could not load orders. Pull to retry
   empty         No open orders
   one late row  TS-4411  B-OSL   520 of 800   ships 03-08  LATE
```

Here is what each part of the code does.

1. **factoryApi and buyerApi and floorCache.** Three data sources for the same orders.
2. **FactoryOrderTable and its two copies.** The mixed components from the story. Each fetches inside and only the office copy has the late check.
3. **OrderTable.** The presentational table. It draws loading and error and empty states and marks late rows.
4. **loadOrders.** Plays the role of the hook. It turns any source into a status and rows.
5. **SAMPLES.** Fixed props for each state just like stories in Storybook.

The copied tables mark two late orders on the office screen and none on the other two. One shared OrderTable marks every late order on every screen. The last block draws all four states of the table without calling a single source.

Try these changes yourself.

1. Make buyerApi throw an error and see the error row appear only on the buyer screen.
2. Add a dyeing batch column inside OrderTable and count how many functions you had to edit.
3. Change TODAY to a later date and watch more orders turn late on all three screens.

---

## 8. Common Mistakes

These mistakes show up when data and drawing are not kept apart.

- Fetching inside a component that two screens want to share.
- Copying a component only to change where its data comes from.
- Wrapping every component in a container even when nothing is reused.
- Letting a presentational component import the API client or the store.
- Passing a whole store object down when the view needs three fields.
- Writing both a container and a hook for the same data.

---

## 9. Interview Questions

These questions check whether you can explain the patterns and their history.

| Question | Short Answer |
|---|---|
| What is a presentational component? | It draws only from its props. It may keep small UI state but it never fetches data. |
| What is a container component? | It fetches data and holds state and renders a presentational component with props. |
| Why separate the two jobs? | The view can be reused with other data and checked with sample props. Data logic changes in one place. |
| How do hooks change this pattern? | A custom hook holds the data logic. The screen renders the view directly with no wrapper component. |
| Is the container pattern dead? | The extra wrapper mostly is. Keeping data away from drawing is still standard practice. |
| Where does the split appear with Server Components? | A server component fetches data and passes props to a client component. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Components that show data do two jobs called getting and drawing.
- Presentational components draw from props and never fetch.
- Containers fetch and hold state and pass it to a presentational component.
- Custom hooks keep the same split without an extra component in the tree.
- Design system parts are presentational and Server Components echo the container shape.
- One presentational view can serve many screens and many data sources.

The next lesson **Custom Hooks for Shared Logic** shows how to write hooks that share logic across components and the rules they must follow.
