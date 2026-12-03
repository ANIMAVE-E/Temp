# Swagger

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/swagger

The last lesson wrote the API contract as one OpenAPI file. Tools love that file but a new developer does not want to read 900 lines of YAML. They want a page that explains each call and lets them send a real request. **Swagger** tools build that page and help you write and use the spec. Swagger is now the SmartBear brand for these tools while OpenAPI is the spec itself, as the **OpenAPI Specification** lesson explained.

![Swagger Editor and Swagger UI and the code generators and a Node app all read one OpenAPI document](../images/swagger/overview.png)

*Every Swagger tool reads the same document.*

This lesson covers Swagger UI and Swagger Editor and the two code generators. You will serve docs from Node and compare annotations with hand written YAML. Then come docs quality and safety and versions. A story from Sawantwadi shows what one test call did to a best seller and the demo builds a docs server with a lint.

---

## 1. Understanding the Words

These terms come up whenever a team publishes API docs.

- **Swagger UI:** A web page built from a spec that lists each operation and lets you call it.
- **Try it out:** A button that sends a real HTTP request from your browser.
- **Authorize:** A button that holds your key or token for every Try it out call.
- **Swagger Editor:** A browser editor with YAML on one side and live docs on the other.
- **Swagger Codegen:** The SmartBear tool that generates clients and server stubs from a spec.
- **OpenAPI Generator:** A community fork of Swagger Codegen that does the same job.
- **Tag:** A group name such as Orders that puts related operations under one heading.

> 💡 **Think of It Like This**
> 
> Think about a mobile phone showroom in your town market. Each phone has a small card with its name and one line about it. A sheet under the glass lists every detail. Beside them sits a live demo phone you can use.
> 
> For costly models the salesman frees the demo phone from its cable only when you ask. It is signed in to a dummy account and never to the owner's number. The back room with the stock register is not on the tour. Last year's model and this year's model sit on two shelves.
> 
> **The cards are summaries and the sheet is the description with examples. The demo phone is Try it out and the salesman freeing it is Authorize. A dummy account is a placeholder key. The back room is your internal endpoints and the two shelves are v1 and v2 docs.**

---

## 2. The Swagger Tool Family

Three tools carry the Swagger name and a fourth grew out of one of them.

| Tool | What It Does |
|---|---|
| Swagger UI | Turns a spec into interactive docs in plain HTML and JavaScript |
| Swagger Editor | Flags YAML errors as you type and previews the docs |
| Swagger Codegen | A Java tool from SmartBear that generates clients and server stubs |
| OpenAPI Generator | The same job with its own templates. Its npm wrapper downloads the jar |

Many teams write a design first spec in Swagger Editor at editor.swagger.io or in a local copy for private specs. The two generators deserve a fair word.

- **Swagger Codegen**: Maintained by SmartBear. Version 3 reads OpenAPI 3.0. A natural pick for teams already inside other SmartBear tools.
- **OpenAPI Generator**: A 2018 community fork started by many core Codegen contributors. It has more generators and frequent releases.

Both can produce clumsy code for some languages. Generate a client from your real spec and read it before you choose.

---

## 3. Swagger UI With Try It Out and Authorize

Swagger UI reads the spec in the browser and draws one page. Operations sit under their tags with summaries and parameters and examples and every documented reply.

![After Authorize the Try it out button sends a real request to the server in the spec and the page shows the reply](../images/swagger/try-it-out.png)

*The page is a live client and not a picture.*

When someone clicks Try it out and then Execute the form fills with the example values. Swagger UI builds the URL from the chosen entry in `servers` and adds the key from Authorize where the security scheme says. The page then shows a curl command and the status and body.

Authorize appears only when the spec defines security schemes and a lock marks each operation that needs one. For OAuth 2.0 the dialog can run the login flow itself.

- **The request is real.** A POST against production creates a real order.
- **It runs in the browser.** An API on another host must allow the docs origin through CORS.
- **Keys can stay.** `persistAuthorization` keeps the key after a reload so leave it off on shared machines.
- **It can be switched off.** An empty `supportedSubmitMethods` list disables Try it out.

