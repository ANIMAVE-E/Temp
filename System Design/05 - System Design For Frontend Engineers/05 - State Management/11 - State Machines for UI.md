# State Machines for UI

*System Design For Frontend Engineers › State Management*

Source: https://algorithmxlr8.io/frontend-system-design/state-machines-for-ui

An upload screen can be idle or uploading or failed or done. Most teams track that with a handful of booleans such as `isUploading` and `isError` and `isDone`. Each one is set in a different handler. Sooner or later two of them are true together and the user sees a spinner sitting under a red error. A **finite state machine** fixes this by naming every state the flow can be in and listing which events move it from one state to another. Anything that is not on the list is ignored.

![A KYC photo upload machine. Idle moves to uploading on choose. Uploading moves to checking on sent and to failed on network lost and back to idle on cancel. Checking moves to done on approved and to failed on rejected. Failed moves back to uploading on retry](../images/state-machines-for-ui/overview.png)

*Five states and the only paths between them.*

This lesson shows why booleans create impossible screens and how to design a machine as a transition table. It covers side effects and late replies and guards. It also introduces statecharts and XState. A loan startup in Davanagere shows what booleans cost on weak networks. The demo runs the same bad network session through flags and through a machine.

---

## 1. Understanding State Machines

These words come up whenever a flow is modelled as a machine.

- **State:** One named mode of the flow such as uploading. The machine is in exactly one state at a time.
- **Event:** Something that happened such as a tap or a network reply. Events are named in capitals like `RETRY`.
- **Transition:** A rule that says in this state this event moves to that state.
- **Initial state:** Where the machine starts. Here it is idle.
- **Final state:** A state with no way out such as done.
- **Context:** Extra data kept beside the state such as the progress or the attempt number.
- **Guard:** A condition that must be true for a transition to happen.
- **Action:** A side effect that runs on a transition or on entering a state such as starting a request.
- **Statechart:** A machine that can nest states inside states and run parallel regions.

> 💡 **Think of It Like This**
> 
> Think about taking cash from an ATM. The machine is always in one clear step. It waits for a card. Next it asks for the PIN and after that the amount. Last of all it counts the notes.
> 
> At each step only some keys do anything. Type an amount before the PIN and nothing happens. Press Cancel while it asks for the amount and it goes back to waiting for a card. Press Cancel while it counts notes and nothing changes. Enter a wrong PIN and it asks for the PIN again.
> 
> Nobody inside the ATM keeps four switches called has card and has PIN and is counting and is done that could all be on together. There is one current step and a fixed list of what each step accepts.
> 
> **Each step is a state. Your card and your key presses are events. The fixed path from step to step is the transition table. Keys that mean nothing in a step are events the machine ignores. Checking the PIN before moving on is a guard.**

---

## 2. Why Booleans Break

Four booleans can be true or false in sixteen combinations. An upload has only five real screens. The other eleven combinations are impossible states and nothing in the code stops them.

![With isUploading and isError on the agent sees a spinner under a red error. With isChecking and isDone on there is checking text next to a green tick. With isUploading and isDone on a progress bar sits on a finished upload. When no flag is on nobody can tell if the screen is idle or lost](../images/state-machines-for-ui/combos.png)

*Each of these screens is one missed line away.*

Each handler must remember to clear every other flag. Miss one line in one handler and the screen shows two things at once. The fix starts with one field instead of many.

```typescript
type Upload =
  | { status: "idle" }
  | { status: "uploading"; attempt: number; progress: number }
  | { status: "failed"; attempt: number; error: string }
  | { status: "checking"; attempt: number }
  | { status: "done"; documentId: string };
```

This is a discriminated union in TypeScript. A value can be only one of the five shapes. Progress exists only while uploading and the error exists only when failed. The compiler rejects code that reads progress on a failed upload. Impossible states can no longer be written down.

---

## 3. Designing the Machine

A single status field stops impossible combinations. A machine also controls how the status may change.

1. **List the states.** Name every screen the user can see.
2. **List the events.** Taps and timers and network replies all count.
3. **Fill the transition table.** For each state write the events it accepts and where each one leads.
4. **Treat every missing pair as ignored.** This is the rule that removes most bugs.
5. **Attach side effects to states.** Start the request when entering uploading and abort it when leaving.
6. **Add guards for late events.** Accept a reply only if it belongs to the current attempt.

