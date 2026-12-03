# Working with Blobs and Streams

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/working-with-blobs-and-streams

Most API replies need nothing more than `await res.json()`. Then a user picks a 12 MB photo or asks for a year of invoices or watches an AI reply appear word by word. Now the data is too big to hold or too slow to wait on. The browser gives you two tools. A **Blob** is a sealed block of bytes that is already here. A **stream** is bytes that are still arriving and that you handle piece by piece.

![A Blob has all its bytes and a fixed size and can be read many times. A stream arrives piece by piece and is read once](../images/working-with-blobs-and-streams/overview.png)

*Bytes you already have and bytes still on the way.*

This lesson covers reading and previewing and downloading files with blobs. Then it reads replies chunk by chunk for progress bars and live rows and AI chat. Uploads and a table for choosing the right tool follow. A coal transport portal in Dhanbad shows why it matters and a demo cuts a stream in the worst places.

---

## 1. Understanding Blobs and Streams

These words appear in every file and stream API.

- **Blob:** Bytes that cannot change plus a size and a MIME type.
- **File:** A Blob with a name and a last modified date. A file input gives you these.
- **ArrayBuffer:** Raw bytes in page memory that you read through a typed array.
- **ReadableStream:** A source you read one chunk at a time and only once.
- **Chunk:** One piece of a stream. You never choose where it ends.
- **NDJSON:** One JSON object on each line so every line parses alone.
- **Backpressure:** A slow reader making the source slow down.

> 💡 **Think of It Like This**
> 
> Think about water at home in a small town. A sealed 20 litre can from the shop has its size printed on it and nobody can change what is inside. A label with a name and date tells one can from another.
> 
> The tap fed by the overhead tank works differently. You fill one bucket and use it before you fill the next. You never need a room big enough for the whole tank.
> 
> When the tank is full its float valve shuts and the pump stops by itself.
> 
> **The can is a Blob and the label makes it a File. The tap is a ReadableStream and each bucket is a chunk. The float valve is backpressure.**

---

## 2. Blobs and Files

A Blob never changes. Every method gives you a copy or a new view.

```js
const report = new Blob(["trip,tons\n7101,18.4\n"], { type: "text/csv" });

const text = await report.text();
const bytes = new Uint8Array(await report.arrayBuffer());
const firstKb = report.slice(0, 1024);
const pieces = report.stream();
```

| Method | Gives You | Use It When |
|---|---|---|
| text() | A promise for a string | Reading a small text file |
| arrayBuffer() | A promise for raw bytes | Hashing a file or checking its first bytes |
| slice(start, end) | A new Blob with no copying | Cutting a file into parts |
| stream() | A ReadableStream | Reading a big file without loading it all |

The first two pull everything into memory and the last two do not. Browsers can keep large blobs outside the JavaScript heap and a File from an input stays on disk until you read it.

---

## 3. Blob URLs and Data URLs

An image tag or a link needs a URL and a Blob is not one. Three tools bridge that gap.

| Tool | What You Get | Cost | Use It For |
|---|---|---|---|
| URL.createObjectURL | A short blob: link to the bytes | No copy. Bytes stay alive until revoked | Previews and downloads |
| Data URL | The bytes as base64 inside one string | A third bigger and held as text | Tiny icons |
| FileReader | The same results through old events | More code for no gain | Old code only |

Each `createObjectURL` call keeps its Blob alive until you call `revokeObjectURL` or the page closes. A single page app rarely closes so forgotten URLs pile up. This hurts most with blobs built in memory such as fetched PDFs and resized photos.

Previewing a photo before upload needs no server. The cleanup runs when the file changes.

```js
function SlipPreview({ file }) {
  const [src, setSrc] = useState(null);
  useEffect(() => {
    const url = URL.createObjectURL(file);
    setSrc(url);
    return () => URL.revokeObjectURL(url);
  }, [file]);
  return src && <img src={src} alt={`Preview of ${file.name}`} />;
}
```

