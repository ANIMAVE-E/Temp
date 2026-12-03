# Request DTOs

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/request-dtos

A client sends JSON to place an order or edit a profile. The quickest server code hands that body straight to the database with something like `Order.create(req.body)`. It works on day one because the app sends only the fields you expected. Then somebody edits the request and adds a price or a role or another shop's id. A **request DTO** stops that. It lists exactly which fields a client may send for one operation.

![The request body meets a DTO with an allow list. Listed fields pass and anything else such as shopId or price gets a 400. A mapper adds the id and owner and price before saving](../images/request-dtos/overview.png)

*Only listed fields get in and the server fills the rest.*

This lesson covers mass assignment and how a request DTO fixes it. You will design one DTO per operation and handle unknown fields. You will map a DTO onto your model and let the server set ids and owners and prices. A story from a steel utensil marketplace in Jagadhri shows plates sold for almost nothing. Then you will run the bug and the fix side by side.

---

## 1. Understanding the Words

These terms come up whenever a team talks about what a client may send.

- **DTO:** Data Transfer Object. A plain object that only carries data across a boundary such as the network.
- **Request DTO:** The DTO for what a client sends into one endpoint.
- **Entity:** The class or schema your ORM saves as a row with every column including internal ones.
- **Mass assignment:** Copying every request field onto a model in one step so a client can set fields it should never control.
- **Allow list:** The fixed set of field names an endpoint accepts.
- **Server set field:** A field only the server fills such as the id and timestamps and the owner.
- **Mapper:** The function that turns a DTO into your domain model.

> 💡 **Think of It Like This**
> 
> Think about leaving clothes at the dry cleaning shop in your colony. The man at the counter writes a printed slip with one line per kind of piece and a count beside it.
> 
> The rate comes from the chart on his wall. If you scribble that a saree costs ₹20 he ignores it. The slip number and delivery day come from his own book. He bills the customer card he just looked up and nobody can put a blazer on a neighbour's account. A careless clerk would copy anything you wrote into his ledger.
> 
> **The slip is the request DTO and its printed lines are the allow list. The rate chart is the server price. Slip numbers are server set fields and the customer card is the auth token. Each line on the slip is a nested line item. The scribble is an unknown field and the careless clerk is mass assignment.**

---

## 2. The Shortcut That Causes Mass Assignment

Most frameworks make binding a body to a model a one line job. That one line is the problem.

```js
app.post("/orders", async (req, res) => {
  const order = await Order.create({ shopId: req.user.shopId, status: "placed", ...req.body });
  res.status(201).json(order);
});

app.patch("/shops/me", async (req, res) => {
  const shop = await Shop.findById(req.user.shopId);
  Object.assign(shop, req.body);
  await shop.save();
  res.json(shop);
});
```

The app sends only sku and dozens for each line. Nothing stops a person from opening the network tab and sending this body instead.

```json
{
  "deliveryPincode": "135003",
  "shopId": "shop_2",
  "status": "paid",
  "items": [{ "sku": "PLATE-12", "dozens": 600, "pricePerDozenPaise": 100 }]
}
```

The spread comes last so the body beats the server values. The order is billed to another shop and marked paid at ₹1 a dozen.

| Field a Client Should Never Set | What Goes Wrong |
|---|---|
| role or isAdmin | A normal user becomes an admin |
| price or discount | The client picks what it pays |
| isVerified or kycStatus | GST or phone checks are skipped |
| userId or shopId | The client acts as another account |
| status | An order skips payment or approval |
| creditLimit or balance | Money appears from nowhere |

In 2012 Egor Homakov used a mass assignment flaw in GitHub to add his key to the Rails project and push a commit. Rails 4 then made strong parameters the default so every controller names the fields it permits. OWASP listed mass assignment as API6 in its 2019 API Top 10 and folded it into API3 in 2023.

> **Golden Rule**
> 
> Never hand a request body straight to the database layer. Copy each allowed field by name.

---

## 3. What a Request DTO Looks Like

A request DTO describes one request and holds no other fields. In TypeScript it can be a plain type.

```typescript
type CreateOrderRequest = {
  deliveryPincode: string;
  note?: string;
  items: OrderLineRequest[];
};

type OrderLineRequest = {
  sku: string;
  dozens: number;
};
```

