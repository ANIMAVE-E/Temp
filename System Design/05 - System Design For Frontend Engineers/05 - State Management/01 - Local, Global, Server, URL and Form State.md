# Local, Global, Server, URL and Form State

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/local-global-server-url-and-form-state

Ask a team where some value lives and the answer is often just in state or in the store. That answer hides the real question. A gallery photo index and a product list from the API and a search filter and a half typed address all change while the app runs. Yet they follow very different rules. One can vanish when its component closes. Another must come back when a link is opened. Another can go out of date while the user looks at it. Sorting values into **five kinds** tells you where each one should live and which tool should hold it.

![Local state such as a gallery photo is owned by one component. Global state such as the logged in user is owned by the client app. Server state such as scooter availability is owned by the server. URL state such as filters is owned by the address bar. Form state such as a licence number being typed is owned by the user until submit](../images/local-global-server-url-and-form-state/overview.png)

*Five kinds and who owns each one.*

This lesson defines local and global and server and URL and form state. It compares who owns each kind and how long it lives and what usually holds it. It gives you four questions that sort any value and shows how values move between kinds. You will read how a scooter rental startup in Puducherry put four values in the wrong place. A demo then replays three of those mistakes with their fixes.

---

## 1. Understanding the Five Kinds of State

These words come up in every state management discussion.

- **State:** Any value that can change while the app runs and changes what the user sees.
- **Local state:** A value that belongs to one component and the few children it passes it to. It disappears when that component unmounts.
- **Global state:** A value the client app owns that many distant parts of the screen read. The server does not own it.
- **Server state:** The client's copy of data the server owns. It arrives over the network and can go stale at any moment.
- **URL state:** Values kept in the path and query string. Opening the link or reloading the page brings them back.
- **Form state:** The draft a user is editing plus which fields were touched and what errors they have and whether a submit is running.
- **Source of truth:** The one place whose value wins when two copies disagree.

> 💡 **Think of It Like This**
> 
> Think about a family road trip to the hills in two cars.
> 
> The song in your earphones matters only to you. When you take them off it is gone and nobody else notices. The plan pinned in the family group says which hotel and which day. Everyone in both cars reads it and it changes rarely.
> 
> The free rooms belong to the hotel. Your screenshot from last week may say three rooms are free but the register at the front desk decides. So you call before you arrive. A location pin sent to the second car takes them to the same gate and still works tomorrow. At reception you fill a check in form that is only a draft. The clerk points out a missing ID number and nothing is booked until you hand it over.
> 
> **Earphones are local state and the pinned plan is global state. The hotel register is server state and your screenshot is a cached copy. A location pin is URL state. That check in form is form state.**

---

## 2. The Five Kinds Side by Side

The kinds differ on four things. Who owns the truth and who reads the value and how long it lives and what usually holds it.

| Kind | Owner of the Truth | Who Reads It | Lives Until | Usual Home |
|---|---|---|---|---|
| Local | One component | That component and its children | The component unmounts | useState or useReducer |
| Global | The client app | Many distant components | A full reload unless saved to storage | Context or a small store |
| Server | The server | Any screen that shows the data | It is marked stale and refetched | A query cache such as TanStack Query or SWR |
| URL | The address bar | The router and the page | The link is kept | The router's path and search params |
| Form | The user until submit | The form and its fields | Submit or cancel | A form library or the form element itself |

Server state is the kind people most often mix up with global state. A product list is read by many screens so it feels global. Yet the client does not own it and someone else can change it at any time. So it needs a cache key and a way to tell a fresh copy from an old one. Refetching and loading and error states come with it. Keeping it in a general global store means writing all of that by hand.

- **Global State**: The client is the source of truth and only this user changes it. A few small values such as the theme and the session. Always up to date.
- **Server State**: The server is the source of truth and other users can change it at any moment. Often large lists and records. Possibly stale the moment it arrives.

---

## 3. Four Questions That Sort Any Value

Ask these in order and stop at the first yes.

![If the server owns the truth it is server state in a query cache. If a link or reload should bring it back it is URL state. If it is a draft the user will submit it is form state. If far apart parts of the app read it then it is global state. Otherwise it is local state](../images/local-global-server-url-and-form-state/decision.png)

*Ask in order and stop at the first yes.*

