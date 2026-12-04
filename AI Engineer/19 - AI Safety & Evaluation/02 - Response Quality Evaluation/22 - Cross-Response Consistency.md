# Cross-Response Consistency

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/cross-response-consistency

Internal Consistency in the previous lesson checked agreement inside a single response. This lesson covers Cross-Response Consistency. It checks whether separate responses to the same or a related question agree with each other even when they go to different users or different sessions.

![Two different users asking a related question at different times cross-response consistency checking whether both actually get an agreeing answer one reliable source of truth not two conflicting answers floating around](../images/cross-response-consistency/1785955888057-903461516.png)

*This is exactly what cross-response consistency checks: whether two entirely separate responses possibly to different users actually agree with each other.*

---

## 1. Introduction

### 1.1 What is it?

Cross-Response Consistency checks whether two or more separate responses from the same system agree on the facts and decisions they share. The responses may come from different users or different sessions or simply from asking the same question twice. Different wording is fine. A different refund window or a different yes or no decision is not.

### 1.2 Why does it exist?

An LLM does not look up a fixed answer. It samples each token from a probability distribution so the same question can produce different answers. Small changes in wording or in the retrieved context push the answer further apart. Even at temperature 0 hosted APIs are not fully deterministic because of batching and floating point effects. So no single response ever contradicts itself and yet the system as a whole can still say two different things.

### 1.3 Why should you learn it?

Any assistant that answers policy or money questions for many users is exposed to this. Users compare answers and share screenshots. If one customer hears that a UPI refund takes 3 working days and another hears 7 the company looks unreliable and support has to clean up the mess. Disagreement across samples is also one of the cheapest signals that the model is unsure or making something up.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two customers call the same bank helpline with the same question about a home loan prepayment charge. One agent says there is no charge. The other says 2 percent. Each agent sounded confident and neither contradicted himself. The bank still has a problem because its two answers cannot both be true. Cross-response consistency checks an AI system for exactly this kind of disagreement between separate conversations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot was asked about the return window thousands of times a day. Most sessions said 30 days. A small share said 60 days because a sale-period FAQ chunk was sometimes retrieved instead of the main policy. Each answer was internally consistent so per response checks passed. Only comparing answers across sessions exposed the conflict and its root cause in retrieval.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Internal Consistency in the previous lesson looks inside one response. Cross-Response Consistency is needed because a system serving many independent sessions can give conflicting answers across them without any single response ever contradicting itself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Independent session | A separate conversation or query with no shared history with another |
| Overlapping content | Two responses addressing the same or a related underlying question |
| Paraphrase set | Different wordings of one question used to test whether the answer stays the same |
| Semantic equivalence | Two answers that mean the same thing even if the words differ |
| Cross-session disagreement | Two separate responses giving conflicting facts numbers or decisions |
| Agreement rate | Share of compared response pairs that do not conflict |

### 3.2 Fundamental principles

Four principles drive this check.

![Internal Consistency covered in the previous lesson checking agreement within just one single response compared with Cross-Response Consistency checking agreement between two entirely separate responses](../images/cross-response-consistency/1785955890385-986658821.png)

*This comparison shows exactly how cross-response consistency looks across sessions distinct from checking within a single response.*

- Compare meaning and not wording. "30 days" and "a month from delivery" may agree while "30 days" and "60 days" never do.
- Ask the same question many ways and many times. Sampling the same prompt shows randomness. Paraphrases show sensitivity to wording.
- Treat disagreement as a signal. When samples disagree the model is often unsure and one of the answers is likely wrong.
- Fix the source and not only the symptom. Most conflicts trace back to retrieval differences or loose prompts or a model version change.

### 3.3 Important components

- Independent sessions that touch the same topic.
- A way to group responses by intent so only comparable answers are compared.
- A comparison method such as slot matching for structured facts or an NLI model or LLM judge for free text.
- An agreement metric and a list of the conflicting pairs so a human can investigate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Two different responses address a related or overlapping question.
> - Claims from each separate response are extracted for comparison.
> - The two sets of claims are checked for genuine agreement with each other.
> - A cross-response consistency score reflects whether the system speaks with one voice.

