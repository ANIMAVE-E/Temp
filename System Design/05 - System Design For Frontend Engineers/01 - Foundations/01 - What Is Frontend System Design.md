# What Is Frontend System Design

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/what-is-frontend-system-design

When people hear the words system design they picture servers and databases and queues. Yet a large part of what users feel happens inside the browser. The page loads or it hangs. The list scrolls smoothly or it stutters. The search box shows the right results or the wrong ones. **Frontend system design** is the work of planning how a user interface behaves as one complete system. It decides how the screen is split into pieces and where data lives. It decides how data travels to the screen and how the app stays fast on a cheap phone with a weak signal.

![A user types or taps. Components catch the event and state changes. The data layer calls the API and the server sends the answer. Then the screen updates](../images/what-is-frontend-system-design/overview.png)

*Every tap travels through components and state and the data layer before the screen changes.*

This lesson explains what frontend system design means and what it covers. You will follow a real story about a search box that showed wrong results on slow phones. Then you will sketch a proper design for that search box and run a small JavaScript demo that shows the bug and the fix side by side.

---

## 1. Understanding Frontend System Design

A few words come up again and again in this topic. Learn them once and the rest of the course reads easily.

- **Frontend:** The part of an app that runs on the user's device. On the web that means the browser.
- **Component:** A reusable piece of the screen such as a search box or a product card.
- **Client state:** Data that lives only in the browser while the app runs. The text inside a search box is client state.
- **Server state:** Data owned by the server that the browser keeps a copy of. A product list is server state.
- **Data layer:** The code that talks to the server. It fetches data and remembers recent answers.
- **Rendering:** Turning data into the pixels you see on the screen.
- **Frontend system design:** Planning all of these pieces together so the app feels fast and stays correct and is easy to change.

> 💡 **Think of It Like This**
> 
> Picture a busy dhaba on the highway near Murthal. The kitchen is the backend. It cooks the food and stores the stock. Everything the guest touches is the frontend. That means the menu card and the table and the waiter with his small notepad.
> 
> A good waiter does not run to the kitchen after every word. He writes the full order first and then goes. He keeps water and onions on the table so nobody has to ask twice. When a dish runs out he tells the guest before the guest waits twenty minutes.
> 
> **The menu card is your components. The notepad is client state. Each trip to the kitchen is an API call. The water on the table is a cache. Telling the guest early is a good loading and error state.**

---

## 2. What Frontend System Design Covers

Backend design asks how to store and serve data for millions of people. Frontend design asks how one person on one device gets a smooth and correct experience. Both are real design work and both need a plan.

![Eight areas surround the frontend system. Components and state and data fetching and rendering on one side. Performance and offline support and accessibility and security on the other](../images/what-is-frontend-system-design/scope.png)

*Eight areas make up a frontend system. This course gives each one its own module.*

Here is what each area means in a simple grocery app.

| Area | The Question It Answers | Example in a Grocery App |
|---|---|---|
| Components | How is the screen split into pieces? | A search box and a result list and a cart button |
| State | Where does each piece of data live? | Typed text in the box and items in the cart |
| Data fetching | How does data reach the screen? | Suggestions come from a search API |
| Rendering | Where is the HTML built? | On the server for the first visit and in the browser after that |
| Performance | How fast does it feel? | Suggestions appear within 300 ms |
| Offline | What happens when the signal drops? | The cart is still there after a network cut |
| Accessibility | Can everyone use it? | Arrow keys move through the suggestions |
| Security | What could an attacker inject? | A product name that hides a script tag |

Every module in this course goes deep into one or two of these areas. This lesson gives you the map so the later lessons have a place to sit.

---

## 3. Frontend and Backend Design Side by Side

The two kinds of design look at the same product from opposite ends. They meet at the API.

![Frontend asks if the app is fast on a cheap phone and what happens when the network drops and whether a screen reader can use it. Backend asks if it can serve a million users and where data is stored and what happens when a server dies. The API contract sits between them](../images/what-is-frontend-system-design/two-ends.png)

*The API contract is where the two kinds of design meet.*

