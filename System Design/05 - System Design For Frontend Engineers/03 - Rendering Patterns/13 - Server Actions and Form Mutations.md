# Server Actions and Form Mutations

*System Design For Frontend Engineers › Rendering Patterns*

Source: https://algorithmxlr8.io/frontend-system-design/server-actions-and-form-mutations

Reading data is only half of a frontend. Users also change things. They place orders and edit profiles and post comments. Each change used to need the same plumbing. You wrote an API route and a fetch call and a loading flag and error handling. Then you refreshed every list that still showed the old data. **Server Actions** let a form call a function on the server directly. The framework creates the endpoint and sends the request. It can return fresh page data in the same reply. The form can even work before any JavaScript has loaded.

![A shopkeeper taps Place order. The placeOrder function runs on the server and checks the session and the input. It saves the order only once. A fresh orders list comes back in the same reply](../images/server-actions-and-form-mutations/overview.png)

*One function call from the form. One reply with the result and fresh data.*

This lesson explains what a Server Action is and what happens when a form calls one. It covers pending states and errors and the guards every mutation needs. You will read how a towel maker in Solapur stopped shipping duplicate orders. A demo then compares a hand written API route with a guarded action and shows what happens before JavaScript loads.

---

## 1. Understanding Server Actions

These terms come up whenever a team talks about mutations in a server first app.

- **Mutation:** Any change to data on the server such as placing an order or deleting a comment.
- **Server Action:** An async function that runs on the server and can be called from a form or an event handler. React calls the general idea a Server Function.
- **use server:** The directive that marks a function or a whole file of functions as callable from the browser.
- **Progressive enhancement:** Building the form so it works as plain HTML first and gets better once JavaScript runs.
- **Pending state:** What the form shows while the action is running such as a disabled button.
- **Revalidation:** Telling the framework that cached data for a page is stale so the next render reads it again.
- **Form key:** A one time id placed in the form so the server can spot the same submission arriving twice.

> 💡 **Think of It Like This**
> 
> Think about booking a cooking gas cylinder by SMS. You type a short message in a fixed format and send it to the agency number. It works from the cheapest phone with no app at all. The company app does the same booking with a nicer screen and a spinner while it waits.
> 
> Behind both the agency checks your consumer number before it books anything. If you send the message twice by mistake it sees the booking already open and does not send two cylinders. A reply comes back with a booking number and your booking history shows the new entry.
> 
> **The SMS in a fixed format is the plain HTML form that works without JavaScript. The app is the same form once JavaScript has loaded. The agency's own check is validation inside the action. Spotting the open booking is the form key. The reply with a booking number is the action's result and the updated history is revalidation.**

---

## 2. From API Route to Server Action

Here is the old way. A Client Component catches the submit and posts JSON to a route that someone also has to write.

```js
"use client";
import { useState } from "react";

export default function ReorderForm({ shopId }) {
  const [saving, setSaving] = useState(false);
  async function onSubmit(event) {
    event.preventDefault();
    setSaving(true);
    const body = JSON.stringify(Object.fromEntries(new FormData(event.target)));
    const res = await fetch("/api/orders", { method: "POST", headers: { "Content-Type": "application/json" }, body });
    setSaving(false);
    if (!res.ok) alert("Could not place the order");
  }
  return <form onSubmit={onSubmit}>{/* fields */}</form>;
}
```

With a Server Action the function lives in a file marked use server. The form calls it through useActionState which passes the previous result as the first argument.

```js
"use server";
import { revalidatePath } from "next/cache";
import { getSession } from "../lib/session";
import { db } from "../lib/db";

export async function placeOrder(prevState, formData) {
  const session = await getSession();
  if (!session) return { error: "Please log in again" };
  const shopId = formData.get("shopId");
  if (shopId !== session.shopId) return { error: "This shop is not yours" };
  const qty = Number(formData.get("qty"));
  if (!Number.isInteger(qty) || qty < 1 || qty > 500) return { error: "Quantity must be 1 to 500" };
  const formKey = formData.get("formKey");
  const order = await db.order.upsert({
    where: { formKey },
    update: {},
    create: { formKey, shopId, item: formData.get("item"), qty },
  });
  revalidatePath("/orders");
  return { orderId: order.id };
}
```

