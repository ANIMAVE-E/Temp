# Real Time Notifications in the UI

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/real-time-notifications-in-the-ui

In **Collaborative Editing with OT vs CRDT** we kept shared text in sync while people typed. Now the server has news for one user. Someone liked a post or a payment failed. The app is open and the user must learn about it without being buried.

![A server event goes into a store that drops repeats and groups similar ones and then priority picks a quiet toast with a badge or an urgent alert](../images/real-time-notifications-in-the-ui/overview.png)

*Every event passes the store before it reaches a surface.*

This lesson covers in app notifications while the tab is open. That means surfaces and priority and the store and unread counts across tabs. It also covers dedup and grouping and toast timing and accessibility and user preferences. Pushes that arrive while the app is closed belong to **Web Push Notifications** and stay there. A Node script runs a burst of events through a small manager.

---

## 1. Understanding the Terms

Learn these words first.

- **Toast:** A small message that slides in and leaves on its own.
- **Notification centre:** The list behind the bell icon that keeps history.
- **Unread badge:** The number on the bell or the tab title.
- **Priority:** A level from info to urgent that picks the surface.
- **Grouping:** Many similar events shown as one item.
- **Replay:** Events the server sends again after a reconnect.
- **Quiet hours:** A time window when only urgent items interrupt.

> 💡 **Think of It Like This**
> 
> Picture the compounder at a busy family doctor's clinic on a Monday morning.
> 
> Most messages for the doctor go onto a spike file on the desk. He reads them between patients. When five medical reps are waiting he says one line about five reps. He does not walk in five times.
> 
> If a patient collapses in the waiting room he opens the door at once. During a small procedure he holds all other news. He never repeats a message the doctor already heard.
> 
> **The spike file is the centre. The door is an urgent alert. The five reps are grouping.**

---

## 2. Surfaces and Priority

Each surface has one job and priority decides which one fires.

![Two columns pair toasts with short missable events and the bell centre with history and banners with page state and the tab title with background activity](../images/real-time-notifications-in-the-ui/surfaces.png)

*Pick the surface by how long the news matters.*

Every notification lands in the centre. Only some also get a toast. The tab title count helps when the user is in another tab. A favicon with a small dot does the same job. Installed apps can call the Badging API to put the count on the app icon.

Priority comes from the server with each event. The client maps it to a surface and decides whether to interrupt.

![Info and success get a polite toast and warnings wait longer and errors keep a fix button and urgent items show at once ahead of the queue](../images/real-time-notifications-in-the-ui/priority.png)

*Higher priority means more interruption and fewer of them.*

---

## 3. The Notification Store

Keep one store and let every surface read from it.

| Field | Why it exists |
|---|---|
| id | Dedup across replays and tabs |
| type and priority | Grouping key and surface choice |
| read | Drives the badge and the bold style |
| createdAt | Sort order and the catch up cursor |
| actionUrl | Where a click takes the user |

The unread count comes from the server and live events add to it. On reconnect the client fetches the true count and missed items and replaces its guess. This follows **Syncing Real Time Data with the Client Store**. The count can come from a last read marker as in **Read Receipts and Delivery States**.

Reading in one tab must clear the badge everywhere. A BroadcastChannel message does it. **Shared Workers for One Connection Across Tabs** can hold a single socket for all tabs.

```js
const channel = new BroadcastChannel("notifications");

function applyUnread(count) {
  store.unread = count;
  document.title = count ? "(" + count + ") Feed" : "Feed";
  if ("setAppBadge" in navigator) {
    count ? navigator.setAppBadge(count) : navigator.clearAppBadge();
  }
}

async function markAllRead() {
  const { unread } = await api.post("/notifications/read-all");
  applyUnread(unread);
  channel.postMessage({ kind: "unread", count: unread });
}

channel.onmessage = (e) => {
  if (e.data.kind === "unread") applyUnread(e.data.count);
};

socket.on("open", async () => {
  const { unread, items } = await api.get("/notifications?since=" + store.lastSeenAt);
  items.forEach(receive);
  applyUnread(unread);
});
```

---

## 4. Dedup and Grouping and Rate Limits

A noisy burst should still feel calm.

![A known id is skipped as a replay and likes on the same post join one group and a queue shows two toasts at most and each hides after five seconds unless it has an action](../images/real-time-notifications-in-the-ui/pipeline.png)

*Four filters between the socket and the screen.*

Keep a set of seen ids so a reconnect replay never shows the same toast twice. Group by type and target so five likes become Ravi and 4 others liked your post. Update the open toast in place instead of stacking a new one. Show one or two toasts at a time and queue the rest. Cap toasts per minute and fold the overflow into one summary.

