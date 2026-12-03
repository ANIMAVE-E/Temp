# Offset vs Cursor Pagination and Infinite Scroll

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/offset-vs-cursor-pagination-and-infinite-scroll

Scroll a busy feed long enough and something odd happens. A post you just read appears again. Another one never shows up at all. The server is healthy. The trouble sits in how the client asks for the next chunk. **Offset pagination** asks for a position such as page 2. **Cursor pagination** asks for whatever follows the last row it received. That one difference decides whether a moving list stays correct.

![After a new post lands offset repeats post 4 and cursor moves on to post 5](../images/offset-vs-cursor-pagination-and-infinite-scroll/overview.png)

*Same list and same new post. A position moved and a row did not.*

This lesson compares both styles from the client side. Then we build infinite scroll with a sentinel and cover the back button and shareable URLs and the footer trap and accessibility. A handloom marketplace from Imphal runs through it and the demo replays its morning feed.

---

## 1. Understanding Pagination

These words come up whenever a list is too long to send at once.

- **Offset pagination:** The client sends a page number and a limit. The server counts to that position.
- **Cursor pagination:** The client sends a token from the last reply. The server continues right after that row.
- **nextCursor:** The token for the following page. A null value means the list has ended.
- **Sentinel:** A tiny empty element below the rows. When it comes close the client fetches more.
- **rootMargin:** Extra space around the screen that makes an observer fire early.

> 💡 **Think of It Like This**
> 
> Picture the line at a ration shop on distribution day. You step out for tea and two friends help you find your place again. One notes that you were number 21. The other notes that you stood right behind the old man with the blue umbrella.
> 
> While you are away a few elderly people are let in near the front and two others go home. Count to 21 now and you land in the wrong spot. The blue umbrella still works. Yet only the number lets someone send you straight to place 300.
> 
> **Number 21 is an offset. The blue umbrella is a cursor. Place 300 is the page 7 link that only offset can give you.**

---

## 2. Offset Pagination From the Client

The client asks for a page and a size. The server counts down the sorted rows and returns that slice.

```plaintext
GET /api/listings?page=7&limit=20

200 OK
{
  "items": [{ "id": "L-8841", "title": "Silk Shawl" }],
  "page": 7,
  "total": 312,
  "totalPages": 16
}
```

This shape lets the client draw a pager and jump to page 7 and show 312 results. Each page is its own cache entry so going back to page 6 is instant. `keepPreviousData` holds the old rows until the new page lands.

```js
const listings = useQuery({
  queryKey: ["listings", { page }],
  queryFn: () => getJson(`/api/listings?page=${page}&limit=20`),
  placeholderData: keepPreviousData,
});
```

The weakness is that a page number points at a position and positions move while people read. Here is a feed with 4 rows per page and each column marks the rows one call returned.

![Rows shift so page 2 repeats P-109 and page 3 skips P-105](../images/offset-vs-cursor-pagination-and-infinite-scroll/shift.png)

*One new row causes a repeat. One removed row causes a miss.*

A new row pushes everything down so the last row of page 1 returns on page 2. A removed row pulls everything up and one row slips over the page boundary unseen. Deep pages also get slower because the database steps over every skipped row. Page 5,000 walks past almost 100,000 rows to return 20.

---

## 3. Cursor Pagination From the Client

The client says where it stopped instead of how far it counted. Each reply hands over the token for the following call.

```plaintext
GET /api/feed?limit=4&after=MTA4MHxQLTEwOQ

200 OK
{
  "items": [{ "id": "P-108", "title": "Silk Shawl" }],
  "nextCursor": "MTA0MHxQLTEwNQ"
}
```

Four rules keep the client correct.

- **Treat the token as opaque.** Never read it or build it because the server may change it.
- **Trust only null for the end.** A short page can happen when the server filters rows out.
- **Tie it to one query.** Change the sort or a filter and drop every page.
- **Expect expiry.** On an INVALID_CURSOR error reload from the first page.

The token usually holds the sort value plus the id as a tie breaker. The server compares against those values so a cursor still works after its own row is deleted.

The client stores one cache entry with an ordered array of pages. Page 3 cannot exist without the cursor from page 2 so you can only walk forward.

