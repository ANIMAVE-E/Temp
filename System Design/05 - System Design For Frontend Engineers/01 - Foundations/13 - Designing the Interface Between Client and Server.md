# Designing the Interface Between Client and Server

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/designing-the-interface-between-client-and-server

The interface is the agreement between the browser and the server. It says which calls exist and what goes into each one and what comes back. A frontend engineer should not simply accept whatever API the backend happens to build. The screen knows what it needs. A good interface is shaped by the screen and keeps the client simple. A poor one makes the client download too much and guess at errors and sometimes charge a customer twice.

![An API contract has four parts. The endpoint says which call to make. The request says what the client sends. The response says what comes back. Errors say what can go wrong](../images/designing-the-interface-between-client-and-server/overview.png)

*Four parts. Leave one out and the client has to guess.*

This lesson shows how to design that contract starting from the screen. You will learn how to shape responses and errors and long lists for a UI. You will also see why a booking button needs protection against a lost reply. Then you will read how a homestay app fixed a contract that was costing it money. A JavaScript demo at the end replays a lost reply and shows how one header prevents a double booking.

---

## 1. Understanding the Client Server Interface

These words come up whenever the two sides agree on how they talk.

- **API contract:** The agreed list of calls with their request shapes and response shapes and errors. Both sides build against it.
- **Endpoint:** One call the client can make such as GET /stays or POST /bookings.
- **Payload:** The data carried inside a request or a response.
- **Over fetching:** Getting more data than the screen shows.
- **Under fetching:** Getting too little so the screen needs extra calls to finish one view.
- **Cursor:** A marker from the server that says where the next page of a list starts.
- **Error code:** A short fixed name for a failure such as ROOM_TAKEN that the client can act on.
- **Idempotency key:** A unique id the client attaches to an action so the server can spot a repeat and do the work only once.

> 💡 **Think of It Like This**
> 
> Think about the paper reservation form at a railway counter. The form decides what you are able to request. Train number and date and class and the name and age of each passenger. If the form had no box for berth preference no clerk could ever give you a lower berth.
> 
> The ticket that comes back has fixed fields too. A PNR and a coach and a berth and a clear status such as confirmed or waitlisted. Nobody hands you a slip that says some problem happened.
> 
> If you are unsure whether your booking went through you do not fill a second form. You check the PNR and find the booking that already exists.
> 
> **The form is the request shape. The ticket is the response. The clear status is the error code. Checking the PNR instead of booking again is what an idempotency key does for a retry.**

---

## 2. Start From the Screen

Design the calls by walking through the screens and the actions on them. For each one ask what the client sends and what it needs back to draw the view.

| Screen or Action | Call | Sends | Gets Back |
|---|---|---|---|
| Search results | GET /stays | Area and dates and guests and a cursor | 20 stay cards and nextCursor |
| Stay details | GET /stays/:id | The stay id | Photos and rooms and house rules |
| Room prices | GET /stays/:id/prices | Dates and guests | Price per room in paise and availability |
| Book a room | POST /bookings | Room and dates and guests with an idempotency key | The booking with its id and status |
| My trips | GET /bookings | A cursor | 10 bookings and nextCursor |

Each call matches one screen or one action. The search screen does not receive room prices it never shows. The detail screen does not wait on three separate calls before it can draw.

The best teams agree on this table before anyone writes the endpoints. Then both sides can work at the same time.

![Sketch each screen and its fields. Write the contract with real examples. The frontend builds against mock replies while the backend builds the real endpoints. Both sides meet with few surprises](../images/designing-the-interface-between-client-and-server/contract-first.png)

*Agree on the contract first and both teams can build in parallel.*

---

## 3. Shaping Responses for the UI

A few habits make a response easy for the client to use and cheap to download on a slow phone.

| Habit | Why It Helps the Client | Example |
|---|---|---|
| Send only what the screen shows | Smaller responses arrive sooner on slow networks | A stay card needs a title and one photo and a price and a rating |
| Send raw values | The client can sort and compare and format for the user | fromPricePaise 450000 and not the text ₹4,500 per night |
| Give everything a stable id | The client can store each entity once by id | Every stay and room and booking has an id |
| Page every long list | The first screen loads fast and memory stays small | 20 cards and a nextCursor |
| Return the saved object after a change | The client refreshes its store with no extra call | POST /bookings returns the full booking |
| Only add fields and never rename them | Older app versions keep working after a deploy | Add pricePaise and keep price until old apps are gone |

Here is a search response that follows those habits.

```plaintext
GET /stays?area=anjuna&checkIn=2026-12-20&nights=3&guests=2&limit=20

200 OK
{
  "items": [
    {
      "id": "stay_812",
      "title": "Blue Door Homestay",
      "area": "Anjuna",
      "coverPhoto": "https://img.example.com/812/cover-480.webp",
      "rating": 4.6,
      "fromPricePaise": 450000
    }
  ],
  "nextCursor": "c3RheV84MTI"
}
```

The cursor tells the server where the next page begins. It is safer than a page number for lists that change while the user scrolls because new items do not cause repeats or gaps. Module 6 compares both styles in depth.

