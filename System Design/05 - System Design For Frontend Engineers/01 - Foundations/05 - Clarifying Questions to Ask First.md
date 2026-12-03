# Clarifying Questions to Ask First

*System Design For Frontend Engineers › Foundations*

Source: https://algorithmxlr8.io/frontend-system-design/clarifying-questions-to-ask-first

Every frontend design round starts with a prompt that is far too short. Design a photo gallery. Design a chat screen. Design a review section. Those few words could describe a dozen very different products. The first five minutes decide which one you end up building. Strong candidates spend them asking questions. Weak candidates spend them drawing boxes for a product nobody wanted.

![The photo gallery prompt goes through five minutes of questions. It can turn into a wedding studio with huge photos on a desktop or a shop stock list with tiny thumbnails on cheap phones or a social app with endless scroll and likes](../images/clarifying-questions-to-ask-first/overview.png)

*One prompt. Three very different products. The questions decide which one.*

This lesson covers why interviewers keep the prompt vague and which questions to ask first. You will see how each answer turns into a design decision and how to ask without wasting time. Then you will read about a review section that was built for the wrong buyer. A small JavaScript demo at the end shows the same feature changing shape as the answers change.

---

## 1. Understanding Clarifying Questions

A few words come up again and again in the opening minutes of a round.

- **Prompt:** The short problem statement the interviewer gives you. It is incomplete on purpose.
- **Clarifying question:** A question that removes a guess from your design. Its answer changes what you build.
- **Assumption:** Something you decide is true because nobody told you. A good one is said out loud and written down.
- **Ambiguity:** A part of the prompt that can be read in more than one way.
- **Core flow:** The one path users take most often. For a gallery it might be opening a photo and swiping to the next one.
- **Constraint:** A hard limit you must design around such as a weak network or a strict page size.

> 💡 **Think of It Like This**
> 
> Walk into a good cake shop to order a birthday cake. Before the baker takes your advance he asks a few things. How many guests are coming? Eggless or with egg? Which flavour? What should the message say? Will you pick it up or should it be delivered and at what time?
> 
> Each answer changes the cake. Twenty guests means a bigger tin. Eggless means a different recipe from the very first step. A six o'clock pickup means the cream goes on at four and not the night before.
> 
> A baker who guesses might bake a two kilo chocolate cake with egg for a vegetarian family that wanted half a kilo of pineapple. The cake is perfect. It is also useless.
> 
> **Your questions are the baker's questions. A beautiful design for the wrong product scores almost nothing.**

---

## 2. Why the Prompt Is Vague on Purpose

Interviewers know the prompt is missing details. They leave them out to see what you do about it. Real product requests at work arrive the same way and a good engineer asks before building.

- **The Candidate Who Guesses**: Hears the gallery prompt and starts drawing a grid. Assumes a fast laptop and a few dozen photos. Twenty minutes later the interviewer mentions two thousand photos on a budget phone and half the design no longer fits.
- **The Candidate Who Asks**: Spends four minutes on questions about users and photo counts and devices. Writes the answers in a corner of the board. Every later choice points back to one of those answers.

Asking is not a sign of weakness. It is the first signal on the requirements row of the scorecard. Silence followed by drawing is a red flag even if the drawing is good.

---

## 3. Five Groups of Questions

You do not need a long list. Five groups cover almost every frontend prompt. Ask one or two questions from each and move on.

![Users and the core flow asks who uses it and what they do most. Data and scale asks how many items and how fast they change. Devices and network asks phone or desktop and how good the signal is. Live and offline asks whether it must update live or work without a signal. Quality bars asks which languages and accessibility needs matter](../images/clarifying-questions-to-ask-first/groups.png)

*Five groups and one sample question for each.*

Each group protects a different part of the design.

| Group | What the Answer Changes |
|---|---|
| Users and core flow | Which screens and components you draw first and which ones you skip |
| Data and scale | Pagination and list rendering and how much the client keeps in memory |
| Devices and network | Bundle size and image sizes and how much work runs in the browser |
| Live and offline | Polling or sockets and whether you need a local copy of the data |
| Quality bars | Keyboard and screen reader support and fonts and text direction |

A question earns its place only if the answer changes the design. Asking which colour the button should be wastes a minute. Asking how many photos a shop owner has can change the whole list design.

---

## 4. From Answer to Design Decision

The real power of a question shows up later in the round. Each answer becomes a reason for a choice you make.