> **Golden Rule**
> 
> Golden Rule: Every event goes to the centre but only a few earn a toast. When in doubt lower the noise.

---

## 5. Timing and Accessibility and Preferences

A toast must be readable and never trap anyone.

- **Timing:** About 5 seconds plus a second for every ten words.
- **Pause:** Stop the timer while the toast has hover or focus.
- **Actions:** A toast with a button never hides by itself.
- **Dismiss:** Every toast has a close button and Escape works.
- **Roles:** Use role status for polite toasts and role alert only for urgent errors.
- **Focus:** Never move focus to a toast and keep the bell reachable by keyboard.

The live region setup comes from **Live Regions for Dynamic Content**. Let users mute types and set quiet hours or turn on do not disturb. Use sound or vibration rarely. Browsers block audio before a user gesture anyway.

---

## 6. A Real Story: The Auction That Drowned in Toasts

A small agritech startup in Kumta in Karnataka runs an online auction for an areca nut traders' cooperative.

Frontend engineer Shrinidhi Revankar owned the bidding screen. Dattatreya Baliga ran the socket service and Sumana Kudva managed the cooperative's traders.

> 💡 **Step by Step**
> 
> - Sumana said traders saw the same outbid toast twice after the network dropped.
> - Shrinidhi found the reconnect replayed recent events. A seen id set fixed it.
> - On busy lots thirty toasts covered the bid button. She grouped bids per lot and capped visible toasts at two.
> - A trader missed a failed payment because it hid after five seconds. Dattatreya marked it urgent and it became an alert with Retry.
> - Traders with two tabs saw a stale badge. A BroadcastChannel message cleared it in both.

![Three bugs in the Kumta auction screen with the root cause and the fix for each](../images/real-time-notifications-in-the-ui/story.png)

*Dedup and grouping and urgent alerts calmed the auction.*

---

## 7. Simulating a Notification Manager in Node

This Node.js 18 script uses no packages and a fake clock.

```js
const MAX_VISIBLE = 2;
const TOAST_MS = 5000;

const events = [
  { at: 0, id: "n1", type: "like", priority: "info", post: "p7", from: "Ravi" },
  { at: 200, id: "n2", type: "comment", priority: "info", from: "Anita", text: "Anita commented on your post" },
  { at: 400, id: "n3", type: "like", priority: "info", post: "p7", from: "Meena" },
  { at: 700, id: "n4", type: "follow", priority: "info", from: "Kabir", text: "Kabir started following you" },
  { at: 900, id: "n5", type: "payment", priority: "urgent", text: "Payment for order 512 failed", action: "Retry" },
  { at: 1200, id: "n6", type: "like", priority: "info", post: "p7", from: "Arjun" },
  { at: 1500, id: "n2", type: "comment", priority: "info", from: "Anita", text: "Anita commented on your post" },
  { at: 1800, id: "n7", type: "like", priority: "info", post: "p7", from: "Farah" },
];

const seen = new Set();
const centre = [];
const queue = [];
const visible = [];
const alerts = [];
const log = [];

const stamp = (t) => (t / 1000).toFixed(1).padStart(5) + "s";
const say = (t, msg) => log.push(stamp(t) + "  " + msg);
const unread = () => centre.filter((n) => !n.read).length;
const title = () => (unread() ? "(" + unread() + ") Feed" : "Feed");

function likeText(g) {
  const others = g.from.length - 1;
  return others ? g.from[0] + " and " + others + (others === 1 ? " other" : " others") + " liked your post" : g.from[0] + " liked your post";
}

function show(t, item) {
  item.shownAt = t;
  visible.push(item);
  say(t, "SHOW   [" + item.text + "]" + (item.action ? " with " + item.action : ""));
}

function receive(t, e) {
  if (seen.has(e.id)) {
    say(t, "SKIP   " + e.id + " is a replay already seen");
    return;
  }
  seen.add(e.id);
  if (e.type === "like") {
    const key = "like:" + e.post;
    const g = centre.find((n) => n.key === key && !n.read);
    if (g) {
      g.from.push(e.from);
      g.text = likeText(g);
      g.created = t;
      say(t, "GROUP  " + e.id + " joins " + key + " as [" + g.text + "]");
      return;
    }
    const item = { id: e.id, key, type: "like", priority: e.priority, from: [e.from], read: false, created: t };
    item.text = likeText(item);
    centre.unshift(item);
    route(t, item);
    return;
  }
  const item = { id: e.id, key: e.id, type: e.type, priority: e.priority, text: e.text, action: e.action, read: false, created: t };
  centre.unshift(item);
  route(t, item);
}

function route(t, item) {
  if (item.priority === "urgent") {
    alerts.push(item);
    say(t, "ALERT  role alert [" + item.text + "] stays until " + item.action);
  } else if (visible.length < MAX_VISIBLE) {
    show(t, item);
  } else {
    queue.push(item);
    say(t, "QUEUE  [" + item.text + "] waits with " + visible.length + " visible");
  }
  say(t, "BADGE  " + unread() + " and title " + title());
}

function tick(t) {
  for (const item of [...visible]) {
    if (!item.action && t - item.shownAt >= TOAST_MS) {
      visible.splice(visible.indexOf(item), 1);
      say(t, "HIDE   [" + item.text + "] after 5 s");
    }
  }
  while (visible.length < MAX_VISIBLE && queue.length) show(t, queue.shift());
}

function broadcastReadAll(t, fromTab) {
  for (const n of centre) n.read = true;
  say(t, "SYNC   tab " + fromTab + " marked all read and sent it on the channel");
  say(t, "BADGE  " + unread() + " and title " + title());
}

let next = 0;
for (let t = 0; t <= 12000; t += 100) {
  while (next < events.length && events[next].at <= t) receive(t, events[next++]);
  tick(t);
  if (t === 11000) broadcastReadAll(t, "B");
}

console.log("Timeline in tab A");
for (const line of log) console.log(line);
console.log("");
console.log("Still on screen");
for (const a of alerts) console.log("  alert  " + a.text + " [" + a.action + "]");
console.log("  toasts " + visible.length);
console.log("");
console.log("Notification centre");
for (const n of centre) console.log("  " + n.priority.padEnd(7) + (n.read ? "read   " : "unread ") + n.text);
console.log("");
console.log("Events received " + events.length + " and items kept " + centre.length);
console.log("Badge " + unread() + " and tab title " + title());
```