A type checks nothing at run time. Code or a schema library must build this object from the raw body and refuse the rest. The DTO has no shopId or status or price so a client has nowhere to put them.

- **Entity**: Holds every column. Changes when the database changes. Shared by every endpoint on the table.
- **Request DTO**: Holds only what one operation accepts. Changes when the API contract changes.

A block list names fields to remove such as role and price. An allow list names fields to keep. A block list fails the day someone adds a column and forgets the list. An allow list keeps a new column private until someone adds it on purpose.

---

## 4. One DTO per Operation

Create and full update and partial update look alike. They accept different fields with different rules so each gets its own DTO.

![Three DTOs for one shop. Create needs gstin and phone and shopName and pincode. A full update refuses gstin and phone and needs the landmark too. A partial update takes any listed field but at least one. None accept id or isVerified](../images/request-dtos/operations.png)

*Same resource but three different shapes.*

```js
const SHOP_DTOS = {
  create: { required: ["gstin", "phone", "shopName", "pincode"], optional: ["landmark"] },
  replace: { required: ["shopName", "pincode", "landmark"], optional: [] },
  patch: { required: [], optional: ["shopName", "pincode", "landmark"], atLeastOne: true },
};
```

One big DTO with every field optional looks simpler. Then PUT cannot tell a cleared field from a forgotten one. A GST number could also change through a profile edit and skip verification.

Fields can also differ by caller. A factory sets its plate price through its product DTO while a shop never sees price in its order DTO. The PATCH DTO is also where the null versus missing rule from the Request and Response Body lesson lives.

---

## 5. Unknown Fields: Reject or Ignore

Clients will send fields your DTO does not list. Refuse the request or drop the field but never copy it onto the model.

- **Reject With 400**: The client hears about the mistake at once. Typos surface in testing. Probing for role leaves a log line.
- **Drop and Log**: Old and new clients keep working when they send extra fields. Useful during a migration.

Dropping hides typos. A note sent as `notes` simply vanishes and nobody hears about it.

| Tool | Default for Unknown Fields | How to Reject Them |
|---|---|---|
| Zod object schema | Strips them | Call strict on the schema |
| NestJS ValidationPipe | Keeps them | Set whitelist and forbidNonWhitelisted to true |
| Pydantic model | Ignores them | Set extra to forbid in the model config |
| Spring Boot with Jackson | Ignores them | Turn on FAIL_ON_UNKNOWN_PROPERTIES |
| Stripe API | Rejects with 400 | Already strict |

A good default for write routes is to refuse unknown fields and name each one in the reply.

```plaintext
HTTP/1.1 400 Bad Request
Content-Type: application/json

{"error":"Unknown fields","fields":["shopId","status","items[0].pricePerDozenPaise"]}
```

Checking types and ranges is a separate step that the Request Validation lesson covers.

---

## 6. Mapping the DTO and Setting Server Fields

A mapper turns the DTO into the order your business logic saves. It fills every field the client must not choose.

```js
const toOrder = (dto, shopId, catalogue) => {
  const items = dto.items.map(({ sku, dozens }) => {
    const price = catalogue[sku].pricePerDozenPaise;
    return { sku, dozens, pricePerDozenPaise: price, lineTotalPaise: price * dozens };
  });
  return {
    id: newOrderId(),
    shopId,
    status: "placed",
    deliveryPincode: dto.deliveryPincode,
    note: dto.note ?? null,
    items,
    totalPaise: items.reduce((sum, line) => sum + line.lineTotalPaise, 0),
    createdAt: new Date(),
  };
};
```

The handler passes `req.user.shopId` from the verified token.

| Field | Set By | Comes From |
|---|---|---|
| id | Server | The database or an id generator |
| shopId | Server | The verified login token |
| pricePerDozenPaise | Server | The catalogue at order time |
| totalPaise and status | Server | Worked out and fixed by the server |
| createdAt | Server | The server clock |
| sku and dozens and note | Client | The request DTO |

> **Golden Rule**
> 
> The owner of a new record comes from the auth token and never from the body.

Mapping by hand also lets names differ. The API can say dozens while the column is qty_dz.

---

## 7. Nested DTOs for Line Items

