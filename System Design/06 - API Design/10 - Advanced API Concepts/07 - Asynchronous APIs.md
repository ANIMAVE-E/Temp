# Asynchronous APIs

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/asynchronous-apis

Some work takes far longer than a request should. A yearly report scans millions of rows and a partner bank takes two minutes to reply. Doing this inside the request leaves the client on an open connection until a load balancer cuts it off. An **asynchronous API** accepts the work and returns a job at once. The client follows the job until the result is ready.

![The API saves and queues a job and answers 202 with a Location. A worker updates progress while the app polls after Retry-After until a result link or an error](../images/asynchronous-apis/overview.png)

*Accept fast and let the client follow the job.*

This lesson covers when work should leave the request and the 202 pattern. You will design the job resource and its polling and cancelling. Then come duplicate jobs and workers and the outbox. A story from Baramati shows a retry button that tripled a GPU bill.

---

## 1. Understanding the Words

These terms come up on both sides of long work.

- **Asynchronous API:** One that replies at once while the work finishes later.
- **Job:** A resource that tracks one piece of long work. Google calls it a long running operation.
- **202 Accepted:** The status for a request taken for processing but not yet done.
- **Polling:** Reading the job again and again until it ends.
- **Retry-After:** A header saying how many seconds to wait before asking again.
- **Worker:** A separate process that takes jobs from a queue such as SQS or RabbitMQ.
- **Visibility timeout:** How long a taken message stays hidden from other workers.
- **Outbox:** A table written in the job's own transaction so its queue message is never lost.

> 💡 **Think of It Like This**
> 
> Think about a watch repair shop near the bus stand. The repairer does not keep you at the counter while he opens your watch. He hands you a numbered slip and says come back on Thursday.
> 
> You can call with the number and he may say the spring is coming from Pune so call on Saturday. You can take the watch back before he opens it. The same slip shown twice never starts a second repair. His helpers take slips from a hook and a slip a helper forgets at lunch goes back on it.
> 
> **The slip is the job and Thursday is Retry-After. Calling is polling and taking the watch back is cancel. The same slip is the idempotency key. The hook is the queue and the helpers are workers. A slip going back is the visibility timeout.**

---

## 2. When Work Should Leave the Request

Most endpoints should answer in well under a second. Some work never will.

| Sign | Example |
|---|---|
| More than a few seconds | A GST report for a full year |
| Heavy CPU or GPU work | Encoding video or stitching drone photos |
| A slow partner | A bank statement fetch of two minutes |
| A large output file | A 300 MB export |
| Must survive a deploy | Payroll for 4,000 staff |

Long requests also hit timeouts you do not control. An AWS load balancer drops a silent connection after 60 seconds and Cloudflare shows error 524 after 100. AWS API Gateway stops REST integrations at 29 seconds unless the quota is raised.

---

## 3. The 202 Accepted Pattern

This is the request reply pattern for long work. The client asks once and then follows a job.

```plaintext
POST /v1/maps HTTP/1.1
Content-Type: application/json
Idempotency-Key: map-s_1042-a

{ "survey": "s_1042" }

HTTP/1.1 202 Accepted
Location: /v1/jobs/job_81
Retry-After: 5
Content-Type: application/json

{ "id": "job_81", "status": "queued", "progress": 0,
  "links": { "self": "/v1/jobs/job_81", "cancel": "/v1/jobs/job_81/cancel" } }
```

Then the client reads the Location until the job ends.

```plaintext
GET /v1/jobs/job_81 HTTP/1.1

HTTP/1.1 200 OK
Retry-After: 8

{ "id": "job_81", "status": "running", "progress": 25 }

GET /v1/jobs/job_81 HTTP/1.1

HTTP/1.1 200 OK

{ "id": "job_81", "status": "succeeded", "progress": 100,
  "result": { "href": "/v1/results/job_81.tif", "expires_at": "2026-10-12T07:00:20Z" } }
```

- **202 promises little.** RFC 9110 says only that the request was accepted for processing.
- **The body repeats the job** so the client learns its id without a second call.
- **The finished job links to its result.** Some APIs answer with 303 See Other instead but fetch follows that silently and hides the job.

> **Golden Rule**
> 
> A poll of a failed job still returns 200 with status failed. Keep HTTP errors for problems with the poll itself such as an unknown job id.

---

## 4. Designing the Job Resource

A job is a normal resource with its own id and URL.

