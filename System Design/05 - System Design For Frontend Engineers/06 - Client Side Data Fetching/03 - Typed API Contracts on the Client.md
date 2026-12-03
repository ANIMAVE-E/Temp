# Typed API Contracts on the Client

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/typed-api-contracts-on-the-client

TypeScript catches many mistakes in frontend code. It cannot see what a server will send. The moment JSON arrives TypeScript takes your word for its shape. If your type says a total is a number and the server starts sending a string the code still compiles and the screen shows wrong money. A **typed API contract** closes that gap. The client's types come from the same source as the server's and the data is checked where it enters the app.

![An OpenAPI file from the backend produces generated TypeScript types. JSON from the server passes a runtime check at the boundary. Both feed a typed API layer so screens get trusted models](../images/typed-api-contracts-on-the-client/overview.png)

*Types say what should arrive. A check at the door proves it did.*

This lesson explains why compile time types are not enough for API data. It compares the common ways to get types that match the server and shows how to check replies at runtime with a schema. It also covers the JSON traps that types hide. A farm inputs app in Thanjavur shows each problem through one release. The demo replays that release with and without a check at the boundary.

---

## 1. Understanding Typed Contracts

These words come up whenever a team types its API.

- **Contract:** The agreed shape of each request and reply. Both sides depend on it.
- **Compile time type:** A TypeScript type. It is checked while you build and removed from the JavaScript that ships.
- **Runtime validation:** Code that checks real data while the app runs and reports what does not match.
- **Schema:** A description of a shape that a program can read. OpenAPI and GraphQL schemas and Zod objects are all schemas.
- **Code generation:** A tool that reads a schema and writes TypeScript types so nobody types them by hand.
- **Boundary:** The point where outside data enters your app. For server data that is the API layer.
- **Drift:** When the client's idea of a shape slowly stops matching what the server sends.

> 💡 **Think of It Like This**
> 
> Think about the receiving bay of a medicine wholesaler. Every order to a supplier goes out on a purchase order printed from the supplier's own catalogue. It lists each medicine with its strength and pack size and quantity.
> 
> When cartons arrive the receiving clerk does not trust the label on the outside. He opens each carton and checks every item against the purchase order and checks the expiry date. A wrong strength is set aside at the bay. It never reaches the shelves where any pharmacist could pick it.
> 
> **A purchase order printed from the catalogue is a type generated from the server's schema. Trusting the outside label is writing `as Order` on a reply. Opening the carton at the bay is runtime validation at the boundary. A wrong item stopped at the bay is a clear error in the API layer instead of wrong money on a screen.**

---

## 2. Why Types Alone Are Not Enough

Look at a very common piece of client code.

```typescript
type Order = {
  id: string;
  total: number;
  status: "PLACED" | "PACKED" | "SHIPPED" | "DELIVERED";
};

const res = await fetch("/api/orders/501");
const order: Order = await res.json();
```

This compiles every time whatever the server sends. In the DOM types that ship with TypeScript `res.json()` returns `Promise<any>`. A value typed any can be assigned to anything so the compiler never complains. Writing `as Order` has the same effect. All of these types vanish from the JavaScript that runs in the browser.

![The server sends total as the string 4520.00. The parsed reply is typed any and is assigned to Order with no error. The screen shows ₹45.20](../images/typed-api-contracts-on-the-client/erased.png)

*The compiler was happy and the farmer was not.*

- **Compile Time Types**: Check your own code while you build. Catch a misspelt field or a status with no label. Cost nothing at runtime. Know nothing about what actually arrives.
- **Runtime Checks**: Check the real reply while the app runs. Catch a changed field type or a new value. Cost a little CPU per reply. Need a schema to check against.

A typed contract needs both. Types keep the code honest and the runtime check keeps the types honest.

---

## 3. Where the Types Come From

Hand written types drift because nothing ties them to the server. The fix is to produce them from something the server also uses.

| Source | How It Works | Stays in Sync When |
|---|---|---|
| Hand written | Someone reads the docs and types the interfaces | People remember to update them |
| OpenAPI file | A tool such as openapi-typescript writes types from the backend's OpenAPI file | The backend rebuilds the file from its code |
| GraphQL schema | GraphQL Code Generator writes types for each query from the schema | The schema and queries change together |
| Shared TypeScript | tRPC or a shared package lets client and server import the same types | Both sides are TypeScript in one repo |

For a REST API the OpenAPI route is the most common. One command writes a file of types and a small typed client can use it.

```bash
npx openapi-typescript ./openapi.yaml -o ./src/api/schema.d.ts
```