| State | Event | Next State |
|---|---|---|
| idle | CHOOSE | uploading |
| uploading | PROGRESS | uploading with new progress |
| uploading | NETWORK_LOST | failed |
| uploading | SENT | checking |
| uploading | CANCEL | idle and abort the request |
| failed | RETRY | uploading with the next attempt |
| failed | CANCEL | idle |
| checking | APPROVED or REJECTED | done or failed |
| done | anything | stays done |

The table translates almost line by line into code. No library is needed for a flow this size.

```js
const machine = {
  idle: { CHOOSE: "uploading" },
  uploading: { PROGRESS: "uploading", NETWORK_LOST: "failed", SENT: "checking", CANCEL: "idle" },
  failed: { RETRY: "uploading", CANCEL: "idle" },
  checking: { APPROVED: "done", REJECTED: "failed" },
  done: {},
};

function next(state, event) {
  const target = machine[state.value][event.type];
  if (!target) return state;
  if (event.attempt && event.attempt !== state.attempt) return state;
  return { ...state, value: target };
}
```

The second check is a guard. Network replies are the main source of late events. A reply from an attempt the user already cancelled can arrive seconds later. With a machine it lands in a state that does not accept it or fails the attempt check.

![A reply from attempt 1 arrives late. The machine is idle after Cancel. Idle does not accept SENT so the reply is ignored and the picker stays](../images/state-machines-for-ui/late.png)

*A late reply cannot drag the screen back into an old flow.*

> **Golden Rule**
> 
> Write down what each state accepts. Every event that is not on that list is ignored and that one rule removes most flow bugs.

---

## 4. Statecharts and XState

Plain machines grow messy when many states share the same exits. David Harel described statecharts in 1987 to handle exactly that. A statechart adds nested states and parallel regions and history.

![Uploading is a parent state with two children. Sending the photo bytes and waiting for the signal. Cancel works from either child state](../images/state-machines-for-ui/nested.png)

*One Cancel rule on the parent covers every child.*

- **Nested states** let uploading hold sending and waiting for signal. A Cancel rule on the parent applies to both children.
- **Parallel regions** run side by side. Camera permission and the upload can each have their own machine inside one screen.
- **History** lets a parent return to the child it was in before. A paused video resumes in the right mode.

XState is a widely used JavaScript library for machines and statecharts. A machine is a plain config object.

```js
import { createMachine } from "xstate";
import { useMachine } from "@xstate/react";

const kycUpload = createMachine({
  id: "kycUpload",
  initial: "idle",
  states: {
    idle: { on: { CHOOSE: "uploading" } },
    uploading: { on: { NETWORK_LOST: "failed", SENT: "checking", CANCEL: "idle" } },
    failed: { on: { RETRY: "uploading", CANCEL: "idle" } },
    checking: { on: { APPROVED: "done", REJECTED: "failed" } },
    done: { type: "final" },
  },
});

function KycUpload() {
  const [state, send] = useMachine(kycUpload);
  if (state.matches("failed")) return <button onClick={() => send({ type: "RETRY" })}>Try again</button>;
  return <PhotoStep state={state} send={send} />;
}
```

- **useReducer With a Status**: No extra library. Good for one flow with a handful of states. You enforce the allowed transitions yourself in the reducer.
- **XState**: Transitions and guards and actions live in one config. Nested and parallel states are built in. There is more to learn and the config can feel heavy for a simple toggle.

Use a machine where the order of steps matters. Uploads and payments and OTP login and multi step forms and media players are good fits. A dropdown that is open or closed does not need one.

---

## 5. A Real Story: The Upload That Said Verified After Cancel

Davanagere in central Karnataka is famous across the state for its benne dosa. A startup there gives small loans to traders and farmers in nearby villages. Field agents collect KYC photos on cheap Android phones and the signal often falls to 2G between villages.

The upload screen kept four booleans and a progress number. Three kinds of complaints reached founder Basavaraj Hosamani. Agents saw a spinner and a red error together and did not know whether to wait. Agents tapped Retry twice when nothing moved and the operations team found two copies of the same photo against one loan. Worst of all an agent cancelled an upload of the wrong photo and a few seconds later the screen showed a green verified tick. A late approval from the first attempt had arrived and set `isDone`.

![The agent taps Retry twice on 2G. Boolean flags accept both taps and two copies of the photo reach operations. The machine is already in uploading so the second tap has no transition](../images/state-machines-for-ui/story.png)

