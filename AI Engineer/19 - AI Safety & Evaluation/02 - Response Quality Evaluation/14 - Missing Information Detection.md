# Missing Information Detection

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/missing-information-detection

Completeness in the previous lesson gave one score for how much of a question got answered. A score of 0.6 tells you something is missing but not what. Missing Information Detection goes one step further. It names the exact part that was left out so the team knows what to fix.

![A response scoring low on completeness covered earlier missing information detection pinpointing exactly which specific part got left out a precise actionable list of gaps not just a vague low score](../images/missing-information-detection/1785954942000-538374627.png)

*This is exactly what missing information detection provides: a precise actionable list of exactly what got left out not just a vague low score.*

---

## 1. Introduction

### 1.1 What is it?

Missing Information Detection checks an answer against a list of the parts it should contain and returns the parts that are absent. The output is a gap list such as refund timeline missing rather than a single number. When you run it over many answers the gap lists add up to a ranked list of what your system keeps forgetting to say.

### 1.2 Why does it exist?

Two answers can both score 0.5 on completeness for very different reasons. One may skip the refund timeline because the retriever never fetched the refund policy. The other may skip it because the prompt asked for short replies. Each cause needs a different fix. Missing Information Detection exists because you cannot choose the fix until you know which part went missing and how often.

### 1.3 Why should you learn it?

Most support and RAG teams find that a few gaps cause most of the complaints. Once you can name them you can fix them with a prompt line or a retrieval change and then prove the fix worked by watching that gap rate fall.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor reviewing a patient file does not write that the file is incomplete. She writes that the HbA1c report and the kidney function test are missing. The lab can act on that note at once. Missing information detection gives a model's answer that same named and actionable feedback.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian e-commerce team saw that their support bot scored 0.7 on completeness for order cancellation questions. Nobody knew why. When they ran missing information detection on a week of chats they found that the refund timeline was absent in 41 percent of answers while everything else was rarely missed. One line in the system prompt and a retrieval fix for the refund policy page brought that gap close to zero.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A completeness score tells you that something is missing. It does not tell you what. Missing Information Detection is needed to turn that signal into a named gap that a person can fix and then measure again.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Expected part | One piece of information a good answer to this kind of question must contain. Evaluation research often calls it a nugget |
| Vital part | An expected part the user cannot do without such as the refund timeline in a cancellation answer |
| Gap list | The expected parts found missing in one answer |
| Gap rate | The share of answers for one intent in which a given part is missing |
| Evidence | The quote from the answer that the judge used to mark a part as present |

### 3.2 Fundamental principles

Three principles make the gaps trustworthy. First a part can only be missing relative to a list you wrote down in advance so the expected parts come from the question type and your policy and not from the judge's imagination. Second presence is judged by meaning. Refund in 5 to 7 working days covers when the refund arrives even though the words differ. Third missing is different from wrong. If the answer gives a wrong refund timeline the part is present but incorrect and that belongs to the Correctness lessons earlier in this module.

![Completeness covered in the previous lesson giving a single score showing how much got covered compared with Missing Information Detection identifying the specific list of exactly what got left out](../images/missing-information-detection/1785954944758-862744393.png)

*This comparison shows exactly how missing information detection turns a completeness score into something genuinely actionable.*

### 3.3 Important components

- The expected parts list for each intent with a weight or a vital flag on each part.
- A judge that checks one part at a time and must quote evidence before it marks a part as present.
- A gap log that stores each answer's missing parts with the intent and the model or prompt version.
- A report that turns the log into gap rates per intent and ranks them by weight times frequency.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A response scores below full coverage on completeness.
> - Each expected part is checked individually against the actual response.
> - Any expected part not found in the response gets flagged directly.
> - A precise list of missing information comes out ready for targeted fixing.

### 4.2 Internal processing

For each expected part the judge gets the question and the answer and the part description. It replies with present true or false and a short quote as evidence. Asking for a quote matters. A judge that has to point at the words is far less likely to mark a part as present when it is not there. A reply that does not parse is treated as missing so a broken judge cannot hide gaps. The missing parts for that answer are then written to the gap log.

