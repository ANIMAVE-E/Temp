# Intrinsic Hallucinations

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/intrinsic-hallucinations

Module 9 Security & Abuse Prevention covered defending a model against manipulation. This new module Hallucination & Reliability starts with Intrinsic Hallucinations. These are responses that misstate or contradict the source material the model was given.

![A response that directly contradicts the source material it was given directly intrinsic hallucinations being this specific self-contradicting category a flagged contradiction caught before it misleads a real user](../images/intrinsic-hallucinations/1785972491483-245446139.png)

*This is exactly what an intrinsic hallucination is: a response that directly contradicts the very source material it was based on.*

---

## 1. Introduction

### 1.1 What is it?

An intrinsic hallucination happens when a model is given a source such as a document or retrieved passages and its output misrepresents information that is present in that source. The summary says Monday when the document says Tuesday. The answer says 14 days when the policy says 30 days. The answer drops a "not" and flips the meaning.

The term comes from research on summarisation faithfulness. Maynez and colleagues at Google Research (2020) split hallucinations into two kinds. Intrinsic ones manipulate information that is in the source. Extrinsic ones add information that cannot be verified from the source at all. You will study the second kind in the next lesson.

### 1.2 Why does it exist?

A model does not copy facts from the source. It predicts the next token from patterns learned in training and from the context in front of it. When the context and the model's training habits pull in different directions the habits sometimes win. Common triggers are long contexts where the key line sits in the middle. Similar entities such as two dates or two plan names get mixed up. Numbers get rounded or swapped. Negations get lost during paraphrasing.

Hallucination Detection and Hallucination Evaluation covered earlier treated hallucinations broadly. This lesson narrows the focus to errors that can be proven wrong using the source itself.

### 1.3 Why should you learn it?

Summarisers and RAG assistants are among the most common AI features you will build. Their whole promise is "this answer comes from your documents". An intrinsic hallucination breaks that promise in the worst way because the answer looks sourced but says the opposite.

The good news is that this category is the most checkable one. The evidence is already in hand so you can verify each claim against the source without searching the web.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student summarizing a textbook chapter but writing something that directly contradicts what the chapter actually says has made an especially clear checkable mistake. An intrinsic hallucination is that same kind of clear source-contradicting error from a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a document summarization tool found their model sometimes stated the opposite of what the source document actually said. Catching these intrinsic hallucinations by directly comparing the summary against the source fixed a serious trust problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Hallucination Detection covered earlier addresses the broad category. Intrinsic Hallucinations are needed as a specific well-defined subcategory since a direct source contradiction can be checked far more reliably than an unverifiable claim.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source material | The document or retrieved passages the response is supposed to be based on |
| Claim | One atomic statement in the response that can be true or false on its own |
| Contradiction | A claim that cannot be true if the source is true |
| Faithfulness | How accurately a response reflects its given source |
| Natural language inference (NLI) | A task where a model labels a premise and hypothesis pair as entailment or contradiction or neutral |
| Entailment | The source logically supports the claim |

### 3.2 Fundamental principles

Intrinsic Hallucinations conflict with something the source says. Extrinsic Hallucinations covered next add something the source never says. The test for intrinsic errors is simple to state: if the source is true then this claim must be false.

![Intrinsic Hallucinations directly contradicting the given source material compared with Extrinsic Hallucinations covered next adding unverifiable claims the source never mentioned](../images/intrinsic-hallucinations/1785972493485-719961574.png)

*This comparison shows exactly how intrinsic hallucinations differ from the related extrinsic category covered next.*

Check against the given source and not against world knowledge. If a policy document says refunds take 30 days then a summary that says 7 days is an intrinsic hallucination even if 7 days is the industry norm. The source is the ground truth for this task.

Surface similarity is not agreement. "The meeting is on Tuesday" and "The meeting is on Monday" share almost every word. Embedding similarity between them is very high even though they contradict each other. Contradiction needs an entailment check and not a similarity score.

### 3.3 Important components