```js
const feed = useInfiniteQuery({
  queryKey: ["feed", { district }],
  queryFn: ({ pageParam, signal }) => getFeed({ after: pageParam, limit: 20, signal }),
  initialPageParam: null,
  getNextPageParam: (lastPage) => lastPage.nextCursor,
});
```

```json
{
  "pages": [
    { "items": ["20 posts"], "nextCursor": "MTA4MHxQLTEwOQ" },
    { "items": ["20 posts"], "nextCursor": "MTA0MHxQLTEwNQ" }
  ],
  "pageParams": [null, "MTA4MHxQLTEwOQ"]
}
```

When this entry goes stale the library fetches every page again in order. A list of 30 pages means 30 calls so set a sensible `staleTime`.

| Question | Offset | Cursor |
|---|---|---|
| Jump to page 7 | Yes | No. You walk forward |
| Show a total | Yes | Needs a separate count call |
| Rows change during reading | Repeats and misses | Stays correct |
| Deep pages | Slower with depth | Same speed at any depth |

So the screen decides.

| Screen | Pick | Why |
|---|---|---|
| Feed or timeline | Cursor | Rows arrive all day and nobody needs page 7 |
| Chat history | Cursor | Messages keep landing during a scroll |
| Admin orders table | Offset | Staff jump to a page and want a total |
| Search results with a pager | Offset | People compare pages and rarely go deep |

> **Golden Rule**
> 
> A page number points at a position and a cursor points at a row. If rows move while people read then point at rows.

---

## 4. Numbered Pages, Load More or Infinite Scroll

The API style and the control on screen are separate choices. Load More works on either API.

| Concern | Numbered Pages | Load More | Infinite Scroll |
|---|---|---|---|
| Sense of progress | Clear | Some | None |
| Returning to a spot | The page number does it | Needs restore work | Needs restore work |
| Footer | Reachable | Reachable | Runs away |
| Keyboard and screen readers | Easiest | Good | Hardest |
| Search crawlers | Page URLs work | Need real page links | Need real page links |
| Fits | Tables and comparing | Catalogues | Feeds and casual browsing |

![Jumping or comparing means numbered pages. Something useful below the list means Load more. Otherwise infinite scroll](../images/offset-vs-cursor-pagination-and-infinite-scroll/choice.png)

*Two questions settle most screens.*

Infinite scroll has a classic trap. The footer sits right under the list. Each time the user gets close a new page pushes it away so its links can never be tapped. Move those links to a menu or switch to a button after a few pages so the page has a real end.

A long session also keeps every row in the DOM and the later lesson on List Virtualization deals with that.

---

## 5. Building Infinite Scroll on the Client

Put one empty div below the rows and watch it. Start the fetch before the user gets there.

- **Scroll Listener**: Fires many times a second on the main thread. You measure layout yourself and must throttle it.
- **IntersectionObserver**: The browser watches one element and calls you only when it crosses a line.

![An 800 px zone sits below the screen. The sentinel touches it and the fetch starts](../images/offset-vs-cursor-pagination-and-infinite-scroll/zone.png)

*The fetch starts while the user still has rows to read.*

```js
function useSentinel(onReach, enabled) {
  const ref = useRef(null);
  const reach = useRef(onReach);
  reach.current = onReach;

  useEffect(() => {
    if (!enabled || !ref.current) return;
    const observer = new IntersectionObserver(([entry]) => {
      if (!entry.isIntersecting) return;
      observer.disconnect();
      reach.current();
    }, { rootMargin: "0px 0px 800px 0px" });
    observer.observe(ref.current);
    return () => observer.disconnect();
  }, [enabled]);

  return ref;
}
```

Size the margin from speed and latency. A fast flick covers about 2,000 px a second and a 4G reply takes about 400 ms so 800 px hides the wait. If the list scrolls inside its own div then pass that div as `root` or the margin does nothing.

An observer fires only when the sentinel crosses the line. A short page can leave it inside the zone and the list stalls forever. This hook avoids that because `enabled` flips back after each page and a fresh observer always reports once.

