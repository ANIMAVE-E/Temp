# Designing the Client Data Model

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/designing-the-client-data-model

Once the component tree is on the board the next question is what the browser actually keeps in memory. That list is the **client data model**. It names every piece of data the feature needs and the shape each piece is stored in. A good model makes the screen easy to keep correct. A careless one makes the same flat show two different rents on two tabs of the same app.

![Client data falls into three kinds. Server data such as listings and their details and a list of ids with the next cursor. UI state such as which panel is open and the photo shown in the gallery. Derived values such as the shortlist count on the badge and whether a flat is shortlisted](../images/designing-the-client-data-model/overview.png)

*Three kinds of client data. Each kind follows different rules.*

This lesson shows how to sort client data into kinds and how to write the model as a short table in an interview. You will see why storing each record once by id beats nesting copies inside every list. Then you will read about a rental app that kept showing flats that were already taken. A small JavaScript demo at the end changes one rent in both shapes and shows which screens stay right.

---

## 1. Understanding the Client Data Model

These words come up whenever you design what the browser remembers.

- **Client data model:** The data the browser keeps for one feature with the shape and home of each piece.
- **Entity:** A thing with its own id such as a listing or a user or an order.
- **Server data:** A copy of data the server owns. The real value can change on the server at any time so the copy can go stale.
- **UI state:** Data that exists only for the screen such as an open panel or a selected tab.
- **Derived value:** A value computed from other data whenever the screen draws. It is never stored.
- **Normalized:** Each entity stored once in a map keyed by its id. Lists hold only ids.
- **Nested:** Full copies of an entity placed inside every list that shows it.
- **Stale:** A copy that no longer matches what the server has.

> 💡 **Think of It Like This**
> 
> Think about the contacts on your phone. You save a number once with a name. Your WhatsApp groups and your call log and your favourites list do not keep their own copy of that name. They keep the number and look the name up every time they show it.
> 
> So when your college friend changes his surname after a family event you edit one contact. Every group and every old call shows the new name at once.
> 
> Now imagine each group stored its own copy of the name. You would rename him in one place and still see the old name in five groups for months.
> 
> **The contacts book is a normalized store. The phone number is the id. Groups and call logs are lists of ids. Each copy kept inside a group would be a nested copy waiting to go stale.**

---

## 2. Sorting Data Into Kinds

Before you pick shapes sort each value into a kind. Each kind has its own home and its own rules.

| Kind | Examples in a Rental App | Usual Home | Lifetime |
|---|---|---|---|
| Server data | Listings and owner details and rent | An in memory cache | Until it is refetched or too old |
| UI state | An open filter panel and the gallery photo index | The component that uses it | Until the screen closes |
| URL state | Search area and rent range and sort order | The address bar | As long as the link is kept |
| Device data | A half typed message and recently viewed ids | Local storage on the phone | Until it is sent or cleared |
| Derived values | Shortlist count and the heart on each card | Nowhere. Computed when drawn | Never stored |
| Request status | Loading or error and the next page cursor | Right next to the list it serves | Until the next request |

Server data must be refreshed because the server can change it. UI state should stay close to the component that uses it. URL state lets a shared link open the same results. Derived values should never be stored at all because a stored copy can drift.

---

## 3. Store Each Record Once

The biggest choice is the shape of server data. APIs usually send nested data and it is tempting to keep it exactly as it arrives.

![With nested copies searchResults holds full flats 101 and 102 while the shortlist and recently viewed each hold another full copy of flat 101. Stored once by id there is one listingsById map with one copy of each flat and the lists keep just ids](../images/designing-the-client-data-model/shapes.png)

*Three copies of flat 101 on the left. One copy on the right.*

- **Nested Copies**: Easy to read straight from the API response. Every list that shows a flat holds its own copy. A change must be found and applied in every copy and one missed copy shows stale data.
- **Stored Once by Id**: Each flat lives in one map keyed by its id and each list keeps just ids. A change is made in one place and every list sees it on the next render. You write one small step that files API responses into the map.

Here is what the normalized shape looks like as a TypeScript type for the rental screens.

```typescript
type Listing = {
  id: string;
  title: string;
  rentPerMonth: number;
  status: "available" | "rented";
  photoUrls: string[];
  fetchedAt: number;
};

type RentalsState = {
  listingsById: Record<string, Listing>;
  searchResultIds: string[];
  nextCursor: string | null;
  searchStatus: "idle" | "loading" | "error";
  shortlistIds: Set<string>;
  recentIds: string[];
};
```

Filters are missing on purpose because they live in the URL. The gallery photo index is missing too because it lives inside the gallery component. A store should hold only what more than one part of the screen needs.

