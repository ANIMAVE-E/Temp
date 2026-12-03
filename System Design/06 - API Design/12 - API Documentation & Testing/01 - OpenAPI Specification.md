# OpenAPI Specification

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/openapi-specification

Every API has to tell callers what it accepts and what it returns. Many teams keep that in a wiki page that goes stale within months. The **OpenAPI Specification** is a standard format for writing that contract in YAML or JSON. One file lists every path and input and reply with exact types. People read it as documentation and tools read it to check requests and build clients and catch breaking changes.

![One openapi.yaml file feeds docs and request validation and generated clients and server stubs and lint and a CI diff](../images/openapi-specification/overview.png)

*Write the contract once and let people and tools read the same file.*

This lesson covers the parts of an OpenAPI document and how `$ref` reuses them. It gives a short history from Swagger 2.0 to 3.1 and compares design first with code first. Then come the jobs a spec automates and how to keep it in sync. A tamarind trader in Jagdalpur shows what drift costs. Last you will validate requests and diff two specs in plain Node.js.

---

## 1. Understanding the Words

These terms appear in every OpenAPI file and every review of one.

- **OpenAPI Specification:** A language neutral standard for describing an HTTP API in YAML or JSON.
- **OpenAPI document:** One file written to that standard. Teams call it the spec.
- **Operation:** One HTTP method on one path such as POST on `/orders`.
- **operationId:** A unique name for an operation that generated clients use as the method name.
- **Schema:** The type and fields and limits of a value written in JSON Schema.
- **Components:** A shared shelf of reusable schemas and replies and parameters.
- **$ref:** A pointer such as `#/components/schemas/Lot` to a part stored elsewhere.
- **Design first and code first:** Writing the spec before the code or producing it from the code.

> 💡 **Think of It Like This**
> 
> Think about a handloom unit that weaves silk sarees on a jacquard loom. Before any thread goes on the loom a pattern maker draws the design on graph paper. Each small square says which colour goes where. The buyer asks for changes while they still cost only an eraser.
> 
> A mango motif in the border is drawn once and every other spot just says repeat motif A. The workshop also has a rule that no design may be wider than the 600 hooks of the loom. A card puncher turns the approved graph into punched cards that drive the loom. The master weaver checks the cloth against the graph. When a new design arrives he lays it over the old one and spots the missing border line.
> 
> **The graph is the OpenAPI document and approving it before weaving is design first. Motif A is a component and each repeat note is a $ref. The house rule is the lint style guide and the punched cards are generated code. Checking the cloth is validation and laying two designs together is a spec diff.**

---

## 2. What an OpenAPI Document Holds

An OpenAPI document is a tree with a few keys at the top. Every document needs `openapi` and `info` and an API also lists its `paths`.

| Key | What It Holds |
|---|---|
| openapi | The version of the standard such as 3.1.0 |
| info | The API title and its own version and contact |
| servers | Base URLs such as production and sandbox |
| paths | Every path with its operations |
| components | Reusable schemas and responses and parameters and security schemes |
| webhooks | Calls your API makes to clients. New in 3.1 |

Here is the top of a spec with one operation.

```plaintext
openapi: 3.1.0
info:
  title: Tamarind Buyer API
  version: 1.4.0
  contact:
    email: api@example.com
servers:
  - url: https://api.example.com/v1
    description: Production
  - url: https://sandbox.example.com/v1
    description: Sandbox for new buyers
security:
  - buyerKey: []
tags:
  - name: Orders
    description: Place and track orders
paths:
  /orders:
    post:
      operationId: placeOrder
      tags: [Orders]
      summary: Place an order for one lot
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: "#/components/schemas/OrderRequest"
      responses:
        "201":
          description: Order placed
          content:
            application/json:
              schema:
                $ref: "#/components/schemas/Order"
        "400":
          $ref: "#/components/responses/Error"
```

Note that `info.version` is the version of your API and not of the standard.