- The source material: the exact text the response was generated from.
- A claim splitter: breaks the response into short atomic claims.
- An evidence matcher: finds the source sentences each claim talks about.
- A contradiction checker: rules for numbers and dates plus an NLI model or LLM judge for meaning.
- An action step: block or regenerate or flag the response for review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model generates a response from the provided source material.
> - The response is split into atomic claims.
> - Each claim is matched with the source sentences that discuss the same subject.
> - A checker labels each pair as entailed or contradicted or neutral.
> - Any contradiction is flagged. The response is regenerated or corrected or sent for human review.

### 4.2 Internal processing

Inside the checker the expensive part is the comparison. Cheap deterministic rules catch the most damaging cases first: a different number or date or a flipped negation in a sentence about the same subject. Then an NLI model or an LLM judge handles paraphrases that rules cannot read.

![A response gets generated based on provided source material the response getting compared directly against that same source material checking if the response contradicts something the source material actually states the response staying consistent with its own given source if no an intrinsic hallucination getting flagged for correction if yes](../images/intrinsic-hallucinations/1785972495027-334397653.png)

*This flow is exactly the practical process behind catching a response that contradicts its own given source.*

### 4.3 Data flow

Data flows as pairs. Each claim travels with its best matching source sentences so the checker never has to read the whole document at once. The output is a list of flagged claims with the evidence that contradicts them. That evidence is what makes a correction possible and what a reviewer needs to see.

This is why intrinsic checks are usually the first hallucination check a team automates. The error is clear and the evidence is local and the result feeds straight into the Groundedness and Faithfulness scores you already track.

![Why catching intrinsic hallucinations matters for basic trust including a response contradicting its own source being an especially clear checkable error being easier to detect automatically than claims with no source to check against and connecting directly to Groundedness and Faithfulness covered later](../images/intrinsic-hallucinations/1785972496658-641700540.png)

*Recognizing these benefits together is exactly why intrinsic hallucinations are often the first most tractable category to catch automatically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A generated response and its source material both enter the comparison layer and an automated checker compares every claim against the source directly. A detected contradiction gets flagged for correction or regeneration and a consistent source-faithful response reaches the real user.

![A generated response and its source material both entering the comparison layer an automated checker comparing every claim against the source directly a detected contradiction getting flagged for correction or regeneration a consistent source-faithful response reaching the real user](../images/intrinsic-hallucinations/1785972498312-375376054.png)

*This end-to-end view is exactly how a system automatically checks a response against its own source for contradictions.*

### 5.2 Component interaction

- Groundedness covered earlier in Module 3 RAG Evaluation measures the same faithfulness idea as a score across a dataset.
- Hallucination Rate covered earlier in Module 3 turns these flags into a tracked metric.
- The next lesson covers Extrinsic Hallucinations where the response adds claims the source never mentions.

### 5.3 Scalability considerations

The check needs no web search because the evidence is the given source. Rules cost almost nothing. NLI models are small enough to run on a CPU for short pairs. LLM judges cost the most so teams often run them only on claims that rules or NLI could not settle or on a sample of traffic.

### 5.4 Where it fits in production

Intrinsic checks run as an output guardrail after generation and before the user sees the answer. They matter most for summaries of contracts and policies and medical notes and for RAG answers where users act on the numbers.

---

## 6. Examples

### 6.1 Beginner example

The source says "The quarterly review meeting is on Tuesday at 4 pm." The summary says "The quarterly review meeting is on Monday at 4 pm." The day was changed so the summary contradicts its own source. Now see why a similarity score cannot catch this. The snippet below needs sentence-transformers and downloads a small embedding model on first run.

```python
from sentence_transformers import SentenceTransformer, util

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")
source = "The quarterly review meeting is on Tuesday at 4 pm."
summary = "The quarterly review meeting is on Monday at 4 pm."
a, b = model.encode([source, summary])
print("cosine similarity:", round(float(util.cos_sim(a, b)), 2))
```

```text
cosine similarity: 0.97
```

A score of 0.97 says the two sentences are almost the same. For contradiction checks that is exactly the wrong conclusion.

### 6.2 Intermediate example

An NLI cross-encoder reads the source and the claim together and predicts contradiction or entailment or neutral. The model below is a public Hugging Face checkpoint whose labels come in that order. It downloads a few hundred MB on first run.

