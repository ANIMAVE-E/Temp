# The RADIO Framework

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/the-radio-framework

A frontend design round gives you a vague prompt and 45 minutes. Without a plan most people start wherever their mind lands first. Some draw boxes for twenty minutes. Some start writing a component. Then the clock runs out before they say a word about performance or accessibility. The **RADIO framework** is a fixed path through the round. It stands for Requirements and Architecture and Data model and Interface and Optimizations. You walk the five steps in order and every row of the scorecard gets something to write about.

![Requirements decide what to build. Architecture draws the component tree. The data model lists what the client keeps. Interface defines the contracts. Optimizations cover speed and access. The round ends with a summary of the main trade offs](../images/the-radio-framework/overview.png)

*Five steps in a fixed order and a short summary at the end.*

This lesson explains each letter and what it leaves on the whiteboard. You will get a time plan for a 45 minute round and see what to do when the interviewer jumps ahead. Then you will read how one candidate lost a round to the clock and won the next one with RADIO. A small JavaScript planner at the end turns the time plan into clock times and replays both rounds.

---

## 1. Understanding the RADIO Framework

These words appear throughout this lesson and the rest of the course.

- **Framework:** A fixed order of steps you can follow under pressure. It tells you what to do next when your mind goes blank.
- **Requirements:** What the feature must do and who uses it on which devices.
- **Architecture:** How the screen splits into components and which component owns which data.
- **Data model:** The fields the client keeps in memory or in storage for this feature.
- **Interface:** The contracts. That means the props between components and the API calls between client and server.
- **Optimizations:** Everything that makes a working design good. Speed on slow phones and accessibility and offline behaviour and security all live here.
- **Timebox:** A fixed number of minutes you allow for one step before you move on.

> 💡 **Think of It Like This**
> 
> Watch a good neighbourhood tailor stitch a kurta for a wedding. He never picks up the scissors first. He asks about the occasion and the date and then takes measurements. That is requirements.
> 
> Next he sketches the pieces on brown paper. Front panel and back panel and two sleeves and a collar. That is architecture. He writes every measurement in his notebook against the customer's name. That is the data model.
> 
> Then he decides where the pieces join and how wide each seam is. If the sleeve and the shoulder disagree on size the kurta will not fit. Those seams are the interface between the pieces. Last he adds a soft lining and doubles the stitches where the cloth pulls and calls the customer for a trial. Those are the optimizations.
> 
> **A tailor who cuts before measuring wastes the cloth. A candidate who draws components before asking questions wastes the round.**

---

## 2. The Five Steps One by One

Each letter answers one question. Together they cover every area an interviewer scores.

| Step | The Question It Answers | What to Cover |
|---|---|---|
| Requirements | What exactly are we building and for whom? | Core features and users and devices and network and what is out of scope |
| Architecture | How does the screen split into parts? | A component tree and the owner of each piece of state and how data flows |
| Data model | What does the client need to remember? | Fields and their types and where they live such as memory or local storage |
| Interface | How do the parts talk to each other? | Component props and API endpoints and request and response shapes |
| Optimizations | How do we make it fast and safe and usable by everyone? | Performance and accessibility and offline support and security and edge cases |

The order matters. You cannot pick components before you know the features. You cannot shape an API before you know what data the screen holds. Each step feeds the next one.

---

## 3. What Each Step Leaves on the Board

A good habit is to finish every step with something written down. The interviewer can glance at the board and see your progress at any moment.

![Requirements leave a short list of features and limits. Architecture leaves a component tree with data owners. The data model leaves a table of fields. Interface leaves props and API calls with their shapes. Optimizations leave fixes for speed and access and failure](../images/the-radio-framework/outputs.png)

*Every step ends with something the interviewer can see.*

By minute 42 the board holds the whole design in five small blocks. Your summary at the end is just a walk across those blocks from left to right.

> **Golden Rule**
> 
> Never leave a step without writing something on the board. A step that lives only in your head does not exist on the scorecard.

---

## 4. A Time Plan for 45 Minutes

The minutes below are a guide and not a law. Use them to notice when you are drifting.

| Step | Minutes | Signal That You Can Move On |
|---|---|---|
| Requirements | 5 | Core features and users and devices are written down |
| Architecture | 10 | Every box has one job and every piece of state has an owner |
| Data model | 7 | Each field has a type and a reason to exist |
| Interface | 8 | Each API call has a request shape and a response shape |
| Optimizations | 12 | You covered speed and accessibility and what happens on failure |
| Wrap up | 3 | You repeated the two biggest trade offs |

Optimizations get the largest share on purpose. This is where senior candidates separate themselves. It is also the step that disappears first when the early steps take too much time.

---