![The placeOrder operation under paths points by $ref to a schema and a response stored under components](../images/openapi-specification/anatomy.png)

*Operations describe the call and point into components for the shapes.*

---

## 3. Operations and Their Inputs and Outputs

Each operation describes one call completely. Here is the lot list with a query parameter and an example reply.

```plaintext
/lots:
  get:
    operationId: listLots
    tags: [Lots]
    parameters:
      - name: form
        in: query
        required: false
        schema:
          type: string
          enum: [whole, deseeded, block]
      - $ref: "#/components/parameters/Limit"
    responses:
      "200":
        description: Lots on sale today
        content:
          application/json:
            schema:
              type: array
              items:
                $ref: "#/components/schemas/Lot"
            examples:
              twoLots:
                value:
                  - { id: LOT-118, form: deseeded, pricePerKg: 96 }
                  - { id: LOT-121, form: block, pricePerKg: 104 }
      default:
        $ref: "#/components/responses/Error"
```

- **parameters.** Each has a name and an `in` of path or query or header or cookie. Path parameters must be required.
- **requestBody.** Keyed by media type with one schema for each.
- **responses.** Keyed by status code as a string and each needs a description. The `default` key covers codes not listed.
- **operationId.** Unique in the file and used as the client method name.
- **tags.** Group operations into docs sections and client classes such as OrdersApi.
- **examples.** Real looking values that docs show beside the schema.

List the error replies too. A spec with only 200 and 201 says nothing about the 400 every client meets on day one.

---

## 4. Components and $ref

Large APIs repeat the same shapes. Components store each shape once and `$ref` points to it.

```plaintext
components:
  schemas:
    OrderRequest:
      type: object
      required: [lotId, quantityKg, packing]
      properties:
        lotId: { type: string }
        quantityKg: { type: integer, minimum: 500 }
        packing: { type: string, enum: [jute_bag, carton] }
        deliveryPincode: { type: string, pattern: "^[1-9][0-9]{5}$" }
    Problem:
      type: object
      required: [title, status]
      properties:
        title: { type: string }
        status: { type: integer }
        errors: { type: array, items: { type: string } }
  parameters:
    Limit:
      name: limit
      in: query
      schema: { type: integer, minimum: 1, maximum: 100 }
  responses:
    Error:
      description: The request failed
      content:
        application/json:
          schema: { $ref: "#/components/schemas/Problem" }
  securitySchemes:
    buyerKey:
      type: apiKey
      in: header
      name: X-Api-Key
```

- A `$ref` is a JSON Pointer. The `#` means this file and each slash walks one level down.
- It can point into another file such as `./schemas/lot.yaml` to split a big spec.
- Fix a component once and every operation that points to it changes too.
- In 3.0 keys beside a `$ref` are ignored. In 3.1 a schema may add keywords next to it.
- Security schemes cover API keys and HTTP Basic or Bearer and OAuth 2.0 and OpenID Connect. Version 3.1 added mutual TLS.

> **Golden Rule**
> 
> Define each shape once in components and point to it with $ref. Two copies of one schema always drift apart.

---

## 5. From Swagger 2.0 to OpenAPI 3.1

The names still confuse people so here is the short history.

| Version | Year | What Changed |
|---|---|---|
| Swagger 2.0 | 2014 | Used host and basePath and definitions. Renamed OpenAPI 2.0 when the spec moved to the OpenAPI Initiative under the Linux Foundation |
| OpenAPI 3.0 | 2017 | Brought servers and components and requestBody with content keyed by media type |
| OpenAPI 3.1 | 2021 | Aligned schemas with JSON Schema `2020-12` and added webhooks. Type lists replaced nullable |

Swagger now names a family of tools while OpenAPI names the standard. Pick 3.1 for new work unless a tool you need reads only 3.0.

---

## 6. Design First Versus Code First

There are two ways to end up with a spec. The difference is who decides the shape and when.