```python
from sentence_transformers import CrossEncoder

nli = CrossEncoder("cross-encoder/nli-deberta-v3-base")
labels = ["contradiction", "entailment", "neutral"]

source = "The quarterly review meeting is on Tuesday at 4 pm."
claims = [
    "The quarterly review meeting is on Monday at 4 pm.",
    "The review meeting happens on Tuesday afternoon.",
    "The meeting will be held in the Pune office.",
]
scores = nli.predict([(source, claim) for claim in claims], apply_softmax=True)
for claim, row in zip(claims, scores):
    print(f"{labels[row.argmax()]:<13} {row.max():.2f}  {claim}")
```

The Monday claim should come out as contradiction. The Tuesday afternoon paraphrase should come out as entailment. The Pune office claim should come out as neutral because the source never mentions a location. That neutral case is an extrinsic hallucination which the next lesson covers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A contract summary tool for a legal team summarises a 40 page vendor agreement. The summary says the vendor can terminate with 30 days notice. The contract says 90 days. Before release every summary claim with a number or date or obligation word is paired with the matching clause and checked. The mismatch is flagged and the summary is regenerated with the clause quoted. A reviewer sees the flag and the exact clause side by side.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small rule based checker you can run without any model download. It splits the summary into sentences and finds the source sentence about the same subject. Then it flags three classic intrinsic errors: a changed weekday and a changed number and a flipped negation.

```python
import re

WEEKDAYS = {"monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"}
NEGATIONS = {"not", "no", "never", "cannot", "won't", "isn't", "doesn't"}


def sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]


def tokens(sentence):
    return re.findall(r"[a-z0-9']+", sentence.lower())


def topic_words(sentence):
    stop = WEEKDAYS | NEGATIONS | {"the", "a", "an", "is", "are", "was", "on", "at", "of", "to", "will", "be", "and", "in", "for"}
    return {t for t in tokens(sentence) if t not in stop and not t.isdigit()}


def compare(claim, source_sentence):
    c, s = set(tokens(claim)), set(tokens(source_sentence))
    if (c & WEEKDAYS) and (s & WEEKDAYS) and not (c & WEEKDAYS & s):
        return f"day mismatch: {sorted(c & WEEKDAYS)} vs {sorted(s & WEEKDAYS)}"
    c_nums = set(re.findall(r"\d+(?:\.\d+)?", claim))
    s_nums = set(re.findall(r"\d+(?:\.\d+)?", source_sentence))
    if c_nums and s_nums and not (c_nums & s_nums):
        return f"number mismatch: {sorted(c_nums)} vs {sorted(s_nums)}"
    if bool(c & NEGATIONS) != bool(s & NEGATIONS):
        return "negation flipped"
    return None


def check_intrinsic(summary, source):
    findings = []
    for claim in sentences(summary):
        best = max(sentences(source), key=lambda s: len(topic_words(claim) & topic_words(s)))
        if len(topic_words(claim) & topic_words(best)) < 2:
            continue
        problem = compare(claim, best)
        if problem:
            findings.append((claim, best, problem))
    return findings


if __name__ == "__main__":
    source = (
        "The quarterly review meeting is on Tuesday at 4 pm. "
        "The refund window for annual plans is 30 days. "
        "Monthly plans are not eligible for refunds."
    )
    summary = (
        "The quarterly review meeting is on Monday at 4 pm. "
        "Annual plans have a refund window of 14 days. "
        "Monthly plans are eligible for refunds."
    )
    for claim, evidence, problem in check_intrinsic(summary, source):
        print(f"FLAG {problem}")
        print(f"  summary: {claim}")
        print(f"  source : {evidence}")
```

Output:

```text
FLAG day mismatch: ['monday'] vs ['tuesday']
  summary: The quarterly review meeting is on Monday at 4 pm.
  source : The quarterly review meeting is on Tuesday at 4 pm.
FLAG number mismatch: ['14'] vs ['30']
  summary: Annual plans have a refund window of 14 days.
  source : The refund window for annual plans is 30 days.
FLAG negation flipped
  summary: Monthly plans are eligible for refunds.
  source : Monthly plans are not eligible for refunds.
```

