# Server-Sent Events (SSE)

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/server-sent-events

The stock price on a dashboard updates on its own. A live match score ticks up. When you ask ChatGPT a question, the answer appears word by word instead of all at once. A deployment log scrolls in real time as the build runs.

All of these share one shape. The server has a stream of updates and simply needs to keep sending them to the browser as they happen. The browser never asks again, it just listens.

That is exactly what Server Sent Events, or SSE, are built for. It is the simplest way to get a continuous, one way stream of updates from a server to a browser, over plain HTTP, with no special protocol.

It has been part of the web platform for over a decade, quietly powering live features long before it became the common way to stream AI responses.

The best part is how little you have to learn. If you already understand an HTTP request and response, the pieces are already in place. SSE just keeps the response open and lets the server keep writing to it.

Through this page we will build from that simple idea all the way to a production ready, scalable streaming setup.

![SSE: the client opens one connection and the server streams events down it](../images/server-sent-events/1785278428611-694997477.png)

---

## 1. What Server Sent Events Are

SSE is a technology that lets a server push a continuous stream of events to a client over a single, long lived HTTP connection. The direction is strictly one way, from the server to the client.

The client opens the connection once, using an ordinary HTTP GET request, and then keeps it open. The server holds that connection and writes events into it whenever it has something new to say. Each time an event arrives, the browser fires a callback in your code.

The important insight is that this is not a new protocol. It is plain HTTP with a special content type, text/event-stream, and a simple line based text format for the events. Because it is just HTTP, it passes through almost every proxy, firewall, and load balancer with no special configuration.

- One way: the server sends, the client only receives
- One connection: opened once and kept open for the whole session
- Plain HTTP: no protocol upgrade, just the text/event-stream content type
- Built in browser support: the EventSource API does the heavy lifting
- Automatic reconnection: if the connection drops, the browser reconnects on its own

A helpful comparison: if WebSockets are a phone call where both people can talk at once, SSE is a radio broadcast. The station keeps transmitting and your radio just listens. You cannot talk back on that channel, but for receiving a steady stream it is simple and efficient.

> **The one line version**
> 
> SSE is a one way, server to client stream of text events over a single HTTP connection, with reconnection handled by the browser for you.

SSE is a web standard, part of the HTML specification, so it works in every modern browser with no library. The server side is just as portable, since any framework that can hold a response open and write to it can serve an SSE stream.

A concrete picture: a live scores page opens one SSE stream when it loads. As goals happen, the server writes a small event for each one, and the page updates the scoreline instantly. The page never polls, and the user never refreshes.

---

## 2. Why SSE Exists

To really understand SSE, it helps to see the two options it sits between, because it was created to fill the gap between them.

On one side is polling. With short polling the browser asks again and again on a timer, and almost every request comes back empty. With long polling the server holds each request open until it has data, which is far better, but it still opens a brand new request for every single message. Both are workarounds for the fact that plain HTTP was designed for the client to ask first.

On the other side are WebSockets, which open a full two way channel. They are powerful, but they are also more work. They are a separate protocol that must be upgraded into, they need their own server handling, and scaling stateful two way connections is genuinely harder.

SSE fills the middle. The key realization is that a huge number of real time features do not need the client to send anything back over the same channel. A price feed, a notifications stream, a live log, an AI answer streaming in, all of these flow in one direction only, from the server to the client.

For those cases, SSE gives you true server push with almost none of the WebSocket complexity. Under the hood it is simply an HTTP request that never finishes, with the server writing events into the open response body over time.

- Simpler than WebSockets, because it is plain HTTP with no upgrade step
- One way by design, which is exactly right when only the server sends
- Reconnection built into the browser, so you write none of that logic
- Works through existing HTTP infrastructure like proxies, CDNs, and load balancers

> **A useful rule of thumb**
> 
> If the client only needs to receive, SSE is usually the right tool. Reach for WebSockets only when the client also needs to send frequently over the same connection.

Think about a notifications feature built three ways. With short polling you hit the server every few seconds and mostly get nothing. With WebSockets you stand up a socket server and manage a two way protocol for updates that only ever flow one way. With SSE you open one HTTP stream and the server pushes a notification the instant it happens.

That is the core reason SSE exists. For one way updates it removes the waste of polling without taking on the full weight of WebSockets.

---

## 3. How SSE Works

The flow is straightforward once you see the pieces, and it maps almost directly onto normal HTTP.