- **Design First**: The spec is reviewed in a pull request before any handler exists. Client and server teams agree on names and errors while changes are cheap.
- **Code First**: Handlers come first and a library such as FastAPI or springdoc builds the spec from them. It is quick but whoever writes the handler decides the shape.

![A reviewed spec change lets the app team and the backend build in parallel before the server validates by it](../images/openapi-specification/design-first.png)

*Agree on the file first and both sides build at the same time.*

Design first pays off when several teams or partners depend on the API. A mobile team can start on day one with a mock server built from the spec. A 40 line YAML diff is easier to review than 400 lines of handlers.

Code first suits a small internal service with one client. Even then commit the generated spec and review its diff.

---

## 7. What a Machine Readable Spec Gives You

A spec that tools can read turns review comments into checks on every commit.

| Job | Example Tool | What It Catches |
|---|---|---|
| Request validation | express-openapi-validator | Bad bodies and parameters before the handler runs |
| Clients and server stubs | OpenAPI Generator | Wrong field names and types at compile time |
| Lint with a style guide | Spectral | Missing operationId or error replies and names that break house rules |
| Breaking change check | oasdiff | Removed fields and new required inputs |

The **Request Validation** lesson wrote its checks by hand. With a spec the rules come from one file.

```js
import express from "express";
import * as OpenApiValidator from "express-openapi-validator";

const app = express();
app.use(express.json());
app.use(OpenApiValidator.middleware({ apiSpec: "./openapi.yaml", validateRequests: true, validateResponses: true }));

app.post("/v1/orders", placeOrder);

app.use((err, req, res, next) => res.status(err.status ?? 500).json({ title: err.message, errors: err.errors }));
```

Check replies in tests and staging. A reply that breaks the spec is a server bug.

Spectral lints the spec itself with an OpenAPI ruleset plus your house rules in `.spectral.yaml`.

```plaintext
extends: ["spectral:oas"]
rules:
  operation-operationId: error
  operation-tags: error
  paths-kebab-case:
    description: Paths use lowercase words joined by hyphens
    severity: error
    given: $.paths[*]~
    then:
      function: pattern
      functionOptions:
        match: "^(/|[a-z0-9-]+|{[a-zA-Z0-9]+})+$"
  writes-document-400:
    description: Every write operation documents a 400 reply
    severity: warn
    given: $.paths[*][post,put,patch].responses
    then:
      field: "400"
      function: truthy
```

The **Backward Compatibility** lesson ran oasdiff on each pull request and the demo below builds a tiny version of it. Postman and contract tests can start from the same file and later lessons cover them.

---

## 8. Keeping the Spec and the Code in Sync

A spec that disagrees with the server is worse than none. Callers trust it and build the wrong thing.

- **One repository.** The spec changes in the same pull request as the code.
- **Validate traffic.** Requests in production and replies in tests.
- **Generate types.** Handlers stop compiling when the spec moves.
- **Code first teams commit the output.** CI fails when the exported spec differs from the committed one.
- **Serve the live spec.** A fixed URL such as `/openapi.json` shows what is running.

![A pull request passes lint and a safe diff and reply tests before the merge publishes the spec](../images/openapi-specification/ci.png)

*Each gate stops a different kind of drift.*

```bash
npx @stoplight/spectral-cli lint openapi.yaml --fail-severity=error
npx @openapitools/openapi-generator-cli generate -i openapi.yaml -g typescript-fetch -o clients/ts
git diff --exit-code clients/ts
```

The last line fails when someone edited the spec but did not regenerate the client.

> **Golden Rule**
> 
> The spec is part of the code. Review both in one pull request and let CI fail when they disagree.

---

## 9. A Real Story: The Pincode That Stopped Nine Buyers

Jagdalpur is the main town of Bastar in southern Chhattisgarh. Its forests are full of tamarind trees and its market is one of the largest for tamarind in India.