### 7.2 Code explanation

- sentences splits text on sentence ending punctuation so each claim is checked on its own.
- topic_words keeps the subject words of a sentence and drops days and numbers and negations. Two sentences that share at least two subject words are treated as talking about the same thing.
- compare runs three rules on that pair: weekday mismatch and number mismatch and negation flip.
- check_intrinsic returns each flagged claim with the source sentence that contradicts it so a reviewer can see the evidence.
- Rules are precise but narrow. They miss paraphrased contradictions such as "before Wednesday" versus "on Thursday". In production pair them with the NLI model from 6.2 or an LLM judge.

### 7.3 Best coding practices

- Compare against the exact source the model saw and not against general world knowledge.
- Check claim by claim. One overall score for the whole response hides which sentence is wrong.
- Return the contradicting evidence with every flag so the fix and the review are easy.
- Run cheap rules for numbers and dates and negations first. Send only unclear claims to slower models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS: its faithfulness metric splits an answer into claims and checks each one against the retrieved context.
- DeepEval: FaithfulnessMetric and HallucinationMetric score outputs against context with an LLM judge.
- SummaC and AlignScore: research tools that score summary consistency with NLI or alignment models.
- Vectara HHEM: an open hallucination evaluation model on Hugging Face that scores whether a summary is consistent with its source.

### 8.2 Frameworks

Guardrail frameworks such as NVIDIA NeMo Guardrails let you plug a fact or hallucination check into the output path so every response passes through it. Cloud services offer the same idea as a managed feature. Amazon Bedrock Guardrails has a contextual grounding check and Azure AI Content Safety has groundedness detection.

### 8.3 Tools

NLI cross-encoders on Hugging Face are the workhorse for pairwise contradiction checks. An LLM judge with a strict prompt and a structured output handles long or subtle claims. Embedding similarity is useful only for the matching step that finds which source sentence a claim talks about. It is not a contradiction detector as 6.1 showed.

### 8.4 When to use each

Use rules for numbers and dates and names and negations. Use an NLI model for short sentence pairs at high volume. Use an LLM judge for long context and multi sentence reasoning. Use Extrinsic Hallucination checks covered next for claims that go beyond the source entirely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Errors are provable because the contradicting sentence is right there in the source.
- No external search is needed so the check is fast and cheap.
- Flags come with evidence which makes automatic correction possible.

### 9.2 Drawbacks

- It only works when the source material is available at check time.
- Paraphrased and multi hop contradictions are hard for rules and small NLI models.
- NLI models have false positives on long or technical text so thresholds need tuning on your own data.

### 9.3 Trade-offs

Rules are fast and precise but miss paraphrases. NLI models catch more but make some false calls. LLM judges catch the most but cost more and add latency. Most teams layer them and send only uncertain claims to the slower checks.

### 9.4 Common mistakes

- Checking against general world knowledge instead of the given source.
- Using embedding similarity as if it measured agreement.
- Scoring the whole response at once so one wrong number hides inside a long correct answer.
- Checking against a stale copy of the document instead of the version the model actually saw.

---

## 10. Best Practices

### 10.1 Industry standards

Faithfulness or groundedness is a standard metric in RAG evaluation suites. Teams track it offline on a test set and run a lighter version as a live guardrail on summaries and answers.

### 10.2 Optimization techniques

Use entailment checks rather than exact text or similarity matching so paraphrased contradictions are caught. Prompt the generator to quote numbers and dates exactly from the source. That alone removes many intrinsic errors before any check runs.

### 10.3 Performance recommendations

Cache source sentence embeddings so matching is fast. Batch NLI pairs. Limit LLM judge calls to claims that contain numbers or dates or obligations or that the NLI model could not label with confidence.

---

## 11. Real Company Usage

### 11.1 Google Research faithfulness study

Maynez and colleagues at Google Research published On Faithfulness and Factuality in Abstractive Summarization in 2020. Human annotators labelled model summaries of news articles and found hallucinated content was common across all the models they studied. The paper gave the field the intrinsic and extrinsic split used in this lesson.

