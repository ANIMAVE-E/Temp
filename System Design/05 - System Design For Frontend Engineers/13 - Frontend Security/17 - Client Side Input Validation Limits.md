# Client Side Input Validation Limits

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/client-side-input-validation-limits

**Accessible Forms and Error Messages** showed how to give users clear and kind feedback while they type. That feedback lives in the browser. Anything that lives in the browser can be edited or skipped by the person using it.

![Browser checks give fast feedback but an attacker skips them so the server runs the same rules and recomputes prices](../images/client-side-input-validation-limits/overview.png)

*Client checks help users and server checks protect the business.*

This lesson covers what attackers change in a request and why every rule must run again on the server. It also covers shared schemas and mass assignment. A Node script then sends tampered orders to a naive server and a safe one.

---

## 1. Understanding the Terms

Learn these words first.

- **Client validation:** Checks in the browser that catch typos early and save a round trip.
- **Server validation:** The same checks run on the server where the user cannot change them.
- **Tampering:** Editing a request before it reaches the server through dev tools or a proxy or curl.
- **IDOR:** Insecure direct object reference. The server trusts an id in the URL without checking who owns it.
- **Mass assignment:** Copying the whole request body into a record so extra fields like `role` slip in.
- **Idempotency key:** A unique value sent with a payment so a replayed request is not charged twice.

> 💡 **Think of It Like This**
> 
> Picture a scrap dealer on the edge of town. You bring a sack of old newspapers and say it weighs twelve kilos. You even hand him a slip with your own rate.
> 
> He smiles and puts the sack on his own scale. He pays from his own rate card. Your slip saved him a minute but it never decides the money.
> 
> **Your slip is client validation and his scale is server validation.** The shop that pays from the slip goes broke.

---

## 2. Why Client Checks Are Only for Experience

Client checks are a gift to honest users and nothing more.

They give instant errors and stop most bad requests before they cost a round trip. They do not stop anyone determined. A user can open dev tools and edit the DOM or change the JavaScript in the sources panel. A proxy tool can rewrite a request on its way out. Curl or Postman can call your API with no browser at all.

**Session Handling in SPAs** made the same point about route guards. A guard hides a page but the API behind it must still check the session. Validation follows the same rule.

> **Golden Rule**
> 
> Golden Rule: Treat every request as if it was typed by hand by a stranger. The server must be correct even when the frontend is deleted.

---

## 3. What Attackers Change

Most attacks edit a value the frontend assumed was fixed.

![Four values attackers change beside what the server does about each one in a two column grid](../images/client-side-input-validation-limits/tamper.png)

*Each tampered value has a server rule that ignores or rejects it.*

- **Prices and totals.** A cart that posts `total: 2400` can just as easily post `total: 2`.
- **Quantities and coupons.** A quantity of minus three turns a charge into a refund. A coupon checked only in the bundle can be skipped.
- **Hidden fields and flags.** A hidden input or an `isAdmin` flag in the body is just text the user can edit.
- **Ids in URLs.** Changing `/orders/71` to `/orders/72` is the classic IDOR.

---

## 4. Browser Rules That Are Easy to Skip

HTML attributes and disabled buttons feel like locks but they are only signs.

![Browser only rules such as maxlength and disabled buttons beside the simple way each one is skipped](../images/client-side-input-validation-limits/bypass.png)

*Every browser rule can be removed by the person using the browser.*

A `maxlength` of forty disappears when the attribute is deleted. An `accept` of images only means nothing once a script is renamed to `photo.png`. The server must read the file bytes and check its size. Hiding the admin button is fine for layout. Authorisation must still happen on the admin API for each call.

---

## 5. What the Server Must Do

The server owns every decision that touches money or data or access.

| Check | Server rule |
|---|---|
| Price | Look up each product in its own catalogue and ignore client prices |
| Fields | Run the full schema and drop any field not on the allow list |
| Ownership | Load the object and match its owner to the session user |
| Limits | Enforce length and size and rate limits per user |
| Payments | Require an idempotency key so retries never double charge |
| Mismatch | Log and alert when the client total differs from the server total |

A mismatch between the posted total and the real total is a strong signal. Honest browsers rarely produce one. Logging it lets the team spot tampering early.

---

## 6. One Schema for Both Sides

Writing the rules twice means they drift apart.

![One shared schema used by the client for instant errors and by the server on every request plus extra server checks](../images/client-side-input-validation-limits/schema.png)

*Sharing the schema gives the same rules and the server still runs them.*

Put a Zod schema or a similar one in a shared package. The form uses it for friendly errors. The API uses it before any other work.

```typescript
import { z } from "zod";

export const orderSchema = z
  .object({
    cartId: z.string().min(1),
    items: z.array(z.object({ sku: z.string(), qty: z.number().int().min(1).max(10) })).min(1),
    coupon: z.string().max(20).optional(),
    giftName: z.string().max(40).optional(),
  })
  .strip();

export function checkOnClient(form) {
  return orderSchema.safeParse(form);
}

export function checkOnServer(body) {
  const parsed = orderSchema.safeParse(body);
  if (!parsed.success) return { status: 400, error: parsed.error.issues[0].message };
  return { status: 200, data: parsed.data };
}
```

The `strip` call drops unknown keys which guards against mass assignment. Ownership and price lookups still need server code because the schema cannot see your database.

---

## 7. A Real Story: The Two Rupee Silver Lamp

A small online store in Karimnagar in Telangana sells silver filigree gifts across India.

Frontend lead Chaitali Lokhande owned checkout. Backend developer Pranit Raut built the order API. Darshana Bhagat handled payments and refunds.

