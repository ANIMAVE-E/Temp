# Generation Evaluation

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/generation-evaluation

Context Utilization in the previous lesson closed the context side of RAG Evaluation. This lesson covers Generation Evaluation: judging the final answer a RAG system writes. Together with Retrieval Evaluation and Context Evaluation it completes the three part view of RAG quality.

![Retrieved context confirmed good and genuinely used generation evaluation checking the actual final answer produced from it the third pillar of RAG quality right after retrieval and context both covered earlier](../images/generation-evaluation/1785963218769-553292140.png)

*This is exactly what generation evaluation checks: whether good genuinely used context actually produced a good final answer.*

---

## 1. Introduction

### 1.1 What is it?

Generation Evaluation scores the final answer of a RAG system. It asks three main questions. Is the answer faithful to the context so every claim is supported by the retrieved text? Is it relevant so it actually answers the user's question? Is it correct when compared with a reference answer if you have one? On top of these it reuses the response quality checks from the previous module such as completeness coherence and conciseness.

Faithfulness is usually measured claim by claim. The answer is split into short factual claims and a judge checks each claim against the context. The score is the share of supported claims.

### 1.2 Why does it exist?

Retrieval Context Evaluation and Context Utilization show whether the right material was found and used. The model can still add a claim that is not in the context mix two facts together or answer a slightly different question. Generation Evaluation checks this last step and is the closest measure of what the user actually experiences.

### 1.3 Why should you learn it?

Faithfulness and answer relevance are the most widely reported RAG metrics. Groundedness in the next lesson then goes deeper into the claim by claim support check introduced here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef given the finest ingredients can still cook a poor meal through bad technique even though the raw materials were excellent. Generation evaluation checks a RAG system's final answer for that same kind of execution quality on top of genuinely good ingredients.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's retrieval and context scores were strong. Yet a few answers told customers that refunds could be collected in cash at a store which the policy never said. A faithfulness check that judged each claim against the context flagged these answers immediately. The cause was the model blending the policy with general knowledge about other retailers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Earlier RAG checks look at the material. Generation Evaluation looks at the answer. Only it can catch an unsupported claim added during writing or an answer that is faithful but does not address the question.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Generated answer | The final response the RAG system returns |
| Claim | A single factual statement extracted from the answer |
| Faithfulness | Share of answer claims that are supported by the retrieved context |
| Answer relevance | How well the answer addresses the question that was asked |
| Answer correctness | How well the answer matches a reference answer such as by token F1 or an LLM judge |
| Reference free metric | A metric that needs no gold answer. Faithfulness and answer relevance are reference free |

### 3.2 Fundamental principles

Context Evaluation scores the material. Generation Evaluation scores what was written from it. Keep faithfulness and correctness separate. An answer can be faithful to a wrong or outdated context and still be incorrect. An answer can be correct from the model's own knowledge and still be unfaithful because the context did not support it. In RAG products faithfulness usually matters more because users and auditors need answers they can trace to sources.

Reference free metrics such as faithfulness and answer relevance can run on live traffic. Reference based metrics such as correctness need a labelled evaluation set.

![Context Evaluation and Context Utilization both covered earlier checking whether the right material was found and used compared with Generation Evaluation checking whether the final answer actually produced from that material is good](../images/generation-evaluation/1785963221075-452652871.png)

*This comparison shows exactly how generation evaluation checks the final distinct stage of a RAG pipeline.*

### 3.3 Important components

- Faithfulness: are all claims supported by the context.
- Answer relevance: does it answer the question asked.
- Answer correctness: does it match the reference answer when one exists.
- General response quality from the previous module: completeness coherence conciseness and tone.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Good genuinely utilized context is handed to the generation step.
> - The model produces a final answer based on that context.
> - The final answer is checked for faithfulness correctness and overall response quality.
> - A generation evaluation score reflects whether good material actually produced a good answer.

### 4.2 Internal processing

