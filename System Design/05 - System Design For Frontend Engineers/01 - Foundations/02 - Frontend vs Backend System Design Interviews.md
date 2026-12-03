# Frontend vs Backend System Design Interviews

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/frontend-vs-backend-system-design-interviews

Many companies now run two different design rounds. Backend engineers get the classic one about servers and databases. Frontend engineers get a round about the screen the user holds in their hand. Both are called system design. They test very different skills. Walking into the wrong one with the wrong preparation is one of the most common reasons good frontend developers get rejected.

![The same prompt to design a cab booking app. The backend round asks how to match riders and drivers for a whole city. The frontend round asks how to build the live map screen on one phone](../images/frontend-vs-backend-system-design-interviews/overview.png)

*One prompt. Two very different rounds.*

This lesson shows what each round asks and what each one rewards. You will see how a 45 minute frontend round usually flows. Then you will read the story of a candidate who prepared for the wrong round. A small JavaScript demo at the end shows the kind of thinking a frontend round wants to hear.

---

## 1. Understanding the Two Rounds

These words come up whenever people talk about design interviews.

- **Backend design round:** An interview about services and storage and scale. You design how data is stored and served to millions of users.
- **Frontend design round:** An interview about the client. You design the screen and its components and state and the way it talks to the server.
- **Machine coding round:** A separate round where you build a small working UI in an hour. It tests coding speed and clean code more than design.
- **Scope:** The part of the problem you agree to solve in the time you have.
- **Trade off:** A choice where you gain one thing and give up another. Both rounds care about how you explain them.

> 💡 **Think of It Like This**
> 
> Think about the Delhi Metro. The control room watches every train on every line. It decides spacing between trains and what happens when one breaks down. That is backend work.
> 
> Now think about one rider at Rajiv Chowk. They see the platform screen and hear the announcement and tap their card at the gate. If the screen shows the wrong train or the gate takes five seconds that rider has a bad day even if the control room is perfect.
> 
> **The backend round asks you to run the control room. The frontend round asks you to design everything the rider sees and touches.**

---

## 2. What Each Round Asks

The quickest way to see the difference is to compare the two rounds point by point.

| Aspect | Backend Round | Frontend Round |
|---|---|---|
| Typical prompt | Design a URL shortener for 100 million links | Design the news feed screen for a social app |
| Unit of scale | Requests per second across many servers | One user and one device and one network |
| Main worries | Storage and throughput and server failures | Speed on slow phones and correct state and accessibility |
| Diagram you draw | Services and databases and queues | A component tree and data flow inside the client |
| Data you discuss | Database schema and partitioning | Client data model and the API contract |
| What fast means | Low latency at high load | Quick first paint and smooth scrolling and instant input |
| What failure means | A server or a region goes down | The network drops or a request returns late |

Notice that the API contract shows up in both columns. It is the one place where the two rounds touch.

---

## 3. The Same Product in Both Rounds

Take one product and ask both rounds about it. The questions split cleanly.

- **Backend Round: Cab Booking**: How do you find the nearest free driver within a few seconds? How do you store millions of location pings each minute? How do you price a ride when demand jumps after a cricket match?
- **Frontend Round: Cab Booking**: How does the map show the driver moving smoothly when updates arrive every few seconds? What does the screen show while the booking is pending? What happens when the rider loses signal inside a tunnel?

If an interviewer asks you to design a cab booking app for a frontend role they want the second set of answers. Talking about how drivers are stored in a database is not wrong. It simply spends your time on something the round does not score.

---

## 4. How a Frontend Round Usually Flows

Most frontend design rounds last 45 minutes. A good candidate moves through the same steps every time.

![Requirements for 5 minutes then architecture for 10 minutes then the data model for 7 minutes. Then the interface for 8 minutes and optimizations for 12 minutes and a 3 minute wrap up](../images/frontend-vs-backend-system-design-interviews/round-flow.png)

*A rough time plan for the whole round.*

