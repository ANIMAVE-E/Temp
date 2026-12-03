# Live Feeds and New Content Banners

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/live-feeds-and-new-content-banners

In **Real Time Notifications in the UI** we told one user about events that concern them. A feed is different. Posts and comments keep arriving for everyone while the user is busy reading. If each one lands at the top the whole page slides down under their thumb.

![A new post is dropped if its id is loaded and then goes in directly when the user is idle at the top or waits in a buffer behind a pill](../images/live-feeds-and-new-content-banners/overview.png)

*Every live post passes one check before it touches the list.*

This lesson covers timelines and comment threads and activity streams and news feeds. You will learn the pending buffer and the pill and scroll anchoring. Dedup and cursors and edits in place and accessibility follow. A Node script then runs a fake viewport through the flow.

---

## 1. Understanding the Terms

Learn these words first.

- **Live feed:** A list that gains new items while it is open.
- **Pending buffer:** New items held in memory and not yet drawn.
- **New posts pill:** A small button that shows how many items wait.
- **Scroll anchor:** The item that must keep its place on screen.
- **Newest cursor:** The marker for the latest item the client holds.
- **Oldest cursor:** The marker used to load older items at the bottom.

> 💡 **Think of It Like This**
> 
> Picture a district library reading room in the morning. An old man is halfway through a long article in a bound newspaper file.
> 
> The fresh papers arrive at ten. The librarian does not slide them into the file under his hands. He stacks them on the counter and puts up a small board that says three new papers.
> 
> The reader walks over when he likes. In an empty room the librarian files them at once.
> 
> **The counter is the buffer. The board is the pill. The empty room is the user at the top.**

---

## 2. Why New Items Should Wait

Inserting above the reader causes a layout shift nobody wanted.

Say a user is reading post 8 and three posts arrive at the top. Everything below moves down and the user loses their line. A tap meant for Like lands on another post. **Cumulative Layout Shift Fixes** covered why this hurts.

![Inserting at once makes content jump and causes wrong taps while buffering keeps content still and lets one tap insert and scroll up](../images/live-feeds-and-new-content-banners/choices.png)

*The pill hands control back to the reader.*

So hold new items in a buffer and show a pill such as 5 new posts. A tap inserts them and scrolls smoothly to the top. Insert directly only when the user is idle at the very top.

> **Golden Rule**
> 
> Golden Rule: Never move content the user is reading. New items wait until the user asks for them or is already at the top.

---

## 3. Scroll Anchoring

Sometimes items must go in above the reader without a jump.

Browsers help with `overflow-anchor` which defaults to auto. The browser picks an anchor element and shifts the scroll so it stays put. Older Safari never supported it. Virtual lists and absolutely placed rows can break it too.

The manual fix measures the top visible row before inserting. Measure it again after and add the difference to scrollTop.

![Find the first visible item and note its distance from the top and insert above and then add the height gained to scrollTop](../images/live-feeds-and-new-content-banners/anchor.png)

*Measure before and after and correct the gap.*

```js
function insertAbove(scroller, newItems) {
  const anchor = firstVisibleRow(scroller);
  const before = anchor.getBoundingClientRect().top;
  store.prepend(newItems);
  renderNow();
  const after = anchor.getBoundingClientRect().top;
  scroller.scrollTop += after - before;
}

function onLiveItem(item) {
  if (store.has(item.id)) return;
  if (scroller.scrollTop === 0 && !userIsInteracting()) {
    insertAbove(scroller, [item]);
    return;
  }
  pending.add(item);
  pill.textContent = pending.size > 50 ? "Refresh feed" : pending.size + " new posts";
  pill.hidden = false;
}
```

When the manual fix runs set `overflow-anchor: none` on the scroller so two fixes never fight.

---

## 4. Dedup and Cursors and Updates

A feed has two growing ends and many changing middles.

Keep a newest cursor for live items at the top and an oldest cursor for loading older pages at the bottom. That second cursor drives **Offset vs Cursor Pagination and Infinite Scroll**. Check every arriving id against loaded and pending ones because reconnects resend recent posts. **Message Ordering and Deduplication on the Client** has the details.

![New posts are buffered or inserted at the top and edits swap content in the same slot and deletes leave a removed note and replies show a count under the parent](../images/live-feeds-and-new-content-banners/events.png)

*Only brand new top level posts ever change the order.*

Edits and deletes must not move the list. Swap the text in the same slot. A delete can leave a short removed note so rows below stay still. In comment threads a reply raises a count under the parent. An open thread can show a small link to load 2 new replies. The store logic comes from **Syncing Real Time Data with the Client Store**.

---

## 5. Limits and Edge Cases

A few cases decide whether the feed feels calm.

| Case | What to do |
|---|---|
| More than 50 pending | Drop the buffer and offer Refresh feed |
| Virtual list | Keep measured heights and shift offsets by the inserted height |
| Burst of posts | Batch pill count changes as in throttling |
| Tab back after hours | Show the pill and never jump the list |
| Screen reader user | Announce politely and keep focus where it is |

