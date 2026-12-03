# Client vs Server Responsibilities

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/client-vs-server-responsibilities

A frontend design is not only about what the screen shows. It is also about where each piece of work happens. Some work must run in the browser so the app feels instant. Some must run on the server because the browser cannot be trusted with it. Put a price check in the browser and someone will change the price. Put date formatting on the server and users see the wrong time. Put a search over twenty thousand items on a budget phone and the phone freezes. Getting this split right is a core part of every frontend round.

![The client owns the experience. It gives instant hints while typing and a price preview on the cart and hides buttons a user cannot use and formats dates and money. The server owns the truth. It runs the final check before saving and computes the real total and refuses requests a user cannot make and keeps secrets and API keys](../images/client-vs-server-responsibilities/overview.png)

*The client makes things fast. The server has the final word.*

This lesson gives you one rule for splitting the work and a few questions that settle the hard cases. You will see why some checks run on both sides. Then you will read how an online pharmacy sold a medicine order for one rupee and what it changed. A JavaScript demo at the end tampers with an order and shows what two kinds of server do with it.

---

## 1. Understanding Client and Server Responsibilities

These terms come up whenever you decide where a piece of work should run.

- **Client:** The code running on the user's device. In a web app that means the HTML and JavaScript in the browser.
- **Server:** The code your company runs on its own machines. The user cannot see it or change it.
- **Source of truth:** The place whose answer wins when two answers disagree. For prices and stock and permissions it is the server.
- **Trust boundary:** The line between code you control and code the user controls. Everything on the client side of that line can be read and changed.
- **Preview:** A value the client works out early so the screen feels fast. The server may still correct it.
- **Presentation logic:** Work that only changes how data looks such as formatting a date or sorting ten rows on screen.
- **Business rule:** A rule that protects money or data such as a coupon limit or a stock check.

> 💡 **Think of It Like This**
> 
> Think about the big monthly shop at a supermarket. As you fill the trolley you add up prices on your phone calculator. That rough total keeps you inside your budget and it is instant.
> 
> At the counter the cashier scans every item and the billing machine prints the real bill. If your calculator says ₹1,950 and the machine says ₹2,040 the machine wins. The cashier never asks you to type in your own total.
> 
> How you pack the bags is your call. Heavy things go at the bottom and eggs go on top. The store does not care and should not.
> 
> **Your calculator is the client preview. The billing machine is the server and its bill is the truth. Packing the bags is presentation and it belongs to the client.**

---

## 2. Truth on the Server and Experience on the Client

One rule settles most cases. Anything that runs in the browser can be read and changed by the user. Browser DevTools can edit any request before it leaves. So the client is where you make things fast and pleasant. The server is where you decide the facts.

| Job | On the Client | On the Server |
|---|---|---|
| Form validation | Instant hints while the user types | The final check before anything is saved |
| Prices and discounts | A preview on the cart screen | The real total that gets charged |
| Permissions | Hide or disable buttons the user cannot use | Refuse any request the user is not allowed to make |
| Dates and money | Format them in the user's language and time zone | Send raw values such as an ISO time and an amount in paise |
| Secrets | Never. Anything shipped to the browser is public | API keys and payment secrets stay here |
| Stock and seat counts | Show the last known number | Decide whether the item can still be bought |
| Search over big data | Filter a short list already on screen | Search thousands of records and send one page |

> **Golden Rule**
> 
> Anything that runs in the browser can be read and changed by the user. Use the client for speed and the server for truth.

---

## 3. Questions That Settle the Hard Cases

Some jobs are not obvious. Sorting or searching or computing a summary could run on either side. Ask these questions in order.

![If the job protects money or data or permissions the server decides and the client may preview. If the data is not already on the phone the server does it and sends one page. If the job is too heavy for a budget phone it moves to the server. Otherwise the client does it for instant results](../images/client-vs-server-responsibilities/decide.png)

*Three questions in order. Most jobs are settled by the first one.*

Two more questions break ties. Must the result look the same on the website and the mobile app? Then let the server compute it once for both. Must it work with no signal? Then the client has to do it with data it already holds.

Here is how those questions play out for a few common jobs.

| Job | Where It Runs | Why |
|---|---|---|
| Sort 30 cart items by price | Client | The data is on the phone and the list is tiny |
| Search 18,000 medicines | Server | Too much data to send to every phone |
| Apply a coupon | Server with a client preview | It changes what the user pays |
| Show a slot as 9:00 am | Client | The device knows the user's time zone and language |
| Check if a username is taken | Server | Only the server has the full list of users |
| Show a password strength meter | Client | It is instant feedback and the server checks the rules again |

---

## 4. Work That Runs on Both Sides

Some jobs run twice on purpose. The client runs them for speed and the server runs them for safety. That is not waste because each copy does a different job.