A quick way to feel the difference is to see what each side worries about.

- **Backend System Design**: Many users and many servers. You think about storing data safely and serving it to millions. Load and failures and data growth drive the decisions.
- **Frontend System Design**: One user and one device. You think about what that person sees and how quickly they see it. Slow phones and patchy networks and different abilities drive the decisions.

A frontend round rarely asks about sharding a database or picking a load balancer. It asks about the code that runs in the browser and the contract that code has with the server. The next lesson compares the two interviews in detail.

---

## 4. A Real Story: The Search Box That Lied

Indore has several small grocery apps that deliver within the city in under thirty minutes. Most of their customers shop on budget Android phones over patchy 4G.

A grocery delivery startup in Indore wanted a faster search. Product head Ritika Jain asked for suggestions that appear while the customer is still typing. Frontend developer Arjun Malviya built it in two days. On the office WiFi it felt instant and everyone was happy.

The search box sent a request on every key press. Typing **milk** sent four requests one after another for m then mi then mil then milk.

On a slow network the answers did not come back in the order they were sent. The answer for **mi** took the longest and arrived last. It replaced the correct answer for **milk**. Customers typed milk and saw mirchi powder and mixed fruit jam. Many gave up and phoned the store instead.

![The request for mi takes 900 ms while the request for milk takes 200 ms. The milk results show first. The mi results arrive last and overwrite them so the screen shows mirchi for the word milk](../images/what-is-frontend-system-design/race.png)

*The slowest answer arrived last and won.*

The server was fine. Every single request got a correct answer. The bug lived entirely in the browser because nobody had designed how the search box should handle time.

Arjun stopped treating the search box as a small widget and started treating it as a system.

> 💡 **Step by Step**
> 
> - The box now waited until the customer paused typing for 300 ms before calling the server.
> - Every new request cancelled the one before it.
> - An answer was kept only if it matched the latest text in the box.
> - Recent answers were saved in memory so a repeat search showed results at once.
> - Clear loading and empty states told customers what was happening.

Here is the same flow as a picture. Each key press now passes through a short wait and a cache check before anything reaches the network.

![A key press waits for a 300 ms pause. If the query is in the cache the results show at once. If not the old request is cancelled and a new one is sent. An answer that matches the latest text is shown and saved. Any other answer is thrown away](../images/what-is-frontend-system-design/fix.png)

*Wait and check the cache. Cancel the old request and keep only the newest answer.*

Requests per search dropped from about eight to two. Wrong results stopped completely. The fix needed no change at all on the server.

---

## 5. Sketching a Small Frontend Design

Here is how the same search box looks when you design it on a whiteboard. A good sketch has a few clear parts and each part answers one question.

Start by splitting the screen into components. Then mark which component owns which data.

![SearchPage owns the query and results. It renders SearchInput and SuggestionList and StatusMessage. SuggestionList renders one SuggestionItem per result. A useSearch hook holds the debounce and cache logic](../images/what-is-frontend-system-design/component-tree.png)

*One owner for the data. Small children that only display it.*

SearchPage owns the data. The children only display it or report events upward. Keeping one owner makes the bugs easy to find.

Next decide what the browser keeps in memory for this feature.

| Field | Type | Why It Exists |
|---|---|---|
| query | text | The text in the box right now |
| status | idle or loading or done or error | Decides when to show a spinner or an empty message |
| results | list of suggestions | What the list renders |
| cache | map from query to results | Instant answers for repeat searches |

Then agree on the API with the backend team. One small endpoint is enough here.

```plaintext
GET /api/suggest?q=milk&limit=8

200 OK
{
  "query": "milk",
  "items": [
    { "id": "p_101", "label": "Toned Milk 1 L", "type": "product" },
    { "id": "p_214", "label": "Milk Bread", "type": "product" }
  ]
}
```

Notice that the server sends back the query it answered. The browser compares it with the current text and throws away any answer that is out of date.

Last come the details that make the feature feel good on real phones.