> **Golden Rule**
> 
> Store every entity once by its id. Lists hold ids and each screen looks the entity up when it draws.

---

## 4. Writing the Model in an Interview

In a design round write the model as a short table. Each row is one field with its type and its reason to exist. Keep it to what this feature needs and skip fields the API sends that no screen shows.

| Field | Type | Kind | Why It Exists |
|---|---|---|---|
| listingsById | map from id to listing | Server data | One copy of every flat the user has seen |
| searchResultIds | list of ids | Server data | The order of results for the current search |
| nextCursor | text or empty | Request status | Where the next page of results starts |
| searchStatus | idle or loading or error | Request status | Tells an empty result apart from a slow one |
| shortlistIds | set of ids | Server data | Flats the user has hearted |
| recentIds | list of up to 20 ids | Device data | Flats opened lately on this phone |
| fetchedAt | time on each listing | Server data | Shows how old a copy is so it can be refreshed |

Notice what is not in the table. There is no shortlist count and no isShortlisted flag on a listing. Both come from shortlistIds whenever the screen draws. An interviewer who sees that knows you understand derived values.

---

## 5. A Real Story: The Flat That Was Already Rented

Chandigarh draws thousands of students and young professionals every year. A startup there runs an app for renting flats and rooms across the city and its neighbouring towns.

Frontend developer Gurpreet Sandhu built the first version quickly. Every list in the app stored listings exactly as the API sent them. Search results held full listings. The shortlist held full listings. Recently viewed held full listings saved on the phone. Each copy also carried its own isShortlisted flag.

The app grew and the complaints grew with it. A flat in Sector 22 dropped its rent from ₹14,000 to ₹12,500. Search showed the new rent while the shortlist kept the old one. A flat marked rented by its owner still said available in recently viewed. Users called owners about flats that were long gone. A heart tapped in search did not appear on the same flat in recently viewed.

![The owner marks flat 101 as rented. The search copy is refetched and says rented. The shortlist copy and the recent copy are never told and still say available](../images/designing-the-client-data-model/story-bug.png)

*One update reached one copy. The other two kept lying.*

Product manager Harleen Gill went through the support tickets. One in five was about a wrong rent or a flat that was already rented. She asked Gurpreet to fix the cause and not just the latest bug.

> 💡 **Step by Step**
> 
> - He listed all the data the rental screens used and sorted each one into server data or UI state or derived values.
> - He created one listingsById map. Every API response now passed through a small function that wrote each listing into that map.
> - Search results and recently viewed became lists of ids. The shortlist became a set of ids.
> - He removed the isShortlisted flag. Each card now checks the shortlist set when it draws.
> - Each listing got a fetchedAt time. Opening the shortlist refetches any flat older than ten minutes in one request.
> - Recently viewed on the phone now keeps only ids. Fresh details load when that screen opens.

Here is the model after the change. Every screen reads flat 101 from the same place.

![The owner marks flat 101 as rented and the single copy in listingsById changes. Search results and the shortlist and recently viewed each hold only id 101 and read the same copy](../images/designing-the-client-data-model/story-fix.png)

*One copy of the flat. Every list points at it.*

Wrong rent tickets fell to almost none within two weeks. The code shrank too. Three separate ways of changing a listing became one function that writes into the map.

---

## 6. Change One Rent in JavaScript

This demo builds both shapes from the same API data. Then a search refetch brings back flat 101 with a lower rent and a rented status. Each model prints what the three screens would show.

The code needs Node.js 18 or newer and uses no packages.

