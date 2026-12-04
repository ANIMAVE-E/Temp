# Hallucination Reduction

*AI Engineer › Prompting & APIs › RAG Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/hallucination-reduction

The previous lesson covered grounding techniques that anchor an answer to the provided context. This lesson focuses on hallucination reduction inside a RAG system. It covers prompt level and pipeline level strategies that target the particular ways retrieval augmented systems fabricate information.

![A RAG answer with a confident but unsupported claim given prompt-level hallucination reduction applied resulting in an answer that stays within what retrieved context actually supports](../images/hallucination-reduction/1785883681334-445486767.png)

*This is exactly what RAG-specific hallucination reduction achieves: keeping an answer tightly within what the retrieved context actually supports.*

---

## 1. Introduction

### 1.1 What is it?

A hallucination is a confident statement that is not supported by the facts. In a RAG system it usually means a claim that does not appear in the retrieved documents. Hallucination reduction in a RAG context means finding where these claims come from and applying targeted fixes in the prompt and around it.

### 1.2 Why does it exist?

This RAG-specific focus exists because hallucination in a retrieval system has particular causes like irrelevant retrieval or blending retrieved and memorized knowledge that general hallucination reduction does not fully address.

### 1.3 Why should you learn it?

For anyone building RAG applications understanding these specific failure patterns and their prompt-level fixes is essential for delivering genuinely trustworthy answers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher who has skimmed a source but not fully understood it might confidently fill in gaps with plausible-sounding but wrong details. A RAG system can make the same mistake when retrieved context is incomplete and targeted techniques help prevent it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG assistant occasionally blended a retrieved document's facts with unrelated memorized details producing a subtly wrong but confident answer. Prompt techniques specifically discouraging this blending reduced the problem significantly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Grounding techniques from the previous lesson give the model rules. This lesson looks at the specific failure causes in a RAG pipeline such as weak retrieval and knowledge blending and adds fixes for each one. Measuring hallucination is covered later in the Prompt Evaluation module of this category.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hallucination | A confident claim that is not supported by the facts or the provided documents |
| RAG hallucination | A fabricated or unsupported claim produced by a retrieval augmented system |
| Retrieval mismatch | A case where retrieved context does not actually address the question |
| Relevance threshold | A minimum similarity score below which retrieved chunks are not sent to the model |
| Knowledge blending | A model mixing retrieved facts with unrelated memorised information |
| Gap filling | Inventing the missing part of an answer when documents cover only part of the question |
| Confidence calibration | Making the stated certainty match how well the documents support the answer |

### 3.2 Fundamental principles

Hallucination has causes at every layer. Training data and model choice matter but you usually cannot change them inside an application. In a RAG system you control two things: what reaches the model and what the prompt allows it to do with it. The cheapest wins come from not calling the model when retrieval found nothing useful and from giving the model an honest way to say part of the answer is missing.

![General hallucination reduction focusing on data and training-level fixes compared with RAG-specific reduction using prompt techniques targeting retrieval-based fabrication](../images/hallucination-reduction/1785883683697-945474875.png)

*This comparison shows why RAG systems need their own targeted reduction techniques in addition to model and training level approaches.*

### 3.3 Important components

- Retrieval quality checks such as a relevance threshold catching irrelevant context before generation even happens.
- Explicit anti blending instructions discouraging the model from mixing retrieved and memorised knowledge.
- A partial answer format that lets the model state what the documents do not cover instead of filling the gap.
- Confidence calibration encouraging the model to express appropriate uncertainty rather than confidently filling gaps.
- A post generation check that flags numbers or names in the answer that do not appear in the documents.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify where RAG answers tend to fabricate.
> - Apply targeted prompt techniques for each cause.
> - Test against known hallucination-prone questions.
> - The hallucination rate drops measurably in RAG answers.

### 4.2 Internal processing

