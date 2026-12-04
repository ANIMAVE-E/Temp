# Events

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-events

Events covered earlier in this course focused entirely on a browser reacting to clicks and keystrokes a person actually performed on a page.

Node's own event system works differently since it has no page or user interaction at all and instead relies on a built in EventEmitter class that any piece of code can trigger directly.

![EventEmitter lets code emit a named event that every attached listener reacts to](../images/js-events/1789583910777-474244733.png)

*This works without any page user interaction or DOM at all*

---

## 1. Creating An EventEmitter

Node's events module exports an EventEmitter class and creating a new instance gives a fresh object capable of both listening for and emitting its own named events.

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
console.log(typeof emitter.on);
console.log(typeof emitter.emit);
```

---

## 2. Listening With on And Triggering With emit

The on method registers a listener function under a given event name and emit later triggers that exact event running every listener attached under that same name.

![on registers a listener while emit triggers it](../images/js-events/1789583912756-712721447.png)

*Both methods work together as the two core pieces of EventEmitter*

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
emitter.on("greet", function () {
    console.log("hello there");
});
emitter.emit("greet");
```

---

## 3. Passing Data Along With An Event

Any extra arguments passed to emit after the event name flow directly into every listener function attached to that event.

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
emitter.on("greet", function (name) {
    console.log("hello", name);
});
emitter.emit("greet", "Maya");
```

> 💡 **What Is EventEmitter?**
> 
> EventEmitter is a built in Node class letting code register listeners for a named event and later trigger that event directly. Every listener attached under the same name runs each time the event fires.

---

## 4. Multiple Listeners On The Same Event

Several listeners can attach to the exact same event name and every single one of them runs in the order it was registered whenever that event fires.

![Several listeners can attach to the exact same event name](../images/js-events/1789583913569-737255866.png)

*Every one of them runs in registration order whenever the event fires*

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
emitter.on("tick", () => console.log("listener one"));
emitter.on("tick", () => console.log("listener two"));
emitter.emit("tick");
```

---

## 5. Listening Only Once With once

The once method registers a listener that automatically removes itself right after it runs a single time so a later emit of that same event no longer triggers it.

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
emitter.once("start", () => console.log("this only logs once"));
emitter.emit("start");
emitter.emit("start");
```

---

## 6. Removing A Listener

removeListener detaches a previously registered function so it no longer runs on a later emit which matters for cleaning up listeners a script no longer needs.

```javascript
let EventEmitter = require("events");
let emitter = new EventEmitter();
function onTick() {
    console.log("ticked");
}
emitter.on("tick", onTick);
emitter.removeListener("tick", onTick);
emitter.emit("tick");
console.log("nothing logged above since the listener was removed");
```

---

## 7. EventEmitter Versus DOM Events

DOM events fire naturally from a person clicking or typing on a page while EventEmitter events only ever fire when code somewhere explicitly calls emit itself.

![DOM events fire from real user interaction while EventEmitter fires from code calling emit](../images/js-events/1789583914653-874131779.png)

*These remain two entirely separate systems serving two very different environments*

| System | What Triggers It |
|---|---|
| DOM events | user interaction with a page |
| EventEmitter | code explicitly calling emit |

> **Many Node Built Ins Extend EventEmitter**
> 
> Streams servers and several other core Node classes all extend EventEmitter internally which is exactly why they already come with familiar on and emit style methods.

---

## 8. An Analogy For EventEmitter

EventEmitter behaves like a radio station broadcasting on a named channel where every listener tuned to that exact channel hears the broadcast the moment it goes out.

> 💡 **An Analogy For EventEmitter**
> 
> EventEmitter is like a radio station broadcasting on a named channel. Every listener tuned to that exact channel hears the broadcast the moment emit sends it out and nothing broadcasts until emit is actually called.

---

## 9. Common Mistakes

- Confusing Node's EventEmitter with the DOM addEventListener system from earlier modules
- Forgetting once only fires a listener a single time before removing it
- Calling emit before any listener has actually been registered for that event
- Losing the original function reference needed later for removeListener

---

## 10. Key Takeaways

- EventEmitter lets code register listeners and trigger named events directly
- on registers a listener while emit triggers every listener attached to that name
- once automatically removes its listener after it runs a single time
- removeListener detaches a previously registered listener function
- Many core Node classes like streams already extend EventEmitter internally

