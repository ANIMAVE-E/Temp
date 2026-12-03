# Thinking in Trade Offs on the Frontend

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/thinking-in-trade-offs-on-the-frontend

Every frontend decision buys something and pays a price somewhere. Rendering on the server makes the first view faster and costs server work on every visit. A cache makes the back button instant and costs memory. Updating the screen before the server replies feels quick and risks showing something untrue. There is almost never a choice that wins on every count. Interviewers know it well. They rarely want the one right answer. They want to hear what you gain and what you give up and why that deal suits these users.

![A design choice has what it gains for the user and what it costs you or the user. Both feed into one question about which matters more for these users. The answer is to pick one and say what would change it](../images/thinking-in-trade-offs-on-the-frontend/overview.png)

*Every choice has two sides. The users decide which side matters more.*

This lesson shows the trade offs that come up again and again in frontend work and a simple way to weigh them. You will learn to judge a choice by what a mistake costs and by how hard it is to undo. Then you will read how a school attendance app in Nagpur got the same trade off wrong twice before getting it right. A small JavaScript demo at the end replays all three versions on a flaky network.

---

## 1. Understanding Trade Offs

These words will help you talk about choices clearly.

- **Trade off:** A choice where gaining one thing means giving up some of another.
- **Axis:** One dimension you are trading along such as speed or data use or memory or code size.
- **Optimistic update:** Changing the screen before the server confirms on the guess that the request will succeed.
- **Pessimistic update:** Waiting for the server to confirm before the screen changes.
- **Cost of being wrong:** What the user loses if a fast guess turns out to be wrong.
- **Reversible decision:** A choice that is cheap to change later. Some teams call these two way doors.
- **Default:** The option you pick unless a requirement pushes you elsewhere.

> 💡 **Think of It Like This**
> 
> Think about getting to the airport for an early flight. An auto is cheap and quick to find but has no room for two big suitcases. A cab costs more and keeps you dry and carries everything. The airport bus is the cheapest of all and runs on a fixed timetable from fixed stops.
> 
> Nobody can tell you which one is best in general. Ask instead what kind of day it is. Travelling light on a sunny morning makes the auto perfect. Running late with two suitcases in the rain makes the cab worth every rupee. With a lot of time and a tight budget the bus wins.
> 
> **The auto and the cab and the bus are your design options. The luggage and the weather and the clock are your requirements and constraints. Saying you will take the cab because you are late with two bags even though it costs more is trade off thinking.**

---

## 2. The Trade Offs That Keep Coming Back

Frontend design repeats the same handful of tensions. Learn to spot them and half the work of an answer is done.

| Trade Off | Lean One Way When | Lean the Other Way When |
|---|---|---|
| Feels instant or always correct | A mistake is cheap such as a like | A mistake costs money or trust such as a payment |
| Fresh data or less data and battery | Prices or scores change every few seconds | Content changes a few times a day |
| A library or your own small code | The problem is hard and the library is small | You need one small part of a large library |
| Keep data in memory or fetch it again | Users move back and forth between the same screens | Memory is tight or the data goes stale quickly |
| Render on the server or in the browser | Visitors land from search and shared links on slow phones | Users log in and stay for long sessions |
| One flexible component or several simple ones | Many teams reuse it in many places | It lives in two places and changes often |

No row has a winner. Each side wins under different conditions. Your job in an interview is to find out which conditions hold for this product and to say so.

---

## 3. A Four Step Way to Weigh Options

When a choice comes up in a design round walk through these steps out loud. It takes a minute and it reads as calm and senior.

1. **Name two or three real options.** A single option is not a decision.
2. **Say what each one gains and what it costs.** Use the axes that matter here such as speed and data and memory and code size.
3. **Tie it to the requirements.** Point at the target profile or a user need you wrote down earlier.
4. **Pick one and name the switch point.** Say which change in the requirements would make the other option win.

A simple sentence shape keeps you honest. Fill in the blanks and you have a complete trade off.

```plaintext
I will go with ____ because our users ____.
That costs us ____ and I think that is fine here because ____.
If ____ changes I would switch to ____.
```

The last line matters more than it looks. A candidate who can say when the other option wins clearly understands both.

---

## 4. The Cost of Being Wrong

The most useful question for many frontend trade offs is simple. If the fast path guesses wrong how bad is it for the user? The same app can need different answers for different actions.

| User Action | If the Fast Guess Is Wrong | Sensible Choice |
|---|---|---|
| Like a post | The count is off by one for a moment | Update at once and roll back quietly |
| Send a chat message | The message shows a failed mark | Show it at once with a sending mark and a retry |
| Add to cart | The item is out of stock at checkout | Update at once and check stock again at checkout |
| Pay for an order | The user believes they paid when they did not | Wait for the server and show a pending state |
| Submit an exam | Answers the user thinks are saved are gone | Wait for the server and keep a local copy |

Here is the same idea as a path you can draw on the whiteboard.