Orders and invoices carry a list of lines. Each line is an object so it needs a DTO too.

![The order DTO holds a pincode and a note and 1 to 50 lines with no shopId or status. Each line has sku and dozens and no price or discount](../images/request-dtos/nested.png)

*Each level of the body has its own allow list.*

- Check every line against the line DTO and not just the outer object.
- Report unknown fields with a path such as `items[2].discount` so the client knows which line failed.
- Cap the number of lines because 50,000 lines can tie up your server.
- Merge or refuse a repeated sku so one product never gets two prices.
- In NestJS nested lines are checked only with the ValidateNested and Type decorators.

---

## 8. How DTOs Make API Changes Safer

A DTO sits between the public contract and your tables. Each side can change without dragging the other along.

![Four internal changes compared. With the entity bound a new column is writable and renames break clients. With a DTO only the mapper changes](../images/request-dtos/evolve.png)

*The DTO absorbs changes that would otherwise reach every client.*

- Adding riskScore to the shops table cannot open a hole.
- A version 2 route can take a new DTO on the same model.
- DTOs turn into OpenAPI schemas so the docs match the code.

---

## 9. A Real Story: The Plates Invoiced at One Rupee a Dozen

Jagadhri in Yamunanagar district of Haryana has made metal utensils for generations. Its factories send steel plates and tumblers to shops across North India.

A startup there ran a wholesale app between 46 utensil factories and about 1,900 kitchenware shops. Shops ordered by the dozen on 30 day credit once their GST number was verified. Founder Satish Sachdeva had grown up in his father's plate factory. Developer Kanika Taneja built the API in a hurry before Diwali.

Her order route spread the request body over the new order. The web app sent each cart line with its price because the cart already held it. The server saved whatever price came in.

In October a factory owner called Satish about 600 dozen 12 inch plates invoiced at ₹600. The real price was ₹1,080 a dozen so the order was worth ₹6.48 lakh. Kanika found 31 orders over twelve days with edited prices. Four named a different shop so strangers' credit paid for them. One unverified shop had sent isVerified in a profile edit and got a credit line.

![The web app sent each cart line with its price and the route spread the body over the order. An edited price was saved and an edited shopId billed another shop. 600 dozen plates were invoiced at ₹600](../images/request-dtos/bug.png)

*One spread operator let shoppers set their own price.*

Eleven of those orders had already shipped and Satish spent three weeks settling them by phone.

> 💡 **Step by Step**
> 
> - Kanika wrote a request DTO for each write route.
> - Order lines accepted only sku and dozens and prices came from the catalogue.
> - The shop id came from the login token and a body naming a shop got a 400.
> - For two weeks unknown fields were dropped and logged so old web builds kept working. Then the routes switched to reject.
> - Only an admin DTO could set isVerified after a person checked the GST papers.
> - A test posted every table column to every write route and expected a 400.

The logs showed 4,200 dropped price fields and 17 requests from six accounts that tried role or discount. The next wedding season brought 38,000 orders with no billing complaint.

---

## 10. Catch a Mass Assignment Bug in Node.js

This demo runs a small wholesale API with two versions of each route. The v1 routes bind the body straight onto records and v2 reads it through request DTOs.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const CATALOGUE = {
  "PLATE-12": { pricePerDozenPaise: 108000 },
  "TUMBLER-300": { pricePerDozenPaise: 30000 },
};
const TOKENS = { tok_ahuja: "shop_1", tok_navneet: "shop_2", tok_gagan: "shop_3" };
const shops = new Map([
  ["shop_1", { id: "shop_1", shopName: "Ahuja Kitchenware", pincode: "135003", landmark: "Near the clock tower", isVerified: true, creditLimitPaise: 50000000, creditUsedPaise: 0 }],
  ["shop_2", { id: "shop_2", shopName: "Navneet Steel Mart", pincode: "160022", landmark: "Sector 22 market", isVerified: true, creditLimitPaise: 50000000, creditUsedPaise: 0 }],
  ["shop_3", { id: "shop_3", shopName: "Gagan Utensils", pincode: "147001", landmark: "Old bus stand", isVerified: false, creditLimitPaise: 0, creditUsedPaise: 0 }],
]);
const orders = new Map();
let nextOrder = 501;