For faithfulness a judge first splits the answer into claims. For each claim it decides whether the context supports it and returns the evidence. For answer relevance a common method used by Ragas generates likely questions from the answer and compares them with the real question using embeddings. Another method simply asks an LLM judge to rate how directly the answer addresses the question. For correctness the answer is compared with a reference by token overlap semantic similarity or a judge.

![Good genuinely utilized context handed to the generation step the model producing a final answer based on that context the final answer checked for faithfulness correctness and overall response quality a generation evaluation score reflecting whether good material actually produced a good answer](../images/generation-evaluation/1785963222656-113187895.png)

*This flow is exactly the practical process behind checking whether the generation step delivered on genuinely good input.*

### 4.3 Data flow

Question context and answer are logged together for every request. The evaluator reads all three and returns faithfulness with the list of unsupported claims answer relevance and if a reference exists correctness. Results are stored per model and prompt version next to retrieval and context metrics so a drop can be traced to one stage.

![Why generation evaluation matters as the final RAG quality check including even perfect retrieval and context still being able to produce a poorly generated final answer combining Faithfulness Answer Relevancy and Response Quality all covered nearby into one stage and completing the full RAG evaluation picture alongside Retrieval and Context both covered earlier](../images/generation-evaluation/1785963224352-852878297.png)

*Recognizing these benefits together is exactly why generation evaluation completes the full picture of RAG pipeline quality.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Good context confirmed through Retrieval and Context Evaluation both covered earlier has the generation step produce a final answer based on that confirmed good material. The final answer is checked for faithfulness correctness and overall quality producing a score confirming the full RAG pipeline delivered a genuinely good answer.

![Good context confirmed through Retrieval and Context Evaluation both covered earlier the generation step producing a final answer based on that confirmed good material the final answer checked for faithfulness correctness and overall quality a generation evaluation score confirming the full RAG pipeline delivered a genuinely good answer](../images/generation-evaluation/1785963225981-447356427.png)

*This end-to-end view is exactly how generation evaluation confirms the full RAG pipeline delivered a genuinely good final answer.*

### 5.2 Component interaction

- The next lesson covers Groundedness checking whether the answer's claims are actually supported by that context.
- This is the third pillar of RAG Evaluation alongside Retrieval Evaluation and Context Evaluation both covered earlier.
- It also reuses the Response Quality Evaluation checks from the previous module such as completeness and coherence.

### 5.3 Scalability considerations

Claim level faithfulness can need several judge calls per answer. Run it on the full evaluation set before release and on a sample of live traffic after. Smaller judge models or NLI models can check claims more cheaply once you have confirmed they agree with a stronger judge.

### 5.4 Where it fits in production

Generation Evaluation is the third stage after retrieval and context. It runs in CI on every prompt or model change and on a live sample. When answers look weak check retrieval first then context then generation so you fix the right stage.

---

## 6. Examples

### 6.1 Beginner example

Context: "Returns are allowed within 30 days with a receipt. Refunds go to the original payment method." Answer: "You can return items within 30 days with a receipt. Refunds are paid in cash at any store." Split it into two claims. The first is supported. The second is not. Faithfulness is 1 out of 2 which is 0.5 and the unsupported claim tells you exactly what to fix.

### 6.2 Intermediate example

In practice an LLM judge decides whether each claim is supported. This judge plugs into the faithfulness function from section 7.1 through its judge parameter.

```python
import json

FAITHFULNESS_PROMPT = """Context:
<context>
{context}
</context>
Claim: {claim}
Is the claim fully supported by the context alone? Do not use outside knowledge.
Reply as JSON: {{"supported": true or false, "evidence": "<quote from context or empty>"}}"""

def make_llm_judge(call_llm):
    def judge(claim, context):
        raw = call_llm(FAITHFULNESS_PROMPT.format(context=context, claim=claim))
        return bool(json.loads(raw)["supported"])
    return judge
```

Call faithfulness(answer, context, judge=make_llm_judge(call_llm)) where call_llm sends the prompt to your judge model. The prompt tells the judge to use the context alone and to quote evidence which makes each decision easy to audit.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Open source tools such as Ragas DeepEval and TruLens all ship faithfulness or groundedness and answer relevance metrics. Teams typically gate a release on a minimum faithfulness score over a fixed evaluation set and then sample live answers daily to catch drift.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a generation evaluator that reports faithfulness with unsupported claims and correctness against a reference answer using token F1. The supported function is a simple word overlap check so the demo runs offline. Swap in the LLM judge from section 6.2 for real use.