![A user taps an action. If a wrong guess is cheap to fix the screen updates at once and rolls back with a message if the request fails. If not the screen shows a clear pending state and updates only when the server confirms](../images/thinking-in-trade-offs-on-the-frontend/decide.png)

*Cheap mistakes get speed. Costly mistakes get certainty.*

A second question is how hard a decision is to undo later. Some choices can be changed in an afternoon. Others shape the whole codebase for years.

![Easy to undo are button styles in one component and the sort order of a list and a page size of 20 or 30 items. Decide those fast and move on. Hard to undo are the URL structure of the whole site and the rendering model for every page and where user data is stored. Slow down for those and write the reasoning down](../images/thinking-in-trade-offs-on-the-frontend/doors.png)

*Spend your thinking time on the doors that only open one way.*

In a 45 minute round this saves real time. Do not debate a page size for five minutes. Do spend time on where data lives and how pages render.

---

## 5. Saying It Out Loud in the Round

The same knowledge can sound weak or strong depending on how you say it. Imagine the interviewer asks how the product listing page should render.

- **A Weak Answer**: Server rendering is better for SEO so I would use Next.js. It is what most companies use now.
- **A Strong Answer**: Most visitors land from search on budget phones so I would send real HTML from the server. That costs server work on every visit and a more complex setup. If this were a logged in dashboard I would render in the browser instead.

The weak answer names a tool and a popular reason. The strong answer names a cost and links the choice to these users. It also says when the other option would win.

> **Golden Rule**
> 
> Never name a choice without naming its cost. A strong answer always says what you pick and why and what you pay for it.

---

## 6. A Real Story: The Attendance App That Flipped Twice

Nagpur is the largest city in the Vidarbha region of Maharashtra. An edtech startup there sells a school app to a few hundred schools across the region. Teachers mark attendance on their own phones and the app sends an SMS to parents of every absent child. Most classrooms have a weak mobile signal.

The first version waited for the server on every tap. A teacher tapped a name and watched a spinner for a second or more before the mark turned green. A class of forty took well over a minute and failed taps had to be redone. Teachers went back to the paper register within a month.

Product manager Amol Wankhede asked for it to feel instant. The second version turned every mark green at once and sent the request in the background. If a request failed nothing happened. The screen still showed green. It felt perfect until parents of present children started getting absence SMS messages. The server treated any child with no mark as absent and about one mark in six never arrived on bad days.

Frontend developer Rohini Gawande realised both versions had made one choice for every action. She split the actions by how much a mistake would hurt.

> 💡 **Step by Step**
> 
> - She listed every action in the app and asked what a wrong guess would cost. A single mark was cheap to fix. Submitting the register sent SMS messages and could not be taken back.
> - Taps on a name now turn green at once and go into a queue stored on the phone.
> - The queue sends marks in order and retries failures. Nothing is ever dropped.
> - A small badge shows how many marks are waiting and changes to all saved when the queue is empty.
> - The Submit button waits until the queue is empty and the server confirms every mark. Only then do the SMS messages go out.
> - She wrote the trade off in the design doc. The queue adds code and storage and the teacher waits once per class at submit.

![Version one waited on every tap. Every mark was correct but it was too slow so teachers quit. Version two was instant and forgot failures. It felt very fast but lost marks and sent wrong SMS. Version three had instant taps and a careful submit. It was fast and correct and paid with a queue and more code](../images/thinking-in-trade-offs-on-the-frontend/story.png)

*The third version did not pick a side. It picked per action.*

Marking a class went back to the speed of paper. Wrong absence SMS stopped completely. Teachers who had left the app came back within a term because it was faster than the register and it never lied.

---

## 7. Replay All Three Versions in JavaScript

This demo replays one class on a flaky network. It runs the three versions from the story and counts how long the teacher waits and what goes wrong. A fake clock keeps the output the same on every run.

The code needs Node.js 18 or newer and uses no packages.