Start by collecting real failures and labelling their cause. Was the retrieved context irrelevant? Was it relevant but incomplete? Or was it complete but the model added outside facts? Each cause has its own fix. Irrelevant context is handled before the model is called with a relevance threshold. Incomplete context is handled by a partial answer format. Blending is handled by explicit rules and a check on the output. Rerun the labelled failures after each fix to see which cause is still producing hallucinations.

![Identifying where RAG answers tend to fabricate applying targeted prompt techniques for each cause testing against known hallucination-prone questions hallucination rate dropping measurably](../images/hallucination-reduction/1785883686157-476631400.png)

*This flow is exactly the practical process behind diagnosing and fixing the specific ways a RAG system tends to fabricate information.*

### 4.3 Data flow

Common causes of hallucination specific to RAG include retrieved context being irrelevant or insufficient the model blending retrieved and memorized knowledge and the model confidently filling gaps in retrieved context.

![Common causes of hallucination specific to RAG including retrieved context being irrelevant or insufficient model blending retrieved and memorized knowledge and model confidently filling gaps](../images/hallucination-reduction/1785883687918-263563609.png)

*Recognizing these specific causes is exactly what points toward the right targeted prompt-level fix for a given RAG hallucination problem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG pipeline producing an answer applies prompt-level techniques to reduce fabrication at the generation step. Hallucination detection then checks the final answer resulting in fewer unsupported claims reaching the end user.

![A RAG pipeline producing an answer prompt-level techniques reducing fabrication at the generation step hallucination detection checking the final answer fewer unsupported claims reaching the end user](../images/hallucination-reduction/1785883689654-640871002.png)

*This end-to-end view is exactly how RAG-specific hallucination reduction fits as a critical layer between retrieval and a trustworthy final answer.*

### 5.2 Component interaction

- The next lesson covers query rewriting improving retrieval quality by reformulating the question.
- This connects directly to grounding techniques from the previous lesson as complementary approaches to the same reliability problem.
- Hallucination detection in the Prompt Evaluation module later in this category measures whether these techniques are working.

### 5.3 Scalability considerations

Prompt-level hallucination reduction techniques add minimal extra cost making them a highly cost-efficient way to improve reliability at any scale.

### 5.4 Where it fits in production

Production RAG systems combine prompt-level hallucination reduction with retrieval quality improvements and downstream detection for a genuinely robust layered defense.

---

## 6. Examples

### 6.1 Beginner example

Add an explicit instruction such as do not add information from outside the provided documents even if you know it. Then ask a question whose answer the model surely knows from training but the documents do not contain. A well behaved prompt answers that it is not covered.

### 6.2 Intermediate example

Ask for a structured answer that separates what the documents support from what they do not. Structured outputs and Pydantic models from the Structured Outputs module make the result easy to route in code. Below the model's JSON is hard coded so the file runs on its own.

```python
from typing import Literal

from pydantic import BaseModel


class GroundedAnswer(BaseModel):
    answer: str
    not_covered: list[str]
    support: Literal["full", "partial", "none"]


def route(raw_json):
    result = GroundedAnswer.model_validate_json(raw_json)
    if result.support == "none":
        return "Escalate to a human agent"
    if result.support == "partial":
        return f"{result.answer} (Not covered: {', '.join(result.not_covered)})"
    return result.answer


model_output = """{
  "answer": "Standard shipping within India takes 3 to 5 business days.",
  "not_covered": ["international shipping time"],
  "support": "partial"
}"""

print(route(model_output))
```

Output:

```text
Standard shipping within India takes 3 to 5 business days. (Not covered: international shipping time)
```

The support field lets the application escalate fully unsupported questions to a person instead of showing a guess.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A medical information RAG assistant applies explicit anti blending instructions and a partial answer format. When the retrieved leaflet does not mention a dosage the assistant says so and points to a pharmacist instead of quoting a dosage from memory.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of two layers working together. A relevance threshold stops the model call when nothing relevant was retrieved and a prompt with anti blending and partial answer rules handles the rest. It uses TF IDF from scikit learn as a small stand in for a real retriever.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DOCUMENTS = [
    "Standard shipping takes 3 to 5 business days within India.",
    "Express shipping delivers next day in Delhi and Mumbai and Bengaluru.",
    "Orders above Rs 799 ship for free.",
]