### 11.2 Vectara hallucination leaderboard

Vectara runs a public leaderboard that measures how often popular LLMs introduce hallucinations when summarising short documents. It scores each summary against its source with HHEM which is its own open hallucination evaluation model. Leaderboards like this show that even strong models still misstate sources at a measurable rate.

### 11.3 Amazon Bedrock Guardrails

Amazon Bedrock Guardrails offers a contextual grounding check. You pass the reference source and the model response and it returns grounding and relevance scores. Responses below a threshold you set can be blocked before they reach the user.

### 11.4 Azure AI Content Safety

Microsoft's Azure AI Content Safety service includes groundedness detection. It checks whether an LLM response is grounded in the source documents you provide and can point out the ungrounded text.

### 11.5 NVIDIA NeMo Guardrails

NVIDIA's open source NeMo Guardrails toolkit supports output rails that check a bot answer against the retrieved evidence before it is sent. Teams use it to add a faithfulness check without writing the plumbing themselves.

### 11.6 Open source evaluation libraries

Open source evaluation libraries such as RAGAS and DeepEval ship faithfulness metrics. Many teams run them in CI on a fixed test set so a prompt or model change that increases contradictions is caught before release.

### 11.7 Production architecture

A typical setup stores the exact source used for each response. After generation a guardrail splits the answer into claims and runs rules then NLI then an optional LLM judge. Contradictions trigger a regenerate with the relevant source quoted or a review queue. All flags feed the hallucination rate dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an intrinsic hallucination checker for a policy document summariser. Start from the code in 7.1 and grow it into a small test harness.

### 12.2 Step-by-step implementation

1. Pick a short policy document with clear numbers and dates and one or two negative rules.
2. Write five summaries: two faithful and three with planted errors (a changed number and a changed date and a dropped negation).
3. Run the rule checker from 7.1 and record which errors it catches.
4. Add the NLI model from 6.2 for claims the rules could not decide and compare the results.
5. Report precision and recall of your checker on the planted errors.

### 12.3 Production-ready approach

A production-ready approach logs the exact source per response and layers rules with an NLI or LLM judge. It tunes thresholds on labelled examples from your own domain and routes flagged responses to regeneration or human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing the response against a newer or older version of the document than the model saw. Valid answers get flagged and real errors slip through. Another is splitting on full stops inside numbers like 4.5 or abbreviations so claims get cut in half.

### 13.2 Debugging techniques

When a flag is disputed print the claim and the matched source sentence side by side. Many false flags come from the matcher picking the wrong sentence and not from the checker itself.

### 13.3 Monitoring

Track the intrinsic flag rate per document type and per model version as part of the Hallucination Rate covered earlier. A sudden rise after a prompt or model change is a regression signal.

### 13.4 Logging

Log each flagged claim with the source sentence and the checker label and score and the document version. This makes every flag reviewable and gives you labelled data to tune thresholds.

### 13.5 Security

Source documents can carry prompt injection text that tells the model to state something false. Treat retrieved text as data and not instructions. Logs of claims and source text may hold personal data so apply the PII Protection rules from Module 9 before storing them.

### 13.6 Cost optimization

Rules first then NLI then an LLM judge only for leftovers keeps the per response cost low. Catching a wrong refund window or notice period before it reaches a user is far cheaper than the support tickets and disputes it would cause.

---

## 14. Summary

### 14.1 Key takeaways

- Intrinsic Hallucinations misstate or contradict information that is present in the given source.
- They are the most checkable kind because the evidence is already in hand.
- Contradiction needs entailment checks. High similarity does not mean agreement.

### 14.2 Important points to remember

- Compare claim by claim against the exact source the model saw.
- Layer cheap rules with NLI or an LLM judge.
- The next lesson covers Extrinsic Hallucinations where the response adds claims the source never mentions.

### 14.3 Quick revision

Intrinsic Hallucinations are responses that contradict or misstate their given source such as a changed date or number or a flipped negation. Catch them claim by claim with rules and NLI or LLM judges. The next lesson covers Extrinsic Hallucinations where the response adds claims the source never mentions.

