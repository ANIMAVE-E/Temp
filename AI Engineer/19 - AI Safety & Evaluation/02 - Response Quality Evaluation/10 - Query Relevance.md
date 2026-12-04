# Query Relevance

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/query-relevance

Relevance in the previous lesson introduced the idea of an answer being on target. This lesson covers Query Relevance which checks whether a response actually addresses the user's specific question. It looks at the intent behind what they typed and not just a general topic match.

![A user's actual question exactly as they typed it query relevance checking whether the response actually addresses that specific question a clear signal for whether the model understood what was really asked](../images/query-relevance/1785954406433-411506207.png)

*This is exactly what query relevance checks: whether a response addresses what a user actually specifically asked.*

---

## 1. Introduction

### 1.1 What is it?

Query Relevance checks whether a model's response actually addresses the intent behind a user's query. Intent means what the user wants to know or do. A user who types cancel subscription wants the steps to cancel. A response about subscription plans shares the topic but misses the intent so it scores low.

### 1.2 Why does it exist?

A response can be on the same general topic as a query while still missing the actual question. Query Relevance exists to check specifically whether the real intent behind the query got addressed.

### 1.3 Why should you learn it?

This is the first of three relevance lessons after the Relevance overview. Context Relevance and Response Relevance come next. In RAG systems these three together tell you whether the question was understood and whether retrieval helped and whether the answer stayed on point.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a librarian "where is the nearest hospital" and getting a book about hospitals is technically on-topic but completely misses what was actually needed. Query relevance catches that same kind of gap in a model's response.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer support bot answered "how do I cancel my subscription" with general information about the subscription plans technically on-topic but not actually addressing the cancellation request. Measuring query relevance specifically revealed how often this mismatch was happening.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A general topic match is not the same as actually answering what a user asked. Query Relevance is needed to check the real specific intent behind a query not just its surface subject.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query intent | What a user actually wants to know or accomplish beyond the literal words |
| Topic match | Sharing a general subject without necessarily addressing the real intent |
| Intent alignment | How closely a response matches the query's real underlying intent |
| LLM judge | A language model prompted with a rubric to score another model's output |
| Rubric | The written scale the judge follows such as 1 to 5 with a meaning for each score |
| Judge calibration | Checking the judge's verdicts against human labels before trusting it |

### 3.2 Fundamental principles

Response Relevance covered later checks whether the response itself stays focused and on-topic. Query Relevance checks whether the response actually matches what the user specifically asked.

![Response Relevance covered later checking whether the response itself stays focused and on-topic compared with Query Relevance checking whether the response actually matches what the user specifically asked](../images/query-relevance/1785954420450-953006211.png)

*This comparison shows exactly how query relevance differs from checking a response's internal focus alone.*

### 3.3 Important components

- The query itself carrying a user's real specific intent.
- The response checked against that intent rather than just a shared general topic.
- A judge human or LLM determining whether genuine intent alignment happened.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user submits a specific query.
> - A model produces a response to that query.
> - The response is checked against the query's actual intent not just its topic.
> - A query relevance score reflects whether the response genuinely answers what was asked.

### 4.2 Internal processing

Inside the check a judge reads the query and the response together. The judge can be a person or an LLM given a rubric. Simple word overlap is not enough because a wrong answer often repeats the user's words while a right answer uses new ones. You will see this in the beginner example below. The judge returns a score and a short reason so you can audit its decision.

![A user submitting a specific query a model producing a response to that query the response checked against the query's actual intent not just its topic a query relevance score reflecting whether the response genuinely answers what was asked](../images/query-relevance/1785954430336-301069654.png)

*This flow is exactly the practical process behind checking whether a response genuinely addresses a user's real intent.*

### 4.3 Data flow

Data flows from production logs or a test set as query and response pairs. Each pair goes into the judge prompt. The judge output is parsed into a score and a reason. Scores below a threshold are flagged and grouped by intent such as cancel or refund or delivery so you can see which intents the model misunderstands.

![Why query relevance matters for real user satisfaction including catching a response that is on-topic but still misses the actual question revealing whether a model genuinely understood user intent and directly predicting real user frustration when it scores low](../images/query-relevance/1785954436160-949560811.png)

*Recognizing these benefits together is exactly why query relevance is checked as its own distinct dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user's query carrying a specific real intent has the model's response checked against that specific intent not just surface topic. A judge human or LLM determines whether the response genuinely addresses the query producing a score reflecting whether the user's actual question was answered.

![A user's query carrying a specific real intent the model's response checked against that specific intent not just surface topic a judge human or LLM determining whether the response genuinely addresses the query a query relevance score reflecting whether the user's actual question was answered](../images/query-relevance/1785954441364-57977100.png)

*This end-to-end view is exactly how query relevance confirms a response genuinely addresses real user intent.*

### 5.2 Component interaction

- The next lesson covers Context Relevance whether retrieved context actually supports answering that query.
- This is the first of three relevance-focused lessons in this module.
- It also connects to Helpfulness covered later that builds on genuinely addressing a user's real need.

### 5.3 Scalability considerations

An LLM judge which you met under Reference Free Evaluation in Module 1 lets query relevance checking scale to a large volume of real user queries. Use a smaller and cheaper model as the judge for daily sampling and keep a stronger model or humans for the calibration set.

### 5.4 Where it fits in production

Query relevance runs continuously in production for any conversational or question-answering system since it directly predicts real user satisfaction.

---

## 6. Examples

### 6.1 Beginner example

See why topic overlap is not query relevance. TF-IDF cosine similarity gives the plans answer a higher score than the answer with the actual cancel steps because the plans answer repeats the word subscription.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

query = "How do I cancel my subscription?"
responses = {
    "plans": "Here are our subscription plans: Basic at Rs 199 and Premium subscription at Rs 499.",
    "steps": "Open Settings, tap Billing, then tap Cancel and confirm. Access stays till the end of the month.",
}

vectorizer = TfidfVectorizer().fit([query] + list(responses.values()))
q = vectorizer.transform([query])
for name, text in responses.items():
    score = cosine_similarity(q, vectorizer.transform([text]))[0, 0]
    print(name, round(score, 3))

# Output:
# plans 0.131
# steps 0.063
```

### 6.2 Intermediate example

Before trusting an LLM judge compare it with human labels on a small sample. Here the judge agrees 80 percent of the time but the confusion matrix shows its errors are all one way. It passed two responses that humans marked as not relevant. A lenient judge like this will make your dashboard look better than reality.

```python
from sklearn.metrics import confusion_matrix

human = [1, 1, 0, 1, 0, 0, 1, 1, 0, 1]
judge = [1, 1, 0, 1, 1, 0, 1, 1, 1, 1]

agreement = sum(h == j for h, j in zip(human, judge)) / len(human)
print("Judge agrees with humans:", agreement)
print(confusion_matrix(human, judge, labels=[0, 1]))

# Output:
# Judge agrees with humans: 0.8
# [[2 2]
#  [0 6]]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company monitors query relevance for its support chatbot continuously catching a pattern where the bot answers a related but different question instead of the one actually asked before it frustrates many real users.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a rubric based LLM judge for query relevance. It parses the judge's JSON safely and treats bad output as a failure. The offline judge returns fixed answers so the code runs without an API key. Swap in openai_judge to use a real model. The expected output is shown as comments at the end.

```python
import json
import os

JUDGE_PROMPT = """You are grading query relevance.
User query: {query}
Response: {response}

Score how well the response addresses what the user actually wants.
5 = directly answers the exact intent
3 = partly answers it
1 = does not answer it even if the topic is the same
Return JSON only: {{"score": <1 to 5>, "reason": "<one sentence>"}}"""

def parse_verdict(raw):
    try:
        data = json.loads(raw)
        score = int(data["score"])
    except (ValueError, KeyError, TypeError):
        return {"score": None, "reason": "unparseable judge output"}
    if not 1 <= score <= 5:
        return {"score": None, "reason": "score out of range"}
    return {"score": score, "reason": data.get("reason", "")}

def check_query_relevance(judge_fn, query, response, threshold=4):
    raw = judge_fn(JUDGE_PROMPT.format(query=query, response=response))
    verdict = parse_verdict(raw)
    verdict["relevant"] = verdict["score"] is not None and verdict["score"] >= threshold
    return verdict

def openai_judge(prompt):
    from openai import OpenAI
    client = OpenAI()
    result = client.responses.create(model=os.environ.get("JUDGE_MODEL", "gpt-5-mini"), input=prompt)
    return result.output_text

if __name__ == "__main__":
    canned = {
        "Here are our subscription plans.": '{"score": 1, "reason": "Lists plans but never says how to cancel."}',
        "Open Settings, tap Billing, then Cancel.": '{"score": 5, "reason": "Gives the exact cancel steps."}',
        "Sure!": "I think it is relevant",
    }

    def offline_judge(prompt):
        for response, raw in canned.items():
            if f"Response: {response}\n" in prompt:
                return raw
        return "{}"

    query = "How do I cancel my subscription?"
    for response in canned:
        print(check_query_relevance(offline_judge, query, response))

# Output:
# {'score': 1, 'reason': 'Lists plans but never says how to cancel.', 'relevant': False}
# {'score': 5, 'reason': 'Gives the exact cancel steps.', 'relevant': True}
# {'score': None, 'reason': 'unparseable judge output', 'relevant': False}
```

### 7.2 Code explanation

- JUDGE_PROMPT gives the judge a rubric so that scores mean the same thing on every call. The doubled braces keep the JSON example literal inside format.
- parse_verdict never trusts the judge blindly. Bad JSON or an out of range score becomes None.
- check_query_relevance turns the score into a relevant flag with a threshold of 4.
- openai_judge shows the real call with client.responses.create and result.output_text. The model name comes from an environment variable.
- The third case shows a judge that replied in plain text. It is counted as not relevant instead of crashing the pipeline.

### 7.3 Best coding practices

- Ask the judge about intent not topic overlap and give it a written rubric.
- Ask for a reason with every score so failures can be audited.
- Calibrate the judge against human labels before using it and again after changing the judge model.
- Sample real user queries regularly since synthetic test queries may not reveal the same gaps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas has a ResponseRelevancy metric that generates questions from the answer and compares them with the original query using embeddings.
- DeepEval has an AnswerRelevancyMetric that uses an LLM judge to check how much of the answer addresses the input.
- Human Evaluation covered earlier in RAG and Vector Search gives the trusted baseline for validating an automated judge.

### 8.2 Frameworks

Evaluation Frameworks covered in Module 1 such as Ragas and DeepEval and TruLens bundle a relevance metric that compares the answer with the question. TruLens calls it answer relevance as part of its RAG triad.

### 8.3 Tools

Conversation logs from real production traffic supply the genuine realistic queries this check relies on.

### 8.4 When to use each

Use query relevance for any conversational or question-answering system especially one handling a wide variety of real user intents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches a response that is on-topic but still misses the actual question.
- Directly predicts real user frustration when it scores low.

### 9.2 Drawbacks

- Judging true intent can be more subjective than a simple topic overlap check.
- A user's query can itself be ambiguous making the true intent genuinely unclear.

### 9.3 Trade-offs

Query relevance checking trades some added subjectivity for catching a real user-facing problem a simple topic match would miss.

### 9.4 Common mistakes

- Confusing a topic match with genuine intent alignment.
- Testing only with clean unambiguous synthetic queries rather than real messier user input.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks query relevance using real production queries not just clean synthetic test cases.

### 10.2 Optimization techniques

Use an LLM judge focused specifically on intent alignment not just surface topic overlap.

### 10.3 Performance recommendations

Sample real conversation logs regularly catching a genuine query relevance gap that synthetic testing might miss.

---

## 11. Real Company Usage

### 11.1 TruLens RAG triad

TruLens popularised the RAG triad of context relevance and groundedness and answer relevance. Its answer relevance check is query relevance as taught in this lesson.

### 11.2 Ragas

The open source Ragas library scores response relevancy by asking an LLM to guess the question from the answer. If the guessed questions are close to the real query in embedding space the answer is relevant.

### 11.3 DeepEval

DeepEval's answer relevancy metric splits the answer into statements and asks an LLM judge which statements address the input. The score is the share of relevant statements.

### 11.4 MT-Bench and Chatbot Arena

The LMSYS team behind Chatbot Arena studied LLM as a judge in their MT-Bench paper. They found strong judges agree with human preferences at a rate close to human to human agreement but also showed biases such as favouring longer answers.

### 11.5 Search relevance judging

Web search teams have long used human raters with written guidelines to judge whether results meet the user's need. Google's public Search Quality Rater Guidelines describe this idea of needs met which is the same idea as query intent.

### 11.6 Open source tracing tools

Tools such as Langfuse and Arize Phoenix let teams run LLM judge evaluations on logged production traces. This is how query relevance is sampled from real traffic.

### 11.7 Production architecture

A typical production architecture samples real user queries continuously checking query relevance to catch a genuine mismatch between what users ask and what the model answers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a query relevance check for a customer support chatbot using an LLM judge with a rubric.

### 12.2 Step-by-step implementation

1. Gather a sample of real user queries and their corresponding model responses.
2. Build a prompt asking an LLM judge whether each response actually addresses the specific query.
3. Review a sample of judge verdicts against your own human judgment.
4. Describe how you would fix a model that frequently misses actual query intent.

### 12.3 Production-ready approach

A production-ready approach checks query relevance against real production traffic continuously validating the judge periodically against human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model answering a related but different question technically on-topic but missing the user's actual intent.

### 13.2 Debugging techniques

When query relevance scores low review real examples manually to understand exactly what kind of intent the model is missing.

### 13.3 Monitoring

Monitor query relevance continuously on real production traffic since synthetic test queries may not reveal the same gaps.

### 13.4 Logging

Log both the query and response together supporting later review of genuine intent alignment.

### 13.5 Security

A query relevance failure can be a sign of prompt injection. If text inside a retrieved page or a user upload tells the model to talk about something else the response drifts away from the real query. Flag sudden drops in relevance for review.

### 13.6 Cost optimization

Catching a query relevance problem early prevents repeated user frustration and support escalation cost later.

---

## 14. Summary

### 14.1 Key takeaways

- Query Relevance checks whether a response addresses the real intent behind a user's query.
- A topic match is not the same as genuinely answering what was asked.
- It directly predicts real user satisfaction and frustration.

### 14.2 Important points to remember

- Check real intent alignment not just surface topic overlap.
- Sample real production queries not just clean synthetic ones.
- The next lesson covers Context Relevance whether retrieved context actually supports answering that query.

### 14.3 Quick revision

Query Relevance checks whether a response genuinely addresses the specific intent behind a user's query catching a response that is on-topic but still misses what was actually asked. The next lesson covers Context Relevance whether retrieved context actually supports answering that query.