```typescript
import createClient from "openapi-fetch";
import type { components, paths } from "./schema";

export type OrderDto = components["schemas"]["Order"];

const client = createClient<paths>({ baseUrl: "/api" });
const { data, error } = await client.GET("/orders/{id}", {
  params: { path: { id: "501" } },
});
```

Now a misspelt path or a missing parameter is a compile error. The real gain comes when the generation runs in CI.

![The backend changes a field type and the OpenAPI file is rebuilt. CI regenerates the client types. If tsc fails the client is fixed before merging. If it passes the change merges with no surprises](../images/typed-api-contracts-on-the-client/drift.png)

*A changed field becomes a red build instead of a wrong screen.*

---

## 4. Checking Replies at the Boundary

Generated types tell you what the server promised. A runtime check tells you what it sent. Schema libraries such as Zod let you write the shape once and get both the check and the type.

```typescript
import { z } from "zod";

const OrderSchema = z.object({
  id: z.string(),
  total: z.number().int(),
  status: z.enum(["PLACED", "PACKED", "SHIPPED", "DELIVERED"]),
  deliveredAt: z.string().nullable(),
});
export type Order = z.infer<typeof OrderSchema>;

export async function getOrder(id: string): Promise<Order> {
  const json = await request<unknown>("GET", `/orders/${id}`);
  const parsed = OrderSchema.safeParse(json);
  if (!parsed.success) {
    reportContractError("GET /orders/:id", parsed.error.issues);
    throw new ApiError("server", 200, "BAD_SHAPE", "Unexpected reply");
  }
  return parsed.data;
}
```

Three choices make this work well. The check runs once in the API layer and never in components. The raw reply is typed `unknown` so nothing can use it before the check passes. A failure is logged with enough detail to fix it and the screen gets an ordinary ApiError.

Very large lists cost real CPU to check. Some teams check every field in development and only the fields that money or navigation depend on in production. Some also generate these schemas from the same OpenAPI file so the types and the checks never disagree.

> **Golden Rule**
> 
> Type the raw reply as unknown and turn it into a real type only after a check passes. Never write `as` on data that came over the network.

---

## 5. JSON Traps That Types Hide

Some problems come from JSON itself. A type can describe them only if you decide how to handle them at the boundary.

| Trap | What Goes Wrong | What to Do at the Boundary |
|---|---|---|
| Dates | JSON has no date type so dates arrive as strings | Convert ISO strings to Date objects in the mapper |
| Large ids | Integers beyond Number.MAX_SAFE_INTEGER can lose precision in JSON.parse | Ask the server to send such ids as strings |
| Money | Decimal rupees in floats pick up rounding errors | Use whole paise or parse decimal strings into paise |
| Null and missing | A field can be null or absent or both | Model them separately as nullable and optional |
| New enum values | The server adds a status the client has never seen | Show a safe label and log it instead of guessing |

The last trap needs care in two places. At compile time an exhaustive switch makes sure every known status has a label.

```typescript
function unknownStatus(_status: never): string {
  return "Status updating";
}

function statusLabel(status: Order["status"]): string {
  switch (status) {
    case "PLACED": return "Placed";
    case "PACKED": return "Packed";
    case "SHIPPED": return "On the way";
    case "DELIVERED": return "Delivered";
    default: return unknownStatus(status);
  }
}
```

Add a fifth status to the union and the call to `unknownStatus` fails to compile until you give it a label. At runtime an unknown value from an older app version still lands in the last branch and shows a safe label instead of a wrong one.

---

## 6. A Real Story: Delivered When It Was on Hold

Thanjavur sits in the Cauvery delta and is often called the rice bowl of Tamil Nadu. A startup there sells seeds and fertiliser and sprayers to farmers through village agents. Agents use a web app on their phones to place orders and track deliveries.

The client had about forty hand written interfaces copied from an old API document. In the middle of the sowing season the backend moved invoices to a new billing service. It sent totals as decimal strings in rupees such as 4520.00 instead of whole paise. It also added a status called ON_HOLD for orders waiting on credit approval.

Nothing failed to compile. Agents saw ₹45.20 for a ₹4,520 order and the total for the day showed NaN. Worse the status label had no case for ON_HOLD and fell through to Delivered. Agents told farmers their fertiliser had arrived when it was still waiting for approval. Founder Murali Vasudevan asked frontend developer Karthika Selvam to make sure the app could never be surprised like that again.

> 💡 **Step by Step**
> 
> - She asked the backend team to publish an OpenAPI file built from their code on every deploy.
> - She generated client types with openapi-typescript and deleted the hand written interfaces.
> - CI regenerated the types on every pull request and ran tsc. A changed field now broke the build at each place it was used.
> - The API layer checked orders and payments with Zod. A reply that failed was logged with its request id and the screen showed a clear message instead of wrong money.
> - Status labels moved into an exhaustive switch with a safe label for unknown values.
> - Both teams agreed never to change the type of an existing field. A new field is added and the old one is removed only after every app version stops reading it.