A trading firm there buys tamarind from about 2,400 forest collectors through 18 village centres. It presses the deseeded pulp into blocks for food processors in Hyderabad and Vijayawada and Chennai. Founder Rajkumari Mandavi grew up in a collector family. Developer Chandrakant Netam built the buyer API that 22 of its 34 processors use to order from their own software.

The API lived on a wiki page that Chandrakant updated when he remembered. A Vijayawada buyer took three weeks to connect because the page was wrong in 11 places.

The season opened in February 2025. Rajkumari wanted a delivery pincode on every order so trucks could be planned. Chandrakant made `deliveryPincode` required on `POST /orders`. The same release renamed `origin` to `collectionCentre` in the lot list. Neither change reached the wiki.

By Monday noon 9 of the 22 buyer systems were failing with a 400 their screens never showed. A Hyderabad processor's software crashed on the missing origin. Orders for 46 tonnes sat stuck for two days while staff typed 61 phone orders by hand and sent three to the wrong lot.

![Before the fix setup took 3 weeks and 9 of 22 buyers failed. After it setup took 4 days and CI stopped 6 breaking changes](../images/openapi-specification/story.png)

*The orders were fine. The contract around them was missing.*

Rajkumari asked for a contract that the code could not quietly ignore.

> 💡 **Step by Step**
> 
> - Chandrakant wrote `openapi.yaml` for all 14 operations from the handlers and a day of logs. He found 11 places where wiki and code disagreed.
> - The pincode went back to optional with a default from the saved address. The origin field came back beside collectionCentre.
> - Every change started as a pull request to the spec that Rajkumari and two buyer developers reviewed.
> - Spectral required an operationId and tags and a 400 reply and camelCase fields.
> - A diff against main blocked breaking changes.
> - The server validated requests against the spec and the centre app used generated types.

The next buyer from Chennai connected in four days with a generated client. CI stopped 6 breaking changes that season. When the pincode became required the next year buyers had 60 days of notice and no order failed.

---

## 10. Validate and Diff a Spec in Node.js

This demo keeps a small OpenAPI 3.1 document as a plain object. It resolves `$ref` pointers and validates six requests. Then it diffs version 1.0.0 against 1.1.0.

The code needs Node.js 18 or newer and uses no packages.