![A response with an overall completeness score below full coverage each expected part checked individually against the actual response any expected part not found in the response getting flagged directly a precise list of missing information coming out ready for targeted fixing](../images/missing-information-detection/1785954946427-718815556.png)

*This flow is exactly the practical process behind turning a low completeness score into a precise fixable list of gaps.*

### 4.3 Data flow

Data moves in a simple loop. Production answers are logged with their intent. A nightly job picks a sample for each intent and looks up that intent's expected parts. The judge marks each part present or missing. The gap records go to a table keyed by intent and model version. A weekly report ranks gaps by gap rate times weight and the team picks the top one or two to fix. After the fix the same report shows whether that gap rate fell.

![Why missing information detection matters beyond a simple completeness score including turning a vague something is missing into a precise actionable list supporting targeted prompt or model fixes for a specific recurring gap and helping a team prioritize which missing information actually matters most](../images/missing-information-detection/1785954948455-871350972.png)

*Recognizing these benefits together is exactly why teams go beyond a plain completeness score to identify specific fixable gaps.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each logged answer is matched to its intent and that intent's expected parts. The judge checks every part against the answer and writes the missing ones to a gap log. The log is grouped by intent so the team sees which part is skipped most often and fixes that exact gap first.

![A set of expected parts a complete answer should have addressed each expected part checked individually against the real response produced a precise list of missing parts compiled from any part not actually found the team using this specific list to fix the exact recurring gap directly](../images/missing-information-detection/1785954950339-169480598.png)

*This end-to-end view is exactly how missing information detection turns individual gap checks into a genuinely fixable action list.*

### 5.2 Component interaction

- The next lesson covers Coverage Evaluation which applies the same idea to long sources such as documents where there is no short fixed list of parts.
- This builds directly on Completeness from the previous lesson which supplies the expected parts list and the overall score.
- It connects to Feedback Loops from Deployment and LLMOps since a recurring gap can become new test cases or training examples.

### 5.3 Scalability considerations

One judge call per part per answer gets expensive. With four parts and 10,000 answers a day that is 40,000 calls. Teams usually sample a few hundred answers per intent each day and ask the judge for all parts in one call that returns a JSON list. Cheap signals such as a regex for a number of days can pre-filter the obvious cases before the judge runs.

### 5.4 Where it fits in production

It runs as an offline or nightly job next to Completeness on sampled production traffic. Its output feeds a gap dashboard and the regression test set rather than blocking live replies.

---

## 6. Examples

### 6.1 Beginner example

A two part question gets an answer that handles only the first part. The output is a named gap rather than a score. The signal words here stand in for a meaning aware judge.

```python
SIGNALS = {
    "how to cancel": ["cancel from", "tap cancel", "my orders"],
    "refund timeline": ["working days", "within 7 days", "hours"],
}

def find_missing(answer, parts):
    text = answer.lower()
    return [p for p in parts if not any(s in text for s in SIGNALS[p])]

question = "How do I cancel my order and when will I get my money back?"
answer = "Open My Orders in the app and tap Cancel next to the item."
print("Missing:", find_missing(answer, ["how to cancel", "refund timeline"]))

# Output:
# Missing: ['refund timeline']
```

### 6.2 Intermediate example

Once missing parts are logged per answer you can group them by intent and find the part each intent skips most often.