---

## 4. Serving Docs From a Node App

The usual setup has two routes. `/openapi.json` returns the raw spec for tools and `/docs` returns a page that loads it.

```js
import express from "express";
import swaggerUi from "swagger-ui-express";
import { buildPublicSpec } from "./docs/spec.js";

const app = express();
const spec = buildPublicSpec();

app.get("/openapi.json", (req, res) => res.json(spec));
app.use("/docs", swaggerUi.serve, swaggerUi.setup(null, { swaggerOptions: { url: "/openapi.json" } }));
```

Passing a URL means the page and every other tool read the same file. Without Express a small HTML page can load Swagger UI from a CDN.

| Package | What It Gives You |
|---|---|
| `swagger-ui-express` | Express middleware that serves Swagger UI for a spec object or URL |
| `swagger-ui-dist` | The built Swagger UI files with no dependencies |
| `swagger-jsdoc` | A spec built from YAML in JSDoc comments tagged `@openapi` |
| `@nestjs/swagger` | Decorators plus `SwaggerModule` for NestJS apps |

Pin an exact Swagger UI version. Under a strict Content Security Policy allow the CDN on that page or host the `swagger-ui-dist` files yourself.

---

## 5. Annotations in Code or a Hand Written YAML File

The last lesson compared design first and code first. Here is what the code first tools look like in Node.

`swagger-jsdoc` reads YAML from comments in the route files you list. NestJS decorators sit on controllers and DTO classes and the module builds the spec from them.

```typescript
@ApiTags("Orders")
@ApiBearerAuth()
@Controller("v2/orders")
export class OrdersController {
  constructor(private readonly orders: OrdersService) {}

  @Get(":orderId")
  @ApiOperation({ summary: "Read one order", description: "A shop sees only its own orders." })
  @ApiOkResponse({ type: OrderDto })
  @ApiNotFoundResponse({ description: "No such order for this shop" })
  findOne(@Param("orderId") orderId: string) {
    return this.orders.findOne(orderId);
  }
}

const config = new DocumentBuilder().setTitle("Wooden Toy Wholesale API").setVersion("2.0.0").addBearerAuth().build();
SwaggerModule.setup("docs", app, SwaggerModule.createDocument(app, config));
```

YAML in a comment is still hand written and drifts from the handler below it. Decorators drift less because the framework reads the real routes and types.

| Question | Annotations in Code | Hand Written YAML |
|---|---|---|
| Where do docs live? | Next to each handler | In one openapi.yaml file |
| How is it reviewed? | Hidden inside code diffs | A small diff anyone can read |
| Good fit | One team owning the API and client | Partners and teams who agree first |

The demo uses a third style. One route table holds each handler and its docs so the server and the spec share one source.

![A linted route table becomes one spec. The public file drops internal routes and the full spec needs a staff login](../images/swagger/generator.png)

*One table feeds the server and both specs.*

---

## 6. What Good Docs Look Like

Generated docs are only as good as the words you feed them.

| Part | Weak | Good |
|---|---|---|
| Summary | Missing or the operationId again | Place a wholesale order |
| Description | Empty | Pieces must be a multiple of 12 |
| Examples | string and 0 | Values a developer can send as they are |
| Error replies | Only 200 | Each 4xx with a code and an example body |
| Tags | Everything under default | Catalogue and Orders and Shops |

A new developer on day one asks these questions. Where is the sandbox and how do I get a test key? Which curl command works when pasted? What do auth failures and other errors look like? Which version should I use and what changed? Answer these in a short guide in `info.description` and track the time to a first successful call.

> **Golden Rule**
> 
> Docs are good when a stranger can make a correct first call without asking you anything.

---

## 7. Keeping Docs Safe in Production

Public docs are a map of your API. Draw only what you are happy for anyone to hold.

![Public docs call the sandbox while staff docs show every route behind a login](../images/swagger/public-staff.png)

*Two audiences get two specs from one source.*