Server ownership comes first because it settles the rest. A cart saved on the server is server state even though the header badge reads it. URL comes next because filters and the open tab and the page number must survive a link. Form drafts come before global because a draft looks shared but belongs to one form until it is sent. Only what is left decides between global and local and usually very little is left.

---

## 4. What Each Kind Needs

Each kind has its own small set of needs. A good home is the one that meets them without extra code.

- **Local.** Keep it in the component that uses it and let it reset on unmount or a new key.
- **Global.** Keep it small and slow changing. Split it by how often each value changes so one change does not redraw everything.
- **Server.** A cache key per query and a stale time. Refetch on focus and reconnect and drop related data after a mutation.
- **URL.** Parse and check every value because users edit and paste links. Replace the history entry for small changes so the back button stays useful.
- **Form.** Values plus touched and dirty flags and errors and a submitting flag. Block a second submit while the first is running.

Here is one screen of the scooter app with four kinds in a few lines of React. It uses React Router and TanStack Query and React Hook Form but any similar tools follow the same split.

```js
function ScooterPage() {
  const [params, setParams] = useSearchParams();
  const area = params.get("area") ?? "all";
  const { data, isPending } = useQuery({
    queryKey: ["scooters", area],
    queryFn: () => fetchScooters(area),
  });
  const [photoIndex, setPhotoIndex] = useState(0);
  const { rider } = useSession();
  const { register, handleSubmit, formState } = useForm({
    defaultValues: { licence: rider.licence, helmets: 1 },
  });
}
```

The area lives in the URL and is also part of the query key. Changing it changes the link and fetches the right list in one move. The photo index is local and the rider comes from a small global session. Finally the form starts from the saved licence once and then keeps its own draft.

> **Golden Rule**
> 
> Find the owner of the truth first. A value that someone else can change is server state no matter how many screens read it.

---

## 5. State Moves Between Kinds

A value does not keep one kind forever. Good designs make each move on purpose.

![A saved rider profile is server state that seeds the booking draft once. The draft is form state. Submitting it creates a new booking on the server which invalidates scooter availability. An area picked in a dropdown starts as local state and moves to the query string when it needs sharing](../images/local-global-server-url-and-form-state/moves.png)

*Values change kind at clear moments.*

- **Server to form.** An edit form copies saved values once as its starting point. After that the draft is separate until submit.
- **Form to server.** Submitting turns the draft into a server change. The related cached queries are then marked stale so the screen refetches.
- **Local to URL.** A filter that once lived inside a dropdown moves to the query string the day people want to share it.

---

## 6. A Real Story: Weekend Riders and the Wrong Pickup Date

Puducherry fills up with weekend visitors from Chennai and Bengaluru and many of them rent a scooter to ride between the old French quarter and the beaches. A startup there lets riders book scooters from partner shops by the day.

Its web app had one big global store and almost everything went into it. Four complaints kept arriving. Friends who opened a shared filtered list saw every scooter in town. Riders filled the whole booking form and the last step said the scooter was already booked. A rider who left one booking and opened another scooter found the old pickup date filled in and some booked the wrong day. And a new scooter's gallery opened at whatever photo the last one was showing.

![At 09:00 the list loads and is copied to the store. At 11:00 another rider books SC-101. At 14:00 the store still says available. The rider fills the whole booking form and the last step says already booked](../images/local-global-server-url-and-form-state/story-bug.png)

*A copy made at nine was still trusted at two.*

Product manager Nivedha Ravi listed the tickets and frontend developer Kavin Arul traced each one to a value living in the wrong place.

> 💡 **Step by Step**
> 
> - Kavin listed every value on the main screens with its owner and its readers and its lifetime.
> - The area and type and price filters moved into the query string. Links and reloads and the back button now kept them.
> - Scooter lists moved out of the global store into a query cache keyed by the filters. Lists refetched when stale and on window focus.
> - Each booking form became its own form state keyed by the scooter id. The rider's saved licence seeded it once.
> - After a booking succeeded the scooter queries were marked stale so every list refetched.
> - The gallery index went back into the gallery component. The global store kept only the rider and the chosen language.

![Filters moved from local state to the URL. Availability moved from a global copy to a query cache that refetches when stale. One global booking draft became form state for each scooter. The gallery index became local state. Only the rider and language stayed in the global store](../images/local-global-server-url-and-form-state/story-fix.png)

*Every value moved to the home that matches its owner.*

