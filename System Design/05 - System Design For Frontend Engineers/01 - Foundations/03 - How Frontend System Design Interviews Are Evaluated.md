# How Frontend System Design Interviews Are Evaluated

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/how-frontend-system-design-interviews-are-evaluated

A frontend design round can feel like an open chat about a screen. It is not. The interviewer is filling in a scorecard while you talk. Every question you ask and every box you draw becomes a note under one of a few fixed areas. At the end those notes turn into a verdict. If you know what the scorecard looks like you can make sure every area gets something to write about.

![The interviewer scores five areas. Requirements and architecture and data and API and depth and communication. Together they lead to a verdict of hire or no hire](../images/how-frontend-system-design-interviews-are-evaluated/overview.png)

*Five areas on the scorecard lead to one verdict.*

This lesson explains the five areas and how the bar rises with seniority. You will read about two candidates who got the same question and opposite results. Then you will run a small script that scores the notes from a mock interview so you can practise against the same scorecard.

---

## 1. Understanding the Scorecard

A few words describe how these rounds are judged.

- **Rubric:** The fixed list of areas the interviewer scores in every frontend design round.
- **Signal:** Something you say or draw that shows skill in one area. Interviewers write signals down as you go.
- **Level:** The seniority of the role being filled. The same answer can pass for one level and fail for another.
- **Verdict:** The final call. Most companies use strong hire or hire or lean no hire or no hire.
- **Red flag:** A signal that pulls the verdict down no matter how good the rest was.

> 💡 **Think of It Like This**
> 
> Think about the driving test at an RTO in India. Reaching the end of the track is not enough to pass. The inspector watches whether you checked the mirrors and used the indicator and stayed inside the lines on the figure of eight.
> 
> Two people can finish the same track. One gets the licence and one is asked to come back next month.
> 
> **Finishing a design is like reaching the end of the track. The interviewer scores how you got there and not only where you ended.**

---

## 2. The Five Areas on the Scorecard

Most companies phrase their rubric differently but it nearly always covers these five areas.

| Area | What They Look For | Weak Signal | Strong Signal |
|---|---|---|---|
| Requirements | You find out what to build before building it | Starts drawing after one line of the prompt | Asks about users and devices and network and the core features |
| Architecture | A clean split of the screen into components | One huge component that does everything | Small components with one owner for each piece of data |
| Data and API | A sensible client data model and server contract | Never says what data the screen needs | Defines the data model and the API calls and pagination |
| Depth | Performance and accessibility and offline and security | Only talks about how it looks | Covers slow phones and keyboard users and network drops |
| Communication | Clear thinking that is easy to follow | Long silences and no summary | Thinks out loud and explains trade offs and sums up |

A strong candidate leaves a clear note in every row. A candidate with one brilliant row and four empty ones rarely passes.

---

## 3. How the Bar Rises With Level

The rubric stays the same across levels. What changes is how much you are expected to do without being asked.

![SDE 1 builds clean components with some help. SDE 2 drives the design and covers performance. Senior engineers raise trade offs and edge cases without being asked. Staff engineers think across teams and products](../images/how-frontend-system-design-interviews-are-evaluated/levels.png)

*Same rubric. A higher bar at each step.*

An SDE 2 who covers performance after a hint can still pass. A senior candidate who needs the same hint usually does not. If you are interviewing for a senior role bring up accessibility and failure cases and trade offs on your own.

---

## 4. A Real Story: Same Question and Two Results

An ecommerce company in Hyderabad was hiring a senior frontend engineer. On the same day two candidates got the same prompt to design the image carousel on a product page.

Rohit Reddy had five years of experience and was proud of his CSS skills. Within three minutes he was writing the slide animation. It looked smooth and he finished the code with time to spare. He never asked how many images a product has or how large they are. He never mentioned mobile data or keyboard users. When the interviewer asked what happens with forty high resolution images on a cheap phone he had no plan.

Ananya Iyer took a different path. She spent the first five minutes on questions and the rest on design. She wrote only a small code sketch at the very end.

![Rohit skipped requirements and jumped to code and covered neither performance nor accessibility. His verdict was no hire. Ananya asked five questions and designed the component API first. She covered lazy loading and preloading and keyboard support and labels. Her verdict was strong hire](../images/how-frontend-system-design-interviews-are-evaluated/scorecard.png)

*The scorecard explains the result better than the code did.*

> 💡 **What Ananya Did Right**
> 
> - She asked how many images a product has and how big they are and whether autoplay is needed.
> - She defined the component API with the images and a start index and a change callback.
> - She loaded only the visible image and preloaded the next one.
> - She made the arrow keys work and gave every image and button a label.
> - She paused autoplay when the user hovered or focused the carousel.
> - She summed up her trade offs in the last two minutes.

Rohit's animation was better than Ananya's sketch. It did not matter. The round was scoring design and Rohit had left most of the scorecard empty.

---

## 5. Red Flags and Green Signals

Some behaviours pull a verdict down fast. Others push it up just as fast.

