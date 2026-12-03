# Cross Tab State Sync

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/cross-tab-state-sync

People open the same app in many tabs. A seller keeps orders in one tab and stock in another and billing in a third. Each tab is a separate page with its own JavaScript memory and its own store. Log out in one and the others still show the old account. Add to the cart in one and the badge in the others stays wrong. **Cross tab sync** is how tabs of the same site tell each other about changes so the app behaves like one app instead of five strangers.

![Kavita logs out in tab 1. A message on the session channel reaches tabs 2 and 3 and each clears its store. Every tab then shows the login screen](../images/cross-tab-state-sync/overview.png)

*One action in one tab and every open tab follows.*

This lesson sorts state into what should match across tabs and what should stay with one tab. It compares the storage event with BroadcastChannel and shows how one tab can lead shared work through the Web Locks API. It also covers echo loops and tabs that open late. A tractor parts dealer in Hisar shows what goes wrong when every tab acts alone.

---

## 1. Understanding Cross Tab Sync

These words come up whenever tabs share state.

- **Tab:** One page of the app with its own memory and store. Tabs of one site share cookies and storage but not variables.
- **Same origin:** The same scheme and host and port. Only same origin tabs can talk through these browser channels.
- **Storage event:** An event the browser fires in other same origin tabs when localStorage changes.
- **BroadcastChannel:** A named channel that delivers a message to every other channel object with the same name in the same origin.
- **Leader tab:** The one tab chosen to do shared work such as holding a live socket.
- **Web Locks:** A browser API that lets only one tab hold a named lock at a time.
- **Echo loop:** Tabs that keep sending a change back and forth because applying it sends it again.

> 💡 **Think of It Like This**
> 
> Think about the security team of a large gated township with three gates. Each guard carries a walkie talkie on the same channel. When a resident calls the main gate to say no visitors for flat 1204 today the guard there says it once on the channel. The guards at the other two gates hear it. The speaker does not need to hear his own voice back.
> 
> The main gate also keeps a register. A guard back from his round reads the register instead of trusting that he heard every call. Only one guard answers the intercom from the flats at a time and when he goes off shift the next guard takes it. Nobody announces his tea break because it matters only at his own gate. If every guard repeated each message he heard the channel would never go quiet.
> 
> **The walkie talkie channel is a BroadcastChannel. The register is a value kept in storage that late tabs read. The guard on the intercom is the leader tab and the shift change is the lock passing on. Tea breaks are state that belongs to one tab. Guards repeating every call make an echo loop.**

---

## 2. What Should Match Across Tabs

Not every piece of state should sync. Decide piece by piece before you pick a channel.

![The login session and current user and theme and language and cart counts and the selected warehouse should match in every tab. The route and filters and scroll position and open dialogs and unsent drafts and the record being edited stay separate in each tab](../images/cross-tab-state-sync/scope.png)

*Sync what describes the user and the account. Keep what describes this one view in its own tab.*

| State | Sync It? | How |
|---|---|---|
| Logout and account switch | Always | Tell every tab to clear its store and load the new user |
| Theme and language | Yes | Store the value and apply it when it changes |
| Server data such as the cart | Send a signal only | Send the query key and let each tab refetch |
| Route and filters | No | They live in each tab's own URL |
| Unsent drafts | No | Each tab owns its own form |

Some products keep things per tab on purpose. Gmail puts the signed in account in the URL with paths like /mail/u/0 and /mail/u/1 so two tabs can show two accounts side by side. For server data send a small signal and not the data itself. The same query key that drives invalidation inside one tab works across tabs too.

---

## 3. The Storage Event

The oldest channel needs no new API. When one tab writes to localStorage the browser fires a storage event in every other tab of the same origin. The tab that wrote does not get it.

```js
function setTheme(theme) {
  localStorage.setItem("theme", theme);
  applyTheme(theme);
}

window.addEventListener("storage", (event) => {
  if (event.key === "theme" && event.newValue) applyTheme(event.newValue);
});
```

The event carries the key with the old and new values as strings. The value also stays in storage so a tab opened later reads it at start. That makes storage a good fit for shared values such as a theme or a selected warehouse.