![The user types a phone number. The client checks for ten digits and shows a hint at once if it fails. If it passes the server checks that the number is valid and not already used. A failure comes back as a clear error and a success is saved](../images/client-vs-server-responsibilities/validate.png)

*The client check is fast. The server check is the one that counts.*

- **The Client Check**: Runs on every key press with no network trip. It catches typing slips and tells the user at once. Anyone can switch it off so it protects nothing.
- **The Server Check**: Runs once when the request arrives. It sees data the client cannot such as other users and current stock. It is the only check that actually protects anything.

The two checks must agree on the rules. If the client allows ten digits and the server wants twelve the user passes the first check and fails the second with no idea why. Teams that write JavaScript on both sides often share one validation schema so the rules cannot drift apart.

---

## 5. A Real Story: The Medicine Order That Cost One Rupee

Kolkata has thousands of family run chemist shops. An online pharmacy there delivers medicines from partner shops across the city within a few hours.

Frontend developer Ishita Ghosh had built the checkout. The app added up the cart and applied the coupon in the browser. Then it sent the final total to the order API and the server charged that amount. It worked for months.

One morning the accounts team found 37 orders that had each been paid a single rupee. One of them included a BP monitor worth ₹1,899. Someone had opened DevTools and changed the total in the request before it left the browser. The server had no reason to doubt it.

Tech lead Arnab Chatterjee called a review of every job the checkout did. The team listed each one with where it ran and where it should run. They found two more problems on the way.

![The coupon and total moved from a client computed value the server trusted to a server computed value the client previews. The delivery slot text moved from text built on the server in UTC to a raw time the phone formats. Medicine search moved from sending all 18000 items to the phone to a server search that sends 20 results](../images/client-vs-server-responsibilities/story-audit.png)

*Three jobs in the wrong place. Each one moved to the side that fits it.*

The slot bug was the strangest one. The server ran in UTC and built a sentence that said delivery at 3:30 am. Customers who had booked a 9 am slot were confused and some cancelled. The search problem was slower to notice. The app downloaded all 18,000 medicines and searched them on the phone. Budget phones froze for seconds on the first search.

> 💡 **Step by Step**
> 
> - The order API now accepts only item ids and quantities and a coupon code. It ignores any total sent by the client.
> - The server looks up each price and applies the coupon rules. It rejects strange quantities such as zero or a negative number.
> - The cart still shows a preview so the screen stays instant. If the server total differs the app shows the new amount before payment.
> - The server sends the delivery slot as a raw time. The app formats it in the phone's own language and time zone.
> - Search moved to a server endpoint that returns the top 20 matches for the typed text.

The one rupee orders stopped the same day. Calls about 3:30 am deliveries stopped too. The first search on a budget phone now took under a second because the app no longer carried the whole catalogue around.

---

## 6. Tamper With an Order in JavaScript

This demo plays both sides of the checkout. It builds a cart and computes the preview the way the app does. Then it sends three orders to two servers. The trusting server charges whatever total the client sends. The checking server ignores that total and works out the price itself.

The code needs Node.js 18 or newer and uses no packages.

```js
const CATALOG = {
  "paracetamol-650": { name: "Paracetamol 650 strip", pricePaise: 3200 },
  "vitamin-d3": { name: "Vitamin D3 sachet", pricePaise: 6100 },
  "bp-monitor": { name: "BP monitor", pricePaise: 189900 },
};
const COUPONS = { HEALTH10: { percent: 10, maxPaise: 15000 } };
const SLOT_START = "2026-11-05T03:30:00Z";

const rupees = (paise) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(paise / 100);
const timeIn = (iso, timeZone) => new Intl.DateTimeFormat("en-IN", { timeZone, dateStyle: "medium", timeStyle: "short" }).format(new Date(iso));

function priceOf(lines, couponCode) {
  const subtotal = lines.reduce((sum, line) => sum + CATALOG[line.sku].pricePaise * line.qty, 0);
  const coupon = COUPONS[couponCode];
  const discount = coupon ? Math.min(Math.round((subtotal * coupon.percent) / 100), coupon.maxPaise) : 0;
  return subtotal - discount;
}

function trustingServer(order) {
  return { ok: true, chargedPaise: order.totalPaise, slotText: timeIn(SLOT_START, "UTC") };
}

function checkingServer(order) {
  for (const line of order.lines) {
    if (!CATALOG[line.sku]) return { ok: false, code: "UNKNOWN_ITEM" };
    if (!Number.isInteger(line.qty) || line.qty < 1 || line.qty > 10) return { ok: false, code: "BAD_QUANTITY" };
  }
  return { ok: true, chargedPaise: priceOf(order.lines, order.coupon), slotStart: SLOT_START };
}

const cart = [
  { sku: "paracetamol-650", qty: 2 },
  { sku: "vitamin-d3", qty: 3 },
  { sku: "bp-monitor", qty: 1 },
];
const preview = priceOf(cart, "HEALTH10");

const orders = [
  { label: "honest order", lines: cart, coupon: "HEALTH10", totalPaise: preview },
  { label: "total edited in DevTools", lines: cart, coupon: "HEALTH10", totalPaise: 100 },
  { label: "quantity edited to -1", lines: [...cart.slice(0, 2), { sku: "bp-monitor", qty: -1 }], coupon: "HEALTH10", totalPaise: 100 },
];

console.log(`Preview shown in the app: ${rupees(preview)}\n`);
for (const order of orders) {
  const a = trustingServer(order);
  const b = checkingServer(order);
  console.log(order.label);
  console.log(`  trusting server  charged ${rupees(a.chargedPaise)}`);
  console.log(`  checking server  ${b.ok ? `charged ${rupees(b.chargedPaise)}` : `rejected with ${b.code}`}`);
}

console.log("\nDelivery slot");
console.log(`  text built on the server (UTC)   ${trustingServer(orders[0]).slotText}`);
console.log(`  raw time formatted on the phone  ${timeIn(checkingServer(orders[0]).slotStart, "Asia/Kolkata")}`);
```

