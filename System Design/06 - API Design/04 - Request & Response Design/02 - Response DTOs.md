# Response DTOs

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/response-dtos

The quickest API code reads a row and sends it straight back with `res.json(tutor)`. The row holds the name and fee the screen needs. It also holds a password hash and staff notes and a phone number the screen never shows. Hiding a field in the app does not hide it from the network tab. A **response DTO** names exactly which fields leave the server for each use of the data.

![A tutor row with 19 columns passes through DTO mappers. The search list gets name and fee and stars. The profile adds the phone once paid. Staff get commission and flags. The password hash never leaves](../images/response-dtos/overview.png)

*One row feeds three shapes and some columns feed none.*

This lesson covers why raw rows should never go out and how to shape list and detail and staff views. You will fix one format for times and money and ids and lock each shape with tests. A story from Nanded shows a paid feature given away by its own API. Then you will run a leaking route and its fix.

---

## 1. Understanding the Words

These terms come up whenever a team decides what an API sends back.

- **Response DTO:** An object that lists which fields one endpoint returns and in what format.
- **ORM object:** A model instance from a library such as Prisma or Hibernate. Its JSON often holds every column and every loaded relation.
- **Excessive data exposure:** Sending more fields than the client needs and trusting it to hide them.
- **Derived field:** A value the server works out from stored data such as an average rating.
- **Minor units:** The smallest unit of a currency such as paise.
- **Contract test:** A test that fails when a response shape changes by accident.

> 💡 **Think of It Like This**
> 
> Think about the credit notebook at the provision store near your home. Every family on the street has a few lines in it. Beside the purchases the shopkeeper jots his wholesale rate and a small cross next to anyone who gets no more credit.
> 
> When you phone he reads out one number you owe. At month end he writes you a slip with each purchase and the total. He never hands you the notebook because the next lines belong to your neighbours. His son who keeps the accounts reads every page.
> 
> Every slip uses one layout. He moved to a phone app last year and the slips did not change.
> 
> **The notebook is your table and the rate and cross are internal fields. Handing it over is returning raw rows. The phone answer is a list item and the slip is a detail view with a derived total. His son gets the admin view. The fixed layout is your contract and the app move is a table change customers never see.**

---

## 2. Why Raw Rows Should Never Leave the Server

Most frameworks make returning a model a one line job. That line sends far more than the screen shows.

```js
app.get("/tutors", async (req, res) => {
  const tutors = await Tutor.findAll({
    where: { subject: req.query.subject },
    include: [{ model: Review, include: [User] }],
  });
  res.json(tutors);
});
```

The app draws a name and a fee and some stars. Here is part of one item that actually travels.

```json
{
  "id": 4101,
  "full_name": "Aparna Bhalerao",
  "phone": "9000041101",
  "home_address": "Lane 4 near the water tank",
  "password_hash": "$2b$10$Xc2LwQ8rT5yU1iO3pA6sDe",
  "fee_rupees": "600.00",
  "is_flagged": 0,
  "commission_pct": 18,
  "reviews": [
    { "stars": 5, "parent": { "full_name": "Madhav Tidke", "phone": "9000070001", "password_hash": "$2b$10$k9Qe..." } }
  ]
}
```

