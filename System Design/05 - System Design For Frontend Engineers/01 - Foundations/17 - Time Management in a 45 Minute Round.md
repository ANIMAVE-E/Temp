# Time Management in a 45 Minute Round

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/time-management-in-a-45-minute-round

A frontend design round is short. The calendar invite says 45 minutes but the design part is shorter than that. Introductions take a few minutes. Many interviewers keep the last five minutes for your questions. What remains is closer to 35 minutes and the strongest signals sit in the last third of it. That is where optimizations and trade offs live. Candidates rarely fail because they know too little. Many fail because the clock ran out before they could show what they knew.

![One 45 minute interview splits into intro and small talk of about 5 minutes and your design time of about 35 minutes and your questions of about 5 minutes](../images/time-management-in-a-45-minute-round/overview.png)

*Plan for the 35 minutes you actually get and not the 45 on the invite.*

This lesson shows where the minutes really go and how to track them with three checkpoints instead of a stopwatch. You will learn the common places where time leaks away and the moves that win it back when you fall behind. Then you will read how a candidate in Visakhapatnam lost a round to minutes she never knew she had lost. A small JavaScript demo at the end redoes a time plan on the fly when one step overruns.

---

## 1. Understanding Time in a Design Round

These words make it easier to plan and talk about time.

- **Design time:** The minutes you actually spend designing after introductions and before your own questions.
- **Checkpoint:** A planned moment when you glance at the clock and compare it with your plan.
- **Time sink:** Anything that eats minutes without adding to the design such as aligning boxes.
- **Catch up move:** A way to finish a step faster when you are behind without skipping it.
- **Depth topic:** One hard part of the design that you explore properly for several minutes such as performance or accessibility.
- **Parking lot:** A corner of the board where you note topics to return to if time allows.

> 💡 **Think of It Like This**
> 
> Think about a team batting second in a T20 match with 180 to chase. The batters do not wait for the last over to think about the target. They glance at the scoreboard after every over and check the required rate.
> 
> If the first ten overs go slowly they change the plan right away. They take a few more risks in the middle overs so the last over is not an impossible task. A team that ignores the scoreboard until the eighteenth over usually loses even with good batters.
> 
> **The overs are your minutes. The required rate is the time left for the steps still to come. Glancing at the scoreboard after every over is a checkpoint. Changing the plan in the middle overs is a catch up move.**

---

## 2. Where the 45 Minutes Really Go

The exact split varies by company and by interviewer. This pattern is common enough to plan around.

| Part | Typical Minutes | What Happens |
|---|---|---|
| Introductions | 2 to 6 | Names and your current role and sometimes a recent project |
| Requirements | 4 to 6 | Your questions about users and devices and features |
| Core design | 18 to 22 | Component tree and data model and API |
| Depth topics | 6 to 10 | Two or three hard parts such as performance or accessibility |
| Summary | 2 to 3 | The main trade offs and what you would build next |
| Your questions | 3 to 5 | Questions you ask about the team and the role |

So plan for about 35 minutes of design. If the interviewer skips the small talk you have a few spare minutes for deeper optimizations. That is a much better surprise than finding out you had less time than you thought.

---

## 3. Three Checkpoints Instead of a Stopwatch

Tracking six steps minute by minute is too much to juggle while you think. Three checkpoints are enough. Note the clock when the prompt is given and write three times in a corner of the board.

![At minute 0 note the clock. By minute 13 requirements and the component tree are on the board. By minute 24 the data model and API are on the board. At minute 32 start the summary](../images/time-management-in-a-45-minute-round/checkpoints.png)

*Three glances at the clock keep the whole round on track.*

If the prompt arrives at 4:07 the corner of the board reads as follows.

```plaintext
4:20  requirements and component tree done
4:31  data model and API done
4:39  start the summary
```

Use clock times and not minutes from the start. Doing subtraction under pressure is one more thing to get wrong. In a video round keep the clock where you can see it without searching for it.

---

## 4. Where Minutes Leak Away

Most lost time does not feel lost in the moment. It feels like careful work.

| Time Sink | How It Steals Minutes | What to Do Instead |
|---|---|---|
| Neat diagrams | Aligning boxes and picking colours in an online whiteboard | Plain rectangles and arrows and no colours |
| Long requirement lists | Twelve questions where five would change the design | Ask the questions that change what you draw |
| Debating small choices | Five minutes on page size 20 or 30 | Pick a sensible default and say it can change |
| Writing real code | Typing a full component during a design round | Sketch the props or the data shape in a few lines |
| Silent waiting | Pausing for approval after every box | Say what you are drawing and keep moving |
| One topic that never ends | Fifteen minutes on one animation | Give each depth topic a few minutes and then move on |