Save the file as checkout_trust.mjs and run `node checkout_trust.mjs` in a terminal.

```plaintext
Preview shown in the app: ₹1,996.00

honest order
  trusting server  charged ₹1,996.00
  checking server  charged ₹1,996.00
total edited in DevTools
  trusting server  charged ₹1.00
  checking server  charged ₹1,996.00
quantity edited to -1
  trusting server  charged ₹1.00
  checking server  rejected with BAD_QUANTITY

Delivery slot
  text built on the server (UTC)   5 Nov 2026, 3:30 am
  raw time formatted on the phone  5 Nov 2026, 9:00 am
```

Here is what each part of the code does.

1. **CATALOG and COUPONS.** The prices and coupon rules. Only the server should own these.
2. **priceOf.** Adds up the cart and applies the coupon with its cap. The app uses it for the preview and the checking server uses it for the real total.
3. **trustingServer.** Charges the total it receives and builds the slot text in UTC.
4. **checkingServer.** Rejects unknown items and strange quantities. It computes the price itself and sends the slot as a raw time.
5. **rupees and timeIn.** Format money and time with the built in Intl API in Indian English.

The honest order costs ₹1,996 on both servers. Its coupon wanted 10% of ₹2,146 but stopped at the cap of ₹150. Now look at the edited orders. The trusting server charged ₹1 both times. Its careful twin charged the full amount once and refused the order with a negative quantity. In the last two lines you can see the slot bug. One moment reads 3:30 am in UTC and 9:00 am on a phone in Kolkata.

Try these changes yourself to test the split.

1. Change the quantity of the BP monitor to 50 and see which server notices.
2. Remove the cap from HEALTH10 and work out the new total before you run it.
3. Format the slot for Asia/Dubai and see how the same raw time reads there.

---

## 7. Common Mistakes

These mistakes show up in real apps and in interview answers alike.

- Sending a price or a total from the client and trusting it.
- Treating client side validation as a security feature.
- Hiding an admin button and never checking the role on the server.
- Putting an API secret in frontend code or in a build variable that ships to the browser.
- Formatting dates on the server in the server's own time zone.
- Downloading a huge list to the phone just to search or sort it.

> **Golden Rule**
> 
> Never let the client decide anything a user would gain from changing. Let it decide how things look and feel.

---

## 8. Interview Questions

These questions check whether the split between client and server is clear.

| Question | Short Answer |
|---|---|
| Why can the server not trust a total sent by the client? | The user controls the browser and can edit any request before it is sent. |
| If the server validates anyway why validate on the client? | For instant feedback. The client check is for speed and the server check is for safety. |
| Where should dates be formatted? | On the client. The server sends a raw time and the device knows the user's time zone and language. |
| Is hiding a button enough to protect an action? | No. The server must check the permission on every request. |
| When should search run on the server? | When the data is large or not already on the phone. |
| Can an API key be hidden in minified JavaScript? | No. Anything shipped to the browser can be read. |
| What should the client send to place an order? | Item ids and quantities and a coupon code. The server works out the price. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- The server owns the truth and the client owns the experience.
- Anything in the browser can be read and changed by the user.
- Prices and permissions and stock are decided on the server.
- The client can preview a value but the server has the final word.
- Validation runs on both sides for different reasons.
- Send raw times and amounts and format them on the client.
- Big searches run on the server. Small lists can be sorted on the phone.

The next lesson **Choosing Between SPA and MPA** compares single page and multi page apps and shows when to pick each one.