```python
import re
from collections import Counter

STOP = {"a", "an", "the", "is", "are", "you", "your", "can", "be", "of", "to", "in", "with", "and", "it", "we", "our", "for", "what", "how", "do", "i", "my"}

def content_words(text):
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP]

def split_claims(answer):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", answer) if s.strip()]

def supported(claim, context, threshold=0.6):
    words = content_words(claim)
    ctx = set(content_words(context))
    return sum(w in ctx for w in words) / len(words) >= threshold

def faithfulness(answer, context, judge=supported):
    claims = split_claims(answer)
    unsupported = [c for c in claims if not judge(c, context)]
    return round(1 - len(unsupported) / len(claims), 2), unsupported

def token_f1(answer, reference):
    a, r = content_words(answer), content_words(reference)
    common = sum((Counter(a) & Counter(r)).values())
    if common == 0:
        return 0.0
    precision, recall = common / len(a), common / len(r)
    return round(2 * precision * recall / (precision + recall), 2)

def evaluate_generation(answer, context, reference):
    score, unsupported = faithfulness(answer, context)
    return {"faithfulness": score, "unsupported": unsupported, "correctness_f1": token_f1(answer, reference)}

if __name__ == "__main__":
    context = "Our refund policy allows returns within 30 days with a receipt. Refunds go to the original payment method."
    reference = "Returns are allowed within 30 days with a receipt and refunds go to the original payment method."
    answers = {
        "good": "You can return items within 30 days with a receipt. Refunds go to the original payment method.",
        "hallucinated": "You can return items within 30 days with a receipt. Refunds are paid in cash at any store.",
        "off topic": "Shipping usually takes 3 to 5 working days.",
    }
    for name, answer in answers.items():
        print(name, evaluate_generation(answer, context, reference))
```

The good answer is fully faithful and has the highest F1. The hallucinated answer gets faithfulness 0.5 and the cash claim is flagged. The off topic answer is unsupported and has a very low F1 because it does not answer the question.

### 7.2 Code explanation

- split_claims breaks the answer into sentences as simple claims. LLM based tools extract finer claims.
- supported checks whether most content words of a claim appear in the context. It is a rough offline stand in for an LLM or NLI judge.
- faithfulness returns the share of supported claims and the list of unsupported ones.
- token_f1 is the SQuAD style overlap F1 between answer and reference used as a simple correctness score.
- evaluate_generation combines both so you can tell faithful but wrong from correct but unsupported.

### 7.3 Best coding practices

- Report faithfulness relevance and correctness separately instead of one blended number.
- Always return the unsupported claims not just a score.
- Check your judge against 50 to 100 human labelled claims before trusting it.
- Diagnose retrieval and context before blaming generation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas provides faithfulness answer relevancy and answer correctness metrics.
- DeepEval provides faithfulness and answer relevancy metrics that run in pytest style tests.
- TruLens provides groundedness and answer relevance in its RAG triad.
- NLI models on Hugging Face can check whether context entails a claim at lower cost.

### 8.2 Frameworks

Evaluation frameworks from earlier lessons run generation metrics next to retrieval and context metrics so one report shows all three stages of the RAG pipeline.

### 8.3 Tools

Evaluation datasets need questions with reference answers for correctness. Faithfulness and relevance need only the question context and answer so they also work on unlabelled live traffic.

### 8.4 When to use each

Use faithfulness for every RAG answer. Use answer relevance to catch drifting or evasive answers. Use correctness on a labelled set before release. Use the response quality checks from the previous module when tone and clarity matter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It catches unsupported claims even when retrieval and context are perfect.
- Claim level results show exactly what to fix.
- Faithfulness and relevance need no labels so they can monitor live traffic.

### 9.2 Drawbacks

