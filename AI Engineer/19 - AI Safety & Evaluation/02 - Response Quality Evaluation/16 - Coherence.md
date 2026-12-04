# Coherence

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/coherence

Coverage Evaluation in the previous lesson closed the group of lessons about what an answer contains. This lesson opens a new group about how an answer is put together. Coherence checks whether the sentences of a response build into one clear and logical whole instead of reading like a pile of loose facts.

![A response made of several sentences strung together coherence checking whether they actually hold together as one clear logical whole a smooth easy-to-follow answer instead of a disjointed one](../images/coherence/1785955167155-248516675.png)

*This is exactly what coherence checks: whether a multi-sentence response actually reads as one smooth logical whole.*

---

## 1. Introduction

### 1.1 What is it?

Coherence is the quality of an answer whose sentences stay on one main point and follow a sensible order. Each sentence connects to what came before and nothing is used before it is introduced. It is usually scored from 1 to 5 by a human or an LLM judge using a written rubric.

### 1.2 Why does it exist?

Correctness checks whether each statement is true. A response can be made of true statements and still be hard to follow because the cause comes after the effect or a sentence jumps to another topic. Coherence exists as a separate check because users judge an answer by whether they can follow it and not only by whether its facts are right.

### 1.3 Why should you learn it?

Coherence is one of the most common dimensions in LLM evaluation reports and in tools such as G-Eval and DeepEval. It is also the parent of the next three lessons. Sentence Coherence looks at neighbouring sentences. Multi-Step Coherence looks at long reasoning chains. Conversation Coherence looks across turns of a chat.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a teacher explaining photosynthesis. One teacher starts with sunlight and moves to chlorophyll then glucose then oxygen. Another says the same true facts in a random order and adds a line about the monsoon. Both are correct but only the first is coherent. Coherence checks a model's answer for that same clear order.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support bot answered failed UPI payment questions with all the right facts. Users still asked follow up questions like so will I get my money back. Reading the answers showed why. The bot listed facts about NPCI and settlement and reversal in a random order and the answer to the user's real worry got lost in the middle. A coherence score on a sample of chats made the problem measurable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Correctness checks each statement on its own. Coherence is needed because a set of true statements can still fail to answer the question in a way a person can follow.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Main point | The one thing the answer is trying to say about the question |
| Logical flow | Each idea leads to the next in a sensible order such as cause before effect |
| Transition | The link between two sentences or paragraphs often shown by words like because or so |
| Disjointedness | Jumps to unrelated ideas or ideas used before they are introduced |
| Rubric | The written definition and scale that a human or LLM judge uses to give a score |

### 3.2 Fundamental principles

Coherence is about structure not truth. A judge must be told clearly not to reward or punish facts. Coherence also needs a rubric. A widely used definition from the SummEval benchmark says a coherent text is well structured and well organised and builds from sentence to sentence into a body of information rather than a heap of related facts. Without a shared definition two raters or two judge prompts will score the same answer differently.

![Correctness covered earlier checking whether each individual statement is true compared with Coherence checking whether all those true statements actually flow together sensibly](../images/coherence/1785955170522-474018576.png)

*This comparison shows exactly why coherence matters as a distinct quality dimension separate from correctness.*

### 3.3 Important components

- A written rubric with a definition of coherence and a 1 to 5 scale.
- A judge that is a human rater or an LLM given the rubric and the question and the answer.
- Several judge samples per answer so one noisy score does not decide the result.
- A check of the judge against human ratings before its scores are trusted.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model produces a multi-sentence response.
> - Each sentence is checked against the ones around it for a sensible connection.
> - Any abrupt disjointed transition is identified directly.
> - A coherence score reflects how smoothly the full response actually reads.

### 4.2 Internal processing

The judge is given the rubric and asked to find the main point and walk through the sentences before it gives a score. Asking for reasoning first and then a score in a fixed format such as Score: 4 is the G-Eval pattern and it makes scores more stable. The code parses the last Score line. It runs the judge a few times and reports the average and the spread. A large spread means the answer is borderline or the rubric is unclear and the item goes to a human.

![A model producing a multi-sentence response each sentence checked against the ones around it for a sensible connection any abrupt disjointed transition identified directly a coherence score reflecting how smoothly the full response actually reads](../images/coherence/1785955172289-157910637.png)

*This flow is exactly the practical process behind checking whether a response reads as one smooth connected whole.*

### 4.3 Data flow