> 💡 **Step by Step**
> 
> - **Requirements.** Ask what features matter and which devices and networks the users have.
> - **Architecture.** Draw the component tree and show where each piece of data lives.
> - **Data model.** List what the client keeps in memory and in storage.
> - **Interface.** Agree on the API calls and the shape of each response.
> - **Optimizations.** Cover performance and accessibility and offline behaviour and security.
> - **Wrap up.** Repeat the key trade offs and say what you would build next.

These steps form the RADIO framework that gets its own lesson soon. The timings are only a guide. What matters is that you never skip requirements and never run out of time before optimizations.

---

## 5. A Real Story: Prepared for the Wrong Round

Sneha Kulkarni from Pune had three years of React experience. She applied for a senior frontend role at a fintech startup in Bengaluru.

For two weeks she studied backend system design. She learned about sharding and message queues and consistent hashing. In the design round the interviewer asked her to design a live stock price ticker widget for the trading app.

Sneha spent twenty minutes on how prices flow through Kafka and how to store them across database shards. The interviewer kept steering her back to the screen. Near the end he asked what happens when fifty price updates arrive every second on a mid range phone. She had no answer ready. The feedback said strong backend knowledge but no frontend design thinking.

![The prompt was a live stock price ticker widget. The first attempt talked about Kafka and sharding and databases and was rejected. The second attempt talked about throttling renders and virtualizing the list and got an offer](../images/frontend-vs-backend-system-design-interviews/story.png)

*Same question. Different focus. Different result.*

Three months later Sneha interviewed at another trading app and got a similar question. This time she prepared the right way.

> 💡 **Step by Step**
> 
> - She asked how many stocks are on screen and how often prices change.
> - She drew the widget as a list of rows with one owner for the price data.
> - She kept every update in memory but drew the screen only every 100 ms.
> - She rendered only the rows visible on screen instead of all two thousand.
> - She explained what the widget shows when the socket drops and how it reconnects.

She got the offer. The interviewer told her the throttling idea was the moment he knew she understood frontend design.

---

## 6. What Each Round Rewards

Both rounds want clear thinking and honest trade offs. The signals they look for are different.

| Signal | Backend Round | Frontend Round |
|---|---|---|
| Asking good questions | Traffic and data size and read write ratio | Devices and network and user flows and accessibility needs |
| Structure | Clean service boundaries | Clean component boundaries with one owner for each piece of data |
| Depth | Database and cache choices at scale | Rendering and state and performance choices on the client |
| Handling failure | Replication and retries between servers | Loading and error and offline states the user can see |

The next lesson explains exactly how frontend rounds are scored and what separates a pass from a strong hire.

---

## 7. How to Prepare for Each

Your preparation should match the round you are walking into.

![Backend prep covers databases and sharding and server caching and queues and scaling services and failures between servers. Frontend prep covers browser internals and rendering and state and data fetching and performance on slow phones and accessibility and security](../images/frontend-vs-backend-system-design-interviews/prep-split.png)

*Prepare for the round you are actually facing.*

If you are a frontend engineer you still need a little backend knowledge. You should know what an API can and cannot promise. The **Master High Level Design** course on this site covers the backend side in depth. This course covers the frontend side from browser internals to full design problems.

> **Golden Rule**
> 
> Ask the recruiter which design round you will face. One short question saves weeks of the wrong preparation.

---

## 8. Thinking Like a Frontend Designer in Code

Sneha's winning idea was to keep every price update but draw the screen less often. This demo shows why that matters. It feeds fifty price updates into a ticker within one second and assumes each screen update costs 8 ms of main thread time.

The code needs Node.js 18 or newer and uses no packages.