Downloading a generated CSV or PDF uses the same trick with an anchor.

```js
function saveFile(blob, name) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = name;
  document.body.append(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

const csv = rows.map((row) => row.map(quoteCell).join(",")).join("\r\n");
saveFile(new Blob(["\uFEFF", csv], { type: "text/csv;charset=utf-8" }), "trips-october.csv");
```

The `download` attribute sets the filename and the short delay lets the download start before the URL dies. The `\uFEFF` mark tells Excel the file is UTF-8 so ₹ stays readable. If the file already exists on the server skip all that. A plain link with `Content-Disposition: attachment` lets the browser write to disk and the bytes never touch your JavaScript.

---

## 4. Why res.json() Holds Everything

`res.json()` and `res.blob()` resolve only after the last byte lands. Until then the user sees nothing. Then parsing builds text and objects on top of the bytes.

![With res.json nothing shows until the end and memory peaks near 192 MB. With a reader rows show at once and memory stays near 0.4 MB](../images/working-with-blobs-and-streams/memory.png)

*One reply and two very different peaks by rough estimate.*

`res.body` is a ReadableStream that hands you each chunk as it lands. This is the streaming edge **Fetch API vs Axios** pointed to. Here it drives a download progress bar.

```js
async function download(url, onProgress, signal) {
  const res = await fetch(url, { signal });
  if (!res.ok) throw new Error(`Download failed with ${res.status}`);
  const total = Number(res.headers.get("Content-Length"));
  const reader = res.body.getReader();
  const chunks = [];
  let received = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    chunks.push(value);
    received += value.length;
    onProgress(received, total || null);
  }
  return new Blob(chunks, { type: res.headers.get("Content-Type") });
}
```

Two things can break that bar.

- A chunked reply has no `Content-Length` so show bytes received and a moving bar.
- With gzip or Brotli the header counts compressed bytes while the reader counts decompressed bytes. The bar passes 100 percent. Send the real size in a header of your own.

Notice that this code keeps every chunk. It buys progress and saves no memory.

> **Golden Rule**
> 
> A stream saves memory only when you let go of each chunk. Push every row into one array and you have rebuilt the buffer you wanted to avoid.

---

## 5. Rendering NDJSON Rows as They Arrive

A JSON array parses only at its closing bracket. NDJSON puts one object on each line so every line is useful the moment it lands.

![Bytes pass through TextDecoderStream and a line splitter into a reader loop that updates the screen. A busy reader pauses the network](../images/working-with-blobs-and-streams/pipeline.png)

*Bytes become text and text becomes lines and lines become rows.*

```js
function lineSplitter() {
  let tail = "";
  return new TransformStream({
    transform(text, controller) {
      const parts = (tail + text).split("\n");
      tail = parts.pop();
      for (const line of parts) controller.enqueue(line);
    },
  });
}

async function readRows(url, onRow, signal) {
  const res = await fetch(url, { signal });
  if (!res.ok) throw new Error(`Rows failed with ${res.status}`);
  const reader = res.body
    .pipeThrough(new TextDecoderStream())
    .pipeThrough(lineSplitter())
    .getReader();
  for (;;) {
    const { done, value } = await reader.read();
    if (done) throw new Error("Stream ended with no end row");
    const row = JSON.parse(value);
    if (row.end) return row;
    onRow(row);
  }
}
```

A chunk can end anywhere because the network knows nothing about lines or characters.

![A chunk can end inside a line or a rupee sign or on a newline or early. Careful code keeps a tail and a decoder and an end row](../images/working-with-blobs-and-streams/split.png)

*Small test files end on newlines by luck. Real traffic does not.*

`TextDecoderStream` holds the unfinished bytes of a character until the rest arrive. With a plain `TextDecoder` you get the same result by reusing one decoder and passing `{ stream: true }`. The `tail` does that job for lines.