Online whiteboards deserve a special warning. Dragging and resizing shapes is far slower than drawing on a real board. Practise with the same tool you expect in the interview so the tool is not a surprise.

---

## 5. What to Do When You Fall Behind

Falling behind is normal. Interviewers interrupt and some prompts need more setup. What matters is noticing early and cutting from the right place.

![At each checkpoint compare the clock with the plan. When behind say so and shrink the middle steps. When on time carry on with the plan. When ahead go deeper where the interviewer leans. Never cut the depth topics or the summary](../images/time-management-in-a-45-minute-round/behind.png)

*Behind means shrink the middle. Ahead means go deeper.*

1. **Say it out loud.** I am a little behind so I will keep the data model to one table. Interviewers respect that honesty.
2. **Shrink a step to one thing on the board.** One table of fields or two key API calls is often enough.
3. **Park the details.** Write the topic in the parking lot and promise to come back if time allows.
4. **Cut from the middle.** Depth topics and the summary hold the strongest signals so protect them.
5. **Choose two depth topics and not five.** Two done well beat a list of five done in one line each.

Some interviewers drive the round with their own questions. Then time management means keeping your answers short. Give the short answer in about thirty seconds and then offer more. Would you like me to go deeper here or move on? That one line hands the clock back to the interviewer without losing control of it.

- **Cutting From the End**: The plan is never changed. Every step runs a little long and the optimizations and summary simply never happen. The interviewer remembers a design with no depth.
- **Cutting From the Middle**: The candidate notices at a checkpoint and shortens the data model and the API step. The depth topics and summary still happen. The interviewer remembers depth and good judgement.

> **Golden Rule**
> 
> Cut from the middle and never from the end. The depth topics and the summary are where a round is won.

---

## 6. A Real Story: The 45 Minutes That Were Really 34

Visakhapatnam has one of the busiest ports on the east coast of India. Lahari Naidu worked as a frontend developer at a logistics company there. She applied for a frontend role at a company that makes project tracking software and got a video design round.

The prompt was to design the notification panel. She had practised a 45 minute plan many times. The interviewer spent the first six minutes on introductions and her current project. Near the end he said they should leave five minutes for her questions. Her 45 minutes had become 34 and she only realised it when he said so.

Four more minutes went into the online whiteboard. She aligned boxes and gave each layer its own colour. When the round ended she was still on the API. She never talked about grouping noisy notifications or keyboard access to the panel. The feedback said good structure but no depth.

![She planned no intro and got 6 minutes. She planned 45 minutes of design and got 34. She planned no time for her questions and they took 5 minutes. She planned 12 minutes of optimizations and never reached them](../images/time-management-in-a-45-minute-round/story.png)

*The plan was built for a round that did not exist.*

Her colleague Praneeth Varma had done many such rounds. He helped her rebuild the plan around the minutes she would really have.

> 💡 **Step by Step**
> 
> - She planned for a 35 minute design and noted the clock the moment the prompt was given.
> - She wrote three checkpoint times in a corner of the board before drawing anything.
> - She used only plain rectangles and arrows. No colours and no alignment.
> - At each checkpoint she glanced at the clock and said out loud whether she was on time.
> - When behind she shortened the data model and the API and kept the depth topics.
> - For common prompts she chose two likely depth topics in advance.

Two weeks later she had a similar round at another company. The introductions took four minutes and she was five minutes behind at her second checkpoint. She said so and kept the API to two calls. She still had eight minutes for two depth topics and three for her summary. She got the offer.

---

## 7. Redo the Plan in JavaScript

This demo takes a 35 minute plan and redoes it when one step runs long or short. It compares keeping the old plan with cutting from the middle.

The code needs Node.js 18 or newer and uses no packages.