## 5. A Real Story: The Seat Picker That Ran Out of Time

Meera Thomas had four years of experience building dashboards for a logistics firm in Kochi. She applied for a senior frontend role at a bus ticket booking company in the same city.

The prompt was to design the seat selection screen for their app. Meera asked one question about sleeper buses and started drawing. She spent twenty four minutes on the seat grid and its components. She was proud of how neat the tree looked. The data model took another fourteen minutes. She was halfway through the API when the interviewer said time was up.

His last question was what happens when two people tap the same seat at the same moment. Meera had no time to answer. The feedback said clean components but no depth and poor time management.

![In the first round Meera spent 1 minute on requirements and 24 on architecture and 14 on the data model. Interface was cut off at 6 minutes and optimizations and wrap up were never reached. In the practice round she spent 6 and 10 and 6 and 8 and 12 and 3 minutes](../images/the-radio-framework/two-rounds.png)

*Same prompt. Same person. One round had a plan.*

Her friend Joseph Varghese was a senior engineer at a product company nearby. He taught her RADIO and made her practise the same prompt with a phone timer on the table.

> 💡 **Step by Step**
> 
> - **Requirements.** She asked about seater and sleeper layouts and the upper deck. She asked how many seats one booking can hold and whether most users book on phones. Payment was agreed to be out of scope.
> - **Architecture.** She drew a page that owns the seat map with a deck toggle and a seat grid and a fare summary below it.
> - **Data model.** Each seat got an id and a deck and a price and a status of free or held or booked. The chosen seats lived in one small list.
> - **Interface.** One call loads the seat map. One call holds the chosen seats for ten minutes. A seat that someone else grabbed comes back as a clear error.
> - **Optimizations.** Every seat is a real button with a label like Seat 14 upper window 850 rupees. The map reloads when the user comes back to the tab so a stale seat cannot trick them.
> - **Wrap up.** She named two trade offs. Holding seats early protects the buyer but blocks seats for others. Reloading on return costs a request but saves a failed payment.

Here is the architecture she drew in that practice round. One page owns the seat data and every child only shows it or reports a tap.

![A useSeatHold hook manages the hold and its countdown and feeds SeatSelectionPage. The page owns the seat map and renders DeckToggle and SeatGrid and FareSummary. SeatGrid renders one labelled Seat button per seat](../images/the-radio-framework/seat-tree.png)

*The architecture step of the seat picker in one picture.*

A month later Meera cleared the frontend design round at a hotel booking startup. She said the timer habit mattered more than any single technical idea.

---

## 6. Plan Your Round in JavaScript

This small planner turns the RADIO time plan into real clock times. Then it replays Meera's two rounds and shows which steps ran long and which never got any time.

The code needs Node.js 18 or newer and uses no packages.

```js
const ROUND_MINUTES = 45;
const PLAN = [
  ["Requirements", 5],
  ["Architecture", 10],
  ["Data model", 7],
  ["Interface", 8],
  ["Optimizations", 12],
  ["Wrap up", 3],
];

function clock(start, minutes) {
  const [h, m] = start.split(":").map(Number);
  const total = h * 60 + m + minutes;
  return `${String(Math.floor(total / 60)).padStart(2, "0")}:${String(total % 60).padStart(2, "0")}`;
}

function printPlan(start) {
  console.log(`RADIO plan for a ${ROUND_MINUTES} minute round starting at ${start}`);
  let used = 0;
  for (const [step, minutes] of PLAN) {
    console.log(`  ${clock(start, used)} to ${clock(start, used + minutes)}  ${step.padEnd(14)} ${String(minutes).padStart(2)} min`);
    used += minutes;
  }
}

function replay(name, wanted) {
  console.log(`\n${name}`);
  let used = 0;
  const missed = [];
  for (const [step, planned] of PLAN) {
    const want = wanted[step] ?? 0;
    const got = Math.max(0, Math.min(want, ROUND_MINUTES - used));
    used += got;
    let status = "on time";
    if (got === 0) {
      status = "never reached";
      missed.push(step);
    } else if (got < want) status = `cut off after ${got} min`;
    else if (got > planned) status = `over by ${got - planned} min`;
    else if (got * 2 <= planned) status = "rushed";
    console.log(`  ${step.padEnd(14)} planned ${String(planned).padStart(2)}  spent ${String(got).padStart(2)}  ${status}`);
  }
  console.log(`  steps with no time left: ${missed.join(", ") || "none"}`);
}

printPlan("11:00");
replay("First round with no plan", { Requirements: 1, Architecture: 24, "Data model": 14, Interface: 9, Optimizations: 12, "Wrap up": 3 });
replay("Practice round with RADIO", { Requirements: 6, Architecture: 10, "Data model": 6, Interface: 8, Optimizations: 12, "Wrap up": 3 });
```

