# Web Workers and OffscreenCanvas

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/web-workers-and-offscreencanvas

Slicing work into small pieces keeps the main thread free between pieces. Some work is simply too big for that. Parsing a 40 MB file or filtering half a million rows or drawing a chart with a million points can take seconds on a phone. A **Web Worker** runs JavaScript on a separate thread so that work never sits in front of a tap. **OffscreenCanvas** goes one step further and lets that worker draw on a canvas in the page. The catch is that a worker cannot touch the DOM. It talks to the page only through messages.

![The main thread keeps taps and keys and scrolling and the DOM and small UI state. The worker thread parses a large CSV file and filters and sorts many rows and draws the chart. Messages carry the input and the result between them and an OffscreenCanvas is handed over once](../images/web-workers-and-offscreencanvas/overview.png)

*The page keeps the user. The worker takes the heavy lifting.*

This lesson explains how to start a worker and talk to it. It shows what a worker is allowed to use and the difference between copying and transferring data. It also shows how OffscreenCanvas moves drawing into a worker. You will read how a machine monitoring dashboard in Jamshedpur stopped freezing on every upload. A demo then runs a real second thread in Node.js and shows exactly what survives a message.

---

## 1. Understanding Workers

These words come up whenever work moves to another thread.

- **Web Worker:** A script that runs on its own thread with its own event loop and its own global scope.
- **Dedicated worker:** A worker owned by one page. This is the usual kind and the focus of this lesson.
- **postMessage:** The only way the page and the worker talk. Each side sends a message and the other side gets a message event.
- **Structured clone:** The algorithm that copies a message from one thread to the other.
- **Transfer:** Moving an object such as an ArrayBuffer to the other thread instead of copying it. The sender loses access.
- **OffscreenCanvas:** A canvas that is not tied to the DOM. A worker can draw on it and the result can appear in the page.

> 💡 **Think of It Like This**
> 
> Think about the office of a chartered accountant in March. The senior CA sits at the front desk. Clients walk in with questions all day and he answers each one within a minute.
> 
> Filing a large company's return takes six hours. If he did it himself every client would wait at the door. So he hands the file to an article assistant in the back room. The assistant never meets clients. He works only from the papers he is given and sends back a finished summary.
> 
> Usually the senior keeps the originals and hands over photocopies. For a huge bundle he hands over the original box and simply no longer has it on his desk. He has also given the assistant the remote for the screen in the waiting room. Now only the assistant can change what it shows.
> 
> **The senior CA is the main thread. The assistant is a worker. Photocopies are structured clones and handing over the box is a transfer. The remote for the waiting room screen is OffscreenCanvas.**

---

## 2. Starting a Worker and Talking to It

A worker is a separate script file. The page creates it and the two sides exchange messages.

```js
const worker = new Worker(new URL("./readings.worker.js", import.meta.url), { type: "module" });

worker.addEventListener("message", (event) => {
  if (event.data.type === "progress") showProgress(event.data.percent);
  if (event.data.type === "done") showSummary(event.data.summary);
});

fileInput.addEventListener("change", () => {
  worker.postMessage({ type: "parse", file: fileInput.files[0] });
});
```

Inside the worker the global object is `self` and there is no window or document.

```js
self.addEventListener("message", async (event) => {
  const text = await event.data.file.text();
  const lines = text.split("\n");
  const values = new Float32Array(lines.length);
  for (let i = 0; i < lines.length; i++) {
    values[i] = Number(lines[i].split(",")[1]);
    if (i % 100000 === 0) self.postMessage({ type: "progress", percent: Math.round((i * 100) / lines.length) });
  }
  self.postMessage({ type: "done", summary: summarise(values) });
});
```

The `new URL(..., import.meta.url)` pattern lets bundlers such as Vite and webpack find the worker file and build it. Call `worker.terminate()` when the page no longer needs it.

---

## 3. What a Worker Can and Cannot Do

A worker is a full JavaScript environment without the page attached to it.

| Available in a Worker | Not Available in a Worker |
|---|---|
| fetch and WebSocket | document and the DOM |
| IndexedDB and the Cache API | localStorage and sessionStorage |
| Timers and promises and crypto | window and alert |
| OffscreenCanvas and ImageBitmap | Direct access to page variables |

Two other kinds of worker exist. A **SharedWorker** is shared by every tab of the same origin. A **service worker** sits between the page and the network and gets its own lessons later in the course.