![Hashes allow offline guessing. Flags expose staff opinions. Reviews expose another person's phone. Column names tie apps to the schema](../images/response-dtos/leak.png)

*Every extra column has a price.*

- **Secrets.** A password hash can be attacked offline with no rate limit.
- **Internal flags.** Fraud scores and staff notes were never written for customers.
- **Other users' data.** A loaded relation pulls in a second person's row.
- **Coupling.** Apps read `full_name` directly so renaming a column breaks them.

OWASP called this Excessive Data Exposure in its 2019 API Top 10. In 2023 it merged with mass assignment into Broken Object Property Level Authorization.

> **Golden Rule**
> 
> Build every response from an allow list of fields. A column that no response DTO names never leaves the server.

---

## 3. What a Response DTO Looks Like

A response DTO is a plain type plus a mapper that copies fields by name.

```typescript
type TutorListItem = {
  id: string;
  displayName: string;
  subjects: string[];
  feePerHour: { amount: number; currency: "INR" };
  rating: number;
};

const toTutorListItem = (row: TutorRow): TutorListItem => ({
  id: row.public_id,
  displayName: shortName(row.full_name),
  subjects: row.subjects.split(",").map(subjectName),
  feePerHour: { amount: toPaise(row.fee_rupees), currency: "INR" },
  rating: Math.round((row.rating_sum / row.rating_count) * 10) / 10,
});
```

Only the mapper knows both the column names and the public names. A new column stays private because nothing copies it.

- **Block List**: Delete the hash in a toJSON hook or tag it with JsonIgnore. Each new secret column leaks until someone remembers.
- **Allow List**: Name each public field in a DTO. A new column stays private until someone adds it on purpose.

Django REST Framework shows the trap well. A serializer with fields set to `__all__` sends every column while a listed set sends only those.

---

## 4. One Shape per Use Case

A search list and a profile page need different amounts of data. Give each its own DTO.

![The list item has id and name and fee and rating. The parent profile adds a bio and the phone after payment. Staff also get commission and flags. Red cells are sensitive](../images/response-dtos/views.png)

*Each screen gets the fields it draws.*

List items stay small because they repeat. A page of 100 tutors at about 220 bytes each is 22 KB. Never load relations for a list unless every item needs them.

Field selection and expansion let one endpoint serve more than one shape.

```plaintext
GET /v2/tutors?subject=maths&fields=id,displayName,rating
GET /v2/tutors/tut_8Hq2?expand=reviews
```

Google APIs call the first idea a partial response and JSON:API calls it sparse fieldsets. Stripe uses `expand[]` to inline a related object that would otherwise arrive as an id. A fields parameter may only pick from what the DTO allows and never from the raw row.

---

## 5. Formatting Rules Every Client Can Trust

Web and Android and iOS clients all parse your values. Fix one format for each kind and use it everywhere.

![Raw rows send a time with no zone and money with no currency and bare ids and codes. The DTO sends UTC and paise with INR and quoted ids and words](../images/response-dtos/formats.png)

*One format per kind of value.*

| Value | Rule | Why |
|---|---|---|
| Time | ISO 8601 in UTC ending in Z | A string with no zone is read as local time on each device |
| Money | Integer minor units with a currency code | Floats cannot hold 0.1 exactly so totals drift |
| Ids | Always strings | JavaScript loses digits above 2^53 |
| Enums | Stable lowercase words | A code like 2 means nothing and words survive internal changes |
| Booleans | true or false | Typed clients refuse 0 and 1 |

Stripe sends amounts as integers in the smallest unit with a currency field. PayPal sends a decimal string with a currency code which also avoids floats. Twitter added `id_str` next to every numeric id because JavaScript clients rounded its 64 bit ids.

Never rename or reuse an enum value once clients have seen it. Document that clients must handle values they do not know yet.

---

## 6. Computed and Derived Fields

Some fields are not stored anywhere. The server works them out so that every client shows the same answer.

| Derived Field | Worked Out From |
|---|---|
| rating such as 4.6 | Rating sum divided by rating count |
| displayName such as Aparna B. | The full name trimmed for a public list |

Without them the Android app shows 4.13 while the website shows 4.1 and parents wonder which is right.

- Derived fields are read only and the request DTO must refuse them.
- Keep expensive values out of list items or store them when the data changes.
- Send timestamps and let clients write phrases like 2 hours ago since cached replies go stale.

---

## 7. Different Views for Different Roles

A parent and a support agent may open the same tutor. The agent needs commission and complaint flags while the parent must never see them.

```js
app.get("/v2/tutors/:id", async (req, res) => {
  const tutor = await Tutor.findOne({ where: { public_id: req.params.id } });
  if (!tutor) return res.status(404).json({ error: "No such tutor" });
  if (req.user.role === "staff") return res.json(toStaffView(tutor));
  const paid = await hasBoughtContact(req.user.id, tutor.public_id);
  res.json(toTutorDetail(tutor, paid));
});
```

| Field | Parent Who Has Not Paid | Parent Who Paid | Staff |
|---|---|---|---|
| displayName and rating and bio | Yes | Yes | Yes |
| contact with full name and phone | Sent as null | Yes | Yes |
| commissionPct and flagged and adminNote | No | No | Yes |

Pick the view on the server from the verified token. Separate DTO types per role read better than one type full of optional fields. Which records a caller may open is a separate object level check.

> **Golden Rule**
> 
> Never send the staff view and let the app hide the extra fields. Anything in the reply belongs to whoever reads the network tab.

---

## 8. One Naming Style Across Every Endpoint

Clients learn your API once. Every naming surprise costs them a bug.

| Inconsistent | Consistent |
|---|---|
| created_on here and createdDate there | createdAt everywhere |
| tutorID and tutor_id and tid | tutorId everywhere |
| active and ACTIVE and Active | Lowercase words only |
| verified on one resource and isVerified on another | One boolean style everywhere |

- Pick camelCase or snake_case for the whole API. Google's JSON style guide uses camelCase while Stripe and GitHub use snake_case.
- Use the same name and type for the same idea on every endpoint.

---

## 9. The DTO Is a Contract Tests Can Lock

Once clients read a field you cannot quietly change it. A test should catch the change before a release does.

```js
import assert from "node:assert/strict";

const LIST_ITEM_KEYS = ["displayName", "feePerHour", "id", "rating", "subjects"];
const FORBIDDEN = /password|otp|secret|address|admin_note|commission/i;

const items = await getJson("/v2/tutors?subject=maths");
for (const item of items) {
  assert.deepEqual(Object.keys(item).sort(), LIST_ITEM_KEYS);
}
assert.equal(FORBIDDEN.test(JSON.stringify(items)), false);
```

- An exact key check catches a field that slipped in through a careless spread.
- A forbidden word scan is a second net for secrets in nested objects.
- Adding a field is usually safe. Removing or renaming one or changing its type needs a new version as Module 5 explains.

How a DTO becomes bytes is the next lesson. A shared wrapper around every reply comes in Standard Response Structure.

---

## 10. A Real Story: The Phone Numbers Parents Were Paying For

Nanded on the Godavari is known for the Hazur Sahib gurdwara. Families there also spend heavily on tuition for board exams.

A startup there ran a home tutor marketplace with about 2,300 tutors. Parents browsed for free and paid ₹149 to see a tutor's phone number. Founder Sudhir Kendre had taught maths in Nanded schools for 26 years. Developer Vaibhavi Sonwane built the API with an ORM in five weeks.

The search screen drew a padlock over each phone number. The list route returned ORM objects with their reviews loaded and each review carried the parent's full user row.

Paid contact views had settled at about 1,100 a month. In July they fell to 380. Three women tutors told Sudhir that strangers had called them at night. A rival tuition bureau was selling a spreadsheet of every tutor for ₹50.

Vaibhavi opened the network tab. Each list item carried the phone and home address and password hash plus staff notes. A script had read all 2,300 tutors in 23 calls. The reviews had leaked the phones of 6,400 parents too.

![ORM objects carry phone and address. A rival bureau reads 2,300 tutors in 23 calls and sells the list for 50 rupees. Paid views fall from 1,100 to 380](../images/response-dtos/story.png)

*The padlock was only drawn on the screen.*

The old Android app read `full_name` straight from the columns so the first patch had to keep that raw name.

> 💡 **Step by Step**
> 
> - That night the v1 list was cut to the six fields the old app read.
> - Every tutor and parent in those replies had to set a new password.
> - Vaibhavi wrote DTOs for the list item and the parent profile and the staff view.
> - The phone moved into a contact object filled only after payment.
> - Fees became paise with a currency and times became UTC and status became words.
> - A contract test checked the keys of every public reply and scanned for phone and hash.

A page of 100 tutors shrank from about 1.2 MB to 22 KB. Paid views climbed back to about 1,050 a month by October and the old route was switched off after eight weeks.

---

## 11. Fix a Leaking Response in Node.js

This demo runs a tutor API with a leaking v1 route and v2 routes built on response DTOs. Then it adds a column and checks which replies change.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const SUBJECTS = { MATH: "maths", PHY: "physics", CHEM: "chemistry" };
const STATUS = { 1: "active", 2: "paused", 3: "suspended" };

const users = new Map([
  [7001, { id: 7001, full_name: "Madhav Tidke", phone: "9000070001", password_hash: "$2b$10$k9QeT1vXq0sY3zP4mN8uLe", otp_secret: "JBSWY3DPEHPK3PXP", role_cd: 1 }],
  [7002, { id: 7002, full_name: "Kirti Ingole", phone: "9000070002", password_hash: "$2b$10$Hn4cR7wZp2bV6xM1qL9tYa", otp_secret: "MFRGGZDFMZTWQ2LK", role_cd: 1 }],
]);

const tutors = [
  { id: 4101, public_id: "tut_8Hq2", full_name: "Aparna Bhalerao", phone: "9000041101", home_address: "Lane 4 near the water tank", password_hash: "$2b$10$Xc2LwQ8rT5yU1iO3pA6sDe", otp_secret: "KRSXG5CTMVRXEZLU", subjects: "MATH,PHY", fee_rupees: "600.00", bio: "Maths and physics for Classes 9 to 12", rating_sum: 46, rating_count: 10, status_cd: 1, is_flagged: 0, commission_pct: 18, admin_note: null, last_seen: "2026-11-10 21:15:00" },
  { id: 4102, public_id: "tut_3Lm7", full_name: "Nitin Gavhane", phone: "9000041102", home_address: "Plot 12 behind the bus depot", password_hash: "$2b$10$Pa7GhJ3kL0zX5cV8bN2mQo", otp_secret: "ONSWG4TFOQ4TCMBR", subjects: "MATH", fee_rupees: "450.50", bio: "Board exam maths for Classes 8 to 10", rating_sum: 33, rating_count: 8, status_cd: 1, is_flagged: 1, commission_pct: 15, admin_note: "Two complaints about late arrival", last_seen: "2026-11-09 18:40:00" },
];

const reviews = [
  { id: 9001, tutor_id: 4101, parent_id: 7001, stars: 5, text: "Clear and patient" },
  { id: 9002, tutor_id: 4102, parent_id: 7002, stars: 4, text: "Good with board papers" },
];

const TOKENS = { tok_madhav: { userId: 7001, role: "parent" }, tok_kirti: { userId: 7002, role: "parent" }, tok_staff: { userId: 1, role: "staff" } };
const contactsBought = new Set(["7001:tut_8Hq2"]);

const toUtc = (local) => new Date(`${local.replace(" ", "T")}+05:30`).toISOString().replace(".000Z", "Z");
const money = (rupees) => ({ amount: Math.round(Number(rupees) * 100), currency: "INR" });
const shortName = (full) => {
  const [first, last] = full.split(" ");
  return `${first} ${last[0]}.`;
};

const toListItem = (t) => ({
  id: t.public_id,
  displayName: shortName(t.full_name),
  subjects: t.subjects.split(",").map((s) => SUBJECTS[s]),
  feePerHour: money(t.fee_rupees),
  rating: Math.round((t.rating_sum / t.rating_count) * 10) / 10,
});

const toDetail = (t, paid) => ({
  ...toListItem(t),
  reviewCount: t.rating_count,
  bio: t.bio,
  status: STATUS[t.status_cd],
  lastSeenAt: toUtc(t.last_seen),
  contact: paid ? { fullName: t.full_name, phone: t.phone } : null,
});

const toStaffView = (t) => ({
  ...toDetail(t, true),
  commissionPct: t.commission_pct,
  flagged: t.is_flagged === 1,
  adminNote: t.admin_note,
});

const withReviews = (t) => ({
  ...t,
  reviews: reviews.filter((r) => r.tutor_id === t.id).map((r) => ({ ...r, parent: users.get(r.parent_id) })),
});
const bySubject = (name) => tutors.filter((t) => t.subjects.split(",").some((s) => SUBJECTS[s] === name));

const handle = (path, query, caller) => {
  if (path === "/v1/tutors") return [200, bySubject(query.get("subject")).map(withReviews)];
  if (path === "/v2/tutors") return [200, bySubject(query.get("subject")).filter((t) => t.status_cd === 1).map(toListItem)];
  const match = path.match(/^\/v2\/tutors\/(tut_\w+)$/);
  const tutor = match && tutors.find((t) => t.public_id === match[1]);
  if (!tutor) return [404, { error: "No such tutor" }];
  if (caller.role === "staff") return [200, toStaffView(tutor)];
  return [200, toDetail(tutor, contactsBought.has(`${caller.userId}:${tutor.public_id}`))];
};

const server = http.createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const caller = TOKENS[(req.headers.authorization ?? "").replace("Bearer ", "")];
  const [status, body] = caller ? handle(url.pathname, url.searchParams, caller) : [401, { error: "Log in first" }];
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
});