```js
const items = useMemo(() => uniqueById(feed.data?.pages ?? []), [feed.data]);
const failed = feed.isFetchNextPageError && !feed.isFetchingNextPage;
const canLoad = feed.hasNextPage && !feed.isFetching && !failed;
const sentinelRef = useSentinel(feed.fetchNextPage, canLoad);

return (
  <>
    <div role="feed" aria-busy={feed.isFetchingNextPage}>
      {items.map((post) => <PostCard key={post.id} post={post} />)}
    </div>
    {feed.isFetchingNextPage && <LoadingRow />}
    {failed && <ErrorRow onRetry={() => feed.fetchNextPage()} />}
    {!feed.hasNextPage && <p>You have seen every piece.</p>}
    <div ref={sentinelRef} />
  </>
);
```

Each flag drives one row below the list.

| State | Meaning | On Screen |
|---|---|---|
| hasNextPage | The last reply carried a cursor | Keeps the sentinel alive |
| isFetchingNextPage | A next page is in flight | A small loading row |
| isFetchNextPageError | The next page failed | An error row with Retry and old rows stay |
| hasNextPage false | nextCursor was null | An end of list message |

![A guard runs first. Failure shows Retry and success adds to pages until the cursor is null](../images/offset-vs-cursor-pagination-and-infinite-scroll/fetch-flow.png)

*One guard stops double fetches and a failed page waits for a tap.*

Without the guard two quick hits fetch the same page twice. Without the error check a dead network retries on every scroll.

Dedupe the rows on the way to the screen. A refetch can still repeat one and duplicate React keys make rows vanish or swap.

```js
function uniqueById(pages) {
  const byId = new Map();
  for (const page of pages) {
    for (const item of page.items) if (!byId.has(item.id)) byId.set(item.id, item);
  }
  return [...byId.values()];
}
```

> **Golden Rule**
> 
> Dedupe hides a repeat but it can never bring back a row you did not receive. Fix the API first and keep dedupe as a safety net.

---

## 6. Coming Back and Sharing the Spot

A user taps a post and presses back. In a client rendered list the browser restores the scroll before the rows exist so the user lands at the top.

1. Keep the pages in the query cache so the list draws at once.
2. Turn off the automatic restore so the browser does not fight you.
3. Save the id of the tapped post before leaving.
4. After the rows render bring that post into view and focus its link.

```js
history.scrollRestoration = "manual";

function openPost(post) {
  sessionStorage.setItem("feed:return", post.id);
  navigate(`/post/${post.id}`);
}

useLayoutEffect(() => {
  const id = sessionStorage.getItem("feed:return");
  if (!id) return;
  sessionStorage.removeItem("feed:return");
  const card = document.getElementById(`post-${id}`);
  card?.scrollIntoView({ block: "center" });
  card?.querySelector("a")?.focus({ preventScroll: true });
}, []);
```

An id beats a saved pixel value because images and new rows change the heights above it.

Sharing needs the URL and the lesson on URL as State covers the general idea.

| List | URL | Watch Out For |
|---|---|---|
| Numbered pages | `?page=7` with pushState | Back steps through pages |
| Stable list with scroll | `?page=7` with replaceState | A shared link needs a Show earlier button |
| Feed with a cursor | `?after=token` with replaceState | Tokens expire so fall back to the first page |
| Fast live feed | Filters plus `?post=id` | A friend sees fresh rows and that post |

Use replaceState while scrolling. A history entry for every page turns the back button into a long walk.

---

## 7. Keyboard and Screen Reader Users

Mouse users see new rows arrive. Others need to be told and need a way out.

- **Announce quietly:** Keep one `role="status"` element outside the list and write a short line such as 20 more posts loaded. Never wrap the whole list in a live region.
- **Move focus after Load more:** Focus the first new row so keyboard users carry on from there.
- **Leave focus alone on auto load:** Rows added below must never steal it.
- **Mark the list:** Use `role="feed"` with `aria-busy` during a load. Set `aria-setsize="-1"` on each article when the total is unknown.
- **Offer a way out:** Add a skip link before the list so tabbing does not trap people.

---

## 8. A Real Story: The Shawl Nobody Saw

Imphal in Manipur is home to Ima Keithel, a huge market run entirely by women. A startup there lets its traders and nearby weavers post one of a kind shawls and phanek for buyers across India.