const ORDER_FIELDS = ["deliveryPincode", "note", "items"];
const LINE_FIELDS = ["sku", "dozens"];
const PROFILE_FIELDS = ["shopName", "pincode", "landmark"];

const unknownIn = (obj, allowed, prefix = "") => Object.keys(obj).filter((k) => !allowed.includes(k)).map((k) => prefix + k);
const pick = (obj, allowed) => Object.fromEntries(allowed.filter((k) => obj[k] !== undefined).map((k) => [k, obj[k]]));
const reject = (fields) => ({ error: [400, { error: "Unknown fields", fields }] });

const createOrderDto = (body, mode = "reject") => {
  const items = Array.isArray(body.items) ? body.items : [];
  const unknown = [...unknownIn(body, ORDER_FIELDS), ...items.flatMap((line, i) => unknownIn(line, LINE_FIELDS, `items[${i}].`))];
  if (unknown.length && mode === "reject") return reject(unknown);
  if (!body.deliveryPincode || items.length < 1 || items.length > 50) return { error: [422, { error: "Send deliveryPincode and 1 to 50 items" }] };
  const bad = items.find((line) => !CATALOGUE[line.sku] || !Number.isInteger(line.dozens) || line.dozens < 1);
  if (bad) return { error: [422, { error: `Bad line for ${bad.sku}` }] };
  const dto = { deliveryPincode: body.deliveryPincode, note: body.note ?? null, items: items.map((line) => pick(line, LINE_FIELDS)) };
  return { dto, dropped: unknown };
};

const toOrder = (dto, shopId) => {
  const items = dto.items.map(({ sku, dozens }) => {
    const price = CATALOGUE[sku].pricePerDozenPaise;
    return { sku, dozens, pricePerDozenPaise: price, lineTotalPaise: price * dozens };
  });
  const totalPaise = items.reduce((sum, line) => sum + line.lineTotalPaise, 0);
  return { id: `ord_${nextOrder++}`, shopId, status: "placed", deliveryPincode: dto.deliveryPincode, note: dto.note, items, totalPaise };
};

const replaceProfileDto = (body) => {
  const unknown = unknownIn(body, PROFILE_FIELDS);
  if (unknown.length) return reject(unknown);
  const missing = PROFILE_FIELDS.filter((k) => body[k] === undefined);
  if (missing.length) return { error: [422, { error: "PUT needs every field", missing }] };
  return { dto: pick(body, PROFILE_FIELDS) };
};

const updateProfileDto = (body) => {
  const unknown = unknownIn(body, PROFILE_FIELDS);
  if (unknown.length) return reject(unknown);
  const dto = pick(body, PROFILE_FIELDS);
  if (Object.keys(dto).length === 0) return { error: [422, { error: "Send at least one field" }] };
  return { dto };
};

const saveOrder = (order) => {
  orders.set(order.id, order);
  shops.get(order.shopId).creditUsedPaise += order.totalPaise;
  return order;
};

const applyProfile = (shopId, { dto, error }) => {
  if (error) return error;
  return [200, Object.assign(shops.get(shopId), dto)];
};

const routes = {
  "POST /v1/orders": (shopId, body) => {
    const items = body.items.map((line) => ({ ...CATALOGUE[line.sku], ...line }));
    const order = { id: `ord_${nextOrder++}`, shopId, status: "placed", ...body, items };
    order.totalPaise = items.reduce((sum, line) => sum + line.pricePerDozenPaise * line.dozens, 0);
    return [201, saveOrder(order)];
  },
  "PATCH /v1/shops/me": (shopId, body) => [200, Object.assign(shops.get(shopId), body)],
  "POST /v2/orders": (shopId, body) => {
    const { dto, error } = createOrderDto(body);
    if (error) return error;
    return [201, saveOrder(toOrder(dto, shopId))];
  },
  "PUT /v2/shops/me": (shopId, body) => applyProfile(shopId, replaceProfileDto(body)),
  "PATCH /v2/shops/me": (shopId, body) => applyProfile(shopId, updateProfileDto(body)),
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const shopId = TOKENS[(req.headers.authorization ?? "").replace("Bearer ", "")];
  const route = routes[`${req.method} ${req.url}`];
  const [status, out] = !shopId ? [401, { error: "Log in first" }] : route ? route(shopId, body) : [404, { error: "No such route" }];
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(out));
});

