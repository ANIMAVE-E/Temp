# Web Push Notifications

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/web-push-notifications

A web page can only reach a user while its tab is open. Close the tab and your app goes quiet. **Web push** changes that. Your server sends a short message and a notification appears with no tab open at all. The code is small. The hard part is one permission prompt that can lose a user for good.

![A message goes from your server to the push service and then to the service worker which shows a notification](../images/web-push-notifications/overview.png)

*Four stops between your server and the screen.*

This lesson follows one push from your server to the screen and back through the tap. It covers subscribing and the worker events and permission design and keeping subscriptions clean. A night bus operator in Nagercoil shows what a rushed launch costs and a Node model replays each rule.

---

## 1. Understanding Web Push

Learn these five words first.

- **Push service:** A server run by the browser vendor that keeps a line open to each browser.
- **Push API:** The browser API that creates a subscription and wakes your worker. This is delivery.
- **Notifications API:** The browser API that draws the message on the screen. This is display.
- **Subscription:** The address of one browser on one device plus the keys to encrypt messages for it.
- **VAPID keys:** A key pair that proves a push really came from your server.

> 💡 **Think of It Like This**
> 
> Think about a college hostel in the years before students had mobile phones. One landline sat in the warden's office. Your parents could not walk up to your room. They rang that line and gave your room number. A duty boy who dozed until it rang climbed the stairs and left a slip on your door.
> 
> You could tell the warden on day one that you wanted no calls. Undoing that meant signing a form in his office. If you changed rooms the old number went dead. If your father rang ten times in an evening a good duty boy swapped the old slip for a new one.
> 
> **The landline is the push service and the room number is the endpoint. The duty boy is the service worker and the slip is the notification. The form is site settings and the swapped slip is `tag`. A dead room number is a 410.**

---

## 2. The Full Path of One Push

You own both ends of this path. The browser vendor owns the middle.

1. Your server encrypts a short message and posts it to the endpoint URL.
2. The push service finds the browser and holds the message if the device is offline.
3. The browser starts your service worker even with no tab open.
4. The worker gets a `push` event and calls `showNotification`.
5. A tap on the notification fires `notificationclick` in the worker.

On a phone the system wakes the browser. On a laptop the browser usually has to be running. The Service Worker Lifecycle lesson covered how a worker starts and stops.

Two separate APIs share this path.

| Question | Push API | Notifications API |
|---|---|---|
| Job | Delivery | Display |
| Main call | `pushManager.subscribe` | `registration.showNotification` |
| Worker event | `push` | `notificationclick` |
| Permission name | `push` | `notifications` |
| Works alone? | No. Each push must end in a notification | Yes. An open page can show one with no server |

The two permissions have separate names but browsers today show one prompt for both because `userVisibleOnly` ties every push to a visible notification. Keep the ideas apart when you debug. A message can reach the worker and still show nothing.

---

## 3. Subscribing From the Page

Each browser on each device subscribes once.

![A tap calls requestPermission. If granted the page subscribes and posts the endpoint and keys to your API](../images/web-push-notifications/subscribe.png)

*From one tap to a row tied to the user.*

```js
const VAPID_PUBLIC_KEY = "BPq3...your public key";

const toBytes = (key) => {
  const base64 = key.replace(/-/g, "+").replace(/_/g, "/");
  return Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));
};

const saveSubscription = (subscription) =>
  fetch("/api/push/subscriptions", {
    method: "POST",
    credentials: "include",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ subscription, device: deviceLabel() }),
  });

const turnOnPush = async () => {
  if (!("PushManager" in window)) return "unsupported";

  const permission = await Notification.requestPermission();
  if (permission !== "granted") return permission;

  const registration = await navigator.serviceWorker.ready;
  const subscription =
    (await registration.pushManager.getSubscription()) ??
    (await registration.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: toBytes(VAPID_PUBLIC_KEY),
    }));

  await saveSubscription(subscription);
  return "granted";
};

alertCardYes.addEventListener("click", turnOnPush);
```

- **Permission first.** Call it straight from the click. Some browsers forget the user action after other awaits.
- **userVisibleOnly.** Your promise that each push shows a notification. Chrome and Safari refuse to subscribe without it.
- **applicationServerKey.** Your VAPID public key. The private half stays on your server and signs each send.
- **The POST.** Your session tells the server who owns this subscription.

The subscription you post has this shape.