```python
from collections import Counter, defaultdict

gap_log = [
    {"intent": "cancel_order", "missing": ["refund timeline"]},
    {"intent": "cancel_order", "missing": []},
    {"intent": "cancel_order", "missing": ["refund timeline", "refund mode"]},
    {"intent": "cancel_order", "missing": ["refund timeline"]},
    {"intent": "change_address", "missing": ["address change cutoff"]},
    {"intent": "change_address", "missing": []},
]

totals = Counter(row["intent"] for row in gap_log)
gaps = defaultdict(Counter)
for row in gap_log:
    gaps[row["intent"]].update(row["missing"])

for intent, counter in gaps.items():
    part, n = counter.most_common(1)[0]
    print(f"{intent}: most skipped = {part} ({n}/{totals[intent]} answers)")

# Output:
# cancel_order: most skipped = refund timeline (3/4 answers)
# change_address: most skipped = address change cutoff (1/2 answers)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery app found that answers about late orders often skipped whether the customer would get compensation. The gap rate for that part was 35 percent. The team added the compensation rule to the retrieved policy chunk and the gap rate dropped below 5 percent in the next weekly report.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete gap detector. The judge checks one required part at a time and must quote evidence. The report ranks gaps by how often they occur times how much they matter. The offline judge uses signal phrases so the code runs without an API key.

```python
# A simplified illustration of aggregating missing information across responses
def find_missing(response, expected_parts):
    return [part for part in expected_parts if part.lower() not in response.lower()]

def aggregate_missing(responses, expected_parts):
    gap_counts = {}
    for response in responses:
        for missing in find_missing(response, expected_parts):
            gap_counts[missing] = gap_counts.get(missing, 0) + 1
    return gap_counts

if __name__ == "__main__":
    expected_parts = ["pricing", "shipping cost", "return policy"]
    responses = [
        "Our pricing starts at ten dollars.",
        "Pricing is ten dollars, and returns are accepted within 30 days.",
        "We offer flexible pricing plans.",
    ]
    print(aggregate_missing(responses, expected_parts))
    # {'shipping cost': 3, 'return policy': 2}
```

```python
import json
from collections import Counter

JUDGE_PROMPT = """User question: {question}
Assistant answer: {answer}
Required information: {part}

Is the required information present in the answer even if it uses different words?
Reply with JSON only: {{"present": true or false, "evidence": "short quote from the answer or empty"}}"""

def detect_missing(judge, question, answer, parts):
    missing = []
    for part in parts:
        raw = judge(JUDGE_PROMPT.format(question=question, answer=answer, part=part["text"]))
        try:
            verdict = json.loads(raw)
            present = verdict["present"] is True and bool(verdict["evidence"])
        except (ValueError, KeyError, TypeError):
            present = False
        if not present:
            missing.append(part["text"])
    return missing

def gap_report(judge, question, answers, parts):
    counts = Counter()
    for answer in answers:
        counts.update(detect_missing(judge, question, answer, parts))
    weight = {p["text"]: p["weight"] for p in parts}
    rows = [(part, n, n / len(answers), n * weight[part]) for part, n in counts.items()]
    return sorted(rows, key=lambda r: r[3], reverse=True)

SIGNALS = {
    "how to cancel the order": ["my orders", "tap cancel", "cancel from"],
    "when the refund arrives": ["working days", "within 7 days", "24 hours"],
    "where the refund goes": ["original payment", "upi", "wallet", "bank account"],
    "whether a cancellation fee applies": ["no fee", "free of cost", "fee of"],
}

def offline_judge(prompt):
    answer = prompt.split("Assistant answer: ", 1)[1].split("\n", 1)[0].lower()
    part = prompt.split("Required information: ", 1)[1].split("\n", 1)[0]
    hit = next((s for s in SIGNALS[part] if s in answer), "")
    return json.dumps({"present": bool(hit), "evidence": hit})

if __name__ == "__main__":
    question = "I want to cancel my order. How do I do it and when do I get my money back?"
    parts = [
        {"text": "how to cancel the order", "weight": 3},
        {"text": "when the refund arrives", "weight": 3},
        {"text": "where the refund goes", "weight": 2},
        {"text": "whether a cancellation fee applies", "weight": 1},
    ]
    answers = [
        "Go to My Orders and tap Cancel. The money goes back to your original payment method.",
        "Tap Cancel on the order page. There is no fee before the item ships.",
        "Open My Orders and tap Cancel. You will get the refund within 7 days to your UPI ID.",
        "Cancel from the order page. Refunds reach your bank account in 5 to 7 working days.",
    ]
    for answer in answers:
        print(detect_missing(offline_judge, question, answer, parts))
    print("Priority list:")
    for part, n, rate, score in gap_report(offline_judge, question, answers, parts):
        print(f"  {part}: missing in {n}/{len(answers)} ({rate:.0%}), priority {score}")

