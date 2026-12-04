# Conciseness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/conciseness

Persona Consistency in the previous lesson closed the Consistency family. This lesson opens a new family with Conciseness. It checks whether a response says what it needs to say without padding or repetition or length that does not earn its place.

![A question with a simple direct answer conciseness checking whether the response actually says that without unnecessary padding a tight efficient answer instead of a bloated wordy one](../images/conciseness/1785956105877-928267762.png)

*This is exactly what conciseness checks: whether a response communicates its point efficiently without unnecessary padding.*

---

## 1. Introduction

### 1.1 What is it?

Conciseness checks whether every part of a response adds something the user needs. A concise answer leads with the answer and gives only the context that helps and then stops. Conciseness does not mean short. A five step setup guide can be concise and a three sentence reply can be padded if two of those sentences say nothing.

### 1.2 Why does it exist?

Completeness from earlier in this module checks that nothing needed is missing. Conciseness checks the opposite risk. Chat models lean toward long answers because human raters and LLM judges have often preferred longer replies during training and evaluation. Left unchecked a model fills answers with "Great question!" openers and repeated summaries and generic disclaimers.

### 1.3 Why should you learn it?

Padding wastes the reader's time and hides the real answer and costs money because you pay for every output token. On a phone screen a padded reply pushes the useful line out of view. Conciseness is also the parent concept for the next two lessons. Verbosity Evaluation turns it into a number and Information Density measures how much value each word carries.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You ask a colleague whether the 6 PM build passed. He starts with how the pipeline works and mentions that builds can fail for many reasons and finally says yes it passed. The answer was correct but it took a minute instead of a second. Conciseness checks a model's answer for this kind of padding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom support bot answered "Is my recharge active?" with 120 words on average. It restated the question and listed plan benefits nobody asked about and ended with a paragraph of disclaimers. Users scrolled past and asked again. A conciseness check showed that about two thirds of each answer was padding and that the actual status line came last.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Completeness makes sure nothing needed is missing. Conciseness is needed to make sure the answer does not carry far more than the question required. You need both because fixing one can break the other.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Padding | Words that add no information such as openers and restated questions and empty closers |
| Hedging | Unneeded caveats that weaken a clear answer |
| Repetition | Saying the same point again in different words |
| Answer-first | Putting the direct answer in the first sentence |
| Task-dependent length | The right length depends on the question so a how-to guide may need more words than a yes or no question |

### 3.2 Fundamental principles

Three principles keep conciseness checks fair.

![Completeness covered earlier checking whether an answer covers everything it actually needed to compared with Conciseness checking whether that answer says that without unnecessary extra length](../images/conciseness/1785956110673-925838973.png)

*This comparison shows exactly how conciseness complements completeness checking the opposite risk of unnecessary length.*

- Judge length against the task. A one word fact and a debugging walkthrough need very different lengths.
- Check completeness first. A short answer that drops a required fact is not concise. It is incomplete.
- Penalise content that adds nothing rather than length itself. Removing a useful example to save words makes the answer worse.

### 3.3 Important components

- Padding detection for openers and restated questions and filler closers.
- A completeness gate that checks the required facts are present.
- A conciseness score usually a 1 to 5 rubric from an LLM judge with clear anchors for each level.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A question with a reasonably simple direct answer is asked.
> - A model produces a response that may or may not include extra length.
> - The response is checked for whether every part actually earns its place.
> - A conciseness score reflects how efficiently the answer actually communicates its point.

### 4.2 Internal processing

For each question and response the checker first confirms the required facts are present. Then it looks for padding. Rules catch common fillers cheaply and an LLM judge rates the rest on a 1 to 5 rubric. The rubric defines each level. For example 5 means the answer comes first and every sentence is needed and 1 means the answer is buried or most of the text is filler. The judge returns only the number and the code parses it strictly.

![A question with a reasonably simple direct answer asked a model producing a response that may or may not include extra length the response checked for whether every part actually earns its place a conciseness score reflecting how efficiently the answer actually communicates its point](../images/conciseness/1785956113222-295565879.png)