```json
{
  "id": "job_82",
  "type": "crop_map",
  "status": "failed",
  "progress": 43,
  "created_at": "2026-10-12T06:00:21Z",
  "started_at": "2026-10-12T06:00:22Z",
  "finished_at": "2026-10-12T06:00:28Z",
  "input": { "survey": "s_1043" },
  "result": null,
  "error": {
    "code": "PHOTOS_UNREADABLE",
    "message": "Flight 3 has 112 photos with no GPS tag",
    "retryable": false
  },
  "links": { "self": "/v1/jobs/job_82" }
}
```

| Field | Rule |
|---|---|
| status | queued or running or succeeded or failed or cancelled |
| progress | 0 to 100 and never goes down. Leave it out if you cannot measure it |
| created_at and finished_at | Show queue wait and run time |
| result | A link to the output and when it expires |
| error | A stable code and a message and whether trying again helps |

![Queued becomes running when a worker claims it. Running ends as succeeded with a result link or as failed or cancelled. A running job whose lease ran out goes back to queued](../images/asynchronous-apis/states.png)

*Three final states and none of them ever change.*

Google's Operation object is the same idea with a `done` flag and then a response or an error. Use one shape for every slow endpoint.

---

## 5. Telling the Client When to Poll

Polling too often wastes calls and too rarely feels slow. The server knows the work so it should say.

- **Send Retry-After on every unfinished job.** Base it on the work left so a long queue says 30 and a nearly done job says 2.
- **Clients obey it and stop at a deadline.** Without it they back off with jitter.
- **Make polls cheap.** Read by primary key or from a cache. An ETag turns an unchanged poll into a tiny 304.

The client can also pass a `callback_url` and get a webhook when the job ends.

- **Polling**: Works for every client including phones behind firewalls. It costs extra calls and learns the result up to one interval late.
- **Webhook Callback**: Arrives the moment the job ends. The client needs a public HTTPS endpoint and must verify signatures.

Offer both and treat the callback as a hint. Long polling and Server-Sent Events and WebSockets come in the next three lessons.

---

## 6. Cancelling and Expiring Jobs

A user who asked for the wrong report should be able to stop it.

| State | Server Action | Reply |
|---|---|---|
| queued | Marks it cancelled at once | 200 |
| running | Sets a flag the worker checks between chunks | 202 with cancel_requested |
| already ended | Nothing | 409 Conflict |

Use `POST /v1/jobs/{id}/cancel` because cancelling takes time while DELETE suggests the record vanishes.

Results cannot live forever. A storage lifecycle rule removes output files after 7 days and each poll hands out a presigned link valid for 15 minutes. Keep job rows for 30 days for support. Put `expires_at` in the job and answer 410 Gone for an expired result.

---

## 7. One Job per Request Even on Retries

Creating a job is a POST so a lost 202 makes the client send it again.

- **Idempotency-Key.** The same key and body return the same job with `Idempotent-Replayed: true`. The same key with another body gets 422.
- **One running job per survey.** Two officers may ask for the same map with different keys. A partial unique index refuses the second and the API returns the first.
- **A rerun of a failed job is a new job** linked by a field such as `retry_of`.

```sql
CREATE UNIQUE INDEX one_active_map_per_survey
  ON jobs (account_id, survey_id)
  WHERE status IN ('queued', 'running');

INSERT INTO jobs (id, account_id, survey_id, status)
VALUES ($1, $2, $3, 'queued')
ON CONFLICT (account_id, survey_id) WHERE status IN ('queued', 'running')
DO NOTHING
RETURNING id;
```

When the insert returns no row the API reads and returns the active job. Unlike the saved responses in the Idempotency lesson a replay here shows the job as it is now with fresh progress.

---

## 8. The Worker Side

Workers are separate processes that take jobs from a queue.

| Broker | How Work Is Taken | Fit for Long Jobs |
|---|---|---|
| Amazon SQS | Message hidden for the visibility timeout and deleted when done | Good with a heartbeat |
| RabbitMQ | Message acked when done or returned if the worker dies | Good |
| Kafka | Partition read in order with committed offsets | Weak since one slow job holds up a partition |

All three deliver at least once. A worker can finish a map and crash before deleting the message so the work must be safe to repeat.