A sample of production answers or a fixed test set goes to the judge along with the question. Each result stores the average score and the spread and the judge's reasoning text and the model and prompt version. Low scores and high spread items go to a review queue. A weekly view shows the coherence average per feature so a drop after a prompt or model change is visible.

![Why coherence matters even when every fact is correct including a disjointed answer being genuinely hard to read even when every fact is right setting up Sentence Coherence and Multi-Step Coherence both covered next and directly affecting how trustworthy and professional an answer actually feels](../images/coherence/1785955175114-938381866.png)

*Recognizing these benefits together is exactly why coherence is checked as its own distinct quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A multi sentence answer and its question are passed to a judge with a written coherence rubric. The judge explains and then scores from 1 to 5 several times. The average and spread are stored and low or uncertain answers go to human review.

![A multi-sentence answer generated for a real complex question each sentence checked for a sensible logical connection to the ones around it any abrupt or disjointed transition flagged directly a coherence score reflecting whether the full answer reads as one smooth logical whole](../images/coherence/1785955178607-215944402.png)

*This end-to-end view is exactly how coherence checks the overall flow and connection of a full response.*

### 5.2 Component interaction

- The next lesson covers Sentence Coherence which checks the link between each pair of neighbouring sentences.
- Coherence is the parent of Sentence Coherence and Multi-Step Coherence and Conversation Coherence which follow in this module.
- It is related to Fluency later in this module. Fluency is about grammar and word choice within sentences. Coherence is about how the sentences fit together.

### 5.3 Scalability considerations

An LLM judge which you met under Reference Free Evaluation in Module 1 can score coherence on thousands of answers. Three samples per answer triple the cost so many teams use one sample for routine monitoring and three only for test sets or borderline scores.

### 5.4 Where it fits in production

Coherence matters most for longer answers such as explanations and reports and summaries and agent final replies. For one line answers it adds little.

---

## 6. Examples

### 6.1 Beginner example

Judges do not always reply in the exact format you asked for. A small parser that pulls out the 1 to 5 score and fails loudly when there is none is the first piece of any coherence check.

```python
import re

def parse_score(raw):
    match = re.search(r"\b([1-5])\b", raw)
    if not match:
        raise ValueError(f"no 1 to 5 score in judge output: {raw!r}")
    return int(match.group(1))

for raw in ["4", "Score: 3", "I would rate this 2/5.", "Coherence = 5"]:
    print(repr(raw), "->", parse_score(raw))

# Output:
# '4' -> 4
# 'Score: 3' -> 3
# 'I would rate this 2/5.' -> 2
# 'Coherence = 5' -> 5
```

### 6.2 Intermediate example

Before trusting a judge compare its scores with human scores on the same answers. Spearman correlation checks whether both rank the answers in the same order.

```python
from scipy.stats import spearmanr

human = [5, 4, 2, 1, 3, 4, 2, 5]
judge = [5, 3, 2, 2, 3, 4, 1, 4]

rho, p_value = spearmanr(human, judge)
print(f"Spearman correlation: {rho:.2f}")
print("Judge is usable" if rho >= 0.7 else "Fix the judge prompt first")

# Output:
# Spearman correlation: 0.90
# Judge is usable
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team generating weekly sales reports from data found that the model produced correct but disconnected bullet points. They added an instruction to start with the main finding and explain each number in relation to it. The average coherence score on their test set rose and the number of manager questions per report fell.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a coherence scorer in the G-Eval style. The rubric defines coherence and asks for steps and a final Score line. The scorer samples the judge several times and flags answers with a wide spread. The offline judge returns fixed replies so the code runs without an API key.

```python
# A simplified illustration of coherence scoring
def build_coherence_prompt(response):
    return f"""Rate how well the following response holds together as a clear, logical whole, from 1 to 5.
Response: {response}
Return only the number."""

def score_coherence(llm_judge_fn, response):
    prompt = build_coherence_prompt(response)
    score = llm_judge_fn(prompt)
    return {"response": response, "coherence_score": score}

if __name__ == "__main__":
    def fake_judge(prompt):
        return 4  # a stand-in for a real LLM judge call
    result = score_coherence(fake_judge, "First, we saw growth in Q1. This growth continued into Q2, driven by new product launches.")
    print(result)
```

```python
import re
from statistics import mean

COHERENCE_PROMPT = """You are grading the coherence of an answer.
Coherence means the answer is well structured and well organised.
It builds from sentence to sentence into one body of information about the question.
It is not a heap of related facts. Do not judge whether the facts are true.

Question: {question}
Answer: {answer}

Steps: find the main point. Check that each sentence supports it in a sensible order.
Note any jump to an unrelated idea or any idea used before it is introduced.
End your reply with a line of the form Score: N where N is 1 to 5."""

