# Optimistic Updates and Rollback

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/optimistic-updates-and-rollback

Most requests a user makes succeed. A like gets saved and a card moves to its new column and a task gets ticked. Yet many apps make the user wait for the server on every one of them with a spinner over the thing they just touched. An **optimistic update** changes the screen first and sends the request after. It bets that the server will agree. **Rollback** is the plan for the few times it does not. The screen goes back to the truth and the user is told what happened.

![An advisor drags a job card. The screen moves the card at once and the request goes to the server. If the server agrees the move stays and the data refreshes quietly. If not the card moves back and the advisor is told](../images/optimistic-updates-and-rollback/overview.png)

*Move first and confirm later. Undo clearly when the server says no.*

This lesson explains when an optimistic update is the right choice and when it is not. It walks through the three callbacks TanStack Query uses and the lighter approach that changes only the UI. It then covers the hard part. Several requests can be in flight together and a careless rollback can undo the wrong thing. A two wheeler service app from Hosur shows the bug and the fix and the demo replays it on a fake clock.

---

## 1. Understanding Optimistic Updates

These words come up whenever the screen runs ahead of the server.

- **Optimistic update:** Showing the result of an action before the server confirms it.
- **Pessimistic update:** Waiting for the server's answer before the screen changes.
- **Snapshot:** A copy of the cached data saved just before the optimistic write.
- **Rollback:** Putting the screen back to the truth after a request fails.
- **Settle:** The moment a request finishes either way. Success and failure both settle.
- **In flight:** A request that has been sent and has not settled yet.
- **Temporary id:** An id the client makes up for a new item until the server sends the real one.

> 💡 **Think of It Like This**
> 
> Think about buying a packet of biscuits at a small shop and paying by UPI. You scan the code on the counter and press pay. The shopkeeper hands you the packet while your phone is still loading. He knows almost every payment goes through. A moment later the speaker on his counter calls out the amount and the deal is done.
> 
> Once in a while the payment fails. He asks for the packet back and you try again or pay in cash. Nobody is upset because it rarely happens and it is easy to fix. The jeweller in the next lane works differently. For a gold chain he waits until the money shows in his account before he hands anything over.
> 
> **Handing over the packet early is the optimistic step. The speaker calling out the amount is the server's reply. Asking for the packet back is the rollback. The jeweller who waits is the pessimistic path for actions that cost a lot when they go wrong.**

---

## 2. When to Be Optimistic

An optimistic update is a bet. Make it only when you will almost always win and losing is cheap.

| Action | Optimistic? | Why |
|---|---|---|
| Like a post or save an item | Yes | Almost never fails and is easy to undo |
| Move a card on a board | Yes | The client knows exactly where the card goes |
| Send a chat message | Yes with a pending mark | The text must stay if it fails so the user can retry |
| Book the last seat on a bus | No | The server decides who gets it |
| Pay a bill | No | A wrong success message costs real money |
| Apply a coupon | No | Only the server knows the new total |

Four checks decide it. The request nearly always succeeds. Its result is easy for the client to predict. The change is easy to reverse on screen. A user would notice the wait. If any check fails then wait for the server and show a clear pending state.

- **Pessimistic**: The screen only ever shows what the server confirmed. Simple to build and never wrong. Every action feels as slow as the network.
- **Optimistic**: Actions feel instant even on a weak signal. You must handle failure and overlapping requests and stale refetches. A careless rollback can show a wrong result.

---

## 3. Optimistic Updates in TanStack Query

TanStack Query splits the work across three callbacks of `useMutation`. Each one has a clear job.

![onMutate cancels refetches and saves the old value and then writes the new one. onError puts the saved value back. onSettled invalidates so the server has the last word](../images/optimistic-updates-and-rollback/callbacks.png)

*Three callbacks. Write early and undo on failure and let the server confirm.*

```js
function useMoveCard(centreId) {
  const queryClient = useQueryClient();
  const boardKey = ["jobs", "board", centreId];
  return useMutation({
    mutationKey: ["jobs", "move"],
    mutationFn: ({ cardId, to }) => api.moveCard(cardId, to),
    onMutate: async ({ cardId, to }) => {
      await queryClient.cancelQueries({ queryKey: boardKey });
      const board = queryClient.getQueryData(boardKey);
      const from = board.cards[cardId].column;
      queryClient.setQueryData(boardKey, (old) => moveCard(old, cardId, to));
      return { from };
    },
    onError: (error, { cardId }, context) => {
      queryClient.setQueryData(boardKey, (old) => moveCard(old, cardId, context.from));
      toast(`Could not move the card. Try again.`);
    },
    onSettled: () => {
      if (queryClient.isMutating({ mutationKey: ["jobs", "move"] }) === 1) {
        return queryClient.invalidateQueries({ queryKey: boardKey });
      }
    },
  });
}
```