| Step | Hand Written Route | Server Action |
|---|---|---|
| Endpoint | You write and name it | The framework creates it |
| Request | fetch with JSON you build | React posts the form data for you |
| Loading flag | useState you manage | useFormStatus or useActionState |
| Works without JavaScript | No | Yes when the action is a server function |
| Fresh data afterwards | You refetch each list | Revalidate and the reply carries it |

The idea is older than React. Remix route actions and SvelteKit form actions work the same way. A form posts to the server and the page comes back fresh.

---

## 3. What Happens When the Form Is Submitted

The build registers each function marked use server under an id. Client code never gets the function body. It gets a small reference that knows the id.

![The shopkeeper submits the form. If the bundle has loaded React posts the action id and data. If not the browser sends a plain form POST. Either way the same action runs on the server and the page shows fresh data](../images/server-actions-and-form-mutations/paths.png)

*Two roads to the same function. The form works before and after hydration.*

1. **With JavaScript.** React sends a POST with the action id and the form data. The framework finds the function and runs it. In Next.js the reply can carry the return value together with fresh Server Component output for the page.
2. **Before JavaScript.** React writes a hidden field into the form that names the action. The browser sends a normal form POST and the framework runs the same action and answers with the page.
3. **Afterwards.** Calling `revalidatePath` or `revalidateTag` in Next.js marks cached data as stale. A `redirect` can send the user to the new order page.

This also means every action is a public POST endpoint. Anyone who finds its id can call it with any data. The form in the browser is not a security boundary.

---

## 4. Pending States and Errors

React 19 added hooks that cover the states a form passes through.

| Hook | What It Gives You | Typical Use |
|---|---|---|
| useFormStatus | Whether the parent form is submitting | Disable the button and change its label |
| useActionState | The last result from the action | Show an error or the new order number |
| useOptimistic | A temporary value shown until the server answers | Add the order to the list at once |

```js
"use client";
import { useActionState } from "react";
import { useFormStatus } from "react-dom";
import { placeOrder } from "./actions";

function SubmitButton() {
  const { pending } = useFormStatus();
  return <button disabled={pending}>{pending ? "Placing order" : "Place order"}</button>;
}

export default function ReorderForm({ shopId, formKey }) {
  const [state, formAction] = useActionState(placeOrder, {}, "/orders/new");
  return (
    <form action={formAction}>
      <input type="hidden" name="shopId" value={shopId} />
      <input type="hidden" name="formKey" value={formKey} />
      <select name="item">
        <option value="towel-large">Terry towel large</option>
        <option value="chaddar-double">Double chaddar</option>
      </select>
      <input name="qty" type="number" min="1" max="500" required />
      <SubmitButton />
      {state.error && <p role="alert">{state.error}</p>}
      {state.orderId && <p>Order {state.orderId} placed</p>}
    </form>
  );
}
```

The `useFormStatus` hook only reads the form it sits inside. That is why the button is its own small component. The third argument to `useActionState` is the page to show if the form is submitted before the bundle loads.

---

## 5. Keeping Mutations Safe

Browser checks make the form pleasant. Only checks inside the action keep the data correct.

![Anyone can post to the action so check the session and ownership. Input can skip the browser checks so validate every field again. Double taps and network retries need a pending button and a one time form key. Lists that still show old data need the changed pages revalidated](../images/server-actions-and-form-mutations/guards.png)

*Each risk has a guard and every guard lives inside the action.*

- **Checks in the Browser**: Fast feedback with no round trip. A required field and a number range help honest users. A script or an old cached page can skip them.
- **Checks in the Action**: The only checks you can trust. Read the user from the session and never from a form field. Validate types and ranges and ownership every time.

> **Golden Rule**
> 
> Treat every Server Action like a public API endpoint. Check who is calling and validate every field and make repeats harmless before you write anything.

---

## 6. A Real Story: Forty Towels Twice

Solapur is famous for its cotton chaddars and terry towels. A maker there sells wholesale to shops across Maharashtra and Karnataka. Shopkeepers place repeat orders from a reorder page on their phones and often from the back of a busy shop with a weak signal.

The reorder form was a Client Component that posted JSON to an API route. On a slow network the Place order button seemed to do nothing for a few seconds. Many shopkeepers tapped it again. The warehouse then packed forty towels twice and the extra bundle came back at the maker's cost. The recent orders list on the same page still showed the old list after a successful order. Some shopkeepers took that as a failure and ordered again. Founder Shrikant Gaikwad saw about thirty duplicate orders a week and asked frontend developer Ashwini Deshmukh to fix the form.