---

## 4. BroadcastChannel for Events

Some changes are events rather than values. Logout and a new order are two examples. BroadcastChannel suits them better.

```js
const session = new BroadcastChannel("session");

export async function logout() {
  await api.logout();
  clearStore();
  session.postMessage({ type: "logout" });
  location.assign("/login");
}

session.onmessage = ({ data }) => {
  if (data.type === "logout") {
    clearStore();
    location.assign("/login");
  }
};
```

Any tab or iframe or worker of the same origin can open a channel by name. A message reaches every other channel object with that name but not the object that sent it. Messages are copied with the structured clone algorithm so objects and arrays and dates arrive intact. Functions cannot be sent.

| Question | Storage Event | BroadcastChannel |
|---|---|---|
| What it carries | A key with old and new string values | Any value structured clone can copy |
| Does the sender hear it | No | Not on the object that sent it |
| Is it there for tabs opened later | Yes because the value stays in storage | No. A message is gone once delivered |
| Best for | Shared values such as a theme | Events such as logout or a new order |

Many apps use both. The value lives in storage for late tabs and a message tells open tabs to act now. A service worker can also message every open tab it controls. A SharedWorker can hold one connection for all tabs but check its support on the mobile browsers you target first.

---

## 5. One Leader for Shared Work

Some work should happen once per browser and not once per tab. A live socket and polling and a notification sound and a token refresh are common examples.

![The order server talks to tab 1 which holds the leader lock and the only socket. Tab 1 broadcasts on the orders channel and the other tabs update their badges. When tab 1 closes the lock passes to the next waiting tab](../images/cross-tab-state-sync/leader.png)

*One tab does the shared work and tells the rest.*

The Web Locks API makes leader election short. Every tab asks for the same lock. The first one gets it and the rest wait in line. A callback that returns a promise which never settles keeps the lock until the tab closes. Then the browser hands it to the next tab in line.

```js
const orders = new BroadcastChannel("orders");

navigator.locks.request("orders-leader", () => {
  const socket = new WebSocket("wss://desk.example.in/orders");
  socket.onmessage = (event) => {
    const order = JSON.parse(event.data);
    playChime();
    orders.postMessage({ type: "new-order", order });
  };
  return new Promise(() => {});
});
```

The same tool fixes token refresh races. With rotating refresh tokens two tabs that refresh together send the same token twice and the server can reject the second one. Wrap the refresh in a lock so the second tab waits and then finds a fresh token already saved.

---

## 6. Loops and Late Tabs

Three small bugs show up in almost every first version.

![Tab 1 sets the cart count to 1 and the message reaches tab 2. If tab 2 sends it again tabs 1 and 3 hear it and send it again without end. If not everything is quiet after two messages](../images/cross-tab-state-sync/echo.png)

*Apply a change from another tab without sending it again.*

- **Echo loops.** If applying a remote change runs the same code that broadcasts local changes the message bounces forever. Mark remote changes and never send them on.
- **Order.** Two tabs can change one value at nearly the same moment. Attach a counter or a timestamp and ignore anything older than what the tab already holds.
- **Late and sleeping tabs.** A tab opened later never sees earlier messages and browsers may freeze or discard background tabs. When a tab becomes visible read the shared values once from storage or the server.

> **Golden Rule**
> 
> Keep shared values where a new tab can read them. Use messages only to tell open tabs to act now.

---

## 7. A Real Story: Five Chimes for One Order

Hisar in Haryana sits in the middle of a large farming belt. A company there sells tractor and farm machine spare parts to village dealers across the state. Six people on its sales desk use an internal order dashboard all day with five to eight tabs open each.

Owner Rajbir Punia kept hearing the same complaints. Every new order played its chime in every open tab so one order rang five or six times. Staff muted their tabs and then missed orders during lunch. Each tab opened its own live socket so the server held more than forty sockets for six people. Switching from the Hisar warehouse to the Sirsa warehouse in one tab left the other tabs on Hisar and one afternoon a clerk booked stock from the wrong one. Worst of all at the shared counter computer Kavita logged out and Sandeep logged in. Her old tabs still showed her draft and the next order from one of them went out under Sandeep's name.