const SENSITIVE = ["password_hash", "otp_secret", "phone", "home_address", "admin_note", "commission_pct", "is_flagged"];
const leaks = (value, path = "") => {
  if (Array.isArray(value)) return value.flatMap((v, i) => leaks(v, `${path}[${i}]`));
  if (!value || typeof value !== "object") return [];
  return Object.entries(value).flatMap(([k, v]) => {
    const here = path ? `${path}.${k}` : k;
    return [...(SENSITIVE.includes(k) ? [here] : []), ...leaks(v, here)];
  });
};

let base = "";
const get = async (path, token) => {
  const res = await fetch(base + path, { headers: { Authorization: `Bearer ${token}` } });
  const text = await res.text();
  return { status: res.status, bytes: Buffer.byteLength(text), body: JSON.parse(text), text };
};
const show = (label, r, withBytes = false) => console.log(`${label}  ->  ${r.status}${withBytes ? `  ${r.bytes} bytes` : ""}`);
const sameKeys = (obj, keys) => JSON.stringify(Object.keys(obj).sort()) === JSON.stringify([...keys].sort());

const LIST_KEYS = ["id", "displayName", "subjects", "feePerHour", "rating"];
const DETAIL_KEYS = [...LIST_KEYS, "reviewCount", "bio", "status", "lastSeenAt", "contact"];

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. v1 sends the ORM objects ==");
  const v1 = await get("/v1/tutors?subject=maths", "tok_madhav");
  show("GET /v1/tutors?subject=maths as Madhav", v1, true);
  console.log(`   ${JSON.stringify(v1.body[0])}`);
  console.log(`   sensitive paths in item 0: ${leaks(v1.body[0]).join("  ")}`);

  console.log("\n== 2. v2 sends list item DTOs ==");
  const v2 = await get("/v2/tutors?subject=maths", "tok_madhav");
  show("GET /v2/tutors?subject=maths as Madhav", v2, true);
  for (const item of v2.body) console.log(`   ${JSON.stringify(item)}`);

  console.log("\n== 3. One tutor and three callers ==");
  const paid = await get("/v2/tutors/tut_8Hq2", "tok_madhav");
  show("GET /v2/tutors/tut_8Hq2 as Madhav who paid for the contact", paid);
  console.log(`   ${JSON.stringify(paid.body)}`);
  const locked = await get("/v2/tutors/tut_8Hq2", "tok_kirti");
  show("GET /v2/tutors/tut_8Hq2 as Kirti who did not pay", locked);
  console.log(`   ${JSON.stringify(locked.body)}`);
  const staff = await get("/v2/tutors/tut_3Lm7", "tok_staff");
  show("GET /v2/tutors/tut_3Lm7 as staff", staff);
  console.log(`   ${JSON.stringify(staff.body)}`);

  console.log("\n== 4. Contract checks on v2 ==");
  console.log(`list item keys match the contract   ${v2.body.every((item) => sameKeys(item, LIST_KEYS))}`);
  console.log(`profile keys match the contract     ${sameKeys(locked.body, DETAIL_KEYS)}`);
  const found = [...leaks(v2.body), ...leaks(locked.body)];
  console.log(`sensitive paths in the list and the locked profile   ${found.length ? found.join("  ") : "none"}`);

  console.log("\n== 5. A new column lands in the tutors table ==");
  for (const t of tutors) t.aadhaar_number = `5555 0000 ${t.id}`;
  const v1After = await get("/v1/tutors?subject=maths", "tok_madhav");
  const v2After = await get("/v2/tutors?subject=maths", "tok_madhav");
  const gained = Object.keys(v1After.body[0]).filter((k) => !(k in v1.body[0]));
  console.log(`v1 item 0 gained   ${gained.join("  ")}  ->  "${v1After.body[0].aadhaar_number}"`);
  console.log(`v2 list unchanged  ${v2After.text === v2.text}`);

  console.log("\n== 6. Why ids travel as strings ==");
  console.log(`sent as a number   1379823457891234567`);
  console.log(`read back          ${JSON.parse('{"id":1379823457891234567}').id}`);
  console.log(`sent as a string   ${JSON.parse('{"id":"1379823457891234567"}').id}`);

  server.close();
  server.closeAllConnections();
});
```

Save the file as response_dtos.mjs and run `node response_dtos.mjs` in a terminal.

```plaintext
== 1. v1 sends the ORM objects ==
GET /v1/tutors?subject=maths as Madhav  ->  200  1411 bytes
   {"id":4101,"public_id":"tut_8Hq2","full_name":"Aparna Bhalerao","phone":"9000041101","home_address":"Lane 4 near the water tank","password_hash":"$2b$10$Xc2LwQ8rT5yU1iO3pA6sDe","otp_secret":"KRSXG5CTMVRXEZLU","subjects":"MATH,PHY","fee_rupees":"600.00","bio":"Maths and physics for Classes 9 to 12","rating_sum":46,"rating_count":10,"status_cd":1,"is_flagged":0,"commission_pct":18,"admin_note":null,"last_seen":"2026-11-10 21:15:00","reviews":[{"id":9001,"tutor_id":4101,"parent_id":7001,"stars":5,"text":"Clear and patient","parent":{"id":7001,"full_name":"Madhav Tidke","phone":"9000070001","password_hash":"$2b$10$k9QeT1vXq0sY3zP4mN8uLe","otp_secret":"JBSWY3DPEHPK3PXP","role_cd":1}}]}
   sensitive paths in item 0: phone  home_address  password_hash  otp_secret  is_flagged  commission_pct  admin_note  reviews[0].parent.phone  reviews[0].parent.password_hash  reviews[0].parent.otp_secret