Founder Thoibi Laishram wanted a feed that felt like walking through the stalls. Frontend developer Premjit Ningthoujam built it on the page numbers the API already had with a scroll listener on top. Traders post dozens of pieces before nine each morning. Each piece leaves the feed the moment it sells because only one exists.

Then a weaver named Bembem Devi phoned the office. Her best shawl had sat for days with almost no views. Buyers were sending screenshots of the same phanek twice. Anyone who pressed back from a piece landed at the top. The shipping policy sat in a footer nobody could reach.

> 💡 **Step by Step**
> 
> - Premjit logged every page for one busy morning. Each new post repeated a row and each sale hid one.
> - The feed moved to a cursor built from the post time and the id.
> - A sentinel with an 800 px margin replaced the scroll listener.
> - The list gained dedupe by id with an error row and an end message.
> - A tapped card saved its id so back returned to that card.
> - Help and shipping links moved to the menu.
> - The trader dashboard kept numbered pages because traders jump to old listings and that list barely moves.

![Repeats and hidden pieces stopped. Back returns to the tapped card and help links sit in the menu](../images/offset-vs-cursor-pagination-and-infinite-scroll/story.png)

*Each screen got the style its list needed.*

New posts now wait for a refresh and the lesson on Live Feeds and New Content Banners picks up from there. Bembem's next shawl sold within the week.

---

## 9. See the Shift in Code

This demo reads one fake feed through both APIs. A post arrives after page 1 and a piece sells after page 2. A small reducer then runs the infinite list state. You need Node.js 18 or newer and no packages.