Each line has a reason. `cancelQueries` stops a refetch that started before the drag. Without it the old answer could land a moment later and put the card back. Whatever `onMutate` returns arrives in `onError` as the context. Here that is only the column the card came from. The `isMutating` check skips the refetch while other moves are still running. The current move still counts as running during its own `onSettled` so the last one sees a count of 1.

A lighter approach skips the cache. `useMutation` exposes `variables` and `isPending` so a component can draw the pending item straight from them. Nothing needs undoing because the cache never changed. The catch is that only that component sees the change. React 19 has a hook for the same idea called `useOptimistic`. It shows a temporary value while an action runs and falls back to the real state when the action ends.

---

## 4. Rollback When Requests Overlap

The simple pattern saves the whole list as a snapshot and restores it on error. That works for one request at a time. Users rarely wait that politely.

Say an advisor moves bike B1 and then B2 and then B3 within a fraction of a second. The snapshot for B2 was taken before B3 moved. When B2 fails that snapshot comes back and drags B3 back with it. Yet the move of B3 is about to succeed.

![The snapshot taken when B2 moved still had B3 in Washing. B2 fails at 500 ms and the whole snapshot is restored. B3 jumps back although its move will succeed](../images/optimistic-updates-and-rollback/race.png)

*A whole snapshot undoes every change made after it.*

Three habits keep overlapping requests safe.

- **Roll back only what failed.** Save the old value of the one item and put back just that item.
- **Refetch once at the end.** A refetch started while other moves are in flight returns data that does not include them yet.
- **Send the target and not the step.** A request that says move B1 to Washing is safe to retry. One that says move B1 one column right is not.

When several changes hit the same item in a row it also helps to queue them. The server then sees them in the order the user made them.

> **Golden Rule**
> 
> Be optimistic only when the server almost always agrees and the change is easy to reverse. Cancel refetches first and roll back only the item that failed.

---

## 5. Pending and Failure on Screen

An optimistic screen still owes the user the truth. It should show what is confirmed and what is not.

| Moment | What the User Sees |
|---|---|
| Request in flight | The item in its new place with a faint style or a small clock |
| Success | The pending mark disappears and nothing else moves |
| Failure | The item goes back with a message close to it and a retry button |
| Failed message or comment | The typed text stays with a retry option and is never thrown away |
| New item with a temporary id | No link to its detail page until the real id arrives |

A silent rollback is the worst outcome. The user saw the change happen and has no idea why it vanished. Many will do it again and some will stop trusting the screen.

---

## 6. A Real Story: The Cards That Jumped Back

Hosur in Tamil Nadu sits close to Bengaluru and is home to large two wheeler and truck factories. A software company there sells a workshop app to two wheeler service centres across Tamil Nadu and Karnataka. Service advisors move each bike's job card across a board with the columns Received and Washing and In repair and Ready. Moving a card to Ready makes the server send the customer an SMS. A busy centre handles more than a hundred bikes on a Sunday.

The first version waited for the server on every drag. On the workshop WiFi each move took one to three seconds and advisors hated it. A quick change made every move optimistic with the simple snapshot pattern. Soon the support team heard of cards that jumped back on their own. Some customers got the bike ready SMS twice because advisors dragged a jumping card to Ready again.

Product head Selvi Rajendran asked frontend developer Dinesh Perumal to find out why. He found three causes. A refetch every twenty seconds sometimes landed just after a drag and carried the old board. A failed move restored a snapshot that undid moves made after it. Each reply also started a refetch while other moves were still in flight.

> 💡 **Step by Step**
> 
> - Dinesh called `cancelQueries` on the board key before every optimistic write.
> - Each request now named the target column so a retry could never move a card twice.
> - The rollback put back only the failed card using the column saved in the context.
> - The board refetched only when the last running move settled.
> - Cards in flight showed a small clock. A failed card went back with a short message and a Try again button.
> - Moving a card to Delivered stayed pessimistic because it closes the bill and needs the payment to clear.

![Before the fix an old refetch put cards back and one failure undid every later move. The board refetched after every reply and cards jumped silently with repeat SMS. After the fix refetches are cancelled before each move and just the failed card goes back. The board refetches once the last move settles and pending cards show a clock with a retry option](../images/optimistic-updates-and-rollback/story.png)

*Same optimistic idea. Careful rollback and one refetch at the end.*

