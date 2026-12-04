# Question Answer Dataset

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/question-answer-dataset

The previous lesson covered the instruction dataset which pairs instructions with desired responses. This lesson covers the question answer dataset. It is a narrower form where every example is a question and its correct answer and sometimes a passage of context the answer must come from.

![A question paired with a direct answer](../images/question-answer-dataset/1785860397533-620636358.png)

*This is exactly what a question answer dataset is: questions paired directly with the correct specific answer a model should learn to give.*

---

## 1. Introduction

### 1.1 What is it?

A question answer (QA) dataset is a set of examples where each example has a question and a correct answer. There are two main kinds. In closed book QA the model must answer from what it already knows. In open book or context grounded QA each example also carries a context passage and the answer must come from that passage. Some context grounded datasets are extractive which means the answer is an exact span copied from the context.

### 1.2 Why does it exist?

Many real tasks are about answering a specific question accurately. A bank support bot answers questions about charges. An HR assistant answers questions about leave policy. A RAG system answers questions from retrieved documents. A QA dataset trains and tests exactly this behaviour and because answers are short it is easy to check whether the model got them right.

### 1.3 Why should you learn it?

QA is one of the most common fine-tuning and evaluation formats. Knowing it well helps you in two ways. You can build training data that teaches a model to answer from context and to say "I do not know" when the context is silent. You can also build evaluation sets with clear right answers which you will use again in the exact match lesson in the evaluation module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A trivia game pairs each question with exactly one correct answer a clean direct structure that is easy to learn from and check. A question answer dataset gives a model this same clean direct structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support system needing to answer specific factual questions about a product benefits from training data structured exactly as question and answer pairs rather than more open-ended instructions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The instruction dataset from the previous lesson is broad and covers writing and classifying and summarising. The QA dataset is a focused case of it. It deserves its own lesson because it brings its own concerns such as grounding answers in context and handling unanswerable questions and scoring answers automatically.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Question | The specific query a model needs to answer |
| Answer | The correct response. Often short such as a number or a name or one sentence |
| Context | An optional passage the answer must be taken from |
| Closed book QA | The model answers from its own knowledge with no context given |
| Open book QA | The model answers from a context passage given with the question |
| Extractive QA | Open book QA where the answer is an exact span of the context |
| Unanswerable question | A question whose answer is not in the context. The correct output is a refusal such as "The context does not contain the answer" |
| Question type | A category such as factual or numeric or multi step reasoning |

### 3.2 Fundamental principles

An instruction dataset covers broad task types while a QA dataset focuses on getting one answer right. Two principles matter most. First fine-tuning teaches behaviour better than it teaches new facts. A model fine-tuned on a few thousand facts may still get them wrong and may even become more willing to make things up. For changing knowledge such as prices or policies the usual pattern is RAG with a QA dataset that teaches the model to answer from the retrieved context. Second every answer must be verified because a wrong answer in training data is learned with full confidence.

![An instruction dataset covering broad varied task types compared with a question answer dataset focused specifically on direct answers](../images/question-answer-dataset/1785860399380-110257728.png)

*This comparison is exactly why question answer datasets are treated as their own distinct format: they specialize in one clean common structure.*

### 3.3 Important components

- Questions covered in this lesson as the specific queries a model needs to handle.
- Direct answers covered here as the concise correct responses expected.
- Question types covered here as the different categories of question a dataset might cover.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the domain knowledge or facts the model needs to answer questions about.
> - Write questions covering that knowledge.
> - Write correct direct answers for each question.
> - Combine them into a question answer dataset for fine-tuning.

### 4.2 Internal processing

Each QA example is turned into a training prompt. For closed book QA the question alone is the prompt. For open book QA a template places the context and the question together with an instruction such as "Answer using only the context". The answer becomes the target the model learns to produce. Unanswerable examples use the same template with a fixed refusal as the target so the model learns that refusing is a valid answer.

![Domain knowledge driving questions written about it correct direct answers written producing a question answer dataset](../images/question-answer-dataset/1785860400926-30723395.png)