```json
{
  "endpoint": "https://fcm.googleapis.com/fcm/send/dX3k...",
  "expirationTime": null,
  "keys": {
    "p256dh": "BNcR...",
    "auth": "tBHI..."
  }
}
```

The `endpoint` is the address of this browser. Your server uses the two `keys` to encrypt the payload so the push service carries text it cannot read.

---

## 4. The Worker Shows the Notification

A push lands in the service worker and not in a page.

```js
self.addEventListener("push", (event) => {
  const data = event.data?.json() ?? { title: "Night Bus", body: "You have a new update", url: "/" };

  event.waitUntil(
    self.registration.showNotification(data.title, {
      body: data.body,
      icon: "/icons/192.png",
      badge: "/icons/badge-72.png",
      tag: data.tag,
      renotify: Boolean(data.tag && data.renotify),
      data: { url: data.url },
      actions: [{ action: "ticket", title: "Show ticket" }],
    }),
  );
});
```

`event.waitUntil` keeps the worker alive until the notification is up. `event.data` can be empty so the handler keeps a fallback message.

| Field | What It Does |
|---|---|
| `title` | The first argument and the bold line |
| `body` | The text under the title |
| `icon` | The larger picture beside the text |
| `badge` | A small single colour image for the Android status bar |
| `tag` | A new notification with the same tag replaces the old one |
| `renotify` | Buzzes again on a replacement. It throws an error with no tag |
| `data` | Anything you want back in the tap handler |
| `actions` | Buttons on the notification. Not every browser shows them |

One rule sits above all these fields. **Every push must show a notification.** A handler that returns early breaks your `userVisibleOnly` promise. Chrome may then show its own line saying the site updated in the background. Safari can end the subscription after a few silent pushes. Even a stale message should show something honest such as Your bus has left.

---

## 5. Handling the Tap

A tap does not open your site by itself. The worker decides what happens.

![The handler closes the notification and focuses a tab on the same URL or opens a new one](../images/web-push-notifications/tap.png)

*One tab per destination.*

```js
self.addEventListener("notificationclick", (event) => {
  event.notification.close();

  const path = event.action === "ticket" ? "/ticket" : event.notification.data.url;
  const target = new URL(path, self.location.origin).href;

  event.waitUntil((async () => {
    const tabs = await self.clients.matchAll({ type: "window", includeUncontrolled: true });
    const tab = tabs.find((item) => item.url === target);
    return tab ? tab.focus() : self.clients.openWindow(target);
  })());
});
```

- **Close it.** Many platforms leave the notification up until you call `close`.
- **event.action.** Holds the button name and stays empty for a tap on the body. Both paths must work.
- **includeUncontrolled.** Also finds tabs this worker does not control yet.
- **Stay quick.** `focus` and `openWindow` work only for a short time after the tap.

---

## 6. Asking for Permission

This prompt is the most expensive moment in the whole feature. You get one real chance.

- **A click comes first.** Firefox and Safari show the prompt only after a user action. Chrome may swap it for a quiet icon on sites most people refuse.
- **A soft ask comes before the prompt.** Your own card explains the benefit with Yes and Not now buttons. Only Yes calls the real prompt.

- **Asking on Page Load**: The visitor has no reason to agree yet. Most refuse and that refusal lasts.
- **Asking After a Booking**: This is the right moment. People who tap Yes already want the alert so the real prompt rarely fails.

![Your card appears at a moment of value. Yes opens the browser prompt which ends in granted or default or denied](../images/web-push-notifications/permission.png)

*Your card can be refused many times. The browser prompt cannot.*

Read the state from `Notification.permission` and let it pick the UI.

| State | What It Means | What the UI Should Do |
|---|---|---|
| `default` | Never asked or the prompt was closed | Show the soft ask at the next good moment |
| `granted` | Allowed | Hide the ask. Check the subscription and show the settings page |
| `denied` | Blocked | Never show the ask. Put the site settings steps on your settings page |

Once the state is `denied` the call returns at once with no prompt and no JavaScript can reset it. The user must open site settings from the address bar and change it by hand and few people bother. A Not now on your card changes nothing so save the date in `localStorage` and ask on a later trip.

> **Golden Rule**
> 
> Spend the browser prompt only on people who already said yes to you. A no on your card costs nothing. A no from the browser lasts.

---

## 7. Managing Subscriptions Over Time

A subscription is not a permanent address. Plan for it to change and die.

