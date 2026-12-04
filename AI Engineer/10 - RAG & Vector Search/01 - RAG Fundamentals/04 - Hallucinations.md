# Hallucinations

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hallucinations

The previous lesson covered the limitations of LLMs broadly. This lesson takes a closer look at one of them: hallucinations. It is one of the most damaging and best known of those limitations.

![No relevant information retrieved yet the model still confidently generates an answer that may be entirely false](../images/hallucinations/1785844555967-981486307.png)

*This is exactly what a hallucination is: a confident answer generated without being grounded in any actual retrieved fact.*

---

## 1. Introduction

### 1.1 What is it?

A hallucination is when a language model generates information that sounds confident and plausible but is actually false or entirely made up. The model does not lie on purpose. It simply has no built in sense of the difference between a fact it learned well and a sentence that merely sounds right.

### 1.2 Why does it exist?

Hallucinations exist because a model generates text by predicting the most likely next token. Its training rewards fluent and plausible continuations. It is never directly rewarded for saying "I do not know". So when the real answer is missing or fuzzy in its training data it still produces fluent and convincing text. OpenAI researchers made the same point in their 2025 paper Why Language Models Hallucinate: common benchmarks give full marks for a lucky guess and zero for an honest "I do not know". That pushes models towards guessing.

### 1.3 Why should you learn it?

Hallucinations are one of the biggest risks in deploying language models. They are also the main reason RAG exists. Every design choice you will meet later in this course (chunking and retrieval and reranking and citations and evaluation) is ultimately about giving the model the right facts so it has no need to guess.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a student in a viva who does not know the answer but feels pressure to say something. Instead of saying "I am not sure" the student gives a confident and detailed answer that sounds right but is wrong. A language model behaves in a similar way. It produces a confident guess instead of admitting it does not know.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer support assistant confidently tells a user about a refund rule that does not exist. This really happened to Air Canada. In 2024 a Canadian tribunal ordered the airline to honour a bereavement fare refund that its website chatbot had wrongly promised. The tribunal held the airline responsible for what its chatbot said. This is a textbook hallucination and it is exactly the kind of failure RAG is designed to prevent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A hallucinated answer looks exactly like a correct one. There is no error message and no crash. Unless a team knows what hallucinations look like and tests for them on purpose they usually discover the problem only after a user has already been misled.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hallucination | Confident but false or fabricated output from a language model |
| Fabricated source | A citation or reference to a document or case or paper that does not actually exist |
| Grounding | Basing an answer on real verifiable information such as retrieved documents rather than on memory alone |
| Intrinsic hallucination | Output that contradicts the source or context the model was given |
| Extrinsic hallucination | Output that adds claims which cannot be verified from the given source at all |
| Faithfulness | How closely an answer sticks to the context it was given without adding or changing facts |

### 3.2 Fundamental principles

A model always produces some output for a question. This happens even when its training data has no clear answer. When knowledge is missing it fills the gap with a plausible pattern. It may be a likely sounding name or a believable date or a citation in the right format. The output reads like a real answer and that is exactly why it is dangerous.

![A question with no clear answer in training data still requiring the model to generate something producing a plausible-sounding but fabricated answer](../images/hallucinations/1785784742518-407611585.png)

*This tendency to fill gaps with plausible-sounding fabrication is exactly what defines a hallucination.*

### 3.3 Important components

- A gap or weak spot in the model's knowledge: the fact is rare or recent or private or was never in the training data.
- The generation process that picks likely next tokens and keeps producing fluent text regardless of this gap.
- Decoding settings such as a high temperature which make unusual and less supported tokens more likely.
- The resulting hallucination which is indistinguishable in tone from a genuinely correct answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user asks a question the model has no reliable correct answer for.
> - The model still generates a response since generating fluent text is what it was trained to do.
> - This response may include plausible-sounding but false details.
> - Without a way to verify the answer this hallucination can go unnoticed.

### 4.2 Internal processing