Frontend developer Sachin Godara redesigned how the tabs talk to each other.

> 💡 **Step by Step**
> 
> - He listed every piece of state and marked it shared or per tab. Session and warehouse and theme were shared. Routes and filters and drafts stayed per tab.
> - A session channel told every tab about logout and login. Each tab cleared its store and drafts and loaded the new user.
> - The warehouse lived in localStorage. Other tabs picked it up through the storage event and showed a short notice that it had changed.
> - A Web Lock chose one leader tab. Only the leader held the socket and played the chime and it broadcast each order to the rest.
> - Remote changes were applied quietly and never sent on.
> - A hidden tab that became visible read the session and warehouse once more.

![Before the fix one order rang five chimes and every tab had a socket. A warehouse change stayed in one tab and old tabs kept the last user. After it the leader tab rings once and holds the only socket. The warehouse syncs with a notice and logout clears every tab](../images/cross-tab-state-sync/story.png)

*Same dashboard. The tabs now behave like one app.*

Staff unmuted their tabs because one order now meant one chime. The socket count dropped to about one per person and no order went out under the wrong name again.

---

## 8. Simulate Tabs in JavaScript

Node has no tabs so this demo builds a tiny pretend browser. It has shared storage and named channels and a lock manager and a list of sockets. Messages wait in a queue and run in order so the output is the same every time.

The code needs Node.js 18 or newer and uses no packages.