== 2. v2 sends list item DTOs ==
GET /v2/tutors?subject=maths as Madhav  ->  200  260 bytes
   {"id":"tut_8Hq2","displayName":"Aparna B.","subjects":["maths","physics"],"feePerHour":{"amount":60000,"currency":"INR"},"rating":4.6}
   {"id":"tut_3Lm7","displayName":"Nitin G.","subjects":["maths"],"feePerHour":{"amount":45050,"currency":"INR"},"rating":4.1}

== 3. One tutor and three callers ==
GET /v2/tutors/tut_8Hq2 as Madhav who paid for the contact  ->  200
   {"id":"tut_8Hq2","displayName":"Aparna B.","subjects":["maths","physics"],"feePerHour":{"amount":60000,"currency":"INR"},"rating":4.6,"reviewCount":10,"bio":"Maths and physics for Classes 9 to 12","status":"active","lastSeenAt":"2026-11-10T15:45:00Z","contact":{"fullName":"Aparna Bhalerao","phone":"9000041101"}}
GET /v2/tutors/tut_8Hq2 as Kirti who did not pay  ->  200
   {"id":"tut_8Hq2","displayName":"Aparna B.","subjects":["maths","physics"],"feePerHour":{"amount":60000,"currency":"INR"},"rating":4.6,"reviewCount":10,"bio":"Maths and physics for Classes 9 to 12","status":"active","lastSeenAt":"2026-11-10T15:45:00Z","contact":null}