![How many items show at once gets the answer up to 5000 and leads to rendering only the rows on screen. Asking if live updates are needed gets yes for new orders and leads to one socket per tab. Asking about the main device gets budget Android and leads to a small bundle and lazy images](../images/clarifying-questions-to-ask-first/decisions.png)

*Question then answer then decision. Keep this chain visible.*

Later in the round you can point back and say you are rendering only visible rows because the interviewer said up to five thousand items. That one sentence shows the interviewer you design from facts and not from habit.

---

## 5. How to Ask in the Room

Good questions asked badly still waste time. A few habits keep the opening sharp.

1. Ask permission once. Say you want to ask a few questions before drawing.
2. Start with users and the core flow. Everything else depends on it.
3. Group your questions so each one sounds connected to the last.
4. Write every answer in a corner of the board where it stays visible.
5. Stop after about five minutes even if more questions come to mind.

Here is what a short and healthy opening sounds like for the photo gallery prompt.

```plaintext
You: Before I draw anything can I ask a few quick questions?
You: Who uses this gallery and what do they do most often?
Interviewer: Shop owners checking photos of their stock.
You: Roughly how many photos per shop and how big is each one?
Interviewer: Up to two thousand. Normal phone camera photos.
You: Mostly phones or desktops? And how is the network?
Interviewer: Budget Android phones. Often a weak 4G signal.
You: Do new photos need to appear live for other staff?
Interviewer: No. Pull to refresh is fine.
You: Any need for offline use or screen reader support?
Interviewer: Your call.
You: Then I will assume viewing works offline for recent photos
     and the whole gallery works with a screen reader.
```

Notice the last exchange. The interviewer handed the decision back. That happens often and it is a test of its own.

![The interviewer says your call. State one clear assumption aloud. Add it to the list on the board. Design for it and move on](../images/clarifying-questions-to-ask-first/you-decide.png)

*When the interviewer hands the choice back to you, decide and write it down.*

> **Golden Rule**
> 
> Every question must change the design or it is not worth asking. When nobody answers then state an assumption and write it down.

---

## 6. A Real Story: The Reviews Nobody Could Read

Jaipur is full of small workshops that make block print bedsheets and blue pottery. A marketplace startup there sells their goods to buyers across India.

Product manager Pooja Rathore asked frontend developer Kunal Saxena to add a review section to every product page. Kunal built it in one week. Reviews loaded through a live socket. A large chart library drew the rating split. Everything was in English and it looked great on his laptop.

At launch the problems arrived together. Most buyers lived in small towns and shopped on budget phones. The chart library alone made the product page much slower on those phones. Buyers kept asking for photos because handmade items vary from piece to piece. Many reviews were written in Hindi and the tight line height clipped the vowel marks above the letters. The live socket kept running on a page that got two new reviews a week.

![Kunal assumed buyers on laptops and text reviews and live updates and English only. In truth buyers used budget phones in small towns and wanted photos. Each product got two reviews a week and many reviews were written in Hindi](../images/clarifying-questions-to-ask-first/assumed.png)

*Four guesses and four wrong answers. None of them was a coding mistake.*

Not one of these problems was a bug in the code. Every one came from a question nobody asked. The rework took two weeks which was twice as long as the first build.

Pooja and Kunal wrote a short question sheet after that. Now every new feature starts with it.

> 💡 **Step by Step**
> 
> - Who uses this feature and what is the one thing they do most?
> - How much data shows at once and how fast does it grow?
> - Which devices and networks do most of these users have?
> - Does anything need to update live or keep working without a signal?
> - Which languages and accessibility needs must it support?
> - What is clearly not part of this feature?

The next feature on that sheet was a seller dashboard. It shipped on time with no rework. Kunal later said the sheet took fifteen minutes and saved him two weeks.

---

## 7. See How Answers Change the Design

This demo takes the review section from the story and five questions about it. It runs the same rules twice. First with Kunal's guesses and then with the real answers from the product team.

The code needs Node.js 18 or newer and uses no packages.

