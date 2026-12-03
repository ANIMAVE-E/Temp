# Common Mistakes in Frontend Design Rounds

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/common-mistakes-in-frontend-design-rounds

Most candidates who fail a frontend design round knew enough to pass it. They knew about pagination and lazy loading and error states. The knowledge simply never reached the whiteboard at the right moment or in the right form. The mistakes that sink them are patterns. They repeat across companies and levels and they are easy to spot once you know their names. Learn them in advance and you avoid most of them. Learn how to recover and the rest cost you a minute instead of the offer.

![At the start candidates draw before asking or ask twenty questions. In the middle they drift into servers or skip loading and error states. At the end they list buzzwords with no reasons or give no summary. All through the round they ignore hints and go quiet](../images/common-mistakes-in-frontend-design-rounds/overview.png)

*Each part of the round has its own traps. Two of them follow you all the way.*

This lesson walks through the most common mistakes at each stage of the round and the fix for each one. It also gives you short recovery lines you can say in the room when you catch yourself. You will read how a mock round in Coimbatore exposed six mistakes in one candidate who knew every answer. A JavaScript demo at the end scans the log of a mock round and flags the mistakes in it.

---

## 1. Understanding Design Round Mistakes

A few words make it easier to talk about what goes wrong.

- **Hint:** A question from the interviewer that points at something your design missed.
- **Backend drift:** Sliding into servers and databases and load balancers in a round about the client.
- **Buzzword answer:** Naming a technique without the problem it solves on this screen.
- **Rabbit hole:** A detail that eats several minutes and changes nothing in the design.
- **Recovery line:** One short sentence that names your own slip and moves the round forward.

> 💡 **Think of It Like This**
> 
> Think about driving to a friend's new flat in a part of the city you do not know. The map app is on. You miss a turn. The app does not scold you. It says rerouting and shows a new path within seconds. You lose a minute and not the evening.
> 
> The drivers who end up lost are the ones who ignore the voice. It says turn left in 200 metres and they keep going straight because they are sure they know better.
> 
> **A missed turn is a mistake in the round. Saying rerouting is your recovery line. The voice telling you to turn is the interviewer's hint. Nobody fails for one missed turn. People fail for ignoring the voice.**

---

## 2. Mistakes at the Start

The first five minutes set up everything that follows. Mistakes here spread into every later step.

| Mistake | What It Looks Like | The Fix |
|---|---|---|
| Drawing before asking | A component appears on the board in the second minute | Ask about users and devices and network and core features first |
| Asking twenty questions | Ten minutes pass and nothing is designed | Ask five or six questions that change the design and assume the rest out loud |
| Not writing answers down | You forget the network answer by minute twenty | Keep a short requirements list in one corner of the board |
| Assuming a laptop user | Hover menus and wide tables on a phone first product | Write the target device next to the requirements |

Notice that the first two mistakes are opposites. One skips the questions and the other hides behind them. The goal is a short list of questions where each answer would change what you draw.

---

## 3. Mistakes in the Middle

The architecture and data steps are where most of the design lives. They are also where frontend candidates most often wander off the topic.

| Mistake | How It Shows Up | Better Move |
|---|---|---|
| Backend drift | Load balancers and database shards for a comment widget | Treat the API as a black box and design the client side of it |
| One giant component or forty tiny ones | A single Page box or a tree too deep to explain | Split by job and data owner and stop at a level you can talk through |
| A global store for everything | The open state of one dropdown lives in the app store | Keep state in the lowest component that needs it |
| Only the happy path | No word about loading or empty or error screens | Give every list and every action its loading and empty and error states |

Backend drift deserves extra care because it feels productive. You are saying correct things. They just score nothing in a round that grades the client.

---

## 4. Mistakes at the End

Optimizations and the wrap up are where senior candidates stand out. They are also where tired candidates fall back on lists.