*This flow is exactly the standard question answer dataset creation pattern working from real domain knowledge to concrete question and answer pairs.*

### 4.3 Data flow

Typical question types are factual questions with a single short answer and reasoning questions that need a few steps and domain specific questions from your own documents. A healthy dataset also includes paraphrases of the same question and a share of unanswerable questions. For reasoning questions such as maths word problems the answer often includes the working steps followed by the final answer as in the GSM8K dataset.

![Question types including factual questions reasoning questions and domain specific questions](../images/question-answer-dataset/1785860402448-272439524.png)

*These are exactly the kinds of question types a well-rounded question answer dataset should genuinely cover.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Questions form a question answer dataset used to fine-tune a model so it can answer similar questions directly.

![Questions forming a question answer dataset used to fine-tune a model to answer similar questions directly](../images/question-answer-dataset/1785860404075-283823018.png)

*This end-to-end view is exactly how the question answer dataset fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers conversation datasets which capture multi turn dialogue.
- The QA format is a focused variant of the instruction dataset from the previous lesson and can be converted into it directly.
- The exact match lesson in the evaluation module (Module 15) shows how QA answers are scored automatically.
- The fine-tuning vs RAG lesson in Module 1 explains why facts that change belong in retrieval rather than in the weights.

### 5.3 Scalability considerations

A QA dataset must cover the real range of phrasing that users use and not just one neat form of each question. Collect real questions from search logs or support tickets where you can. As the dataset grows deduplicate by a normalised form of the question and keep separate train and test splits so that paraphrases of a test question do not appear in training.

### 5.4 Where it fits in production

In production QA datasets show up in two places. They fine-tune assistants to answer from retrieved context in the right style and length. They also form the regression test set that is run on every new model or prompt before release.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a closed book factual question with a short answer.

```json
{
  "question": "How many days are in a leap year?",
  "answer": "366"
}
```

### 6.2 Intermediate example

An intermediate dataset mixes context grounded questions with unanswerable ones. The second example teaches the model to refuse when the context is silent.

```json
{"question":"When was the Reserve Bank of India set up?","context":"The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.","answer":"1 April 1935"}
{"question":"Who is the current RBI governor?","context":"The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.","answer":"The context does not contain the answer."}
{"question":"A train covers 180 km in 3 hours. What is its average speed?","context":"","answer":"Speed is distance divided by time. 180 / 3 = 60. The answer is 60 km/h."}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An insurance company builds a policy assistant on top of RAG. It takes a few thousand real customer questions from support tickets and pairs each one with the retrieved policy passage and an answer checked by a claims expert. About one in ten examples is a question the passage cannot answer with a polite refusal as the target. The same set minus a held out split trains the model and the held out split scores every release.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below builds a small QA dataset. It removes duplicate questions after normalising them and rejects any context grounded example whose answer does not appear in its context. It converts an example into the instruction format from the previous lesson and shows a normalised exact match check of the kind used for scoring.

```python
import re
import string

def normalise(text):
    text = text.lower()
    text = "".join(ch for ch in text if ch not in string.punctuation)
    text = re.sub(r"\b(a|an|the)\b", " ", text)
    return " ".join(text.split())

def exact_match(prediction, answer):
    return normalise(prediction) == normalise(answer)

NO_ANSWER = "The context does not contain the answer."

raw = [
    {"question": "How many days are in a leap year?", "context": "", "answer": "366"},
    {"question": "When was the Reserve Bank of India set up?",
     "context": "The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.",
     "answer": "1 April 1935"},
    {"question": "Who is the current RBI governor?",
     "context": "The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.",
     "answer": NO_ANSWER},
    {"question": "When was the RBI set up?",
     "context": "The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.",
     "answer": "1 January 1935"},
    {"question": "how many days are in a leap year", "context": "", "answer": "366"},
]

def check(ex):
    if ex["context"] and ex["answer"] != NO_ANSWER and ex["answer"] not in ex["context"]:
        return "answer not found in context"
    return None

