# Loading, Error and Empty States

*System Design For Frontend Engineers › Client Side Data Fetching*

Source: https://algorithmxlr8.io/frontend-system-design/loading-error-and-empty-states

A screen that fetches data is never in just one state. First it has asked for nothing. Then it waits. Then the answer lands with a list or an empty list or a failure. Later a refresh runs while old data is still on screen. Each moment needs its own picture and its own next step. Skip that design and the app starts to lie. It says there are no results when the request failed. It shows a spinner and an error at once.

![An idle screen starts loading. The request returns items for success or no items for empty or a failure for error. A failed refresh after success leaves a stale list with a note](../images/loading-error-and-empty-states/overview.png)

*Every request ends in one clear state with its own picture.*

This lesson models every request state with one status field instead of loose flags. It covers what each state should draw and the different kinds of empty and the errors a user can act on. Partial failure and stale data come after that. A job app for factory workers in Dewas shows the cost of skipping this work. A demo then turns fake responses into one status object.

---

## 1. Understanding Request States

These words come up whenever a team designs what a data screen shows.

- **Idle:** Nothing has been asked yet. A search screen before typing is idle.
- **Loading:** The first request is running and nothing is on screen.
- **Refetching:** A new request runs while older data is on screen.
- **Success:** The request worked and returned items.
- **Empty:** The request worked and returned nothing. It is a success and never an error.
- **Error:** The request failed and no older data exists.
- **Stale:** Data on screen that may be out of date.
- **Partial failure:** One section failed while the rest worked.
- **Impossible state:** A mix of values that should never exist such as loading and failed at once.

> 💡 **Think of It Like This**
> 
> Think about the watchman at the gate of a housing society. Couriers leave parcels with him and he writes each one in a register. You walk down and ask if anything came for flat 402.
> 
> A good watchman gives one clear answer. Wait while I check the register. Nothing came today. Nothing from the shoe shop but a bank courier is here. The register is locked in the office until six. A careless watchman says nothing came in all four situations. You go back upstairs and stop waiting for an admit card that sits in the locked office.
> 
> **Checking the register is loading. Nothing today is empty. Nothing from one sender is filtered to nothing. The locked register is an error. This morning's answer repeated at night is stale. The careless watchman is a screen built from loose flags.**

---

## 2. Why Separate Flags Break

Most data screens grow one boolean at a time. A loading flag comes first. An error flag joins after a bug report. A list that starts as an empty array fills the gaps.

```js
const [isLoading, setIsLoading] = useState(false);
const [isError, setIsError] = useState(false);
const [jobs, setJobs] = useState([]);

async function load(query) {
  setIsLoading(true);
  try {
    setJobs(await fetchJobs(query));
  } catch {
    setIsError(true);
  }
  setIsLoading(false);
}
```

Three flags give eight combinations and only a few of them mean anything.

![Six flag combinations. Only isLoading and only jobs are fine. No flags with an empty list could be idle or empty or a hidden error. The other three draw an error over the empty message or a spinner with an error or an old error over fresh results](../images/loading-error-and-empty-states/flags.png)

*Two combinations are clear. The rest are guesses.*

Nothing stops two flags from being on together. In the snippet a retry turns loading on but never clears the old error. Each component then guesses which flag wins.

The fix is one value with a status field where each status carries only its own data. TypeScript calls this a **discriminated union**.

```typescript
type FetchError = "offline" | "server" | "signedOut" | "forbidden" | "notFound";

type JobsState =
  | { status: "idle" }
  | { status: "loading" }
  | { status: "success"; jobs: Job[]; refreshing: boolean; updatedAt: string; failed: string[] }
  | { status: "empty"; reason: "noMatch" | "nothingYet" | "filtered"; unfilteredTotal: number }
  | { status: "error"; error: FetchError }
  | { status: "stale"; jobs: Job[]; refreshing: boolean; updatedAt: string; error: FetchError };
```

A loading state cannot hold an error because its shape has no error field. A failed request cannot fall through to the empty message. Rendering becomes one switch with each status handled once.

```js
function JobsBody({ state, retry }) {
  switch (state.status) {
    case "idle":
      return <RecentSearches />;
    case "loading":
      return <JobListSkeleton cards={6} />;
    case "success":
      return <JobList jobs={state.jobs} dimmed={state.refreshing} failed={state.failed} />;
    case "empty":
      return <EmptyJobs reason={state.reason} total={state.unfilteredTotal} />;
    case "error":
      return <FetchErrorPanel kind={state.error} onRetry={retry} />;
    case "stale":
      return <JobList jobs={state.jobs} banner={<RefreshFailed at={state.updatedAt} onRetry={retry} />} />;
  }
}
```

