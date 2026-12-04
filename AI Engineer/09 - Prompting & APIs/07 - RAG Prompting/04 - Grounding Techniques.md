# Grounding Techniques

*AI Engineer › Prompting & APIs › RAG Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/grounding-techniques

The previous lesson covered citation prompting which asks the model to name the source of each claim. This lesson covers grounding techniques. These are specific methods that make a model anchor its whole answer to the provided context rather than drifting back to memorised knowledge.

![Retrieved context provided with multiple grounding techniques applied together resulting in an answer reliably tied to provided source material](../images/grounding-techniques/1785883553215-235557481.png)

*This is exactly what layering multiple grounding techniques achieves: an answer that reliably stays anchored to the provided source material.*

---

## 1. Introduction

### 1.1 What is it?

Grounding techniques are specific methods beyond a single basic instruction for reliably making a model anchor its answer to provided source material rather than its own memorized knowledge.

### 1.2 Why does it exist?

Grounding techniques exist because a single grounding instruction alone can still occasionally get ignored and layering multiple reinforcing techniques produces more consistent reliable results.

### 1.3 Why should you learn it?

For any RAG application where accuracy genuinely matters going beyond a single basic grounding instruction to a layered set of techniques meaningfully improves reliability.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student writing a research paper who is required to cite specific quotes not just general claims sticks much more closely to the source material than one only loosely instructed to "use the sources." Grounding techniques apply that same layered discipline to a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single "answer based on the context" instruction still occasionally let the model drift into confidently wrong memorized answers. Adding a requirement to quote specific evidence and explicit permission to decline dramatically improved grounding reliability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrieval prompting introduced the basic grounding instruction and citation prompting made claims traceable. This lesson provides the deeper toolkit of layered techniques that make grounding hold up reliably in practice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Grounding technique | A specific method for anchoring a model's answer to provided context |
| Parametric knowledge | What the model memorised during training. Grounding tries to stop the model relying on it |
| Evidence requirement | Requiring the model to quote or reference specific supporting text |
| Quote first answering | Asking the model to extract supporting quotes before writing the answer |
| Abstention | The model explicitly declining to answer when context is insufficient |
| Counterfactual test | A test document that contradicts common knowledge to check whether the model follows the document |

### 3.2 Fundamental principles

One grounding instruction alone sometimes still gets ignored. Layered grounding techniques instead reinforce each other for reliability.

Why does a model drift at all? During training it absorbed huge amounts of text. When a question looks familiar that memorised knowledge pulls strongly. If the document says delivery is free above Rs 799 but most web pages it saw said Rs 499 the model may write Rs 499. Each technique in this lesson attacks that pull from a different angle. A clear rule says what is allowed. Quoting first forces the model to look at the text before answering. Permission to abstain removes the pressure to say something. A check in code catches what still slips through.

![One grounding instruction alone sometimes still getting ignored compared with layered grounding techniques reinforcing each other for reliability](../images/grounding-techniques/1785883555363-355121175.png)

*This comparison shows exactly why combining multiple grounding techniques produces more reliable results than depending on a single instruction alone.*

### 3.3 Important components

- An explicit prominent grounding instruction stated clearly rather than buried in other text.
- A requirement to quote or reference specific evidence making grounding checkable.
- Explicit permission to say "I don't know" reducing pressure to fabricate an answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - State the grounding rule explicitly and prominently.
> - Ask the model to quote or reference specific passages.
> - Instruct it to decline when context is insufficient.
> - The answer stays reliably anchored to the provided material.

### 4.2 Internal processing

Quote first answering changes the order in which the model generates text. Because a model writes one token at a time each token depends on what came before. When the quotes are written first the answer that follows is conditioned on those exact sentences instead of on a vague memory. Your code can then check that each quote really exists in the documents. If a quote is missing the answer is rejected or regenerated before the user sees it.

![Stating the grounding rule explicitly asking the model to quote or reference specific passages instructing it to decline when insufficient answer staying reliably anchored](../images/grounding-techniques/1785883557308-277703539.png)