```js
const json = (schema) => ({ content: { "application/json": { schema } } });

const v1 = {
  openapi: "3.1.0",
  info: { title: "Tamarind Buyer API", version: "1.0.0" },
  servers: [{ url: "https://api.example.com/v1" }],
  paths: {
    "/lots": {
      get: {
        operationId: "listLots",
        tags: ["Lots"],
        parameters: [
          { name: "form", in: "query", schema: { type: "string", enum: ["whole", "deseeded", "block"] } },
          { $ref: "#/components/parameters/Limit" },
        ],
        responses: { 200: { description: "Lots on sale", ...json({ type: "array", items: { $ref: "#/components/schemas/Lot" } }) } },
      },
    },
    "/orders": {
      post: {
        operationId: "placeOrder",
        tags: ["Orders"],
        requestBody: { required: true, ...json({ $ref: "#/components/schemas/OrderRequest" }) },
        responses: { 201: { description: "Order placed", ...json({ $ref: "#/components/schemas/Order" }) } },
      },
    },
  },
  components: {
    parameters: {
      Limit: { name: "limit", in: "query", schema: { type: "integer", minimum: 1 } },
    },
    schemas: {
      Lot: {
        type: "object",
        properties: { id: { type: "string" }, form: { type: "string" }, pricePerKg: { type: "integer" }, origin: { type: "string" } },
      },
      OrderRequest: {
        type: "object",
        required: ["lotId", "quantityKg", "packing"],
        properties: {
          lotId: { type: "string" },
          quantityKg: { type: "integer", minimum: 500 },
          packing: { type: "string", enum: ["jute_bag", "carton"] },
          deliveryPincode: { type: "string", pattern: "^[1-9][0-9]{5}$" },
        },
      },
      Order: { type: "object", properties: { id: { type: "string" }, status: { type: "string" } } },
    },
  },
};

const resolve = (doc, ref) =>
  ref.slice(2).split("/").map((key) => key.replace(/~1/g, "/").replace(/~0/g, "~")).reduce((node, key) => node[key], doc);
const deref = (doc, node) => (node?.$ref ? deref(doc, resolve(doc, node.$ref)) : node);
const typeOf = (value) => (Array.isArray(value) ? "array" : Number.isInteger(value) ? "integer" : value === null ? "null" : typeof value);

const check = (doc, schema, value, at, errors) => {
  const s = deref(doc, schema);
  if (s.type && s.type !== typeOf(value)) {
    errors.push(`${at} must be ${s.type} but got ${typeOf(value)}`);
    return;
  }
  if (s.enum && !s.enum.includes(value)) errors.push(`${at} must be one of ${s.enum.join(", ")}`);
  if (s.minimum !== undefined && value < s.minimum) errors.push(`${at} must be at least ${s.minimum}`);
  if (s.pattern && !new RegExp(s.pattern).test(value)) errors.push(`${at} must match ${s.pattern}`);
  for (const name of s.required ?? []) if (value[name] === undefined) errors.push(`${at}.${name} is required`);
  for (const [name, sub] of Object.entries(s.properties ?? {})) if (value[name] !== undefined) check(doc, sub, value[name], `${at}.${name}`, errors);
};

const validate = (doc, method, path, { query = {}, body } = {}) => {
  const op = doc.paths[path]?.[method.toLowerCase()];
  if (!op) return [`${method} ${path} is not in the spec`];
  const errors = [];
  for (const param of (op.parameters ?? []).map((p) => deref(doc, p))) {
    const raw = query[param.name];
    if (raw === undefined) {
      if (param.required) errors.push(`query.${param.name} is required`);
      continue;
    }
    const value = param.schema.type === "integer" && /^-?\d+$/.test(raw) ? Number(raw) : raw;
    check(doc, param.schema, value, `query.${param.name}`, errors);
  }
  const bodySchema = op.requestBody?.content["application/json"].schema;
  if (bodySchema && body === undefined) errors.push("body is required");
  if (bodySchema && body !== undefined) check(doc, bodySchema, body, "body", errors);
  return errors;
};

const operations = (doc) =>
  new Map(Object.entries(doc.paths).flatMap(([path, item]) => Object.entries(item).map(([method, op]) => [`${method.toUpperCase()} ${path}`, op])));
const flat = (doc, schema) => {
  const s = deref(doc, schema);
  return s?.type === "array" ? flat(doc, s.items) : s;
};
const bodyOf = (doc, op) => flat(doc, op.requestBody?.content["application/json"].schema);
const replyOf = (doc, op) => flat(doc, Object.entries(op.responses).find(([code]) => code.startsWith("2"))[1].content["application/json"].schema);

const diff = (a, b) => {
  const found = [];
  const opsA = operations(a);
  const opsB = operations(b);
  for (const key of opsA.keys()) if (!opsB.has(key)) found.push(["BREAKING", `${key} was removed`]);
  for (const [key, opB] of opsB) {
    const opA = opsA.get(key);
    if (!opA) {
      found.push(["safe", `${key} is a new operation`]);
      continue;
    }
    const oldParams = new Map((opA.parameters ?? []).map((p) => deref(a, p)).map((p) => [p.name, p]));
    for (const param of (opB.parameters ?? []).map((p) => deref(b, p))) {
      const old = oldParams.get(param.name);
      if (!old) found.push([param.required ? "BREAKING" : "safe", `${key} adds ${param.required ? "required" : "optional"} parameter ${param.name}`]);
      else if (param.required && !old.required) found.push(["BREAKING", `${key} now requires parameter ${param.name}`]);
    }
    const inA = bodyOf(a, opA);
    const inB = bodyOf(b, opB);
    for (const name of Object.keys(inB?.properties ?? {})) {
      const required = inB.required?.includes(name);
      if (!inA?.properties?.[name]) found.push([required ? "BREAKING" : "safe", `${key} body adds ${required ? "required" : "optional"} field ${name}`]);
      else if (required && !inA.required?.includes(name)) found.push(["BREAKING", `${key} body now requires ${name}`]);
    }
    const outA = replyOf(a, opA);
    const outB = replyOf(b, opB);
    for (const name of Object.keys(outA.properties)) if (!outB.properties[name]) found.push(["BREAKING", `${key} reply drops field ${name}`]);
    for (const name of Object.keys(outB.properties)) if (!outA.properties[name]) found.push(["safe", `${key} reply adds field ${name}`]);
  }
  return found;
};

console.log("1. Resolve $ref pointers");
const limit = resolve(v1, "#/components/parameters/Limit");
console.log(`  #/components/parameters/Limit -> ${limit.in} parameter ${limit.name} of type ${limit.schema.type}`);
const orderRequest = resolve(v1, "#/components/schemas/OrderRequest");
console.log(`  #/components/schemas/OrderRequest -> required ${orderRequest.required.join(", ")}`);
console.log(`    and optional ${Object.keys(orderRequest.properties).filter((k) => !orderRequest.required.includes(k)).join(", ")}`);