Its global store shrank from about forty fields to two. Already booked errors at the last step fell sharply because lists refetched whenever a rider came back to the tab. The server still checks every booking. Wrong date bookings stopped because no form could inherit another form's draft.

---

## 7. Three Mistakes and Their Fixes in JavaScript

This demo replays three of the Puducherry mistakes with a fake server and a fake clock. Each part shows the wrong home first and the right one second.

The code needs Node.js 18 or newer and uses no packages.

```js
const clock = { minutes: 9 * 60 };
const time = () => `${String(Math.floor(clock.minutes / 60)).padStart(2, "0")}:${String(clock.minutes % 60).padStart(2, "0")}`;

const server = {
  scooters: {
    "SC-101": { area: "White Town", type: "gearless", perDay: 350, booked: false },
    "SC-204": { area: "White Town", type: "gearless", perDay: 380, booked: false },
    "SC-317": { area: "Lawspet", type: "geared", perDay: 300, booked: false },
    "SC-422": { area: "White Town", type: "gearless", perDay: 450, booked: false },
  },
  list() {
    return structuredClone(this.scooters);
  },
  book(id) {
    this.scooters[id].booked = true;
  },
};

function matching(scooters, f) {
  return Object.entries(scooters)
    .filter(([, s]) => (!f.area || s.area === f.area) && (!f.type || s.type === f.type) && (!f.max || s.perDay <= f.max))
    .map(([id]) => id);
}

function filtersToUrl(f) {
  const q = new URLSearchParams();
  for (const key of ["area", "type", "max"]) if (f[key]) q.set(key, f[key]);
  const query = q.toString();
  return query ? `/scooters?${query}` : "/scooters";
}

function urlToFilters(url) {
  const q = new URL(url, "https://rent.example").searchParams;
  const max = Number(q.get("max"));
  return { area: q.get("area"), type: q.get("type"), max: Number.isFinite(max) && max > 0 ? max : null };
}

console.log("1. Sharing a filtered list with a friend");
const picked = { area: "White Town", type: "gearless", max: 400 };
const all = server.list();
const localLink = filtersToUrl({});
const urlLink = filtersToUrl(picked);
for (const [where, link] of [["component state", localLink], ["the URL", urlLink]]) {
  console.log(`   filters kept in ${where}`);
  console.log(`      link ${link}`);
  console.log(`      friend sees ${matching(all, urlToFilters(link)).length} scooters`);
}
console.log("   hand edited link with max=abc");
console.log(`      read as ${JSON.stringify(urlToFilters("/scooters?area=White+Town&max=abc"))}`);

function createQueryCache(staleMinutes) {
  const entries = new Map();
  return {
    read(key, fetcher) {
      const hit = entries.get(key);
      if (hit && clock.minutes - hit.at < staleMinutes) return hit.data;
      const data = fetcher();
      entries.set(key, { data, at: clock.minutes });
      return data;
    },
  };
}

console.log("\n2. Is SC-101 free when a rider looks at 14:00");
const globalStore = { scooters: server.list() };
const cache = createQueryCache(5);
cache.read("scooters", () => server.list());
clock.minutes = 11 * 60;
server.book("SC-101");
console.log(`   ${time()} another rider books SC-101 on the server`);
clock.minutes = 14 * 60;
const label = (s) => (s.booked ? "booked" : "available");
console.log(`   ${time()} copy kept in a global store since 09:00   shows ${label(globalStore.scooters["SC-101"])}`);
console.log(`   ${time()} query cache that treats 5 min as stale    shows ${label(cache.read("scooters", () => server.list())["SC-101"])}`);

function createForm(defaults) {
  const values = { ...defaults };
  const touched = new Set();
  return {
    values,
    change(field, value) {
      values[field] = value;
      touched.add(field);
    },
    get dirty() {
      return Object.keys(defaults).some((k) => values[k] !== defaults[k]);
    },
    errors() {
      return Object.keys(defaults).filter((k) => touched.has(k) && !values[k]).map((k) => `${k} is required`);
    },
  };
}

console.log("\n3. Opening a second scooter after leaving a half filled form");
const blank = { pickupDate: "", helmets: 1, licence: "" };
const appStore = { bookingDraft: { scooter: "SC-204", ...blank } };
appStore.bookingDraft.pickupDate = "16 Nov";
appStore.bookingDraft.helmets = 2;
appStore.bookingDraft.scooter = "SC-422";
console.log(`   one global draft   SC-422 opens with ${JSON.stringify({ pickupDate: appStore.bookingDraft.pickupDate, helmets: appStore.bookingDraft.helmets })}`);
const forms = new Map();
const formFor = (id) => forms.get(id) ?? forms.set(id, createForm(blank)).get(id);
const first = formFor("SC-204");
first.change("pickupDate", "16 Nov");
first.change("helmets", 2);
first.change("licence", "");
const second = formFor("SC-422");
console.log(`   form per scooter   SC-422 opens with ${JSON.stringify({ pickupDate: second.values.pickupDate, helmets: second.values.helmets })} dirty ${second.dirty}`);
console.log(`   SC-204 form keeps its own draft  dirty ${first.dirty}  errors ${JSON.stringify(first.errors())}`);
```