TanStack Query splits things the same way. Its `status` says what you have and its `fetchStatus` says whether a request is running right now. The state machines lesson showed how to make the moves between statuses explicit.

> **Golden Rule**
> 
> Give every request one status field. If two booleans can both be on and that pair means nothing then the model is wrong.

---

## 3. Two Kinds of Loading

Loading is one word for two very different moments.

- **First Load**: Nothing is on screen yet. Show a skeleton in the shape of the content so nothing jumps when data lands.
- **Refetch**: Data is already on screen. Keep it there and show a thin bar or dim the list slightly. The user keeps reading.

TanStack Query keeps the last page visible during a key change with `placeholderData: keepPreviousData`. SWR has a `keepPreviousData` option for the same job.

Fast answers need care too. A spinner shown for 80 ms reads as a flicker. Wait about 200 ms before showing it and then keep it up for about 400 ms. The skeletons lesson covered these timings in detail.

---

## 4. Three Kinds of Empty

An empty list is a successful answer. The mistake is giving every empty list the same message.

| Kind | Example | What to Show | Next Step |
|---|---|---|---|
| Zero results | A search for crane finds nothing | Repeat the words searched | Suggest close terms |
| No data yet | A new worker opens My applications | What will appear here later | A button for the first action |
| Filtered to nothing | Night shift plus welder matches no job | The filters that removed everything | Clear filters with the count it brings back |

![With zero items and filters on the list is filtered to nothing and offers Clear filters. With no filters but a search it is zero results with other words suggested. Otherwise it is no data yet with the first step](../images/loading-error-and-empty-states/empty-kinds.png)

*Two questions tell the kinds of empty apart.*

If the response carries the total without filters the screen can say how many jobs one tap brings back. Keep the search text and filters visible so users see what they searched. An empty state always offers one next step.

---

## 5. Errors the User Can Act On

A useful error says what happened and what the user can do now. The kind of failure decides both.

| Failure | How to Spot It | What to Say | Action |
|---|---|---|---|
| Offline or timeout | fetch rejects or time runs out | You are offline | Try again and reload on reconnect |
| Server error | Status 500 to 599 | A problem on our side | Try again |
| Signed out | Status 401 | Your session has ended | Log in and return to the same page |
| Not allowed | Status 403 | This page is for employer accounts | A useful link or a way to ask for access |
| Not found | Status 404 | This job is closed or removed | Show similar jobs |
| Partial failure | A null section or GraphQL errors beside data | Only the failed part is marked | Retry inside that section |

A few rules turn that table into good screens.

- **Offer Retry only when it can work.** Network drops and 5xx errors often pass. A 401 or 403 or 404 fails the same way every time.
- **Turn bad statuses into errors.** `fetch` rejects only when no response arrives. A 503 still resolves so the client layer must check `res.ok`.
- **Write for people.** Use plain words with no stack trace or bare Error 503. Never blame the user for a server problem.
- **Keep their work.** Search text and filters and form input survive the failure.
- **Announce it.** Use a live region or `role="alert"` so screen readers hear it.

Render crashes belong to error boundaries which have their own lesson. Automatic retries and cancelling old requests come later in the lesson on deduplication and retry.

> **Golden Rule**
> 
> Never draw an empty state for a failed request. Nothing found and could not look are different answers.

---

## 6. Partial Failure and Stale Data

Real screens rarely fail all at once.

![A jobs screen with one status per section. The job list succeeds with 8 jobs. The salary card fails with its own Try again. The saved jobs count is stale and shows Updated 6:10 PM](../images/loading-error-and-empty-states/sections.png)

*Each section owns its status so one failure stays small.*

Give each independent section its own status so one failed widget shows a small error in its own box. A GraphQL response can carry `data` and `errors` together and the client must read both.

If a refresh fails while older data exists keep that data with a banner and the time it was fetched. Prices and stock levels need a strong warning because old values mislead. A 401 is the exception. It replaces the screen with a log in prompt because nothing can refresh until the user signs in.

---

## 7. A Real Story: The Jobs That Vanished at Shift Change