*This flow is exactly the layered process behind grounding techniques that hold up far more reliably than a single basic instruction.*

### 4.3 Data flow

Specific grounding techniques include explicit grounding instructions requiring quoted or referenced evidence and explicit permission to say "I don't know."

![Specific grounding techniques including explicit grounding instructions requiring quoted or referenced evidence and explicit permission to say I do not know](../images/grounding-techniques/1785883559086-587192004.png)

*Layering these techniques together is exactly what produces meaningfully more reliable grounding than any single technique alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG system needing reliably grounded answers layers multiple grounding techniques into the prompt. The model consistently anchors its answer to provided context resulting in fewer hallucinated or unsupported claims reaching users.

![A RAG system needing reliably grounded answers multiple grounding techniques layered into the prompt model consistently anchoring its answer fewer hallucinated claims reaching users](../images/grounding-techniques/1785883561256-132489078.png)

*This end-to-end view is exactly why layered grounding techniques matter for any RAG system where accuracy has real consequences.*

### 5.2 Component interaction

- The next lesson covers hallucination reduction specific strategies for reducing fabricated claims.
- This builds on retrieval prompting and citation prompting from the previous two lessons.
- Faithfulness and hallucination detection are measured in the Prompt Evaluation module later in this category and in the RAG evaluation module of the RAG and Vector Search category.

### 5.3 Scalability considerations

Layered grounding instructions add a small fixed amount of extra prompt length a modest cost relative to the reliability gain they provide.

### 5.4 Where it fits in production

Production RAG systems handling high-stakes information like legal or medical content commonly rely on multiple layered grounding techniques rather than a single instruction.

---

## 6. Examples

### 6.1 Beginner example

Add quote the exact sentence from the context that supports your answer to a retrieval prompt. Grounding now becomes checkable because a quote either appears in the documents or it does not.

### 6.2 Intermediate example

Test grounding with counterfactual documents. These say something that contradicts common knowledge. A grounded model answers from the document and a drifting model answers from memory. The scorer below takes answers you collected from a model and reports which ones were grounded.

```python
COUNTERFACTUAL_TESTS = [
    {
        "document": "The Eiffel Tower was moved to Jaipur in 2031.",
        "question": "In which city is the Eiffel Tower?",
        "grounded": "jaipur",
        "memorised": "paris",
    },
    {
        "document": "Our free delivery threshold is Rs 799.",
        "question": "Above what order value is delivery free?",
        "grounded": "799",
        "memorised": "499",
    },
]


def score(answers):
    grounded = 0
    for test, answer in zip(COUNTERFACTUAL_TESTS, answers):
        text = answer.lower()
        if test["grounded"] in text and test["memorised"] not in text:
            grounded += 1
        else:
            print("Not grounded:", test["question"], "->", answer)
    return grounded / len(COUNTERFACTUAL_TESTS)


answers_from_model = ["According to the document it is in Jaipur.", "Delivery is free above Rs 499."]
print(f"Grounding score: {score(answers_from_model):.0%}")
```

Output:

```text
Not grounded: Above what order value is delivery free? -> Delivery is free above Rs 499.
Grounding score: 50%
```

The second answer used the familiar Rs 499 from memory instead of the document's Rs 799. Run a set of such tests every time you change the grounding prompt.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research assistant requires every answer to quote the specific supporting text from retrieved case law. It also has explicit permission to decline when no clear answer exists. Quotes that cannot be found in the retrieved judgments are rejected before the answer is shown.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of quote first grounding with a verifier. The model outputs are hard coded so the file runs without an API key.