- **Hide internal endpoints.** Flag them with `x-internal: true` and drop them from the public build or use `@ApiExcludeEndpoint()` in NestJS.
- **Put staff docs behind login.** Hidden from docs is not secure so each route still checks auth.
- **Aim Try it out at a sandbox.** The public spec lists only the sandbox server.
- **Never ship real keys.** Write `<your sandbox key>` and scan for live looking keys.
- **Guard the raw file too.** A locked `/docs` means nothing if `/openapi.json` serves everything.

> **Golden Rule**
> 
> Anything in public docs is open to the world. Strip internal routes and use placeholders where keys would go.

---

## 8. Versioned Docs for v1 and v2

After v2 ships many callers stay on v1 for months. They need both docs and a clear sign of which is current.

- Serve one spec per major version at its own URL.
- List both in the `urls` option for a dropdown. `urls.primaryName` picks the one that opens first.
- Mark old operations with `deprecated: true` so Swagger UI strikes them through.

```js
app.use("/docs", swaggerUi.serve, swaggerUi.setup(null, {
  explorer: true,
  swaggerOptions: {
    urls: [
      { url: "/openapi.json", name: "v2" },
      { url: "/v1/openapi.json", name: "v1 deprecated" },
    ],
  },
}));
```

The **API Deprecation** lesson covered sunset dates. This dropdown is often where callers first notice them.

---

## 9. A Real Story: The Try It Out Click That Emptied a Best Seller

Sawantwadi is a small town in Sindhudurg district on the Konkan coast of Maharashtra. Its craftsmen have carved and painted wooden toys and fruit for generations.

A firm there buys from 70 artisan families and sells to 180 gift shops. Thirty eight shops order through its API from their billing software. Founder Madhura Kerkar looks after the shops and developer Prathamesh Redkar built the API in Express.

In 2025 Prathamesh added `swagger-jsdoc` and served open Swagger UI at `/docs` on production. The scan picked up the admin routes too. To help shops test he wrote his own key with staff rights into the auth description. Half the operations had no summary and none listed an error. New shops took three weeks to connect and sent about 40 API emails a week.

Nine days before Diwali a developer at a gift chain in Mapusa thought the docs pointed at a test server. He pasted the key into Authorize and opened `PATCH /admin/stock/{sku}`. Then he pressed Execute with the example body. It set stock to zero for `TOY-MANGO-12` which was the painted mango set and the best seller of the season.

For nine hours every connected shop saw the set as sold out. Sixty four orders for about 3,100 pieces worth about ₹2.6 lakh went to other suppliers. The admin route checked the key correctly but the key itself had leaked.

![Before the fix open docs on production showed admin routes and a real staff key and setup took three weeks. After it the docs moved to the sandbox with placeholder keys and setup took four days](../images/swagger/story.png)

*The API was fine. Its docs handed out a key to the back room.*

Madhura and Prathamesh closed the leak first and fixed the docs next.

> 💡 **Step by Step**
> 
> - Prathamesh revoked the staff key within the hour and restored stock from the morning count.
> - Admin routes got an internal flag. The public spec drops them and the full spec sits behind staff login.
> - Public docs moved to the sandbox host so Try it out cannot touch real stock.
> - Madhura and two shop developers rewrote every summary and added examples and 4xx replies and tags.
> - A docs lint in CI fails a route with no summary or no 4xx reply or a live looking key.
> - The v1 and v2 specs share one dropdown with v1 marked deprecated.

The next five shops connected in about four days each and API emails fell to about six a week.

---

## 10. Serve Swagger Docs in Node.js

This demo keeps the toy API routes in one table with each handler beside its docs. A docs lint runs and then a tiny generator builds the specs. The `/docs` page loads Swagger UI from a CDN but the demo only prints the start of its HTML.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const SHOP_KEY = "demo-shop-key";
const STAFF_TOKEN = "demo-staff-token";