NO_CONTEXT_REPLY = "I could not find this in our help articles. Let me connect you to a support agent."

RULES = """Answer using only the documents below.
Do not add facts from outside these documents even if you believe they are true.
If the documents answer only part of the question answer that part and then write: Not covered: <what is missing>.
Never guess numbers or dates or names that are not written in the documents."""

vectorizer = TfidfVectorizer(stop_words="english").fit(DOCUMENTS)
doc_vectors = vectorizer.transform(DOCUMENTS)


def retrieve(question, top_k=2, min_score=0.2):
    scores = cosine_similarity(vectorizer.transform([question]), doc_vectors)[0]
    ranked = sorted(zip(scores, DOCUMENTS), reverse=True)[:top_k]
    return [(round(float(s), 2), d) for s, d in ranked if s >= min_score]


def prepare(question):
    hits = retrieve(question)
    if not hits:
        return "SKIP MODEL", NO_CONTEXT_REPLY
    context = "\n".join(f"<document>{doc}</document>" for _, doc in hits)
    return f"SEND (scores {[s for s, _ in hits]})", f"{RULES}\n\n{context}\n\nQuestion: {question}"


if __name__ == "__main__":
    for question in [
        "How long does shipping take within India?",
        "How long does international shipping take?",
        "What is the refund policy for gift cards?",
    ]:
        decision, payload = prepare(question)
        print(f"{question}\n  {decision}")
    print()
    print(prepare("How long does international shipping take?")[1])
```

Output:

```text
How long does shipping take within India?
  SEND (scores [0.53])
How long does international shipping take?
  SEND (scores [0.32, 0.3])
What is the refund policy for gift cards?
  SKIP MODEL

Answer using only the documents below.
Do not add facts from outside these documents even if you believe they are true.
If the documents answer only part of the question answer that part and then write: Not covered: <what is missing>.
Never guess numbers or dates or names that are not written in the documents.

<document>Standard shipping takes 3 to 5 business days within India.</document>
<document>Express shipping delivers next day in Delhi and Mumbai and Bengaluru.</document>

