# WebSockets

*JavaScript › Browser APIs*

Source: https://algorithmxlr8.io/languages/javascript/module-17-browser-apis/js-websockets

fetch earlier in this module opens a brand new connection for every single request and closes it once the response finishes arriving.

WebSocket takes a fundamentally different approach since it opens one connection that stays open letting both the browser and server send messages back and forth at any time without repeatedly reconnecting.

![A WebSocket connection stays open for ongoing two way messaging](../images/js-websockets/1789454237305-898848949.png)

*Both sides can send a message at any moment once it's open*

---

## 1. What A WebSocket Actually Is

A WebSocket is a persistent connection between a browser and a server that stays open allowing messages to flow in either direction at any time rather than only in response to a request.

> 💡 **What Is A WebSocket?**
> 
> A WebSocket is a persistent two way connection between a browser and a server. Unlike a typical request it stays open once established and lets either side send a message to the other at any moment without needing to open a new connection each time.

---

## 2. WebSocket Versus fetch

fetch fits a request and response pattern where the browser always initiates while WebSocket fits ongoing communication where the server can push a message to the browser at any moment without being asked first.

![fetch and WebSocket serve two genuinely different communication styles](../images/js-websockets/1789454238102-360608399.png)

*Choosing between them depends on whether communication is ongoing*

| Aspect | fetch | WebSocket |
|---|---|---|
| Connection lifetime | opens fresh for every single request | stays open for many messages |
| Who can initiate a message | only the browser through a new request | either side at any time |
| Typical use case | loading or sending data on demand | live chat or real time updates |

---

## 3. The Connection Lifecycle

A WebSocket connection moves through a clear sequence of events starting with open once the connection actually succeeds then any number of message events and finally close once either side ends it.

![open message and close mark a WebSocket's lifecycle](../images/js-websockets/1789454238703-46655857.png)

*Any number of message events can happen between open and close*

```javascript
// const socket = new WebSocket("wss://example.com/chat");
// socket.addEventListener("open", () => console.log("connection established"));
// socket.addEventListener("close", () => console.log("connection closed"));
console.log("open and close mark the beginning and end of a WebSocket connection's lifecycle");
```

---

## 4. Sending And Receiving Messages

socket.send transmits a message to the server while listening for the message event receives whatever the server sends back at any point after the connection opens.

![send and the message event handle both directions](../images/js-websockets/1789454239252-522978761.png)

*Either one can happen independently at any time once open*

```javascript
// socket.send(JSON.stringify({ type: "greeting", text: "hello" }));
// socket.addEventListener("message", (event) => console.log("received:", event.data));
console.log("send transmits a message while the message event receives one from the server");
```

---

## 5. Handling Errors And Disconnection

A WebSocket fires its own error event on a genuine connection failure and the close event's code and reason properties describe exactly why the connection actually ended.

```javascript
// socket.addEventListener("close", (event) => console.log("closed with code:", event.code, "reason:", event.reason));
console.log("the close event's code and reason describe exactly why a connection ended");
```

> **Real Applications Usually Need Reconnection Logic**
> 
> Since a WebSocket connection can drop unexpectedly a real application typically listens for close and attempts to reconnect automatically rather than leaving the user permanently disconnected.

---

## 6. A Practical Use Case

A live chat application is the classic example since messages need to arrive instantly in both directions without the browser having to repeatedly poll the server asking whether anything new has happened.

> 💡 **An Analogy For WebSockets**
> 
> A WebSocket is like keeping an open phone line connected for an entire conversation rather than hanging up and redialing before every single sentence. Either side can speak at any moment once that line is actually open.

---

## 7. Checking readyState Before Sending

A socket's readyState property reports its current connection state and checking it before calling send avoids trying to send a message on a connection that isn't actually open yet.

```javascript
function canSend(readyState) {
    return readyState === 1; // 1 means OPEN in the WebSocket readyState constants
}
console.log(canSend(0)); // false, still connecting
console.log(canSend(1)); // true, fully open
```

---

## 8. A Quick Reference Table

| Event Or Method | Purpose |
|---|---|
| new WebSocket(url) | opens a new persistent connection to a server |
| open | fires once the connection is successfully established |
| send | transmits a message to the server at any time |
| message | fires whenever the server sends a message back |
| close | fires once the connection ends for any reason |

---

## 9. Common Mistakes

- Calling send before the connection has actually finished opening
- Forgetting a WebSocket connection can drop unexpectedly without automatic reconnection
- Using WebSocket for simple one off requests that fetch would handle more simply
- Not parsing event.data when the server actually sends structured JSON data

---

## 10. Key Takeaways

- A WebSocket is a persistent connection allowing two way messaging at any time
- It fits ongoing real time communication better than fetch's request response pattern
- open message and close mark a WebSocket connection's full lifecycle
- send transmits a message while listening for message receives one
- Real applications typically need reconnection logic since a connection can drop unexpectedly