const products = [
  { sku: "TOY-MANGO-12", name: "Painted mango set of 12", category: "fruit", pricePerPiece: 85 },
  { sku: "TOY-CHESS-01", name: "Wooden chess set", category: "game", pricePerPiece: 640 },
];
const stock = new Map([["TOY-MANGO-12", 340], ["TOY-CHESS-01", 6]]);
const orders = new Map([["ORD-1042", { id: "ORD-1042", sku: "TOY-MANGO-12", pieces: 48, status: "packed" }]]);
const err = (code, message) => ({ code, message });
const NO_KEY = { description: "Missing or wrong shop key", example: err("no_key", "send your shop key as a Bearer token") };

const info = {
  title: "Wooden Toy Wholesale API",
  auth: "Send your shop key as a Bearer token. Ask support for a sandbox key.",
};

const VERSIONS = {
  v1: { version: "1.4.0", note: "Deprecated. Use v2 for new work." },
  v2: { version: "2.0.0", note: "Current version." },
};

const routes = [
  {
    version: "v1", method: "get", path: "/products", id: "listProductsV1", tags: ["Catalogue"], deprecated: true,
    summary: "List wooden toys on sale",
    description: "Older list without stock counts.",
    responses: {
      200: { description: "Toys on sale", example: [{ sku: "TOY-MANGO-12", name: "Painted mango set of 12", price: 85 }] },
      400: { description: "Unknown category", example: err("bad_category", "category must be fruit, animal or game") },
    },
  },
  {
    version: "v1", method: "post", path: "/orders", id: "placeOrderV1", tags: ["Orders"], deprecated: true, auth: true,
    summary: "Place a wholesale order",
    description: "Older order call with a qty field.",
    body: { sku: "TOY-MANGO-12", qty: 48 },
    responses: {
      201: { description: "Order placed", example: { id: "ORD-1043", status: "placed" } },
      401: NO_KEY,
    },
  },
  {
    version: "v2", method: "get", path: "/products", id: "listProducts", tags: ["Catalogue"],
    summary: "List wooden toys on sale",
    description: "Each toy with its wholesale price per piece in rupees and the pieces in stock.",
    query: [{ name: "category", schema: { type: "string", enum: ["fruit", "animal", "game"] } }],
    responses: {
      200: { description: "Toys on sale", example: [{ sku: "TOY-MANGO-12", name: "Painted mango set of 12", pricePerPiece: 85, inStock: 340 }] },
      400: { description: "Unknown category", example: err("bad_category", "category must be fruit, animal or game") },
    },
    handle: ({ query }) => {
      const category = query.get("category");
      if (category && !["fruit", "animal", "game"].includes(category)) return [400, err("bad_category", "category must be fruit, animal or game")];
      return [200, products.filter((p) => !category || p.category === category).map((p) => ({ ...p, inStock: stock.get(p.sku) }))];
    },
  },
  {
    version: "v2", method: "post", path: "/orders", id: "placeOrder", tags: ["Orders"], auth: true,
    summary: "Place a wholesale order",
    description: "Reserves stock for one toy. Pieces must be a multiple of 12.",
    body: { sku: "TOY-MANGO-12", pieces: 48 },
    responses: {
      201: { description: "Order placed", example: { id: "ORD-1043", status: "placed" } },
      400: { description: "Pieces not a multiple of 12", example: err("bad_pieces", "pieces must be a multiple of 12") },
      401: NO_KEY,
      409: { description: "Not enough stock", example: err("short_stock", "only 6 pieces left") },
    },
    handle: ({ body }) => {
      if (!Number.isInteger(body.pieces) || body.pieces % 12 !== 0) return [400, err("bad_pieces", "pieces must be a multiple of 12")];
      const left = stock.get(body.sku) ?? 0;
      if (body.pieces > left) return [409, err("short_stock", `only ${left} pieces left`)];
      stock.set(body.sku, left - body.pieces);
      return [201, { id: "ORD-1043", status: "placed" }];
    },
  },
  {
    version: "v2", method: "get", path: "/orders/{orderId}", id: "getOrder", tags: ["Orders"], auth: true,
    summary: "Read one order",
    description: "The order with its status. A shop sees only its own orders.",
    responses: {
      200: { description: "The order", example: { id: "ORD-1042", sku: "TOY-MANGO-12", pieces: 48, status: "packed" } },
      401: NO_KEY,
      404: { description: "No such order for this shop", example: err("not_found", "no order ORD-9999") },
    },
    handle: ({ params }) => (orders.has(params.orderId) ? [200, orders.get(params.orderId)] : [404, err("not_found", `no order ${params.orderId}`)]),
  },
  {
    version: "v2", method: "get", path: "/shops/me", id: "getMyShop", tags: ["Shops"], auth: true,
    summary: "Read your shop profile",
    description: "The shop name and city and the credit limit in rupees.",
    responses: {
      200: { description: "Your shop", example: { name: "Toy Corner", city: "Pune", creditLimit: 50000 } },
      401: NO_KEY,
    },
  },
  {
    version: "v2", method: "patch", path: "/admin/stock/{sku}", id: "setStock", tags: ["Stock"], auth: true, internal: true,
    summary: "Set stock for one toy",
    description: "Staff only. Overwrites the pieces in stock.",
    body: { inStock: 120 },
    responses: {
      200: { description: "Stock saved", example: { sku: "TOY-MANGO-12", inStock: 120 } },
      404: { description: "Unknown toy", example: err("not_found", "no toy TOY-XYZ") },
    },
  },
  {
    version: "v2", method: "post", path: "/admin/prices/publish", id: "publishPrices", tags: ["Stock"], auth: true, internal: true,
    summary: "Publish the new price list",
    description: "Staff only. Sends new prices to every shop.",
    responses: {
      202: { description: "Publishing started", example: { job: "PRICE-77" } },
      409: { description: "A publish is already running", example: err("busy", "price job PRICE-76 is running") },
    },
  },
];