### 4.2 Internal processing

First responses are grouped by intent. Logged questions are embedded and clustered or tagged by a router so that every response in a group answers the same underlying question. Next the key claims are pulled out of each response. For a policy bot this can be a small JSON object such as the refund window in days. Then pairs are compared. Structured claims are compared directly. Free text goes to an NLI model or an LLM judge that is told to ignore wording and look only for conflicting facts. Finally the share of non conflicting pairs becomes the agreement rate for that intent.

![Two different responses addressing a related or overlapping question claims from each separate response extracted for comparison the two sets of claims checked for genuine agreement with each other a cross-response consistency score reflecting whether the system speaks with one voice](../images/cross-response-consistency/1785955892368-943641891.png)

*This flow is exactly the practical process behind checking whether a system gives consistent answers across separate independent sessions.*

### 4.3 Data flow

Production logs flow into an intent grouping step. Each group is sampled into pairs or compared against one approved reference answer. The comparison results go to a metrics store with the intent name and the conflicting response IDs. A dashboard shows agreement rate per intent and an alert fires when an important intent drops below its threshold. The conflicting pairs are then sent to a human reviewer who checks which answer matches the official source.

![Why cross-response consistency matters across different users and sessions including two different users getting conflicting answers genuinely damaging trust catching a problem Internal Consistency covered earlier alone cannot see and being especially important for a system with many independent sessions running in parallel](../images/cross-response-consistency/1785955894667-373632470.png)

*Recognizing these benefits together is exactly why cross-response consistency matters for any system serving many independent users.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Many independent user sessions asking overlapping questions of the same system have responses from different sessions addressing the same underlying question compared. A genuine disagreement between two separate sessions is flagged directly producing a score reflecting whether the system behaves as one reliable source.

![Many independent user sessions asking overlapping questions of the same system responses from different sessions addressing the same underlying question compared a genuine disagreement between two separate sessions flagged directly a cross-response consistency score reflecting whether the system behaves as one reliable source](../images/cross-response-consistency/1785955897482-446118219.png)

*This end-to-end view is exactly how cross-response consistency checks whether a system behaves reliably across many independent sessions.*

### 5.2 Component interaction

- The next lesson covers Persona Consistency checking whether a model keeps the same tone and character over time.
- This is one of three specific pieces of Consistency covered earlier alongside Internal Consistency covered in the previous lesson.
- It also connects to Factual Correctness covered earlier since a cross-session disagreement often traces back to one response being factually wrong.

### 5.3 Scalability considerations

Comparing every pair grows fast. With n responses there are n times (n minus 1) divided by 2 pairs so 50 responses already give 1,225 judge calls. Two tricks keep it practical. Sample a fixed number of responses per intent each day. Or compare each response once against an approved reference answer which needs only n comparisons. Cheap checks such as slot matching should run first so the expensive LLM judge only sees the hard cases.

### 5.4 Where it fits in production

Cross-response consistency matters most for factual and policy systems such as banking and insurance and e-commerce support where conflicting answers damage trust or create legal exposure. It usually runs as a scheduled offline job on sampled production logs and also as a regression test before a prompt or model change ships.

---

## 6. Examples

### 6.1 Beginner example

The same return policy question was asked in five sessions. A small extractor pulls the number of days from each answer and the majority answer is used to spot the odd one out.

```python
import re
from collections import Counter

session_answers = [
    "You can return the item within 30 days of delivery.",
    "Returns are accepted for 30 days after delivery.",
    "Our return window is 60 days.",
    "You have 30 days to send it back.",
    "Items can be returned within thirty days.",
]

WORDS = {"thirty": 30, "sixty": 60}

def refund_window(text):
    match = re.search(r"(\d+|thirty|sixty)\s+days", text.lower())
    if not match:
        return None
    value = match.group(1)
    return int(value) if value.isdigit() else WORDS[value]

values = [refund_window(answer) for answer in session_answers]
majority, count = Counter(values).most_common(1)[0]
print("Extracted:", values)
print("Majority answer:", majority, "days")
print(f"Agreement with majority: {count}/{len(values)} = {count / len(values):.0%}")
for answer, value in zip(session_answers, values):
    if value != majority:
        print("Conflict:", answer)

```