```js
const STUDENTS = 40;
const ABSENT = new Set([4, 12, 19, 27, 33, 38]);
const TAP_GAP_S = 1.5;
const TRIP_S = 0.8;

function makeNetwork() {
  let sent = 0;
  return { send: () => ++sent % 6 !== 0, get sent() { return sent; } };
}

function makeServer() {
  const marks = new Map();
  return {
    save: (roll, present) => marks.set(roll, present),
    wrongSms: () => [...Array(STUDENTS).keys()].map((i) => i + 1).filter((roll) => !ABSENT.has(roll) && marks.get(roll) !== true).length,
  };
}

function waitOnEveryTap() {
  const net = makeNetwork();
  const server = makeServer();
  let clock = 0;
  let stuck = 0;
  for (let roll = 1; roll <= STUDENTS; roll++) {
    clock += TAP_GAP_S;
    let ok = false;
    while (!ok) {
      ok = net.send();
      clock += TRIP_S;
      stuck += TRIP_S;
    }
    server.save(roll, !ABSENT.has(roll));
  }
  clock += TRIP_S;
  stuck += TRIP_S;
  return { clock, stuck, lost: 0, sms: server.wrongSms() };
}

function instantAndForget() {
  const net = makeNetwork();
  const server = makeServer();
  let clock = 0;
  let lost = 0;
  for (let roll = 1; roll <= STUDENTS; roll++) {
    clock += TAP_GAP_S;
    if (net.send()) server.save(roll, !ABSENT.has(roll));
    else lost += 1;
  }
  clock += TRIP_S;
  return { clock, stuck: TRIP_S, lost, sms: server.wrongSms() };
}

function instantWithQueue() {
  const net = makeNetwork();
  const server = makeServer();
  let clock = 0;
  let queueFreeAt = 0;
  for (let roll = 1; roll <= STUDENTS; roll++) {
    clock += TAP_GAP_S;
    let t = Math.max(clock, queueFreeAt);
    let ok = false;
    while (!ok) {
      ok = net.send();
      t += TRIP_S;
    }
    server.save(roll, !ABSENT.has(roll));
    queueFreeAt = t;
  }
  const stuck = Math.max(0, queueFreeAt - clock) + TRIP_S;
  return { clock: clock + stuck, stuck, lost: 0, sms: server.wrongSms() };
}

const s = (n) => `${n.toFixed(1)} s`;
console.log(`One class of ${STUDENTS} students, ${ABSENT.size} absent, every 6th request fails, ${TRIP_S} s per request\n`);
console.log(`${"strategy".padEnd(26)}${"register done".padStart(14)}${"teacher stuck".padStart(15)}${"marks lost".padStart(12)}${"wrong SMS".padStart(11)}`);
for (const [name, run] of [
  ["wait on every tap", waitOnEveryTap],
  ["instant and forget", instantAndForget],
  ["instant with a queue", instantWithQueue],
]) {
  const r = run();
  console.log(`${name.padEnd(26)}${s(r.clock).padStart(14)}${s(r.stuck).padStart(15)}${String(r.lost).padStart(12)}${String(r.sms).padStart(11)}`);
}
```

Save the file as attendance_tradeoff.mjs and run `node attendance_tradeoff.mjs` in a terminal.

```plaintext
One class of 40 students, 6 absent, every 6th request fails, 0.8 s per request

strategy                   register done  teacher stuck  marks lost  wrong SMS
wait on every tap                 98.4 s         38.4 s           0          0
instant and forget                60.8 s          0.8 s           6          5
instant with a queue              61.6 s          1.6 s           0          0
```

Here is what each part of the code does.

1. **makeNetwork.** Fails every sixth request so the bad days are easy to repeat.
2. **makeServer.** Stores marks and counts children who were present but would get an absence SMS.
3. **waitOnEveryTap.** Blocks the teacher on every request and retries until it succeeds.
4. **instantAndForget.** Never blocks and drops any request that fails.
5. **instantWithQueue.** Never blocks on a tap. A queue retries failures and the submit waits for the queue to drain.

Read the table one row at a time. Waiting on every tap was correct and kept the teacher stuck for 38.4 s. Instant and forget took no waiting but lost six marks and sent five wrong SMS messages. The queue finished in 61.6 s with 1.6 s of waiting and no mistakes. It paid for that with more code and not with the teacher's time.

Try these changes yourself to see how the balance moves.

1. Make every request succeed and notice that instant and forget now looks perfect. That is why the bug hid in office testing.
2. Raise TRIP_S to 2 seconds and compare how much worse waiting on every tap becomes.
3. Make every third request fail and check that the queue still loses nothing.

---

## 8. Common Mistakes

These habits make an answer sound unsure or one sided.

- Presenting one option as best with no cost attached.
- Saying it depends and stopping there without saying on what.
- Picking a tool because it is popular or because you used it last.
- Applying one rule to every action in the app.
- Spending five minutes on a choice that is easy to change later.
- Weighing costs without looking back at the target profile.

---

## 9. Interview Questions

These questions check whether you can weigh choices and not just name them.

| Question | Short Answer |
|---|---|
| What is a trade off in frontend design? | A choice where you gain on one axis such as speed and give up some of another such as memory or correctness. |
| When is an optimistic update a good idea? | When a wrong guess is cheap to fix such as a like or a chat message. |
| When should the screen wait for the server? | When a wrong guess costs money or trust such as a payment or an exam submission. |
| What is a reversible decision? | A choice that is cheap to change later. Decide it quickly and move on. |
| How do you make it depends a good answer? | Say what it depends on and which option wins in each case. |
| What should every trade off statement include? | The choice and the reason and the cost and when you would switch. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Every frontend choice gains on one axis and pays on another.
- Name two or three options and say what each one costs.
- Tie the choice to the requirements and the target profile.
- Judge each user action by how much a wrong result would hurt.
- Decide easy to undo choices quickly and slow down for hard ones.
- Name the point where the other option would win.

The next lesson **Common Mistakes in Frontend Design Rounds** collects the errors that cost candidates the most and shows how to recover from each one.