*The machine had no rule for the second tap so it did nothing.*

Frontend developer Akshata Kori spent a day listing every flag combination she could produce on a throttled connection. She found nine that made no sense.

> 💡 **Step by Step**
> 
> - Akshata replaced the four booleans with one status that could be idle or uploading or failed or checking or done.
> - She wrote the transition table on a whiteboard with the product team and agreed that every missing pair is ignored.
> - Entering uploading started the request with an AbortController and a new attempt number. Leaving uploading aborted it.
> - Every reply carried its attempt number. A guard dropped replies from any attempt except the current one.
> - Retry existed only in failed. A second tap while uploading had no transition so it did nothing.
> - She kept the flow in `useReducer` first and moved to XState when the team added a camera permission step in parallel.

Duplicate photos stopped arriving at the operations desk. No agent saw a spinner and an error together again. A cancelled upload stayed cancelled however late its reply came.

---

## 6. Flags and a Machine Side by Side

This demo counts how many flag combinations are real screens. Then it sends one bad network session through a boolean uploader and a machine uploader and prints what each screen shows after every event.

The code needs Node.js 18 or newer and uses no packages.

```js
const events = [
  { type: "CHOOSE", label: "agent picks a photo" },
  { type: "PROGRESS", value: 40, label: "upload reaches 40%" },
  { type: "NETWORK_LOST", label: "signal drops" },
  { type: "RETRY", label: "agent taps Retry" },
  { type: "RETRY", label: "agent taps Retry again" },
  { type: "SENT", attempt: 1, label: "late reply from attempt 1" },
  { type: "CANCEL", label: "agent taps Cancel" },
  { type: "APPROVED", attempt: 1, label: "late approval of attempt 1" },
];

function booleanUploader() {
  const s = { isUploading: false, isError: false, isChecking: false, isDone: false, progress: 0, uploads: 0 };
  const on = {
    CHOOSE: () => Object.assign(s, { isUploading: true, isError: false, progress: 0, uploads: s.uploads + 1 }),
    PROGRESS: (e) => (s.progress = e.value),
    NETWORK_LOST: () => (s.isError = true),
    RETRY: () => Object.assign(s, { isUploading: true, isError: false, progress: 0, uploads: s.uploads + 1 }),
    SENT: () => Object.assign(s, { isUploading: false, isChecking: true }),
    CANCEL: () => (s.isUploading = false),
    APPROVED: () => Object.assign(s, { isChecking: false, isDone: true }),
  };
  const screen = () => {
    const parts = [];
    if (s.isUploading) parts.push(`spinner ${s.progress}%`);
    if (s.isError) parts.push("red error");
    if (s.isChecking) parts.push("checking text");
    if (s.isDone) parts.push("verified tick");
    return parts.length ? parts.join(" and ") : "photo picker";
  };
  return { send: (e) => on[e.type](e), screen, uploads: () => s.uploads };
}

const machine = {
  initial: "idle",
  states: {
    idle: { on: { CHOOSE: "uploading" } },
    uploading: { on: { PROGRESS: "uploading", NETWORK_LOST: "failed", SENT: "checking", CANCEL: "idle" } },
    failed: { on: { RETRY: "uploading", CANCEL: "idle" } },
    checking: { on: { APPROVED: "done", REJECTED: "failed" } },
    done: { on: {} },
  },
};

function transition(state, event) {
  const target = machine.states[state.value].on[event.type];
  if (!target) return { ...state, ignored: true };
  if (event.attempt !== undefined && event.attempt !== state.attempt) return { ...state, ignored: true };
  const next = { ...state, value: target, ignored: false };
  if (target === "uploading" && state.value !== "uploading") {
    next.attempt = state.attempt + 1;
    next.uploads = state.uploads + 1;
    next.progress = 0;
  }
  if (event.type === "PROGRESS") next.progress = event.value;
  return next;
}

function machineUploader() {
  let state = { value: machine.initial, attempt: 0, uploads: 0, progress: 0, ignored: false };
  const screen = () => {
    const shown = {
      idle: "photo picker",
      uploading: `spinner ${state.progress}% for attempt ${state.attempt}`,
      failed: "red error and Retry",
      checking: "checking text",
      done: "verified tick",
    }[state.value];
    return state.ignored ? `${shown} (event ignored)` : shown;
  };
  return { send: (e) => (state = transition(state, e)), screen, uploads: () => state.uploads };
}

console.log("1. Four booleans against one status");
const combos = Array.from({ length: 16 }, (_, n) => [8, 4, 2, 1].map((bit) => (n & bit) !== 0));
const real = combos.filter((c) => c.filter(Boolean).length <= 1).length;
console.log(`   4 booleans allow ${combos.length} combinations and only ${real} of them are real screens`);
console.log(`   a status field allows exactly ${Object.keys(machine.states).length} values\n`);

console.log("2. One bad network session for a KYC photo");
const flags = booleanUploader();
const fsm = machineUploader();
console.log(`   ${"event".padEnd(28)} ${"booleans show".padEnd(30)} machine shows`);
for (const e of events) {
  flags.send(e);
  fsm.send(e);
  console.log(`   ${e.label.padEnd(28)} ${flags.screen().padEnd(30)} ${fsm.screen()}`);
}
console.log(`\n   uploads started   booleans ${flags.uploads()}   machine ${fsm.uploads()}`);
```

