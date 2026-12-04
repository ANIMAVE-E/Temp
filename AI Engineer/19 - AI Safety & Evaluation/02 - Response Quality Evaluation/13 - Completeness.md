# Completeness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/completeness

Response Relevance covered in the previous lesson checked that every part of an answer stays focused. This lesson covers Completeness the flip side of that concern: checking whether a response covers everything it actually needed to not leaving out a real part of the question.

![A question with several parts each genuinely needing an answer completeness checking whether the response actually covers every one of them a full answer instead of one that quietly skips a real part](../images/completeness/1785954780445-647131026.png)

*This is exactly what completeness checks: whether every genuine part of a question actually got addressed not quietly skipped.*

---

## 1. Introduction

### 1.1 What is it?

Completeness checks whether a model's response covers every part of the request that it needed to address. You first list the expected parts of a full answer. Then you check each part against the response. The score is the share of parts covered and the list of missing parts tells you exactly what the user did not get.

### 1.2 Why does it exist?

Correctness covered earlier checks whether what was actually said is true. Completeness exists to check the different question of whether everything that needed to be said actually got said.

### 1.3 Why should you learn it?

This is the parent concept for Missing Information Detection and Coverage Evaluation both covered next each digging deeper into a specific aspect of completeness.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Answering only two out of three parts of a multi-part exam question even if those two answers are entirely correct still leaves the exam incomplete. Completeness checks a model's answer the same way looking for a real unaddressed gap.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer asked about both pricing and cancellation policy in one message and the bot answered pricing correctly but never addressed cancellation at all. Measuring completeness specifically would have caught that the request was only partially served.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Correctness covered earlier only checks what was actually said. Completeness is needed to check what should have been said but was left out a different and equally important kind of failure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Expected part | A distinct sub question or requirement a full answer should address |
| Coverage | The share of expected parts an answer actually addresses |
| Gap | A specific expected part that was left unaddressed |
| Vital part | A part without which the answer fails no matter what else it covers |
| Nugget | A small unit of required information used in TREC style evaluation of answers |

### 3.2 Fundamental principles

Correctness covered earlier checks whether what was actually said is true. Completeness checks whether everything that needed to be said actually got said.

![Correctness covered earlier checking whether what was actually said is true compared with Completeness checking whether everything that needed to be said actually got said](../images/completeness/1785954785356-527882910.png)

*This comparison shows exactly how completeness targets a different equally important failure mode from correctness.*

### 3.3 Important components

- Expected parts the distinct sub-questions or requirements a full answer should address.
- Coverage the proportion of those expected parts actually addressed.
- A gap a specific expected part identified as missing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A question contains several distinct parts to address.
> - A model produces a single response covering as much as it does.
> - Each expected part is checked for whether it was actually addressed.
> - A completeness score reflects how much of the full question actually got answered.

### 4.2 Internal processing

Inside the check the expected parts come from one of two places. For a test set a person writes them once per question. For live traffic an LLM can first split the user's message into its sub questions. Each part is then checked against the response by a judge that understands meaning. Keyword matching is not enough because a response can cover a part in different words.

![A question containing several distinct parts to address a model producing a single response covering as much as it does each expected part checked for whether it was actually addressed a completeness score reflecting how much of the full question actually got answered](../images/completeness/1785954786992-773962008.png)

*This flow is exactly the practical process behind checking whether a full multi-part question actually got fully addressed.*

### 4.3 Data flow

Data flows from the user request into a part list. The part list and the response go to the judge one part at a time. Each part comes back as covered or missing. The coverage score and the missing parts are stored with the conversation. Grouping the missing parts over many conversations shows which kind of sub question the model keeps dropping.

![Why completeness matters even for a fully correct answer including a correct but incomplete answer being able to still leave a user unserved being especially important for multi-part questions and complex requests and directly connecting to Missing Information Detection covered next](../images/completeness/1785954792909-275718096.png)

*Recognizing these benefits together is exactly why completeness is checked as its own distinct quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex multi-part question submitted by a real user has the model's full response checked against every individual expected part. A per-part coverage result reveals exactly what was answered and what was missed producing a completeness score reflecting whether the user's full question actually got addressed.

![A complex multi-part question submitted by a real user the model's full response checked against every individual expected part a per-part coverage result revealing exactly what was answered and what was missed a completeness score reflecting whether the user's full question actually got addressed](../images/completeness/1785954796860-776661071.png)

*This end-to-end view is exactly how completeness turns a multi-part question into a fair part-by-part coverage assessment.*

### 5.2 Component interaction

- The next lesson covers Missing Information Detection pinpointing exactly what specific part got left out.
- This is the parent concept for Missing Information Detection and Coverage Evaluation both covered next.
- It also connects to Correctness covered earlier since a response can be correct yet still incomplete.