- **Check on every start.** Call `getSubscription` when the app opens and post the result. The browser can replace or expire a subscription with no warning.
- **pushsubscriptionchange.** A worker event for a replaced subscription. Support is uneven so keep the startup check.
- **Many devices.** A phone and a laptop mean two subscriptions. Store one row per endpoint and overwrite on save so a new login moves the row.
- **Dead endpoints.** A 404 or 410 from the push service means the subscription is gone so your server deletes the row.
- **User choice.** A settings page offers toggles such as order updates and offers. The server keeps them per user and checks them before sending.

![Two devices answer 201 and stay. A 410 deletes a row and a logged out phone has no row](../images/web-push-notifications/devices.png)

*The store should match the devices that still exist.*

Logout needs care on shared family phones. Tell the server first while the session is alive and then unsubscribe.

```js
const logout = async () => {
  const registration = await navigator.serviceWorker.ready;
  const subscription = await registration.pushManager.getSubscription();

  if (subscription) {
    await fetch("/api/push/subscriptions", {
      method: "DELETE",
      credentials: "include",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ endpoint: subscription.endpoint }),
    });
    await subscription.unsubscribe();
  }

  await endSession();
};
```

---

## 8. Platform Limits

These rules keep changing so check current browser docs before you promise a feature.

| Limit | What Happens Today | What You Do |
|---|---|---|
| iPhone and iPad | Push works only after the user adds the site to the home screen | Feature check and show those steps |
| Silent or noisy sites | Browsers punish silent pushes and Chrome can take permission back from sites that get few clicks | Show something for each push and send less |
| Sleeping phones | Battery savers can hold a message and the push service drops it after a time limit | Treat delivery as best effort |
| Payload size | Around 4 KB | Send a line of text and a URL |

Install steps are in Web App Manifest and Installability. Alerts inside an open page belong to Real Time Notifications in the UI and a list of past alerts belongs to Design a Notification Center.

Noise is the one limit you control. Give each stream of updates one `tag` such as `trip-4471` and ten updates show as one notification with the latest text. Set `renotify` only on the update worth a second buzz.

> **Golden Rule**
> 
> Treat push as a bonus channel. Anything a user must not miss needs a second path such as SMS or email.

---

## 9. A Real Story: The Bus Alert That Came After the Bus

Nagercoil sits near the southern tip of India and many families there have someone working in Chennai. Sleeper buses leave every evening and stop at roadside points along the highway.

A family bus operator there runs 22 buses and sells tickets on its website. Owner Selvin Jebaraj was tired of calls asking where the bus was. He asked frontend developer Nivetha Thanumalayan for live alerts and stopped paying for SMS. She shipped web push in a week.

The prompt opened on the home page for anyone checking fares and seven in ten visitors blocked it. The tracker sent a push each time the arrival time moved so phones buzzed a dozen times a trip. Every tap opened a new tab. A son logged out of his father's phone and the father kept getting the son's alerts. iPhone users got nothing and four sends in ten came back as 410.

Then came one night in Kovilpatti. Retired teacher Muthulakshmi stood at the bypass stop with a box of kadalai mittai for her grandchildren. Her phone was in battery saver. The 15 minute alert landed 40 minutes late and the bus had already gone. No SMS came either.

> 💡 **Step by Step**
> 
> - Nivetha moved the prompt behind a soft card on the ticket confirmed screen.
> - Each trip got one `tag` and only the last alert used `renotify`.
> - The tap handler focused an open ticket tab or opened one.
> - Logout deleted the row and the server deleted endpoints on 404 or 410.
> - A settings page split trip updates from offers.
> - iPhone users saw home screen steps and SMS came back for the last alert.

![Six areas compared between launch week and after the fix](../images/web-push-notifications/story.png)

*Same push service with far fewer buzzes.*

Acceptance rose from 9 in 100 to 52 in 100 and complaints about missed buses nearly stopped.

---

## 10. Model Web Push in JavaScript

Node has no push APIs. This demo is a tiny model with a fake push service and a subscription store and a fake worker on a fake clock. It models the rules and is not the real browser API. It needs Node.js 18 or newer.