Ashwini also found that the only quantity check lived in the browser. An order for zero bundles had once reached the warehouse after a script error skipped that check.

> 💡 **Step by Step**
> 
> - She moved order placing into a placeOrder Server Action and wired the form to it with useActionState.
> - She read the shop from the session inside the action and checked the item and quantity there too.
> - She put a one time form key in a hidden field when the page rendered. The action saved an order only for a key it had never seen.
> - She gave the submit button useFormStatus so it turned into Placing order and stayed disabled until the reply came.
> - She revalidated the orders page inside the action so recent orders updated in the same reply.
> - She tested the form with JavaScript turned off and it still placed orders as a plain POST.

![Duplicate orders in a week fell from about 30 to none. The recent orders list went from showing old data until a reload to updating in the same reply. Before the bundle loaded the form used to reload the page and drop the order and now it works as a plain POST. Quantity checks moved from only the browser to both the browser and the action](../images/server-actions-and-form-mutations/story.png)

*Fewer moving parts and every guard in one place.*

Calls asking whether an order went through dropped sharply. The API route and its client fetch code were deleted.

---

## 7. Watch the Guards Work in Code

This demo runs a small placeOrder function against an in memory database. It compares a hand written route with no guards against a guarded action. It also submits before JavaScript loads and sends four hand made requests that skip the form.

The code needs Node.js 18 or newer and uses no packages.

```js
const ITEMS = { "towel-large": "Terry towel large", "chaddar-double": "Double chaddar" };
const SESSION = { userId: "u_17", shopId: "shop_42" };

function freshServer() {
  const db = { orders: [], keys: new Map() };

  function placeOrder(session, form) {
    if (!session) return { error: "please log in again" };
    if (form.get("shopId") !== session.shopId) return { error: "this shop is not yours" };
    const qty = Number(form.get("qty"));
    if (!Number.isInteger(qty) || qty < 1 || qty > 500) return { error: "quantity must be a whole number from 1 to 500" };
    if (!ITEMS[form.get("item")]) return { error: "unknown item" };
    const key = form.get("formKey");
    if (key && db.keys.has(key)) return { orderId: db.keys.get(key), repeat: true };
    const orderId = db.orders.length + 1;
    db.orders.push({ orderId, item: form.get("item"), qty });
    if (key) db.keys.set(key, orderId);
    return { orderId };
  }

  const ordersPage = () => db.orders.map((o) => `#${o.orderId} ${ITEMS[o.item]} x ${o.qty}`);
  return { db, placeOrder, ordersPage };
}

const orderForm = (fields) => {
  const form = new FormData();
  for (const [k, v] of Object.entries({ shopId: "shop_42", item: "towel-large", qty: "40", ...fields })) if (v !== undefined) form.append(k, v);
  return form;
};

const show = (list) => (list.length ? list.join(" | ") : "no orders yet");

function apiRouteWithFetch() {
  console.log("A. Hand written API route called with fetch from a click handler");
  const server = freshServer();
  const screen = server.ordersPage();
  for (const tap of [1, 2]) {
    const result = server.placeOrder(SESSION, orderForm({ formKey: undefined }));
    console.log(`  tap ${tap}  POST /api/orders  saved order #${result.orderId}  screen shows ${show(screen)}`);
  }
  console.log(`  database now holds ${server.db.orders.length} orders for one intended order\n`);
}