The client creates an EventSource pointed at a URL. The browser sends an ordinary HTTP GET request to that URL, but includes an Accept header saying it wants text/event-stream.

The server responds with the content type text/event-stream and then does the one unusual thing: it does not end the response. It keeps the connection open and writes events into the body as they occur, flushing each one immediately.

![One GET request opens the stream, then the server pushes many events down it](../images/server-sent-events/1785278430471-564323623.png)

1. The client opens an EventSource to a URL
2. The browser sends a GET request that accepts text/event-stream
3. The server replies with that content type and keeps the response open
4. Whenever there is news, the server writes an event into the stream and flushes it
5. The browser parses each event and fires a message callback in your code
6. If the connection drops, the browser automatically reconnects

From the developer point of view this is beautifully simple. The server just writes lines of text, and the browser turns each block of lines into an event. There is no binary framing to manage and no handshake to negotiate beyond a normal HTTP response.

This simplicity is the whole appeal. You get real server push while still thinking in terms of a plain HTTP request and response.

One detail worth noting: an SSE response has no Content-Length, because the server does not know in advance how much it will send. The connection stays open with the body growing over time, which is unusual for HTTP but perfectly valid.

That immediate flush after each event is the whole trick. Normally a server builds a full response and sends it once. With SSE it sends a little, flushes, waits, and sends more, keeping the pipe open the entire time.

---

## 4. The Event Stream Format

SSE events are plain text sent in a specific but very simple format. Each event is a small group of lines, and a blank line marks the end of one event.

**text**

```text
event: price
id: 42
data: {"symbol":"ACME","price":101}

```

There are only a handful of fields, and you rarely need all of them at once.

- data: the actual payload, the only required field, and it may span multiple lines
- event: an optional event name, so the client can listen for specific types
- id: an optional identifier used to resume the stream after a reconnect
- retry: how many milliseconds the browser should wait before reconnecting

A line that begins with a colon is a comment and is ignored by the browser. Servers use this as a cheap heartbeat, sending a comment line every so often to keep the connection and any intermediate proxies from timing out.

**text**

```text
: this is a heartbeat comment, ignored by the client

```

If you send several data lines in one event, the browser joins them with newlines, so you can stream a multi line message naturally. In practice most applications simply put a single JSON string in one data field and parse it on the client.

Because the format is readable text, you can literally watch a live SSE stream from the terminal with a curl command. That makes SSE far easier to debug than a binary WebSocket frame, which you cannot just read with your eyes.

> **Why text and not binary**
> 
> SSE was designed for human readable, text based streaming over HTTP. That choice keeps it simple and debuggable, but it is also why binary data does not fit SSE well.

Here is what a short slice of a real stream looks like on the wire, with a named event, an id, and a couple of default messages:

**text**

```text
event: price
id: 100
data: {"symbol":"ACME","price":101}

data: {"log":"build started"}

data: {"log":"tests passed"}

```

The id field is what makes resumption possible, so if you care about not missing events across a drop, give every event a stable, increasing id. If you do not need that, you can leave it out entirely.

---

## 5. Client Code: The EventSource API

The browser gives you the EventSource API, and it is refreshingly small. You point it at a URL, then listen for events.

**javascript**

```javascript
const es = new EventSource('/events');

// default messages (events with no explicit name)
es.onmessage = (e) => render(JSON.parse(e.data));

// a named event type
es.addEventListener('price', (e) => updatePrice(JSON.parse(e.data)));

es.onerror = () => {
  // no code needed here: the browser reconnects automatically
};
```

That is essentially the entire client. You listen for the default message event, optionally listen for named events, and you do not write any reconnection logic because the browser handles it.

One important constraint: an EventSource always uses GET and cannot send a request body. If the client needs to pass data to start the stream, it goes in the URL as query parameters, or in a separate normal request beforehand. This is a direct consequence of SSE being one way.

Named events are a nice touch. By setting the event field on the server, you can route different kinds of updates to different handlers on the client, for example a price event and a trade event on the same stream.

> **Always close the stream**
> 
> Call es.close() when the component unmounts or the user navigates away. If you forget, the connection stays open and the browser keeps reconnecting in the background, quietly wasting resources.

An EventSource also exposes a readyState you can inspect, which is CONNECTING, OPEN, or CLOSED, useful for showing a connection indicator in the interface.