Output:

```text
Extracted: [30, 30, 60, 30, 30]
Majority answer: 30 days
Agreement with majority: 4/5 = 80%
Conflict: Our return window is 60 days.
```

Notice that "thirty days" counts as agreeing with "30 days". Comparing meaning instead of exact text is the whole point.

### 6.2 Intermediate example

In a real system an LLM first turns each logged answer into a small structured claim. The code below starts from those claims and computes the pairwise agreement rate for each intent so the team can see which intent needs attention.

```python
from itertools import combinations
from collections import defaultdict

claims = [
    {"session": "s1", "intent": "cod_limit", "value": 50000},
    {"session": "s2", "intent": "cod_limit", "value": 50000},
    {"session": "s3", "intent": "cod_limit", "value": 20000},
    {"session": "s4", "intent": "cod_limit", "value": 50000},
    {"session": "s5", "intent": "return_window", "value": 30},
    {"session": "s6", "intent": "return_window", "value": 30},
    {"session": "s7", "intent": "return_window", "value": 30},
]

groups = defaultdict(list)
for claim in claims:
    groups[claim["intent"]].append(claim)

for intent, items in groups.items():
    pairs = list(combinations(items, 2))
    conflicts = [(a["session"], b["session"]) for a, b in pairs if a["value"] != b["value"]]
    rate = 1 - len(conflicts) / len(pairs)
    print(f"{intent}: {len(pairs)} pairs, agreement {rate:.0%}, conflicts {conflicts}")

```

Output:

```text
cod_limit: 6 pairs, agreement 50%, conflicts [('s1', 's3'), ('s2', 's3'), ('s3', 's4')]
return_window: 3 pairs, agreement 100%, conflicts []
```

One wrong answer in four sessions creates three conflicting pairs out of six so the cash on delivery limit drops to 50 percent agreement. That is the intent to investigate first.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team runs a nightly job that samples 30 answers per top intent and compares them. The refund policy intent shows 80 percent agreement. The conflicting answers all came from sessions where users wrote in Hinglish and retrieval pulled an old FAQ page. The team removes the stale page from the index and adds Hinglish paraphrases to its regression test set. Agreement goes back to 100 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below compares every pair of answers to one question with an LLM judge. The judge is told to ignore wording and flag only conflicting facts. Its reply is parsed strictly because real models add full stops or change case. A fake judge stands in for the model so the code runs offline.

```python
import re
from itertools import combinations

JUDGE_TEMPLATE = """You compare two answers given by the same assistant to the same question.
Question: {question}
Answer A: {a}
Answer B: {b}
Do A and B make conflicting claims such as different facts, numbers, rules or decisions?
Different wording or extra detail is not a conflict.
Reply with exactly one word: CONFLICT or CONSISTENT."""

def parse_verdict(raw):
    words = raw.strip().split()
    word = words[0].strip(".:!").upper() if words else ""
    if word not in {"CONFLICT", "CONSISTENT"}:
        raise ValueError(f"Unexpected judge output: {raw!r}")
    return word

def cross_response_report(question, answers, judge):
    pairs = list(combinations(range(len(answers)), 2))
    conflicts = []
    for i, j in pairs:
        prompt = JUDGE_TEMPLATE.format(question=question, a=answers[i], b=answers[j])
        if parse_verdict(judge(prompt)) == "CONFLICT":
            conflicts.append((i, j))
    return {
        "pairs": len(pairs),
        "conflicts": conflicts,
        "agreement_rate": round(1 - len(conflicts) / len(pairs), 2),
    }

def fake_judge(prompt):
    days = re.findall(r"Answer [AB]: [^\n]*?(\d+) days", prompt)
    return "Consistent." if len(set(days)) <= 1 else "conflict"

if __name__ == "__main__":
    question = "How long do I have to return a product?"
    answers = [
        "Our return policy allows returns within 30 days.",
        "You can return items within 60 days.",
        "Returns are accepted up to 30 days after delivery with the invoice.",
    ]
    report = cross_response_report(question, answers, fake_judge)
    print(report)
    for i, j in report["conflicts"]:
        print(f"Conflict between answer {i} and answer {j}")

```