| Mistake | Sign on the Board | What to Do Instead |
|---|---|---|
| Buzzword lists | Lazy loading and memoization and a CDN in one breath | Name one problem and then the technique that solves it |
| Polishing the small cost | Memoizing every component while a 2 MB image loads | Find the biggest cost first and fix that |
| Skipping accessibility and security | No keyboard support and user text rendered as HTML | Give each one at least a sentence in every round |
| No summary | Time runs out in the middle of a sentence | Keep the last three minutes for the main trade offs |

The buzzword list is the most common mistake of all. Compare these two answers to the same question about a product page.

- **Buzzword Answer**: For performance I would use lazy loading and memoization and code splitting and a CDN and a service worker.
- **Grounded Answer**: The product page has twelve photos and most users are on 4G phones. So I would load the first photo at once and lazy load the rest as they scroll near. That cuts the first load by most of its bytes.

The second answer uses one technique and sounds far more senior. Every optimization should start with the problem it solves.

---

## 5. Mistakes All Through the Round

Two mistakes can happen at any minute. Both are about listening and talking rather than knowledge.

- **Ignoring a hint.** The interviewer asks what about users on slow networks. The candidate says okay and keeps drawing the progress bar.
- **Going quiet.** Three minutes of silent drawing leave the interviewer with nothing to write down.
- **Defending a slip.** The candidate argues for a weak choice after a hint instead of improving it.
- **Falling into a rabbit hole.** Ten minutes on the exact animation curve of a modal.

Hints are the most expensive to miss. An interviewer rarely asks a random question. When they ask about something it usually means your design is missing it and they are giving you a chance to add it.

![The interviewer asks what about 3G users. Hear it as a pointer and not a side question. Say what the design missed. Change the design on the board. Then return to the step you were on](../images/common-mistakes-in-frontend-design-rounds/hint.png)

*A hint is a free point. Pick it up and carry on.*

---

## 6. How to Recover in the Room

Everyone makes some of these mistakes under pressure. What separates candidates is how quickly they notice and correct course. A short honest sentence works far better than pretending nothing happened.

| When You Notice | Say Something Like |
|---|---|
| You started drawing too early | Let me step back for two minutes and confirm who uses this and on what devices. |
| You have been quiet for a while | Let me talk through what I am drawing so you can follow along. |
| The interviewer gave a hint | Good point. My design does not handle slow networks yet. Here is what I would change. |
| You are deep in a detail | I am spending too long here. Let me park this and come back if we have time. |
| You drifted into the backend | I will treat the server as given and focus on how the client uses it. |

> **Golden Rule**
> 
> A mistake you name and fix in the room costs you a minute. A mistake you defend costs you the round.

---

## 7. A Real Story: The Mock Round That Found Six Mistakes

Coimbatore has a large community of engineers who work for product companies from home or from local offices. Senior frontend engineer Kavitha Ramasamy runs weekend mock design rounds for a small group of them.

Vignesh Palanisamy joined the group after failing three real frontend design rounds in two months. He had four years of React experience. The feedback each time was vague. Lacked depth said one. Hard to follow said another. He was sure he simply needed to study more topics.

Kavitha gave him a prompt from a real loan app. Design the step where a borrower uploads documents. She kept a log with the minute of every slip. When the round ended she showed him the log.

![At minute 2 he drew the drop zone before any question. At minute 9 he heard the 3G hint and kept drawing. At minute 15 he put upload progress in a global store. At minute 22 there was no state for a rejected file. At minute 30 he listed five buzzwords with no reasons. At minute 44 time ran out with no summary](../images/common-mistakes-in-frontend-design-rounds/story.png)

*Six slips in one round. None of them was a gap in knowledge.*

Vignesh knew the answer to every one. He knew how to compress a photo before upload. He knew rejected files need a clear reason. He had simply never practised saying those things at the right moment.

