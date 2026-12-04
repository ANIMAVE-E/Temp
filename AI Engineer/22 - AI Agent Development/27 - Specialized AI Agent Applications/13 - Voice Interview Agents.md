# Voice Interview Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-voice-interview-agents

Hiring for many roles starts with a short screening call. A **voice interview agent** runs that call by speaking questions and listening to answers. It can talk to hundreds of candidates at any hour. Voice brings its own problems. People pause to think and an agent that replies after a short silence cuts them off. Candidates who get different questions cannot be compared fairly. Scores without reasons cannot be checked. A good interview agent starts by saying it is an AI and that the call is recorded. It asks every candidate the same questions and waits long enough for full answers. It scores each answer against a written rubric and quotes the words that earned each point. A person makes the final hiring decision.

![The call starts with consent and an AI notice. Every candidate gets the same questions. The agent listens until the answer ends. It scores with a rubric and evidence. A person makes the decision](../images/aad-voice-interview-agents/overview.png)

*Fair and patient and checkable.*

This lesson covers turn taking and rubrics and fairness in voice interviews. It also covers how such an agent is built today and what candidates and the law expect. A Python example then runs one interview with a short and a patient silence limit. Module 17 built voice agents in general. This lesson applies that to a job where a mistake can cost someone a job.

---

## 1. Understanding Voice Interview Agents

These words describe agents that interview people by voice.

- **Voice interview agent:** An agent that asks and listens to interview questions by voice.
- **Turn taking:** Knowing when the other person has finished speaking.
- **Endpointing:** Deciding that an answer has ended after some silence.
- **Rubric:** Written skills and points for judging each answer.
- **Evidence:** Words from the answer that support a score.
- **Disclosure:** Telling candidates they are talking to an AI.

> 💡 **Think of It Like This**
> 
> Think of a panel at a nursing college in Vidisha holding interviews for hospital jobs. Each member has the same printed sheet of questions with marks for each skill.
> 
> When a candidate pauses the panel waits instead of moving on. Members write the candidate's own words next to each mark. The principal reads the sheets and makes the final choice.
> 
> **The printed sheet is the rubric. Waiting through pauses is good turn taking. The written words are the evidence.**

### 1.1 How the Call Is Built

There are two common designs.

| Design | How it works | Trade off |
|---|---|---|
| Pipeline | Speech to text then a text model then text to speech. A voice activity detector such as Silero VAD marks where speech starts and stops | Easy to log and check each step. Each hop adds delay |
| Speech to speech | A realtime model such as the OpenAI Realtime API or the Gemini Live API listens and speaks in one stream | Lower delay and more natural turns. Harder to inspect |

For interviews many teams prefer the pipeline or at least keep a full text transcript. Scoring must be done on the transcript after the call and not while the model is talking. The transcript is what a person checks later.

Indian candidates often mix Hindi and English in one answer. Test your speech to text on real mixed speech and on different accents. If it makes more errors for one group then that group's answers lose cue words and their scores drop for no fault of theirs.

---

## 2. A Real Story: Cut Off Mid Answer

Vidisha is a district town in Madhya Pradesh on the Betwa river near the Buddhist stupas of Sanchi.

### 2.1 The Setup

A hospital group in Vidisha needed fifty nurses for a new wing. HR head Sunil Raghuwanshi wanted a first round of phone screening done in a week. Developer Shalini Ahirwar built a voice agent that asked questions and scored the answers.

### 2.2 What Went Wrong

The agent moved on after half a second of silence. Candidates who paused to think were cut off mid answer. The agent also changed its questions from call to call and gave scores with no reasons. Experienced nurses with careful answers scored lower than quick talkers.

Several strong candidates were rejected before the hospital noticed the pattern in complaints.

![The candidate paused to think. The agent jumped to the next question. Half answers got scored. Good nurses were rejected](../images/aad-voice-interview-agents/cutoff.png)

*Too little patience hurt the best answers.*

### 2.3 A Fair Interview

Shalini rebuilt the call around fairness.

> 💡 **Step by Step**
> 
> - Each call began by saying the interviewer was an AI and the call was recorded.
> - Every candidate got the same two questions in the same order.
> - The agent waited a second and a half of silence before moving on.
> - Each answer was scored against a rubric of two skills.
> - Every point was backed by words quoted from the answer.
> - HR staff read the scores and made all final choices.

---

## 3. Scoring With a Rubric

A rubric makes scores fair and easy to check.

![A rubric score comes from a fixed question and skills to look for and quotes as evidence and points per skill](../images/aad-voice-interview-agents/rubric.png)

*Written rules for every score.*

| Question | Skill | Signs of a Strong Answer |
|---|---|---|
| Helping a scared patient | Empathy | Listened and explained calmly |
| Helping a scared patient | Action | Stayed and checked on them |
| Two urgent calls | Priority | Handled the serious case first |
| Two urgent calls | Teamwork | Asked a colleague or senior |