const nameOf = (r) => `${r.method.toUpperCase()} /${r.version}${r.path}`;
const LIVE_KEY = /\b[a-z]{2}_live_[A-Za-z0-9]{8,}/;

const lint = (list, docsInfo) => {
  const problems = [];
  for (const r of list) {
    if (!r.summary?.trim()) problems.push(`${nameOf(r)} has no summary`);
    if (!Object.keys(r.responses).some((code) => code >= 400 && code < 500)) problems.push(`${nameOf(r)} documents no 4xx error response`);
    for (const [code, x] of Object.entries(r.responses)) if (x.example === undefined) problems.push(`${nameOf(r)} response ${code} has no example`);
  }
  const leak = JSON.stringify({ docsInfo, list }).match(LIVE_KEY);
  if (leak) problems.push(`docs text holds a live looking key ${leak[0].slice(0, 8)}...`);
  return problems;
};

const buildSpec = (version, includeInternal = false) => {
  const list = routes.filter((r) => r.version === version && (includeInternal || !r.internal));
  const paths = {};
  for (const r of list) {
    const pathParams = [...r.path.matchAll(/{(\w+)}/g)].map((m) => ({ name: m[1], in: "path", required: true, schema: { type: "string" } }));
    const parameters = [...pathParams, ...(r.query ?? []).map((q) => ({ ...q, in: "query" }))];
    paths[r.path] ??= {};
    paths[r.path][r.method] = {
      operationId: r.id,
      summary: r.summary,
      description: r.description,
      tags: r.tags,
      ...(r.deprecated && { deprecated: true }),
      ...(parameters.length && { parameters }),
      ...(r.auth && { security: [{ shopKey: [] }] }),
      ...(r.body && { requestBody: { required: true, content: { "application/json": { example: r.body } } } }),
      responses: Object.fromEntries(
        Object.entries(r.responses).map(([code, x]) => [code, { description: x.description, content: { "application/json": { example: x.example } } }]),
      ),
    };
  }
  return {
    openapi: "3.1.0",
    info: { title: info.title, version: VERSIONS[version].version, description: VERSIONS[version].note },
    servers: [{ url: `https://sandbox.example.com/${version}`, description: "Sandbox with test data" }],
    tags: [...new Set(list.flatMap((r) => r.tags))].map((name) => ({ name })),
    paths,
    components: { securitySchemes: { shopKey: { type: "http", scheme: "bearer", description: info.auth } } },
  };
};