function serverAction() {
  console.log("B. Server action with a pending button and a form key and a refresh");
  const server = freshServer();
  const form = orderForm({ formKey: "k_9f2" });
  let pending = false;
  let screen = server.ordersPage();
  const submit = (label) => {
    if (pending) return console.log(`  ${label}  button is disabled while pending so nothing is sent`);
    pending = true;
    const result = server.placeOrder(SESSION, form);
    screen = server.ordersPage();
    console.log(`  ${label}  action placeOrder  ${result.repeat ? `same key so order #${result.orderId} is returned again` : `saved order #${result.orderId}`}  screen shows ${show(screen)}`);
  };
  submit("tap 1");
  submit("tap 2");
  pending = false;
  submit("retry after a lost reply");
  console.log(`  database now holds ${server.db.orders.length} order\n`);
}

function beforeJavaScript() {
  console.log("C. The bundle has not loaded yet");
  const server = freshServer();
  const result = server.placeOrder(SESSION, orderForm({ formKey: "k_3c1", item: "chaddar-double", qty: "25" }));
  console.log(`  browser sends a plain form POST  server runs placeOrder and saves order #${result.orderId}`);
  console.log(`  server answers with the page HTML  screen shows ${show(server.ordersPage())}\n`);
}

function handMadeRequests() {
  console.log("D. Requests that skip the form and hit the action directly");
  const server = freshServer();
  const attempts = [
    ["no session", null, orderForm({})],
    ["quantity -40", SESSION, orderForm({ qty: "-40" })],
    ["another shop's id", SESSION, orderForm({ shopId: "shop_7" })],
    ["made up item", SESSION, orderForm({ item: "silk-saree" })],
  ];
  for (const [label, session, form] of attempts) console.log(`  ${label.padEnd(18)} rejected: ${server.placeOrder(session, form).error}`);
  console.log(`  database still holds ${server.db.orders.length} orders`);
}

apiRouteWithFetch();
serverAction();
beforeJavaScript();
handMadeRequests();
```

Save the file as order_actions.mjs and run `node order_actions.mjs` in a terminal.

```plaintext
A. Hand written API route called with fetch from a click handler
  tap 1  POST /api/orders  saved order #1  screen shows no orders yet
  tap 2  POST /api/orders  saved order #2  screen shows no orders yet
  database now holds 2 orders for one intended order

B. Server action with a pending button and a form key and a refresh
  tap 1  action placeOrder  saved order #1  screen shows #1 Terry towel large x 40
  tap 2  button is disabled while pending so nothing is sent
  retry after a lost reply  action placeOrder  same key so order #1 is returned again  screen shows #1 Terry towel large x 40
  database now holds 1 order

C. The bundle has not loaded yet
  browser sends a plain form POST  server runs placeOrder and saves order #1
  server answers with the page HTML  screen shows #1 Double chaddar x 25

D. Requests that skip the form and hit the action directly
  no session         rejected: please log in again
  quantity -40       rejected: quantity must be a whole number from 1 to 500
  another shop's id  rejected: this shop is not yours
  made up item       rejected: unknown item
  database still holds 0 orders
```

Here is what each part of the code does.

1. **freshServer.** Builds an empty database and the placeOrder function with its session and input checks and its form key memory.
2. **orderForm.** Builds a FormData object like the one a browser sends.
3. **apiRouteWithFetch.** Two taps with no key and no refresh of the screen.
4. **serverAction.** A pending flag blocks the second tap and the form key makes a retry harmless. The screen reads fresh data after each call.
5. **beforeJavaScript and handMadeRequests.** A plain POST that still works and four requests that the checks reject.

Run A saves two orders while the screen still says there are none. Run B saves one order and shows it at once. Even a retry after a lost reply returns the same order number. Run D shows why the checks must live in the action. None of those requests came from the real form and all four were rejected.

Try these changes yourself.

1. Remove the formKey check and watch the retry in run B create a second order.
2. Allow qty up to 5000 and send 4000 in run D.
3. Drop the session check and see which request now gets through.

---

## 8. Common Mistakes

These mistakes cause most bugs in form mutations.

- Trusting a user id or shop id sent in a form field.
- Validating only in the browser.
- Leaving the button active while the action runs.
- Forgetting to revalidate the pages that show the changed data.
- Putting useFormStatus in the same component that renders the form.
- Building a form that only works through an onClick handler and never through a plain submit.

---

## 9. Interview Questions

These questions check whether you can design a safe and pleasant form mutation.

| Question | Short Answer |
|---|---|
| What is a Server Action? | An async server function marked use server that a form or event handler can call directly. |
| How does it reach the server? | React posts the action id and form data and the framework runs the matching function. |
| Can the form work without JavaScript? | Yes. React adds a hidden field that names the action so a native submit still reaches it. |
| Why must the action check the session? | Every action is a public POST endpoint that anyone can call with any data. |
| How do you stop duplicate orders? | Disable the button while pending and save only once per form key. |
| How does the list show the new order? | Revalidate the page inside the action so the reply carries fresh data. |
| What does useOptimistic do? | It shows a temporary value at once and replaces it when the server answers. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Server Actions let a form call a server function directly.
- The framework creates the endpoint and the reply can carry fresh data.
- Before JavaScript loads a native form submit still reaches the action.
- useFormStatus and useActionState and useOptimistic cover pending and results.
- Every action is public so check the session and validate every field.
- A form key makes double taps and retries harmless.

The next lesson **Resumability** shows a framework that skips hydration completely and picks up exactly where the server stopped.