```js
const fromApi = () => [
  { id: "101", title: "2 BHK Sector 22", rent: 14000, status: "available" },
  { id: "102", title: "1 RK Sector 15", rent: 8500, status: "available" },
];
const refreshed = { id: "101", title: "2 BHK Sector 22", rent: 12500, status: "rented" };

const rupees = (n) => new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 }).format(n);
const row = (screen, listing, hearted) =>
  `  ${screen.padEnd(10)}${listing.id}  ${listing.title.padEnd(17)}${rupees(listing.rent).padStart(8)}  ${listing.status.padEnd(10)}${hearted ? "hearted" : ""}`.trimEnd();

function nestedModel() {
  const [a, b] = fromApi();
  return {
    searchResults: [{ ...a, isShortlisted: true }, { ...b, isShortlisted: false }],
    shortlist: [{ ...a, isShortlisted: true }],
    recentlyViewed: [{ ...a }, { ...b }],
  };
}

function normalizedModel() {
  const listingsById = {};
  for (const listing of fromApi()) listingsById[listing.id] = listing;
  return { listingsById, searchResultIds: ["101", "102"], shortlistIds: new Set(["101"]), recentIds: ["101", "102"] };
}

const nested = nestedModel();
nested.searchResults = nested.searchResults.map((l) => (l.id === refreshed.id ? { ...refreshed, isShortlisted: l.isShortlisted } : l));

console.log("NESTED COPIES after the search refetch");
console.log(row("search", nested.searchResults[0], nested.searchResults[0].isShortlisted));
console.log(row("shortlist", nested.shortlist[0], nested.shortlist[0].isShortlisted));
console.log(row("recent", nested.recentlyViewed[0], nested.recentlyViewed[0].isShortlisted));
const nestedCopies = Object.values(nested).flat().filter((l) => l.id === "101").length;
console.log(`  copies of flat 101 in memory: ${nestedCopies}\n`);

const store = normalizedModel();
store.listingsById[refreshed.id] = refreshed;
const view = (id) => store.listingsById[id];
const hearted = (id) => store.shortlistIds.has(id);

console.log("STORED ONCE BY ID after the search refetch");
console.log(row("search", view(store.searchResultIds[0]), hearted(store.searchResultIds[0])));
console.log(row("shortlist", view([...store.shortlistIds][0]), true));
console.log(row("recent", view(store.recentIds[0]), hearted(store.recentIds[0])));
const normalizedCopies = Object.values(store.listingsById).filter((l) => l.id === "101").length;
console.log(`  copies of flat 101 in memory: ${normalizedCopies}`);
console.log(`  shortlist badge computed from the set: ${store.shortlistIds.size}`);
```

Save the file as data_model.mjs and run `node data_model.mjs` in a terminal.

```plaintext
NESTED COPIES after the search refetch
  search    101  2 BHK Sector 22   ₹12,500  rented    hearted
  shortlist 101  2 BHK Sector 22   ₹14,000  available hearted
  recent    101  2 BHK Sector 22   ₹14,000  available
  copies of flat 101 in memory: 3

STORED ONCE BY ID after the search refetch
  search    101  2 BHK Sector 22   ₹12,500  rented    hearted
  shortlist 101  2 BHK Sector 22   ₹12,500  rented    hearted
  recent    101  2 BHK Sector 22   ₹12,500  rented    hearted
  copies of flat 101 in memory: 1
  shortlist badge computed from the set: 1
```

Here is what each part of the code does.

1. **fromApi.** Two listings as the server first sends them.
2. **refreshed.** Flat 101 as a later search returns it with the new rent and status.
3. **nestedModel.** Three lists that each hold their own copies with a heart flag stored on each copy.
4. **normalizedModel.** One map of listings and three collections of ids.
5. **view and hearted.** Look a listing up by id and compute the heart from shortlistIds.

In the nested model only the search row changed. The shortlist and recent rows still show ₹14,000 and available. The recent row has also lost its heart because its copy never had the flag. In the normalized model one assignment fixed all three rows. Memory holds one copy of flat 101 instead of three and the badge count comes straight from shortlistIds.

Try these changes yourself to see the difference grow.

1. Add a fourth list for a map view that shows flat 101 and count the copies again.
2. Heart flat 102 in both models and see how many places each one has to change.
3. Add a fetchedAt time to each listing and print the flats older than ten minutes.

---

## 7. Common Mistakes

These mistakes make a data model look fine on day one and painful by month three.

- Keeping full copies of the same entity inside several lists.
- Storing screen flags such as isShortlisted on the entity itself.
- Storing counts and totals that can be computed.
- Mixing UI state such as an open panel into the shared store.
- Leaving out request status so the screen cannot tell loading from empty.
- Keeping server data forever with no idea how old it is.
- Copying every field the API sends instead of what the screen needs.

---

## 8. Interview Questions

These questions check whether the data model ideas from this lesson are clear.

| Question | Short Answer |
|---|---|
| What is a client data model? | The data the browser keeps for a feature with the shape and home of each piece. |
| What does normalized mean on the client? | Each entity is stored once in a map by id and lists hold only ids. |
| Why is nesting copies risky? | A change must reach every copy and one missed copy shows stale data. |
| Should isShortlisted be a field on the listing? | No. Compute it from a set of shortlisted ids. |
| Where should search filters live? | In the URL so a shared link opens the same results. |
| How do you know a cached listing is too old? | Store when it was fetched and refetch it after an agreed age. |
| What belongs next to a paginated list of ids? | Its loading status and the cursor for the next page. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- A client data model lists what the browser keeps and in what shape.
- Sort data into server data and UI state and URL state and derived values.
- Store each entity once by id and let lists hold ids.
- Compute counts and flags when drawing and never store them.
- Keep request status and a cursor next to each list.
- Record when server data was fetched so stale copies can be refreshed.

The next lesson **Designing the Interface Between Client and Server** shows how to shape the API calls that fill this model.