```js
function createBrowser() {
  const storage = new Map();
  const queue = [];
  const channels = [];
  const locks = new Map();
  const sockets = [];
  const tabs = [];
  const browser = { cookie: { user: null }, sockets, delivered: 0 };

  browser.openTab = (id) => {
    const tab = { id, open: true, storageListeners: [] };
    tab.channel = (name) => {
      const ch = {
        name,
        tab,
        onmessage: null,
        postMessage(data) {
          for (const other of channels) {
            if (other === ch || other.name !== name || !other.tab.open) continue;
            const copy = structuredClone(data);
            queue.push(() => other.tab.open && other.onmessage && other.onmessage({ data: copy }));
          }
        },
      };
      channels.push(ch);
      return ch;
    };
    tab.localStorage = {
      getItem: (key) => storage.get(key) ?? null,
      setItem(key, value) {
        const oldValue = storage.get(key) ?? null;
        if (oldValue === String(value)) return;
        storage.set(key, String(value));
        for (const other of tabs) {
          if (other === tab || !other.open) continue;
          for (const fn of other.storageListeners) queue.push(() => fn({ key, oldValue, newValue: String(value) }));
        }
      },
    };
    tab.onStorage = (fn) => tab.storageListeners.push(fn);
    tab.requestLock = (name, granted) => {
      const lock = locks.get(name) ?? { holder: null, waiting: [] };
      locks.set(name, lock);
      if (!lock.holder) {
        lock.holder = tab;
        granted();
      } else lock.waiting.push({ tab, granted });
    };
    tab.openSocket = (onOrder) => sockets.push({ tab, onOrder });
    tab.close = () => {
      tab.open = false;
      for (let i = sockets.length - 1; i >= 0; i--) if (sockets[i].tab === tab) sockets.splice(i, 1);
      for (const lock of locks.values()) {
        if (lock.holder !== tab) continue;
        lock.holder = null;
        const next = lock.waiting.shift();
        if (next) {
          lock.holder = next.tab;
          next.granted();
        }
      }
    };
    tabs.push(tab);
    return tab;
  };

  browser.run = (limit = 100) => {
    let count = 0;
    while (queue.length && count < limit) {
      queue.shift()();
      count++;
    }
    browser.delivered += count;
    return { count, left: queue.length };
  };

  browser.pushOrder = (order) => {
    for (const s of [...sockets]) s.onOrder(order);
    browser.run();
  };
  return browser;
}

console.log("1. Warehouse switched to Sirsa in tab 1");
{
  const browser = createBrowser();
  const tabs = [1, 2, 3].map((n) => browser.openTab(n));
  const heard = new Map(tabs.map((t) => [t.id, "no "]));
  for (const t of tabs) {
    t.onStorage((e) => e.key === "warehouse" && heard.set(t.id, "yes"));
    t.channel("warehouse").onmessage = () => {};
  }
  tabs[0].localStorage.setItem("warehouse", "Sirsa");
  tabs[0].channel("warehouse").postMessage({ warehouse: "Sirsa" });
  browser.run();
  console.log(`   storage event heard   ${tabs.map((t) => `tab ${t.id} ${heard.get(t.id)}`).join("  ")}`);
  const late = browser.openTab(4);
  let oldMessages = 0;
  late.channel("warehouse").onmessage = () => oldMessages++;
  browser.run();
  console.log(`   tab 4 opened later    reads ${late.localStorage.getItem("warehouse")} from storage and gets ${oldMessages} old messages`);
}

console.log("\n2. Tab 1 adds an item and the cart count syncs to two other tabs");
for (const fixed of [false, true]) {
  const browser = createBrowser();
  const tabs = [1, 2, 3].map((n) => {
    const tab = browser.openTab(n);
    const ch = tab.channel("cart");
    tab.count = 0;
    tab.setCount = (value, fromOtherTab) => {
      tab.count = value;
      if (!(fixed && fromOtherTab)) ch.postMessage({ count: value });
    };
    ch.onmessage = ({ data }) => tab.setCount(data.count, true);
    return tab;
  });
  tabs[0].setCount(1, false);
  const { count, left } = browser.run(100);
  const label = fixed ? "apply remote changes quietly" : "send again on every change  ";
  const ending = left ? `stopped by the cap with ${left} still queued` : "then quiet";
  console.log(`   ${label}  ${String(count).padStart(3)} messages delivered  ${ending}`);
}

console.log("\n3. Four tabs of the order desk and three new orders");
for (const leaderOnly of [false, true]) {
  const browser = createBrowser();
  let chimes = 0;
  const tabs = [1, 2, 3, 4].map((n) => {
    const tab = browser.openTab(n);
    const ch = tab.channel("orders");
    tab.badge = 0;
    const onOrder = () => {
      chimes++;
      tab.badge++;
      if (leaderOnly) ch.postMessage({ badge: tab.badge });
    };
    if (!leaderOnly) tab.openSocket(onOrder);
    else {
      ch.onmessage = ({ data }) => (tab.badge = data.badge);
      tab.requestLock("orders-leader", () => {
        tab.leader = true;
        tab.openSocket(onOrder);
      });
    }
    return tab;
  });
  for (let i = 0; i < 3; i++) browser.pushOrder({ id: 501 + i });
  const label = leaderOnly ? "one leader tab     " : "every tab alone    ";
  console.log(`   ${label}  sockets ${browser.sockets.length}  chimes ${String(chimes).padStart(2)}  badges ${tabs.map((t) => t.badge).join(" ")}`);
  if (leaderOnly) {
    tabs[0].close();
    const next = tabs.find((t) => t.leader && t.open);
    chimes = 0;
    browser.pushOrder({ id: 504 });
    console.log(`   ${"tab 1 closes".padEnd(19)}  sockets ${browser.sockets.length}  chimes ${String(chimes).padStart(2)}  badges ${tabs.filter((t) => t.open).map((t) => t.badge).join(" ")}  as tab ${next.id} took the lock`);
  }
}

console.log("\n4. Kavita logs out in tab 1 and Sandeep logs in there");
for (const synced of [false, true]) {
  const browser = createBrowser();
  browser.cookie.user = "Kavita";
  const tabs = [1, 2, 3].map((n) => {
    const tab = browser.openTab(n);
    const ch = tab.channel("session");
    tab.user = browser.cookie.user;
    tab.draftLines = 3;
    tab.resetFor = (user) => {
      tab.user = user;
      tab.draftLines = 0;
    };
    ch.onmessage = ({ data }) => tab.resetFor(data.user);
    tab.session = ch;
    return tab;
  });
  for (const user of [null, "Sandeep"]) {
    browser.cookie.user = user;
    tabs[0].resetFor(user);
    if (synced) tabs[0].session.postMessage({ user });
    browser.run();
  }
  const t2 = tabs[1];
  const label = synced ? "session broadcast" : "no sync          ";
  console.log(`   ${label}  tab 2 shows ${t2.user.padEnd(7)} with ${t2.draftLines} draft lines  its next order is sent as ${browser.cookie.user}`);
}
```