```js
const LIMIT = 4;

function createFeed() {
  const rows = Array.from({ length: 12 }, (_, i) => ({ id: `P-${101 + i}`, at: 1000 + i * 10 }));
  return {
    add: (id, at) => rows.push({ id, at }),
    remove: (id) => rows.splice(rows.findIndex((row) => row.id === id), 1),
    newestFirst: () => [...rows].sort((a, b) => b.at - a.at || b.id.localeCompare(a.id)),
  };
}

function getByOffset(feed, page) {
  const all = feed.newestFirst();
  const start = (page - 1) * LIMIT;
  return { items: all.slice(start, start + LIMIT), page, totalPages: Math.ceil(all.length / LIMIT) };
}

const encode = (row) => Buffer.from(`${row.at}|${row.id}`).toString("base64url");
const decode = (token) => {
  const [at, id] = Buffer.from(token, "base64url").toString().split("|");
  return { at: Number(at), id };
};
const isAfter = (row, mark) => row.at < mark.at || (row.at === mark.at && row.id < mark.id);

function getByCursor(feed, after) {
  const all = feed.newestFirst();
  const rest = after ? all.filter((row) => isAfter(row, decode(after))) : all;
  const items = rest.slice(0, LIMIT);
  return { items, nextCursor: rest.length > LIMIT ? encode(items.at(-1)) : null };
}

const loadOffset = (feed) => (param) => {
  const reply = getByOffset(feed, param ?? 1);
  return { items: reply.items, nextCursor: reply.page < reply.totalPages ? reply.page + 1 : null };
};
const loadCursor = (feed) => (param) => getByCursor(feed, param);

const ids = (items) => items.map((item) => item.id).join(" ");
const ORIGINAL = Array.from({ length: 12 }, (_, i) => `P-${112 - i}`);

function readWholeFeed(title, makeLoader) {
  const feed = createFeed();
  const load = makeLoader(feed);
  const seen = [];
  console.log(title);
  const readPage = (label, param) => {
    const page = load(param);
    const repeats = page.items.filter((item) => seen.includes(item.id)).map((item) => item.id);
    seen.push(...page.items.map((item) => item.id));
    console.log(`   ${label}  ${ids(page.items)}${repeats.length ? `   repeats ${repeats.join(" ")}` : ""}`);
    return page.nextCursor;
  };
  let next = readPage("page 1", null);
  feed.add("P-113", 1200);
  console.log("   a new post P-113 lands at the top");
  next = readPage("page 2", next);
  feed.remove("P-110");
  console.log("   P-110 is sold and leaves the feed");
  readPage("page 3", next);
  const missed = ORIGINAL.filter((id) => !seen.includes(id));
  console.log(`   rows ${seen.length}  unique ${new Set(seen).size}  missed ${missed.join(" ") || "none"}\n`);
}

readWholeFeed("1. Offset: GET /feed?page=N&limit=4", loadOffset);
readWholeFeed("2. Cursor: GET /feed?after=TOKEN&limit=4", loadCursor);

{
  const feed = createFeed();
  const first = getByCursor(feed, null);
  feed.remove("P-109");
  console.log("3. The row inside the cursor is removed");
  console.log(`   cursor ${first.nextCursor} points at P-109`);
  console.log(`   P-109 is sold and the next page is still ${ids(getByCursor(feed, first.nextCursor).items)}\n`);
}

const initial = { pages: [], hasNextPage: true, isFetchingNextPage: false, error: null };

function reducer(state, action) {
  switch (action.type) {
    case "fetch":
      return { ...state, isFetchingNextPage: true, error: null };
    case "success":
      return {
        ...state,
        pages: [...state.pages, action.page],
        hasNextPage: action.page.nextCursor !== null,
        isFetchingNextPage: false,
      };
    case "failure":
      return { ...state, isFetchingNextPage: false, error: action.message };
    default:
      return state;
  }
}

function visibleItems(state) {
  const byId = new Map();
  for (const page of state.pages) {
    for (const item of page.items) if (!byId.has(item.id)) byId.set(item.id, item);
  }
  return [...byId.values()];
}

function createList(load) {
  let state = initial;
  const dispatch = (action) => {
    state = reducer(state, action);
  };
  const start = () => {
    dispatch({ type: "fetch" });
    return "fetch started";
  };
  return {
    state: () => state,
    sentinelVisible() {
      if (!state.hasNextPage) return "skipped, no next page";
      if (state.isFetchingNextPage) return "skipped, already fetching";
      if (state.error) return "skipped, waiting for Retry";
      return start();
    },
    retry: start,
    arrive() {
      const param = state.pages.at(-1)?.nextCursor ?? null;
      dispatch({ type: "success", page: load(param) });
      return "page arrived";
    },
    fail() {
      dispatch({ type: "failure", message: "network" });
      return "request failed";
    },
  };
}

function report(list, event, outcome) {
  const s = list.state();
  const cols = [
    event.padEnd(19),
    String(s.pages.length).padEnd(6),
    String(visibleItems(s).length).padEnd(6),
    String(s.hasNextPage).padEnd(12),
    String(s.isFetchingNextPage).padEnd(9),
    (s.error ?? "none").padEnd(8),
    outcome,
  ];
  console.log(`   ${cols.join("")}`);
}

{
  const list = createList(loadCursor(createFeed()));
  console.log("4. Infinite list state over the cursor API");
  console.log(`   ${"event".padEnd(19)}${"pages".padEnd(6)}${"items".padEnd(6)}${"hasNextPage".padEnd(12)}${"fetching".padEnd(9)}${"error".padEnd(8)}result`);
  const steps = [
    ["sentinel visible", () => list.sentinelVisible()],
    ["reply", () => list.arrive()],
    ["sentinel visible", () => list.sentinelVisible()],
    ["sentinel again", () => list.sentinelVisible()],
    ["reply", () => list.fail()],
    ["sentinel visible", () => list.sentinelVisible()],
    ["tap Retry", () => list.retry()],
    ["reply", () => list.arrive()],
    ["sentinel visible", () => list.sentinelVisible()],
    ["reply", () => list.arrive()],
    ["sentinel visible", () => list.sentinelVisible()],
  ];
  for (const [event, act] of steps) {
    const outcome = act();
    report(list, event, outcome);
  }
  console.log("   end row shows: You have seen every piece\n");
}

{
  const feed = createFeed();
  const list = createList(loadOffset(feed));
  const step = (change) => {
    list.sentinelVisible();
    change?.();
    list.arrive();
  };
  step();
  step(() => feed.add("P-113", 1200));
  step(() => feed.remove("P-110"));
  const shown = visibleItems(list.state()).map((item) => item.id);
  const fetched = list.state().pages.flatMap((page) => page.items).length;
  console.log("5. The same dedupe over the offset API");
  console.log(`   rows fetched ${fetched}  rows on screen ${shown.length}`);
  console.log(`   P-109 shows ${shown.filter((id) => id === "P-109").length} time`);
  console.log(`   missed ${ORIGINAL.filter((id) => !shown.includes(id)).join(" ")}`);
}
```