GET /v2/tutors/tut_3Lm7 as staff  ->  200
   {"id":"tut_3Lm7","displayName":"Nitin G.","subjects":["maths"],"feePerHour":{"amount":45050,"currency":"INR"},"rating":4.1,"reviewCount":8,"bio":"Board exam maths for Classes 8 to 10","status":"active","lastSeenAt":"2026-11-09T13:10:00Z","contact":{"fullName":"Nitin Gavhane","phone":"9000041102"},"commissionPct":15,"flagged":true,"adminNote":"Two complaints about late arrival"}

== 4. Contract checks on v2 ==
list item keys match the contract   true
profile keys match the contract     true
sensitive paths in the list and the locked profile   none

== 5. A new column lands in the tutors table ==
v1 item 0 gained   aadhaar_number  ->  "5555 0000 4101"
v2 list unchanged  true

== 6. Why ids travel as strings ==
sent as a number   1379823457891234567
read back          1379823457891234600
sent as a string   1379823457891234567
```

Here is what each part of the code does.

1. **tutors and reviews.** Rows as a driver returns them with snake_case columns and a local time and a decimal fee string.
2. **withReviews.** Attaches the parent's full row to each review like an ORM include.
3. **toUtc and money and shortName.** The formatting rules from section 5.
4. **toListItem and toDetail and toStaffView.** Three DTOs where each builds on the last.
5. **leaks.** Lists the path of every sensitive key in a reply.
6. **Part 5.** Adds an `aadhaar_number` column and fetches both lists again.

Notice the ten sensitive paths in the v1 item including the phone and hash of Madhav who only wrote a review. The v2 list is under a fifth of the size. Kirti gets an empty contact while Madhav sees the number he bought. The new column leaks through v1 at once while v2 stays byte for byte the same.

Try these changes yourself.

1. Add joinedAt to the detail DTO and watch the contract check fail.
2. Support a fields parameter on the v2 list that only picks from the list item keys.
3. Give staff a list route that adds flagged to each item.

---

## 12. Common Mistakes

These mistakes put private data on the wire without anyone noticing.

- Returning `res.json(row)` or an ORM object from the handler.
- Hiding sensitive fields in the app instead of the reply.
- Sending loaded relations in full inside a list.
- Using one shape for lists and detail pages and admin screens.
- Sending money as floats and times without a zone.
- Sending 64 bit ids as JSON numbers.

---

## 13. Interview Questions

Interviewers use these to see whether you think about what leaves your API.

| Question | Short Answer |
|---|---|
| What is a response DTO? | An object listing the fields one endpoint returns and their format. |
| Why not return the ORM entity directly? | It leaks secrets and related rows and ties clients to column names. |
| What is excessive data exposure? | Sending more than the client needs and trusting it to hide the rest. OWASP now files it under API3. |
| How should an API send money? | Integer minor units with a currency code or a decimal string with a code. Never a float. |
| Why send ids as strings? | JavaScript rounds numbers above 2^53. |
| How do admins get more fields? | The server picks a staff DTO from the verified role. |
| How do you stop a response shape changing by accident? | A contract test on exact keys plus a forbidden field scan. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Raw rows and ORM objects leak secrets and flags and other people's data.
- A response DTO names every field that leaves the server.
- Lists are small and details fuller and staff views add private fields.
- Times are UTC in ISO 8601 and money is minor units with a currency.
- Ids are strings and enums are stable words and derived fields come from the server.
- One naming style everywhere and contract tests lock each shape.

The next lesson **Data Serialization** looks at how these DTOs become JSON or binary bytes and back again.