def parse_score(raw):
    found = re.findall(r"Score:\s*([1-5])\b", raw)
    if not found:
        raise ValueError(f"no score in judge output: {raw[-80:]!r}")
    return int(found[-1])

def score_coherence(judge, question, answer, samples=3):
    prompt = COHERENCE_PROMPT.format(question=question, answer=answer)
    scores = []
    for _ in range(samples):
        try:
            scores.append(parse_score(judge(prompt)))
        except ValueError:
            continue
    if not scores:
        return {"score": None, "needs_review": True}
    return {"score": round(mean(scores), 2), "spread": max(scores) - min(scores),
            "needs_review": max(scores) - min(scores) >= 2}

if __name__ == "__main__":
    question = "Why did my UPI payment fail but money got debited?"
    good = ("This usually happens when your bank debits the amount but the confirmation "
            "does not reach the merchant in time. Because the payment is incomplete RBI "
            "rules require the bank to reverse it automatically. So the money normally "
            "returns by the next working day without you doing anything.")
    bad = ("NPCI runs UPI. Your bank may reverse it. Merchants get settlements daily. "
           "This usually happens when confirmation does not reach the merchant. UPI Lite "
           "works offline for small amounts.")
    canned = {
        good: iter(["Main point is clear. Score: 5", "Score: 4", "Each step follows. Score: 5"]),
        bad: iter(["Jumps around. Score: 2", "Score: 1", "Unrelated last sentence. Score: 2"]),
    }

    def offline_judge(prompt):
        answer = prompt.split("Answer: ", 1)[1].split("\n", 1)[0]
        return next(canned[answer])

    print("good:", score_coherence(offline_judge, question, good))
    print("bad: ", score_coherence(offline_judge, question, bad))