> 💡 **Step by Step**
> 
> - He wrote the four start questions on a sticky note and asked them before touching the marker.
> - Every question from the interviewer became a hint that he answered on the board.
> - He kept state local unless two distant components needed it.
> - For every list and action he said what the user sees while waiting and when nothing comes back and when it fails.
> - He banned himself from naming any technique without the word because in the same sentence.
> - He kept the last three minutes for a summary and set a silent timer to remind him.

Three weekends later his mock round had no slips worth logging. His next real round was for a frontend role at a product company and he got the offer. The feedback said clear structure and good use of hints.

---

## 8. Find Mistakes in a Round Log

This demo turns Kavitha's method into code. It reads a short log of a mock round and flags five of the mistakes from this lesson. It runs on Vignesh's first round and on a later practice round.

The code needs Node.js 18 or newer and uses no packages.

```js
const BUZZWORDS = ["lazy loading", "memoization", "cdn", "code splitting", "service worker", "virtualization", "debounce"];

const ROUND_ONE = [
  { min: 0, who: "interviewer", text: "Design the document upload step for our loan app" },
  { min: 2, who: "me", kind: "draw", text: "drop zone component with drag and drop" },
  { min: 6, who: "me", text: "Should it accept PDF files?" },
  { min: 9, who: "interviewer", text: "Many of our users are on 3G in small towns", hint: ["3g", "slow", "network", "compress"] },
  { min: 10, who: "me", kind: "draw", text: "animated progress bar with percentage" },
  { min: 15, who: "me", kind: "draw", text: "global store that holds upload progress" },
  { min: 30, who: "me", text: "For performance I would add lazy loading and memoization and a CDN and code splitting and a service worker" },
  { min: 44, who: "me", text: "I think that covers the main parts" },
];

const ROUND_TWO = [
  { min: 0, who: "interviewer", text: "Design the document upload step for our loan app" },
  { min: 1, who: "me", text: "Which devices do most borrowers use and how good is their network?" },
  { min: 4, who: "me", kind: "draw", text: "upload step with camera capture and file picker" },
  { min: 9, who: "interviewer", text: "Many of our users are on 3G in small towns", hint: ["3g", "slow", "network", "compress"] },
  { min: 10, who: "me", text: "Then I will compress photos on the phone before upload because 3G makes a 4 MB photo take minutes" },
  { min: 21, who: "me", text: "A rejected file shows the reason and a retry button and keeps the other files" },
  { min: 31, who: "me", text: "I would lazy load the preview images because a borrower may add ten photos" },
  { min: 42, who: "me", text: "To sum up the main trade off is upload speed against photo quality" },
];

const RULES = [
  {
    name: "Designed before asking",
    find: (log) => {
      const ask = log.find((l) => l.who === "me" && l.text.endsWith("?"));
      const draw = log.find((l) => l.kind === "draw");
      return draw && (!ask || draw.min < ask.min) ? [[draw.min, `drew "${draw.text}" before the first question`]] : [];
    },
  },
  {
    name: "Hint ignored",
    find: (log) =>
      log
        .filter((l) => l.hint)
        .filter((h) => !log.some((l) => l.who === "me" && l.min > h.min && l.min <= h.min + 3 && h.hint.some((k) => l.text.toLowerCase().includes(k))))
        .map((h) => [h.min, `"${h.text}" got no reply about it`]),
  },
  {
    name: "Buzzwords without reasons",
    find: (log) =>
      log
        .filter((l) => l.who === "me")
        .map((l) => [l, BUZZWORDS.filter((b) => l.text.toLowerCase().includes(b)).length])
        .filter(([l, n]) => n >= 3 && !/because/i.test(l.text))
        .map(([l, n]) => [l.min, `named ${n} techniques and gave no reason`]),
  },
  {
    name: "No failure states",
    find: (log) => (log.some((l) => l.who === "me" && /error|fail|retry|reject/i.test(l.text)) ? [] : [["end", "nothing about errors or retries"]]),
  },
  {
    name: "No summary",
    find: (log) => (log.some((l) => l.who === "me" && l.min >= 40 && /trade off|to sum up/i.test(l.text)) ? [] : [["end", "no trade offs said after minute 40"]]),
  },
];

function review(title, log) {
  console.log(title);
  const found = RULES.flatMap((rule) => rule.find(log).map(([min, detail]) => ({ min, name: rule.name, detail })));
  for (const f of found) {
    const when = typeof f.min === "number" ? `minute ${f.min}` : f.min;
    console.log(`  ${when.padEnd(10)} ${f.name.padEnd(27)} ${f.detail}`);
  }
  console.log(`  ${found.length} mistakes found\n`);
}

review("MOCK ROUND ONE", ROUND_ONE);
review("MOCK ROUND TWO", ROUND_TWO);
```

