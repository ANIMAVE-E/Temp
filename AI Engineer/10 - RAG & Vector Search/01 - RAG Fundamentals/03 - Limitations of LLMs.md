# Limitations of LLMs

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/limitations-of-llms

The previous lesson covered why RAG is needed. This lesson covers the limitations of LLMs in more depth examining the core weaknesses of language models that retrieval is specifically designed to address.

![Limitations of an LLM alone: a fixed training cutoff no access to private data and the ability to confidently hallucinate](../images/limitations-of-llms/1785844554452-513728651.png)

*These are exactly the core limitations of an LLM used alone without any retrieval to ground it.*

---

## 1. Introduction

### 1.1 What is it?

The limitations of LLMs are weaknesses that every large language model shares however large or capable it is. They come from how the model is trained (on a fixed dataset up to a date) and how it generates text (by predicting likely next tokens). This lesson focuses on the four limitations that RAG addresses and then lists the ones RAG does not fix so you do not expect too much from it.

### 1.2 Why does it exist?

These limitations exist because a language model learns patterns from a fixed training dataset and generates text by predicting likely next words not by checking facts against a live source of truth.

### 1.3 Why should you learn it?

Understanding these limitations clearly helps you design systems like RAG that work around them instead of being surprised by them in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A confident public speaker can sound just as certain when they are wrong as when they are right since fluency and accuracy are not the same thing. A language model has this exact same gap between how confident it sounds and how correct it actually is.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deploys a language model assistant and discovers it sometimes states incorrect information with complete confidence with no warning sign to users. Understanding this limitation upfront helps the team design safeguards like RAG from the start.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear understanding of these limitations teams risk deploying language model applications that fail in ways they never anticipated or tested for.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge cutoff | The date after which a model has no training data |
| Hallucination | A model generating confident but false or made up information |
| Source citation | Pointing to exactly where an answer's information came from |
| Context window | The maximum number of tokens a model can read in one request including the prompt and the retrieved text |
| Parametric knowledge | Knowledge stored in the model's weights during training. It is covered in detail two lessons from now |

### 3.2 Fundamental principles

A language model faces four core limitations that RAG is built for: a knowledge cutoff no access to private data the tendency to hallucinate and no built in source citations for its answers.

![A language model facing four core limitations: knowledge cutoff no private data can hallucinate and no source citations](../images/limitations-of-llms/1785784600985-350866205.png)

*These four limitations together form the complete picture of why a plain language model often is not enough on its own.*

Other limitations matter too but RAG does not solve them:

| Limitation | What it looks like | Does RAG help? |
|---|---|---|
| Knowledge cutoff | Wrong or missing answers about recent events | Yes. Retrieve current text |
| No private data | Cannot answer about your policies or customers | Yes. Retrieve your own documents |
| Hallucination | Confident invented facts names or numbers | Partly. Grounding reduces it but the model can still misread or ignore the context |
| No citations | Cannot show where a fact came from | Yes. Each chunk has a source the answer can cite |
| Limited context window | Cannot read a whole library at once | RAG is the workaround but it adds a search that can miss the right chunk |
| Weak at exact arithmetic and counting | Wrong totals or letter counts because text is split into tokens | No. Use a calculator or code tool |
| Non deterministic output | Different answers to the same question | No. Lower temperature and evaluation help |
| Prompt injection | Hidden instructions in text change the model's behaviour | No. Retrieved text can even carry injections |

### 3.3 Important components

- A fixed training dataset defining everything the model could possibly know.
- A text generation process producing fluent output regardless of factual accuracy.
- No built-in fact-checking mechanism since the model was never designed to verify its own claims.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model learns patterns from a large but fixed training dataset.
> - At inference time it generates text by predicting the most likely next words covered in the deep learning course.
> - This generation process produces fluent text regardless of whether the underlying facts are correct.
> - Without an external check there is no way to distinguish a correct answer from a confident incorrect one.

### 4.2 Internal processing

A model generates text token by token producing fluent confident-sounding output. Whether this output is actually correct is a separate question the generation process itself cannot answer since there is no built-in way to know the difference.

![A model generating text token by token producing fluent confident-sounding output and this output not always being correct with no built-in way to know the difference](../images/limitations-of-llms/1785784602979-323260110.png)

*This gap between fluency and correctness is at the heart of nearly every limitation covered in this lesson.*

### 4.3 Data flow