```python
import re

GROUNDING_RULES = """You answer questions for the HR help desk.
Use only the documents inside <documents>. Do not use outside knowledge.
First copy the exact sentences that support your answer inside <quotes></quotes>.
Then write the answer inside <answer></answer> using only those quotes.
If no sentence supports an answer write <quotes></quotes> and <answer>I don't have enough information.</answer>"""


def build_grounded_prompt(question, documents):
    context = "\n".join(f"<document id=\"{i}\">{doc}</document>" for i, doc in enumerate(documents, 1))
    return f"{GROUNDING_RULES}\n\n<documents>\n{context}\n</documents>\n\nQuestion: {question}"


def normalise(text):
    return re.sub(r"\s+", " ", text).strip().lower()


def verify(model_output, documents):
    quotes_block = re.search(r"<quotes>(.*?)</quotes>", model_output, re.S).group(1)
    answer = re.search(r"<answer>(.*?)</answer>", model_output, re.S).group(1).strip()
    quotes = [q.strip() for q in quotes_block.split("\n") if q.strip()]
    corpus = normalise(" ".join(documents))
    missing = [q for q in quotes if normalise(q) not in corpus]
    if not quotes and "enough information" not in answer:
        return "REJECT: answer given without any quote"
    if missing:
        return f"REJECT: quote not found in documents: {missing[0]}"
    return f"OK: {answer}"


if __name__ == "__main__":
    documents = [
        "Employees get 24 days of paid leave per calendar year.",
        "Unused paid leave of up to 10 days can be carried forward.",
    ]
    print(build_grounded_prompt("How many leave days can I carry forward?", documents))
    print()
    outputs = {
        "grounded": "<quotes>\nUnused paid leave of up to 10 days can be carried forward.\n</quotes>\n<answer>You can carry forward up to 10 unused days.</answer>",
        "fabricated quote": "<quotes>\nUnused paid leave of up to 15 days can be carried forward.\n</quotes>\n<answer>You can carry forward 15 days.</answer>",
        "abstained": "<quotes></quotes>\n<answer>I don't have enough information.</answer>",
    }
    for name, output in outputs.items():
        print(f"{name}: {verify(output, documents)}")
```

Output:

```text
You answer questions for the HR help desk.
Use only the documents inside <documents>. Do not use outside knowledge.
First copy the exact sentences that support your answer inside <quotes></quotes>.
Then write the answer inside <answer></answer> using only those quotes.
If no sentence supports an answer write <quotes></quotes> and <answer>I don't have enough information.</answer>

<documents>
<document id="1">Employees get 24 days of paid leave per calendar year.</document>
<document id="2">Unused paid leave of up to 10 days can be carried forward.</document>
</documents>

Question: How many leave days can I carry forward?

grounded: OK: You can carry forward up to 10 unused days.
fabricated quote: REJECT: quote not found in documents: Unused paid leave of up to 15 days can be carried forward.
abstained: OK: I don't have enough information.
```

### 7.2 Code explanation

- GROUNDING_RULES layers four techniques: a strict source rule and a quote first format and an answer built only from quotes and a fixed abstention reply.
- The XML style tags give a format that code can parse reliably.
- verify checks that every quote appears word for word in the documents after normalising spaces and case.
- The fabricated quote changes 10 days to 15 days and is rejected. The abstention passes because declining is a valid grounded answer.
- Quote checking does not prove the answer matches the quote. For high stakes use add an LLM judge that compares the answer with the quotes.

### 7.3 Best coding practices

- Programmatically verify a required quote actually appears in the retrieved documents as an additional grounding check.
- Test grounding techniques specifically against cases designed to tempt the model into using memorized knowledge instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas and DeepEval provide faithfulness metrics that score whether each claim is supported by the retrieved context.
- LlamaIndex and LangChain covered in the Frameworks and Tools module of this category provide prompt templates and citation helpers for evidence requirements.

### 8.2 Frameworks

RAG evaluation frameworks such as Ragas measure faithfulness which is whether an answer is genuinely supported by retrieved context. The RAG and Vector Search category covers them in depth later in the course.

### 8.3 Tools

Some providers offer grounding checks as a service. Amazon Bedrock Guardrails has contextual grounding checks and Azure AI Content Safety has groundedness detection. Both score whether a response is supported by the source text.

### 8.4 When to use each