- LLM judges cost money and can be wrong on subtle claims.
- Splitting answers into claims is itself error prone.
- Generation metrics alone cannot tell whether a weak answer came from retrieval or context.

### 9.3 Trade-offs

Strict faithfulness pushes the model to say only what the context supports which can make answers shorter or more cautious. That is usually the right choice for policy finance and health and may be too strict for open ended assistants.

### 9.4 Common mistakes

- Treating faithfulness as correctness when the context itself may be wrong.
- Using one blended score that hides which part failed.
- Checking generation before confirming retrieval and context.
- Trusting an LLM judge without checking it against human labels.

---

## 10. Best Practices

### 10.1 Industry standards

Faithfulness or groundedness and answer relevance are the standard reference free generation metrics for RAG. Answer correctness against a labelled set is added before releases.

### 10.2 Optimization techniques

Tell the model to answer only from the context to say when the context is insufficient and to cite the chunk ids it used. Citations make faithfulness easier for both users and judges to check.

### 10.3 Performance recommendations

Diagnose a weak answer by working through the pipeline in order: retrieval then context then generation. Track generation metrics per model and prompt version.

---

## 11. Real Company Usage

### 11.1 Ragas

Ragas popularised claim based faithfulness and question generation based answer relevancy for RAG. Its paper (Es and others 2023) describes both metrics.

### 11.2 TruLens RAG triad

TruLens frames RAG quality as context relevance groundedness and answer relevance. The last two are generation evaluation.

### 11.3 SQuAD style F1

The SQuAD question answering benchmark from Stanford reports exact match and token F1 between predicted and reference answers. The same token F1 is a simple baseline for RAG answer correctness.

### 11.4 Production architecture

A typical setup logs question context and answer for every request. It gates releases on faithfulness and correctness over a fixed evaluation set and samples live answers for faithfulness and relevance with an LLM judge.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a generation evaluation report for a RAG bot.

### 12.2 Step-by-step implementation

1. Confirm retrieval and context quality first using the previous lessons.
2. Prepare 30 questions with contexts and reference answers.
3. Run evaluate_generation from section 7.1 using the LLM judge from section 6.2.
4. List every unsupported claim and group them by cause such as outside knowledge or merged facts.
5. Change the prompt to require citations and compare faithfulness before and after.

### 12.3 Production-ready approach

A production version runs faithfulness relevance and correctness on every release and faithfulness and relevance on a daily live sample with results reported next to retrieval and context metrics.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include the model adding outside facts merging two chunks into one wrong claim and answering a nearby question instead of the one asked. In the evaluator a judge that sees only part of the context will wrongly mark claims as unsupported.

### 13.2 Debugging techniques

For each unsupported claim search the context for it. If it is missing the model added it. If it is present but phrased differently the judge needs fixing. If it is in a chunk that was dropped during assembly the problem is in context building not generation.

### 13.3 Monitoring

Track faithfulness and answer relevance on a daily sample and alert when either drops after a model or prompt change.

### 13.4 Logging

Log the question the exact context the answer the unsupported claims and the judge model so every score can be audited later.

### 13.5 Security

An unfaithful answer in a regulated domain can be a compliance problem because the system appears to cite company policy it does not have. A faithful answer can still repeat injected instructions from a poisoned document so pair faithfulness with source trust checks.

### 13.6 Cost optimization

Run cheap NLI or small judge checks on all sampled traffic and send only borderline claims to a stronger judge. Knowing that generation is the failing stage also stops wasted work on retrieval.

---

## 14. Summary

### 14.1 Key takeaways

- Generation Evaluation judges the final RAG answer.
- Its core metrics are faithfulness answer relevance and correctness.
- Faithfulness is measured claim by claim against the context.

### 14.2 Important points to remember

- Faithful is not the same as correct.
- Report unsupported claims not just scores.
- Check retrieval and context before blaming generation.
- The next lesson covers Groundedness which looks deeper at whether every claim is supported by the context.

### 14.3 Quick revision

Generation Evaluation scores the final RAG answer for faithfulness relevance and correctness and completes the three part view with retrieval and context. The next lesson covers Groundedness.