Question: How long does international shipping take?
```

### 7.2 Code explanation

- retrieve scores each document against the question with TF IDF cosine similarity and drops anything under 0.2.
- The gift card question matches nothing above the threshold so the model is never called. A fixed reply is returned and nothing can be hallucinated.
- The international shipping question finds related but incomplete documents. The prompt tells the model to answer the covered part and write Not covered for the rest.
- The rule never guess numbers or dates or names targets the most harmful kind of fabricated detail.
- Tune the threshold on real questions. Too high blocks answerable questions and too low lets noise through.

### 7.3 Best coding practices

- Test hallucination reduction prompts specifically against questions the retrieved context only partially answers since this is a common failure point.
- Use a fixed reply when retrieval finds nothing instead of letting the model improvise.
- Combine prompt level techniques with downstream hallucination detection for a layered defence.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas and DeepEval provide faithfulness and hallucination metrics for RAG answers. They are covered in the evaluation modules later in the course.
- Amazon Bedrock Guardrails contextual grounding checks and Azure AI Content Safety groundedness detection score whether a response is supported by its sources.

### 8.2 Frameworks

LlamaIndex and LangChain covered in the Frameworks and Tools module of this category provide similarity cut off filters on retrieved nodes and customisable RAG prompt templates.

### 8.3 Tools

Golden datasets containing hallucination prone questions help test these techniques systematically. Include unanswerable and partly answerable questions and questions whose popular answer differs from your documents.

### 8.4 When to use each

Apply RAG-specific hallucination reduction techniques for any retrieval-augmented application especially those handling high-stakes or specialized information.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Targeted RAG-specific techniques address hallucination causes that general prompting alone might miss.
- They add minimal cost making them a highly efficient reliability improvement.

### 9.2 Drawbacks

- Even strong prompt-level techniques cannot fully eliminate hallucination especially with genuinely poor retrieval quality.
- Overly strict anti-fabrication instructions can occasionally make a model overly cautious on legitimately answerable questions.

### 9.3 Trade-offs

RAG-specific hallucination reduction trades a small amount of extra caution for meaningfully more trustworthy answers on retrieval-based questions.

### 9.4 Common mistakes

- Assuming general grounding instructions alone fully address RAG-specific fabrication causes like knowledge blending.
- Not testing specifically against questions where retrieved context is only partially relevant.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies explicit anti-blending and confidence calibration instructions as standard components of a well-built RAG prompt.

### 10.2 Optimization techniques

Test hallucination reduction techniques against a curated set of questions specifically designed to tempt fabrication.

### 10.3 Performance recommendations

Pair prompt-level reduction with retrieval quality improvements since better retrieval reduces the underlying pressure to fabricate in the first place.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API offers grounding with Google Search which connects answers to fresh web results and returns the sources used.

### 11.2 OpenAI

OpenAI's documentation on optimising LLM accuracy describes combining prompt engineering and RAG and evaluation to reduce wrong answers.

### 11.3 Anthropic

Anthropic publishes a guide to reducing hallucinations that recommends allowing the model to say I don't know and grounding answers in direct quotes.

### 11.4 Perplexity

Perplexity retrieves fresh web pages for each question and shows citations so users can check every claim.

### 11.5 Amazon

Amazon Bedrock Guardrails provides contextual grounding checks that block responses not grounded in the retrieved source or not relevant to the query.

### 11.6 Microsoft

Azure AI Content Safety offers groundedness detection that flags ungrounded content in responses from RAG applications.

### 11.7 Production architecture

A typical production RAG architecture layers prompt-level hallucination reduction with retrieval quality checks and downstream detection.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small RAG prompt applying anti-blending and confidence calibration techniques testing it against a partially answerable question.

### 12.2 Step-by-step implementation

1. Prepare retrieved documents that only partially cover a test question.
2. Build a prompt with explicit anti-blending and gap-flagging instructions.
3. Test the prompt and observe how it handles the partial coverage.
4. Compare against a version without these specific techniques.

### 12.3 Production-ready approach

A production-ready approach applies targeted RAG-specific reduction techniques tests against hallucination-prone cases and pairs prompting with downstream detection.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model confidently answering a question the retrieved context only partially covers blending in plausible-sounding but unsupported detail.

### 13.2 Debugging techniques

When blending is discovered look at the logged context first. If the missing fact was never retrieved the fix belongs in retrieval or in a partial answer rule. If it was retrieved but the answer changed it the fix belongs in the grounding rules or an output check.

### 13.3 Monitoring

Monitor hallucination rate specifically on RAG-generated answers distinct from general model hallucination rates since retrieval-specific causes need targeted fixes.

### 13.4 Logging

Log retrieved context alongside generated answers supporting review of whether fabrication traces back to a retrieval or a generation issue.

### 13.5 Security

Treat RAG hallucination as a genuine trust and safety issue in high-stakes domains applying human review alongside these prompt-level techniques.

### 13.6 Cost optimization

Prompt-level hallucination reduction is a low-cost intervention relative to the business cost of a confidently wrong published answer.

---

## 14. Summary

### 14.1 Key takeaways

- RAG specific hallucination reduction targets fabrication causes such as weak retrieval and knowledge blending and gap filling.
- A relevance threshold and a partial answer format are cheap and effective fixes.
- These techniques should be paired with retrieval quality improvements and downstream detection.

### 14.2 Important points to remember

- Explicitly forbid blending retrieved and memorized knowledge.
- Instruct the model to flag partial or insufficient retrieved context.
- The next lesson covers query rewriting improving retrieval quality by reformulating the question.

### 14.3 Quick revision

RAG-specific hallucination reduction applies targeted prompt techniques like anti-blending instructions and confidence calibration addressing fabrication causes unique to retrieval-augmented generation. The next lesson covers query rewriting improving retrieval quality by reformulating the question.