console.log("\n2. Validate requests against v1");
const samples = [
  ["POST", "/orders", { body: { lotId: "LOT-118", quantityKg: 800, packing: "jute_bag" } }],
  ["POST", "/orders", { body: { lotId: "LOT-118", quantityKg: 200, packing: "sack" } }],
  ["POST", "/orders", { body: { quantityKg: "800", packing: "carton", deliveryPincode: "50003" } }],
  ["GET", "/lots", { query: { form: "deseeded", limit: "20" } }],
  ["GET", "/lots", { query: { form: "powder", limit: "ten" } }],
  ["DELETE", "/lots", {}],
];
for (const [method, path, input] of samples) {
  const query = input.query ? `?${new URLSearchParams(input.query)}` : "";
  const body = input.body ? ` ${JSON.stringify(input.body)}` : "";
  const errors = validate(v1, method, path, input);
  console.log(`${method} ${path}${query}${body}`);
  console.log(errors.length ? errors.map((e) => `  x ${e}`).join("\n") : "  ok");
}

const v2 = structuredClone(v1);
v2.info.version = "1.1.0";
v2.paths["/lots"].get.parameters.push({ name: "harvestYear", in: "query", schema: { type: "integer" } });
v2.components.schemas.Lot.properties.moisturePct = { type: "number" };
delete v2.components.schemas.Lot.properties.origin;
v2.components.schemas.OrderRequest.required.push("deliveryPincode");
v2.components.schemas.OrderRequest.properties.poNumber = { type: "string" };

console.log(`\n3. Diff v${v1.info.version} against v${v2.info.version}`);
const changes = diff(v1, v2);
for (const [level, text] of changes) console.log(`  ${level.padEnd(8)} ${text}`);
const breaking = changes.filter(([level]) => level === "BREAKING").length;
console.log(`  ${breaking} breaking and ${changes.length - breaking} safe so CI fails this pull request`);

console.log("\n4. An order from a v1 client checked against v2");
const oldOrder = samples[0][2];
console.log(validate(v2, "POST", "/orders", oldOrder).map((e) => `  x ${e}`).join("\n"));
```

Save the file as openapi_check.mjs and run `node openapi_check.mjs` in a terminal.

```plaintext
1. Resolve $ref pointers
  #/components/parameters/Limit -> query parameter limit of type integer
  #/components/schemas/OrderRequest -> required lotId, quantityKg, packing
    and optional deliveryPincode