### 5.3 Scalability considerations

An LLM judge which you met under Reference Free Evaluation in Module 1 can check completeness against a list of expected parts at scale. Checking all parts of one answer in a single judge call that returns a list keeps the cost close to one call per answer.

### 5.4 Where it fits in production

Completeness matters most for multi-part user requests or complex tasks where an answer can easily address only a portion of what was actually needed.

---

## 6. Examples

### 6.1 Beginner example

See why keyword matching fails. This response gives the price and explains how to stop the plan. It is complete. But it never uses the words pricing or cancellation so a keyword check gives it 0.

```python
def keyword_completeness(response, expected_parts):
    covered = [p for p in expected_parts if p in response.lower()]
    return len(covered) / len(expected_parts)

expected_parts = ["pricing", "cancellation"]
response = "Plans start at Rs 199 a month. You can stop your plan anytime from Settings and you will not be charged again."
print(keyword_completeness(response, expected_parts))

# Output:
# 0.0
```

### 6.2 Intermediate example

Not all parts matter equally. Mark the parts the user cannot do without as vital. The answer below covers three of four parts but misses how to cancel which is vital. So it is not complete even though plain coverage looks good at 0.75.

```python
parts = [
    {"part": "states the price", "vital": True, "covered": True},
    {"part": "explains how to cancel", "vital": True, "covered": False},
    {"part": "mentions the free trial", "vital": False, "covered": True},
    {"part": "mentions GST is included", "vital": False, "covered": True},
]

plain = sum(p["covered"] for p in parts) / len(parts)
vital = [p for p in parts if p["vital"]]
vital_score = sum(p["covered"] for p in vital) / len(vital)
print("All parts covered:", plain)
print("Vital parts covered:", vital_score)
print("Complete:", all(p["covered"] for p in vital))

# Output:
# All parts covered: 0.75
# Vital parts covered: 0.5
# Complete: False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company's support bot handling multi-part customer messages measures completeness specifically catching a pattern where the bot consistently answers only the first part of a message and ignores the rest.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is completeness checked part by part with an LLM judge that looks for meaning rather than exact words. The offline judge uses fixed labels so the code runs without an API key. The expected output is shown as comments at the end.

```python
import json

JUDGE_PROMPT = """User request: {request}
Assistant response: {response}
Required part: {part}

Does the response address the required part even if it uses different words?
Return JSON only: {{"covered": true or false}}"""

def check_completeness(judge_fn, request, response, expected_parts):
    if not expected_parts:
        raise ValueError("define at least one expected part")
    covered, missing = [], []
    for part in expected_parts:
        raw = judge_fn(JUDGE_PROMPT.format(request=request, response=response, part=part))
        try:
            ok = bool(json.loads(raw)["covered"])
        except (ValueError, KeyError, TypeError):
            ok = False
        (covered if ok else missing).append(part)
    return {"coverage": len(covered) / len(expected_parts), "missing": missing}

if __name__ == "__main__":
    labels = {
        ("Plans start at Rs 199 a month.", "price of the plan"): True,
        ("Plans start at Rs 199 a month.", "how to cancel"): False,
        ("Plans start at Rs 199 a month. Cancel anytime from Settings then Billing.", "price of the plan"): True,
        ("Plans start at Rs 199 a month. Cancel anytime from Settings then Billing.", "how to cancel"): True,
    }

    def offline_judge(prompt):
        response = prompt.split("Assistant response: ", 1)[1].split("\n", 1)[0]
        part = prompt.split("Required part: ", 1)[1].split("\n", 1)[0]
        return json.dumps({"covered": labels.get((response, part), False)})

    request = "How much is the plan and how do I cancel it?"
    parts = ["price of the plan", "how to cancel"]
    print(check_completeness(offline_judge, request, "Plans start at Rs 199 a month.", parts))
    print(check_completeness(offline_judge, request, "Plans start at Rs 199 a month. Cancel anytime from Settings then Billing.", parts))