A stream can also fail long after a 200 status. The error shows up at `reader.read()` so keep the rows you have and ask for rows after the last id. **Handling Slow and Flaky Networks** gave the retry numbers. The server's last line carries the row count so a cut stream cannot pass as a short list. Paint once per chunk or per frame and never once per row.

---

## 6. AI Replies, Cancelling and Backpressure

AI chat is the same pattern with smaller pieces. `EventSource` can only send GET so chat apps POST with fetch and read the reply themselves.

```js
const stop = new AbortController();
stopButton.onclick = () => stop.abort();

const res = await fetch("/api/chat", {
  method: "POST",
  body: JSON.stringify({ messages }),
  signal: stop.signal,
});
const reader = res.body
  .pipeThrough(new TextDecoderStream())
  .pipeThrough(lineSplitter())
  .getReader();

try {
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    if (value.startsWith("data: ")) appendToken(JSON.parse(value.slice(6)).text);
  }
} catch (err) {
  if (err.name !== "AbortError") showRetry();
}
```

When tokens arrive in one burst at the end suspect a buffering proxy. **Streaming SSR and Suspense** showed that trap on the server side.

Abort closes the connection and `reader.read()` rejects with an AbortError. Call it when the user taps Stop or leaves the screen. With enough rows in hand `reader.cancel()` ends the stream too.

Backpressure comes free. Every stream keeps a small queue. When your reader is busy the queue fills and the stream stops asking for more. On a fetch the browser stops reading the socket and TCP tells the server to wait. Your only job is to call `read()` when you are ready.

---

## 7. Sending Files to the Server

The simplest upload is a form. Do not set `Content-Type` by hand because the browser adds the boundary that separates the fields.

```js
const form = new FormData();
form.append("slip", file);
form.append("tripId", "7101");
await fetch("/api/slips", { method: "POST", body: form });
```

A fetch promise only tells you about the reply. It has no event for bytes leaving the phone. XMLHttpRequest still has one and that is where Axios gets its upload progress.

```js
function putWithProgress(url, file, onProgress, signal) {
  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();
    xhr.open("PUT", url);
    xhr.upload.onprogress = (e) => onProgress(e.loaded / e.total);
    xhr.onload = () => (xhr.status < 300 ? resolve() : reject(new Error(`Upload failed with ${xhr.status}`)));
    xhr.onerror = () => reject(new Error("Network error"));
    signal.addEventListener("abort", () => xhr.abort());
    xhr.send(file);
  });
}
```

Reaching 100 percent means the bytes left the phone. Wait for `onload` before you say Done.

Big files on weak links need parts. `slice` cuts the file without reading it.

```js
const PART = 5 * 1024 * 1024;

async function uploadInParts(file, session) {
  for (let start = session.confirmedBytes; start < file.size; start += PART) {
    await sendPart(session.id, start, file.slice(start, start + PART));
  }
}
```

A drop now loses one part and the server's confirmed count says where to resume. Small parts mean more requests and big parts lose more on a drop. A File does not survive a reload so the user must pick it again.

Big files should also skip your API server because it only copies bytes from one socket to another. A **presigned URL** is a short lived link signed by your API that allows one upload straight to storage.

![The browser gets a signed URL from your API and sends the bytes straight to storage. Then the API checks the file](../images/working-with-blobs-and-streams/direct-upload.png)

*Your API signs the upload and never sees the bytes.*

- **Through Your API**: Simple to build and fine for small files.
- **Straight to Storage**: Your server stays free. The bucket needs CORS rules and the URL is a secret to keep out of logs.

---

## 8. Choosing the Right Tool

Two questions decide most cases. How big is the data and how soon do you need the first byte?

| Question | Blob | ArrayBuffer | ReadableStream |
|---|---|---|---|
| What is it | Sealed bytes with a type | Raw bytes you can edit | Bytes arriving over time |
| Where it lives | Browser managed and maybe on disk | Page memory | Only the current chunk |
| Random access | Through slice | Any index | None |
| Read again | Yes | Yes | No. One reader only |
| Best for | Files and previews and uploads | Parsing and hashing and workers | Big or slow replies |