- **Claim the row.** `UPDATE jobs SET status = 'running' WHERE id = $1 AND status = 'queued'` lets one worker win.
- **Name output by job id** so a second run overwrites it.
- **Heartbeat.** Keep extending the visibility timeout and the row lease. A dead worker stops beating and the job returns.
- **Cap attempts.** After three receives SQS moves the message to a dead letter queue. Mark the job failed then so nobody polls it forever.

![Without a heartbeat worker A holds a 5 minute timeout on a 12 minute map so worker B starts the same map. With a heartbeat A extends the timeout every minute and finishes alone](../images/asynchronous-apis/visibility.png)

*A timeout shorter than the job invites a second worker.*

> **Golden Rule**
> 
> Set the visibility timeout above the usual job time and extend it while the work runs.

---

## 9. The Outbox Pattern

The API must save the job row and publish a message. No single transaction covers both systems.

If the row commits and the send fails the job sits in queued forever. If the message goes first and the transaction rolls back a worker gets a job that does not exist.

With an outbox the API writes the job row and an outbox row in one transaction. A relay publishes unsent rows and marks them sent.

![One transaction writes the job row and the outbox row. A relay publishes unsent rows to the queue and marks them sent. The worker claims the job only while it is still queued](../images/asynchronous-apis/outbox.png)

*Both rows commit together or neither does.*

A relay crash before marking sends a message twice and the conditional claim makes that harmless. Small systems can skip the broker. Workers read the jobs table with `SELECT ... FOR UPDATE SKIP LOCKED` in PostgreSQL as pg-boss does.

---

## 10. Describing Event Driven APIs With AsyncAPI

OpenAPI describes requests and responses but not messages that flow through a broker.

**AsyncAPI** fills that gap. It lists servers and channels and their messages and whether your app sends or receives them over Kafka or AMQP or MQTT or WebSockets.

```plaintext
asyncapi: 3.0.0
info:
  title: Crop Map Jobs
  version: 1.0.0
servers:
  production:
    host: rabbit.internal:5672
    protocol: amqp
channels:
  mapJobFinished:
    address: map.jobs.finished
    messages:
      jobFinished:
        payload:
          type: object
          properties:
            job_id:
              type: string
            status:
              type: string
              enum: [succeeded, failed, cancelled]
operations:
  sendJobFinished:
    action: send
    channel:
      $ref: '#/channels/mapJobFinished'
```

Describe job events in AsyncAPI and keep the 202 and polling endpoints in OpenAPI.

---

## 11. A Real Story: The Retry Button That Tripled the GPU Bill

Baramati in Pune district sits among sugarcane fields and grape farms.

A startup there flies drones for sugar cooperatives and turns the photos into crop health maps. Founder Revati Nimbalkar is an agronomist and developer Kedar Jagtap built the API.

Field officers uploaded photos from a tablet and the API stitched them on a GPU machine inside the request.

In the October survey week one cooperative booked 2,800 plots and bigger ones took 4 to 15 minutes. The load balancer dropped silent connections at 60 seconds. Officers saw an error and tapped Retry and each tap started a fresh stitch. Maps averaged 2.9 runs and the week's GPU bill hit ₹48,600 against a plan of ₹16,800.

Kedar moved the work into jobs and the first week found two more gaps. A network blip left 37 jobs queued with no message behind them. Maps over five minutes outlived the visibility timeout and a second worker took them.

> 💡 **Step by Step**
> 
> - POST /v1/maps saved a job and answered 202 with Location and Retry-After in about 80 ms.
> - The tablet sent an Idempotency-Key and a unique index allowed one running job per survey.
> - Job rows and outbox rows committed together and a relay published every second.
> - Workers claimed rows with a conditional update and extended the visibility timeout each minute.
> - After three failed receives a message went to a dead letter queue and the job failed naming the flight to fly again.

![Officers get 202 in about 80 ms and each map runs once so the bill for 2,800 plots fell from ₹48,600 to ₹16,900. Heartbeats and the relay closed the other gaps](../images/asynchronous-apis/story.png)

*Jobs fixed the waiting and idempotency fixed the bill.*

The November round of 2,800 plots cost ₹16,900 and the tablet now shows a progress bar.

---

## 12. Build a Job API With a Worker in Node.js

This demo runs a crop map job API on node:http with an in process worker. A fake clock moves only when the client waits so every run prints the same lines.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";

const RESULT_TTL = 3600;
const surveys = {
  s_1042: { cost: 20 },
  s_1043: { cost: 16, broken: { at: 40, flight: 3, photos: 112 } },
  s_1044: { cost: 60 },
};