2. Validate requests against v1
POST /orders {"lotId":"LOT-118","quantityKg":800,"packing":"jute_bag"}
  ok
POST /orders {"lotId":"LOT-118","quantityKg":200,"packing":"sack"}
  x body.quantityKg must be at least 500
  x body.packing must be one of jute_bag, carton
POST /orders {"quantityKg":"800","packing":"carton","deliveryPincode":"50003"}
  x body.lotId is required
  x body.quantityKg must be integer but got string
  x body.deliveryPincode must match ^[1-9][0-9]{5}$
GET /lots?form=deseeded&limit=20
  ok
GET /lots?form=powder&limit=ten
  x query.form must be one of whole, deseeded, block
  x query.limit must be integer but got string
DELETE /lots
  x DELETE /lots is not in the spec

3. Diff v1.0.0 against v1.1.0
  safe     GET /lots adds optional parameter harvestYear
  BREAKING GET /lots reply drops field origin
  safe     GET /lots reply adds field moisturePct
  BREAKING POST /orders body now requires deliveryPincode
  safe     POST /orders body adds optional field poNumber
  2 breaking and 3 safe so CI fails this pull request

4. An order from a v1 client checked against v2
  x body.deliveryPincode is required
```

Here is what each part of the code does.

1. **v1.** Two operations that point into components.
2. **resolve and deref.** Walk a JSON Pointer key by key and keep following `$ref` to a real node.
3. **check.** Tests type and enum and minimum and pattern and required fields and walks into nested properties.
4. **validate.** Finds the operation and turns query text into integers before the check.
5. **diff.** New required inputs and dropped reply fields are breaking. New optional inputs and new reply fields are safe.
6. **v2.** A `structuredClone` of v1 with five edits.

Notice that the third request reports all three problems at once. The diff calls v2 breaking although its number claims a minor release. Step 4 proves it because an order that passed under v1 fails under v2.

Try these changes yourself.

1. Add `additionalProperties: false` to OrderRequest and reject unknown fields.
2. Drop block from the form enum in v2 and flag a narrowed request enum as breaking.
3. Add `GET /orders/{orderId}` to v2 and see how the diff reports it.

---

## 11. Common Mistakes

These mistakes turn a useful contract into a file nobody trusts.

- Writing the spec once for a partner and never touching it again.
- Copying one schema into many operations instead of using a component.
- Listing only success replies so clients guess the error shape.
- Leaving out operationId so generated methods get names like postOrdersV1.
- Marking every field optional so any request passes.
- Reviewing handler code but never the spec diff.

---

## 12. Interview Questions

These come up whenever an interviewer asks how you document or govern an API.

| Question | Short Answer |
|---|---|
| What is the OpenAPI Specification? | A language neutral YAML or JSON format that describes an HTTP API with its paths and inputs and replies and auth. |
| Is OpenAPI the same as Swagger? | Swagger 2.0 was renamed OpenAPI 2.0. Swagger now names a set of tools. |
| What changed in 3.0 and 3.1? | 3.0 brought servers and components and requestBody. 3.1 aligned with JSON Schema and added webhooks. |
| What does $ref do? | It points to a part defined elsewhere so one schema is reused everywhere. |
| Design first or code first? | Design first when many teams depend on the API. Code first for a small internal service. |
| How do you keep the spec and code in sync? | Same repository and validation from the spec and generated types and CI that fails on drift. |
| How do you catch breaking changes? | Diff the new spec against main in CI and fail on removed fields or new required inputs. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- OpenAPI describes an HTTP API in one YAML or JSON file.
- Operations list parameters and a body and replies by status code.
- Components hold shared parts and $ref points to them.
- Swagger 2.0 became OpenAPI and 3.1 matches JSON Schema.
- Design first lets teams agree before code exists.
- CI checks keep the spec and the code from drifting apart.

The next lesson **Swagger** covers the tools that turn this file into a page where developers can read the API and try each call.