![Before the fix the interfaces were hand written and wrong totals reached the screen. ON_HOLD showed as Delivered and field types changed without notice. After it types are generated from OpenAPI and bad replies stop at the boundary. Unknown statuses show a safe label and CI fails on a changed field](../images/typed-api-contracts-on-the-client/story.png)

*Same API. The client stopped taking the server's word for it.*

The next billing change showed up as three type errors in a pull request. It was fixed before any agent saw it.

---

## 7. Catch a Changed Field in JavaScript

This demo uses a tiny schema checker written in plain JavaScript in place of Zod. It replays the Thanjavur release in four steps. The old reply and the new reply are first trusted blindly. The new reply is then checked against the old contract and finally parsed with an updated one.

The code needs Node.js 18 or newer and uses no packages.

```js
const REPLY_V1 = [
  { id: "ord_501", total: 452000, status: "PACKED", deliveredAt: null },
  { id: "ord_502", total: 120000, status: "DELIVERED", deliveredAt: "2026-11-02T09:15:00Z" },
];
const REPLY_V2 = [
  { id: "ord_501", total: "4520.00", status: "PACKED", deliveredAt: null },
  { id: "ord_502", total: "1200.00", status: "ON_HOLD", deliveredAt: null },
];

const rupees = (paise) => `₹${(paise / 100).toLocaleString("en-IN", { minimumFractionDigits: 2 })}`;

function oldStatusLabel(status) {
  switch (status) {
    case "PLACED":
      return "Placed";
    case "PACKED":
      return "Packed";
    case "SHIPPED":
      return "On the way";
    default:
      return "Delivered";
  }
}

function render(orders, label) {
  for (const o of orders) console.log(`   ${o.id}  ${rupees(o.total).padEnd(10)}  ${label(o.status)}`);
  console.log(`   total for the agent  ${rupees(orders.reduce((sum, o) => sum + o.total, 0))}`);
}

const show = (v) => (typeof v === "string" ? `the string "${v}"` : String(v));
const t = {
  string: () => (v, path) => (typeof v === "string" ? [] : [`${path} expected a string but got ${show(v)}`]),
  number: () => (v, path) => (typeof v === "number" ? [] : [`${path} expected a number but got ${show(v)}`]),
  decimal: () => (v, path) => (typeof v === "string" && /^\d+\.\d{2}$/.test(v) ? [] : [`${path} expected a decimal string but got ${show(v)}`]),
  nullable: (inner) => (v, path) => (v === null ? [] : inner(v, path)),
  oneOf: (...values) => (v, path) => (values.includes(v) ? [] : [`${path} expected ${values.join(" or ")} but got ${show(v)}`]),
  object: (shape) => (v, path) => Object.entries(shape).flatMap(([key, check]) => check(v?.[key], `${path}.${key}`)),
  array: (item) => (v, path) => (Array.isArray(v) ? v.flatMap((x, i) => item(x, `${path}[${i}]`)) : [`${path} expected a list`]),
};

const OrdersV1 = t.array(
  t.object({ id: t.string(), total: t.number(), status: t.oneOf("PLACED", "PACKED", "SHIPPED", "DELIVERED"), deliveredAt: t.nullable(t.string()) }),
);

class ContractError extends Error {
  constructor(issues, requestId) {
    super("Reply did not match the contract");
    this.issues = issues;
    this.requestId = requestId;
  }
}

function parseAtBoundary(schema, json, requestId) {
  const issues = schema(json, "orders");
  if (issues.length) throw new ContractError(issues, requestId);
  return json;
}

console.log("1. Version 1 reply trusted as Order[]");
render(REPLY_V1, oldStatusLabel);

console.log("\n2. Version 2 reply trusted as Order[] with the old hand written type");
render(REPLY_V2, oldStatusLabel);

console.log("\n3. Version 2 reply checked at the boundary against the old contract");
try {
  render(parseAtBoundary(OrdersV1, REPLY_V2, "req_7731"), oldStatusLabel);
} catch (e) {
  for (const issue of e.issues) console.log(`   issue  ${issue}`);
  console.log(`   screen shows  We could not load your orders. Ref ${e.requestId}`);
}

console.log("\n4. The contract is updated and the boundary turns rupee strings into paise");
const OrdersV2 = t.array(
  t.object({ id: t.string(), total: t.decimal(), status: t.string(), deliveredAt: t.nullable(t.string()) }),
);
const LABELS = { PLACED: "Placed", PACKED: "Packed", SHIPPED: "On the way", DELIVERED: "Delivered", ON_HOLD: "On hold for credit" };
const newStatusLabel = (status) => LABELS[status] ?? "Status updating";
const toPaise = (text) => {
  const [whole, fraction] = text.split(".");
  return Number(whole) * 100 + Number(fraction);
};
const toOrder = (dto) => ({ ...dto, total: toPaise(dto.total) });
render(parseAtBoundary(OrdersV2, REPLY_V2, "req_7732").map(toOrder), newStatusLabel);
console.log(`   a status the app has never seen such as RETURNED shows  ${newStatusLabel("RETURNED")}`);
```