const docsHtml = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Wooden Toy API docs</title>
<link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui.css">
<script src="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui-bundle.js"></script>
<script src="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui-standalone-preset.js"></script>
</head>
<body>
<div id="swagger-ui"></div>
<script>
window.ui = SwaggerUIBundle({
  urls: [{ url: "/openapi.json", name: "v2" }, { url: "/v1/openapi.json", name: "v1 deprecated" }],
  "urls.primaryName": "v2",
  dom_id: "#swagger-ui",
  presets: [SwaggerUIBundle.presets.apis, SwaggerUIStandalonePreset],
  layout: "StandaloneLayout",
});
</script>
</body>
</html>`;

const match = (pattern, actual) => {
  const a = pattern.split("/");
  const b = actual.split("/");
  if (a.length !== b.length) return null;
  const params = {};
  for (let i = 0; i < a.length; i++) {
    if (a[i].startsWith("{")) params[a[i].slice(1, -1)] = b[i];
    else if (a[i] !== b[i]) return null;
  }
  return params;
};

const send = (res, status, body, type = "application/json") => {
  res.writeHead(status, { "content-type": type });
  res.end(typeof body === "string" ? body : JSON.stringify(body));
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://docs.local");
  const auth = req.headers.authorization ?? "";
  if (url.pathname === "/docs") return send(res, 200, docsHtml, "text/html; charset=utf-8");
  if (url.pathname === "/openapi.json") return send(res, 200, buildSpec("v2"));
  if (url.pathname === "/v1/openapi.json") return send(res, 200, buildSpec("v1"));
  if (url.pathname === "/internal/openapi.json") {
    if (auth !== `Bearer ${STAFF_TOKEN}`) return send(res, 401, err("staff_only", "staff login needed"));
    return send(res, 200, buildSpec("v2", true));
  }
  let text = "";
  for await (const chunk of req) text += chunk;
  for (const r of routes) {
    const params = r.handle && req.method === r.method.toUpperCase() && match(`/${r.version}${r.path}`, url.pathname);
    if (!params) continue;
    if (r.auth && auth !== `Bearer ${SHOP_KEY}`) return send(res, 401, NO_KEY.example);
    const [status, body] = r.handle({ body: text ? JSON.parse(text) : {}, params, query: url.searchParams });
    return send(res, status, body);
  }
  send(res, 404, err("no_route", "no such route"));
});

await new Promise((done) => server.listen(0, done));
const base = `http://127.0.0.1:${server.address().port}`;
const call = async (path, { method = "GET", token, body } = {}) => {
  const headers = { "content-type": "application/json", ...(token && { authorization: `Bearer ${token}` }) };
  const res = await fetch(base + path, { method, headers, body: body && JSON.stringify(body) });
  return { status: res.status, type: res.headers.get("content-type"), text: await res.text() };
};

const showOps = (spec) => {
  for (const [path, ops] of Object.entries(spec.paths)) {
    for (const [method, op] of Object.entries(ops)) {
      const lock = op.security ? "key" : "   ";
      const flag = op.deprecated ? " deprecated" : "";
      console.log(`  ${`${method.toUpperCase()} ${path}`.padEnd(26)} ${op.summary.padEnd(27)} ${lock}  ${Object.keys(op.responses).join(" ")}${flag}`);
    }
  }
};

console.log("1. Docs lint on the draft route table");
const draft = routes.map((r) => (r.id === "getMyShop" ? { ...r, summary: "", responses: { 200: r.responses[200] } } : r));
const draftInfo = { ...info, auth: "Send your shop key as a Bearer token. Test with wk_live_DEMO7Q2X9K4M." };
const draftProblems = lint(draft, draftInfo);
for (const p of draftProblems) console.log(`  x ${p}`);
console.log(`  ${draftProblems.length} problems so CI stops the build`);

console.log("\n2. Docs lint after the fixes");
const fixedProblems = lint(routes, info);
console.log(`  ${routes.length} routes checked and ${fixedProblems.length} problems`);