- **Debounce:** Wait for a short pause before calling the server.
- **Cancel:** Abort the old request as soon as a new one starts.
- **Cache:** Keep recent answers in memory.
- **Keyboard support:** Arrow keys and the Enter key work without a mouse.
- **Safe output:** Show product names as plain text and never as raw HTML.

Add the requirements you gathered at the start and these parts form the **RADIO framework**. It stands for Requirements and Architecture and Data model and Interface and Optimizations. It gets a full lesson of its own soon.

> **Golden Rule**
> 
> Design the frontend as a system and not as a pile of widgets. Most bugs that users actually feel come from timing and state inside the browser.

---

## 6. See the Bug and the Fix in JavaScript

This demo fakes a slow network and types the word milk one letter at a time. It runs the naive search box first and the designed search box second.

The code needs Node.js 18 or newer and uses no packages.

```js
const DELAY = { m: 300, mi: 900, mil: 500, milk: 200 };
const CATALOG = ["Mirchi Powder", "Mixed Fruit Jam", "Mint Leaves", "Milk Bread", "Toned Milk 1 L", "Milkshake Mix"];

function fakeServer(query, signal) {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      const items = CATALOG.filter((name) => name.toLowerCase().split(" ").some((word) => word.startsWith(query)));
      resolve({ query, items: items.slice(0, 3) });
    }, DELAY[query] ?? 300);
    signal?.addEventListener("abort", () => {
      clearTimeout(timer);
      reject(new DOMException("Aborted", "AbortError"));
    });
  });
}

function naiveSearchBox(log) {
  const box = { requests: 0, shown: [] };
  box.type = (text) => {
    box.requests += 1;
    log(`send request for "${text}"`);
    fakeServer(text).then((res) => {
      box.shown = res.items;
      log(`answer for "${res.query}" arrives, list shows ${res.items.join(", ")}`);
    });
  };
  return box;
}

function designedSearchBox(log, waitMs = 300) {
  const box = { requests: 0, shown: [], query: "" };
  const cache = new Map();
  let timer = null;
  let controller = null;

  const show = (items, source) => {
    box.shown = items;
    log(`list shows ${items.join(", ")} (${source})`);
  };

  box.type = (text) => {
    box.query = text;
    clearTimeout(timer);
    if (cache.has(text)) return show(cache.get(text), "from cache");
    timer = setTimeout(async () => {
      controller?.abort();
      controller = new AbortController();
      box.requests += 1;
      log(`send request for "${text}"`);
      try {
        const res = await fakeServer(text, controller.signal);
        cache.set(res.query, res.items);
        if (res.query !== box.query) return log(`drop stale answer for "${res.query}"`);
        show(res.items, "from server");
      } catch (err) {
        if (err.name !== "AbortError") throw err;
        log(`cancelled request for "${text}"`);
      }
    }, waitMs);
  };
  return box;
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function typeWord(box, word, gapMs = 100) {
  [...word].forEach((_, i) => setTimeout(() => box.type(word.slice(0, i + 1)), i * gapMs));
}

async function run(title, makeBox, typeAgain) {
  console.log(`\n${title}`);
  const startedAt = Date.now();
  const log = (msg) => console.log(`${String(Math.round((Date.now() - startedAt) / 100) * 100).padStart(5)} ms  ${msg}`);
  const box = makeBox(log);
  log('user types "milk" one letter at a time');
  typeWord(box, "milk");
  await sleep(1500);
  if (typeAgain) {
    log('user clears the box and types "milk" again');
    typeWord(box, "milk");
    await sleep(600);
  }
  console.log(`requests sent: ${box.requests}   final list: ${box.shown.join(", ")}`);
}

await run("NAIVE SEARCH BOX", naiveSearchBox, false);
await run("DESIGNED SEARCH BOX", designedSearchBox, true);
```

Save the file as search_race.mjs and run `node search_race.mjs` in a terminal.