---

## 4. Designing Errors and Retries

The happy path is the easy part. A good contract also says what failure looks like so the client can show the right message and decide whether to try again.

| Status | Error Code | What the Screen Does |
|---|---|---|
| 400 | INVALID_DATES | Highlights the date picker with the reason |
| 401 | SESSION_EXPIRED | Asks the guest to log in and returns to the same room |
| 409 | ROOM_TAKEN | Says the room just sold out and shows similar rooms |
| 429 | TOO_MANY_REQUESTS | Waits a little and tries again quietly |
| 500 | SERVER_ERROR | Shows a retry button and keeps the form filled |

Every error body has the same shape so one piece of client code can read them all.

```plaintext
409 Conflict
{
  "error": {
    "code": "ROOM_TAKEN",
    "message": "This room was booked a moment ago.",
    "retryable": false
  }
}
```

Retries need one more idea. When a request times out the client cannot tell whether it reached the server. Retrying a read such as GET /stays is harmless because a GET should not change anything. Retrying a booking is a different story.

![The guest taps Book and the server books the room and charges the card. The reply is lost on a weak signal so the app retries the same request. With no key the server makes a second booking and a second charge. With the same key the server returns the first booking again](../images/designing-the-interface-between-client-and-server/retry.png)

*A lost reply plus a blind retry equals a double charge.*

The fix is an idempotency key. The client creates a unique id when the guest starts the booking and sends it in a header often named Idempotency-Key. If the server sees the same key again it returns the result it already saved instead of doing the work twice.

- **Retry Without a Key**: Safe for reads and dangerous for writes. Each retry of a booking or a payment looks like a brand new request to the server.
- **Retry With a Key**: The server remembers each key with its result. A repeat gets the saved answer back so the guest is charged once no matter how many retries happen.

> **Golden Rule**
> 
> Design the contract from the screen backwards. Every field needs a reason to be in the response and every failure needs a name the client can act on.

---

## 5. A Real Story: The Double Booked Weekend

Panaji is where most travellers to North Goa start their trip. A startup there lists family run homestays across Goa and takes bookings through a web app.

Its first API was built in a hurry. The search call returned every homestay in an area with every photo and every review in one response. Errors came back as 200 OK with a success flag of false and the text something went wrong. The booking call took a room and dates and charged the card.

Then December arrived. Frontend developer Sanjana Kamat watched the support inbox fill up. A search for Anjuna downloaded about 6 MB and took twenty seconds on guesthouse WiFi. A guest whose room had just sold out saw something went wrong and tried again five times. Worst of all eleven guests were charged twice for one stay. Their phones lost signal right after they tapped Book. The app retried and the server booked the room again.

![Search for one area used to return every stay with all photos and reviews and now returns 20 cards with one photo each. A room that just sold out used to return 200 OK and a vague message and now returns 409 with the code ROOM_TAKEN. A retry after a lost reply used to make a second booking and a second charge and now the same key returns the first booking](../images/designing-the-interface-between-client-and-server/story.png)

*Three problems in the old contract. Each one fixed in the contract and not in a patch.*

Sanjana sat down with backend lead Anthony Fernandes. They agreed to fix the contract first and the code second.

> 💡 **Step by Step**
> 
> - Sanjana drew each screen and listed the fields it showed. A search card needed six fields and not sixty.
> - Together they wrote the contract as a short document with an example request and response for every call.
> - Search now returns 20 cards and a nextCursor. Photos and reviews moved to the detail call.
> - Prices became whole numbers in paise. The app formats them for the screen.
> - Every failure got a real status code and an error code from a fixed list. The app maps each code to a clear message.
> - The Book button creates an idempotency key when the guest opens the payment step. Retries send the same key and the server returns the booking it already made.

The first page of search results dropped to about 40 KB. Guests who lost a room now saw a clear message and three similar rooms. Double charges stopped completely. The contract document became the first thing both teams open before building any new screen.

---

## 6. Replay a Lost Reply in JavaScript

This demo fakes a booking server and a network that loses the first reply. It books the same room twice in a row. The first run sends no key and the second sends an idempotency key. A third run books a room that is already sold out.

The code needs Node.js 18 or newer and uses no packages.