Training data flows into the model once shaping its fixed knowledge. At inference time only a prompt flows in and generated text flows out with no live fact-checking step in between.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram puts the limitations side by side. Training data shapes the model once. At answer time the model only has the prompt so anything outside its weights and outside the prompt is invisible to it. RAG adds a retrieval layer that puts the missing current and private text into the prompt with a source attached.

![This lesson covering several core limitations of language models and the next lesson covering hallucinations as a closer look at one specific limitation](../images/limitations-of-llms/1785784604613-351776876.png)

*Hallucinations covered next deserve their own dedicated lesson because of how damaging and common this specific limitation can be.*

### 5.2 Component interaction

- These limitations are why RAG covered two lessons ago was developed in the first place.
- Hallucinations covered in the next lesson are the most studied of these limitations.
- Parametric versus non parametric memory covered later in this module explains the deeper reason behind the knowledge cutoff.

### 5.3 Scalability considerations

Bigger and newer models usually hallucinate less on common facts but they still have a training cutoff still lack your private data and still sometimes invent details especially for rare facts. Scaling the model does not remove the need for retrieval and verification.

### 5.4 Where it fits in production

Every production language model deployment needs to account for these limitations typically through techniques like RAG covered throughout this category.

---

## 6. Examples

### 6.1 Beginner example

Asking a model a question about a very recent event and observing it either admit uncertainty or answer incorrectly.

### 6.2 Intermediate example

Ask a model to cite a source for a claim. It may produce a citation that looks real such as a paper title or a URL that does not exist. This is a hallucinated citation and the code below shows how to catch one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the 2023 United States case Mata v. Avianca lawyers submitted a court filing with case citations generated by ChatGPT. Several of the cited cases did not exist and the court sanctioned the lawyers. Legal and medical products now ground answers in retrieved documents and check every citation before showing it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example that checks an answer against your real documents. It catches three failure types: no source at all a source that does not exist and a number that the cited source does not support.

```python
import re

documents = {
    "refund-policy": "Refunds are processed within 5 business days of a written request.",
    "support-hours": "Support is open 9 AM to 6 PM IST Monday to Saturday.",
}

answers = [
    "Refunds are processed within 5 business days [refund-policy].",
    "Refunds are processed within 3 business days [refund-policy].",
    "Refunds are processed within 5 business days [refund-faq-2024].",
    "Refunds are processed within 5 business days.",
]


def check_answer(answer, documents):
    cited = re.findall(r"\[([a-z0-9-]+)\]", answer)
    if not cited:
        return "NO SOURCE: answer cannot be verified"
    missing = [doc_id for doc_id in cited if doc_id not in documents]
    if missing:
        return f"FAKE SOURCE: {missing} does not exist"
    numbers = set(re.findall(r"\d+", re.sub(r"\[.*?\]", "", answer)))
    source_text = " ".join(documents[doc_id] for doc_id in cited)
    unsupported = sorted(n for n in numbers if n not in re.findall(r"\d+", source_text))
    if unsupported:
        return f"UNSUPPORTED: {unsupported} not found in the cited source"
    return "OK: grounded in the cited source"


for answer in answers:
    print(f"{check_answer(answer, documents):45} | {answer}")
```

Output:

```text
OK: grounded in the cited source              | Refunds are processed within 5 business days [refund-policy].
UNSUPPORTED: ['3'] not found in the cited source | Refunds are processed within 3 business days [refund-policy].
FAKE SOURCE: ['refund-faq-2024'] does not exist | Refunds are processed within 5 business days [refund-faq-2024].
NO SOURCE: answer cannot be verified          | Refunds are processed within 5 business days.
```

### 7.2 Code explanation

- The regular expression \[([a-z0-9-]+)\] pulls source ids like [refund-policy] out of the answer.
- An id that is not in documents is a fake source which is exactly what a hallucinated citation looks like.
- The number check compares digits in the answer with digits in the cited text. 3 business days is flagged because the source says 5.
- An answer with no citation cannot be verified so it is flagged too.
- This is a simple rule based check. Later lessons on hallucination detection use stronger methods such as a second model that judges whether the answer is supported.

### 7.3 Best coding practices

- Ask the model to cite source ids that you supplied not free form URLs or titles.
- Check that every cited id exists and that key numbers and names appear in the cited text.
- Flag or block answers that fail the check especially in high stakes apps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hallucination detection tools covered later in this category help identify ungrounded claims.
- RAG frameworks like LangChain and LlamaIndex designed specifically to work around these limitations.

### 8.2 Frameworks

Nearly every serious production language model framework includes some strategy for mitigating these well-known limitations.

### 8.3 Tools