let now = 0;
let seq = 80;
let current = null;
const jobs = new Map();
const keys = new Map();
const queue = [];
const results = new Map();

const stamp = (t) => (t == null ? null : `t+${t}s`);
const isFinal = (job) => ["succeeded", "failed", "cancelled"].includes(job.status);
const progress = (job) => Math.floor((job.done * 100) / job.cost);

const view = (job) => ({
  id: job.id,
  status: job.status,
  progress: progress(job),
  created_at: stamp(job.created),
  finished_at: stamp(job.finished),
  ...(job.cancelRequested && !isFinal(job) ? { cancel_requested: true } : {}),
  result: job.status === "succeeded" ? { href: `/v1/results/${job.id}.tif`, expires_at: stamp(job.finished + RESULT_TTL) } : null,
  error: job.error ?? null,
});

const retryAfter = (job) => {
  if (job.status === "queued") return 5;
  if (job.cancelRequested) return 2;
  return Math.min(10, Math.max(2, Math.ceil((job.cost - job.done) / 2)));
};

const finish = (job, status) => {
  job.status = status;
  job.finished = now;
  current = null;
};

const step = () => {
  now += 1;
  while (!current && queue.length) {
    const job = jobs.get(queue.shift());
    if (job.status !== "queued") continue;
    job.status = "running";
    job.started = now;
    current = job;
  }
  if (current) {
    const job = current;
    const broken = surveys[job.survey].broken;
    if (job.cancelRequested) finish(job, "cancelled");
    else {
      job.done += 1;
      if (broken && progress(job) >= broken.at) {
        job.error = { code: "PHOTOS_UNREADABLE", message: `Flight ${broken.flight} has ${broken.photos} photos with no GPS tag`, retryable: false };
        finish(job, "failed");
      } else if (job.done === job.cost) {
        results.set(`${job.id}.tif`, now);
        finish(job, "succeeded");
      }
    }
  }
  for (const [file, at] of results) if (now - at >= RESULT_TTL) results.delete(file);
};

const advance = (seconds) => {
  for (let i = 0; i < seconds; i++) step();
};

const createJob = (key, raw) => {
  if (!key) return [400, {}, { error: { code: "KEY_REQUIRED", message: "Send an Idempotency-Key header" } }];
  const hash = createHash("sha256").update(raw).digest("hex");
  const seen = keys.get(key);
  if (seen && seen.hash !== hash) return [422, {}, { error: { code: "KEY_REUSED", message: "This key was used with a different body" } }];
  if (seen) {
    const job = jobs.get(seen.id);
    return [202, { location: `/v1/jobs/${job.id}`, "idempotent-replayed": "true" }, view(job)];
  }
  const { survey } = JSON.parse(raw);
  if (!surveys[survey]) return [404, {}, { error: { code: "SURVEY_NOT_FOUND", message: `No survey ${survey}` } }];
  const job = { id: `job_${++seq}`, survey, status: "queued", done: 0, cost: surveys[survey].cost, created: now };
  jobs.set(job.id, job);
  keys.set(key, { hash, id: job.id });
  queue.push(job.id);
  return [202, { location: `/v1/jobs/${job.id}`, "retry-after": String(retryAfter(job)) }, view(job)];
};

const route = (method, path, key, raw) => {
  if (method === "POST" && path === "/v1/maps") return createJob(key, raw);
  const read = path.match(/^\/v1\/jobs\/(job_\d+)$/);
  const cancel = path.match(/^\/v1\/jobs\/(job_\d+)\/cancel$/);
  const file = path.match(/^\/v1\/results\/((job_\d+)\.tif)$/);
  const job = jobs.get((read ?? cancel ?? file ?? [])[1]) ?? jobs.get(file?.[2]);
  if (!job) return [404, {}, { error: { code: "NOT_FOUND", message: "No such job" } }];
  if (method === "GET" && read) return [200, isFinal(job) ? {} : { "retry-after": String(retryAfter(job)) }, view(job)];
  if (method === "POST" && cancel) {
    if (isFinal(job)) return [409, {}, { error: { code: "JOB_FINISHED", message: `Job already ended as ${job.status}` } }];
    if (job.status === "queued") {
      finish(job, "cancelled");
      return [200, {}, view(job)];
    }
    job.cancelRequested = true;
    return [202, { "retry-after": String(retryAfter(job)) }, view(job)];
  }
  if (method === "GET" && file) {
    if (results.has(file[1])) return [200, {}, { file: file[1], bytes: 48211456 }];
    return [410, {}, { error: { code: "RESULT_EXPIRED", message: "Results are kept for one hour. Start a new job" } }];
  }
  return [405, {}, { error: { code: "METHOD_NOT_ALLOWED", message: "Not allowed" } }];
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const [status, headers, body] = route(req.method, req.url, req.headers["idempotency-key"], raw);
  res.writeHead(status, { "content-type": "application/json", ...headers });
  res.end(JSON.stringify(body));
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, { body, key } = {}) => {
  const headers = body ? { "content-type": "application/json", ...(key ? { "idempotency-key": key } : {}) } : {};
  const res = await fetch(base + path, { method, headers, body: body && JSON.stringify(body) });
  return { status: res.status, headers: res.headers, json: await res.json() };
};

