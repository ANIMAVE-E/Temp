# postMessage Security

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/postmessage-security

**Clickjacking and iframe Sandboxing** locked down the powers of a frame. Frames and popups still need to talk to your page. They do it with `postMessage` and every message is input from another origin that you did not write.

![Flow of a cross window message from the payment frame through origin and shape checks to the page](../images/postmessage-security/overview.png)

*A message earns trust only after every check passes.*

This lesson covers the risks on both sides of a message. You will send with an exact target and receive with strict checks. A Node script then compares a careless handler with a careful one.

---

## 1. Understanding the Terms

Learn these words first.

- **postMessage:** A browser method that sends data from one window or frame or worker to another across origins.
- **targetOrigin:** The second argument on the sending side. The browser delivers only when the receiving window has that exact origin.
- **event.origin:** The origin of the sender as the browser reports it. The sender cannot fake this value.
- **event.source:** A reference to the window that sent the message.
- **DOM XSS sink:** A property or function that turns a string into running code or markup. Examples are `innerHTML` and `eval` and `location`.

> 💡 **Think of It Like This**
> 
> Think of the reception desk at a hotel. The switchboard shows which room is calling. A caller may say he is the manager but the board still shows room 2040.
> 
> A sharp receptionist trusts the board and not the claim. She does not treat room 2040 as room 204 just because the digits look close. She writes the order on a slip and never follows a caller who says to open the safe.
> 
> **The switchboard is event.origin and the claim is the message data.** Calling back only the guest who still holds room 204 is an exact targetOrigin.

---

## 2. Where postMessage Shows Up

Most frontends use it more than they think.

![Four places where postMessage runs with the kind of data that usually travels](../images/postmessage-security/uses.png)

*Every one of these channels carries data across a trust boundary.*

**Iframe Based Integration** built a message bus for micro frontends. **Communication Between Micro Frontends** covered event contracts and BroadcastChannel. Here we treat each of those channels as an attack surface. OAuth popups and payment frames are the riskiest because tokens and money move through them.

---

## 3. Sending Safely

The sender decides who is allowed to read the message.

A frame or popup can move to a new page at any time. An ad script may redirect it or the user may click a link inside it. If you send with `"*"` the browser hands your data to whatever origin sits in that window now. Always pass the exact origin for private data. The browser then drops the message silently when the origins differ.

![A frame that moved to an unknown origin receives a star target message but the exact target message is dropped](../images/postmessage-security/sender.png)

*An exact target protects you even after the frame moves.*

Popups add one more risk. A page opened with `window.open` gets `window.opener` and can point your tab to a phishing page. Use `rel="noopener"` on links and the COOP header from **Security Headers for Frontends** to cut that link.

---

## 4. Receiving Safely

The receiver must assume any window on the internet can send to it.

![Four receiver checks with the attack each one stops](../images/postmessage-security/receiver.png)

*Run the checks in this order and stop at the first failure.*

Compare `event.origin` with a set of exact strings. Checks built on `includes` or `startsWith` or `indexOf` fail. The origin `https://pay.trustpay.example.evil.test` contains your trusted name and belongs to another owner. Then tie the message to the window you opened with `event.source`.

Next validate the shape. Check the type field and every value type before use. A field such as `from: "trustpay"` inside the data proves nothing because anyone can write it. Never pass message data into `innerHTML` or `eval` or `location`. Use `textContent` instead.

```js
const ALLOWED = new Set(["https://pay.trustpay.example"]);
const payFrame = document.querySelector("#pay").contentWindow;

function onMessage(event) {
  if (!ALLOWED.has(event.origin)) return reportRejected(event, "origin");
  if (event.source !== payFrame) return reportRejected(event, "source");
  const data = event.data;
  if (!data || data.type !== "payment-status" || typeof data.orderId !== "string") {
    return reportRejected(event, "shape");
  }
  statusEl.textContent = "Order " + data.orderId + " " + data.status;
}

window.addEventListener("message", onMessage);

payFrame.postMessage({ type: "init", orderId: "A17" }, "https://pay.trustpay.example");
```

Sandboxed frames and file pages send the string `"null"` as their origin. Many unrelated frames share it so it never proves who sent the message. Accept it only from a sandboxed frame you created and then match `event.source` strictly.

> **Golden Rule**
> 
> Golden Rule: Trust the browser fields origin and source. Never trust what the message data says about itself.

---

## 5. Private Channels and Cleanup

After the first verified message you can stop using the shared window channel.

A `MessageChannel` gives you two linked ports. Send one port to the verified frame with an exact target. From then on only the holder of that port can talk to you. No other window can inject into the channel.