Dewas sits about 35 kilometres from Indore and has a large industrial area. A startup there runs a job app for factory workers. Plants post openings for machine operators and packers and welders. Most workers open the app on budget phones around six in the evening when the day shift ends.

Founder Tanmay Parmar kept hearing from plant HR teams that their openings got almost no applications. Workers said the app showed No jobs near you right now. Many stopped checking.

Frontend developer Kavya Solanki checked the logs. At shift change the jobs API returned 503 for about one request in five. The screen used three flags and a jobs array that started empty. A failed request turned loading off and left the array empty. So the empty message showed under a toast that vanished in three seconds.

The same flags broke other screens. Retry showed a spinner and an error together. An expired session showed Something went wrong on every retry and so did a WhatsApp link to a filled vacancy. A new worker opening My applications was told there were no jobs around him.

> 💡 **Step by Step**
> 
> - Kavya replaced the flags with one status field typed as a union.
> - The client layer mapped every failure to a kind with its own message and one action.
> - Retry appeared only for offline and server errors. A 401 sent the worker to log in and back to the same page.
> - Empty states split three ways. A filtered list offered Clear filters with the count it would bring back.
> - A refresh that failed kept the old list with a banner and its time.
> - The salary card got its own status so its failures stopped blanking the page.
> - A closed job link said the vacancy was filled and listed similar jobs.

![Before the change failures showed the empty message or a spinner with an error or a generic error. After it each moment got its own screen with Try again or Log in again or similar jobs or Clear filters](../images/loading-error-and-empty-states/story.png)

*The API failed just as often. The screen finally said so.*

The backend team fixed the slow query that month too. Kavya's change covered the evenings it still failed. Within two weeks evening applications rose by about a third.

---

## 8. One Status Object in Code

This demo fakes the jobs API and runs the story's events through the old flags and through one reducer. Then it prints what the screen draws in every other situation from this lesson. It needs Node.js 18 or newer and no packages.