![Red flags are coding in the first five minutes and one giant component and long silences and naming a library as the answer. Green signals are asking about users and devices and network and a clear owner for each piece of data and thinking out loud and explaining the trade off behind a choice](../images/how-frontend-system-design-interviews-are-evaluated/signals.png)

*Avoid the left column. Aim for the right one.*

Naming a library is not wrong by itself. Saying that you would use a query library to cache server data is fine. Saying only the library name without the idea behind it tells the interviewer nothing.

> **Golden Rule**
> 
> Every area on the scorecard needs at least one clear signal from you. Plan your 45 minutes so none of them stays empty.

---

## 6. Score Your Own Mock Interview

A good way to practise is to write short notes after a mock round and check them against the rubric. This script does exactly that. It looks for key points under each area and prints what you covered and what you missed.

The code needs Node.js 18 or newer and uses no packages.

```js
const RUBRIC = {
  requirements: ["users", "devices", "network", "features"],
  architecture: ["component tree", "data owner"],
  "data and api": ["data model", "api contract", "pagination"],
  depth: ["performance", "accessibility", "offline", "security"],
  communication: ["trade off", "summary"],
};

const MOCK_NOTES = `
Asked about users and features first and then about devices.
Drew a component tree for the carousel and named one data owner.
Wrote the data model and the api contract for the image list.
Talked about performance with lazy loading and preloading the next image.
Mentioned accessibility for keyboard arrows. Explained one trade off between preloading and data cost.
`.toLowerCase();

function scoreArea(points) {
  const covered = points.filter((point) => MOCK_NOTES.includes(point));
  const missing = points.filter((point) => !MOCK_NOTES.includes(point));
  return { pct: Math.round((covered.length / points.length) * 100), missing };
}

let total = 0;
for (const [area, points] of Object.entries(RUBRIC)) {
  const { pct, missing } = scoreArea(points);
  total += pct;
  const bar = "#".repeat(pct / 10).padEnd(10, ".");
  console.log(`${area.padEnd(14)} ${bar} ${String(pct).padStart(3)}%   missing: ${missing.join(", ") || "nothing"}`);
}
const average = Math.round(total / Object.keys(RUBRIC).length);
const verdict = average >= 85 ? "strong hire" : average >= 65 ? "hire" : average >= 45 ? "lean no hire" : "no hire";
console.log(`\naverage coverage ${average}%  ->  likely verdict: ${verdict}`);
```

Save the file as score_mock.mjs and run `node score_mock.mjs` in a terminal.

```plaintext
requirements   #######...  75%   missing: network
architecture   ########## 100%   missing: nothing
data and api   ######....  67%   missing: pagination
depth          #####.....  50%   missing: offline, security
communication  #####.....  50%   missing: summary

average coverage 68%  ->  likely verdict: hire
```

Here is what each part of the code does.

1. **RUBRIC.** The five areas with the key points a strong answer usually mentions.
2. **MOCK_NOTES.** Notes written after a practice round on an image carousel.
3. **scoreArea.** Checks which points appear in the notes and which are missing.
4. **verdict.** Turns the average coverage into a rough hire signal.

This mock round forgot the network question and pagination and offline support and security and a final summary. Those five gaps are exactly what a senior interviewer would write down. The script is a rough guide and not a real interviewer. It still shows clearly which areas need more practice.

Try these changes yourself to see how the score moves.

1. Add a line about asking for network quality and watch requirements reach 100%.
2. Add a sentence about offline support and security and see depth go up.
3. Write notes from your own mock round and replace MOCK_NOTES with them.

---

## 7. Common Mistakes

These mistakes leave rows on the scorecard empty.

- Writing code early because it feels productive.
- Spending all the time on one area such as styling.
- Waiting for hints instead of raising depth topics yourself.
- Going quiet while thinking instead of talking through options.
- Forgetting to sum up the design and its trade offs at the end.
- Preparing at a lower level than the role you want.

---

## 8. Interview Questions

These questions check whether you understand how the round is judged.

| Question | Short Answer |
|---|---|
| What are the five areas most rubrics score? | Requirements and architecture and data and API and depth and communication. |
| What is a signal? | Something you say or draw that shows skill in one area of the rubric. |
| How does the bar change for a senior role? | The rubric stays the same but you must raise trade offs and edge cases without hints. |
| Why can a candidate with perfect code still fail? | The round scores design and the other areas of the scorecard stay empty. |
| Is naming a library a red flag? | Only when you give the name without explaining the idea behind it. |
| What should the last two minutes contain? | A short summary of the design and its main trade offs. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Interviewers fill a scorecard while you talk.
- The five areas are requirements and architecture and data and API and depth and communication.
- Every area needs at least one clear signal.
- Senior roles expect depth without hints.
- Code alone does not pass a design round.
- Practise by scoring your own mock notes against the rubric.

The next lesson **The RADIO Framework** gives you a fixed path through the round so every area on the scorecard gets covered.
