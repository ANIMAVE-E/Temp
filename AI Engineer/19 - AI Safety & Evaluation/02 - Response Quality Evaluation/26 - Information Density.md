# Information Density

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/information-density

Verbosity Evaluation in the previous lesson measured excess length against a reference answer. This lesson covers Information Density which closes the Conciseness family. It measures how much useful content actually fits into each unit of length.

![A response's total length compared against the real useful content it actually carries information density measuring how much genuine value fits per unit of length an answer packed with real substance not just empty wordy space](../images/information-density/1785956330380-364516073.png)

*This is exactly what information density measures: how much genuine useful value an answer actually packs into its length.*

---

## 1. Introduction

### 1.1 What is it?

Information Density measures how many distinct useful pieces of information a response delivers per unit of length. A useful piece is usually called a content unit. It is one atomic fact that matters for the question such as "refunds take 5 working days". A common form is content units per 100 words or per 100 tokens. Repeating a fact does not add a unit and facts unrelated to the question do not count.

### 1.2 Why does it exist?

Two answers can have the same length and the same verbosity ratio yet carry very different value. One lists the refund window and the documents needed and the processing time. The other spends the same words saying the company values its customers. Verbosity cannot tell them apart. Density can because it counts what the words deliver.

### 1.3 Why should you learn it?

Density is the most useful single number when comparing prompts or models that produce similar length output. It also prepares you for Helpfulness in the next lesson which asks whether that content actually serves the user. It is a key idea in summarisation where research has shown that both too sparse and too dense summaries are worse than a balanced one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two newspaper reports on the same Union Budget are both 400 words long. One gives the new tax slabs and the fiscal deficit target and three major allocations. The other mostly describes the mood in Parliament. Same length but very different value. Information density measures a model's answer for this difference.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team compared two prompts for a loan FAQ bot. Both produced answers of about 80 words and both passed the verbosity check. Counting content units showed that prompt A averaged 6 useful facts per answer and prompt B averaged 2 because B opened with reassurance and closed with a generic summary. They shipped prompt A.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Verbosity Evaluation measures excess length. Information Density is needed to measure what fills the length an answer actually has. It rewards substance and not just shortness.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Content unit | One atomic piece of information that matters for the question |
| Atomic fact | A short statement that cannot be split further such as "the fee is 499 rupees" |
| Density | Distinct relevant content units per 100 words or tokens |
| Filler | Length that carries no content unit |
| Repetition | A content unit stated more than once which adds length but no units |

### 3.2 Fundamental principles

Three principles keep density honest.

![Verbosity Evaluation covered in the previous lesson measuring how much excess length exists beyond what is needed compared with Information Density measuring how much genuine value is actually packed into that length](../images/information-density/1785956332988-653770823.png)

*This comparison shows exactly how information density complements verbosity evaluation focusing on substance rather than excess.*

- Count distinct units only. A fact said twice is one unit.
- Count relevant units only. True facts that do not help with the question are filler for this purpose.
- Higher is not always better. A wall of packed facts with no connecting words is hard to read. Aim for dense but readable.

### 3.3 Important components

- A way to split a response into atomic facts using rules for structured answers or an LLM for free text.
- A deduplication and relevance filter so repeats and off-topic facts are dropped.
- A length counter and the density score per 100 words or tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A response's total length is measured.
> - The genuinely useful distinct pieces of information within it are counted.
> - Useful content is divided by total length to compute a density ratio.
> - An information density score reflects how much real value actually fits per unit of length.

### 4.2 Internal processing

An LLM is asked to split the response into atomic facts and return them as a JSON list. Each fact is normalised and duplicates are removed. A relevance check keeps only facts that help answer the question. This can be a list of expected key facts or a judge question per fact. The number of remaining units is divided by the response length and multiplied by 100 to get density.

![A response's total length measured the genuinely useful distinct pieces of information within it counted useful content divided by total length to compute a density ratio an information density score reflecting how much real value actually fits per unit of length](../images/information-density/1785956335790-273991792.png)

*This flow is exactly the practical process behind measuring how much genuine substance an answer actually packs into its length.*

### 4.3 Data flow

Candidate responses from two prompts or models flow into the fact extractor. Units are deduplicated and filtered and then counted. Each response gets a density score and a list of the units that counted so reviewers can check the extraction. The scores are compared per question and averaged per candidate before a decision is made.

![Why information density matters beyond just measuring length including two equally long answers being able to carry very different amounts of real useful value closing out the Conciseness family alongside Verbosity Evaluation covered earlier and rewarding a genuinely substantive answer over one that is merely short](../images/information-density/1785956338785-453460525.png)

*Recognizing these benefits together is exactly why information density matters as the final piece of the Conciseness family.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Two candidate responses of roughly similar length have each response's genuinely useful content counted and compared against its total length. An information density score reveals which response actually packs more real value letting the team choose the genuinely more substantive answer not just the shorter one.

![Two candidate responses of roughly similar length each response's genuinely useful content counted and compared against its total length an information density score revealing which response actually packs more real value the team choosing the genuinely more substantive answer not just the shorter one](../images/information-density/1785956341020-518161859.png)

*This end-to-end view is exactly how information density helps choose a genuinely substantive answer over one that is merely brief.*

### 5.2 Component interaction

- The next lesson covers Helpfulness which checks whether an answer serves what the user actually needed.
- Information Density closes the Conciseness family after Conciseness and Verbosity Evaluation.
- It complements Coverage Evaluation from earlier in this module. Coverage asks whether all needed points are present and density asks how efficiently they are delivered.

### 5.3 Scalability considerations

Fact extraction with an LLM costs one call per response so run it on a sample. For structured domains like policies and pricing a list of expected key facts per question can replace the LLM entirely and runs for free on every response.

### 5.4 Where it fits in production

Information density is most useful during prompt and model comparisons and in summarisation and report generation where the whole job is to pack value into limited space.

---

## 6. Examples

### 6.1 Beginner example

Two answers of similar length are checked against the key facts a good answer should contain. Density is reported per 100 words.

```python
key_facts = {
    "30 days": "return window",
    "receipt": "proof needed",
    "five business days": "refund time",
}

answers = {
    "A": ("Returns are accepted within 30 days with a receipt, and refunds "
          "are processed within five business days."),
    "B": ("We have a return policy that customers often ask about, and it is "
          "something we take quite seriously as a company."),
}

for name, text in answers.items():
    units = [label for phrase, label in key_facts.items() if phrase in text.lower()]
    words = len(text.split())
    density = 100 * len(units) / words
    print(f"{name}: {words} words, {len(units)} units {units}, density {density:.1f} per 100 words")

```

Output:

```text
A: 17 words, 3 units ['return window', 'proof needed', 'refund time'], density 17.6 per 100 words
B: 21 words, 0 units [], density 0.0 per 100 words
```

The two answers are close in length at 17 and 21 words. Answer A delivers three useful facts while answer B delivers none.

### 6.2 Intermediate example

Repetition inflates length without adding value. Counting distinct units shows the real density.

```python
units_mentioned = [
    "refund takes 5 working days",
    "refund goes to the original payment method",
    "refund takes 5 working days",
    "refund takes 5 working days",
]
word_count = 64

raw = len(units_mentioned)
distinct = len(set(units_mentioned))
print("Mentions:", raw, "Distinct units:", distinct)
print(f"Naive density: {100 * raw / word_count:.1f} per 100 words")
print(f"Real density: {100 * distinct / word_count:.1f} per 100 words")

```

Output:

```text
Mentions: 4 Distinct units: 2
Naive density: 6.2 per 100 words
Real density: 3.1 per 100 words
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team generating daily stock market summaries tests a chain of density style prompt that rewrites a summary several times and adds missing entities each time without growing the length. They pick the second rewrite and not the densest one because readers in a quick review said the densest version was hard to follow.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation uses an LLM to split a response into atomic facts. It deduplicates and keeps only relevant facts and then computes density per 100 tokens. The original version needed a person to type in the number of useful units by hand. A fake extractor returns JSON the way a real model would so the code runs offline.

```python
import json
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

EXTRACT_PROMPT = """Split the answer into short atomic facts.
Keep only facts that help answer the question.
Question: {question}
Answer: {answer}
Return only a JSON list of strings."""

def normalise(fact):
    return " ".join(fact.lower().strip(" .").split())

def information_density(question, answer, extractor):
    facts = json.loads(extractor(EXTRACT_PROMPT.format(question=question, answer=answer)))
    units = sorted({normalise(f) for f in facts})
    token_count = len(enc.encode(answer))
    return {
        "units": units,
        "tokens": token_count,
        "density_per_100_tokens": round(100 * len(units) / token_count, 1),
    }

def fake_extractor(prompt):
    answer = prompt.split("Answer: ")[1].lower()
    facts = []
    if "30 days" in answer:
        facts += ["Returns are accepted within 30 days.", "returns are accepted within 30 days"]
    if "receipt" in answer:
        facts.append("A receipt is required.")
    if "five business days" in answer:
        facts.append("Refunds take five business days.")
    return json.dumps(facts)

if __name__ == "__main__":
    question = "What is your return policy?"
    dense = ("Returns are accepted within 30 days with a receipt, and refunds "
             "are processed within five business days.")
    sparse = ("Thank you for your interest in our return policy. Customer happiness "
              "matters a lot to us, and we accept returns within 30 days.")
    for label, answer in [("dense", dense), ("sparse", sparse)]:
        print(label, information_density(question, answer, fake_extractor))

```

Output:

```text
dense {'units': ['a receipt is required', 'refunds take five business days', 'returns are accepted within 30 days'], 'tokens': 20, 'density_per_100_tokens': 15.0}
sparse {'units': ['returns are accepted within 30 days'], 'tokens': 27, 'density_per_100_tokens': 3.7}
```

### 7.2 Code explanation

- EXTRACT_PROMPT asks for atomic facts that help answer the question so off-topic statements are dropped at extraction time.
- normalise and the set remove duplicate facts that differ only in case or a full stop. The fake extractor returns the 30 day fact twice to show this.
- information_density reports the counted units and the token count and the density so a reviewer can check what counted.
- The dense answer packs 3 units into fewer tokens than the sparse answer which delivers only 1 unit.

### 7.3 Best coding practices

- Always return the list of counted units with the score so humans can audit the extractor.
- Compare density between responses of similar length and for the same question.
- Pair density with a readability check so you do not reward cramped unreadable text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FActScore style pipelines split long answers into atomic facts and check each one. The same splitting step is the core of a density metric.
- DeepEval GEval and Ragas AspectCritic can run a custom LLM judged criterion such as "every sentence adds new relevant information".
- tiktoken or a Hugging Face tokenizer gives the token count for the denominator.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course can bundle density with verbosity and completeness so one run shows length and value and coverage together.

### 8.3 Tools

Prompt A/B Testing later in this course is a natural place to use density when choosing between prompts with similar output length.

### 8.4 When to use each

Use Verbosity Evaluation to check excess length against a reference. Use Information Density to check whether the length you have is earning its keep. Use Coverage Evaluation to check that no required point is missing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Separates substantive answers from padded ones of the same length.
- Works well for choosing between prompts and models.
- Rewards real substance instead of rewarding shortness alone.

### 9.2 Drawbacks

- Identifying and counting genuine content units accurately can itself be subjective.
- An extremely high density can sometimes come at the cost of readability or clarity.

### 9.3 Trade-offs

Information density checking trades some added subjectivity in counting content units for a genuinely meaningful measure of substance.

### 9.4 Common mistakes

- Confusing information density with brevity alone missing that a very short answer can still lack real substance.
- Comparing density across responses of very different lengths where the comparison is less meaningful.

---

## 10. Best Practices

### 10.1 Industry standards

Summarisation research and practice aim for a balanced density. The Chain of Density study found readers preferred summaries close to human written density over both the sparsest and the densest versions.

### 10.2 Optimization techniques

Ask the model to lead with key facts and avoid restating them and drop generic reassurance. For summaries ask for a fixed length with as many key entities as fit naturally.

### 10.3 Performance recommendations

Combine density with Coverage Evaluation from earlier in this module for a picture of both breadth and efficiency.

---

## 11. Real Company Usage

### 11.1 Chain of Density prompting

Researchers from Salesforce and Columbia University and MIT (Adams and others 2023) introduced Chain of Density prompting. GPT-4 rewrites a summary several times and adds missing entities each time without increasing length. Human readers preferred summaries that were denser than plain GPT-4 output but not the densest ones.

### 11.2 The Pyramid method

The Pyramid method (Nenkova and Passonneau 2004) evaluates summaries by counting Summary Content Units. These are the same idea as content units in this lesson and the method is still a reference point for content based summary evaluation.

### 11.3 FActScore

FActScore (Min and others 2023) breaks long model outputs into atomic facts and checks each against a knowledge source. Its atomic fact splitting step is exactly what a density metric needs to count units.

### 11.4 Production architecture

A typical setup extracts atomic facts on a sample of responses or matches expected key facts for structured domains. It reports density with the list of counted units and compares candidates only on the same questions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an information density comparison between two prompts for a loan FAQ bot.

### 12.2 Step-by-step implementation

1. Pick 20 common questions and write the key facts a good answer should contain.
2. Generate answers from both prompts and confirm their average lengths are similar.
3. Extract and deduplicate content units for each answer with an LLM or the key fact list.
4. Compute density per 100 tokens and compare the two prompts question by question.
5. Read the three densest answers and check that they are still easy to read.

### 12.3 Production-ready approach

In production keep the extractor and key fact lists versioned and rerun the comparison whenever you change the prompt or the model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are counting repeated facts twice and counting true but irrelevant facts. Another is an extractor that splits one fact into several pieces and inflates the score.

### 13.2 Debugging techniques

Print the counted units for the highest and lowest scoring answers and read them. Extraction mistakes are usually obvious once the units are listed.

### 13.3 Monitoring

Track average density per prompt version and watch for drops after changes that shorten answers.

### 13.4 Logging

Log the extracted units and the extractor prompt version with each score so results can be audited later.

### 13.5 Security

Required disclosures may look like low value text. Mark them as required units so a density push never removes them.

### 13.6 Cost optimization

Higher density means users get more value per token you pay for. Use cheap key fact matching where possible and keep LLM extraction for samples.

---

## 14. Summary

### 14.1 Key takeaways

- Information Density measures distinct relevant content units per unit of length.
- Two answers of equal length can carry very different value.
- Balanced density beats both padding and cramming.

### 14.2 Important points to remember

- Count distinct and relevant units only.
- Compare density for the same questions and similar lengths.
- The next lesson covers Helpfulness which checks whether an answer serves what the user actually needed.

### 14.3 Quick revision

Information Density measures how much useful distinct content a response delivers per unit of length. Count atomic facts and remove repeats and irrelevant ones and keep answers readable. This completes the Conciseness family in this module. The next lesson covers Helpfulness which checks whether an answer serves what the user actually needed.