Save the file as radio_plan.mjs and run `node radio_plan.mjs` in a terminal.

```plaintext
RADIO plan for a 45 minute round starting at 11:00
  11:00 to 11:05  Requirements    5 min
  11:05 to 11:15  Architecture   10 min
  11:15 to 11:22  Data model      7 min
  11:22 to 11:30  Interface       8 min
  11:30 to 11:42  Optimizations  12 min
  11:42 to 11:45  Wrap up         3 min

First round with no plan
  Requirements   planned  5  spent  1  rushed
  Architecture   planned 10  spent 24  over by 14 min
  Data model     planned  7  spent 14  over by 7 min
  Interface      planned  8  spent  6  cut off after 6 min
  Optimizations  planned 12  spent  0  never reached
  Wrap up        planned  3  spent  0  never reached
  steps with no time left: Optimizations, Wrap up

Practice round with RADIO
  Requirements   planned  5  spent  6  over by 1 min
  Architecture   planned 10  spent 10  on time
  Data model     planned  7  spent  6  on time
  Interface      planned  8  spent  8  on time
  Optimizations  planned 12  spent 12  on time
  Wrap up        planned  3  spent  3  on time
  steps with no time left: none
```

Here is what each part of the code does.

1. **PLAN.** The six steps with the minutes each one gets. They add up to 45.
2. **clock.** Adds minutes to a start time such as 11:00 and returns a new clock time.
3. **printPlan.** Prints when each step should start and end.
4. **replay.** Takes how long a candidate wanted to spend on each step. It stops the clock at 45 minutes and labels every step as on time or rushed or over or cut off or never reached.

The first replay shows the real danger. Running long on early steps does not cost those steps anything. It steals from optimizations and the wrap up at the very end where the strongest signals live.

Try these changes yourself to see how the plan reacts.

1. Give Architecture 30 minutes in the first replay and watch Interface drop to never reached.
2. Change the plan to a 60 minute round and spread the extra time across the steps.
3. Add a warning line whenever a step goes over its plan by more than three minutes.

---

## 7. When the Round Does Not Follow the Plan

Real interviewers interrupt. They ask about caching while you are still on requirements. They skip the data model because they care more about rendering. RADIO still helps because you always know where you are.

![A caching question comes at minute 8. Give a short answer in two lines. Note it under the optimizations step. Then go back to the step you were on](../images/the-radio-framework/detour.png)

*Answer briefly and park it and return to your place.*

There are two ways to use a framework in the room.

- **RADIO as a Script**: You recite each step even when the interviewer wants to talk about another topic. You refuse to talk about caching until minute 30. The interviewer feels ignored and the round feels robotic.
- **RADIO as a Map**: You follow the order by default and bend it when asked. A detour gets a brief answer and the details get parked. You say where you are so the interviewer can follow along.

Some prompts also need a different balance. A small widget such as a star rating needs very little data model. A news feed needs a lot. Move minutes between steps but never drop one completely.

---

## 8. Common Mistakes

These mistakes break the framework even when candidates know the five letters by heart.

- Spending one minute on requirements because the prompt looks obvious.
- Drawing a perfect component tree and running out of time for depth.
- Treating Interface as only the server API and forgetting component props.
- Saving accessibility and failure cases for the last thirty seconds.
- Following RADIO so strictly that interviewer questions get ignored.
- Ending the round in silence instead of with a summary.

> **Golden Rule**
> 
> Watch the clock at every step change. If you are behind then shorten the step you are on and never the last one.

---

## 9. Interview Questions

These questions check whether the framework is clear in your head.

| Question | Short Answer |
|---|---|
| What does RADIO stand for? | Requirements and Architecture and Data model and Interface and Optimizations. |
| Why does the order matter? | Each step feeds the next. You need features before components and data before API shapes. |
| What belongs under Interface? | Props between components and API calls between the client and the server. |
| Which step usually gets the most time? | Optimizations. It holds performance and accessibility and offline and security. |
| What do you do when the interviewer jumps ahead? | Answer briefly and write it under the right step and return to where you were. |
| How do you end a RADIO round? | Walk across the board and repeat the two biggest trade offs. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- RADIO is a fixed path through a frontend design round.
- Requirements come first and decide what to build.
- Architecture is the component tree with clear data owners.
- The data model lists what the client keeps and Interface covers props and server calls.
- Optimizations get the most time and hold the strongest senior signals.
- Every step leaves something on the board and the round ends with a summary.
- Use RADIO as a map and not as a script.

The next lesson **Clarifying Questions to Ask First** shows exactly what to ask in the first five minutes so the R in RADIO is done well.