Save the file as state_kinds.mjs and run `node state_kinds.mjs` in a terminal.

```plaintext
1. Sharing a filtered list with a friend
   filters kept in component state
      link /scooters
      friend sees 4 scooters
   filters kept in the URL
      link /scooters?area=White+Town&type=gearless&max=400
      friend sees 2 scooters
   hand edited link with max=abc
      read as {"area":"White Town","type":null,"max":null}

2. Is SC-101 free when a rider looks at 14:00
   11:00 another rider books SC-101 on the server
   14:00 copy kept in a global store since 09:00   shows available
   14:00 query cache that treats 5 min as stale    shows booked

3. Opening a second scooter after leaving a half filled form
   one global draft   SC-422 opens with {"pickupDate":"16 Nov","helmets":2}
   form per scooter   SC-422 opens with {"pickupDate":"","helmets":1} dirty false
   SC-204 form keeps its own draft  dirty true  errors ["licence is required"]
```

Here is what each part of the code does.

1. **server.** Four scooters and a book function that marks one as taken.
2. **filtersToUrl and urlToFilters.** Write filters into a query string and read them back. A bad value such as max=abc is dropped.
3. **createQueryCache.** Keeps each answer with the time it arrived and refetches when it is older than the stale time.
4. **createForm.** Holds values and touched fields for one form and works out dirty and errors from them.
5. **formFor.** Gives each scooter its own form so drafts never leak between scooters.

A local filter produces a bare link and the friend sees all four scooters. The URL version reproduces the same two. At two o'clock the global copy still says SC-101 is available while the query cache sees its copy is old and refetches. This demo refetches before it answers to stay short. Real query libraries usually show the cached copy at once and swap in the fresh one when it arrives. Finally the single global draft carries 16 Nov to a scooter the rider never chose while the form per scooter opens clean.

Try these changes yourself.

1. Set the stale time to 600 minutes and see the query cache trust the old copy too.
2. Add a page number to the filters and check that it survives the round trip.
3. Touch the pickup date on SC-422 and leave it empty to see a new error.

---

## 8. Common Mistakes

These mistakes come from putting a value in the wrong kind of home.

- Copying API responses into a global store and never refetching them.
- Keeping filters and tabs and page numbers in local state so links and reloads lose them.
- Trusting URL values without checking them.
- Holding form drafts in a global store where they leak between records.
- Keeping a value in two homes such as the URL and a store and letting them drift.

---

## 9. Interview Questions

These questions check whether you can place any value in the right home.

| Question | Short Answer |
|---|---|
| What are the five kinds of state? | Local and global and server and URL and form state. |
| How is server state different from global state? | The server owns it and can change it at any time. It needs caching and refetching and invalidation. |
| When should a value live in the URL? | When a shared link or a reload or the back button should bring it back. |
| What does form state hold beyond the values? | Touched and dirty flags and errors and whether a submit is running. |
| What should happen after a successful mutation? | Related cached queries are marked stale so the screen refetches them. |
| What should a global store usually hold? | A few client owned values that many distant parts read such as the session and the language. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- State comes in five kinds. Local and global and server and URL and form.
- Find who owns the truth first. Server owned data is server state.
- Shareable and reloadable values belong in the URL.
- Drafts belong to their form until submit.
- Only what is left is global or local and most of it is local.
- Values move between kinds at clear moments such as submit or sharing.

The next lesson **Choosing a State Management Approach** shows how to pick the tools that hold each kind.