```js
const ORIGIN = "https://nightbus.example";

let minute = 21 * 60;
const time = () => `${String(Math.floor(minute / 60)).padStart(2, "0")}:${String(minute % 60).padStart(2, "0")}`;
const later = (minutes) => {
  minute += minutes;
};
const say = (text) => console.log(`${time()}  ${text}`);
const part = (title) => console.log(`\n${title}`);
const count = (n, word) => `${n} ${word}${n === 1 ? "" : word.endsWith("z") ? "es" : "s"}`;

const UI_FOR = {
  default: "show the soft ask at a good moment",
  granted: "check the subscription and show the settings page",
  denied: "hide the ask and show the site settings steps",
};

const pushService = {
  count: 0,
  routes: new Map(),
  held: [],

  create(device) {
    this.count += 1;
    const endpoint = `https://push.example/send/${String(this.count).padStart(3, "0")}`;
    this.routes.set(endpoint, device);
    return endpoint;
  },

  kill(endpoint) {
    this.routes.delete(endpoint);
  },

  send(endpoint, message, ttl = 60) {
    const device = this.routes.get(endpoint);
    if (!device) return 410;
    if (device.asleep) this.held.push({ device, message, ttl, sentAt: minute });
    else device.deliver(message);
    return 201;
  },

  wake(device) {
    device.asleep = false;
    say(`${device.name} wakes up`);
    const mine = this.held.filter((item) => item.device === device);
    this.held = this.held.filter((item) => item.device !== device);
    for (const { message, ttl, sentAt } of mine) {
      const age = minute - sentAt;
      if (age > ttl) say(`"${message.body}" expired after ${ttl} minutes and is dropped`);
      else {
        say(`"${message.body}" lands ${age} minutes late`);
        device.deliver(message);
      }
    }
  },
};

const store = {
  rows: [],
  save(row) {
    this.rows = this.rows.filter((item) => item.endpoint !== row.endpoint).concat(row);
  },
  remove(endpoint) {
    this.rows = this.rows.filter((item) => item.endpoint !== endpoint);
  },
  forUser(user) {
    return this.rows.filter((item) => item.user === user);
  },
};

const settings = { muthu: { trips: true, offers: false } };

const sendToUser = (user, category, message) => {
  say(`server sends "${message.body}"`);
  if (!settings[user][category]) return say(`  ${category} is off in settings so nothing goes out`);
  const rows = store.forUser(user);
  if (rows.length === 0) return say("  no rows for this user so nothing goes out");
  for (const row of rows) {
    const status = pushService.send(row.endpoint, message);
    const dead = status === 404 || status === 410;
    if (dead) store.remove(row.endpoint);
    say(`  ${row.device} answered ${status}${dead ? " so the row is deleted" : ""}`);
  }
};

class Device {
  constructor(name, answer = "granted") {
    this.name = name;
    this.answer = answer;
    this.permission = "default";
    this.endpoint = null;
    this.asleep = false;
    this.shown = [];
    this.tabs = [];
    this.buzzes = 0;
    this.calls = 0;
    this.strikes = 0;
    this.onPush = (message) => this.showNotification(message.title, message);
  }

  requestPermission() {
    if (this.permission !== "default") {
      say(`${this.name} state is ${this.permission} so no prompt appears`);
      return this.permission;
    }
    this.permission = this.answer;
    say(`${this.name} browser prompt answered ${this.answer}`);
    return this.permission;
  }

  subscribe(user) {
    if (this.requestPermission() !== "granted") return;
    this.endpoint = pushService.create(this);
    store.save({ user, device: this.name, endpoint: this.endpoint });
    say(`${this.name} subscribed at ${this.endpoint}`);
  }

  logout() {
    store.remove(this.endpoint);
    pushService.kill(this.endpoint);
    this.endpoint = null;
    say(`${this.name} logs out so the row is deleted and unsubscribe runs`);
  }

  deliver(message) {
    const before = this.calls;
    this.onPush(message);
    if (this.calls > before) return;
    this.strikes += 1;
    this.showNotification("Night Bus", { body: "This site has been updated in the background" });
  }

  showNotification(title, options) {
    this.calls += 1;
    const item = { title, ...options };
    const index = options.tag ? this.shown.findIndex((old) => old.tag === options.tag) : -1;
    if (index === -1) {
      this.shown.push(item);
      this.buzzes += 1;
      return;
    }
    this.shown[index] = item;
    if (options.renotify) this.buzzes += 1;
  }

  click() {
    const { url } = this.shown.shift();
    const target = new URL(url, ORIGIN).href;
    const tab = this.tabs.find((item) => item === target);
    if (tab) say(`tap finds a tab on ${url} so focus runs`);
    else {
      this.tabs.push(target);
      say(`tap finds no tab on ${url} so openWindow runs`);
    }
    say(`${this.name} has ${count(this.tabs.length, "tab")} and ${count(this.shown.length, "notification")} left`);
  }
}