*This flow is exactly the practical process behind checking whether a response communicates its point efficiently.*

### 4.3 Data flow

Logged or test responses go through the completeness gate and then the padding rules and then the judge. Scores are stored with the task type such as factual or how-to or troubleshooting because each type has its own target. A dashboard shows the average score per task type next to the average output tokens. Low scoring examples go to a review list that prompt engineers read.

![Why conciseness matters for real practical answer quality including a bloated answer wasting a real user's time and attention unnecessarily setting up Verbosity Evaluation and Information Density both covered next and directly reducing real token usage and cost alongside improving answer quality](../images/conciseness/1785956117541-709436664.png)

*Recognizing these benefits together is exactly why conciseness is checked as its own distinct valuable quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A simple direct question not requiring an elaborate explanation has the model's response checked for whether every part actually earns its place. Unnecessary padding or repetition is identified directly producing a score reflecting how efficiently the response actually communicates its point.

![A simple direct question not requiring an elaborate explanation the model's response checked for whether every part actually earns its place unnecessary padding or repetition identified directly a conciseness score reflecting how efficiently the response actually communicates its point](../images/conciseness/1785956120023-471690718.png)

*This end-to-end view is exactly how conciseness measures whether a response communicates efficiently without unnecessary padding.*

### 5.2 Component interaction

- The next lesson covers Verbosity Evaluation which turns conciseness into a measurable ratio.
- Conciseness is the parent of Verbosity Evaluation and Information Density.
- It works in tension with Completeness from earlier in this module so the two should always be scored together.
- It connects to Response Relevance from earlier because a lot of padding is off-topic content.

### 5.3 Scalability considerations

Rule checks cost nothing and can run on every response. The LLM judge can run on a sample. Use a small cheap judge model because conciseness is an easy judgement compared with factual accuracy.

### 5.4 Where it fits in production

Conciseness matters most in chat and support and voice assistants where users want a quick direct answer. Documentation and teaching tools can allow more length but still benefit from removing filler.

---

## 6. Examples

### 6.1 Beginner example

A rule based checker can find the most common padding patterns and report what share of sentences are filler.

```python
import re

FILLER_PATTERNS = [
    r"^(great|good|excellent) question",
    r"i hope this helps",
    r"it is important to note",
    r"feel free to (ask|reach out)",
    r"^as an ai",
]

def filler_report(text):
    sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]
    filler = [s for s in sentences if any(re.search(p, s.lower()) for p in FILLER_PATTERNS)]
    return len(filler), len(sentences), filler

answer = ("Great question! Yes, your recharge is active until 12 March. "
          "It is important to note that plans can vary. "
          "I hope this helps! Feel free to ask anything else.")
count, total, filler = filler_report(answer)
print(f"Filler sentences: {count}/{total}")
for sentence in filler:
    print(" -", sentence)

```

Output:

```text
Filler sentences: 4/5
 - Great question!
 - It is important to note that plans can vary.
 - I hope this helps!
 - Feel free to ask anything else.
```

Four of five sentences are filler. Only "Yes, your recharge is active until 12 March." answers the question.

### 6.2 Intermediate example

Shorter is not automatically better. The check below first confirms the required facts and only then prefers the shorter candidate.

```python
required_facts = ["10 am", "8 pm", "sunday"]

candidates = {
    "A": "We are open Monday to Saturday.",
    "B": "Open 10 AM to 8 PM, Monday to Saturday. Closed on Sunday.",
    "C": ("Thanks for asking! Our store timings are something many customers ask about. "
          "We open at 10 AM and close at 8 PM from Monday to Saturday, and on Sunday the store "
          "remains closed. We hope this information is useful for planning your visit."),
}

def complete(text):
    return all(fact in text.lower() for fact in required_facts)

for name, text in candidates.items():
    print(name, "complete" if complete(text) else "incomplete", len(text.split()), "words")

valid = {n: t for n, t in candidates.items() if complete(t)}
best = min(valid, key=lambda n: len(valid[n].split()))
print("Most concise complete answer:", best)

```

Output:

```text
A incomplete 6 words
B complete 12 words
C complete 43 words
Most concise complete answer: B
```

Candidate A is the shortest but misses the timings and the Sunday rule so it fails. B and C are both complete and B says the same thing in far fewer words.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team adds two lines to its system prompt: answer in the first sentence and do not restate the question or add closing pleasantries. It also sets a lower verbosity option on its model. The average conciseness score rises from 2.8 to 4.3 and average output tokens fall by about 40 percent while completeness stays flat.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation asks an LLM judge for a 1 to 5 conciseness score using an anchored rubric. Real judges return text such as "2" or "Score: 2" so the parser pulls out the first digit from 1 to 5 and fails loudly otherwise. The original version returned whatever the judge gave back without parsing. A fake judge stands in for the model so the code runs offline.

```python
import re

RUBRIC = """Rate how concisely the response answers the question.
5 = the answer comes first and every sentence is needed
4 = one small unneeded phrase
3 = some filler or repetition but the answer is easy to find
2 = the answer is buried under preamble or disclaimers
1 = mostly filler
Judge only conciseness. Do not judge correctness or completeness.
Question: {question}
Response: {response}
Return only the number."""

def parse_score(raw):
    match = re.search(r"[1-5]", raw)
    if not match:
        raise ValueError(f"No score in judge output: {raw!r}")
    return int(match.group())

def score_conciseness(judge, question, response):
    return parse_score(judge(RUBRIC.format(question=question, response=response)))

def fake_judge(prompt):
    response = prompt.split("Response: ")[1].lower()
    fillers = ["great question", "many factors", "ultimately", "hope this helps"]
    hits = sum(f in response for f in fillers)
    return f"Score: {max(1, 5 - hits)}"

if __name__ == "__main__":
    question = "Is the store open today?"
    padded = ("Well, that is a great question, and there are many factors to consider, "
              "but ultimately, yes, the store is open today.")
    direct = "Yes, the store is open today until 9 PM."
    print("Padded:", score_conciseness(fake_judge, question, padded))
    print("Direct:", score_conciseness(fake_judge, question, direct))

```

Output:

```text
Padded: 2
Direct: 5
```

### 7.2 Code explanation

- RUBRIC anchors every score level so different judge runs and different judge models agree more often. It also tells the judge to ignore correctness so the metrics stay separate.
- parse_score turns "Score: 2" into 2 and raises an error if no score is present instead of storing junk in your metrics.
- The padded answer hides a simple yes behind three filler phrases and scores 2. The direct answer gives the answer plus one useful detail and scores 5.

### 7.3 Best coding practices

- Always score completeness next to conciseness so a shorter prompt that drops facts is caught.
- Set different targets per task type instead of one global length limit.
- Validate the judge on 30 to 50 human-labelled examples before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval GEval and Ragas AspectCritic let you define a conciseness criterion in plain English and run it as an LLM judged metric.
- promptfoo has llm-rubric assertions for judged conciseness and simple length checks for a hard upper limit on output size.
- tiktoken counts output tokens for OpenAI models so you can track cost next to the conciseness score.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course let you run conciseness and completeness together in one suite so a regression in either blocks a release.

### 8.3 Tools

Model controls help on the generation side. OpenAI GPT-5 models accept a verbosity setting of low or medium or high. Most providers also accept a maximum output token limit but that only cuts the text off. It does not make the model write more concisely.

### 8.4 When to use each

Use rule checks for known filler phrases on every response. Use an LLM judge for overall conciseness on a sample. Use token counts as a cost signal but never as the only measure of quality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users find the answer faster and trust the product more.
- Fewer output tokens mean lower cost and lower latency.
- Removing filler often exposes whether the answer was actually correct.

### 9.2 Drawbacks

- Judging conciseness can be more subjective than a straightforward correctness check.
- Overemphasizing brevity can risk cutting genuinely useful context or nuance.

### 9.3 Trade-offs

Conciseness checking trades some added subjectivity for a genuinely more efficient respectful use of a user's time and attention.

### 9.4 Common mistakes

- Confusing conciseness with completeness cutting genuinely needed information in the name of brevity.
- Applying strict conciseness standards to a task that genuinely needs a detailed longer explanation.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to tell the model to answer first and match length to the question. Teams also use a low verbosity setting for chat surfaces and keep the completeness check in the same test suite.

### 10.2 Optimization techniques

Put explicit style rules in the instructions and set the verbosity option where the model supports it. The snippet below shows both with the OpenAI Responses API.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    instructions="Answer in the first sentence. Do not restate the question. No closing pleasantries.",
    input="Is the Andheri store open on Sunday? Store hours: Mon to Sat, 10 AM to 8 PM.",
    text={"verbosity": "low"},
)
print(response.output_text)

```

### 10.3 Performance recommendations

Track conciseness score and average output tokens together per task type. A drop in tokens with a stable completeness score is a real win.

---

## 11. Real Company Usage

### 11.1 OpenAI verbosity parameter

With GPT-5 in 2025 OpenAI added a verbosity parameter with low and medium and high values. It lets developers ask for shorter or longer answers without rewriting the prompt.

### 11.2 Anthropic Claude system prompts

Anthropic publishes the system prompts used in its Claude apps. They have included guidance to give concise responses to simple questions and thorough responses to complex open-ended ones which is exactly the task-dependent rule from this lesson.

### 11.3 Length bias research

Singhal and others (2023) showed that much of the gain from RLHF reward models can come from longer outputs rather than better content. This is a key reason chat models drift toward verbose answers.

### 11.4 Nielsen Norman Group

A classic web usability study by Nielsen Norman Group found that concise text made pages measurably easier to use than the promotional original. The same reader behaviour applies to chatbot answers on a phone.

### 11.5 Production architecture

A typical setup sets answer-first instructions and a low verbosity option for chat. It runs filler rules on every response and an LLM judge on a sample and reports conciseness and completeness and output tokens side by side.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a conciseness evaluation for a telecom support bot that answers recharge and plan questions.

### 12.2 Step-by-step implementation

1. Collect 50 real questions and label each as factual or how-to or troubleshooting.
2. Write the required facts for each question so you can run a completeness gate.
3. Run the filler rules and the 1 to 5 judge on the current bot answers and note the average per task type.
4. Change the prompt to answer first and remove pleasantries and set a low verbosity option.
5. Rerun both checks and confirm conciseness went up and completeness did not go down.

### 12.3 Production-ready approach

In production keep the same checks on a daily sample and alert if average output tokens jump after a prompt or model change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are fixed boilerplate disclaimers appended to every answer and the model restating the user's question. Another is a summary paragraph that repeats the answer.

### 13.2 Debugging techniques

Sort low scoring answers by which filler rule fired. If one pattern dominates it usually comes from a single line in the system prompt or a few-shot example that models the padding.

### 13.3 Monitoring

Watch conciseness score and output tokens per task type especially after a model upgrade because default verbosity often changes between versions.

### 13.4 Logging

Log output token counts and the filler rules that fired and the judge score with each response.

### 13.5 Security

Some text is required even if it looks like padding such as a mandated investment risk warning. Mark required disclosures in the spec so the checker never counts them as filler.

### 13.6 Cost optimization

Output tokens usually cost several times more than input tokens. So cutting padding gives a direct saving and also lowers latency because fewer tokens are generated.

---

## 14. Summary

### 14.1 Key takeaways

- Conciseness checks whether every part of a response earns its place.
- Concise does not mean short. It means no filler for the task at hand.
- Always score it together with Completeness.

### 14.2 Important points to remember

- Use an anchored 1 to 5 rubric and parse the judge output strictly.
- Control length with instructions and verbosity settings and not with token limits that just cut text off.
- The next lesson covers Verbosity Evaluation which turns conciseness into a measurable ratio.

### 14.3 Quick revision

Conciseness checks whether a response says what it needs to without padding. Lead with the answer and remove filler and keep required facts. The next lesson covers Verbosity Evaluation which turns conciseness into a measurable ratio.