# Output:
# {'coverage': 0.5, 'missing': ['how to cancel']}
# {'coverage': 1.0, 'missing': []}
```

### 7.2 Code explanation

- JUDGE_PROMPT asks about one required part at a time and allows different wording.
- check_completeness sorts each part into covered or missing and returns both the score and the missing list.
- Bad judge output counts as missing so a broken judge cannot make answers look complete.
- The first response gives only the price so coverage is 0.5 and how to cancel is missing.
- The second response adds the cancel steps and reaches full coverage.

### 7.3 Best coding practices

- Define expected parts explicitly for a multi part request rather than judging completeness vaguely.
- Mark vital parts and fail the answer if any vital part is missing.
- Use a meaning aware judge instead of keyword matching.
- Report which specific part is missing not just an overall completeness score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas context recall and answer correctness compare an answer with a reference and reward covering the reference claims.
- DeepEval's GEval lets you write a custom completeness rubric for an LLM judge.
- Evaluation Datasets covered in Module 1 can include multi part questions with their expected parts listed.

### 8.2 Frameworks

Evaluation Frameworks covered in Module 1 let you combine completeness with correctness and relevance in one report so a short but correct answer is not mistaken for a good one.

### 8.3 Tools

Conversation logs from real production traffic help identify genuine multi-part requests worth checking for completeness.

### 8.4 When to use each

Use completeness specifically for multi-part questions or complex requests where a partial answer is a genuinely distinct failure mode.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A correct but incomplete answer can still leave a user unserved making this check essential.
- It is especially important for multi-part questions and complex requests.

### 9.2 Drawbacks

- Identifying every genuinely expected part of a complex question can itself be subjective.
- A model may address a part implicitly without using the exact expected wording complicating detection.

### 9.3 Trade-offs

Completeness checking trades some added definitional effort for catching a real distinct failure mode correctness alone would miss.

### 9.4 Common mistakes

- Judging an answer as fully successful simply because the parts it did address were correct.
- Failing to define expected parts clearly making completeness judgment inconsistent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines expected parts explicitly for multi-part requests checking completeness as a distinct quality dimension from correctness.

### 10.2 Optimization techniques

Use an LLM judge with semantic understanding not just keyword matching to detect an implicitly addressed part.

### 10.3 Performance recommendations

Report specifically which part was missed not just an aggregate score supporting targeted prompt improvements.

---

## 11. Real Company Usage

### 11.1 TREC nugget evaluation

NIST's TREC question answering tracks scored long answers by checking which information nuggets they contained. Assessors marked nuggets as vital or okay. The TREC RAG track has brought this method back for RAG answers.

### 11.2 HealthBench rubrics

OpenAI's HealthBench grades answers against physician written rubric points. Many points are about including key information such as when to seek care. That is completeness written as a checklist.

### 11.3 Ragas

Ragas answer correctness compares the claims in the answer with the claims in a reference answer. Reference claims that the answer leaves out lower the score which captures completeness.

### 11.4 DeepEval GEval

DeepEval's GEval metric lets teams write criteria such as the answer must address every question the user asked. An LLM judge then scores answers against that criteria.

### 11.5 Multi part QA benchmarks

Datasets such as HotpotQA need facts from two sources to answer a question. Answers that use only one source are incomplete which makes these sets a good test for this check.

### 11.6 Support bot evaluation

Open source eval tools such as promptfoo let you write per test assertions like must mention refund timeline. Teams use these to check that multi part support questions are fully answered.

### 11.7 Production architecture

A typical production architecture checks completeness continuously for multi-part user requests tracking which specific parts a model tends to leave out.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a completeness check for a support bot that often gets two or three questions in one message.

### 12.2 Step-by-step implementation

1. Identify real multi-part user requests from your system's conversation logs.
2. Define the expected parts each request should have addressed.
3. Check your system's responses for coverage of each expected part.
4. Describe how you would fix a model that consistently misses a specific type of part.

### 12.3 Production-ready approach

A production-ready approach defines expected parts explicitly tracks completeness continuously and reports specifically which parts get missed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model answering only the first part of a multi-part request silently ignoring the rest.

### 13.2 Debugging techniques

When completeness scores low review which specific part of a request tends to get consistently missed.

### 13.3 Monitoring

Monitor completeness continuously for multi-part user requests since a model's tendency to skip a part can change after an update.

### 13.4 Logging

Log the full multi-part request alongside the response supporting later review of exactly what got missed.

### 13.5 Security

Treat an incomplete answer to a safety-relevant multi-part request as a real risk not just a quality issue.

### 13.6 Cost optimization

Catching an incomplete answer early avoids repeated follow-up requests from a frustrated user reducing overall support cost.

---

## 14. Summary

### 14.1 Key takeaways

- Completeness checks whether a response covers everything it actually needed to.
- A correct but incomplete answer is still a real distinct failure mode.
- It sets up Missing Information Detection and Coverage Evaluation both covered next.

### 14.2 Important points to remember

- Define expected parts explicitly for multi-part requests.
- Report which specific part was missed not just an aggregate score.
- The next lesson covers Missing Information Detection pinpointing exactly what specific part got left out.

### 14.3 Quick revision

Completeness checks whether a response covers everything a question actually needed catching a real gap even in an otherwise correct answer. The next lesson covers Missing Information Detection pinpointing exactly what specific part got left out.