```js
const channel = new MessageChannel();
channel.port1.onmessage = (e) => handlePayEvent(e.data);
payFrame.postMessage({ type: "hello" }, "https://pay.trustpay.example", [channel.port2]);

function cleanup() {
  window.removeEventListener("message", onMessage);
  channel.port1.close();
}
```

Remove listeners when the widget closes or a single page route changes. A stale listener keeps accepting messages for a frame that no longer exists. Log every rejected message with its origin and reason. A spike in rejections often means someone is probing you.

---

## 6. A Real Story: The Coaching Seat Checkout

A small edtech startup in Nalgonda in Telangana sells seats for entrance exam coaching batches.

Frontend lead Sindhuja Kancharla owned checkout. Developer Tharun Pendyala built the payment frame bridge. Nikitha Jakkula ran the security review.

> 💡 **Step by Step**
> 
> - A student who studies security reported a harmless test page that drew a fake paid banner on checkout.
> - Nikitha found the listener checked the origin with a contains test and put the receipt HTML into innerHTML.
> - Tharun switched to an exact allow list and a source check and rendered text only.
> - Sindhuja found the session token was sent with a star target and the frame had once moved to an ad page.
> - The team now sends with an exact target and moves to a private port after the first handshake.

![Three postMessage findings at the Nalgonda coaching app with what was found and what changed](../images/postmessage-security/story.png)

*Three small checks closed three real holes.*

---

## 7. Simulating Both Handlers in Node

This Node.js 18 script uses no packages. Part A feeds six messages to a careless handler and a careful one. Part B shows what a star target leaks after a frame moves to a new page.

```js
const TRUSTED = "https://pay.trustpay.example";
const ALLOWED = new Set([TRUSTED]);
const openedSource = "payFrame";

const messages = [
  { id: 1, origin: TRUSTED, source: "payFrame", data: { type: "payment-status", status: "paid", orderId: "A17", html: "<b>Paid</b>" } },
  { id: 2, origin: "https://pay.trustpay.example.evil.test", source: "evilTab", data: { type: "payment-status", status: "paid", orderId: "A18", html: "<img src=x onerror=steal()>" } },
  { id: 3, origin: "https://evil.test", source: "evilTab", data: { from: "trustpay", type: "payment-status", status: "paid", orderId: "A19", html: "<i>trust me</i>" } },
  { id: 4, origin: TRUSTED, source: "strayPopup", data: { type: "payment-status", status: "paid", orderId: "A20", html: "<b>Paid</b>" } },
  { id: 5, origin: TRUSTED, source: "payFrame", data: { type: "payment-status", status: "refund-all", orderId: 42, html: "<b>Refunded</b>" } },
  { id: 6, origin: "null", source: "sandboxFrame", data: { type: "payment-status", status: "paid", orderId: "A21", html: "<b>Paid</b>" } },
];

function buggyHandler(event) {
  if (!event.origin.includes("pay.trustpay.example") && event.data.from !== "trustpay") return { accepted: false };
  const el = { innerHTML: "" };
  el.innerHTML = event.data.html;
  const runs = /onerror|<script/i.test(el.innerHTML) ? "  SCRIPT WOULD RUN" : "";
  return { accepted: true, rendered: `innerHTML = ${el.innerHTML}${runs}` };
}

const STATUSES = new Set(["paid", "failed", "pending"]);

function validShape(data) {
  if (typeof data !== "object" || data === null) return "data is not an object";
  if (data.type !== "payment-status") return "unknown type";
  if (!STATUSES.has(data.status)) return "bad status";
  if (typeof data.orderId !== "string" || !/^[A-Z]\d{1,6}$/.test(data.orderId)) return "bad orderId";
  return null;
}

const rejected = [];

function fixedHandler(event) {
  if (!ALLOWED.has(event.origin)) {
    rejected.push(`#${event.id} origin ${event.origin} not in allow list`);
    return { accepted: false };
  }
  if (event.source !== openedSource) {
    rejected.push(`#${event.id} source ${event.source} is not the frame we opened`);
    return { accepted: false };
  }
  const problem = validShape(event.data);
  if (problem) {
    rejected.push(`#${event.id} schema: ${problem}`);
    return { accepted: false };
  }
  const el = { textContent: "" };
  el.textContent = `Order ${event.data.orderId} ${event.data.status}`;
  return { accepted: true, rendered: `textContent = ${el.textContent}` };
}

function run(name, handler) {
  console.log(`${name}`);
  for (const m of messages) {
    const r = handler(m);
    const verdict = r.accepted ? "ACCEPT" : "reject";
    console.log(`  #${m.id} ${m.origin.padEnd(40)} ${verdict}${r.accepted ? "  " + r.rendered : ""}`);
  }
  console.log("");
}