Save the file as tab_sync.mjs and run `node tab_sync.mjs` in a terminal.

```plaintext
1. Warehouse switched to Sirsa in tab 1
   storage event heard   tab 1 no   tab 2 yes  tab 3 yes
   tab 4 opened later    reads Sirsa from storage and gets 0 old messages

2. Tab 1 adds an item and the cart count syncs to two other tabs
   send again on every change    100 messages delivered  stopped by the cap with 102 still queued
   apply remote changes quietly    2 messages delivered  then quiet

3. Four tabs of the order desk and three new orders
   every tab alone      sockets 4  chimes 12  badges 3 3 3 3
   one leader tab       sockets 1  chimes  3  badges 3 3 3 3
   tab 1 closes         sockets 1  chimes  1  badges 4 4 4  as tab 2 took the lock

4. Kavita logs out in tab 1 and Sandeep logs in there
   no sync            tab 2 shows Kavita  with 3 draft lines  its next order is sent as Sandeep
   session broadcast  tab 2 shows Sandeep with 0 draft lines  its next order is sent as Sandeep
```

Here is what each part of the code does.

1. **createBrowser.** Holds shared storage and channels and locks and sockets. A storage write queues events for other tabs only. A channel message goes to every other object with the same name.
2. **requestLock.** Grants the lock to the first tab and queues the rest. Closing the holder hands it to the next tab.
3. **setCount.** Applies a cart count and sends it on unless the fixed version sees it came from another tab.
4. **The session channel.** Resets the user and drafts of every tab on logout and login.

Only tabs 2 and 3 heard the storage event. Tab 4 opened later found Sirsa in storage but got none of the old messages. Sending every change again hit the cap of 100 messages with more queued while quiet apply needed two. Four lone tabs held four sockets and rang twelve chimes for three orders. One leader held one socket and rang three. When tab 1 closed tab 2 took the lock and the next order rang once. Without a session broadcast tab 2 still showed Kavita's draft while its next order went out as Sandeep.

Try these changes yourself.

1. Add a fifth tab to part 3 and check that the socket count stays at one.
2. Close tab 2 after tab 1 and see which tab takes the lock next.
3. Add a version number to each cart message and ignore any message older than the tab's current version.

---

## 9. Common Mistakes

These mistakes make a multi tab app feel broken.

- Syncing everything including routes and drafts.
- Leaving old tabs signed in as the previous user after logout or a change of account.
- Opening a socket and playing sounds in every tab.
- Sending on a change that came from another tab.
- Relying on messages for state a new tab needs at start.
- Copying large server data between tabs instead of a signal to refetch.

---

## 10. Interview Questions

These questions check whether you can keep many tabs consistent.

| Question | Short Answer |
|---|---|
| How do tabs of one site talk to each other? | Through the storage event and BroadcastChannel. Service workers and SharedWorkers can relay too. |
| Does the tab that writes to localStorage get a storage event? | No. Only the other same origin tabs do. |
| When is BroadcastChannel the better choice? | For events such as logout that carry objects and need no stored value. |
| How do you keep one socket for many tabs? | Elect a leader with a Web Lock. The leader holds the socket and broadcasts to the rest. |
| What happens when the leader tab closes? | The lock is released and the next waiting tab becomes the leader. |
| How do you stop echo loops? | Apply remote changes without broadcasting them again. |
| What should a logout in one tab do? | Every tab clears its store and drafts and shows the login screen. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Each tab has its own store but shares cookies and storage with its siblings.
- Sync session and theme and account choices. Keep routes and drafts per tab.
- The storage event suits shared values and reaches every tab except the writer.
- BroadcastChannel suits events and is not kept for tabs opened later.
- Use a Web Lock to pick one leader for sockets and sounds and token refresh.
- Apply remote changes quietly and reread shared values when a tab becomes visible.

This closes the module on state management. The next lesson **Fetch API vs Axios** opens the module on client side data fetching.