There is one sharp edge that surprises people: the EventSource API cannot set custom request headers, so you cannot attach an Authorization header. Authentication has to ride on cookies, a query parameter, or a small fetch based polyfill that supports headers. This trips up teams expecting to send a bearer token the usual way.

> **Cross origin streams**
> 
> For a stream on another origin, the server must send the right CORS headers, and you pass withCredentials to the EventSource if the stream needs to include cookies.

---

## 6. Server Code: Streaming Events

The server side is where the real work lives, and it comes down to three things: set the right headers, keep the response open, and write events as they happen.

**javascript**

```javascript
app.get('/events', (req, res) => {
  res.setHeader('Content-Type', 'text/event-stream');
  res.setHeader('Cache-Control', 'no-cache');
  res.setHeader('Connection', 'keep-alive');

  const send = (payload) => res.write(`data: ${JSON.stringify(payload)}\n\n`);

  const subscription = priceFeed.subscribe(send);
  req.on('close', () => subscription.unsubscribe());
});
```

The Content-Type header is what tells the browser this is an event stream rather than a normal response. Cache-Control no-cache stops proxies from caching the stream, and keep-alive asks to hold the connection open.

The key line is the res.write call. Each event is the data field followed by two newlines, and that double newline is what marks the end of one event. Notice the response is never ended, it simply keeps being written to.

Equally important is the close handler. When the client disconnects, whether by navigating away or losing the network, you must clean up the subscription. If you skip this, you slowly leak subscriptions and memory as clients come and go.

There is one subtle trap on the server side. Many frameworks and proxies buffer responses by default, waiting to send until they have a chunk of data. That buffering breaks streaming, because events pile up instead of flushing immediately, so you often need to disable compression and buffering on the SSE route.

> **Flush, do not buffer**
> 
> If your events arrive at the client in bursts instead of one at a time, buffering is almost always the cause. Disable response compression and any proxy buffering on the SSE endpoint.

When you need named events and ids for resumption, you write a few more fields into each event, like this:

**javascript**

```javascript
function send(res, { id, event, data }) {
  if (id) res.write(`id: ${id}\n`);
  if (event) res.write(`event: ${event}\n`);
  res.write(`data: ${JSON.stringify(data)}\n\n`);
}
```

One environment to watch is serverless. Many serverless platforms cap how long a single request may run, which conflicts with a stream meant to stay open for a long time. There you either raise the limit, use a streaming friendly runtime, or reach for a managed real time service.

For most traditional servers though, none of this is exotic. Any long running Node, Java, Go, or Python server can hold thousands of SSE streams comfortably, as long as it is not blocking a whole thread per connection.

---

## 7. Automatic Reconnection and Last-Event-ID

This is one of the best parts of SSE, and it is something WebSockets make you build entirely by hand.

If the connection drops, the browser automatically reconnects after a short delay. The server can even tune that delay with the retry field in the stream. You write zero code for this behavior.

Better still, SSE has a built in way to avoid missing events across a reconnect. If the server attaches an id to each event, the browser remembers the last id it received. When it reconnects, it automatically sends that value back in a header called Last-Event-ID.

![On reconnect the browser sends Last-Event-ID so the server resumes with no gaps](../images/server-sent-events/1785278432105-51259062.png)

The server can read that header and resume the stream from just after that id, so no events are lost in the gap. This is the same cursor idea used in long polling, except here the browser tracks and sends the cursor for you automatically.

It is worth being precise about the guarantee. Resuming only works if your server actually keeps recent events around to replay. If it does not, the client simply continues from the newest event and may miss whatever happened during the disconnect.

> **The replay requirement**
> 
> Last-Event-ID gives you gap free reconnection only if the server can look up and resend events after a given id. Store a short buffer of recent events, or accept that some may be missed on reconnect.

The retry field is simply a number of milliseconds sent in the stream, and the browser uses it as the base reconnect delay:

**text**

```text
retry: 5000
data: {"status":"ok"}

```

In practice you rarely tune retry by hand. The browser default of a few seconds is fine, and you set it only when you want faster recovery or want to back clients off during an outage.

---

## 8. A Real Example: Streaming an LLM Response

The most relatable modern use of SSE is an AI chat. When you ask ChatGPT or a similar assistant a question, the answer does not appear all at once. It streams in, token by token. That streaming is almost always SSE.

The reason is that it is a perfect fit. The model generates tokens one at a time on the server, and each token should reach the browser the instant it is produced. During that time the client is not sending anything back, it is only receiving. That is textbook one way streaming.