With **List Virtualization** keep the measured height map and add the inserted height to every offset. **Throttling High Frequency Updates** stops the pill flickering. The pill is a real button. Announce 5 new posts available through a polite region from **Live Regions for Dynamic Content** and never move focus.

---

## 6. A Real Story: The Storm Night Feed

A small local news startup in Almora in Uttarakhand runs a hyperlocal app for hill towns in Kumaon.

Frontend engineer Jagdish Rautela owned the feed screen. Diwakar Tewari ran the socket service and Himani Upreti read every support message.

> 💡 **Step by Step**
> 
> - During a snowstorm alerts arrived every few seconds. Readers wrote to Himani that they kept losing their place.
> - Jagdish saw each post going in at the top. He added a pending buffer and a pill.
> - One road closure alert showed twice. Diwakar found reconnects resent recent posts. Jagdish dropped any id already loaded.
> - On older iPhones the list still jumped after a tap. The virtual list broke native anchoring. Jagdish measured the anchor and restored scrollTop himself.
> - One night 300 posts piled up in a closed tab. He capped the buffer at 50 and showed Refresh feed above that.

![Three bugs in the Almora news feed with the root cause and the fix for each](../images/live-feeds-and-new-content-banners/story.png)

*Buffering and dedup and manual anchoring calmed the storm feed.*

---

## 7. Simulating a Live Feed in Node

This Node.js 18 script uses no packages and a fake viewport with fixed item heights.

```js
const VIEWPORT = 600;
const MAX_PENDING = 50;

const feed = {
  items: [
    { id: "p1", h: 120, text: "Bus timings changed" },
    { id: "p2", h: 80, text: "Rain alert tonight" },
    { id: "p3", h: 200, text: "Market closed Monday" },
    { id: "p4", h: 150, text: "New school bus route" },
    { id: "p5", h: 100, text: "Water supply update" },
    { id: "p6", h: 90, text: "Football match result" },
    { id: "p7", h: 160, text: "Power cut on Mall Road" },
    { id: "p8", h: 140, text: "Fair starts on Friday" },
    { id: "p9", h: 110, text: "Road repair near temple" },
    { id: "p10", h: 130, text: "Library hours extended" },
    { id: "p11", h: 180, text: "Lost dog found" },
    { id: "p12", h: 100, text: "Weekly vegetable prices" },
  ],
  pending: [],
  scrollTop: 0,
  interacting: false,
};

const ids = () => new Set([...feed.items, ...feed.pending].map((x) => x.id));
const offsetOf = (id) => {
  let y = 0;
  for (const item of feed.items) {
    if (item.id === id) return y;
    y += item.h;
  }
  return -1;
};
const totalHeight = () => feed.items.reduce((s, x) => s + x.h, 0);

function firstVisible() {
  let y = 0;
  for (const item of feed.items) {
    if (y + item.h > feed.scrollTop) return { id: item.id, offset: y, screen: y - feed.scrollTop };
    y += item.h;
  }
  return null;
}

function pill() {
  const n = feed.pending.length;
  if (n === 0) return "hidden";
  if (n > MAX_PENDING) return "[ Refresh feed ]";
  return "[ " + n + " new post" + (n === 1 ? "" : "s") + " ]";
}

function show(title) {
  const fv = firstVisible();
  const visible = [];
  let y = 0;
  for (const item of feed.items) {
    if (y + item.h > feed.scrollTop && y < feed.scrollTop + VIEWPORT) visible.push(item.id);
    y += item.h;
  }
  console.log("== " + title);
  console.log("   scrollTop " + feed.scrollTop + " of " + totalHeight() + "  first visible " + fv.id + " at offset " + fv.offset + " screen y " + fv.screen);
  console.log("   on screen " + visible.join(" "));
  console.log("   pending " + (feed.pending.map((x) => x.id).join(" ") || "none") + "  pill " + pill());
  console.log("   newest cursor " + feed.items[0].id + "  oldest cursor " + feed.items[feed.items.length - 1].id);
  console.log("");
}

function atTop() {
  return feed.scrollTop === 0 && !feed.interacting;
}

function receive(item) {
  if (ids().has(item.id)) {
    console.log("drop " + item.id + " because it is already loaded");
    return;
  }
  if (atTop()) {
    feed.items.unshift(item);
    console.log("insert " + item.id + " directly because the user is at the top");
    return;
  }
  feed.pending.unshift(item);
  console.log("buffer " + item.id + " because the user is reading lower down");
}

function insertPending() {
  const anchor = firstVisible();
  const added = feed.pending.reduce((s, x) => s + x.h, 0);
  feed.items.unshift(...feed.pending);
  feed.pending = [];
  const newOffset = offsetOf(anchor.id);
  feed.scrollTop = newOffset - anchor.screen;
  console.log("insert " + added + "px above " + anchor.id + "  offset " + anchor.offset + " to " + newOffset + "  scrollTop moved by " + (newOffset - anchor.offset));
  console.log("anchor " + anchor.id + " screen y before " + anchor.screen + " after " + (newOffset - feed.scrollTop));
}

function editItem(id, text) {
  const item = feed.items.find((x) => x.id === id);
  const before = offsetOf(id);
  item.text = text;
  console.log("edit " + id + " in place  text now " + JSON.stringify(text) + "  offset " + before + " to " + offsetOf(id));
}

feed.scrollTop = offsetOf("p8") + 30;
feed.interacting = true;
show("Step 1  user is reading item p8");

receive({ id: "n1", h: 100, text: "Traffic jam at bus stand" });
receive({ id: "n2", h: 150, text: "Schools shut tomorrow" });
receive({ id: "n3", h: 90, text: "Snowfall on the ridge" });
receive({ id: "p5", h: 100, text: "Water supply update" });
show("Step 2  three new posts wait in the buffer");

insertPending();
show("Step 3  user taps the pill and posts go in above");

feed.scrollTop = 0;
feed.interacting = false;
show("Step 4  pill scrolls the feed to the top");

receive({ id: "n4", h: 120, text: "Taxi strike called off" });
show("Step 5  live post while the user is at the top");

editItem("p2", "Rain alert lifted for tonight");
show("Step 6  edit does not move the list");
```