Evaluation libraries such as Ragas measure whether answers are supported by the retrieved context. These are covered in the evaluation lessons later in the course.

### 8.4 When to use each

Apply mitigations like RAG whenever an application's correctness currency or source traceability genuinely matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding these limitations upfront leads to better-designed more reliable applications.
- Awareness of these gaps directly motivates effective solutions like RAG.

### 9.2 Drawbacks

- These limitations cannot be fully eliminated only mitigated through techniques like retrieval.
- Even with mitigations some risk of incorrect or ungrounded output always remains.

### 9.3 Trade-offs

Accepting that these limitations cannot be fully solved only managed leads to more realistic and robust system design than assuming a model is always correct.

### 9.4 Common mistakes

- Assuming a larger or newer model has fully solved these fundamental limitations.
- Deploying a language model application without any mitigation for hallucination or knowledge gaps.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice assumes these limitations exist in every language model and designs mitigations like RAG accordingly from the start.

### 10.2 Optimization techniques

Combine retrieval with clear source citation requirements making it easy to verify whether an answer is actually grounded.

### 10.3 Performance recommendations

Regularly test a deployed application against known tricky cases like recent events or private data to catch these limitations in action.

---

## 11. Real Company Usage

### 11.1 Google

Google's Bard demo in February 2023 gave a wrong fact about the James Webb Space Telescope and the error was widely reported. Google now offers grounding with Google Search in the Gemini API to tie answers to sources.

### 11.2 OpenAI

OpenAI's model documentation lists knowledge cutoff dates for each model and the ChatGPT interface warns that it can make mistakes. Search and file search tools are its answer to the cutoff and private data gaps.

### 11.3 Meta

Meta AI's 2020 RAG paper was motivated by the same limits: knowledge stored only in weights is hard to update and hard to trace back to a source.

### 11.4 Air Canada

In 2024 a Canadian tribunal held Air Canada responsible after its website chatbot gave a customer wrong information about bereavement fares. It shows that companies are accountable for what their AI says.

### 11.5 Amazon

Amazon Bedrock offers contextual grounding checks in Bedrock Guardrails which flag responses that are not supported by the retrieved source text.

### 11.6 Microsoft

Azure AI Content Safety includes groundedness detection which checks whether a model's answer is supported by the provided documents.

### 11.7 Production architecture

A typical production system assumes these limitations exist and routes any accuracy-critical question through a retrieval step before trusting the model's answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Test a language model against each of the four core limitations and document exactly how it fails.

### 12.2 Step-by-step implementation

1. Ask the model about an event after its stated knowledge cutoff.
2. Ask it a question about made up private company data.
3. Ask it to cite a specific source for a factual claim and check whether the source exists.
4. Ask it to count the letter r in a long word and check the answer.
5. Record for each case whether it admits uncertainty or answers confidently anyway and mark which ones RAG would fix.

### 12.3 Production-ready approach

A production-ready approach documents these known limitations clearly for the whole team ensuring mitigations like RAG get applied wherever they genuinely matter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is discovering these limitations only after a user reports a confidently wrong answer in production.

### 13.2 Debugging techniques

When investigating an incorrect answer check first whether it falls into one of these four known limitation categories.

### 13.3 Monitoring

Monitor for patterns of user complaints that map onto these known limitations like outdated or ungrounded answers.

### 13.4 Logging

Log whether each response included a verifiable source making these limitations visible and trackable over time.

### 13.5 Security

A model has no idea which data is sensitive. Never put secrets in prompts that untrusted users can see and remember that retrieved documents can carry prompt injection text so treat them as data not instructions.

### 13.6 Cost optimization

Catching these limitations early through testing is far cheaper than discovering them through user-facing failures in production.

---

## 14. Summary

### 14.1 Key takeaways

- The four limitations RAG addresses are knowledge cutoff no private data hallucination and no source citations.
- RAG only partly fixes hallucination and does not fix arithmetic non determinism or prompt injection.
- Larger models reduce some errors but do not remove these limitations.
- Verify citations against your real documents before trusting an answer.

### 14.2 Important points to remember

- A fluent confident answer is not the same as a correct one.
- A larger model does not automatically solve these fundamental limitations.
- The next lesson covers hallucinations a closer look at one specific limitation.

### 14.3 Quick revision

Language models share four core limitations knowledge cutoff no private data access hallucination risk and no source citations all of which retrieval is designed to mitigate. The next lesson covers hallucinations specifically taking a closer more detailed look at this especially damaging limitation.