```js
const QUESTIONS = [
  {
    ask: "How many reviews can one product have?",
    key: "maxReviews",
    decide: (v) => (v > 50 ? "show 10 at a time with a Load more button" : "render every review at once"),
  },
  {
    ask: "Can buyers attach photos?",
    key: "photos",
    decide: (v) => (v ? "lazy load small thumbnails and open full size on tap" : "text only cards with no image slots"),
  },
  {
    ask: "Must new reviews appear live?",
    key: "live",
    decide: (v) => (v ? "keep a socket open for new reviews" : "fetch once when the page opens"),
  },
  {
    ask: "What device do most buyers use?",
    key: "device",
    decide: (v) => (v === "budget phone" ? "tiny bundle and a plain bar for the rating split" : "rich chart library for the rating split"),
  },
  {
    ask: "Which languages are reviews written in?",
    key: "languages",
    decide: (v) => (v.length > 1 ? `fonts and line height tested for ${v.join(" and ")}` : `one font stack for ${v[0]}`),
  },
];

function design(title, answers) {
  console.log(title);
  const decisions = QUESTIONS.map(({ ask, key, decide }) => {
    const decision = decide(answers[key]);
    console.log(`  ${ask.padEnd(42)} ${JSON.stringify(answers[key]).padEnd(22)} -> ${decision}`);
    return decision;
  });
  console.log("");
  return decisions;
}

const guessed = design("Kunal's guesses", { maxReviews: 300, photos: false, live: true, device: "laptop", languages: ["English"] });
const real = design("Real answers from the product team", { maxReviews: 300, photos: true, live: false, device: "budget phone", languages: ["Hindi", "English"] });

const changed = real.filter((decision, i) => decision !== guessed[i]).length;
console.log(`${changed} of ${QUESTIONS.length} design decisions changed once the questions were asked`);
```

Save the file as review_questions.mjs and run `node review_questions.mjs` in a terminal.

```plaintext
Kunal's guesses
  How many reviews can one product have?     300                    -> show 10 at a time with a Load more button
  Can buyers attach photos?                  false                  -> text only cards with no image slots
  Must new reviews appear live?              true                   -> keep a socket open for new reviews
  What device do most buyers use?            "laptop"               -> rich chart library for the rating split
  Which languages are reviews written in?    ["English"]            -> one font stack for English

Real answers from the product team
  How many reviews can one product have?     300                    -> show 10 at a time with a Load more button
  Can buyers attach photos?                  true                   -> lazy load small thumbnails and open full size on tap
  Must new reviews appear live?              false                  -> fetch once when the page opens
  What device do most buyers use?            "budget phone"         -> tiny bundle and a plain bar for the rating split
  Which languages are reviews written in?    ["Hindi","English"]    -> fonts and line height tested for Hindi and English

4 of 5 design decisions changed once the questions were asked
```

Here is what each part of the code does.

1. **QUESTIONS.** Five clarifying questions. Each one has a key for its answer and a rule that turns the answer into a decision.
2. **design.** Runs every rule on one set of answers and prints the question and the answer and the decision side by side.
3. **guessed and real.** The two sets of answers from the story.
4. **changed.** Counts how many decisions are different between the two runs.

Only the review count gave the same decision both times. The other four decisions flipped. The code was identical in both runs. Only the answers changed and yet the feature became a different product.

Try these changes yourself to see the effect.

1. Set maxReviews to 30 in the real answers and watch pagination disappear.
2. Add a sixth question about offline use with its own rule.
3. Remove one answer and make the rule print a stated assumption instead of crashing.

---

## 8. Common Mistakes

These mistakes turn the opening minutes into wasted time.

- Starting to draw right after hearing the prompt.
- Asking fifteen questions and using half the round on them.
- Asking questions whose answers change nothing in the design.
- Hearing the answers and then never referring to them again.
- Treating your call as a trap and refusing to decide.
- Asking only about features and never about devices or network.

---

## 9. Interview Questions

These questions check whether the opening of a round is clear to you.

| Question | Short Answer |
|---|---|
| Why is the prompt so short? | The interviewer wants to see if you find the missing details before designing. |
| What makes a question worth asking? | Its answer changes something in the design. |
| Which question should come first? | Who the users are and what they do most often. |
| How long should clarifying questions take? | About five minutes in a 45 minute round. |
| What do you do when the interviewer says your call? | State a clear assumption aloud and write it on the board. |
| Name the five groups of questions. | Users and the core flow and data and scale and devices and network and live and offline and quality bars. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- The prompt is vague on purpose and asking is the first signal you give.
- Ask one or two questions from each of five groups.
- Keep only questions whose answers change the design.
- Write the answers on the board and point back to them later.
- When the choice comes back to you then state an assumption.
- Stop after about five minutes and start designing.

The next lesson **Defining the Scope of a UI Feature** shows how to turn these answers into a clear line between what you will design and what you will leave out.