Each choice has a price.

- **Cheap phones:** A 3 GB phone can kill a tab holding a few hundred MB. A page of rows or a server total beats any stream.
- **Caching:** Query caches store finished results so a half read stream gives them nothing. A service worker must `clone()` the reply and the slower copy buffers its chunks.
- **Compressing on the client:** `CompressionStream` shrinks CSV and logs before upload. JPEG and PDF are already compressed so gzip only burns battery. Resize photos through a canvas instead.

---

## 9. A Real Story: The Trip Register That Killed the Tab

Dhanbad in Jharkhand is the coal capital of India. A local startup sells truck owners a portal where each weighbridge crossing becomes a trip row. Founder Kaushik Mahto tested it on office desktops. Most owners use ₹9,000 phones.

Then a fleet of 2,000 trucks joined. Its month end audit screen fetched 240,000 trips as one 38 MB JSON array. Owner Chandan Bauri saw a white screen and then the crash page. The Download CSV button built a data URL from the same rows and did nothing. At a railway siding clerk Rupam Dutta opened about 300 challan PDFs a shift. Each became a blob URL nobody revoked and the tab crashed by evening. Every 6 MB slip photo crawled through the API with no progress bar.

Frontend developer Debjani Mukherjee began by asking which screens truly needed every row.

> 💡 **Step by Step**
> 
> - Daily totals moved to a small summary call so the dashboard needed no rows.
> - The audit screen moved to NDJSON. It ran each owner's shortage rule on every row and kept only totals and flagged trips.
> - Her first version decoded each chunk alone. ₹ turned to garbage and parsing failed at chunk edges until a streaming decoder and a tail went in.
> - An end row exposed cut streams and a resume button continued from the last trip id.
> - The CSV became a signed link and PDF blob URLs were revoked when the viewer closed.
> - Photos shrank to 400 KB on the phone and went to storage through a presigned URL with an XHR progress bar.

![The audit screen opens in under a second and peak memory falls from 192 MB to 0.4 MB](../images/working-with-blobs-and-streams/story.png)

*The data stayed the same size. The phone stopped holding all of it.*

---

## 10. Cut a Stream in the Worst Places

This demo builds a ReadableStream from fixed chunks of trip rows. One cut lands inside a line and one lands inside a ₹ sign. You need Node.js 18 or newer and no packages.