Save the file as round_review.mjs and run `node round_review.mjs` in a terminal.

```plaintext
MOCK ROUND ONE
  minute 2   Designed before asking      drew "drop zone component with drag and drop" before the first question
  minute 9   Hint ignored                "Many of our users are on 3G in small towns" got no reply about it
  minute 30  Buzzwords without reasons   named 5 techniques and gave no reason
  end        No failure states           nothing about errors or retries
  end        No summary                  no trade offs said after minute 40
  5 mistakes found

MOCK ROUND TWO
  0 mistakes found
```

Here is what each part of the code does.

1. **ROUND_ONE and ROUND_TWO.** Logs of two mock rounds with the minute and the speaker and what was said or drawn.
2. **RULES.** Five checks. Each one returns the minute and a short detail for every mistake it finds.
3. **Hint ignored.** Looks for a reply that mentions the hint within three minutes.
4. **Buzzwords without reasons.** Flags any line with three or more techniques and no because.
5. **review.** Runs every rule on a log and prints what it found.

The first round shows five mistakes and the second shows none. The script missed the global store slip at minute 15. Some mistakes need a human to judge them and no keyword check will catch every one. The script is still a useful habit. Write a rough log after every mock round and check it the same way.

Try these changes yourself.

1. Remove the because from the minute 31 line in ROUND_TWO and see which rule fires.
2. Move the hint reply in ROUND_TWO from minute 10 to minute 14 and watch it count as ignored.
3. Add a rule that flags any line mentioning a load balancer as backend drift.

---

## 9. Mistakes When Fixing Mistakes

Candidates who study this list sometimes swing too far the other way.

- Asking every question from a memorised list even when the prompt already answers it.
- Apologising at length for each slip instead of saying one line and moving on.
- Treating every interviewer question as a hint and redesigning everything.
- Saying because after every technique with a reason that does not fit this screen.
- Reciting a script so rigid that the round feels robotic.

---

## 10. Interview Questions

These questions check whether you can spot and fix these mistakes.

| Question | Short Answer |
|---|---|
| What is backend drift? | Spending a frontend round on servers and databases instead of the client. |
| How should you treat a question from the interviewer? | As a hint that your design is missing something. Add it on the board. |
| What is wrong with a buzzword list? | It names techniques without the problem they solve so it shows no judgement. |
| What should you do when you catch a mistake? | Name it in one sentence and correct course. Do not defend it. |
| Why is asking twenty questions a mistake? | It burns design time. Ask the few that change the design and state the rest as assumptions. |
| Which states do most candidates forget? | Loading and empty and error states for each list and action. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- Most failed rounds come from known patterns and not missing knowledge.
- At the start ask a short list of questions and write the answers down.
- In the middle stay on the client and give every list its waiting and failure screens.
- At the end tie every optimization to a problem and keep time for a summary.
- Hear questions from the interviewer as hints and act on them.
- Name a slip in one sentence and move on.

The next lesson **Time Management in a 45 Minute Round** shows how to keep each step on schedule so the end of the round never gets squeezed.