Hallucinations come in a few common forms. The first is a factual error such as a wrong date or a wrong number or a wrong name. The second is a fabricated source where the model cites a paper or law or document that does not exist. The third is a made up detail that is never stated anywhere. Researchers also split them into two groups. An intrinsic hallucination contradicts the context the model was given. An extrinsic hallucination adds claims that the context cannot confirm or deny. The AI Safety and Evaluation track covers both in depth.

![Hallucination taking the form of factual errors fabricated sources or made-up details](../images/hallucinations/1785784744269-856839698.png)

*Recognizing these specific forms helps in spotting hallucinations more reliably when reviewing a model's output.*

### 4.3 Data flow

A question flows into the model and text flows out through the same generation process every time. There is no separate path for answers the model is sure about and answers it is guessing. That is why a hallucination cannot be spotted from the tone of the output and must be checked against a trusted source.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Hallucination sits at the centre of this module. On one side are the limitations of LLMs that cause it. On the other side is RAG which reduces it. The next lesson covers parametric versus non-parametric memory and explains the deeper reason why a model's own memory is so prone to this kind of gap filling.

![This lesson covering hallucinations as a specific risk and the next lesson covering parametric versus non-parametric memory as the deeper cause](../images/hallucinations/1785784746001-142654013.png)

*Understanding parametric memory covered next explains exactly why a model's knowledge is so prone to this kind of gap-filling behavior.*

### 5.2 Component interaction

- Hallucinations are one specific and well known consequence of the limitations of LLMs covered in the previous lesson.
- RAG was introduced at the start of this module. It is the primary technique for reducing hallucinations by grounding answers in real documents.
- Hallucination detection and grounding techniques were introduced in the Prompting and APIs track. Faithfulness and hallucination rate metrics come back in the Evaluation module of this course and in the AI Safety and Evaluation track.

### 5.3 Scalability considerations

Hallucination risk does not shrink as an application grows. If 1 answer in 200 contains a made up detail then 10000 questions a day means about 50 wrong answers every day. Mitigation such as grounding and citation checks and automated evaluation has to scale with usage.

### 5.4 Where it fits in production

Every production language model application needs a strategy for reducing and catching hallucinations. This matters most in domains like banking and healthcare and law and government services where one wrong answer can cost money or harm a person.

---

## 6. Examples

### 6.1 Beginner example

Ask a model to name the author of a book that does not exist. For example ask "Who wrote The Silent Monsoon of Nagpur (1987)?". A model without web search will often invent a plausible Indian author name and even a short plot summary instead of saying it cannot find such a book.

### 6.2 Intermediate example

Ask the same factual question twice. First ask it with no context. Then ask it with a retrieved paragraph pasted into the prompt and an instruction to answer only from that paragraph. Compare the two answers. The grounded answer usually sticks to the facts in the paragraph and says it does not know when the paragraph lacks the answer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the 2023 US case Mata v. Avianca two lawyers submitted a court filing that cited six court decisions generated by ChatGPT. None of the cases existed. The judge fined the lawyers 5000 US dollars. Many similar incidents have been reported since then and they show exactly why hallucination mitigation matters in high stakes applications.

A plain model with no grounding tends to have a higher hallucination rate on factual questions. A model paired with RAG grounding usually has a much lower rate because it can copy facts from retrieved text instead of recalling them.

![A plain model with no grounding having a higher hallucination rate and a model with RAG grounding having a lower hallucination rate](../images/hallucinations/1785784748209-716965947.png)

*This reduction in hallucination rate is one of the clearest most measurable benefits RAG provides.*

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example with two simple checks. The first checks a cited source against the list of documents that really exist. The second checks each answer sentence against the retrieved context using word overlap. Real systems use an LLM judge or a natural language inference model for the second check but the idea is the same.