> **Golden Rule**
> 
> Quote the candidate's words for every point given. A score with evidence can be checked and challenged while a bare number cannot.

### 3.1 Scoring With a Model

The example below matches cue words so that it runs anywhere. A real agent asks a model to score each answer against the rubric and return the quotes behind each point. Models sometimes invent a quote. Check in code that every quoted phrase really appears in the transcript. Drop any point whose quote is missing. Score only what was said. Do not score accent or tone of voice or speed of speech.

---

## 4. Turn Taking

Voice agents must judge when a person has finished.

- **Longer silence after a question:** People need time to start.
- **Allow thinking pauses:** Pauses of one to two seconds are normal while people think.
- **Listen for trailing words:** Words like and or then mean more is coming.
- **Let people interrupt:** Stop speaking when the candidate talks.
- **Offer more time:** Ask if they want to add anything.

A fixed silence limit is the simplest endpointing. Newer systems also use a small turn detection model that reads the words so far. It can tell that I stayed with him and is not finished even after a pause. Many voice agent frameworks such as LiveKit Agents and Pipecat offer this. Keep a generous silence limit as the backstop.

---

## 5. Fairness and Consent

Interviews affect people's lives so rules matter.

| Rule | Why |
|---|---|
| Say it is an AI | Candidates have a right to know |
| Ask before recording | Consent is needed |
| Same questions for all | Answers can be compared |
| Person makes the decision | Responsibility stays with people |
| Check scores across groups | Find unfair patterns early |

### 5.1 What the Law Expects

In India the Digital Personal Data Protection Act needs clear consent for recording and processing a candidate's voice and answers. Keep the data only as long as hiring needs it. If you hire in other places check their rules too. The EU AI Act treats AI used to screen job candidates as high risk and bans emotion recognition in the workplace. New York City requires a yearly bias audit for automated hiring tools.

### 5.2 Checking Scores Across Groups

A common first check compares pass rates across groups. If one group passes at less than four fifths of the rate of the best group the screen needs a closer look. This four fifths rule comes from US hiring guidance and is a rough flag and not proof of bias. This short script runs the check on made up results grouped by the candidate's first language.

```python
from collections import Counter

results = [
    ("Hindi first", True), ("Hindi first", False), ("Hindi first", True), ("Hindi first", False),
    ("Hindi first", False), ("Hindi first", True), ("Hindi first", False), ("Hindi first", False),
    ("English first", True), ("English first", True), ("English first", False), ("English first", True),
    ("English first", True), ("English first", False), ("English first", True), ("English first", True),
]

total = Counter(group for group, _ in results)
passed = Counter(group for group, ok in results if ok)
rates = {g: passed[g] / total[g] for g in total}
best = max(rates.values())

for group, rate in rates.items():
    ratio = rate / best
    flag = "check this" if ratio < 0.8 else "ok"
    print(f"{group:<14} passed {passed[group]}/{total[group]}  rate {rate:.2f}  ratio {ratio:.2f}  {flag}")
```

Running it prints the following.

```text
Hindi first    passed 3/8  rate 0.38  ratio 0.50  check this
English first  passed 6/8  rate 0.75  ratio 1.00  ok
```

Hindi first candidates passed at half the rate. The next step is to read their transcripts. A common cause is speech to text missing cue words in mixed language answers. Fix the cause and run the check again.

---

## 6. A Voice Interview Agent in Python

This example runs one interview with two questions. The candidate answers in pieces with short pauses between them. The first agent treats half a second of silence as the end of an answer. The second waits a second and a half. Both score answers against the same rubric and list the words that earned each point.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Answers are given as text with pause lengths so no audio is needed.

```python
QUESTIONS = [
    ("q1", "Tell me about a time you helped a patient who was scared."),
    ("q2", "How would you handle two urgent calls at the same time?"),
]

RUBRIC = {
    "q1": {"empathy": ["calm", "listened", "explained"], "action": ["checked", "called", "stayed"]},
    "q2": {"priority": ["first", "serious", "triage"], "teamwork": ["colleague", "senior", "asked"]},
}

ANSWERS = {
    "Rashmi": {
        "q1": [("An old man was very scared before his injection.", 0.0),
               ("I stayed with him and", 0.7),
               ("listened to his worries and explained each step in a calm voice.", 0.9)],
        "q2": [("I would check which patient is more serious first.", 0.0),
               ("Then", 1.1),
               ("I would ask a colleague or the senior nurse to take the other call.", 0.6)],
    },
}


def endpoint(segments, silence_limit):
    heard = []
    for text, pause_before in segments:
        if heard and pause_before >= silence_limit:
            break
        heard.append(text)
    return " ".join(heard), len(heard) < len(segments)


def score(qid, text):
    words = text.lower()
    result = {}
    for skill, cues in RUBRIC[qid].items():
        hits = [c for c in cues if c in words]
        result[skill] = (min(len(hits), 2), hits)
    return result


def interview(name, silence_limit, label):
    print(label)
    print("  agent: This is an AI interviewer. The call is recorded and a person makes the final decision. Shall we start?")
    print(f"  {name}: Yes")
    total = 0
    cut = 0
    for qid, question in QUESTIONS:
        text, was_cut = endpoint(ANSWERS[name][qid], silence_limit)
        cut += was_cut
        print(f"  agent: {question}")
        print(f"  {name}: {text}{'  [cut off]' if was_cut else ''}")
        for skill, (pts, hits) in score(qid, text).items():
            total += pts
            print(f"     {skill:<9} {pts}/2  evidence {hits}")
    print(f"  total {total}/8  answers cut off {cut}")
    print()


def main():
    interview("Rashmi", silence_limit=0.5, label="Agent that replies after 0.5 s of silence")
    interview("Rashmi", silence_limit=1.5, label="Agent that waits 1.5 s and scores with a rubric")


main()
```