The board kept its instant feel and the jumping cards stopped. Repeat SMS complaints ended within a week. Advisors said they finally trusted what the board showed.

---

## 7. Replay the Board in JavaScript

This demo runs the job board on a fake clock where each refetch takes 300 ms. The first part moves one card while a focus refetch is running. The second part makes three moves overlap and fails the middle one. It counts a jump whenever a card leaves the place the advisor last put it.

The code needs Node.js 18 or newer and uses no packages.

```js
const START = { B1: "R", B2: "R", B3: "W" };
const REFETCH_MS = 300;

function simulate({ cancel, rollback, invalidate, moves, refetchAt = [] }) {
  const server = { ...START };
  const intent = { ...START };
  let screen = { ...START };
  let jobs = [];
  let seq = 0;
  let pending = 0;
  let token = 0;
  let jumps = 0;
  const frames = new Map();
  const later = (at, fn) => jobs.push({ at, fn, seq: seq++ });
  const paint = (next) => {
    for (const id of Object.keys(next)) if (next[id] !== screen[id] && next[id] !== intent[id]) jumps++;
    screen = { ...next };
  };
  const refetch = (at) => {
    const mine = token;
    const copy = { ...server };
    later(at + REFETCH_MS, () => mine === token && paint(copy));
  };

  refetchAt.forEach((at) => later(at, () => refetch(at)));
  for (const m of moves) {
    later(m.at, () => {
      if (cancel) token++;
      const snapshot = { ...screen };
      const before = screen[m.id];
      intent[m.id] = m.to;
      paint({ ...screen, [m.id]: m.to });
      pending++;
      later(m.replyAt, () => {
        pending--;
        if (m.ok) server[m.id] = m.to;
        else {
          intent[m.id] = before;
          paint(rollback === "snapshot" ? snapshot : { ...screen, [m.id]: before });
        }
        if (invalidate === "each" || pending === 0) refetch(m.replyAt);
      });
    });
  }

  while (jobs.length) {
    jobs.sort((a, b) => a.at - b.at || a.seq - b.seq);
    const now = jobs[0].at;
    while (jobs.length && jobs[0].at === now) jobs.shift().fn();
    frames.set(now, Object.entries(screen).map(([id, col]) => `${id} ${col}`).join("  "));
  }
  return { frames, jumps, server };
}

function printRuns(runs) {
  const times = [...new Set(runs.flatMap(([, r]) => [...r.frames.keys()]))].sort((a, b) => a - b);
  console.log(`   ${"ms".padStart(5)}   ${runs.map(([name]) => name.padEnd(24)).join("")}`.trimEnd());
  for (const t of times) {
    const cells = runs.map(([, r]) => {
      const earlier = [...r.frames.keys()].filter((k) => k <= t).pop();
      return (earlier === undefined ? "" : r.frames.get(earlier)).padEnd(24);
    });
    console.log(`   ${String(t).padStart(5)}   ${cells.join("")}`.trimEnd());
  }
  console.log(`   jumps   ${runs.map(([, r]) => String(r.jumps).padEnd(24)).join("")}`.trimEnd());
}

console.log("Columns: R is Received, W is Washing, I is In repair\n");

console.log("1. A focus refetch is running when B1 moves to Washing");
const single = { rollback: "card", invalidate: "each", refetchAt: [0], moves: [{ at: 100, id: "B1", to: "W", replyAt: 900, ok: true }] };
printRuns([
  ["no cancel", simulate({ ...single, cancel: false })],
  ["cancel first", simulate({ ...single, cancel: true })],
]);

console.log("\n2. Three moves overlap and the move of B2 fails");
const moves = [
  { at: 0, id: "B1", to: "W", replyAt: 900, ok: true },
  { at: 100, id: "B2", to: "W", replyAt: 500, ok: false },
  { at: 200, id: "B3", to: "I", replyAt: 1000, ok: true },
];
const runs = [
  ["snapshot, each settle", simulate({ cancel: true, rollback: "snapshot", invalidate: "each", moves })],
  ["one card, each settle", simulate({ cancel: true, rollback: "card", invalidate: "each", moves })],
  ["one card, last settle", simulate({ cancel: true, rollback: "card", invalidate: "last", moves })],
];
printRuns(runs);
const server = runs[0][1].server;
console.log(`\n   server at the end   ${Object.entries(server).map(([id, col]) => `${id} ${col}`).join("  ")}`);
```

Save the file as optimistic_board.mjs and run `node optimistic_board.mjs` in a terminal.

