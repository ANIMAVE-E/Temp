# Sentence Coherence

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/sentence-coherence

Coherence in the previous lesson gave one score for how well a whole response holds together. When that score is low you still do not know where the problem is. This lesson covers Sentence Coherence which checks the link between each pair of neighbouring sentences and points to the exact place where the flow breaks.

![Two sentences sitting right next to each other in a response sentence coherence checking whether the second one actually follows naturally from the first a smooth local connection instead of an abrupt jarring jump](../images/sentence-coherence/1785955280811-881006818.png)

*This is exactly what sentence coherence checks: the specific local connection between two adjacent sentences.*

---

## 1. Introduction

### 1.1 What is it?

Sentence Coherence is a local check. For every pair of neighbouring sentences it asks whether the second one follows naturally from the first. The result is a list of break points plus a local score which is the share of pairs that connect well. Researchers call this local coherence while the previous lesson measured global coherence.

### 1.2 Why does it exist?

An overall coherence score of 2 out of 5 tells you the answer reads badly. It does not say whether the problem is one stray sentence or a bad order throughout. Sentence Coherence exists to localise the problem so you can see the exact sentence and fix the prompt or the generation step that produced it.

### 1.3 Why should you learn it?

Most real coherence failures are local. A model inserts an off topic sentence or starts a sentence with it when nothing clear came before or puts a conclusion before its reason. Finding these points across many answers shows you which transition your system keeps getting wrong.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An editor going through a newspaper report does not write that the piece is unclear. She circles the place where paragraph three jumps from rainfall figures to a minister's quote with no link and writes link missing in the margin. Sentence coherence gives a model's answer that same margin note.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team generating weekly sales summaries knew their coherence score was mediocre but not why. Checking sentence pairs showed that most breaks happened at the same place. The model described the numbers and then jumped to recommendations without explaining what the numbers meant. One instruction to explain each number before recommending anything fixed most of the breaks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Coherence gives a general sense of flow. Sentence Coherence is needed to find exactly where the flow breaks so the fix can target that point.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Adjacent pair | Two sentences that sit next to each other in a response |
| Local coherence | How well each sentence connects to the one before it |
| Break point | A pair where the second sentence does not follow from the first |
| Referent | The thing a word like it or this points back to. A missing referent is a common break |
| Discourse connective | A linking word such as because or so or however that shows how two sentences relate |

### 3.2 Fundamental principles

Two sentences can connect in a few ways. They can share an entity such as Pune sales then the rise in Pune. They can be linked by a relation such as cause or contrast often marked by a connective. Or the second can elaborate on the first. A break happens when none of these holds. Classic research models such as the entity grid measure the shared entity part. An LLM judge can also spot unclear referents and wrong order. Local checks have one blind spot. Every pair can connect well while the answer as a whole drifts away from the question. That is why sentence coherence complements the overall score from the previous lesson instead of replacing it.

![Coherence covered in the previous lesson checking the overall flow of an entire response compared with Sentence Coherence checking the specific local connection between just two adjacent sentences](../images/sentence-coherence/1785955285108-433633709.png)

*This comparison shows exactly how sentence coherence zooms in to give a much more precise localized check than overall coherence.*

### 3.3 Important components

- A sentence splitter that breaks the response into an ordered list of sentences.
- A pair check that judges each sentence against the one before it with some earlier text as context.
- A break list with the position and the sentence where each break happens.
- A local score equal to the share of connected pairs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Two consecutive sentences appear one after the other in a response.
> - The second sentence is checked for whether it naturally follows the first.
> - Any abrupt unconnected jump between them is identified directly.
> - A sentence coherence score reflects the quality of that specific local connection.

### 4.2 Internal processing

The response is split into sentences. For each pair the judge sees the earlier text and sentence A and sentence B. It answers CONNECTED or BREAK. The prompt names the common break types so the judge does not flag a normal new point that is still on topic. Any reply other than the two allowed words raises an error so bad output is never counted silently. Breaks are stored with their position.

![Two consecutive sentences appearing one after the other in a response the second sentence checked for whether it naturally follows the first any abrupt unconnected jump between them identified directly a sentence coherence score reflecting the quality of that specific local connection](../images/sentence-coherence/1785955287856-929749295.png)

*This flow is exactly the practical process behind pinpointing a precise local break in a response's flow.*

### 4.3 Data flow

Answers with a low overall coherence score are sent to the pair check. Each break is logged with the answer id and its position and the kind of transition where it happened such as data to interpretation in a report. Grouping breaks by transition kind across many answers shows the one weak spot to fix in the prompt or template.