```js
const ROWS = [
  { trip: 7101, truck: "JH10 4412", tons: 18.4, freight: "₹2,760" },
  { trip: 7102, truck: "JH10 8127", tons: 21.4, freight: "₹3,210" },
  { trip: 7103, truck: "JH02 3390", tons: 19.6, freight: "₹2,940" },
  { trip: 7104, truck: "JH10 5561", tons: 20.2, freight: "₹3,030" },
  { trip: 7105, truck: "JH02 7718", tons: 17.8, freight: "₹2,670" },
];

const encoder = new TextEncoder();
const lines = [...ROWS, { end: true, rows: ROWS.length }].map((row) => JSON.stringify(row));
const body = encoder.encode(lines.join("\n") + "\n");
const total = body.length;

const rupees = [...body.keys()].filter((i) => body[i] === 0xe2);
const CUTS = [90, rupees[2] + 1, 270];
const edges = [0, ...CUTS, total];
const chunks = edges.slice(1).map((end, i) => body.slice(edges[i], end));

function streamOf(parts, log = {}) {
  let next = 0;
  return new ReadableStream(
    {
      pull(controller) {
        if (next === parts.length) return controller.close();
        log.sent = next + 1;
        controller.enqueue(parts[next++]);
      },
      cancel() {
        log.cancelled = true;
      },
    },
    { highWaterMark: 0 },
  );
}

function decodeEachChunkAlone() {
  let good = 0;
  let broken = 0;
  let garbled = 0;
  for (const chunk of chunks) {
    const text = new TextDecoder().decode(chunk);
    garbled += text.split("�").length - 1;
    for (const line of text.split("\n").filter(Boolean)) {
      try {
        if (JSON.parse(line).trip) good++;
      } catch {
        broken++;
      }
    }
  }
  console.log(`rows ${good} of ${ROWS.length}, broken lines ${broken}, garbled characters ${garbled}`);
}

async function readWithProgress(stream) {
  const reader = stream.getReader();
  const decoder = new TextDecoder();
  let received = 0;
  let decoded = 0;
  let tail = "";
  let rows = 0;
  let peak = 0;
  for (let n = 1; ; n++) {
    const { done, value } = await reader.read();
    if (done) break;
    received += value.length;
    peak = Math.max(peak, value.length + encoder.encode(tail).length);
    const text = decoder.decode(value, { stream: true });
    decoded += encoder.encode(text).length;
    const parts = (tail + text).split("\n");
    tail = parts.pop();
    for (const line of parts) if (JSON.parse(line).trip) rows++;
    const percent = Math.round((received / total) * 100);
    console.log(`chunk ${n}: ${received} of ${total} bytes (${percent}%), rows ${rows}, tail ${encoder.encode(tail).length} bytes, decoder holds ${received - decoded}`);
  }
  return peak;
}

function lineSplitter() {
  let tail = "";
  return new TransformStream({
    transform(text, controller) {
      const parts = (tail + text).split("\n");
      tail = parts.pop();
      for (const line of parts) controller.enqueue(line);
    },
  });
}

async function readRows(stream) {
  const reader = stream.pipeThrough(new TextDecoderStream()).pipeThrough(lineSplitter()).getReader();
  const rows = [];
  let complete = false;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) return { rows, complete };
    const row = JSON.parse(value);
    if (row.end) complete = row.rows === rows.length;
    else rows.push(row);
  }
}

async function stopEarly() {
  const log = {};
  const reader = streamOf(chunks, log).getReader();
  await reader.read();
  await reader.read();
  await reader.cancel();
  console.log(`read 2 chunks and cancelled. Source made ${log.sent} of ${chunks.length}. Cancel reached it: ${log.cancelled}`);
}

const mb = (bytes) => `${(bytes / 1_000_000).toFixed(2)} MB`;

function monthModel({ rows, rowBytes, chunkBytes, keptRows, trucks }) {
  const bytes = rows * rowBytes;
  const text = bytes * 2;
  const objects = bytes * 2;
  const buffered = bytes + text + objects;
  const streamed = chunkBytes * 3 + rowBytes + keptRows * rowBytes * 2 + trucks * 64;
  console.log(`buffer all: bytes ${mb(bytes)} + text ${mb(text)} + objects ${mb(objects)} = ${mb(buffered)}`);
  console.log(`stream:     one chunk and its text + tail + ${keptRows} rows + totals = ${mb(streamed)}`);
  console.log(`about ${Math.round(buffered / streamed)} times less held at once`);
}

console.log(`${lines.length} lines in ${total} bytes, cut at ${CUTS.join(", ")} into ${chunks.length} chunks`);
console.log(`byte 90 is inside line 2. Byte ${CUTS[1]} is inside the third ₹ (e2 | 82 b9)`);

console.log("\nPart 1: decode each chunk alone");
decodeEachChunkAlone();

console.log("\nPart 2: getReader with one decoder and a tail");
const peak = await readWithProgress(streamOf(chunks));

console.log("\nPart 3: pipeThrough");
const full = await readRows(streamOf(chunks));
console.log(`rows ${full.rows.length}, complete: ${full.complete}, third freight ${full.rows[2].freight}`);

console.log("\nPart 4: connection dies after chunk 3");
const cut = await readRows(streamOf(chunks.slice(0, 3)));
console.log(`rows ${cut.rows.length}, complete: ${cut.complete}`);

console.log("\nPart 5: stop early");
await stopEarly();

console.log("\nPart 6: peak memory");
console.log(`this stream: buffering holds ${total} bytes and streaming held ${peak} at most`);
monthModel({ rows: 240000, rowBytes: 160, chunkBytes: 65536, keptRows: 200, trucks: 2000 });
```