const pad = (s) => `t=${now}s`.padEnd(8) + s;
const summary = (j) => `${j.status} ${j.progress}%`;

const start = async (survey, key) => {
  const r = await call("POST", "/v1/maps", { body: { survey }, key });
  console.log(pad(`POST /v1/maps ${survey} -> ${r.status} Location ${r.headers.get("location")} Retry-After ${r.headers.get("retry-after")}`));
  return r;
};

const follow = async (id, wait) => {
  for (;;) {
    advance(wait);
    const r = await call("GET", `/v1/jobs/${id}`);
    const next = r.headers.get("retry-after");
    console.log(pad(`GET /v1/jobs/${id} -> ${r.status} ${summary(r.json)}${next ? ` Retry-After ${next}` : ""}`));
    if (!next) return r.json;
    wait = Number(next);
  }
};

console.log("Part 1: start a map and lose the first reply");
const first = await start("s_1042", "map-s_1042-a");
const again = await call("POST", "/v1/maps", { body: { survey: "s_1042" }, key: "map-s_1042-a" });
console.log(pad(`POST again with the same key -> ${again.status} ${again.json.id} replayed ${again.headers.get("idempotent-replayed")}`));
const misuse = await call("POST", "/v1/maps", { body: { survey: "s_1043" }, key: "map-s_1042-a" });
console.log(pad(`POST same key for s_1043 -> ${misuse.status} ${misuse.json.error.code}`));
console.log(pad(`jobs created so far: ${jobs.size}`));
const done = await follow(first.json.id, Number(first.headers.get("retry-after")));
console.log(JSON.stringify(done, null, 2));
const file = await call("GET", done.result.href);
console.log(pad(`GET ${done.result.href} -> ${file.status} ${file.json.bytes} bytes`));

console.log("\nPart 2: a map that fails");
const bad = await start("s_1043", "map-s_1043-a");
const failed = await follow(bad.json.id, Number(bad.headers.get("retry-after")));
console.log(JSON.stringify(failed.error));

console.log("\nPart 3: cancel a big map");
const big = await start("s_1044", "map-s_1044-a");
advance(Number(big.headers.get("retry-after")));
const peek = await call("GET", `/v1/jobs/${big.json.id}`);
console.log(pad(`GET /v1/jobs/${big.json.id} -> ${peek.status} ${summary(peek.json)} Retry-After ${peek.headers.get("retry-after")}`));
const stop = await call("POST", `/v1/jobs/${big.json.id}/cancel`);
console.log(pad(`POST /v1/jobs/${big.json.id}/cancel -> ${stop.status} cancel_requested ${stop.json.cancel_requested} Retry-After ${stop.headers.get("retry-after")}`));
await follow(big.json.id, Number(stop.headers.get("retry-after")));
const late = await call("POST", `/v1/jobs/${first.json.id}/cancel`);
console.log(pad(`POST /v1/jobs/${first.json.id}/cancel -> ${late.status} ${late.json.error.message}`));

console.log("\nPart 4: an hour later");
advance(RESULT_TTL);
const gone = await call("GET", done.result.href);
console.log(pad(`GET ${done.result.href} -> ${gone.status} ${gone.json.error.code}`));
console.log(pad(`jobs created in total: ${jobs.size}`));