console.log("Part A: parent page receiving messages");
console.log("");
run("Buggy handler (includes on origin and innerHTML)", buggyHandler);
run("Fixed handler (exact origin and source and schema and textContent)", fixedHandler);
console.log("Rejected log from the fixed handler");
for (const line of rejected) console.log(`  ${line}`);
console.log("");

function browserPostMessage(win, data, targetOrigin) {
  if (targetOrigin === "*" || targetOrigin === win.currentOrigin) {
    win.inbox.push(data);
    return `delivered to ${win.currentOrigin}`;
  }
  return `dropped because the window is now ${win.currentOrigin}`;
}

console.log("Part B: sender after the frame navigated away");
const frame = { openedAt: TRUSTED, currentOrigin: "https://ads.other.example", inbox: [] };
console.log(`  frame opened at ${frame.openedAt} now shows ${frame.currentOrigin}`);
const secret = { type: "session", token: "demo-token-123" };
for (const target of ["*", TRUSTED]) {
  const label = `targetOrigin ${target}`.padEnd(42);
  console.log(`  ${label} ${browserPostMessage(frame, secret, target)}`);
}
console.log(`  wrong origin inbox now holds ${frame.inbox.length} message: ${JSON.stringify(frame.inbox)}`);
```

Save it as messages.mjs and run `node messages.mjs` to see this output.

```plaintext
Part A: parent page receiving messages

Buggy handler (includes on origin and innerHTML)
  #1 https://pay.trustpay.example             ACCEPT  innerHTML = <b>Paid</b>
  #2 https://pay.trustpay.example.evil.test   ACCEPT  innerHTML = <img src=x onerror=steal()>  SCRIPT WOULD RUN
  #3 https://evil.test                        ACCEPT  innerHTML = <i>trust me</i>
  #4 https://pay.trustpay.example             ACCEPT  innerHTML = <b>Paid</b>
  #5 https://pay.trustpay.example             ACCEPT  innerHTML = <b>Refunded</b>
  #6 null                                     reject

Fixed handler (exact origin and source and schema and textContent)
  #1 https://pay.trustpay.example             ACCEPT  textContent = Order A17 paid
  #2 https://pay.trustpay.example.evil.test   reject
  #3 https://evil.test                        reject
  #4 https://pay.trustpay.example             reject
  #5 https://pay.trustpay.example             reject
  #6 null                                     reject

Rejected log from the fixed handler
  #2 origin https://pay.trustpay.example.evil.test not in allow list
  #3 origin https://evil.test not in allow list
  #4 source strayPopup is not the frame we opened
  #5 schema: bad status
  #6 origin null not in allow list

Part B: sender after the frame navigated away
  frame opened at https://pay.trustpay.example now shows https://ads.other.example
  targetOrigin *                             delivered to https://ads.other.example
  targetOrigin https://pay.trustpay.example  dropped because the window is now https://ads.other.example
  wrong origin inbox now holds 1 message: [{"type":"session","token":"demo-token-123"}]
```

The careless handler accepts the fake subdomain and runs its image payload. It also trusts the claim in message three and the stray popup in message four. The careful handler accepts only the real frame and logs a reason for each rejection. In Part B only the exact target keeps the token away from the ad page.

---

## 8. Common Mistakes

These show up in most message reviews.

- **Sending private data with a star target.** The frame may have moved to another origin.
- **Matching origins with a contains test.** A lookalike subdomain passes it.
- **Skipping the source check.** Any tab on the trusted origin can then talk to you.
- **Rendering message HTML.** It turns a message into DOM XSS.
- **Trusting a sender name inside the data.** Anyone can type that field.
- **Forgetting to remove listeners.** Old handlers keep accepting input.

---

## 9. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Why avoid a star targetOrigin? | The window may now show another origin and that origin receives the data. |
| How should you check event.origin? | Match it exactly against an allow list and never with partial string tests. |
| Why also check event.source? | It ties the message to the exact window you opened. |
| What about the null origin? | Many frames share it so accept it only from your own sandboxed frame. |
| Why use MessageChannel? | After a verified handshake the port gives a private two way line. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Every message is input from another origin.
- Send private data only with an exact targetOrigin.
- Match event.origin exactly against an allow list.
- Check event.source and then the data shape.
- Render with textContent and never feed an HTML sink.
- Treat the null origin with extra care.
- Move to a MessageChannel port after the handshake.
- Use noopener and COOP for popups and remove stale listeners.

Messages are not the only way a URL can send users somewhere bad. The next lesson is **Open Redirects**.