let base = "";
const call = async (method, path, token, body) => {
  const res = await fetch(base + path, {
    method,
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  return { status: res.status, body: await res.json() };
};
const show = (label, r) => console.log(`${label}  ->  ${r.status}\n   ${JSON.stringify(r.body)}`);
const credit = () => console.log(`credit used  ${[...shops.values()].map((s) => `${s.id} ₹${s.creditUsedPaise / 100}`).join("  ")}`);

const honest = { deliveryPincode: "135003", items: [{ sku: "PLATE-12", dozens: 10 }] };
const sneaky = { deliveryPincode: "135003", shopId: "shop_2", status: "paid", items: [{ sku: "PLATE-12", dozens: 600, pricePerDozenPaise: 100 }] };
const selfVerify = { landmark: "Near the old bus stand", isVerified: true, creditLimitPaise: 90000000 };
const clean = { deliveryPincode: "160022", note: "Pack in sets of 12", items: [{ sku: "PLATE-12", dozens: 2 }, { sku: "TUMBLER-300", dozens: 5 }] };

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. Old route with an honest body ==");
  show("POST /v1/orders as shop_1", await call("POST", "/v1/orders", "tok_ahuja", honest));

  console.log("\n== 2. Old routes with extra fields ==");
  show("POST /v1/orders as shop_1 with shopId status and price", await call("POST", "/v1/orders", "tok_ahuja", sneaky));
  credit();
  show("PATCH /v1/shops/me as shop_3 with isVerified", await call("PATCH", "/v1/shops/me", "tok_gagan", selfVerify));

  console.log("\n== 3. DTO routes with the same bodies ==");
  show("POST /v2/orders as shop_1", await call("POST", "/v2/orders", "tok_ahuja", sneaky));
  show("PATCH /v2/shops/me as shop_3", await call("PATCH", "/v2/shops/me", "tok_gagan", selfVerify));

  console.log("\n== 4. DTO route with a clean body ==");
  show("POST /v2/orders as shop_2", await call("POST", "/v2/orders", "tok_navneet", clean));
  credit();

  console.log("\n== 5. One DTO per operation ==");
  show("PUT /v2/shops/me without landmark", await call("PUT", "/v2/shops/me", "tok_navneet", { shopName: "Navneet Steel Mart", pincode: "160022" }));
  show("PATCH /v2/shops/me with landmark only", await call("PATCH", "/v2/shops/me", "tok_navneet", { landmark: "Opposite the bank" }));
  show("PATCH /v2/shops/me with an empty body", await call("PATCH", "/v2/shops/me", "tok_navneet", {}));

  console.log("\n== 6. Strip mode instead of reject ==");
  const stripped = createOrderDto(sneaky, "strip");
  console.log(`kept     ${JSON.stringify(stripped.dto)}`);
  console.log(`dropped  ${stripped.dropped.join("  ")}`);

  server.close();
  server.closeAllConnections();
});
```

Save the file as request_dtos.mjs and run `node request_dtos.mjs` in a terminal.

```plaintext
== 1. Old route with an honest body ==
POST /v1/orders as shop_1  ->  201
   {"id":"ord_501","shopId":"shop_1","status":"placed","deliveryPincode":"135003","items":[{"pricePerDozenPaise":108000,"sku":"PLATE-12","dozens":10}],"totalPaise":1080000}

== 2. Old routes with extra fields ==
POST /v1/orders as shop_1 with shopId status and price  ->  201
   {"id":"ord_502","shopId":"shop_2","status":"paid","deliveryPincode":"135003","items":[{"pricePerDozenPaise":100,"sku":"PLATE-12","dozens":600}],"totalPaise":60000}
credit used  shop_1 ₹10800  shop_2 ₹600  shop_3 ₹0
PATCH /v1/shops/me as shop_3 with isVerified  ->  200
   {"id":"shop_3","shopName":"Gagan Utensils","pincode":"147001","landmark":"Near the old bus stand","isVerified":true,"creditLimitPaise":90000000,"creditUsedPaise":0}