```js
const JOBS = [
  { id: "j101", title: "Machine operator", shift: "day" },
  { id: "j102", title: "Packer", shift: "day" },
  { id: "j103", title: "Helper", shift: "night" },
  { id: "j104", title: "Welder", shift: "day" },
  { id: "j105", title: "Forklift driver", shift: "night" },
  { id: "j106", title: "Quality checker", shift: "day" },
  { id: "j107", title: "CNC operator", shift: "night" },
  { id: "j108", title: "Store keeper", shift: "day" },
];

const matches = (job, text) => !text || job.title.toLowerCase().includes(text.toLowerCase());

function server(query, failure) {
  if (failure === "offline") return { ok: false, code: 0 };
  if (failure) return { ok: false, code: failure };
  if (query.screen === "applications") return { ok: true, code: 200, body: { items: [], unfilteredTotal: 0, failed: [] } };
  const byText = JOBS.filter((j) => matches(j, query.text));
  const items = byText.filter((j) => (query.filters ?? []).every((f) => (f.shift ? j.shift === f.shift : matches(j, f.title))));
  return { ok: true, code: 200, body: { items, unfilteredTotal: byText.length, failed: query.salaryDown ? ["salary"] : [] } };
}

const ERRORS = {
  offline: ["You are offline. Jobs will load when the signal is back", "Try again"],
  server: ["Jobs did not load because of a problem on our side", "Try again"],
  signedOut: ["Your session has ended", "Log in again"],
  forbidden: ["Only employer accounts can open this page", "Go to jobs"],
  notFound: ["This job is closed or was removed", "See similar jobs"],
};
const RETRYABLE = new Set(["offline", "server"]);

function errorKind(res) {
  if (res.code === 0) return "offline";
  if (res.code === 401) return "signedOut";
  if (res.code === 403) return "forbidden";
  if (res.code === 404) return "notFound";
  return "server";
}

function emptyReason(query) {
  if (query.filters?.length) return "filtered";
  if (query.text) return "noMatch";
  return "nothingYet";
}

function reduce(state, event) {
  if (event.type === "start") return state.jobs ? { ...state, refreshing: true } : { status: "loading" };
  const { res, query, at } = event;
  if (res.ok) {
    const { items, unfilteredTotal, failed } = res.body;
    if (items.length === 0) return { status: "empty", reason: emptyReason(query), query, unfilteredTotal };
    return { status: "success", jobs: items, refreshing: false, updatedAt: at, failed };
  }
  const kind = errorKind(res);
  if (state.jobs && RETRYABLE.has(kind)) return { status: "stale", jobs: state.jobs, refreshing: false, updatedAt: state.updatedAt, error: kind };
  return { status: "error", error: kind };
}

const NOTHING_YET = {
  jobs: ["No plant near you has posted a job yet", "Turn on job alerts"],
  applications: ["You have not applied to any job yet", "Browse jobs near you"],
};

function render(s) {
  switch (s.status) {
    case "idle":
      return "Search box and recent searches";
    case "loading":
      return "Skeleton of 6 job cards";
    case "success": {
      const list = `${s.jobs.length} jobs${s.refreshing ? " dimmed with a thin bar on top" : ""}`;
      return s.failed.includes("salary") ? `${list} + salary card with its own [Try again]` : list;
    }
    case "empty": {
      if (s.reason === "filtered") return `No ${s.query.filters.map((f) => (f.shift ? `${f.shift} shift` : f.title)).join(" ")} jobs [Clear filters to see ${s.unfilteredTotal}]`;
      if (s.reason === "noMatch") return `No jobs for "${s.query.text}" + hint: try machine operator or helper`;
      const [text, action] = NOTHING_YET[s.query.screen];
      return `${text} [${action}]`;
    }
    case "error": {
      const [text, action] = ERRORS[s.error];
      return `${text} [${action}]`;
    }
    case "stale":
      return `${s.jobs.length} jobs from ${s.updatedAt} + banner: could not refresh [${ERRORS[s.error][1]}]`;
  }
}

function flagsView({ isLoading, isError, jobs }) {
  const parts = [];
  if (isLoading) parts.push("spinner");
  if (isError) parts.push("error toast");
  if (!isLoading) parts.push(jobs.length ? `${jobs.length} jobs` : "No jobs near you");
  return parts.join(" + ");
}

const FEED = { screen: "jobs" };
const start = (label, query = FEED) => ({ label, type: "start", query });
const done = (label, query = FEED, failure = null, at = "6:10 PM") => ({ label, type: "done", query, at, res: server(query, failure) });

const SHIFT_CHANGE = [start("open the app"), done("503 at shift change", FEED, 503), start("tap Retry"), done("retry works")];

const pad = (s, n) => String(s).padEnd(n);

console.log("1. Three separate flags");
console.log(`   ${pad("event", 22)}${pad("isLoading", 11)}${pad("isError", 9)}${pad("jobs", 6)}screen`);
let flags = { isLoading: false, isError: false, jobs: [] };
for (const e of SHIFT_CHANGE) {
  if (e.type === "start") flags = { ...flags, isLoading: true };
  else if (e.res.ok) flags = { ...flags, isLoading: false, jobs: e.res.body.items };
  else flags = { ...flags, isLoading: false, isError: true };
  console.log(`   ${pad(e.label, 22)}${pad(flags.isLoading, 11)}${pad(flags.isError, 9)}${pad(flags.jobs.length, 6)}${flagsView(flags)}`);
}

console.log("\n2. One status field with the same events");
let state = { status: "idle" };
for (const e of SHIFT_CHANGE) {
  state = reduce(state, e);
  console.log(`   ${pad(e.label, 22)}${pad(state.status, 9)}${render(state)}`);
}

const NIGHT_WELDER = { screen: "jobs", filters: [{ shift: "night" }, { title: "welder" }] };
const CRANE = { screen: "jobs", text: "crane" };
const APPLIED = { screen: "applications" };
const SALARY_DOWN = { screen: "jobs", salaryDown: true };

const CASES = [
  ["search screen before typing", []],
  ["filter change with 8 jobs shown", [start(""), done(""), start("")]],
  ["night shift welder filter", [start("", NIGHT_WELDER), done("", NIGHT_WELDER)]],
  ["search for crane", [start("", CRANE), done("", CRANE)]],
  ["new worker opens applications", [start("", APPLIED), done("", APPLIED)]],
  ["phone loses signal", [start(""), done("", FEED, "offline")]],
  ["session expired after 30 days", [start("", APPLIED), done("", APPLIED, 401)]],
  ["worker opens employer page", [start(""), done("", FEED, 403)]],
  ["old WhatsApp link to a job", [start(""), done("", FEED, 404)]],
  ["refresh fails at 6:40 PM", [start(""), done(""), start(""), done("", FEED, 503, "6:40 PM")]],
  ["salary card fails alone", [start("", SALARY_DOWN), done("", SALARY_DOWN)]],
];

console.log("\n3. Every case through the same reducer");
console.log(`   ${pad("case", 34)}${pad("status", 9)}screen`);
for (const [label, events] of CASES) {
  const final = events.reduce(reduce, { status: "idle" });
  console.log(`   ${pad(label, 34)}${pad(final.status, 9)}${render(final)}`);
}
```