![An LLM answer streamed token by token to the browser over SSE](../images/server-sent-events/1785278433680-51179119.png)

1. You send your prompt as a normal request
2. The server starts the model and opens an SSE stream in the response
3. As each token is generated, the server writes it as a data event and flushes
4. The browser appends each token to the answer as it arrives
5. When the model finishes, the server sends a final done event and closes the stream

This is why AI responses feel alive instead of freezing for several seconds and then dumping a wall of text. SSE turns a slow generation into a smooth, incremental experience, and it does so with nothing more than an HTTP request that streams its body.

It also shows why SSE beat WebSockets here. The browser only needs to receive tokens, the prompt was already sent in the initial request, so a full two way channel would be unnecessary complexity.

This is not a niche trick. The streaming responses from major AI APIs, including the OpenAI API when you turn on its streaming option, are delivered as SSE, so the pattern you would draw in an interview is exactly how production AI products work today.

It also explains a detail you may have noticed: a streamed AI answer cannot take your input mid sentence. That is SSE being one way. To interrupt, the client sends a separate request, which fits the SSE plus POST pattern described next.

---

## 9. SSE vs Long Polling vs WebSockets

SSE sits neatly between long polling and WebSockets. Laying all three side by side makes the choice clear.

| Aspect | Long polling | SSE | WebSockets |
|---|---|---|---|
| Direction | Client to server, held | Server to client only | Two way |
| Connection | Reopened each response | One long lived HTTP | One persistent |
| Protocol | Plain HTTP | Plain HTTP, event stream | ws or wss |
| Auto reconnect | You build it | Built in, Last-Event-ID | You build it |
| Data type | Text | Text only | Text and binary |
| Best for | Simple near real time | Live one way feeds | Chat, games, two way |

The short version: long polling is the universal fallback that works everywhere, SSE is the clean choice for one way streams, and WebSockets are for true two way communication.

Notice that SSE and WebSockets are not really competitors. They solve different shapes of problem. Many real systems even use both, SSE for server to client feeds and WebSockets for interactive features.

There is a common hybrid worth knowing. The client receives updates over SSE, and whenever it needs to send something, it makes a normal POST request. This gives a two way feel while keeping the streaming half simple, and it sidesteps WebSocket scaling complexity when writes are infrequent.

So the honest framing is that SSE and WebSockets overlap only a little. SSE owns one way streaming, WebSockets own two way interaction, and long polling is the fallback when neither can run.

---

## 10. When to Use SSE

SSE is the right tool whenever data flows one way, from the server to the client, and you value simplicity and easy operations.

- Live feeds: stock prices, sports scores, breaking news
- Notifications: a bell that updates the moment something happens
- Streaming AI or LLM answers, token by token
- Live logs and progress: build output, deployment status, long job progress bars
- Dashboards that only display data and never send commands back

It is the wrong tool when the client needs to send data frequently over the same channel. A chat app, a multiplayer game, or a collaborative editor all need two way traffic, which is exactly what WebSockets provide.

It is also overkill when updates are rare. If something changes only a few times an hour, a simple periodic poll is easier to build and operate than holding a connection open all day.

> A simple rule: if the client only listens, use SSE. The moment the client needs to talk back constantly, switch to WebSockets.

A quick gut check for an interview: say the direction of the data out loud. If you only ever say the server sends, SSE is your answer. If you catch yourself saying the client also sends, often, then it is WebSockets.

---

## 11. Limitations to Know

SSE is simple, but that simplicity comes with real limits you should understand before choosing it.

- One way only: the client cannot send over the same connection
- Text only: SSE carries UTF-8 text, not binary, so images or audio need encoding or another transport
- Connection limits on HTTP/1.1: a browser allows only about six connections per domain, and each SSE stream uses one
- Proxy buffering: some proxies buffer the response and break streaming until they are configured otherwise

The connection limit is a classic gotcha. If you open several SSE streams to the same domain over HTTP/1.1, you can exhaust the browser six connection budget and block other requests to that domain, including normal page loads.

The good news is that HTTP/2 largely removes this problem. It multiplexes many streams over a single connection, so dozens of SSE streams no longer eat into a tiny per domain budget. Serving over HTTP/2 is the usual fix, along with consolidating to a single stream where possible.