> 💡 **Step by Step**
> 
> - Darshana noticed three silver lamps sold for two rupees each in one evening.
> - Chaitali found the cart posted its own total and the API charged it as sent.
> - Pranit moved pricing to the server and logged every total mismatch.
> - A week later an alert showed someone reading other carts by changing the id.
> - Pranit added an owner check and an allow list that dropped a sneaky `isAdmin` field.

![Three findings at the Karimnagar gift store with what was found and what changed](../images/client-side-input-validation-limits/story.png)

*Each fix moved a decision from the browser to the server.*

---

## 8. Tampered Orders in Node

This Node.js 18 script uses no packages. It sends seven orders to a naive server and a safe server with an in memory catalogue.

```js
const catalogue = {
  "filigree-box": { name: "Filigree box", price: 1200 },
  "silver-lamp": { name: "Silver lamp", price: 3500 },
};
const coupons = { FEST10: 10 };
const carts = { "cart-71": "user-chaitali", "cart-72": "user-pranit" };
const allowed = ["cartId", "items", "coupon", "giftName"];

function naiveServer(session, body) {
  const order = { ...body, owner: session.userId };
  return { ok: true, charged: order.total, note: order.isAdmin ? "admin order" : "order placed" };
}

function safeServer(session, body) {
  const unknown = Object.keys(body).filter((k) => !allowed.includes(k));
  const clean = Object.fromEntries(Object.entries(body).filter(([k]) => allowed.includes(k)));
  if (carts[clean.cartId] !== session.userId) return { ok: false, reason: "cart belongs to another user" };
  if (typeof clean.giftName === "string" && clean.giftName.length > 40) return { ok: false, reason: "gift name over 40 characters" };
  let subtotal = 0;
  for (const item of clean.items || []) {
    const product = catalogue[item.sku];
    if (!product) return { ok: false, reason: "unknown product " + item.sku };
    if (!Number.isInteger(item.qty) || item.qty < 1 || item.qty > 10) return { ok: false, reason: "quantity must be 1 to 10" };
    subtotal += product.price * item.qty;
  }
  if (clean.coupon && !(clean.coupon in coupons)) return { ok: false, reason: "invalid coupon" };
  const off = clean.coupon ? Math.round((subtotal * coupons[clean.coupon]) / 100) : 0;
  const note = unknown.length ? "ignored fields " + unknown.join(" ") : "order placed";
  return { ok: true, charged: subtotal - off, note };
}

const session = { userId: "user-chaitali" };
const base = { cartId: "cart-71", items: [{ sku: "filigree-box", qty: 2, price: 1200 }], total: 2400 };

const cases = [
  ["honest order", base],
  ["edited price and total", { ...base, items: [{ sku: "filigree-box", qty: 2, price: 1 }], total: 2 }],
  ["negative quantity", { ...base, items: [{ sku: "silver-lamp", qty: -3, price: 3500 }], total: -10500 }],
  ["isAdmin true in body", { ...base, isAdmin: true, role: "admin", total: 0 }],
  ["another user cart", { ...base, cartId: "cart-72" }],
  ["long gift name", { ...base, giftName: "A".repeat(500) }],
  ["fake coupon", { ...base, coupon: "FREE100", total: 0 }],
];

const show = (r) => (r.ok ? "accepted charged Rs " + r.charged + " (" + r.note + ")" : "rejected (" + r.reason + ")");

for (const [label, body] of cases) {
  console.log(label);
  console.log("  naive: " + show(naiveServer(session, body)));
  console.log("  safe:  " + show(safeServer(session, body)));
}
```

Save it as checkout.mjs and run `node checkout.mjs` to see this output.

```plaintext
honest order
  naive: accepted charged Rs 2400 (order placed)
  safe:  accepted charged Rs 2400 (ignored fields total)
edited price and total
  naive: accepted charged Rs 2 (order placed)
  safe:  accepted charged Rs 2400 (ignored fields total)
negative quantity
  naive: accepted charged Rs -10500 (order placed)
  safe:  rejected (quantity must be 1 to 10)
isAdmin true in body
  naive: accepted charged Rs 0 (admin order)
  safe:  accepted charged Rs 2400 (ignored fields total isAdmin role)
another user cart
  naive: accepted charged Rs 2400 (order placed)
  safe:  rejected (cart belongs to another user)
long gift name
  naive: accepted charged Rs 2400 (order placed)
  safe:  rejected (gift name over 40 characters)
fake coupon
  naive: accepted charged Rs 0 (order placed)
  safe:  rejected (invalid coupon)
```

The naive server charged two rupees and even minus ten thousand five hundred. The safe server charged the catalogue price every time it accepted. It rejected the bad quantity and the stranger's cart and the long name and the fake coupon.

---

## 9. Common Mistakes

These show up in many checkout reviews.

- **Trusting the posted total.** Always price on the server from your own data.
- **Validating only in the form.** Curl never loads your form.
- **Spreading the body into the record.** Use an allow list of fields.
- **Checking login but not ownership.** Being logged in does not mean the order is yours.
- **Treating a disabled button as access control.** The API must refuse the call itself.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Why keep client validation at all? | It gives fast feedback and fewer bad requests. |
| Can client checks stop an attacker? | No because requests can be sent without the browser. |
| How should a checkout get the price? | From the server catalogue and never from the request. |
| What is IDOR? | Trusting an object id without checking its owner. |
| How do you stop mass assignment? | Accept only allow listed fields from the body. |
| Why share one schema? | Same rules on both sides with the server as the final judge. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Client validation is for user experience and never for security.
- Attackers edit prices and quantities and flags and ids.
- The server recomputes prices and checks owners for every object.
- Share one schema but always run it on the server.
- Log mismatches and use idempotency keys for payments.

The next lesson is **Third Party Script Risks**.