```js
const DESIGN_MINUTES = 35;

const PLAN = [
  { step: "Requirements", minutes: 5, floor: 3 },
  { step: "Architecture", minutes: 8, floor: 5 },
  { step: "Data model", minutes: 5, floor: 2 },
  { step: "Interface", minutes: 6, floor: 3 },
  { step: "Depth topics", minutes: 8, floor: 6 },
  { step: "Summary", minutes: 3, floor: 3 },
];

const CUT_ORDER = ["Data model", "Interface", "Architecture", "Depth topics"];

function replan(stepsDone, now) {
  const left = PLAN.slice(stepsDone).map((s) => ({ ...s, was: s.minutes }));
  const available = DESIGN_MINUTES - now;
  let over = left.reduce((sum, s) => sum + s.minutes, 0) - available;
  if (over < 0) left.find((s) => s.step === "Depth topics").minutes -= over;
  for (const name of CUT_ORDER) {
    const s = left.find((x) => x.step === name);
    if (!s || over <= 0) continue;
    const cut = Math.min(over, s.minutes - s.floor);
    s.minutes -= cut;
    over -= cut;
  }
  return left;
}

function keepPlan(stepsDone) {
  return PLAN.slice(stepsDone).map((s) => ({ ...s, was: s.minutes }));
}

function show(title, steps, now) {
  console.log(title);
  let t = now;
  for (const s of steps) {
    const end = t + s.minutes;
    const note = s.minutes === s.was ? "" : `was ${s.was}`;
    const late = end > DESIGN_MINUTES ? "  past the end" : "";
    console.log(`  ${String(t).padStart(2)} to ${String(end).padStart(2)}  ${s.step.padEnd(14)}${String(s.minutes).padStart(3)} min  ${note.padEnd(6)}${late}`.trimEnd());
    t = end;
  }
  console.log("");
}

console.log(`Design time ${DESIGN_MINUTES} minutes. Architecture was planned to end at minute 13.\n`);
show("Architecture ended at minute 21 and the plan was kept", keepPlan(2), 21);
show("Architecture ended at minute 21 and the plan was redone", replan(2, 21), 21);
show("Architecture ended at minute 10 and the plan was redone", replan(2, 10), 10);
```

Save the file as replan.mjs and run `node replan.mjs` in a terminal.

```plaintext
Design time 35 minutes. Architecture was planned to end at minute 13.

Architecture ended at minute 21 and the plan was kept
  21 to 26  Data model      5 min
  26 to 32  Interface       6 min
  32 to 40  Depth topics    8 min          past the end
  40 to 43  Summary         3 min          past the end

Architecture ended at minute 21 and the plan was redone
  21 to 23  Data model      2 min  was 5
  23 to 26  Interface       3 min  was 6
  26 to 32  Depth topics    6 min  was 8
  32 to 35  Summary         3 min

Architecture ended at minute 10 and the plan was redone
  10 to 15  Data model      5 min
  15 to 21  Interface       6 min
  21 to 32  Depth topics   11 min  was 8
  32 to 35  Summary         3 min
```

Here is what each part of the code does.

1. **PLAN.** Six steps with planned minutes and a floor that each step should never go below.
2. **CUT_ORDER.** The steps to shorten first when behind. The summary is not in the list so it is never cut.
3. **replan.** Works out the minutes left. When behind it cuts steps in order down to their floors. When ahead it gives the spare minutes to the depth topics.
4. **keepPlan.** Keeps every remaining step at its planned length as if nobody looked at the clock.
5. **show.** Prints the new schedule with clock minutes and flags any step that runs past the end.

When architecture ends at minute 21 instead of 13 the old plan pushes the depth topics and the summary past the end. That is cutting from the end without meaning to. The redone plan shrinks the data model to 2 minutes and the interface to 3. The depth topics keep 6 minutes and the summary keeps all 3. When architecture ends early the spare 3 minutes go straight to the depth topics.

Try these changes yourself.

1. Make architecture end at minute 25 and see which floors stop the cuts.
2. Set DESIGN_MINUTES to 30 for a round with a long introduction.
3. Add Requirements to CUT_ORDER and decide whether that is ever a good idea.

---

## 8. Common Mistakes

These habits turn a good design into an unfinished one.

- Planning for 45 minutes of design when the round gives about 35.
- Never looking at the clock until the interviewer says time is up.
- Spending minutes on colours and alignment in an online whiteboard.
- Cutting the depth topics and the summary because they come last.
- Falling behind quietly instead of saying so and shrinking a step.
- Giving a five minute answer when the interviewer wanted thirty seconds.

---

## 9. Interview Questions

These questions check whether you can plan and protect your minutes.

| Question | Short Answer |
|---|---|
| How many minutes of design should you plan for in a 45 minute round? | About 35 because of introductions and your own questions at the end. |
| What is a checkpoint? | A planned moment to compare the clock with your plan. Three are enough. |
| Why write clock times and not minutes from the start? | So you do not have to do subtraction under pressure. |
| Which steps should you shorten when you are behind? | The middle ones such as the data model and interface. |
| What should you do with the extra minutes when you are ahead? | Go deeper on the part the interviewer cares about most. |
| How do you handle an interviewer who keeps asking questions? | Give a short answer and then offer to go deeper or move on. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A 45 minute round usually leaves about 35 minutes for the design itself.
- Note the clock at the prompt and write three checkpoint times on the board.
- Plain shapes and short answers save more time than speed.
- When behind say so and shrink the middle steps.
- Protect the depth topics and the summary because they win the round.
- When ahead go deeper where the interviewer leans.

This lesson closes the Foundations module. The next lesson **How a Browser Loads a Page** opens the module on browser internals and follows a page from the address bar to the first pixels on the screen.