```plaintext
NAIVE SEARCH BOX
    0 ms  user types "milk" one letter at a time
    0 ms  send request for "m"
  100 ms  send request for "mi"
  200 ms  send request for "mil"
  300 ms  send request for "milk"
  300 ms  answer for "m" arrives, list shows Mirchi Powder, Mixed Fruit Jam, Mint Leaves
  500 ms  answer for "milk" arrives, list shows Milk Bread, Toned Milk 1 L, Milkshake Mix
  700 ms  answer for "mil" arrives, list shows Milk Bread, Toned Milk 1 L, Milkshake Mix
 1000 ms  answer for "mi" arrives, list shows Mirchi Powder, Mixed Fruit Jam, Mint Leaves
requests sent: 4   final list: Mirchi Powder, Mixed Fruit Jam, Mint Leaves

DESIGNED SEARCH BOX
    0 ms  user types "milk" one letter at a time
  600 ms  send request for "milk"
  800 ms  list shows Milk Bread, Toned Milk 1 L, Milkshake Mix (from server)
 1500 ms  user clears the box and types "milk" again
 1800 ms  list shows Milk Bread, Toned Milk 1 L, Milkshake Mix (from cache)
requests sent: 1   final list: Milk Bread, Toned Milk 1 L, Milkshake Mix
```

Here is what each part of the code does.

1. **DELAY.** Fake network times for each query. The answer for mi is slow on purpose.
2. **fakeServer.** Returns up to three matching products after the delay. It stops early when the request is aborted.
3. **naiveSearchBox.** Sends a request on every key and shows whatever arrives last.
4. **designedSearchBox.** Waits for a pause and cancels the old request. It drops stale answers and keeps a cache.
5. **typeWord.** Types one letter every 100 ms like a real person.

Look at the last line of each run. The naive box sent four requests and ended on mirchi. The designed box sent one request and ended on milk. On the second search it used the cache and sent nothing at all.

Try these changes yourself to see each fix at work.

1. Set waitMs to 50 and watch the cancelled request lines appear.
2. Remove the stale answer check and give milk a delay of 1000 ms to bring the bug back.
3. Limit the cache to the last 20 queries so it cannot grow forever.

---

## 7. What Interviewers Look For

In a frontend design round the interviewer wants to see how you think about the whole screen and not only one function.

- You ask about users and devices and network quality before drawing anything.
- You split the screen into clear components with one owner for each piece of data.
- You define the data model and the API contract.
- You bring up performance and accessibility without being asked.
- You explain trade offs instead of naming a favourite library.

A later lesson in this module explains exactly how these rounds are scored.

---

## 8. Common Mistakes

These mistakes show up in real projects and in interviews alike.

- Naming a framework before the requirements are clear.
- Testing only on fast office WiFi and a new laptop.
- Putting every piece of data in global state.
- Forgetting the loading and error and empty states.
- Leaving accessibility for some later sprint.
- Talking only about servers in a frontend round.

> **Golden Rule**
> 
> Design for the slowest phone your users carry. A design that works there works everywhere.

---

## 9. Interview Questions

These questions check whether the basics of this lesson have settled in.

| Question | Short Answer |
|---|---|
| What is frontend system design? | Planning the user interface as one system. That covers components and state and data flow and performance. |
| How is it different from backend system design? | It focuses on one user on one device instead of many users on many servers. |
| What is the difference between client state and server state? | Client state lives only in the browser. Server state is a copy of data the server owns. |
| Why can search suggestions show up wrong? | Answers can return out of order on a slow network and an old answer can overwrite a new one. |
| Name three fixes for that bug. | Debounce the input. Cancel old requests. Ignore answers that do not match the latest text. |
| Why add a cache to a search box? | Repeat searches show results instantly with no network call. |
| What does a good frontend design sketch contain? | Requirements and a component tree and a data model and an API contract and optimizations. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Frontend system design plans the user interface as one system.
- It covers components and state and data fetching and rendering.
- It also covers performance and offline support and accessibility and security.
- Many real bugs live in the browser even when the server is perfect.
- Debounce and cancel and keep only the newest answer and cache.
- A good sketch has a component tree and a data model and an API contract.

The next lesson **Frontend vs Backend System Design Interviews** shows how the two rounds differ and how to prepare for each one.