console.log("\n3. GET /openapi.json is the public v2 spec");
const v2 = await call("/openapi.json");
const pub = JSON.parse(v2.text);
console.log(`  status ${v2.status} and content type ${v2.type}`);
console.log(`  openapi ${pub.openapi} version ${pub.info.version} server ${pub.servers[0].url}`);
console.log(`  tags ${pub.tags.map((t) => t.name).join(", ")}`);
const scheme = pub.components.securitySchemes.shopKey;
console.log(`  security scheme shopKey is ${scheme.type} ${scheme.scheme} so Swagger UI shows Authorize`);
showOps(pub);
const hidden = routes.filter((r) => r.internal);
const leaked = hidden.filter((r) => pub.paths[r.path]?.[r.method]);
console.log(`  internal routes in the public spec: ${leaked.length} of ${hidden.length}`);

console.log("\n4. GET /v1/openapi.json for callers still on v1");
const v1 = JSON.parse((await call("/v1/openapi.json")).text);
console.log(`  version ${v1.info.version} says "${v1.info.description}"`);
showOps(v1);

console.log("\n5. GET /internal/openapi.json is for staff only");
const noStaff = await call("/internal/openapi.json");
console.log(`  without a staff token: ${noStaff.status} ${noStaff.text}`);
const staff = JSON.parse((await call("/internal/openapi.json", { token: STAFF_TOKEN })).text);
const staffOps = Object.values(staff.paths).flatMap((ops) => Object.keys(ops)).length;
console.log(`  with a staff token: ${staffOps} operations including`);
showOps({ paths: Object.fromEntries(Object.entries(staff.paths).filter(([path]) => path.startsWith("/admin"))) });

console.log("\n6. GET /docs serves the Swagger UI page");
const page = await call("/docs");
const lines = page.text.split("\n");
console.log(`  status ${page.status} and content type ${page.type}`);
for (const line of lines.slice(0, 8)) console.log(`  | ${line}`);
console.log(`  | ... ${lines.length - 8} more lines start Swagger UI in the browser`);

console.log("\n7. The same route table answers real calls");
const samples = [
  ["GET", "/v2/products?category=fruit", "", {}],
  ["POST", "/v2/orders", "with no key", { body: { sku: "TOY-MANGO-12", pieces: 24 } }],
  ["POST", "/v2/orders", "for 24 chess sets", { token: SHOP_KEY, body: { sku: "TOY-CHESS-01", pieces: 24 } }],
  ["GET", "/v2/orders/ORD-1042", "", { token: SHOP_KEY }],
];
for (const [method, path, label, opts] of samples) {
  const res = await call(path, { method, ...opts });
  const route = routes.find((r) => r.method.toUpperCase() === method && match(`/${r.version}${r.path}`, path.split("?")[0]));
  const listed = String(res.status) in route.responses ? "yes" : "NO";
  console.log(`  ${`${method} ${path} ${label}`.trim().padEnd(34)} ${res.status} listed in docs: ${listed}`);
  console.log(`    ${res.text}`);
}

server.close();
```

Save the file as swagger_docs.mjs and run `node swagger_docs.mjs` in a terminal.

```plaintext
1. Docs lint on the draft route table
  x GET /v2/shops/me has no summary
  x GET /v2/shops/me documents no 4xx error response
  x docs text holds a live looking key wk_live_...
  3 problems so CI stops the build

2. Docs lint after the fixes
  8 routes checked and 0 problems

3. GET /openapi.json is the public v2 spec
  status 200 and content type application/json
  openapi 3.1.0 version 2.0.0 server https://sandbox.example.com/v2
  tags Catalogue, Orders, Shops
  security scheme shopKey is http bearer so Swagger UI shows Authorize
  GET /products              List wooden toys on sale         200 400
  POST /orders               Place a wholesale order     key  201 400 401 409
  GET /orders/{orderId}      Read one order              key  200 401 404
  GET /shops/me              Read your shop profile      key  200 401
  internal routes in the public spec: 0 of 2

4. GET /v1/openapi.json for callers still on v1
  version 1.4.0 says "Deprecated. Use v2 for new work."
  GET /products              List wooden toys on sale         200 400 deprecated
  POST /orders               Place a wholesale order     key  201 401 deprecated

