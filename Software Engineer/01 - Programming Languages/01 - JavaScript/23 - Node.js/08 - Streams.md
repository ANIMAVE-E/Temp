# Streams

*JavaScript › Node.js*

Source: https://algorithmxlr8.io/languages/javascript/module-23-nodejs/js-streams

File system read a whole file into memory in one single readFileSync call which works fine for small files but becomes wasteful once a file grows genuinely large.

A stream avoids that entirely by processing data in small chunks over time instead of loading an entire source into memory all at once.

![A stream processes a large source of data in small chunks over time](../images/js-streams/1789583971680-701354832.png)

*This avoids loading an entire source into memory all at once*

---

## 1. Readable And Writable Streams

A Readable stream produces data piece by piece while a Writable stream consumes data piece by piece and together they cover the two most fundamental stream directions.

![A Readable stream produces data while a Writable stream consumes it](../images/js-streams/1789583974056-429361880.png)

*Together these two directions form the foundation every other stream builds on*

```javascript
let { Readable, Writable } = require("stream");
console.log(typeof Readable);
console.log(typeof Writable);
```

---

## 2. Creating A Readable Stream From An Array

Readable.from turns an existing array or iterable into a working Readable stream which is a quick way to experiment with streams without needing a real file.

```javascript
let { Readable } = require("stream");
let stream = Readable.from(["chunk one", "chunk two", "chunk three"]);
stream.on("data", (chunk) => console.log(chunk));
```

---

## 3. Listening For The end Event

A Readable stream emits an end event once every chunk has been produced which signals that no further data events will fire on that stream.

```javascript
let { Readable } = require("stream");
let stream = Readable.from(["a", "b"]);
stream.on("data", (chunk) => console.log("chunk", chunk));
stream.on("end", () => console.log("stream finished"));
```

> 💡 **What Is A Stream?**
> 
> A stream is a Node abstraction for processing data in small chunks over time rather than loading an entire source into memory at once. A Readable stream produces chunks while a Writable stream consumes them.

---

## 4. Writing To A Writable Stream

Calling write pushes a chunk into a Writable stream and calling end signals that no further chunks are coming which lets the stream finish up cleanly.

```javascript
let { Writable } = require("stream");
let collected = [];
let writable = new Writable({
    write(chunk, encoding, callback) {
        collected.push(chunk.toString());
        callback();
    }
});
writable.write("hello");
writable.end("world", () => console.log(collected));
```

---

## 5. Piping A Readable Into A Writable

The pipe method connects a Readable stream directly to a Writable stream automatically forwarding every chunk without needing manual data and write event handling.

![pipe connects a Readable stream directly to a Writable stream](../images/js-streams/1789583975526-976382036.png)

*Every chunk forwards automatically without manual event handling*

```javascript
let { Readable, Writable } = require("stream");
let collected = [];
let readable = Readable.from(["one", "two", "three"]);
let writable = new Writable({
    write(chunk, encoding, callback) {
        collected.push(chunk.toString());
        callback();
    }
});
writable.on("finish", () => console.log(collected));
readable.pipe(writable);
```

---

## 6. Transform Streams

A Transform stream reads data in modifies it in some way and writes the modified result back out which makes it a stream that is both Readable and Writable at the same time.

```javascript
let { Readable, Transform } = require("stream");
let upper = new Transform({
    transform(chunk, encoding, callback) {
        callback(null, chunk.toString().toUpperCase());
    }
});
let readable = Readable.from(["hello"]);
upper.on("data", (chunk) => console.log(chunk.toString()));
readable.pipe(upper);
```

---

## 7. Backpressure

Backpressure automatically pauses a fast Readable stream whenever a slower Writable stream falls behind which prevents memory from piling up with data the Writable hasn't consumed yet.

![Backpressure pauses a fast Readable when a Writable falls behind](../images/js-streams/1789583976339-191691237.png)

*This keeps memory usage under control instead of letting unconsumed data pile up*

- write returns false when its internal buffer is full
- pipe automatically respects that signal by pausing the Readable
- The Readable resumes automatically once the Writable catches back up

> **Streams Power Many Core Node Features**
> 
> The fs module's file streams and the http module's request and response objects are both built directly on top of these exact same Readable and Writable stream classes.

---

## 8. An Analogy For Streams

A stream behaves like a conveyor belt moving items one at a time instead of dumping an entire truckload onto the floor all at once.

> 💡 **An Analogy For Streams**
> 
> A stream is like a conveyor belt moving items one at a time. Data flows steadily in small manageable pieces instead of an entire truckload getting dumped onto the floor all at once.

---

## 9. Common Mistakes

- Loading an entire large file into memory when a stream would work far better
- Forgetting to call end on a Writable stream leaving it waiting forever
- Ignoring backpressure by writing faster than a stream can actually consume
- Confusing a Transform stream's dual Readable and Writable nature

---

## 10. Key Takeaways

- A stream processes data in small chunks instead of loading everything into memory at once
- Readable streams produce data while Writable streams consume it
- pipe connects a Readable directly to a Writable automatically
- A Transform stream reads modifies and writes data back out at the same time
- Backpressure pauses a fast Readable stream whenever a Writable falls behind