> **When SSE is the wrong choice**
> 
> If you need to stream binary data, or the client must send frequently, SSE fights you. WebSockets with binary frames and two way messaging are the better fit for those cases.

Two more real world quirks. Mobile browsers may throttle or close a stream when a tab goes to the background to save battery, so the client should reconnect gracefully when it returns. And some corporate proxies still buffer aggressively, which is another reason a periodic heartbeat comment helps keep the stream flowing.

None of these are dealbreakers, but they are the kind of detail that separates a design that works in a demo from one that works in production.

---

## 12. Scaling SSE

Like any persistent connection, SSE is stateful. Each connected client holds an open connection on one specific server, so scaling SSE looks a lot like scaling WebSockets, just simpler because the traffic is one way.

![A broker fans each event to every server, which streams to its own clients](../images/server-sent-events/1785278435320-336445372.png)

The two challenges are the same ones you meet with any long lived connection. First, a client is pinned to the server that holds its stream, so a naive load balancer that spreads requests around will break it, and you need sticky sessions or a connection aware balancer. Second, when an event happens on one server, clients connected to other servers also need to receive it.

- Pin clients with sticky sessions so a client stays on the server holding its stream
- Fan out through a broker: publish each event to Redis or Kafka, and every server writes it to its own open streams
- Watch connection counts and memory, since every stream is an open connection
- Use an event driven server so thousands of mostly idle streams cost very little

Because SSE is one way and rides on plain HTTP, it is often easier to place behind standard infrastructure like load balancers and even CDNs than a WebSocket, which needs upgrade support along the entire path.

The mental model is the same as before: a layer of stateless application servers, each holding many open streams, coordinated by a pub sub broker that fans every event out to all of them.

Two operational notes complete the picture. On deploy, restarting a server drops every stream it holds, so drain connections gracefully and lean on automatic reconnection to spread clients back across the fleet. And plan capacity around concurrent connections, not requests per second, because with SSE the connection count is the number that grows.

This is also why managed services exist. If you would rather not run and scale a fleet of connection holding servers, a hosted real time platform will hold the streams for you and expose a simpler publish API.

---

## 13. Security and Common Mistakes

SSE runs on ordinary HTTP, so it inherits the normal web security model, which is genuinely convenient.

- Serve over https so the entire stream is encrypted
- Authenticate with the usual cookies or a token, since it is just a normal GET request
- Authorize what each client may subscribe to, so a user only receives events meant for them
- Rate limit reconnections so a buggy or malicious client cannot hammer the server

Most mistakes with SSE come from forgetting that it is a long lived, easily buffered stream rather than a quick request.

- Forgetting to disable buffering or compression, so events never flush to the client
- Not cleaning up on client disconnect, which leaks subscriptions and memory over time
- Opening many streams over HTTP/1.1 and hitting the per domain connection limit
- Using SSE when the design actually needs two way communication
- Sending no periodic heartbeat, so idle proxies silently close the connection

> **The heartbeat habit**
> 
> Send a comment line every fifteen to thirty seconds. It costs almost nothing and keeps proxies and load balancers from killing an idle connection they think is dead.

A subtle security point follows from the client limitation mentioned earlier. Because EventSource cannot send an Authorization header, teams sometimes put a token in the URL, which can leak into logs and proxy caches. Prefer an httpOnly cookie, or a short lived one time token that is immediately exchanged, over a long lived token sitting in the query string.

For most apps the simplest safe setup is a normal session cookie over https, exactly like the rest of your API uses, which needs no special handling at all.

---

## 14. HLD Interview: How to Talk About This

When a design needs live, one way updates, reaching for SSE shows the interviewer that you know the simpler tool for the job instead of defaulting to WebSockets for everything.

**Justify the choice:** I use SSE when data flows only from the server, like a live feed or a streaming AI response, because it gives true server push over plain HTTP with far less complexity than WebSockets.

**Highlight reconnection:** SSE reconnects automatically, and with an event id and the Last-Event-ID header the browser resumes without missing events, which I get for free.

**Address scaling:** Connections are stateful, so I use sticky sessions and a Redis pub sub layer to fan events across servers, the same pattern as WebSockets but simpler because it is one way.

**Name the limits:** I mention it is one way and text only, and that I would switch to WebSockets the moment the client needs to send frequently or exchange binary data.

**Show range:** I note that SSE, long polling, and WebSockets form a spectrum, and picking the simplest one that meets the requirement is itself a signal of good judgement.