== 3. DTO routes with the same bodies ==
POST /v2/orders as shop_1  ->  400
   {"error":"Unknown fields","fields":["shopId","status","items[0].pricePerDozenPaise"]}
PATCH /v2/shops/me as shop_3  ->  400
   {"error":"Unknown fields","fields":["isVerified","creditLimitPaise"]}

== 4. DTO route with a clean body ==
POST /v2/orders as shop_2  ->  201
   {"id":"ord_503","shopId":"shop_2","status":"placed","deliveryPincode":"160022","note":"Pack in sets of 12","items":[{"sku":"PLATE-12","dozens":2,"pricePerDozenPaise":108000,"lineTotalPaise":216000},{"sku":"TUMBLER-300","dozens":5,"pricePerDozenPaise":30000,"lineTotalPaise":150000}],"totalPaise":366000}
credit used  shop_1 ₹10800  shop_2 ₹4260  shop_3 ₹0

== 5. One DTO per operation ==
PUT /v2/shops/me without landmark  ->  422
   {"error":"PUT needs every field","missing":["landmark"]}
PATCH /v2/shops/me with landmark only  ->  200
   {"id":"shop_2","shopName":"Navneet Steel Mart","pincode":"160022","landmark":"Opposite the bank","isVerified":true,"creditLimitPaise":50000000,"creditUsedPaise":426000}
PATCH /v2/shops/me with an empty body  ->  422
   {"error":"Send at least one field"}

== 6. Strip mode instead of reject ==
kept     {"deliveryPincode":"135003","note":null,"items":[{"sku":"PLATE-12","dozens":600}]}
dropped  shopId  status  items[0].pricePerDozenPaise
```

Here is what each part of the code does.

1. **The v1 routes.** Spread the body over the order and copy it onto the shop. This is the shortcut from section 2.
2. **unknownIn and pick.** Find fields outside an allow list with their path and copy only listed fields.
3. **createOrderDto.** Checks the outer body and every line. It refuses unknown fields or drops them in strip mode.
4. **toOrder.** Takes the shop from the token and the price from the catalogue.
5. **replaceProfileDto and updateProfileDto.** PUT needs every field and PATCH needs at least one.
6. **call.** Sends real HTTP requests with a bearer token for each shop.

Notice the credit line after part 2. Shop 2 owes ₹600 for an order it never placed and shop 3 gave itself a ₹9 lakh limit. On v2 the same bodies got a 400 naming every forbidden field including the one inside the line.

Try these changes yourself.

1. Add a discountPercent field to a v2 line and read the path in the error.
2. Move the spread before shopId in the v1 route and see which fields still leak.
3. Add an admin token and an admin DTO that may set isVerified on any shop.

---

## 11. Common Mistakes

These mistakes turn a simple form into a back door.

- Passing `req.body` straight into an ORM create call or `Object.assign`.
- Keeping a block list instead of an allow list.
- Using one DTO with every field optional for every operation.
- Taking the owner id from the body instead of the token.
- Trusting a price or total that the client sends.
- Checking the outer object but not each nested line.

---

## 12. Interview Questions

Interviewers ask these to see if you think about what a client may change.

| Question | Short Answer |
|---|---|
| What is a request DTO? | An object that lists exactly which fields one endpoint accepts. |
| What is mass assignment? | Copying every request field onto a model so a client can set role or price or owner. |
| Allow list or block list for request fields? | Allow list. A new column stays private until someone adds it. |
| Why separate DTOs for create and update? | They accept different fields. PUT needs every field and PATCH needs at least one. |
| Should an API reject unknown fields? | Reject on writes with a 400 that names them. Drop and log only during a migration. |
| Where does the owner of a new record come from? | The verified auth token and never the body. |
| How do you accept order line items? | A nested DTO with sku and quantity only. The server looks up prices. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A request DTO lists the fields one operation accepts.
- Binding a body to an entity allows mass assignment of role and price and owner.
- Use allow lists and give create and replace and patch their own DTOs.
- Refuse unknown fields with a 400 or drop and log them during a migration.
- The server sets ids and timestamps and prices and takes the owner from the token.
- Nested lines get their own DTO and DTOs let tables change safely.

The next lesson **Response DTOs** turns to the other direction and decides which fields leave your API.