def build_qa_dataset(rows):
    seen, kept, rejected = set(), [], []
    for ex in rows:
        key = normalise(ex["question"]) + "|" + normalise(ex["context"])
        if key in seen:
            rejected.append((ex["question"], "duplicate question"))
            continue
        problem = check(ex)
        if problem:
            rejected.append((ex["question"], problem))
            continue
        seen.add(key)
        kept.append(ex)
    return kept, rejected

def to_instruction(ex):
    if ex["context"]:
        return {"instruction": "Answer the question using only the context. If the context does not contain the answer say so.",
                "input": f"Context: {ex['context']}\nQuestion: {ex['question']}",
                "output": ex["answer"]}
    return {"instruction": ex["question"], "input": "", "output": ex["answer"]}

dataset, rejected = build_qa_dataset(raw)
print("kept:", len(dataset))
for question, reason in rejected:
    print("rejected:", question, "->", reason)
print(to_instruction(dataset[1]))
print(exact_match("The 366.", "366"), exact_match("365", "366"))
```

```text
kept: 3
rejected: When was the RBI set up? -> answer not found in context
rejected: how many days are in a leap year -> duplicate question
{'instruction': 'Answer the question using only the context. If the context does not contain the answer say so.', 'input': 'Context: The Reserve Bank of India was established on 1 April 1935 under the RBI Act of 1934.\nQuestion: When was the Reserve Bank of India set up?', 'output': '1 April 1935'}
True False
```

### 7.2 Code explanation

- normalise lowercases the text and removes punctuation and the articles a and an and the. This is the same normalisation used by the SQuAD scoring script.
- check rejects a context grounded answer that is not found in its context. The wrong date 1 January 1935 is caught this way.
- build_qa_dataset skips a question whose normalised form and context were already seen. The lowercase leap year question is a duplicate of the first one.
- to_instruction turns a QA example into instruction plus input plus output so the same training tools can read it.
- exact_match returns True for "The 366." against "366" because normalisation removes the article and the full stop.

### 7.3 Best coding practices

- Keep answers concise and in the exact style you want the model to produce.
- Cover several phrasings of each question and keep paraphrases of test questions out of training.
- Include unanswerable questions in context grounded datasets so the model learns to refuse.
- Verify answers automatically where you can and by a domain expert where you cannot.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face datasets loads public QA sets such as SQuAD and SQuAD 2.0 (with unanswerable questions) and Natural Questions and TriviaQA and GSM8K for maths reasoning.
- Distilabel and similar tools generate question and answer pairs from your own documents with a stronger model.
- Ragas includes test set generation that creates QA pairs from a document collection for RAG evaluation.

### 8.2 Frameworks

Training frameworks such as Hugging Face TRL and Axolotl read QA data once it is converted to instruction or chat format. Evaluation tools such as the Hugging Face evaluate library provide the SQuAD metric which reports exact match and F1 on QA answers.

### 8.3 Tools

Simple scripts catch most answer errors. Check that extractive answers appear in the context and that numeric answers parse as numbers. For larger sets a second model can flag answers that look unsupported and a human reviews only the flagged ones.

### 8.4 When to use each

Use a QA dataset when the task is answering direct questions accurately. Use the broader instruction dataset when the model must also write and transform text. Use a conversation dataset when follow up questions depend on earlier turns.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Question answer datasets are simple clean and easy to evaluate.
- They directly teach a model the specific skill of answering questions accurately.

### 9.2 Drawbacks

- This format suits open ended or creative tasks poorly.
- Answers that are too rigid can leave a model unable to phrase responses naturally.
- Fine-tuning on QA pairs is a weak way to add new facts. The model can still get them wrong and facts go stale.

### 9.3 Trade-offs

Question answer datasets trade broader flexibility for a clean focused easy to evaluate training format.

### 9.4 Common mistakes

- Writing answers so rigidly that the model cannot handle slightly different phrasing.
- Not verifying that dataset answers are actually correct before training on them.
- Leaving out unanswerable questions so the model always invents an answer.
- Letting paraphrases of test questions leak into the training split.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice verifies answer correctness before a QA pair enters training data and keeps a fixed held out QA set for regression testing.

### 10.2 Optimization techniques

Cover multiple phrasings of the same question to help the model generalise. For reasoning questions include the working steps in the answer because short final answers alone teach the model to guess.

### 10.3 Performance recommendations

Balance question types across factual and reasoning and domain specific categories. In context grounded data keep a steady share of unanswerable questions so refusals are learned but do not take over.

---

## 11. Real Company Usage

### 11.1 Google

Google released Natural Questions in 2019. It pairs real anonymised Google search queries with answers marked by annotators in Wikipedia pages and is widely used to train and test QA models.

### 11.2 OpenAI

OpenAI released GSM8K in 2021. It is a dataset of about 8,500 grade school maths word problems where each answer includes the step by step working and the final number.

### 11.3 Meta

Meta AI (then Facebook AI Research) built the retrieval augmented generation (RAG) approach in 2020 and tested it on open domain QA datasets such as Natural Questions and TriviaQA.

### 11.4 Stanford

Stanford released SQuAD in 2016 with more than 100,000 questions on Wikipedia passages where each answer is a span of the passage. SQuAD 2.0 added over 50,000 unanswerable questions so models had to learn when not to answer.

### 11.5 University of Washington

Researchers at the University of Washington released TriviaQA in 2017. It pairs trivia questions with evidence documents and is a standard closed book and open book QA benchmark.

### 11.6 Microsoft

Microsoft released MS MARCO in 2016 built from real anonymised Bing search queries with human written answers. It became a standard dataset for passage ranking and QA.

### 11.7 Production architecture

A typical production system collects real user questions and pairs them with retrieved context and verified answers. It stores them with version and source. It uses one split for fine-tuning and keeps another as a regression test set scored with exact match or F1.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small context grounded QA dataset of at least 30 examples from a document you know well such as a college handbook or a product FAQ. Include factual and reasoning and unanswerable questions.

### 12.2 Step-by-step implementation

1. Pick a document and split it into short passages.
2. Write two or three questions per passage with the answer copied from the passage.
3. Add a few reasoning questions with the working steps in the answer.
4. Add unanswerable questions for some passages with the fixed refusal as the answer.
5. Run the checks from section 7 and convert the result to instruction format JSONL.

### 12.3 Production-ready approach

A production ready approach verifies every answer and stores the source passage for each one. It deduplicates paraphrases across splits and keeps a held out test set that is scored with exact match on every release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a wrong answer slipping into the dataset and teaching the model something false. Others are answers that no longer match an updated source document and a missing share of unanswerable examples that makes the model guess.

### 13.2 Debugging techniques

When a model gives a wrong answer confidently search the training data for that question and its paraphrases. Check whether the data held the same wrong answer or whether the context passage given at inference was different from training.

### 13.3 Monitoring

Track answer accuracy on a held-out set of questions watching for systematic errors.

### 13.4 Logging

Log which specific question types a model tends to get wrong informing future dataset improvements.

### 13.5 Security

Review questions and answers for any sensitive information before they enter the training dataset.

### 13.6 Cost optimization

Verifying answers upfront is far cheaper than discovering and fixing systematic errors after deployment.

---

## 14. Summary

### 14.1 Key takeaways

- A question answer dataset pairs questions with correct direct answers.
- It is a focused common variant of the broader instruction dataset format.
- Verifying answer correctness is essential before training on this data.

### 14.2 Important points to remember

- Always verify answer correctness before training.
- Cover a genuine range of question phrasing and types.
- The next lesson covers conversation datasets capturing multi-turn dialogue.

### 14.3 Quick revision

A question answer dataset pairs verified questions with correct direct answers a focused and common fine-tuning format. The next lesson covers conversation datasets capturing multi-turn dialogue.