Save it as trip_stream.mjs and run `node trip_stream.mjs` in a terminal.

```plaintext
6 lines in 357 bytes, cut at 90, 191, 270 into 4 chunks
byte 90 is inside line 2. Byte 191 is inside the third ₹ (e2 | 82 b9)

Part 1: decode each chunk alone
rows 2 of 5, broken lines 6, garbled characters 3

Part 2: getReader with one decoder and a tail
chunk 1: 90 of 357 bytes (25%), rows 1, tail 23 bytes, decoder holds 0
chunk 2: 191 of 357 bytes (54%), rows 2, tail 56 bytes, decoder holds 1
chunk 3: 270 of 357 bytes (76%), rows 4, tail 2 bytes, decoder holds 0
chunk 4: 357 of 357 bytes (100%), rows 5, tail 0 bytes, decoder holds 0

Part 3: pipeThrough
rows 5, complete: true, third freight ₹2,940

Part 4: connection dies after chunk 3
rows 4, complete: false

Part 5: stop early
read 2 chunks and cancelled. Source made 2 of 4. Cancel reached it: true

Part 6: peak memory
this stream: buffering holds 357 bytes and streaming held 135 at most
buffer all: bytes 38.40 MB + text 76.80 MB + objects 76.80 MB = 192.00 MB
stream:     one chunk and its text + tail + 200 rows + totals = 0.39 MB
about 494 times less held at once
```

Here is what each part of the code does.

1. **streamOf.** Builds the stream and makes a chunk only when a read asks for one.
2. **decodeEachChunkAlone.** The naive version from the story.
3. **readWithProgress.** One decoder and a tail with a progress line for each chunk.
4. **lineSplitter and readRows.** The same job as a pipeline with an end row check.
5. **monthModel.** Adds up what each approach holds at its peak. Text counts double because strings with ₹ use two bytes per character. It is a rough guide.

Part 1 finds 2 rows of 5 and turns one ₹ into three garbled characters. In Part 2 chunk 2 ends with the decoder holding 1 byte and the tail holding 56. Part 4 is the quiet failure with four good rows and no end row. In Part 5 the source made only the chunks that were read.

Try changing the second cut to `rupees[2] + 2` and watch the decoder hold 2 bytes.

---

## 11. Common Mistakes

These habits pass on small files and fail on real ones.

- Calling `createObjectURL` with no matching revoke.
- Decoding each chunk with a fresh decoder.
- Splitting on newlines and forgetting the tail.
- Trusting `Content-Length` on a compressed reply.
- Calling `res.json()` after taking a reader. A body reads once.
- Sending big files through your API server.

---

## 12. Interview Questions

These questions check whether you can handle big data on the client.

| Question | Short Answer |
|---|---|
| Why revoke a blob URL? | It keeps the bytes alive until you revoke it or the page closes. |
| Blob URL or data URL? | Blob URL unless the image is tiny. Data URLs are a third bigger. |
| How do you show download progress? | Read res.body with getReader and compare bytes with Content-Length. |
| What if a chunk cuts a line or a character? | A streaming decoder holds the character and a tail holds the line. |
| What is backpressure? | A slow reader pauses the source all the way back to the server. |
| How do you show upload progress? | XMLHttpRequest upload.onprogress because fetch has no such event. |
| Why use a presigned URL? | Big files go straight to storage and skip your API server. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Every `createObjectURL` needs a revoke.
- `res.json()` waits for everything and `res.body` gives you chunks.
- Streams save memory only if you drop what you have used.
- A chunk can end anywhere so keep a decoder and a tail and an end row.
- Abort to stop and let `read()` pace the source.
- Use XMLHttpRequest for upload progress and send big files straight to storage.

The next lesson **Cookies vs localStorage vs IndexedDB vs Cache API** moves from data in flight to data the browser keeps.