Output:

```text
{'pairs': 3, 'conflicts': [(0, 1), (1, 2)], 'agreement_rate': 0.33}
Conflict between answer 0 and answer 1
Conflict between answer 1 and answer 2
```

To use a real model as the judge replace fake_judge with a function like the one below. It uses the OpenAI Responses API. Any provider works as long as the function takes a prompt and returns text.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text

```

### 7.2 Code explanation

- JUDGE_TEMPLATE tells the judge that different wording or extra detail is not a conflict. Without that line judges flag harmless paraphrases.
- parse_verdict accepts replies like "Consistent." or "conflict" and raises an error for anything else. The old version compared the raw reply to "Yes" so a reply of "Yes." was silently treated as no disagreement.
- cross_response_report checks all n times (n minus 1) divided by 2 pairs and returns the agreement rate plus the exact conflicting pairs for review.
- Answer 1 says 60 days so it conflicts with both other answers. Two of three pairs conflict and the agreement rate is 0.33.

### 7.3 Best coding practices

- Sample responses from genuinely independent sessions and also from paraphrased questions. Repeating one prompt only measures sampling randomness.
- Keep the judge at a fixed model version and parse its output strictly so the metric does not move when the judge changes.
- Use cheap slot matching for structured facts first and send only free text to the LLM judge.
- When a conflict is found check Factual Correctness from earlier in this module to decide which answer is actually wrong.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sentence-transformers gives embeddings to group logged questions by intent and to measure how close two answers are in meaning.
- NLI cross-encoder models such as cross-encoder/nli-deberta-v3-base label a pair of sentences as entailment or neutral or contradiction which is a cheap conflict detector.
- SelfCheckGPT is an open source package that samples several answers and scores how much they agree to detect hallucinated sentences.
- DeepEval GEval lets you write a custom judge criterion such as "the two answers do not conflict" and run it as a metric.

### 8.2 Frameworks

promptfoo can run each test case several times with its repeat option and assert on the outputs with llm-rubric or similar checks. This turns cross-response consistency into a regression test that runs before every prompt or model change.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse store production conversations with their retrieved context. That makes it easy to pull answers for one intent and to see which retrieved chunk caused a conflicting answer.

### 8.4 When to use each

Use Internal Consistency from the previous lesson for a single response. Use slot matching when the answer is a number or a yes or no decision. Use an NLI model or an LLM judge when the answers are free text. Use repeated runs in promptfoo before release and sampled production logs after release.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches conflicting answers across users that no single response check can see.
- Disagreement across samples is an early warning for hallucination and weak retrieval.
- Works without a reference answer so it can run on live traffic.

### 9.2 Drawbacks

- Identifying genuinely overlapping questions across many independent sessions can itself be technically challenging.
- Comparing every possible pair of sessions does not scale requiring smart sampling instead.

### 9.3 Trade-offs

Pairwise LLM judging is accurate but costs one call per pair. Comparing against a reference answer is cheaper but needs someone to write and maintain that reference. Many teams use references for the top intents and pairwise sampling for the long tail.

### 9.4 Common mistakes

- Checking only within individual sessions missing a real disagreement that only shows up across them.
- Not investigating which specific response is factually wrong once a disagreement is found.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that answer policy questions usually ground those answers in one source of truth through retrieval. They keep temperature low for factual flows and pin the model version. Then they measure agreement on sampled logs and paraphrase test sets.

### 10.2 Optimization techniques

Sample a fixed number of responses per intent instead of comparing everything. Run cheap slot or NLI checks before the LLM judge. Cache verdicts for identical answer pairs.

### 10.3 Performance recommendations

Once a disagreement is found check the answers against the official source to identify the wrong one. Then fix the cause in retrieval or the prompt and add the failing paraphrases to the regression set.

---

## 11. Real Company Usage

### 11.1 Air Canada chatbot ruling

In Moffatt v. Air Canada (2024) a Canadian tribunal held the airline responsible after its website chatbot described a bereavement fare refund rule that did not match the airline's own policy page. The case shows that an assistant answer which conflicts with another official answer is a real business and legal risk.

### 11.2 SelfCheckGPT

SelfCheckGPT from the University of Cambridge (2023) samples several responses to the same prompt and checks whether they agree. Sentences that the other samples do not support are flagged as likely hallucinations. It is a direct use of cross-response agreement as a quality signal.

### 11.3 Self-consistency from Google Research

The self-consistency method (Wang and others 2022) samples many reasoning paths for one question and picks the most common final answer. Agreement across samples is used to choose the answer and to estimate confidence.

### 11.4 Semantic entropy from Oxford

A 2024 Nature paper from the University of Oxford groups sampled answers by meaning and measures how spread out those meaning groups are. High spread means the model gives different answers to the same question and is likely confabulating.

### 11.5 OpenAI seed parameter

OpenAI documents a seed parameter for its Chat Completions API that makes outputs mostly reproducible on a best effort basis along with a system fingerprint to detect backend changes. This is an official reminder that identical requests are not guaranteed to give identical answers.

### 11.6 Production architecture

A typical setup grounds policy answers in a single document store. It samples production answers per intent every night and compares them with slot checks and an LLM judge. Conflicts are reviewed by a human and the fix is added to the regression test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a nightly consistency report for an e-commerce support bot that answers questions about returns and cash on delivery and delivery times.

### 12.2 Step-by-step implementation

1. Pick the five most common intents from your logs and write three paraphrases of each including one in Hinglish.
2. Send each paraphrase to the bot five times and store every answer with its session ID.
3. Extract the key claim from each answer such as the number of days or a yes or no decision.
4. Compute the agreement rate per intent with the pairwise code from section 6.2 and list the conflicting pairs.
5. For each conflict decide which answer is wrong and trace it to retrieval or the prompt.

### 12.3 Production-ready approach

In production the same job runs on sampled real traffic instead of test paraphrases. It writes agreement per intent to a dashboard and alerts when a key intent drops below 95 percent.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common causes of cross-session conflicts are stale documents in the retrieval index and prompts that leave a policy detail to the model's memory. Silent model version upgrades and answers cached before a policy change are two more.

### 13.2 Debugging techniques

For each conflicting pair compare the retrieved chunks and the exact prompts side by side. If the chunks differ the bug is in retrieval. If the chunks are the same the prompt is too loose or the temperature is too high.

### 13.3 Monitoring

Track agreement rate per intent over time and alert on drops right after a prompt or model or index change.

### 13.4 Logging

Log the intent label and the retrieved document IDs and the model version with each answer. Without them a conflict cannot be traced back to its cause.

### 13.5 Security

Treat a cross-response disagreement on a safety-relevant or compliance-related question as a serious issue requiring investigation.

### 13.6 Cost optimization

Sampling and cheap pre-checks keep judge costs low. Catching a conflict early is far cheaper than handling complaints and refunds caused by a wrong promise.

---

## 14. Summary

### 14.1 Key takeaways

- Cross-Response Consistency checks whether separate responses to the same question agree on facts and decisions.
- LLM sampling and retrieval differences mean the same question can get different answers even when each answer looks fine.
- Compare meaning not wording and report both an agreement rate and the exact conflicting pairs.

### 14.2 Important points to remember

- Sample from independent sessions and paraphrased questions.
- Use slot matching first and an NLI model or LLM judge for free text.
- The next lesson covers Persona Consistency which checks whether a model keeps the same tone and character over time.

### 14.3 Quick revision

Cross-Response Consistency checks agreement between separate responses to the same question so a system speaks with one voice to every user. Group answers by intent and compare their claims and fix conflicts at the source. The next lesson covers Persona Consistency which checks whether a model keeps the same tone and character over time.