const eta = (minutes, tag, renotify = false) => ({
  title: "Bus to Chennai",
  body: `Kovilpatti in ${minutes} minutes`,
  url: "/trips/4471",
  tag,
  renotify,
});

const replay = (name, tag) => {
  const device = new Device(name);
  device.subscribe("replay");
  const updates = [55, 45, 35, 25, 15];
  updates.forEach((minutes, index) => {
    later(1);
    pushService.send(device.endpoint, eta(minutes, tag, Boolean(tag) && index === updates.length - 1));
  });
  say(`${name} shows ${count(device.shown.length, "notification")} after ${count(device.buzzes, "buzz")}`);
  return device;
};

part("Part 1: the permission state picks the UI");
for (const [state, action] of Object.entries(UI_FOR)) say(`${`${state}:`.padEnd(9)}${action}`);
const tablet = new Device("Tablet", "denied");
say("Tablet user taps Not now on the soft ask so the state stays default");
later(1);
say("Tablet user taps Yes on the next trip");
tablet.requestPermission();
later(1);
say("Tablet code tries one more time");
tablet.requestPermission();

part("Part 2: one user subscribes on two devices");
const phone = new Device("Phone");
const laptop = new Device("Laptop");
later(1);
phone.subscribe("muthu");
later(1);
laptop.subscribe("muthu");
say(`store has ${count(store.forUser("muthu").length, "row")} for muthu`);

part("Part 3: send to both and clean a dead endpoint");
later(5);
sendToUser("muthu", "trips", { title: "Night Bus", body: "Ticket confirmed", url: "/trips/4471", tag: "trip-4471" });
later(5);
say("Laptop clears its site data so its endpoint dies");
pushService.kill(laptop.endpoint);
later(5);
sendToUser("muthu", "trips", { title: "Night Bus", body: "Bus left Nagercoil", url: "/trips/4471", tag: "trip-4471" });
later(5);
sendToUser("muthu", "trips", { title: "Night Bus", body: "Bus crossed Tirunelveli", url: "/trips/4471", tag: "trip-4471" });
sendToUser("muthu", "offers", { title: "Night Bus", body: "Festival offer", url: "/offers" });

part("Part 4: tag collapses many updates into one");
replay("No tag build");
const tagged = replay("Tag build", "trip-4471");
say(`Tag build still reads "${tagged.shown[0].body}"`);

part("Part 5: a tap focuses an open tab or opens a new one");
tagged.tabs.push(new URL("/offers", ORIGIN).href);
say("Tag build has one tab open on /offers");
tagged.click();
later(2);
pushService.send(tagged.endpoint, eta(5, "trip-4471", true));
tagged.click();

part("Part 6: a push that shows nothing");
const silent = new Device("Silent build");
silent.onPush = () => {};
silent.subscribe("replay");
later(1);
pushService.send(silent.endpoint, eta(5));
say(`browser adds "${silent.shown[0].body}"`);
say(`Silent build now has ${count(silent.strikes, "strike")}`);

part("Part 7: a sleeping phone");
phone.asleep = true;
say("Phone goes to sleep in battery saver");
later(4);
sendToUser("muthu", "trips", { title: "Bus to Chennai", body: "Kovilpatti in 15 minutes", url: "/trips/4471", tag: "trip-4471" });
pushService.send(phone.endpoint, { title: "Night Bus", body: "Seat upgrade offer", url: "/offers" }, 20);
later(40);
pushService.wake(phone);

part("Part 8: logout on a shared phone");
later(5);
phone.logout();
sendToUser("muthu", "trips", { title: "Night Bus", body: "Rate your trip", url: "/trips/4471", tag: "trip-4471" });
say(`store has ${count(store.forUser("muthu").length, "row")} for muthu`);
```

Save it as web_push_model.mjs and run `node web_push_model.mjs` in a terminal.

```plaintext

Part 1: the permission state picks the UI
21:00  default: show the soft ask at a good moment
21:00  granted: check the subscription and show the settings page
21:00  denied:  hide the ask and show the site settings steps
21:00  Tablet user taps Not now on the soft ask so the state stays default
21:01  Tablet user taps Yes on the next trip
21:01  Tablet browser prompt answered denied
21:02  Tablet code tries one more time
21:02  Tablet state is denied so no prompt appears

Part 2: one user subscribes on two devices
21:03  Phone browser prompt answered granted
21:03  Phone subscribed at https://push.example/send/001
21:04  Laptop browser prompt answered granted
21:04  Laptop subscribed at https://push.example/send/002
21:04  store has 2 rows for muthu