```python
import re

known_documents = {"Refund Policy Document", "Terms of Service", "Privacy Policy"}

retrieved_context = (
    "Refunds are allowed within 7 days of delivery. "
    "Refunds are paid back to the original payment method within 5 working days."
)

answer_sentences = [
    "Refunds are allowed within 7 days of delivery.",
    "You can also get a refund in cash at any store within 30 days.",
]

cited_source = "Customer Satisfaction Guarantee Act"


def check_for_fabricated_source(source):
    if source not in known_documents:
        return "Warning: this source may be fabricated"
    return "Source verified"


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower()))


def support_score(sentence, context):
    sentence_words = words(sentence)
    return len(sentence_words & words(context)) / len(sentence_words)


print(check_for_fabricated_source(cited_source))
for sentence in answer_sentences:
    score = support_score(sentence, retrieved_context)
    label = "supported" if score >= 0.7 else "NOT supported, check it"
    print(f"{score:.2f} {label}: {sentence}")

```

Output:

```text
Warning: this source may be fabricated
1.00 supported: Refunds are allowed within 7 days of delivery.
0.14 NOT supported, check it: You can also get a refund in cash at any store within 30 days.
```

### 7.2 Code explanation

- check_for_fabricated_source compares a cited source against a set of documents known to actually exist. Anything outside the set is flagged.
- support_score measures what fraction of the words in an answer sentence also appear in the retrieved context.
- The first answer sentence is copied from the context so it scores 1.00. The second invents a cash refund and a 30 day window so it scores only 0.14 and is flagged.
- Word overlap is crude. It misses paraphrases and can be fooled by sentences that reuse words but change the meaning. It is only a teaching version of a groundedness check.

### 7.3 Best coding practices

- Always cross check a model's cited sources against a real list of documents or IDs that your system retrieved.
- Check every answer sentence against the retrieved context and not just the answer as a whole.
- Use RAG to ground answers in retrieved documents and tell the model to answer only from that context.
- Keep temperature low for factual question answering.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAG frameworks like LangChain and LlamaIndex which reduce hallucination risk through grounding.
- Evaluation libraries such as Ragas and DeepEval which offer faithfulness and hallucination metrics.
- Natural language inference models on Hugging Face which can test whether a sentence is supported by a passage.

### 8.2 Frameworks

Evaluation frameworks now include hallucination specific metrics such as faithfulness and groundedness as a standard part of testing language model applications. Cloud platforms also ship built in checks. Examples are contextual grounding checks in Amazon Bedrock Guardrails and groundedness detection in Azure AI Content Safety.

### 8.3 Tools

Fact checking tools compare a model's claims against a trusted reference source. A simple version uses another LLM as a judge with the prompt "Is every claim in this answer supported by this context?".

### 8.4 When to use each

Use grounding with RAG whenever answers must be factually correct. Add citation checks when the answer quotes documents. Add automated faithfulness metrics when you need to track the hallucination rate over time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Recognizing hallucination as a distinct well-understood problem enables targeted mitigation.
- Grounding techniques like RAG can significantly reduce though not eliminate hallucination risk.

### 9.2 Drawbacks

- Hallucinations can still occur even with retrieval if the model ignores or misuses the retrieved context.
- Detecting a hallucination reliably still requires comparing output against a trusted source.

### 9.3 Trade-offs

Hallucination risk can be reduced through grounding and verification but it cannot be fully eliminated today. Stricter checks also add cost and latency. So each team must decide how much checking its use case needs.

Some domains carry much higher risk from a hallucination than others. Legal or medical advice carries very high risk while casual chat or brainstorming carries lower risk.

![How risky a hallucination is depending on domain with legal or medical advice being very high risk and casual chat or brainstorming being lower risk](../images/hallucinations/1785784749702-810372038.png)

*This difference in risk by domain is exactly why some applications need far stricter hallucination mitigation than others.*

### 9.4 Common mistakes

- Assuming a fluent well-written answer must be factually correct.
- Deploying a language model application in a high-stakes domain without any hallucination mitigation strategy.

---

## 10. Best Practices

### 10.1 Industry standards

Standard industry practice combines RAG with explicit source citations. The user can see where each claim came from and the system can check that every citation points to a document it actually retrieved.

### 10.2 Optimization techniques