Save it as feed.mjs and run `node feed.mjs` to see this output.

```plaintext
== Step 1  user is reading item p8
   scrollTop 930 of 1560  first visible p8 at offset 900 screen y -30
   on screen p8 p9 p10 p11 p12
   pending none  pill hidden
   newest cursor p1  oldest cursor p12

buffer n1 because the user is reading lower down
buffer n2 because the user is reading lower down
buffer n3 because the user is reading lower down
drop p5 because it is already loaded
== Step 2  three new posts wait in the buffer
   scrollTop 930 of 1560  first visible p8 at offset 900 screen y -30
   on screen p8 p9 p10 p11 p12
   pending n3 n2 n1  pill [ 3 new posts ]
   newest cursor p1  oldest cursor p12

insert 340px above p8  offset 900 to 1240  scrollTop moved by 340
anchor p8 screen y before -30 after -30
== Step 3  user taps the pill and posts go in above
   scrollTop 1270 of 1900  first visible p8 at offset 1240 screen y -30
   on screen p8 p9 p10 p11 p12
   pending none  pill hidden
   newest cursor n3  oldest cursor p12

== Step 4  pill scrolls the feed to the top
   scrollTop 0 of 1900  first visible n3 at offset 0 screen y 0
   on screen n3 n2 n1 p1 p2 p3
   pending none  pill hidden
   newest cursor n3  oldest cursor p12

insert n4 directly because the user is at the top
== Step 5  live post while the user is at the top
   scrollTop 0 of 2020  first visible n4 at offset 0 screen y 0
   on screen n4 n3 n2 n1 p1 p2
   pending none  pill hidden
   newest cursor n4  oldest cursor p12

edit p2 in place  text now "Rain alert lifted for tonight"  offset 580 to 580
== Step 6  edit does not move the list
   scrollTop 0 of 2020  first visible n4 at offset 0 screen y 0
   on screen n4 n3 n2 n1 p1 p2
   pending none  pill hidden
   newest cursor n4  oldest cursor p12
```

Three posts waited and the repeat of p5 was dropped. After the tap 340 pixels went in above p8 and scrollTop grew by the same amount. So p8 stayed at screen y minus 30. At the top n4 went in directly and the edit kept every offset.

---

## 8. Common Mistakes

These show up in many feeds.

- **Inserting while the user reads.** The page jumps and taps land on the wrong post.
- **Trusting native anchoring alone.** It fails on old Safari and in virtual lists.
- **No dedup on reconnect.** The same post appears twice.
- **No cap on the buffer.** Hundreds of posts flood in after one tap.

---

## 9. Interview Questions

Expect these in news feed and chat design rounds.

| Question | Short Answer |
|---|---|
| Why not insert new posts at once? | It shifts content under the reader and causes wrong taps. |
| When is direct insert fine? | When the user is idle at the very top of the list. |
| How do you keep the reader's place? | Measure the top visible row before and after and fix scrollTop. |
| How do live and older pages meet? | A newest cursor for live items and an oldest cursor for the bottom. |
| What if 500 posts are pending? | Drop them and offer one Refresh feed button. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Buffer new posts and show a pill with the count.
- Insert directly only when the user is idle at the top.
- Dedup by id and keep separate newest and oldest cursors.
- Edit and delete in place and cap the buffer at about 50.
- Announce politely and never move focus or jump the list.

The next lesson is **Real Time Charts and Tickers**.