![Why sentence coherence matters as a granular check including pinpointing exactly where a response's overall flow actually breaks down giving far more targeted feedback than a single overall coherence score and being useful for debugging a specific recurring transition problem](../images/sentence-coherence/1785955291175-784134184.png)

*Recognizing these benefits together is exactly why sentence coherence matters as a precise actionable complement to overall coherence.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A response is split into neighbouring sentence pairs. Each pair is judged with the earlier text as context. Breaks are recorded at the exact position where they occur giving a map of where the response loses its flow.

![A multi-sentence response broken down into consecutive sentence pairs each adjacent pair checked individually for a natural sensible connection a weak or broken local connection flagged at the exact point it occurs a detailed map of sentence-level coherence revealing precisely where a response actually breaks down](../images/sentence-coherence/1785955293276-19979374.png)

*This end-to-end view is exactly how sentence coherence builds a precise map of exactly where a response's flow breaks down.*

### 5.2 Component interaction

- The next lesson covers Multi-Step Coherence which checks whether a long chain of reasoning steps stays on course.
- This is the detailed view of Coherence from the previous lesson.
- It relates to Logical Correctness earlier in this module. Logical Correctness asks whether a step is valid. Sentence Coherence asks only whether it reads as a natural next step.

### 5.3 Scalability considerations

A response with n sentences has n minus 1 pairs so a 20 sentence answer needs 19 judge calls. To keep cost down run the pair check only on answers that scored low on overall coherence or send all pairs to the judge in one call and ask for a list of break positions.

### 5.4 Where it fits in production

Sentence coherence is mainly a debugging tool. Run it on low scoring answers and on test sets after a prompt change rather than on every live response.

---

## 6. Examples

### 6.1 Beginner example

A cheap baseline counts content words shared by neighbouring sentences. Pairs with no overlap are candidates for a break. Here the canteen sentence shares nothing with the one before it and gets flagged. It is still only a hint. Rose and rise did not match and a natural next sentence that said handsets instead of phones would also share nothing.

```python
import re

STOP = {"the", "a", "an", "is", "was", "in", "of", "to", "and", "this", "it", "for", "by", "has", "also"}

def content_words(sentence):
    return {w for w in re.findall(r"[a-z]+", sentence.lower()) if w not in STOP}

sentences = [
    "Sales in Pune rose 12 percent in October.",
    "The rise in Pune came from Diwali offers on phones.",
    "Phones also sold well in Delhi.",
    "Our office canteen has a new menu.",
]

for i in range(len(sentences) - 1):
    shared = content_words(sentences[i]) & content_words(sentences[i + 1])
    print(f"{i}->{i + 1} shared words: {sorted(shared) or 'none'}")

# Output:
# 0->1 shared words: ['pune']
# 1->2 shared words: ['phones']
# 2->3 shared words: none
```

### 6.2 Intermediate example

Once breaks are logged with the kind of transition you can find the transition your system gets wrong most often.

```python
from collections import Counter

break_log = [
    {"report": "r1", "from": "data", "to": "interpretation"},
    {"report": "r2", "from": "data", "to": "interpretation"},
    {"report": "r2", "from": "interpretation", "to": "recommendation"},
    {"report": "r3", "from": "data", "to": "interpretation"},
    {"report": "r4", "from": "intro", "to": "data"},
]

counts = Counter((b["from"], b["to"]) for b in break_log)
for (src, dst), n in counts.most_common():
    print(f"{src} -> {dst}: breaks = {n}")

# Output:
# data -> interpretation: breaks = 3
# interpretation -> recommendation: breaks = 1
# intro -> data: breaks = 1
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company debugging its report writer found that most breaks fell between the data description and the interpretation. They changed the template to say what each number means right after stating it. The share of answers with a break at that point dropped sharply on their next test run.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a pair by pair checker. It splits the response and judges every neighbouring pair with earlier text as context. It returns the local score and the break points. The offline judge returns fixed labels in slightly messy formats to show the parser at work.

```python
# A simplified illustration of sentence coherence scoring
def build_pair_prompt(sentence_a, sentence_b):
    return f"""Does sentence B follow naturally from sentence A?
Sentence A: {sentence_a}
Sentence B: {sentence_b}
Answer only Yes or No."""

def score_sentence_coherence(llm_judge_fn, sentences):
    results = []
    for i in range(len(sentences) - 1):
        prompt = build_pair_prompt(sentences[i], sentences[i + 1])
        results.append({"pair": (i, i + 1), "connects": llm_judge_fn(prompt)})
    return results

if __name__ == "__main__":
    def fake_judge(prompt):
        return "No" if "weather" in prompt.lower() else "Yes"
    sentences = ["Revenue grew 20 percent this quarter.", "This was driven by strong product demand.", "The weather has also been unusually warm."]
    print(score_sentence_coherence(fake_judge, sentences))
```

```python
import re

PAIR_PROMPT = """Earlier text: {context}
Sentence A: {a}
Sentence B: {b}

Does sentence B follow naturally from sentence A?
Count it as a break if B jumps to an unrelated topic, uses a word like it or this
with no clear referent, or states a result before its cause.
Reply with one word: CONNECTED or BREAK."""

def split_sentences(text):
    return [s for s in re.split(r"(?<=[.!?])\s+", text.strip()) if s]

def parse_verdict(raw):
    word = raw.strip().split()[0].strip(".:!").upper() if raw.strip() else ""
    if word not in {"CONNECTED", "BREAK"}:
        raise ValueError(f"unexpected judge output: {raw!r}")
    return word

def sentence_coherence(judge, text):
    sentences = split_sentences(text)
    if len(sentences) < 2:
        return {"pairs": 0, "local_score": None, "breaks": []}
    breaks = []
    for i in range(len(sentences) - 1):
        prompt = PAIR_PROMPT.format(context=" ".join(sentences[:i]) or "(none)",
                                    a=sentences[i], b=sentences[i + 1])
        if parse_verdict(judge(prompt)) == "BREAK":
            breaks.append({"between": (i, i + 1), "sentence": sentences[i + 1]})
    pairs = len(sentences) - 1
    return {"pairs": pairs, "local_score": round(1 - len(breaks) / pairs, 2), "breaks": breaks}

LABELS = {
    "The rise came mainly from Diwali offers on phones.": "Connected.",
    "Our office canteen has a new menu.": "BREAK",
    "It should be repeated before the next festival season.": "break - unclear referent",
    "So phone offers should be repeated before the next festival season.": "connected",
}

def offline_judge(prompt):
    sentence_b = prompt.split("Sentence B: ", 1)[1].split("\n", 1)[0]
    return LABELS[sentence_b]

if __name__ == "__main__":
    draft = ("Sales in Pune rose 12 percent in October. "
             "The rise came mainly from Diwali offers on phones. "
             "Our office canteen has a new menu. "
             "It should be repeated before the next festival season.")
    fixed = ("Sales in Pune rose 12 percent in October. "
             "The rise came mainly from Diwali offers on phones. "
             "So phone offers should be repeated before the next festival season.")
    for name, text in [("draft", draft), ("fixed", fixed)]:
        print(name, sentence_coherence(offline_judge, text))

# Output:
# draft {'pairs': 3, 'local_score': 0.33, 'breaks': [{'between': (1, 2), 'sentence': 'Our office canteen has a new menu.'}, {'between': (2, 3), 'sentence': 'It should be repeated before the next festival season.'}]}
# fixed {'pairs': 2, 'local_score': 1.0, 'breaks': []}
```

To use a real LLM judge pass a function like this one in place of offline_judge. It needs the openai package and an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- PAIR_PROMPT names the three common break types so the judge does not flag a normal on topic new point.
- split_sentences uses a simple regex. Use a proper sentence splitter such as spaCy or nltk for text with abbreviations like Rs. or Dr.
- parse_verdict accepts only CONNECTED or BREAK and raises an error otherwise.
- The draft has 3 pairs and 2 breaks. The canteen sentence is off topic and the next sentence starts with It which now has no clear referent. Its local score is 0.33.
- The fixed version removes the stray sentence and replaces It with phone offers. All pairs connect and the local score is 1.0.

### 7.3 Best coding practices

- Give the judge earlier text as context so it can resolve words like it and this.
- Return break positions and not only a score.
- Run the pair check on low scoring answers first to control cost.
- Log the kind of transition at each break so you can aggregate across answers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM judges through DeepEval GEval or a plain API call are the usual way to run pair checks today.
- spaCy and nltk provide sentence splitting and spaCy's noun chunks help build entity overlap baselines.
- Natural language inference cross encoders from sentence-transformers can flag pairs where sentence B contradicts sentence A which is one kind of break.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 can store the pair results as part of a coherence metric so the report shows both the overall score and the break positions.

### 8.3 Tools

Human Evaluation from the RAG and Vector Search course is how you check that the judge's break points match where people actually lose the thread.

### 8.4 When to use each

Use overall Coherence for monitoring. Use Sentence Coherence to localise problems in low scoring answers. Use the word overlap baseline only as a quick filter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Points to the exact sentence where the flow breaks.
- Breaks grouped by transition kind show which template or prompt section to fix.
- Easy to explain to writers and product teams because it marks real sentences.

### 9.2 Drawbacks

- Needs one judge call per pair unless batched.
- Every pair can connect while the whole answer drifts off the question so it can miss global problems.
- Sentence splitting errors create false breaks.

### 9.3 Trade-offs

Sentence coherence costs more judge calls than one overall score. In return it tells you where the problem is. Running it only on low scoring answers keeps that cost small.

### 9.4 Common mistakes

- Relying only on an overall coherence score and never finding where the flow breaks.
- Judging pairs with no earlier context so normal uses of it or this get flagged.
- Treating a low word overlap as a break without a judge or a human looking at it.
- Assuming that all pairs connecting means the whole answer is coherent.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to track overall coherence routinely and use pair level checks for debugging and for test sets after prompt or template changes.

### 10.2 Optimization techniques

Batch all pairs of an answer into one judge call that returns break positions. Use word overlap or NLI as a cheap first filter before the judge.

### 10.3 Performance recommendations

Check the judge's break points against human marked breaks on 30 to 50 answers. Fix the prompt if it flags normal topic changes as breaks.

---

## 11. Real Company Usage

### 11.1 Entity grid model

Barzilay and Lapata introduced the entity grid in 2005 and expanded it in 2008. It tracks which entities appear in each sentence and in what role and learns patterns of how entities carry from one sentence to the next. It became the standard local coherence model in NLP research.

### 11.2 Coh-Metrix

Coh-Metrix from the University of Memphis computes many cohesion indices for a text including word and argument overlap between adjacent sentences and semantic similarity between neighbours. Education researchers use it to study how readable and connected texts are.

### 11.3 BERT next sentence prediction

BERT from Google in 2018 was pretrained partly on next sentence prediction which asks whether sentence B really followed sentence A. RoBERTa in 2019 found that dropping this task did not hurt and later models mostly removed it. It shows how hard it is to learn coherence from pairs alone.

### 11.4 The shuffle test

Coherence models are often evaluated by whether they can tell an original document from the same sentences in random order. This test from the entity grid work is still used to check whether a coherence scorer really looks at sentence order.

### 11.5 DUC referential clarity

NIST's Document Understanding Conferences asked assessors to rate referential clarity which checks that it and they and other references are clear. Unclear references are one of the most common local breaks in generated text.

### 11.6 Penn Discourse Treebank

The Penn Discourse Treebank annotates the relations between neighbouring clauses and sentences such as cause and contrast. Explicit ones are marked with connectives and implicit ones are not. It is the main dataset for teaching models what kinds of links between sentences exist.

### 11.7 Production architecture

A typical setup runs overall coherence on a sample of answers and sends low scoring ones to a pair check. Breaks are logged with position and transition kind. A weekly report shows the most common weak transition and the team fixes that part of the prompt or template.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a pair level debugger for a feature that writes multi paragraph answers.

### 12.2 Step-by-step implementation

1. Take ten answers that scored 2 or lower on overall coherence.
2. Split them into sentences and run the pair checker from section 7 with an LLM judge.
3. Mark the breaks yourself and compare them with the judge's breaks.
4. Group the breaks by transition kind and write the prompt change that would fix the most common one.

### 12.3 Production-ready approach

A production ready approach uses sentence coherence for debugging low scoring answers. It logs break positions and transition kinds and checks each fix on a test set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an off topic sentence in the middle of an explanation and a sentence that starts with it after a topic change. A third is a conclusion that comes before its reason. In RAG answers breaks often appear where text from two different chunks meets.

### 13.2 Debugging techniques

When overall coherence is low run the pair check and read the sentence at each break. Then check what produced that sentence. It may be a template section or a retrieved chunk or a tool result pasted into the answer.

### 13.3 Monitoring

Track the share of answers with at least one break and the most common break position or transition kind per feature.

### 13.4 Logging

Log the answer id and the break positions and the two sentences at each break and the transition kind and the prompt version.

### 13.5 Security

A sentence that suddenly changes topic in a RAG answer can come from instructions hidden in a retrieved document. Breaks that line up with retrieved text are worth checking for prompt injection.

### 13.6 Cost optimization

Run the pair check only on low scoring answers and batch all pairs of one answer into a single judge call.

---

## 14. Summary

### 14.1 Key takeaways

- Sentence Coherence checks the link between each pair of neighbouring sentences.
- It finds the exact break points that an overall coherence score cannot show.
- Local checks can miss global drift so use them together with overall coherence.

### 14.2 Important points to remember

- Give the judge earlier context so references like it and this can be resolved.
- Aggregate breaks by transition kind to find the recurring weak spot.
- The next lesson covers Multi-Step Coherence which checks whether a long chain of reasoning steps stays on course.

### 14.3 Quick revision

Sentence Coherence checks each pair of neighbouring sentences and marks where the flow breaks. It turns a low coherence score into a specific fix. The next lesson covers Multi-Step Coherence which checks whether a long chain of reasoning steps stays on course.