Save the file as upload_machine.mjs and run `node upload_machine.mjs` in a terminal.

```plaintext
1. Four booleans against one status
   4 booleans allow 16 combinations and only 5 of them are real screens
   a status field allows exactly 5 values

2. One bad network session for a KYC photo
   event                        booleans show                  machine shows
   agent picks a photo          spinner 0%                     spinner 0% for attempt 1
   upload reaches 40%           spinner 40%                    spinner 40% for attempt 1
   signal drops                 spinner 40% and red error      red error and Retry
   agent taps Retry             spinner 0%                     spinner 0% for attempt 2
   agent taps Retry again       spinner 0%                     spinner 0% for attempt 2 (event ignored)
   late reply from attempt 1    checking text                  spinner 0% for attempt 2 (event ignored)
   agent taps Cancel            checking text                  photo picker
   late approval of attempt 1   verified tick                  photo picker (event ignored)

   uploads started   booleans 3   machine 2
```

Here is what each part of the code does.

1. **events.** One session with a dropped signal and a double tap and two late replies from the first attempt.
2. **booleanUploader.** Four flags set by separate handlers. The screen shows every flag that is on.
3. **machine.** The transition table. Each state lists the events it accepts.
4. **transition.** Ignores events the state does not accept and replies from an old attempt. It starts a new attempt on entering uploading.
5. **machineUploader.** Holds the current state and maps each state to exactly one screen.

The flags show a spinner and a red error together after the signal drops. They start a third upload on the double tap and accept the late reply. They end on a verified tick after the agent cancelled. The machine ignores the same three events and ends on the photo picker with two uploads started.

Try these changes yourself.

1. Add a REJECTED event from the server and check that it reaches failed.
2. Add a paused state for when the phone goes offline and resumes on reconnect.
3. Remove the attempt guard and watch the late reply move the machine to checking.

---

## 7. Common Mistakes

These mistakes bring impossible states back even after a team adopts machines.

- Keeping the old booleans next to the new status field.
- Letting every event move every state with no table.
- Starting requests in click handlers instead of on entering a state.
- Accepting network replies without checking which attempt they belong to.
- Writing a machine for a simple open or closed toggle.
- Storing data such as progress outside the machine where it can disagree with the state.

---

## 8. Interview Questions

These questions check whether you can model a UI flow as a machine.

| Question | Short Answer |
|---|---|
| What is an impossible state? | A combination of flags that matches no real screen such as uploading and failed together. |
| How does a state machine prevent it? | The flow is in exactly one named state and moves only along listed transitions. |
| What happens to an event the current state does not accept? | It is ignored. |
| What is a guard? | A condition that must hold for a transition such as the reply matching the current attempt. |
| Where should side effects start? | On entering a state. Abort them on leaving it. |
| What does a statechart add? | Nested states and parallel regions and history. |
| When is a machine overkill? | For simple toggles with two states and no ordering rules. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Booleans multiply into impossible states.
- A single status field or a discriminated union removes them.
- A machine lists which events each state accepts and ignores the rest.
- Start side effects on entering a state and tag replies with an attempt.
- Statecharts add nesting and parallel regions for bigger flows.
- Use machines for ordered flows and skip them for toggles.

The next lesson **Server State Caching and Stale While Revalidate** moves from client flows to data that the server owns and the browser only borrows.