Save the file as pagination.mjs and run `node pagination.mjs` in a terminal.

```plaintext
1. Offset: GET /feed?page=N&limit=4
   page 1  P-112 P-111 P-110 P-109
   a new post P-113 lands at the top
   page 2  P-109 P-108 P-107 P-106   repeats P-109
   P-110 is sold and leaves the feed
   page 3  P-104 P-103 P-102 P-101
   rows 12  unique 11  missed P-105

2. Cursor: GET /feed?after=TOKEN&limit=4
   page 1  P-112 P-111 P-110 P-109
   a new post P-113 lands at the top
   page 2  P-108 P-107 P-106 P-105
   P-110 is sold and leaves the feed
   page 3  P-104 P-103 P-102 P-101
   rows 12  unique 12  missed none

3. The row inside the cursor is removed
   cursor MTA4MHxQLTEwOQ points at P-109
   P-109 is sold and the next page is still P-108 P-107 P-106 P-105

4. Infinite list state over the cursor API
   event              pages items hasNextPage fetching error   result
   sentinel visible   0     0     true        true     none    fetch started
   reply              1     4     true        false    none    page arrived
   sentinel visible   1     4     true        true     none    fetch started
   sentinel again     1     4     true        true     none    skipped, already fetching
   reply              1     4     true        false    network request failed
   sentinel visible   1     4     true        false    network skipped, waiting for Retry
   tap Retry          1     4     true        true     none    fetch started
   reply              2     8     true        false    none    page arrived
   sentinel visible   2     8     true        true     none    fetch started
   reply              3     12    false       false    none    page arrived
   sentinel visible   3     12    false       false    none    skipped, no next page
   end row shows: You have seen every piece

5. The same dedupe over the offset API
   rows fetched 12  rows on screen 11
   P-109 shows 1 time
   missed P-105
```

Here is what each part of the code does.

1. **readWholeFeed.** Reads three pages with the same changes between them.
2. **reducer and visibleItems.** Hold the list state and drop repeated ids.
3. **createList.** The guard that skips a sentinel hit when no fetch should start.

Offset fetches 12 rows but only 11 are unique while the cursor gets all 12. Part 3 shows a cursor surviving the loss of its own row. In part 4 the list skips a second hit and waits for Retry. Then dedupe removes the repeat in part 5 and P-105 stays missing.

Try these changes yourself.

1. Move the feed.add line below the page 2 read. The new post and the sale cancel out and offset looks correct. That is why this bug is so hard to reproduce.
2. Delete the isFetchingNextPage check in createList and watch part 4 fetch twice.

---

## 10. Common Mistakes

These habits turn a smooth list into a confusing one.

- Using page numbers on a list that changes during reading.
- Treating a short page as the end of the list.
- Keeping old pages after the filter or sort changes.
- Retrying a failed page each time the sentinel shows.
- Pushing a history entry for every loaded page.

---

## 11. Interview Questions

These questions check whether you can pick a style and build it well.

| Question | Short Answer |
|---|---|
| Why does offset show repeats? | A new row pushes every position down so a row returns on the following page. |
| When does offset miss a row? | A removal pulls rows up and one crosses the page boundary unseen. |
| Why is a cursor stable? | It marks a sort value and not a position. |
| What do you give up with cursors? | Jumping to a page and a cheap total count. |
| How do you stop double fetches? | Check hasNextPage and the fetching flag before each fetch. |
| How do you restore position after back? | Keep pages in the cache and scroll to the saved id after render. |
| How do you make infinite scroll accessible? | Announce new rows politely and offer a skip link and never steal focus. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- Offset gives jumps and totals but moving rows cause repeats and misses.
- A cursor stays correct on a moving list and walks forward only.
- Keep cursors opaque and trust only a null nextCursor for the end.
- Use a sentinel with rootMargin and a guard and dedupe by id.
- Finish the list with an error row or an end message and never a silent stop.
- Save the tapped id for the back button and use replaceState while scrolling.

The next lesson **Route and Data Prefetching** shows how to fetch data before the user even asks for it.