### 6.2 What You Will See

Save the file as voice_interview.py and run `python voice_interview.py`.

```text
Agent that replies after 0.5 s of silence
  agent: This is an AI interviewer. The call is recorded and a person makes the final decision. Shall we start?
  Rashmi: Yes
  agent: Tell me about a time you helped a patient who was scared.
  Rashmi: An old man was very scared before his injection.  [cut off]
     empathy   0/2  evidence []
     action    0/2  evidence []
  agent: How would you handle two urgent calls at the same time?
  Rashmi: I would check which patient is more serious first.  [cut off]
     priority  2/2  evidence ['first', 'serious']
     teamwork  0/2  evidence []
  total 2/8  answers cut off 2

Agent that waits 1.5 s and scores with a rubric
  agent: This is an AI interviewer. The call is recorded and a person makes the final decision. Shall we start?
  Rashmi: Yes
  agent: Tell me about a time you helped a patient who was scared.
  Rashmi: An old man was very scared before his injection. I stayed with him and listened to his worries and explained each step in a calm voice.
     empathy   2/2  evidence ['calm', 'listened', 'explained']
     action    1/2  evidence ['stayed']
  agent: How would you handle two urgent calls at the same time?
  Rashmi: I would check which patient is more serious first. Then I would ask a colleague or the senior nurse to take the other call.
     priority  2/2  evidence ['first', 'serious']
     teamwork  2/2  evidence ['colleague', 'senior']
  total 7/8  answers cut off 0
```

### 6.3 How the Code Works

1. **ANSWERS.** Pieces of speech with the pause before each.
2. **endpoint.** Stops listening at the first pause that reaches the limit.
3. **RUBRIC.** Skills and cue words for each question.
4. **score.** Gives up to two points per skill and keeps the matching words.
5. **interview.** Runs the notice and questions and prints scores.

Look at the first interview. Both answers were cut off and the candidate scored 2 out of 8. With a patient limit the full answers were heard and she scored 7 out of 8. Each point shows the exact words behind it. Cue word matching is crude. An answer that says I did not stay calm would still earn the calm point. That is why real agents use a model for scoring and people check the evidence.

### 6.4 Try These Changes Yourself

1. Set the limit to 1.0 seconds and see which answer is cut.
2. Keep listening when the last word is and or then.
3. Add a third question with its own rubric.
4. Add a candidate whose answers have longer pauses and compare the two limits on both candidates.

---

## 7. Common Mistakes

These mistakes make voice interviews unfair.

### 7.1 Mistakes Teams Make

- Short silence limits that cut people off.
- Different questions for different candidates.
- Scores with no evidence.
- Not saying the interviewer is an AI.
- Letting the agent make the hiring decision.
- Never checking scores for unfair patterns.
- Scoring accent or tone instead of content.
- Not testing speech to text on mixed Hindi and English.
- Accepting model quotes without checking the transcript.

> **Golden Rule**
> 
> Keep the final hiring decision with a person. The agent screens and explains while people choose.

---

## 8. Interview Questions

These questions check whether you understand voice interview agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is endpointing? | Deciding an answer has ended after silence. |
| Why wait longer? | People pause to think mid answer. |
| What is a rubric? | Written skills and points for judging answers. |
| Why quote evidence? | So scores can be checked. |
| What must candidates be told? | That it is an AI and the call is recorded. |
| Who makes the final decision? | A person. |
| Pipeline or speech to speech for interviews? | Either works but keep a text transcript and score from it. |
| What is the four fifths rule? | Flag a group whose pass rate is under 80 percent of the best group's rate. |
| Why check model quotes? | Models can invent evidence. Drop points whose quote is not in the transcript. |
| Why test speech to text across accents? | Missed words lower scores for some groups unfairly. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Disclose the AI and get consent.
- Ask everyone the same questions.
- Wait through thinking pauses.
- Score with a rubric and quotes.
- People make the decision.
- Score content only and verify quotes.
- Compare pass rates across groups.

### 9.2 What Comes Next

Agents can also help one person run their day. The next lesson **Personal Productivity Agents** covers assistants for mail and calendar and tasks.