---

## 4. Copying and Transferring Data

Every message is copied unless you say otherwise. That is safe because the two threads never share an object. It is not free.

![Copying by structured clone leaves the main thread with its own data but the cost grows with size and the sender pays it. Transferring an ArrayBuffer leaves the main thread with an empty buffer of 0 bytes and costs almost nothing at any size](../images/web-workers-and-offscreencanvas/copy-transfer.png)

*Copy small things. Transfer big binary data.*

The copy is made on the sending thread when you call `postMessage`. Posting a huge array of objects can freeze the main thread just to send it. Binary data in an ArrayBuffer can be transferred instead.

```js
const readings = new Float32Array(1_728_000);
worker.postMessage({ type: "chart", buffer: readings.buffer }, [readings.buffer]);
console.log(readings.length);
```

After the transfer the last line prints 0. The memory now belongs to the worker. Structured clone also has limits on what it can copy.

- **Copied fine:** Plain objects and arrays and strings and numbers and Date and Map and Set and typed arrays and Blob and File.
- **Copied without behaviour:** Class instances arrive as plain objects. Their fields survive and their methods do not.
- **Not copied at all:** Functions and DOM nodes. Posting them throws a DataCloneError.

A **SharedArrayBuffer** lets both threads read and write the same memory with no copy at all. Browsers allow it only on cross origin isolated pages. That means sending the `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp` headers.

---

## 5. Drawing in a Worker With OffscreenCanvas

Charts and maps and image editors often spend most of their time drawing. OffscreenCanvas lets a worker do that drawing for a canvas that lives in the page.

![A canvas element in the page calls transferControlToOffscreen on the main thread. The result is sent to the worker in the transfer list. The worker draws with getContext 2d and the frames show up in the page canvas](../images/web-workers-and-offscreencanvas/offscreen.png)

*Hand the canvas over once and the worker draws from then on.*

```js
const offscreen = chartCanvas.transferControlToOffscreen();
worker.postMessage({ type: "canvas", canvas: offscreen }, [offscreen]);

let pendingZoom = null;
chartCanvas.addEventListener("wheel", (event) => {
  const first = pendingZoom === null;
  pendingZoom = nextZoom(event);
  if (first) requestAnimationFrame(() => {
    worker.postMessage({ type: "zoom", range: pendingZoom });
    pendingZoom = null;
  });
});
```

From then on the page cannot draw on that canvas or resize it directly. Send size changes to the worker and let it set the width and height. Check that `transferControlToOffscreen` exists before using it and keep a main thread drawing path as a fallback. A worker can also create its own `new OffscreenCanvas(width, height)` to resize images or build thumbnails with no canvas in the page at all.

> **Golden Rule**
> 
> A worker owns the heavy work and the page owns the user. Send small messages often and big data rarely. Transfer binary data instead of copying it.

---

## 6. When a Worker Is Worth It

A worker has real costs. Starting one means loading its script and setting up a new JavaScript environment with its own memory. Every message costs a copy on the way in and on the way out. Bugs that cross threads are harder to trace.

![If the work touches the DOM keep it on the main thread. If it takes under 50 ms on a mid range phone keep it on the main thread or slice it. If it takes longer and the data is small or transferable move it to a worker. If the data is large and not transferable reshape it into a typed array first](../images/web-workers-and-offscreencanvas/decide.png)

*A worker pays off for big work on data that is cheap to move.*

- **Good Fits for a Worker**: Parsing large JSON or CSV files. Search and filter over big lists. Image resizing and compression. Syntax highlighting and diffing. Drawing big charts with OffscreenCanvas.
- **Poor Fits for a Worker**: Anything that reads or writes the DOM. Tiny tasks where the message costs more than the work. Code that needs an answer in the same task. Work whose input is a huge graph of objects.

Create the worker once and reuse it for many jobs. Libraries such as Comlink wrap `postMessage` so a worker function can be called like an async function. They hide the plumbing. The copying cost stays.

---

## 7. A Real Story: The Vibration Chart That Froze the Plant Office

Jamshedpur grew around one of the oldest steel plants in India. Hundreds of small engineering units around the city make parts for trucks and tractors. A startup there fits vibration sensors on their lathes and presses and sells a web dashboard to watch machine health.