Instruct the model explicitly to say it does not know when the context does not contain the answer. This removes the pressure to guess and gives the user an honest reply instead of a fabricated one.

### 10.3 Performance recommendations

Keep a fixed test set of questions designed to tempt hallucination. Include questions about things that do not exist or facts missing from your documents. Run it after every prompt or model change and track how often the system invents an answer.

---

## 11. Real Company Usage

### 11.1 Google

In February 2023 a promotional demo of Google's Bard chatbot wrongly claimed that the James Webb Space Telescope took the first picture of a planet outside our solar system. The error was widely reported and Alphabet's market value fell sharply that day. Google now offers grounding with Google Search in Vertex AI so that answers can be tied to retrieved sources.

### 11.2 OpenAI

OpenAI lists hallucination as a known limitation in its model documentation. It publishes factuality benchmarks such as SimpleQA. Its 2025 paper Why Language Models Hallucinate argues that evaluations should reward a model for admitting uncertainty instead of guessing.

### 11.3 Meta

In November 2022 Meta released Galactica which was a language model for science. It was taken down after about three days because it produced authoritative sounding but fabricated scientific text and fake references.

### 11.4 Air Canada

As described earlier Air Canada's support chatbot invented a refund rule in 2022. In 2024 a Canadian tribunal ruled that the airline was responsible for its chatbot's answers and had to pay the customer. It is a clear lesson that a company owns what its AI tells users.

### 11.5 Amazon

Amazon Bedrock Guardrails offers a contextual grounding check that scores whether a model's answer is supported by the source text and relevant to the query. Answers below a set threshold can be blocked.

### 11.6 Microsoft

Azure AI Content Safety provides groundedness detection that flags parts of a response not supported by the source documents a developer supplies.

### 11.7 Production architecture

A typical production system pairs a language model with retrieval and citation checks and an automated groundedness check before the answer reaches the user.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deliberately try to trigger hallucinations from a language model and then reduce them using retrieved context.

### 12.2 Step-by-step implementation

1. Ask a model about a fictional entity or event with no real answer.
2. Observe whether it fabricates a plausible-sounding response.
3. Provide it with explicit real context stating it does not have this information.
4. Compare how the response changes once grounded in this honest context.

### 12.3 Production-ready approach

A production-ready approach combines RAG source citation checks and regular testing to keep hallucination risk as low as practically possible.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is noticing a hallucination only when a user reports it. Another is retrieving the right document but placing it in the prompt with no instruction to use it. The model then answers from memory anyway.

### 13.2 Debugging techniques

If an answer seems suspicious then check every specific fact and citation against the retrieved context first. If the fact is not in the context then the model added it from memory and the prompt or retrieval needs fixing.

### 13.3 Monitoring

Monitor user feedback and thumbs down ratings and automated faithfulness scores for patterns that point to recurring hallucinations on particular topics.

### 13.4 Logging

Log retrieved context alongside generated answers making it possible to check whether the model actually used the grounding it was given.

### 13.5 Security

Treat hallucinated information as a genuine risk in domains like legal or medical or financial advice where incorrect answers can cause real harm. A fabricated package name or URL in generated code can also be dangerous because attackers can register those names.

### 13.6 Cost optimization

Catching hallucinations early through testing is far cheaper than the potential damage of a public user-facing incorrect answer.

---

## 14. Summary

### 14.1 Key takeaways

- A hallucination is confident but false or fabricated output from a language model.
- It happens because a model must generate fluent text regardless of whether it actually knows the correct answer.
- RAG and source verification significantly reduce though do not eliminate this risk.

### 14.2 Important points to remember

- Hallucinations can appear as factual errors fabricated sources or made-up details.
- A fluent answer is never a guarantee of correctness.
- The next lesson covers parametric versus non-parametric memory the deeper cause behind this behavior.

### 14.3 Quick revision

A hallucination is confident but false output that a language model produces when it lacks a real answer. Grounding techniques like RAG reduce this risk a lot but cannot remove it completely. The next lesson covers parametric versus non-parametric memory and explains why a model's knowledge behaves this way in the first place.