Save the file as request_states.mjs and run `node request_states.mjs` in a terminal.

```plaintext
1. Three separate flags
   event                 isLoading  isError  jobs  screen
   open the app          true       false    0     spinner
   503 at shift change   false      true     0     error toast + No jobs near you
   tap Retry             true       true     0     spinner + error toast
   retry works           false      true     8     error toast + 8 jobs

2. One status field with the same events
   open the app          loading  Skeleton of 6 job cards
   503 at shift change   error    Jobs did not load because of a problem on our side [Try again]
   tap Retry             loading  Skeleton of 6 job cards
   retry works           success  8 jobs

3. Every case through the same reducer
   case                              status   screen
   search screen before typing       idle     Search box and recent searches
   filter change with 8 jobs shown   success  8 jobs dimmed with a thin bar on top
   night shift welder filter         empty    No night shift welder jobs [Clear filters to see 8]
   search for crane                  empty    No jobs for "crane" + hint: try machine operator or helper
   new worker opens applications     empty    You have not applied to any job yet [Browse jobs near you]
   phone loses signal                error    You are offline. Jobs will load when the signal is back [Try again]
   session expired after 30 days     error    Your session has ended [Log in again]
   worker opens employer page        error    Only employer accounts can open this page [Go to jobs]
   old WhatsApp link to a job        error    This job is closed or was removed [See similar jobs]
   refresh fails at 6:40 PM          stale    8 jobs from 6:10 PM + banner: could not refresh [Try again]
   salary card fails alone           success  8 jobs + salary card with its own [Try again]
```

Here is what each part of the code does.

1. **server.** A fake jobs API that filters by text and can fail with a status or go offline.
2. **errorKind.** Maps a status code to an error kind.
3. **emptyReason.** Picks one of the three empty reasons.
4. **reduce.** Builds the next state from one event. Old jobs stay when a refresh starts or fails.
5. **render.** One switch on status.
6. **flagsView.** The old screen built from loose flags.

Part 1 shows the bug from the story. The 503 puts a toast over the empty message and Retry shows a spinner with an error. The successful retry still shows the old error. Part 2 runs the same events through the reducer and every line makes sense. In part 3 the refresh that failed at 6:40 PM still shows jobs from 6:10 PM.

Try these changes yourself.

1. Add a 429 case to errorKind and decide whether it should offer Retry.
2. Let the 401 case keep old jobs on screen and think about why that is risky on a shared phone.

---

## 9. Common Mistakes

These mistakes make a working screen look broken or a broken one look empty.

- Showing the empty message when the request actually failed.
- Separate loading and error flags that can both be on.
- Wiping data already on screen back to a spinner on every refetch.
- One generic message for every kind of empty list.
- A Retry button on a 401 or 404 that can never succeed.
- Error text like Something went wrong with no next step.
- Letting one failed widget blank the whole page.

---

## 10. Interview Questions

These questions check whether you can design every state of a data screen.

| Question | Short Answer |
|---|---|
| What states can a data fetching screen be in? | Idle and loading and success and empty and error. Refetching and stale sit on top of those. |
| Why are separate isLoading and isError flags a problem? | They allow pairs that mean nothing such as loading and failed at once. |
| How do you remove impossible states? | One status field or a discriminated union where each status carries only its own data. |
| How is a refetch different from a first load? | Data is already on screen. Keep it visible with a small progress sign. |
| What are the three kinds of empty? | Zero results and no data yet and filtered to nothing. Each gets its own message and next step. |
| When should an error offer Retry? | For network failures and 5xx errors. Never for 401 or 403 or 404. |
| How do you stop a loader from flickering? | Wait about 200 ms before showing it and keep it up for a minimum time. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A request moves from idle to loading and ends in success or empty or error.
- Separate flags create impossible states and one status field removes them.
- Keep old data visible while refetching.
- Each kind of empty offers a next step.
- Errors say what happened and offer an action that can actually help.
- Give each section its own status and label stale data with its time.

The next lesson **Parallel and Dependent Requests** shows how to load several parts of a screen at once and what to do when one request needs the answer of another.