```js
const MESSAGES = {
  ROOM_TAKEN: "This room was booked a moment ago. Here are similar rooms.",
  SERVER_ERROR: "Something failed on our side. Your details are safe. Try again.",
};

function createServer() {
  const bookings = [];
  const byKey = new Map();
  let charges = 0;
  return {
    stats: () => `server now holds ${bookings.length} booking${bookings.length === 1 ? "" : "s"} and made ${charges} charge${charges === 1 ? "" : "s"}`,
    post(path, body, headers) {
      const key = headers["Idempotency-Key"];
      if (key && byKey.has(key)) return { status: 200, body: byKey.get(key) };
      if (body.roomId === "room_sold") return { status: 409, body: { error: { code: "ROOM_TAKEN", retryable: false } } };
      const booking = { id: `bk_${bookings.length + 1}`, roomId: body.roomId, status: "confirmed" };
      bookings.push(booking);
      charges += 1;
      if (key) byKey.set(key, booking);
      return { status: 201, body: booking };
    },
  };
}

function network(server, loseFirstReply) {
  let calls = 0;
  return (path, body, headers) => {
    calls += 1;
    const res = server.post(path, body, headers);
    return loseFirstReply && calls === 1 ? { lost: true } : res;
  };
}

function book(send, roomId, key) {
  const headers = key ? { "Idempotency-Key": key } : {};
  const body = { roomId, checkIn: "2026-12-20", nights: 3, guests: 2 };
  for (let attempt = 1; attempt <= 3; attempt++) {
    const res = send("/bookings", body, headers);
    const label = `  attempt ${attempt}`;
    if (res.lost) {
      console.log(`${label}  reply lost on the network, retrying`);
      continue;
    }
    if (res.status >= 400) {
      console.log(`${label}  ${res.status} ${res.body.error.code}`);
      console.log(`  screen says: ${MESSAGES[res.body.error.code] ?? MESSAGES.SERVER_ERROR}`);
      return;
    }
    console.log(`${label}  ${res.status} ${res.status === 201 ? "created" : "returned"} ${res.body.id}`);
    return;
  }
}

const runs = [
  { title: "WITHOUT A KEY", roomId: "room_7", key: null, loseFirstReply: true },
  { title: "WITH AN IDEMPOTENCY KEY", roomId: "room_7", key: "7f3c2a90-guest42-room7", loseFirstReply: true },
  { title: "SOLD OUT ROOM", roomId: "room_sold", key: "9b1e4d22-guest42-sold", loseFirstReply: false },
];

for (const run of runs) {
  const server = createServer();
  console.log(run.title);
  book(network(server, run.loseFirstReply), run.roomId, run.key);
  console.log(`  ${server.stats()}\n`);
}
```

Save the file as booking_retry.mjs and run `node booking_retry.mjs` in a terminal.

```plaintext
WITHOUT A KEY
  attempt 1  reply lost on the network, retrying
  attempt 2  201 created bk_2
  server now holds 2 bookings and made 2 charges

WITH AN IDEMPOTENCY KEY
  attempt 1  reply lost on the network, retrying
  attempt 2  200 returned bk_1
  server now holds 1 booking and made 1 charge

SOLD OUT ROOM
  attempt 1  409 ROOM_TAKEN
  screen says: This room was booked a moment ago. Here are similar rooms.
  server now holds 0 bookings and made 0 charges
```

Here is what each part of the code does.

1. **createServer.** Books rooms and counts charges. It remembers each idempotency key with the booking it made.
2. **network.** Passes every request to the server but can drop the first reply on its way back.
3. **book.** The client. It sends the booking and retries up to three times when a reply is lost.
4. **MESSAGES.** Maps each error code to the text the guest sees.

Look at the server line after each run. Without a key the lost reply led to two bookings and two charges. With a key the retry got bk_1 back and the guest paid once. The sold out room returned 409 with ROOM_TAKEN and the screen showed a useful message with no guessing. A real app would make the key with `crypto.randomUUID()` and the demo uses a fixed key so its output never changes.

Try these changes yourself to test the contract.

1. Lose the first two replies instead of one and check that the keyed run still makes one charge.
2. Add a SESSION_EXPIRED code to the server and a message for it in MESSAGES.
3. Give the second run a new key on every attempt and watch the double charge come back.

---

## 7. Common Mistakes

These mistakes turn a simple screen into a fragile one.

- Taking whatever API exists and bending the screen around it.
- Sending display text such as ₹4,500 per night instead of raw numbers.
- Returning 200 OK for failures with one vague message.
- Sending every field of every item in one giant response.
- Leaving long lists without pagination.
- Retrying bookings or payments with no idempotency key.
- Renaming or removing fields that older app versions still read.

---

## 8. Interview Questions

These questions check whether you can design a contract that serves the screen.

| Question | Short Answer |
|---|---|
| What does an API contract define? | The calls with their request and response shapes and the errors each one can return. |
| Why design the API from the screen? | The screen knows which fields it shows. That avoids over fetching and extra calls. |
| Why send prices as numbers and not text? | The client can sort and compare them and format them for the user. |
| What is wrong with 200 OK and a success flag of false? | The client cannot tell failures apart and tools that watch status codes miss the error. |
| Why is a cursor often better than a page number? | Items added while the user scrolls do not cause repeats or gaps. |
| What is an idempotency key? | A unique id sent with an action so the server does the work once even when the request repeats. |
| Is it safe to retry a GET that timed out? | Yes. A GET should not change anything on the server. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- The API contract lists calls with their requests and responses and errors.
- Design each call from the screen or action that needs it.
- Send only the fields the screen shows and send raw values.
- Page long lists with a cursor.
- Give every failure a real status and a fixed error code.
- Protect bookings and payments with an idempotency key.
- Add fields freely and never rename the old ones.

The next lesson **Estimating Data Size and Payloads on the Client** shows how to put numbers on what these calls send and what the browser can hold.