# Output:
# good: {'score': 4.67, 'spread': 1, 'needs_review': False}
# bad:  {'score': 1.67, 'spread': 1, 'needs_review': False}
```

To use a real LLM judge pass a function like this one in place of offline_judge. Keep a temperature above zero or use different judge models so the samples can differ. It needs the openai package and an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- COHERENCE_PROMPT gives the judge a definition and tells it not to judge truth. It asks for short reasoning and a final Score line.
- parse_score reads the last Score line and raises an error when there is none so bad output is never silently counted.
- score_coherence averages several samples and reports the spread. A spread of 2 or more sends the answer to human review.
- The good answer gives the cause then the rule then what the user should expect and averages 4.67. The bad answer has the same facts in a jumbled order with an unrelated last sentence and averages 1.67.

### 7.3 Best coding practices

- Score coherence separately from correctness and tell the judge not to judge facts.
- Write the rubric down and keep it fixed so scores are comparable over time.
- Validate the judge against human ratings before using its scores for decisions.
- Store the judge's reasoning so a low score can be understood without rerunning it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval GEval lets you write a coherence criterion and scores answers with an LLM judge in the G-Eval style.
- The azure-ai-evaluation package from Microsoft includes a CoherenceEvaluator that returns a 1 to 5 score with a reason.
- Human Evaluation from the RAG and Vector Search course gives the human ratings you use to validate an automated coherence judge.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 usually report coherence next to relevance and fluency and correctness so you can see which dimension changed after a release.

### 8.3 Tools

Tracing tools such as Langfuse and LangSmith can store a coherence score on each trace and filter low scores for review. scipy.stats gives Spearman and Kendall correlations to compare a judge with human ratings.

### 8.4 When to use each

Use Coherence for one overall number per answer. Use Sentence Coherence when you need to find where the flow breaks. Use Multi-Step Coherence for reasoning chains and agent plans and Conversation Coherence for multi turn chats.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches answers that are correct but hard to follow.
- Works without a reference answer so it fits open ended generation.
- Easy to track over time once the rubric is fixed.

### 9.2 Drawbacks

- Coherence is more subjective than correctness so raters and judges disagree more.
- LLM judges can prefer longer or more polished answers and may favour text from their own model family.
- Very short answers have too little structure to score meaningfully.

### 9.3 Trade-offs

Coherence scoring adds judge cost and some subjectivity. In return it catches a real failure that correctness checks miss. Sampling and a fixed rubric keep both the cost and the noise under control.

### 9.4 Common mistakes

- Assuming an answer with all correct facts must be coherent.
- Mixing coherence and correctness into one vague overall score.
- Using a judge prompt with no definition and no fixed scale.
- Trusting judge scores without ever comparing them with human ratings.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to score coherence with a written rubric on a 1 to 5 scale and track it separately from correctness. Benchmarks such as SummEval and methods such as G-Eval use this setup.

### 10.2 Optimization techniques

Ask the judge for brief reasoning before the score. Sample more than once for borderline items. Use a judge model from a different family than the model being judged when you can.

### 10.3 Performance recommendations

Keep a set of 50 to 100 human rated answers and check judge agreement on it after every judge prompt change. Aim for a Spearman correlation of about 0.7 or more before you rely on the judge.

---

## 11. Real Company Usage

### 11.1 SummEval

SummEval from 2021 collected expert ratings of model summaries on coherence and consistency and fluency and relevance. Its coherence definition about building a body of information rather than a heap of facts is still used in many judge prompts.

### 11.2 G-Eval

G-Eval by Liu and others from 2023 asked GPT-4 to reason through evaluation steps and then fill in a score. On SummEval it agreed with human coherence ratings better than older metrics such as ROUGE and BERTScore.

### 11.3 DUC linguistic quality

NIST's Document Understanding Conferences asked assessors to rate summaries on linguistic quality questions. One of them was structure and coherence. This is one of the earliest large scale uses of a coherence rubric.

### 11.4 UniEval

UniEval from 2022 turned evaluation into yes or no questions such as is this a coherent summary and trained one model to answer them for several dimensions including coherence.

### 11.5 Azure AI Evaluation

Microsoft's azure-ai-evaluation SDK ships a coherence evaluator that uses an LLM to rate how logically an answer flows from 1 to 5. Teams on Azure use it in their evaluation runs.

### 11.6 DeepEval GEval

The open source DeepEval library implements G-Eval so you can define a coherence criterion in plain language and get a score and a reason for each answer in a test run.

### 11.7 Production architecture

A typical setup scores a daily sample of long answers with a rubric based judge and stores score and spread and reasoning per trace. Low and uncertain items go to a review queue and a dashboard tracks the average per feature and per release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and validate a coherence judge for a feature that writes long answers such as an FAQ bot or a report writer.

### 12.2 Step-by-step implementation

1. Collect 30 long answers and rate their coherence from 1 to 5 yourself.
2. Write a rubric prompt like the one in section 7 and score the same answers with an LLM judge.
3. Compute the Spearman correlation between your ratings and the judge's.
4. Look at the answers where you and the judge disagree most and improve the rubric. Then describe one prompt change that would fix the weakest answers.

### 12.3 Production-ready approach

A production ready approach uses a fixed rubric and a validated judge with sampled scoring and stored reasoning. It tracks coherence separately from correctness for each long answer feature.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that answers with correct but disconnected bullet points or puts the actual answer after several lines of background. Another is a RAG answer that stitches chunks together in retrieval order rather than logical order.

### 13.2 Debugging techniques

When coherence is low read the judge's reasoning for five low scoring answers. Check whether the problem is order or an off topic sentence or a missing link. For RAG answers check whether the text follows the chunk order.

### 13.3 Monitoring

Track the average coherence per feature and per release and the share of answers scoring 2 or lower. Alert on a drop after a model or prompt change.

### 13.4 Logging

Log the score and spread and the judge's reasoning and the judge prompt version along with the answer id.

### 13.5 Security

Text injected through a retrieved web page or document can appear as an abrupt off topic paragraph. A sudden coherence drop on RAG answers is worth checking for injected content.

### 13.6 Cost optimization

Use one judge sample for routine monitoring and more only for borderline or test set items. A small judge model is often enough once it is validated against human ratings.

---

## 14. Summary

### 14.1 Key takeaways

- Coherence checks whether a response builds into one clear and logical whole.
- True statements can still be incoherent so coherence is scored separately from correctness.
- A written rubric and a judge validated against human ratings make coherence scores trustworthy.

### 14.2 Important points to remember

- Tell the judge to ignore truth and judge only structure.
- Sample the judge more than once for borderline answers and review high spread items.
- The next lesson covers Sentence Coherence which checks the link between each pair of neighbouring sentences.

### 14.3 Quick revision

Coherence checks whether the sentences of a response build into one logical whole. It catches answers that are correct but hard to follow. The next lesson covers Sentence Coherence which checks the link between each pair of neighbouring sentences.

