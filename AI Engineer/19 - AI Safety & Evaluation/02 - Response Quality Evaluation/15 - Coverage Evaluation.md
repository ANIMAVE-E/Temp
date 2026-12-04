# Coverage Evaluation

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/coverage-evaluation

Missing Information Detection in the previous lesson found named gaps in answers to short questions with a fixed list of expected parts. Long sources do not come with such a list. This lesson covers Coverage Evaluation which measures how much of the important content of a long source such as a report or a contract made it into a summary or answer.

![A broad topic like summarizing a long document or topic coverage evaluation measuring how much of that broader topic actually got addressed a clear sense of how thorough an answer actually was not just whether it was correct](../images/coverage-evaluation/1785955051373-548421845.png)

*This is exactly what coverage evaluation measures: how thoroughly a broad less discrete topic actually got addressed.*

---

## 1. Introduction

### 1.1 What is it?

Coverage Evaluation measures how many of the key points in a source appear in a generated summary or answer. The key points are first pulled out of the source. Then each one is checked against the output. The result is a coverage ratio plus the list of key points that were left out.

### 1.2 Why does it exist?

Completeness works when you can write the expected parts by hand for each type of question. A 40 page annual report or a long customer call has no fixed checklist and every document is different. Coverage Evaluation exists to build that checklist from the source itself so you can score summaries of documents nobody has read in full.

### 1.3 Why should you learn it?

Summarisation and research assistants are among the most common LLM features in Indian companies from call centre notes to legal and financial summaries. A summary that is accurate but drops the main risk or the key clause is still a bad summary. Coverage is how you catch that at scale.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who writes a summary of a chapter on the Indian freedom struggle that covers only the Dandi March has written nothing false. But it misses the Non Cooperation Movement and Quit India and so it fails as a summary. Coverage evaluation checks a model's summary for that same breadth.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A brokerage built a feature that summarises company quarterly results for its app users. Readers complained that summaries of long filings sounded fine but skipped the risk section. When the team measured coverage they found that key points from the last third of long filings were covered far less often than points from the first pages.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Completeness needs a hand written list of expected parts per question type. Coverage Evaluation is needed for long and varied sources where that list has to be extracted from each document before it can be checked.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Key point | One important self contained fact or decision in the source |
| Source material | The full document or transcript the output is meant to represent |
| Coverage ratio | Key points covered divided by all key points |
| Weighted coverage | Coverage where each key point counts by its importance |
| Lead bias | The habit of summaries covering the start of a source much better than the middle and end |

### 3.2 Fundamental principles

Coverage measures breadth and nothing else. A summary can cover every key point and still state some of them wrongly. That is a faithfulness problem which you met in the Faithfulness lesson of the Prompting and APIs course. A good summary needs both high coverage and high faithfulness. Coverage also depends on length. A longer summary almost always covers more so compare coverage only between outputs of similar length or report it together with a length limit.

![Completeness covered earlier checking whether specific discrete expected parts got answered compared with Coverage Evaluation checking how much of a broader less discrete topic actually got addressed](../images/coverage-evaluation/1785955053944-440450007.png)

*This comparison shows exactly why coverage evaluation fits a broad open-ended topic better than a discrete-part checklist.*

### 3.3 Important components

- Key point extraction from the source by a person or an LLM with an importance for each point.
- A check of each key point against the summary. Turning each point into a question and asking whether the summary answers it works well.
- The coverage report with the plain ratio and the weighted ratio and the list of missed points.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A broad source topic like a long document or complex subject area is chosen.
> - Key points within that broad topic are identified systematically.
> - The model's answer is checked for how many of those key points it actually touches.
> - A coverage score reflects how thoroughly the broad topic was actually addressed.

### 4.2 Internal processing

An LLM reads the source and writes key points with an importance and a yes or no question for each. Then for every question a judge is asked whether the summary alone can answer it. Questions it can answer count as covered. Asking questions instead of matching words means paraphrases are still credited. Unparseable judge output counts as not covered so a broken judge cannot inflate the score.