```plaintext
Columns: R is Received, W is Washing, I is In repair

1. A focus refetch is running when B1 moves to Washing
      ms   no cancel               cancel first
       0   B1 R  B2 R  B3 W        B1 R  B2 R  B3 W
     100   B1 W  B2 R  B3 W        B1 W  B2 R  B3 W
     300   B1 R  B2 R  B3 W        B1 W  B2 R  B3 W
     900   B1 R  B2 R  B3 W        B1 W  B2 R  B3 W
    1200   B1 W  B2 R  B3 W        B1 W  B2 R  B3 W
   jumps   1                       0

2. Three moves overlap and the move of B2 fails
      ms   snapshot, each settle   one card, each settle   one card, last settle
       0   B1 W  B2 R  B3 W        B1 W  B2 R  B3 W        B1 W  B2 R  B3 W
     100   B1 W  B2 W  B3 W        B1 W  B2 W  B3 W        B1 W  B2 W  B3 W
     200   B1 W  B2 W  B3 I        B1 W  B2 W  B3 I        B1 W  B2 W  B3 I
     500   B1 W  B2 R  B3 W        B1 W  B2 R  B3 I        B1 W  B2 R  B3 I
     800   B1 R  B2 R  B3 W        B1 R  B2 R  B3 W        B1 W  B2 R  B3 I
     900   B1 R  B2 R  B3 W        B1 R  B2 R  B3 W        B1 W  B2 R  B3 I
    1000   B1 R  B2 R  B3 W        B1 R  B2 R  B3 W        B1 W  B2 R  B3 I
    1200   B1 W  B2 R  B3 W        B1 W  B2 R  B3 W        B1 W  B2 R  B3 I
    1300   B1 W  B2 R  B3 I        B1 W  B2 R  B3 I        B1 W  B2 R  B3 I
   jumps   2                       2                       0

   server at the end   B1 W  B2 R  B3 I
```

Here is what each part of the code does.

1. **simulate.** Plays the moves on a fake clock with a screen copy and a server copy and an intent for each card.
2. **paint.** Changes the screen and counts a jump when a card lands somewhere the advisor did not choose.
3. **refetch.** Reads the server when it starts and paints 300 ms later unless a newer move cancelled it.
4. **rollback.** Either restores the whole snapshot or returns just the card that failed to its old column.
5. **printRuns.** Prints the board for each strategy side by side at every moment something happened.

Without a cancel the focus refetch puts B1 back in Received for 900 ms. In the second part the snapshot rollback sends B3 back at 500 ms. The refetch started by that failure lands at 800 ms and pulls B1 back too. Rolling back one card fixes the first jump but not the second. Only the last column stays steady from start to end with zero jumps.

Try these changes yourself.

1. Make the move of B3 fail too and check that each failed card goes back on its own.
2. Raise the refetch time to 2000 ms and watch how long the wrong board stays up.
3. Add a fourth move for B1 at 50 ms and see why changes to one card should be queued.

---

## 8. Common Mistakes

These mistakes turn a fast screen into one that nobody trusts.

- Being optimistic about payments or bookings or anything the server decides.
- Skipping `cancelQueries` so an old refetch overwrites the new value.
- Restoring a whole snapshot while other changes are in flight.
- Refetching after every reply instead of once at the end.
- Rolling back silently with no message near the item.
- Sending relative changes such as add one that double up on retry.
- Throwing away the user's typed text when a send fails.

---

## 9. Interview Questions

These questions check whether you can design optimistic updates safely.

| Question | Short Answer |
|---|---|
| What is an optimistic update? | Changing the screen before the server confirms on the bet that the request will succeed. |
| When should you avoid one? | When the server decides the result or a wrong success is costly. Payments and seat bookings are examples. |
| Why cancel queries in onMutate? | A refetch that started earlier could land after the optimistic write and bring back the old value. |
| What goes wrong with a whole snapshot rollback? | With overlapping requests it undoes changes made after the snapshot even if they succeed. |
| Why invalidate in onSettled? | Success or failure the server gets the last word and any small difference is corrected. |
| How do you avoid refetching too early? | Refetch only when no other mutation for the same data is still running. |
| How should a failed chat message behave? | Stay on screen with the typed text and a retry option instead of vanishing. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Optimistic updates show the result first and confirm with the server after.
- Use them when success is likely and the change is easy to reverse.
- In TanStack Query write in onMutate and undo in onError and invalidate in onSettled.
- Cancel running refetches before the optimistic write.
- Roll back only the failed item and refetch once the last request settles.
- Always show pending and failed states so the user knows the truth.

The next lesson **URL as State** shows which values belong in the address bar and how to keep them in step with the screen.