Save it as notify.mjs and run `node notify.mjs` to see this output.

```plaintext
Timeline in tab A
  0.0s  SHOW   [Ravi liked your post]
  0.0s  BADGE  1 and title (1) Feed
  0.2s  SHOW   [Anita commented on your post]
  0.2s  BADGE  2 and title (2) Feed
  0.4s  GROUP  n3 joins like:p7 as [Ravi and 1 other liked your post]
  0.7s  QUEUE  [Kabir started following you] waits with 2 visible
  0.7s  BADGE  3 and title (3) Feed
  0.9s  ALERT  role alert [Payment for order 512 failed] stays until Retry
  0.9s  BADGE  4 and title (4) Feed
  1.2s  GROUP  n6 joins like:p7 as [Ravi and 2 others liked your post]
  1.5s  SKIP   n2 is a replay already seen
  1.8s  GROUP  n7 joins like:p7 as [Ravi and 3 others liked your post]
  5.0s  HIDE   [Ravi and 3 others liked your post] after 5 s
  5.0s  SHOW   [Kabir started following you]
  5.2s  HIDE   [Anita commented on your post] after 5 s
 10.0s  HIDE   [Kabir started following you] after 5 s
 11.0s  SYNC   tab B marked all read and sent it on the channel
 11.0s  BADGE  0 and title Feed

Still on screen
  alert  Payment for order 512 failed [Retry]
  toasts 0

Notification centre
  urgent read   Payment for order 512 failed
  info   read   Kabir started following you
  info   read   Anita commented on your post
  info   read   Ravi and 3 others liked your post

Events received 8 and items kept 4
Badge 0 and tab title Feed
```

Eight events became four centre items. The replay of n2 was skipped and four likes became one group. The payment alert showed at once and stayed for Retry. A slot opened at 5 seconds for the waiting follow toast. The read all from tab B cleared the badge.

---

## 8. Common Mistakes

These show up in many apps.

- **A toast per event.** Bursts cover the page and users stop reading.
- **No dedup.** Reconnects repeat old news.
- **Client only counts.** The badge drifts and never matches the server.
- **Role alert everywhere.** Screen readers interrupt for every like.

---

## 9. Interview Questions

Expect these in feed and chat design rounds.

| Question | Short Answer |
|---|---|
| Toast or centre? | Everything goes to the centre and only timely items get a toast. |
| How do you stop duplicate toasts? | Keep seen ids and skip replays after reconnect. |
| How is the badge kept right? | Server count plus live increments and a refetch on reconnect. |
| How do tabs agree? | BroadcastChannel or a shared worker sends read changes. |
| Which ARIA role for toasts? | Status for normal toasts and alert only for urgent errors. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Toasts are transient and the centre keeps history.
- Priority picks the surface and only urgent items interrupt.
- Dedup by id and group similar events and queue toasts.
- Reconcile the unread count on reconnect and sync it across tabs.
- Give readable timing and pause on hover and respect quiet hours.

The next lesson is **Live Feeds and New Content Banners**.