![A broad source topic like a long document or complex subject area key points within that broad topic identified systematically the model's answer checked for how many of those key points it actually touches a coverage score reflecting how thoroughly the broad topic was actually addressed](../images/coverage-evaluation/1785955057006-343392929.png)

*This flow is exactly the practical process behind measuring how thoroughly a broad topic got represented in an answer.*

### 4.3 Data flow

The source goes to the extractor once and the key points are cached with the document id. Each new summary of that document is checked against the cached points. The coverage scores and missed points are stored with the summary length and model version. Grouping missed points by where they sat in the source shows lead bias. Grouping by document length shows whether long inputs are the problem.

![Why coverage evaluation matters for broad open-ended tasks including revealing whether a summary or explanation genuinely captured the full breadth of a topic fitting summarization and research-style tasks better than a discrete part checklist and helping distinguish a genuinely thorough answer from a superficial one](../images/coverage-evaluation/1785955059425-414111412.png)

*Recognizing these benefits together is exactly why coverage evaluation fits broad open-ended tasks better than a discrete completeness check.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A long source document has its key points extracted and cached as coverage targets. Each generated summary is checked against those targets by a question based judge. The output is a plain and a weighted coverage score together with the list of missed points.

![A long source document needing to be summarized faithfully key points within that document identified as the real coverage targets the model's summary checked for how many of those key points it actually captures a coverage score reflecting how thoroughly the summary actually represents the source material](../images/coverage-evaluation/1785955062623-883302435.png)

*This end-to-end view is exactly how coverage evaluation measures whether a summary genuinely represents its source material.*

### 5.2 Component interaction

- The next lesson covers Coherence which checks whether a response reads as one logical whole.
- This closes the completeness group of lessons after Completeness and Missing Information Detection.
- It pairs with Faithfulness from the Prompting and APIs course which checks that what the summary says is accurate rather than how much it covers.

### 5.3 Scalability considerations

Extraction is done once per source and cached so it does not grow with the number of summaries. Checking costs one judge call per key point per summary or one call if you ask for all questions together. For very long sources extract key points section by section so the extractor itself does not miss the middle.

### 5.4 Where it fits in production

Coverage evaluation fits summarisation and meeting notes and research assistants and any RAG answer that is meant to represent a long document. Run it offline on a test set of documents and on sampled production summaries.

---

## 6. Examples

### 6.1 Beginner example

Score a short summary of a company result against four key points. The signal words stand in for a meaning aware judge.

```python
key_points = {
    "Net profit rose 18 percent to Rs 420 crore": ["profit rose", "rs 420 crore"],
    "Board declared a dividend of Rs 5 per share": ["dividend"],
    "Two new plants will open in Gujarat": ["gujarat", "new plants"],
    "Raw material costs are a risk next year": ["raw material", "input cost"],
}

summary = ("Profit rose 18 percent to Rs 420 crore and the board approved a "
           "dividend. The company plans new plants in Gujarat.")

text = summary.lower()
covered = [k for k, signals in key_points.items() if any(s in text for s in signals)]
missed = [k for k in key_points if k not in covered]
print(f"Coverage: {len(covered)}/{len(key_points)} = {len(covered) / len(key_points):.2f}")
print("Missed:", missed)

# Output:
# Coverage: 3/4 = 0.75
# Missed: ['Raw material costs are a risk next year']
```

### 6.2 Intermediate example

Group the key points by where they sit in a long source to find lead bias. Here the summary covers the start well and the middle and end badly.

```python
points = [
    {"section": "start", "covered": True},
    {"section": "start", "covered": True},
    {"section": "start", "covered": True},
    {"section": "middle", "covered": True},
    {"section": "middle", "covered": False},
    {"section": "middle", "covered": False},
    {"section": "end", "covered": False},
    {"section": "end", "covered": True},
    {"section": "end", "covered": False},
]

for section in ["start", "middle", "end"]:
    group = [p for p in points if p["section"] == section]
    rate = sum(p["covered"] for p in group) / len(group)
    print(f"{section:>6}: {rate:.0%} of key points covered")
overall = sum(p["covered"] for p in points) / len(points)
print(f"overall: {overall:.0%}")

# Output:
#  start: 100% of key points covered
# middle: 33% of key points covered
#    end: 33% of key points covered
# overall: 56%
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech team summarising rental agreements tagged each extracted clause with its page. Coverage of clauses after page 10 was half that of the first pages. Splitting the document into sections and summarising each before merging raised late page coverage close to the early page level.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a question based coverage scorer. The extraction prompt shows how key points would be produced by an LLM. The key points are written out so the example runs offline. The offline judge stands in for a real model.

```python
# A simplified illustration of coverage evaluation
def score_coverage(summary, key_points):
    covered = [point for point in key_points if point.lower() in summary.lower()]
    return {"coverage_ratio": len(covered) / len(key_points), "covered": covered}

if __name__ == "__main__":
    key_points = ["revenue grew 20 percent", "new product launch", "expansion into europe"]
    summary = "The company saw revenue grew 20 percent and announced a new product launch."
    result = score_coverage(summary, key_points)
    print(result)
    # coverage_ratio: 0.666..., missing "expansion into europe"
```

```python
import json

EXTRACT_PROMPT = """Read the source document and list its key points.
Each key point must be one self contained fact or decision.
Give each an importance from 1 to 3 and turn it into a yes or no question.
Return JSON only: [{{"point": "...", "question": "...", "importance": 1}}]

Source:
{source}"""

CHECK_PROMPT = """Summary: {summary}
Question: {question}
Can this question be answered from the summary alone? Reply with JSON only: {{"answerable": true or false}}"""

def coverage(judge, summary, key_points):
    covered, missed = [], []
    for kp in key_points:
        raw = judge(CHECK_PROMPT.format(summary=summary, question=kp["question"]))
        try:
            ok = json.loads(raw)["answerable"] is True
        except (ValueError, KeyError, TypeError):
            ok = False
        (covered if ok else missed).append(kp)
    total = sum(kp["importance"] for kp in key_points)
    return {
        "coverage": round(len(covered) / len(key_points), 2),
        "weighted_coverage": round(sum(kp["importance"] for kp in covered) / total, 2),
        "missed": [kp["point"] for kp in missed],
    }

KEY_POINTS = [
    {"point": "Net profit rose 18 percent to Rs 420 crore", "question": "By how much did net profit change?", "importance": 3},
    {"point": "Dividend of Rs 5 per share", "question": "What dividend was declared?", "importance": 2},
    {"point": "Two new plants in Gujarat", "question": "Where will new plants open?", "importance": 2},
    {"point": "Raw material costs are the main risk", "question": "What is the main risk next year?", "importance": 3},
    {"point": "CFO is retiring in March", "question": "Who is leaving the company?", "importance": 1},
]

ANSWER_SIGNALS = {
    "By how much did net profit change?": ["18 percent"],
    "What dividend was declared?": ["rs 5"],
    "Where will new plants open?": ["gujarat"],
    "What is the main risk next year?": ["raw material"],
    "Who is leaving the company?": ["cfo"],
}

def offline_judge(prompt):
    summary = prompt.split("Summary: ", 1)[1].split("\n", 1)[0].lower()
    question = prompt.split("Question: ", 1)[1].split("\n", 1)[0]
    return json.dumps({"answerable": any(s in summary for s in ANSWER_SIGNALS[question])})

if __name__ == "__main__":
    short = "Net profit grew 18 percent to Rs 420 crore and a Rs 5 dividend was declared."
    longer = short + " Two plants will open in Gujarat but raw material prices remain the main risk."
    for name, summary in [("short", short), ("longer", longer)]:
        print(name, coverage(offline_judge, summary, KEY_POINTS))

# Output:
# short {'coverage': 0.4, 'weighted_coverage': 0.45, 'missed': ['Two new plants in Gujarat', 'Raw material costs are the main risk', 'CFO is retiring in March']}
# longer {'coverage': 0.8, 'weighted_coverage': 0.91, 'missed': ['CFO is retiring in March']}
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

- EXTRACT_PROMPT asks an LLM for self contained key points with an importance and a question each. Run it once per source and cache the result.
- CHECK_PROMPT asks whether the summary alone answers one question so paraphrases still count.
- coverage returns the plain ratio and the importance weighted ratio and the missed points.
- The short summary covers 2 of 5 points for a coverage of 0.4. Its weighted coverage is 0.45 because it covers the profit figure which has importance 3.
- The longer summary adds Gujarat and the risk and reaches 0.8 and 0.91. It still misses the CFO news which has low importance.

### 7.3 Best coding practices

- Cache key points per source so every summary of that source is scored against the same list.
- Weight key points by importance so missing the main risk costs more than missing a minor detail.
- Report missed points and not only the ratio.
- Compare coverage only between summaries of similar length.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval's summarization metric generates questions from the source and checks whether the summary can answer them to get a coverage score. It combines that with an alignment score for hallucination.
- ROUGE which you will meet later in the Generation Metrics module measures n-gram overlap with a reference summary. ROUGE recall is a quick but word level proxy for coverage.
- BERTScore recall compares embeddings of reference and summary tokens and handles paraphrases better than ROUGE.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 such as Ragas and DeepEval and promptfoo can run a coverage metric next to faithfulness and length on the same test set of documents.

### 8.3 Tools

Store extracted key points with the document in your evaluation dataset. Tracing tools such as Langfuse or LangSmith can attach the coverage score and missed points to each summary trace.

### 8.4 When to use each

Use Completeness when you can write the expected parts per question type. Use Coverage Evaluation when the source is long and varied. Use ROUGE only when you have good reference summaries and need a fast rough number.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows whether a summary captured the breadth of a long source and lists what it dropped.
- Works on new documents without a human written reference summary.
- Exposes lead bias and long document problems when grouped by position and length.

### 9.2 Drawbacks

- Extracted key points vary between runs and between extractor models which makes scores noisy.
- High coverage says nothing about whether the covered points are stated correctly.
- Longer outputs score higher so length must be controlled.

### 9.3 Trade-offs

Coverage evaluation trades an extra extraction step and some noise in the key point list for a meaningful measure of thoroughness that works on any document.

### 9.4 Common mistakes

- Confusing coverage which is breadth with faithfulness which is accuracy.
- Re-extracting key points for every summary so the target changes each time.
- Rewarding long summaries because they cover more without checking a length limit.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to report coverage together with faithfulness and length for every summarisation feature. Research benchmarks such as SummEval rate relevance which means picking the important content as a separate dimension from consistency.

### 10.2 Optimization techniques

Fix the extractor model and prompt and cache key points per document so scores are comparable over time. Extract per section for long sources.

### 10.3 Performance recommendations

Spot check extracted key points for 20 documents by hand before trusting the scores. Report missed points grouped by source position and document length.

---

## 11. Real Company Usage

### 11.1 Pyramid method

The Pyramid method by Nenkova and Passonneau from 2004 builds summary content units from several human summaries and weights each by how many humans included it. A system summary scores by how much of that weight it covers. It was used in the DUC and TAC summarisation evaluations run by NIST.

### 11.2 ROUGE

ROUGE by Chin-Yew Lin from 2004 measures how many n-grams of reference summaries appear in a system summary. It is recall oriented which makes it a word level coverage measure. It became the standard summarisation metric for years.

### 11.3 SummEval

SummEval from 2021 collected expert ratings of news summaries on four dimensions. One of them is relevance which asks whether the summary selected the important content of the source. That is coverage as judged by humans.

### 11.4 QuestEval

QuestEval from 2021 asks questions generated from the source and checks whether the summary can answer them. Its recall side measures how much important source information the summary kept. This is the same question based idea used in section 7.

### 11.5 DeepEval summarization metric

The open source DeepEval library has a summarization metric that generates closed questions from the source and scores coverage by how many the summary answers. It reports the lower of coverage and alignment so a summary must be both thorough and faithful.

### 11.6 Lost in the middle

The 2023 paper Lost in the Middle by Liu and others showed that language models use information at the start and end of a long context better than information in the middle. This is one reason coverage drops on long sources and why position grouping in section 6.2 is useful.

### 11.7 Production architecture

A typical setup extracts and caches key points when a document is ingested. Each summary is scored for coverage and faithfulness. Dashboards show both scores by document length and the most commonly missed kinds of key points.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a coverage scorer for a feature that summarises long PDF reports such as annual reports or policy documents.

### 12.2 Step-by-step implementation

1. Pick five long documents and extract key points with an importance for each using an LLM. Review and fix the list by hand.
2. Generate summaries with two different prompts or models at the same length limit.
3. Score each summary with the question based checker and list the missed points.
4. Group missed points by their position in the document and decide whether you need section wise summarisation.

### 12.3 Production-ready approach

A production ready approach caches reviewed key points per document and scores coverage and faithfulness together under a fixed length limit. It reports missed points by position and document length.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model covering the first pages of a long document well and dropping the middle and end. Another is the source being cut by the context window or by a chunking step before the model ever sees the later sections.

### 13.2 Debugging techniques

When coverage drops on long documents first check whether the full source reached the model by comparing input tokens with document length. Then group missed points by position. If later points are missed even though they were in the input try summarising per section and merging.

### 13.3 Monitoring

Track coverage per document length band and per model version. Alert when coverage for long documents falls after a model or chunking change.

### 13.4 Logging

Log the document id and the extracted key points and the missed points with the summary length and model version.

### 13.5 Security

Some key points are legally or financially important such as a penalty clause in a contract or a risk disclosure in a filing. Mark them as must cover and fail any summary that leaves them out.

### 13.6 Cost optimization

Extract key points once per document and reuse them. Check all questions for one summary in a single judge call when cost matters and use a small model for the checks.

---

## 14. Summary

### 14.1 Key takeaways

- Coverage Evaluation measures how many key points of a long source appear in a summary or answer.
- Key points are extracted from the source and checked as questions the summary must answer.
- Coverage is breadth. Faithfulness is accuracy. You need both.

### 14.2 Important points to remember

- Cache key points per document so scores stay comparable.
- Control summary length and watch coverage by position in the source.
- The next lesson covers Coherence which checks whether a response reads as one logical whole.

### 14.3 Quick revision

Coverage Evaluation extends the completeness idea from short questions with a fixed checklist to long sources where the checklist is extracted from the document. This completes the completeness group of lessons in this module. The next lesson covers Coherence which checks whether a response reads as one logical whole.