5. GET /internal/openapi.json is for staff only
  without a staff token: 401 {"code":"staff_only","message":"staff login needed"}
  with a staff token: 6 operations including
  PATCH /admin/stock/{sku}   Set stock for one toy       key  200 404
  POST /admin/prices/publish Publish the new price list  key  202 409

6. GET /docs serves the Swagger UI page
  status 200 and content type text/html; charset=utf-8
  | <!doctype html>
  | <html lang="en">
  | <head>
  | <meta charset="utf-8">
  | <title>Wooden Toy API docs</title>
  | <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui.css">
  | <script src="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui-bundle.js"></script>
  | <script src="https://unpkg.com/swagger-ui-dist@5.17.14/swagger-ui-standalone-preset.js"></script>
  | ... 14 more lines start Swagger UI in the browser

7. The same route table answers real calls
  GET /v2/products?category=fruit    200 listed in docs: yes
    [{"sku":"TOY-MANGO-12","name":"Painted mango set of 12","category":"fruit","pricePerPiece":85,"inStock":340}]
  POST /v2/orders with no key        401 listed in docs: yes
    {"code":"no_key","message":"send your shop key as a Bearer token"}
  POST /v2/orders for 24 chess sets  409 listed in docs: yes
    {"code":"short_stock","message":"only 6 pieces left"}
  GET /v2/orders/ORD-1042            200 listed in docs: yes
    {"id":"ORD-1042","sku":"TOY-MANGO-12","pieces":48,"status":"packed"}
```

Here is what each part of the code does.

1. **routes.** Each operation with its docs and replies. Admin entries carry `internal: true`.
2. **lint.** Fails a missing summary or 4xx reply or example and scans all docs text for a live looking key.
3. **buildSpec.** Builds an OpenAPI 3.1 document and skips internal routes unless asked.
4. **The server.** Serves the docs page and both public specs and a staff spec that needs a token. Other paths reach the handlers.
5. **The checks.** Read each spec back over HTTP and confirm four API replies use documented statuses.

Notice that the draft fails on the two gaps from the story plus the key. The lint prints only part of the key so the build log cannot leak it again. The public spec has four operations and no admin routes while the staff spec has six.

Try these changes yourself.

1. Add `GET /admin/audit` without the internal flag and make the lint catch it.
2. Return 422 from placeOrder for an unknown sku and watch step 7 print NO.
3. List the production server only in the staff spec.

---

## 11. Common Mistakes

These mistakes turn helpful docs into a risk.

- Open Swagger UI on production with Try it out aimed at real data.
- A real key or token inside a description or example.
- Scanning every route file so admin routes show up for everyone.
- Locking `/docs` but leaving `/openapi.json` open.
- Summaries that repeat the operationId and no error replies.

---

## 12. Interview Questions

These come up when an interviewer asks how you document and publish an API.

| Question | Short Answer |
|---|---|
| How is Swagger different from OpenAPI? | OpenAPI is the specification. Swagger is the SmartBear brand for tools that read it. |
| What does Try it out do? | It sends a real HTTP request from the browser to the server in the spec and shows the curl and reply. |
| When does the Authorize button appear? | When the spec defines security schemes. The key entered there goes on Try it out calls. |
| How do you serve docs from Node? | Serve the spec at /openapi.json and Swagger UI at /docs with swagger-ui-express or swagger-ui-dist. |
| Swagger Codegen or OpenAPI Generator? | Both generate code from a spec. OpenAPI Generator is a 2018 community fork with more generators. |
| How do you protect docs in production? | Hide internal routes and put staff docs behind login. Aim Try it out at a sandbox and use placeholder keys. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Swagger is a set of tools and OpenAPI is the spec they read.
- Try it out sends real requests with the key from Authorize.
- Editor writes specs and the generators build code from them.
- A Node app serves /openapi.json and a /docs page that loads it.
- Good docs have summaries and examples and error replies and tags.
- Public docs hide internal routes and use a sandbox and placeholder keys.

The next lesson **Postman** shows how to save and share and run collections of these calls.