server.close();
```

Save the file as jobs_api.mjs and run `node jobs_api.mjs` in a terminal.

```plaintext
Part 1: start a map and lose the first reply
t=0s    POST /v1/maps s_1042 -> 202 Location /v1/jobs/job_81 Retry-After 5
t=0s    POST again with the same key -> 202 job_81 replayed true
t=0s    POST same key for s_1043 -> 422 KEY_REUSED
t=0s    jobs created so far: 1
t=5s    GET /v1/jobs/job_81 -> 200 running 25% Retry-After 8
t=13s   GET /v1/jobs/job_81 -> 200 running 65% Retry-After 4
t=17s   GET /v1/jobs/job_81 -> 200 running 85% Retry-After 2
t=19s   GET /v1/jobs/job_81 -> 200 running 95% Retry-After 2
t=21s   GET /v1/jobs/job_81 -> 200 succeeded 100%
{
  "id": "job_81",
  "status": "succeeded",
  "progress": 100,
  "created_at": "t+0s",
  "finished_at": "t+20s",
  "result": {
    "href": "/v1/results/job_81.tif",
    "expires_at": "t+3620s"
  },
  "error": null
}
t=21s   GET /v1/results/job_81.tif -> 200 48211456 bytes

Part 2: a map that fails
t=21s   POST /v1/maps s_1043 -> 202 Location /v1/jobs/job_82 Retry-After 5
t=26s   GET /v1/jobs/job_82 -> 200 running 31% Retry-After 6
t=32s   GET /v1/jobs/job_82 -> 200 failed 43%
{"code":"PHOTOS_UNREADABLE","message":"Flight 3 has 112 photos with no GPS tag","retryable":false}

Part 3: cancel a big map
t=32s   POST /v1/maps s_1044 -> 202 Location /v1/jobs/job_83 Retry-After 5
t=37s   GET /v1/jobs/job_83 -> 200 running 8% Retry-After 10
t=37s   POST /v1/jobs/job_83/cancel -> 202 cancel_requested true Retry-After 2
t=39s   GET /v1/jobs/job_83 -> 200 cancelled 8%
t=39s   POST /v1/jobs/job_81/cancel -> 409 Job already ended as succeeded

Part 4: an hour later
t=3639s GET /v1/results/job_81.tif -> 410 RESULT_EXPIRED
t=3639s jobs created in total: 3
```

Here is what each part of the code does.

1. **createJob.** Checks the key and a body hash and replays a known job or queues another.
2. **retryAfter.** Turns the work left into seconds between 2 and 10.
3. **step.** The worker. Each fake second it does one unit of work or honours a cancel flag and clears old results.
4. **route.** Answers cancel with 200 or 202 or 409 by state and expired files with 410.
5. **follow.** The client. It waits Retry-After seconds on the fake clock until a final state.

Notice that the lost reply and its retry made one job. The failed map came back with 200 and the reason inside.

Try these changes yourself.

1. Add a second worker and watch job_82 start while job_81 is still running.
2. Add a callback_url and POST to it when a job ends.
3. Answer the finished poll with 303 See Other to the result and see how fetch follows it.

---

## 13. Common Mistakes

Most first job APIs make these.

- Doing slow work in the request and raising timeouts to hide it.
- Answering a poll of a failed job with 500 so clients retry forever.
- Creating jobs without an Idempotency-Key.
- Writing the job row and the queue message as two separate steps.
- A visibility timeout shorter than the longest job with no heartbeat.
- Polling every second with no Retry-After and no deadline.

---

## 14. Interview Questions

Interviewers ask these about slow endpoints.

| Question | Short Answer |
|---|---|
| When should an endpoint be asynchronous? | When work takes over a few seconds or waits on slow partners. |
| What does 202 Accepted promise? | Only that the request was accepted. The job can still fail. |
| What goes in a job resource? | Id and status and progress and times plus a result link or error details. |
| How does a client know when to poll? | Retry-After on each unfinished job plus its own deadline. |
| How do you stop a retried POST from starting two jobs? | An Idempotency-Key backed by a unique index on active jobs. |
| What if a job outlives the visibility timeout? | Another worker runs it. Use a heartbeat and a conditional claim. |
| Why use an outbox? | The job row and queue message cannot commit atomically. An outbox row in the job's transaction can. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Slow or heavy or flaky work becomes a job.
- Answer 202 with a Location and the job in the body.
- A job holds status and progress and times and a result or an error.
- Retry-After paces polling and a callback can report sooner.
- Idempotency keys and a unique index stop duplicate jobs.
- Workers run at least once with heartbeats and dead letter queues and an outbox feeds them.

The next lesson **Long Polling** shows how a client can hold one request open and hear news the moment it happens.