```js
const RENDER_COST_MS = 8;
const TICKS = Array.from({ length: 50 }, (_, i) => ({ at: i * 20, price: +(2450 + Math.sin(i / 3) * 12).toFixed(2) }));

function naiveTicker(ticks) {
  return ticks.map((tick) => ({ at: tick.at, price: tick.price }));
}

function throttledTicker(ticks, everyMs = 100) {
  const renders = [];
  let latest = null;
  let nextRenderAt = 0;
  for (const tick of ticks) {
    latest = tick;
    if (tick.at >= nextRenderAt) {
      renders.push({ at: tick.at, price: tick.price });
      nextRenderAt = tick.at + everyMs;
    }
  }
  if (renders.at(-1).at !== latest.at) renders.push({ at: latest.at, price: latest.price });
  return renders;
}

function report(name, renders) {
  const busy = renders.length * RENDER_COST_MS;
  console.log(`${name.padEnd(10)} renders: ${String(renders.length).padStart(2)}   main thread busy: ${String(busy).padStart(3)} ms of 1000 ms   last price shown: ₹${renders.at(-1).price}`);
}

console.log(`${TICKS.length} price updates arrive in one second\n`);
report("naive", naiveTicker(TICKS));
const throttled = throttledTicker(TICKS);
report("throttled", throttled);
console.log(`\nthrottled renders happen at: ${throttled.map((r) => r.at).join(" ")} ms`);
```

Save the file as ticker.mjs and run `node ticker.mjs` in a terminal.

```plaintext
50 price updates arrive in one second

naive      renders: 50   main thread busy: 400 ms of 1000 ms   last price shown: ₹2442.98
throttled  renders: 11   main thread busy:  88 ms of 1000 ms   last price shown: ₹2442.98

throttled renders happen at: 0 100 200 300 400 500 600 700 800 900 980 ms
```

![Fifty price updates arrive every second. Rendering on every tick keeps the main thread busy for 400 ms of each second. Keeping the latest price and rendering every 100 ms keeps it busy for only 88 ms](../images/frontend-vs-backend-system-design-interviews/throttle.png)

*Same final price on screen. Far less work for the phone.*

Here is what each part of the code does.

1. **TICKS.** Fifty fake price updates spaced 20 ms apart.
2. **naiveTicker.** Draws the screen once for every tick that arrives.
3. **throttledTicker.** Keeps the latest price and draws at most once every 100 ms. It always draws the final price at the end.
4. **report.** Prints how many draws happened and how long the main thread stayed busy.

Both versions end on the same price. The throttled version does about one fifth of the work and leaves the main thread free for scrolling and taps. That kind of reasoning is exactly what a frontend round wants to hear.

Try these changes yourself to feel the trade off.

1. Change everyMs to 250 and see how the number of draws drops further.
2. Change everyMs to 16 so the ticker draws once per screen refresh.
3. Raise the number of ticks to 500 and compare the busy time of both versions.

---

## 9. Common Mistakes

These mistakes cost frontend candidates the most offers.

- Preparing only backend topics for a frontend role.
- Spending the first twenty minutes on databases and servers.
- Treating the frontend round like a machine coding round and writing code too early.
- Ignoring slow devices and weak networks.
- Never mentioning accessibility or error states.
- Naming a library instead of explaining the idea behind it.

> **Golden Rule**
> 
> In a frontend round the screen is the system. Keep your answer close to what the user sees and feels.

---

## 10. Interview Questions

These questions check whether the difference between the two rounds is clear.

| Question | Short Answer |
|---|---|
| What is the main focus of a frontend design round? | The client. That means components and state and data flow and performance on the user's device. |
| What is the unit of scale in a frontend round? | One user on one device with a real network. |
| How is a machine coding round different? | It asks you to build a working UI quickly. A design round asks you to plan the system. |
| Where do the two kinds of design meet? | At the API contract between client and server. |
| What does a frontend candidate usually draw? | A component tree with data owners and the flow of data inside the client. |
| How would you handle fifty price updates a second on screen? | Keep every update in memory and draw the screen at a fixed rate such as every 100 ms. |
| What should you do before preparing? | Ask which design round you will face. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Backend rounds design servers and storage for millions of users.
- Frontend rounds design the client for one user on one device.
- The API contract is where both rounds meet.
- The round moves from requirements to architecture to data model to interface to optimizations.
- Throttling renders and rendering only visible rows are classic frontend answers.
- Prepare for the round you will actually face.

The next lesson **How Frontend System Design Interviews Are Evaluated** shows what interviewers score and how to earn a strong hire.