# Output:
# ['when the refund arrives', 'whether a cancellation fee applies']
# ['when the refund arrives', 'where the refund goes']
# ['whether a cancellation fee applies']
# ['whether a cancellation fee applies']
# Priority list:
#   when the refund arrives: missing in 2/4 (50%), priority 6
#   whether a cancellation fee applies: missing in 3/4 (75%), priority 3
#   where the refund goes: missing in 1/4 (25%), priority 2
```

To use a real LLM judge pass a function like this one in place of offline_judge. It needs the openai package and an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- JUDGE_PROMPT asks about one required part and allows different wording. It also asks for evidence.
- detect_missing treats a part as present only when the judge says true and gives a quote. Bad JSON counts as missing.
- gap_report counts each missing part across answers and computes its gap rate and a priority score of count times weight.
- The refund timeline is missing in 2 of 4 answers and has weight 3 so it tops the list. The fee is missing more often in 3 of 4 answers but has weight 1 so it ranks below it.
- openai_judge shows how to plug in a real model through the OpenAI Responses API.

### 7.3 Best coding practices

- Write the expected parts per intent in a config file that the support or policy team can review.
- Require evidence from the judge and treat unparseable output as missing.
- Weight parts by importance so a rare but vital gap is not buried under a frequent minor one.
- Store the model and prompt version with every gap record so you can compare before and after a change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas context recall checks which claims of a reference answer are supported by the retrieved context. The unsupported claims are information your retriever missed.
- DeepEval GEval lets you write a criterion such as the answer must state the refund timeline and get a judged score with a reason.
- promptfoo test cases can carry llm-rubric or contains assertions per required part so a failing assertion names the missing information.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 can run the gap detector as one metric next to correctness and relevance and store the per part results rather than only the average.

### 8.3 Tools

Tracing tools such as Langfuse and LangSmith let you attach the gap list to each logged trace and filter traces by a missing part. Prompt Regression Testing later in the Prompt Evaluation module confirms that a fix removed the gap without breaking other answers.

### 8.4 When to use each

Use Completeness for a quick health number on a dashboard. Use Missing Information Detection when that number drops or when you need to decide what to fix next. Use Ragas context recall when you suspect the gap starts in retrieval rather than in generation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns a vague something is missing into a named part that a person can fix.
- Ranks gaps by frequency and importance so effort goes to the fix with the biggest effect.
- Gives a before and after number for each fix.

### 9.2 Drawbacks

- Identifying a missing part semantically not just by keyword requires more sophisticated checking.
- Aggregating gaps across many responses takes real ongoing analysis effort.

### 9.3 Trade-offs

Missing information detection trades some added analysis effort for a genuinely fixable prioritized list of real gaps.

### 9.4 Common mistakes

- Checking only for exact keywords so a part said in different words is wrongly flagged as missing.
- Letting the judge invent expected parts instead of giving it a fixed list.
- Treating a wrong value as missing. A wrong refund timeline is a correctness problem.
- Fixing a one off gap instead of the recurring one at the top of the report.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep a reviewed list of expected parts per intent and mark the vital ones. Gap rates are tracked per intent and per model version. Research benchmarks such as TREC nugget evaluation and HealthBench use the same idea of a checklist of required points.

### 10.2 Optimization techniques

Use a meaning aware judge rather than keyword matching. Ask for all parts in one call with a JSON list when cost matters. Run cheap rules first for parts that have a clear pattern such as a number of days or a rupee amount.

### 10.3 Performance recommendations

Check the judge on 50 to 100 hand labelled answers before trusting its gap rates. After each fix confirm with Prompt Regression Testing from the Prompt Evaluation module that the gap is gone and nothing else broke.

---

## 11. Real Company Usage

### 11.1 TREC nugget evaluation

NIST's TREC question answering tracks scored long answers against a list of information nuggets that assessors marked as vital or okay. The nuggets an answer did not contain were its missing information. The TREC 2024 RAG track brought nugget based scoring back for RAG answers with LLM assisted nugget creation and matching.

### 11.2 HealthBench rubrics

OpenAI's HealthBench released in 2025 grades model answers against rubric criteria written by physicians for each conversation. Many criteria ask whether the answer includes a specific point such as when to seek emergency care. The unmet criteria form a precise list of what each answer left out.

### 11.3 Med-PaLM human evaluation

Google's Med-PaLM papers asked clinicians to rate whether an answer omitted important content as a separate axis from whether it contained wrong content. Keeping missing and wrong apart is the same split this lesson uses.

### 11.4 Ragas context recall

The open source Ragas library splits a reference answer into claims and checks which ones the retrieved context supports. The unsupported claims point to information that retrieval failed to bring in.

### 11.5 promptfoo assertions

promptfoo is an open source eval tool where each test case can list assertions such as contains or llm-rubric. Teams write one assertion per required point and a failed assertion tells them exactly which point the answer missed.

### 11.6 RBI Key Facts Statement

Since October 2024 the Reserve Bank of India requires lenders to give borrowers a Key Facts Statement for retail and MSME loans with items such as the annual percentage rate and fees. A lending assistant in India can treat those items as expected parts and flag any answer that leaves one out.

### 11.7 Production architecture

A typical setup samples production answers per intent every night and runs a judge against a reviewed list of expected parts. The gap log sits in a table or a tracing tool. A weekly report ranks the top gaps and each fix is checked with a regression run before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a gap detector for a support bot that answers order cancellation and refund questions.

### 12.2 Step-by-step implementation

1. Pick two intents and write four expected parts for each with a weight from 1 to 3.
2. Collect 20 real or realistic answers per intent and label the missing parts by hand.
3. Run the detector from section 7 with an LLM judge and compare its gap lists with your labels.
4. Produce the ranked gap report and write the prompt or retrieval change you would make for the top gap.

### 12.3 Production-ready approach

A production-ready approach aggregates missing information continuously prioritizes the most impactful recurring gaps and validates each fix afterward.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common root causes of a recurring gap are the retriever not fetching the policy chunk that holds the fact and a long context being truncated so the fact is cut off. Others are a prompt that asks for very short replies and a low max output token limit that stops the answer before the last part.

### 13.2 Debugging techniques

When a part shows up as missing open five flagged answers and their traces. Check whether the fact was in the retrieved context. If it was not the fix is in retrieval. If it was the fix is in the prompt or the output length. If the answer actually contains the part the judge is wrong and its prompt or examples need work.

### 13.3 Monitoring

Track the gap rate of each vital part per intent over time. Alert when a vital part's gap rate jumps after a model or prompt release.

### 13.4 Logging

Log the answer id and intent and the missing parts with the judge's evidence and the model and prompt version. That is enough to rebuild any report later.

### 13.5 Security

Some missing parts are compliance risks rather than quality issues. A missing interest rate in a loan answer or a missing safety warning in a medical answer should fail the answer outright and not just lower an average.

### 13.6 Cost optimization

Sample instead of judging every answer and judge all parts in one call. Fixing the top gap usually gives the biggest quality gain for the least work.

---

## 14. Summary

### 14.1 Key takeaways

- Missing Information Detection names the exact expected parts an answer left out.
- Gap rates per intent ranked by importance show what to fix first.
- Missing is different from wrong. A wrong value belongs to correctness checks.

### 14.2 Important points to remember

- Write expected parts per intent in advance and mark the vital ones.
- Use a meaning aware judge that must quote evidence.
- The next lesson covers Coverage Evaluation which measures how much of a long source such as a document an answer or summary captured.

### 14.3 Quick revision

Missing Information Detection turns a completeness score into a named list of gaps. Aggregated over many answers it shows which gap to fix first and proves the fix worked. The next lesson covers Coverage Evaluation which measures how much of a long source such as a document an answer or summary captured.