Part 3: send to both and clean a dead endpoint
21:09  server sends "Ticket confirmed"
21:09    Phone answered 201
21:09    Laptop answered 201
21:14  Laptop clears its site data so its endpoint dies
21:19  server sends "Bus left Nagercoil"
21:19    Phone answered 201
21:19    Laptop answered 410 so the row is deleted
21:24  server sends "Bus crossed Tirunelveli"
21:24    Phone answered 201
21:24  server sends "Festival offer"
21:24    offers is off in settings so nothing goes out

Part 4: tag collapses many updates into one
21:24  No tag build browser prompt answered granted
21:24  No tag build subscribed at https://push.example/send/003
21:29  No tag build shows 5 notifications after 5 buzzes
21:29  Tag build browser prompt answered granted
21:29  Tag build subscribed at https://push.example/send/004
21:34  Tag build shows 1 notification after 2 buzzes
21:34  Tag build still reads "Kovilpatti in 15 minutes"

Part 5: a tap focuses an open tab or opens a new one
21:34  Tag build has one tab open on /offers
21:34  tap finds no tab on /trips/4471 so openWindow runs
21:34  Tag build has 2 tabs and 0 notifications left
21:36  tap finds a tab on /trips/4471 so focus runs
21:36  Tag build has 2 tabs and 0 notifications left

Part 6: a push that shows nothing
21:36  Silent build browser prompt answered granted
21:36  Silent build subscribed at https://push.example/send/005
21:37  browser adds "This site has been updated in the background"
21:37  Silent build now has 1 strike

Part 7: a sleeping phone
21:37  Phone goes to sleep in battery saver
21:41  server sends "Kovilpatti in 15 minutes"
21:41    Phone answered 201
22:21  Phone wakes up
22:21  "Kovilpatti in 15 minutes" lands 40 minutes late
22:21  "Seat upgrade offer" expired after 20 minutes and is dropped

Part 8: logout on a shared phone
22:26  Phone logs out so the row is deleted and unsubscribe runs
22:26  server sends "Rate your trip"
22:26    no rows for this user so nothing goes out
22:26  store has 0 rows for muthu
```

Here is what each part does.

1. **pushService.** Hands out endpoints and answers 201 or 410 and holds messages for sleeping devices.
2. **sendToUser.** Checks settings and deletes rows that come back dead.
3. **showNotification.** Replaces a matching tag and buzzes again only with `renotify`.

Look at Part 7. The push service answered 201 while the phone slept and the alert landed 40 minutes late. So 201 means accepted and never means seen. In Part 4 the tag turns five notifications into one. In Part 5 a tab on `/offers` does not count as a match.

Change the offer's limit from 20 to 60 in Part 7 and run it again. The offer now lands late too.

---

## 11. Common Mistakes

Most of these pass on a laptop with the tab open.

- Calling `requestPermission` on page load.
- Leaving out `event.waitUntil` so the worker stops early.
- Sharing one `tag` across unrelated updates so a new order hides an old one.
- Putting private details in the text. It shows on the lock screen.
- Testing only with the app open and never on a sleeping phone.

---

## 12. Interview Questions

These check that you can trace a push end to end.

| Question | Short Answer |
|---|---|
| How do the Push API and Notifications API differ? | One delivers a message to the worker. The other draws it on the screen. |
| Why does push need a service worker? | The page may be closed. The browser wakes the worker instead. |
| Why use a soft ask? | A no on your card costs nothing. A no on the browser prompt is close to permanent. |
| How do you avoid duplicate tabs on tap? | Focus a match from `clients.matchAll` and call `openWindow` only when none matches. |
| Ten updates arrive for one order. What then? | Use one `tag` so each replaces the last and `renotify` only for the one that matters. |
| What should happen on a 410? | The subscription is gone so the server deletes the row. |
| Can push carry a critical alert alone? | No. It can arrive late or never so keep a second channel. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- The Push API delivers and the Notifications API displays.
- Subscribe with `userVisibleOnly` and the VAPID public key and post the result.
- Every push must end in `showNotification` inside `event.waitUntil`.
- On a tap close the notification and focus a matching tab or open one.
- Soft ask first at a moment of value because `denied` rarely comes back.
- Resync on start and unsubscribe on logout and delete endpoints on 404 or 410.
- Use `tag` to collapse updates and never trust push alone for urgent alerts.

The next lesson **Background Sync** shows how a worker finishes a failed send once the network returns.