Founder Ritesh Mahato kept hearing the same complaint from plant managers. Uploading a day of readings froze the browser for several seconds and sometimes showed a page unresponsive dialog. Zooming into the chart felt sticky. Nobody could scroll the alerts list while the chart redrew.

Frontend developer Shweta Sinha recorded a trace on an office desktop that the plants actually used. A day at twenty readings a second came to about 1.7 million rows. Parsing them into an array of objects took about three seconds on the main thread. Every wheel event redrew all the points and cost about 120 ms.

> 💡 **Step by Step**
> 
> - She moved CSV parsing into a module worker. The page posted the File object and the worker read it and sent back progress messages.
> - She stored readings in one Float32Array instead of 1.7 million small objects. It used far less memory and could be transferred if needed.
> - She transferred control of the chart canvas to the worker with OffscreenCanvas. The readings never had to come back to the page.
> - She made the page send at most one zoom message per frame. Extra wheel events in the same frame only updated the pending range.
> - She kept a fallback for browsers without OffscreenCanvas. There the worker sent back a reduced set of points for the page to draw.

![Parsing a day of readings moved from about 3 s on the main thread to a worker with progress messages. Readings moved from an array of objects to one Float32Array kept in the worker. Chart drawing moved from about 120 ms per zoom on the main thread to OffscreenCanvas in the worker. Zoom messages went from one per wheel event to at most one per frame. The alerts list now scrolls smoothly during an upload](../images/web-workers-and-offscreencanvas/story.png)

*The work did not shrink. It moved to where the user cannot feel it.*

Parsing still took about as long as before. The difference was where it ran. The progress bar moved and the alerts list scrolled and supervisors could zoom while a new day was loading.

---

## 8. See Copying and Transferring in Code

Node.js has worker threads that copy messages with the same structured clone algorithm that browsers use. This demo starts a real worker from the same file. It sends 200,000 sensor readings twice. The first time they are copied and the second time they are transferred. Then it checks what survives a message.

The code needs Node.js 18 or newer and uses no packages.

```js
import { Worker, isMainThread, parentPort } from "node:worker_threads";

const READINGS = 200000;

function summarise(buffer) {
  const values = new Float32Array(buffer);
  let min = Infinity;
  let max = -Infinity;
  let sum = 0;
  let alarms = 0;
  for (const v of values) {
    if (v < min) min = v;
    if (v > max) max = v;
    if (v > 7.5) alarms++;
    sum += v;
  }
  return { count: values.length, min: min.toFixed(2), max: max.toFixed(2), avg: (sum / values.length).toFixed(2), alarms };
}

if (!isMainThread) {
  parentPort.on("message", ({ kind, payload }) => {
    if (kind === "summary") parentPort.postMessage(summarise(payload));
    if (kind === "inspect") {
      parentPort.postMessage({
        dateStillDate: payload.takenAt instanceof Date,
        mapStillMap: payload.machines instanceof Map,
        machineCount: payload.machines.size,
        sensorFields: Object.keys(payload.sensor).join(" and "),
        sensorHasMethod: typeof payload.sensor.isHot === "function",
      });
    }
  });
} else {
  class Sensor {
    constructor(id, limit) {
      this.id = id;
      this.limit = limit;
    }
    isHot(value) {
      return value > this.limit;
    }
  }

  const worker = new Worker(new URL(import.meta.url));
  const ask = (message, transfer = []) =>
    new Promise((resolve) => {
      worker.once("message", resolve);
      worker.postMessage(message, transfer);
    });

  const makeReadings = () => {
    const values = new Float32Array(READINGS);
    for (let i = 0; i < READINGS; i++) values[i] = 2 + ((i * 37) % 600) / 100;
    return values;
  };

  console.log(`1. Copy ${READINGS} readings to the worker`);
  const copied = makeReadings();
  const copyReply = await ask({ kind: "summary", payload: copied.buffer });
  console.log(`   worker summary ${JSON.stringify(copyReply)}`);
  console.log(`   main thread still has ${copied.buffer.byteLength} bytes and length ${copied.length}\n`);

  console.log(`2. Transfer the same readings instead`);
  const moved = makeReadings();
  const moveReply = await ask({ kind: "summary", payload: moved.buffer }, [moved.buffer]);
  console.log(`   worker summary ${JSON.stringify(moveReply)}`);
  console.log(`   main thread now has ${moved.buffer.byteLength} bytes and length ${moved.length}\n`);

  console.log("3. What survives the structured clone");
  const report = await ask({
    kind: "inspect",
    payload: { takenAt: new Date(Date.UTC(2026, 0, 5)), machines: new Map([["lathe-1", 4], ["press-2", 9]]), sensor: new Sensor("lathe-1", 7.5) },
  });
  for (const [key, value] of Object.entries(report)) console.log(`   ${key.padEnd(16)}${value}`);

  console.log("\n4. Things that cannot be cloned");
  for (const [label, payload] of [["a function", () => 1], ["an object holding a function", { onAlarm: () => 1 }]]) {
    try {
      worker.postMessage({ kind: "inspect", payload });
      console.log(`   ${label.padEnd(30)}sent`);
    } catch (error) {
      console.log(`   ${label.padEnd(30)}${error.name}`);
    }
  }

  await worker.terminate();
  console.log("\nworker terminated");
}
```