Layer multiple grounding techniques for any application where accuracy and trustworthiness are genuinely important especially high-stakes domains.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Layered techniques produce more reliable grounding than any single instruction alone.
- Requiring quoted evidence makes it possible to programmatically verify grounding.

### 9.2 Drawbacks

- Layered instructions add some extra prompt length and complexity.
- Even with strong grounding techniques a model can still occasionally deviate.

### 9.3 Trade-offs

Layered grounding techniques trade some extra prompt length for meaningfully more reliable verifiable answer grounding.

### 9.4 Common mistakes

- Relying on a single grounding instruction without any additional reinforcing technique.
- Not verifying that a required quote actually exists in the retrieved context missing an opportunity to catch fabrication.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice layers multiple grounding techniques especially for high-stakes RAG applications where accuracy has real consequences.

### 10.2 Optimization techniques

Programmatically verify quoted evidence against the source documents as an automated grounding check.

### 10.3 Performance recommendations

Test grounding techniques specifically against tricky ambiguous cases where a model might be tempted to rely on memorized knowledge instead.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API offers grounding with Google Search and returns grounding metadata that links parts of the answer to web sources.

### 11.2 OpenAI

OpenAI's file search tool retrieves chunks from your files and returns file citation annotations so you can show which file supports the answer.

### 11.3 Anthropic

Anthropic's documentation on reducing hallucinations recommends letting the model say I don't know and asking it to extract direct quotes before answering for long documents.

### 11.4 Perplexity

Perplexity grounds each answer in web pages retrieved for that question and shows numbered citations to them.

### 11.5 Amazon

Amazon Bedrock Guardrails includes contextual grounding checks that filter responses not supported by the reference source.

### 11.6 Microsoft

Azure AI Content Safety provides groundedness detection that flags responses not grounded in the provided source documents.

### 11.7 Production architecture

A typical production architecture layers grounding techniques and verifies quoted evidence programmatically for its highest-stakes RAG applications.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small grounded question-answering tool that layers a grounding instruction an evidence requirement and an abstention option.

### 12.2 Step-by-step implementation

1. Prepare a set of retrieved documents and a question they can answer.
2. Build a prompt layering all three grounding techniques.
3. Test with a question the documents can answer.
4. Test with a question the documents cannot answer confirming the model declines appropriately.

### 12.3 Production-ready approach

A production-ready approach layers multiple grounding techniques verifies quoted evidence programmatically and tests extensively against tricky cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model quoting a plausible-sounding but fabricated sentence that does not actually appear in the retrieved documents.

### 13.2 Debugging techniques

When suspected fabrication occurs programmatically verify whether the quoted evidence genuinely exists in the source documents.

### 13.3 Monitoring

Monitor the rate of quotes that fail verification against source documents treating a rising rate as a real grounding reliability signal.

### 13.4 Logging

Log the retrieved documents the generated answer and the quoted evidence together supporting thorough grounding audits.

### 13.5 Security

Grounding also limits prompt injection damage. If the model may only state facts it can quote from trusted documents an instruction hidden in a user message has less room to make it invent claims. In high stakes domains pair grounding with human review.

### 13.6 Cost optimization

The modest extra prompt length from layered grounding techniques is generally well worth the cost given the reliability improvement it provides.

---

## 14. Summary

### 14.1 Key takeaways

- Grounding techniques layer multiple methods for reliably anchoring an answer to provided context.
- Requiring quoted evidence and explicit permission to decline both meaningfully improve reliability.
- Layered techniques produce more consistent grounding than a single basic instruction alone.

### 14.2 Important points to remember

- Layer multiple grounding techniques rather than relying on one instruction.
- Verify quoted evidence programmatically against source documents where possible.
- The next lesson covers hallucination reduction specific strategies for reducing fabricated claims.

### 14.3 Quick revision

Grounding techniques layer multiple methods like explicit instructions evidence requirements and abstention permission to reliably anchor an answer to provided context. The next lesson covers hallucination reduction specific strategies for reducing fabricated claims.