Save the file as typed_contract.mjs and run `node typed_contract.mjs` in a terminal.

```plaintext
1. Version 1 reply trusted as Order[]
   ord_501  ₹4,520.00   Packed
   ord_502  ₹1,200.00   Delivered
   total for the agent  ₹5,720.00

2. Version 2 reply trusted as Order[] with the old hand written type
   ord_501  ₹45.20      Packed
   ord_502  ₹12.00      Delivered
   total for the agent  ₹NaN

3. Version 2 reply checked at the boundary against the old contract
   issue  orders[0].total expected a number but got the string "4520.00"
   issue  orders[1].total expected a number but got the string "1200.00"
   issue  orders[1].status expected PLACED or PACKED or SHIPPED or DELIVERED but got the string "ON_HOLD"
   screen shows  We could not load your orders. Ref req_7731

4. The contract is updated and the boundary turns rupee strings into paise
   ord_501  ₹4,520.00   Packed
   ord_502  ₹1,200.00   On hold for credit
   total for the agent  ₹5,720.00
   a status the app has never seen such as RETURNED shows  Status updating
```

Here is what each part of the code does.

1. **REPLY_V1 and REPLY_V2.** The orders before and after the billing change.
2. **oldStatusLabel.** The original switch whose last branch said Delivered.
3. **t.** A small schema kit. Each checker returns a list of issues with the path to the bad field.
4. **parseAtBoundary.** Runs a schema on the raw reply and throws one ContractError with every issue and the request id.
5. **OrdersV2 and toPaise.** The updated contract. Rupee strings are checked and turned into whole paise before any screen sees them.

Step 2 is the bug. Division turned the string 4520.00 into 45.2 and addition joined the strings so the sum became NaN. ON_HOLD showed as Delivered. Step 3 stops the same reply at the door with three exact issues and a reference the agent can quote. Step 4 accepts the new shape on purpose and converts it once at the boundary so every screen gets correct paise. A status the app has never seen shows a safe label.

Try these changes yourself.

1. Send deliveredAt as a number in REPLY_V2 and read the new issue.
2. Make the schema check only total and status and compare the issue count.
3. Return the parsed orders with deliveredAt turned into Date objects.

---

## 8. Common Mistakes

These mistakes let wrong data look correct.

- Writing types by hand from an API document and never updating them.
- Using `as` on a reply or letting any flow out of the API layer.
- Checking replies inside components instead of once at the boundary.
- Treating every unknown enum value as one of the known ones.
- Sending money as floats or large ids as numbers.
- Changing the type of an existing field instead of adding a new one.

---

## 9. Interview Questions

These questions check whether you can keep client types honest.

| Question | Short Answer |
|---|---|
| Why is TypeScript alone not enough for API data? | Types are removed at build time and res.json() returns any. Nothing checks the real reply. |
| How do you keep client types in sync with a REST API? | Generate them from the backend's OpenAPI file and regenerate in CI so tsc fails on changes. |
| Where should runtime validation run? | Once in the API layer where server data enters the app. |
| How do Zod schemas help? | One schema gives a runtime check and a TypeScript type through z.infer. |
| What should happen when a reply fails the check? | Log it with the request id and give the screen a normal error instead of wrong data. |
| How do you handle a new enum value from the server? | Fall back to a neutral label and log it. Use an exhaustive switch so new known values get a case. |
| Why send large ids as strings? | JSON numbers beyond Number.MAX_SAFE_INTEGER can lose precision when parsed. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- TypeScript checks your code but not what the server sends.
- A parsed reply is typed any so a wrong shape compiles without a warning.
- Generate client types from OpenAPI or GraphQL instead of writing them.
- Regenerate in CI so a changed field breaks the build.
- Type raw replies as unknown and check them once at the boundary.
- Handle dates and money and large ids and new enum values on purpose.

The next lesson **REST vs GraphQL from the Client** compares the two most common API styles from the point of view of the code that calls them.