Save the file as worker_messages.mjs and run `node worker_messages.mjs` in a terminal.

```plaintext
1. Copy 200000 readings to the worker
   worker summary {"count":200000,"min":"2.00","max":"7.99","avg":"4.99","alarms":16333}
   main thread still has 800000 bytes and length 200000

2. Transfer the same readings instead
   worker summary {"count":200000,"min":"2.00","max":"7.99","avg":"4.99","alarms":16333}
   main thread now has 0 bytes and length 0

3. What survives the structured clone
   dateStillDate   true
   mapStillMap     true
   machineCount    2
   sensorFields    id and limit
   sensorHasMethod false

4. Things that cannot be cloned
   a function                    DataCloneError
   an object holding a function  DataCloneError

worker terminated
```

Here is what each part of the code does.

1. **summarise.** Runs inside the worker. It reads the buffer as a Float32Array and finds the minimum and maximum and average and the number of alarms.
2. **isMainThread check.** The same file acts as the worker when it is not the main thread.
3. **ask.** Posts one message with an optional transfer list and waits for the reply.
4. **Sensor.** A small class with a method. It shows what happens to class instances in a message.

Both runs give the worker identical numbers. After the copy the main thread still holds all 800,000 bytes. After the transfer it holds 0 bytes and the typed array has length 0. The Date and the Map arrive intact. The Sensor arrives with its id and limit but without isHot. Functions cannot be sent at all and throw a DataCloneError.

Try these changes yourself.

1. Read `moved[0]` after the transfer and see that it is undefined.
2. Add a Set of machine names to the inspect payload and check that it arrives as a Set.
3. Raise READINGS to 20,000,000 and compare how long the copy and the transfer take with `console.time`.

---

## 9. Common Mistakes

These mistakes cancel out the gain from moving work off the main thread.

- Sending a huge array of objects and paying a long copy on the main thread.
- Starting a new worker for every small job instead of reusing one.
- Moving tiny tasks to a worker where the messages cost more than the work.
- Expecting class methods to survive a message.
- Sending a zoom or scroll message on every event instead of once per frame.
- Using OffscreenCanvas without a fallback for browsers that lack it.

---

## 10. Interview Questions

These questions check whether you know when and how to use a worker.

| Question | Short Answer |
|---|---|
| Why can a worker not touch the DOM? | The DOM lives on the main thread and is not safe to change from two threads. Workers talk to the page through messages. |
| How is data sent to a worker? | With postMessage. It is copied by structured clone unless it is in the transfer list. |
| What happens to an ArrayBuffer after a transfer? | The sender's buffer is detached and has 0 bytes. The receiver owns the memory. |
| What cannot be cloned? | Functions and DOM nodes. Class instances lose their methods. |
| What does OffscreenCanvas do? | It lets a worker draw on a canvas whose frames appear in the page. |
| What does SharedArrayBuffer need? | A cross origin isolated page with the COOP and COEP headers. |
| When is a worker not worth it? | When the work touches the DOM or is tiny or needs a huge object graph copied. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A worker runs JavaScript on its own thread with no DOM.
- The page and the worker talk only through postMessage.
- Messages are copied by structured clone on the sending thread.
- Transfer ArrayBuffers to move big binary data at almost no cost.
- OffscreenCanvas lets a worker draw on a canvas in the page.
- Reuse one worker and keep messages small and infrequent.

The next lesson **Shadow DOM and Custom Elements** looks at how the browser lets you build your own HTML tags with styles that stay inside them.
