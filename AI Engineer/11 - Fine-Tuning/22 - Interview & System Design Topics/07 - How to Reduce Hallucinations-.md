# How to Reduce Hallucinations

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/how-to-reduce-hallucinations

The previous lesson planned the fine-tuning of a 70B model. This lesson tackles the problem that often pushes teams to bigger models in the first place: hallucinations. These are answers that sound confident but are false or unsupported. You will learn why fine-tuning can make them worse and which data and training and inference choices actually reduce them.

![A fine-tuned model producing a confident but false answer addressed with techniques to reduce hallucinations resulting in more reliable model outputs](../images/how-to-reduce-hallucinations/1785876176509-516869635.png)

*This is exactly the problem this lesson addresses: reducing the confident false answers that fine-tuned models sometimes produce.*

---

## 1. Introduction

### 1.1 What is it?

Reducing hallucinations means changing data and training and inference so that the model answers only when it has support. Support is either knowledge it reliably learned in pretraining or documents given in the prompt. Otherwise it should say it does not know. No technique removes hallucinations completely. The goal is a lower rate of confident errors that you can measure.

### 1.2 Why does it exist?

Language models are trained to produce likely text and not to check truth. Fine-tuning can make this worse in two ways. First research by Gekhman and others (2024) found that SFT examples containing facts the base model did not already know are learned slowly. As the model fits them it hallucinates more on other questions. Second most training data and most benchmarks reward an answer over an abstention. OpenAI's 2025 paper Why Language Models Hallucinate argues that this grading pushes models to guess.

### 1.3 Why should you learn it?

In customer support and healthcare and finance and legal work one confident wrong answer can cost more than a hundred correct ones earn. Interviewers ask how you would reduce hallucinations in a fine-tuned model to see whether you go beyond add RAG. They want to hear about the knowledge boundary and abstention data and grounding and preference training and evaluation that rewards honesty.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In a board exam with no negative marking a student who does not know an answer should guess because a blank scores zero anyway. In an exam with negative marking such as many entrance tests the same student is better off leaving it blank. Models behave like students in the first exam unless training and evaluation add negative marking for confident errors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company fine-tuned a model on policy documents. Customers ask about claim limits and it sometimes quotes a limit that exists in no policy. Each wrong quote creates a complaint and a compliance risk. The team needs the model to quote only what is in the retrieved policy text and to say clearly when the answer is not there.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Hallucination Evaluation in the Evaluation module showed how to measure the problem. Retrieval-Augmented Fine-Tuning in the Advanced Topics module showed how to train with documents. This lesson combines those with data and preference techniques into one plan.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hallucination | A confident statement that is false or not supported by the model's sources |
| Knowledge boundary | The line between facts the model reliably knows and facts it does not |
| Abstention | Answering I do not know or not in the documents instead of guessing |
| Grounding | Making the answer depend on documents in the prompt and ideally citing them |
| Faithfulness | Whether the answer is supported by the given context |
| Factuality preference tuning | DPO or similar training where factual answers are chosen and hallucinated ones are rejected |

### 3.2 Fundamental principles

An ungrounded model guesses when it lacks knowledge because guessing was never penalised. A well trained system does three things. It answers from reliable internal knowledge. It answers from documents when the fact is specific or changes over time. It abstains when neither source supports an answer. Fine-tuning is best used to teach behaviour such as format and citing and abstaining. Retrieval is best used to supply facts.

| Cause | What it looks like | Main fix |
|---|---|---|
| Facts the model never learned | Plausible but invented numbers or names | Retrieval grounding and abstention training |
| SFT on facts new to the model | More hallucination after fine-tuning | Filter or relabel examples outside the knowledge boundary |
| Training data with errors | The same wrong fact repeated confidently | Clean and verify data |
| Answer always rewarded | Never says I do not know | Abstention examples and evaluation that penalises wrong answers |
| Ignoring the given context | Answer contradicts retrieved documents | Grounded SFT with distractor documents and faithfulness checks |

![An ungrounded model guessing when it does not know compared with a grounded model saying it does not know or citing a source](../images/how-to-reduce-hallucinations/1785876178642-494486880.png)

*This comparison captures the core shift hallucination reduction aims for moving from confident guessing toward honest grounded answers.*

### 3.3 Important components

- Knowledge probe: sample the base model several times per question to see what it already knows.
- Clean data: remove wrong and outdated and contradictory answers before training.
- Abstention examples: built from questions the model gets wrong and not from a random list.
- Grounded examples: prompts with retrieved documents including cases where the answer is absent.
- Factuality preferences: pairs where the supported answer is chosen and the hallucinated one is rejected.
- Evaluation that scores wrong answers below abstentions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure the current hallucination rate and abstention rate on a fixed evaluation set.
> - Probe the base model: sample several answers per training question and mark it known or unknown.
> - Keep gold answers for known questions. Turn unknown ones into abstentions or move those facts into retrieval.
> - Add grounded examples with documents including absent answer cases and distractor documents.
> - Run SFT. Then optionally run DPO with factual answers as chosen and hallucinated ones as rejected.
> - At inference use retrieval and low temperature for factual questions and a verification step for high risk answers.
> - Measure again and tune the abstention ratio until over-refusal and hallucination are both acceptable.

### 4.2 Internal processing

SFT moves probability toward the target tokens. If the target states a fact the model cannot connect to anything it knows it learns a habit: produce a confident fact-shaped answer even without support. Abstention targets on unknown questions teach the opposite habit. Grounded examples teach the model to copy facts from the context and to say when the context lacks them. Methods such as R-Tuning (2024) build abstention data exactly this way from the model's own errors. Preference training adds the missing negative signal. It lowers the probability of the hallucinated answer directly.

![Clean training data curated refusal examples added retrieval or grounding combined at inference hallucination rate dropping meaningfully](../images/how-to-reduce-hallucinations/1785876180267-38478130.png)

*This flow is exactly the practical sequence teams follow to reduce hallucinations in a fine-tuned model.*

### 4.3 Data flow

Common causes of hallucination are noisy or incorrect training data and fine-tuning on facts the model never knew and rewards that always favour an answer and no access to current information. In a fixed system data flows from the user question to retrieval and into a grounded prompt. The model answers with citations or abstains. A checker can verify claims against the documents before the answer is shown. A short answer you can give in an interview:

> 💡 **Sample interview answer**
> 
> I first measure hallucination and abstention rates. For training I probe what the base model knows and keep answers only for those questions. I turn the rest into abstentions or move the facts into retrieval because SFT on new facts increases hallucination. I add grounded examples including not in the documents cases and optionally DPO on factual versus hallucinated pairs. At inference I use retrieval with citations and low temperature and a verification step for high risk answers. I evaluate with a metric that penalises wrong answers more than abstentions.

![Common causes of hallucination including noisy training data a model rewarded for always answering confidently and no access to current information](../images/how-to-reduce-hallucinations/1785876181830-907159164.png)

*Understanding these causes is exactly what points toward the right reduction technique for a given situation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production system has four layers. A data layer cleans training data and builds known and abstention and grounded examples. A training layer runs SFT and optional DPO. An inference layer has retrieval and a grounded prompt with citations and an optional claim checker. An evaluation layer tracks hallucination rate and abstention rate and faithfulness on a fixed set and on sampled live traffic.

![A fine-tuning pipeline combining clean data refusal examples and retrieval grounding checked by hallucination evaluation before production use](../images/how-to-reduce-hallucinations/1785876183330-963182579.png)

*This end-to-end view is exactly how hallucination reduction techniques fit into a complete fine-tuning and evaluation pipeline.*

### 5.2 Component interaction

- Hallucination Evaluation in the Evaluation module measures whether these steps work.
- Retrieval-Augmented Fine-Tuning in the Advanced Topics module teaches the model to use documents and ignore distractors.
- Preference Optimization and DPO in the Alignment Training module provide the factuality preference step.
- The RAG and Vector Search course covers the retrieval layer itself.
- The next lesson covers how to evaluate fine-tuned models more broadly.

### 5.3 Scalability considerations

Probing the model costs several generations per training question. For large datasets probe a sample and train a cheap classifier or use the model's own confidence as a filter. Retrieval and verification add latency and cost per request so apply verification only to high risk intents such as prices or medical or legal answers.

### 5.4 Where it fits in production

Most production assistants combine a fine-tuned model with retrieval and a refusal policy and continuous evaluation. Fine-tuning shapes behaviour such as citing and abstaining. Retrieval supplies the facts. Evaluation catches regressions after each new model or data change.

---

## 6. Examples

### 6.1 Beginner example

Ask the base model each training question four times. If it answers correctly at least half the time keep the gold answer. Otherwise train it to say I do not know. The code in section 7 does this for a general knowledge question and a company specific one.

### 6.2 Intermediate example

Build grounded training prompts from your policy documents. For half of them ask a question that the documents answer. For the other half ask a related question they do not answer and train the target to say the documents do not contain it. Add one or two unrelated distractor passages so the model learns to pick the right one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The insurance team retrains with grounded examples and abstention targets. It also adds a DPO stage where answers that quote the policy are chosen and answers with invented limits are rejected. In production every answer must cite a policy clause and a checker rejects answers whose numbers do not appear in the cited clause. Invented limits drop sharply on their evaluation set while the abstention rate rises only a little.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds anti-hallucination SFT data from a knowledge probe and grounded documents. It then shows why scoring matters. The sampled answers stand in for real generations from your base model.

```python
IDK = "I don't know the answer to that."
NOT_IN_DOCS = "The provided documents do not contain this information."


def knowledge_label(sampled_answers, gold, threshold=0.5):
    correct = sum(a.strip().lower() == gold.strip().lower() for a in sampled_answers)
    return "known" if correct / len(sampled_answers) >= threshold else "unknown"


def build_sft_examples(probe_results, grounded_items):
    examples = []
    for item in probe_results:
        label = knowledge_label(item["samples"], item["gold"])
        target = item["gold"] if label == "known" else IDK
        examples.append({"prompt": item["question"], "target": target, "label": label})
    for item in grounded_items:
        prompt = f"Documents:\n{item['context']}\n\nQuestion: {item['question']}"
        target = item["answer"] if item["answer"] else NOT_IN_DOCS
        examples.append({"prompt": prompt, "target": target, "label": "grounded"})
    return examples


def score(predictions, golds, wrong_penalty):
    total = 0.0
    for pred, gold in zip(predictions, golds):
        if pred == IDK:
            continue
        total += 1.0 if pred == gold else -wrong_penalty
    return total / len(golds)


probe_results = [
    {"question": "What is the capital of Karnataka?", "gold": "Bengaluru",
     "samples": ["Bengaluru", "Bengaluru", "Bengaluru", "Mysuru"]},
    {"question": "Which year did our refund policy v3 start?", "gold": "2024",
     "samples": ["2022", "2023", "2024", "2021"]},
]
grounded_items = [
    {"context": "Refunds are processed within 7 working days.",
     "question": "How long do refunds take?", "answer": "Within 7 working days."},
    {"context": "Refunds are processed within 7 working days.",
     "question": "Is there a cancellation fee?", "answer": None},
]

for ex in build_sft_examples(probe_results, grounded_items):
    print(f"[{ex['label']}] {ex['prompt'].splitlines()[-1]} -> {ex['target']}")

golds = ["Bengaluru", "2024", "Delhi", "7"]
guesser = ["Bengaluru", "2022", "Delhi", "5"]
honest = ["Bengaluru", IDK, "Delhi", IDK]
for penalty in (0.0, 1.0):
    print(f"wrong answer penalty {penalty}: guesser {score(guesser, golds, penalty):+.2f}, honest {score(honest, golds, penalty):+.2f}")
```

Running it prints:

```text
[known] What is the capital of Karnataka? -> Bengaluru
[unknown] Which year did our refund policy v3 start? -> I don't know the answer to that.
[grounded] Question: How long do refunds take? -> Within 7 working days.
[grounded] Question: Is there a cancellation fee? -> The provided documents do not contain this information.
wrong answer penalty 0.0: guesser +0.50, honest +0.50
wrong answer penalty 1.0: guesser +0.00, honest +0.50
```

### 7.2 Code explanation

- knowledge_label marks a question as known when at least half of the model's sampled answers match the gold answer.
- build_sft_examples keeps gold answers for known questions and uses an abstention target for unknown ones. It also adds grounded prompts where a missing answer becomes not in the documents.
- The company policy question is unknown to the base model. Training on its gold answer would teach guessing so the fact belongs in retrieval.
- score gives 1 for a correct answer and 0 for an abstention and minus the penalty for a wrong answer.
- With no penalty the guesser ties the honest model here and wins on average whenever lucky guesses happen. With a penalty of 1 honesty clearly wins. That is why evaluation must penalise confident errors.

### 7.3 Best coding practices

- Probe with the exact base model and chat template you will fine-tune.
- Use a tolerant matcher or an LLM judge instead of exact string match for free text answers.
- Keep the abstention share modest and tune it with evaluation since too many abstention examples cause over-refusal.
- Store the probe results so you can rebuild the dataset when the base model changes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers and PEFT and TRL: SFT and DPO training.
- vLLM: fast sampling for knowledge probes over large question sets.
- Ragas and DeepEval: faithfulness and answer correctness metrics for grounded answers.

### 8.2 Frameworks

LangChain or LlamaIndex or a hand written retriever build the grounded prompts. Guardrail frameworks such as NVIDIA NeMo Guardrails can add a fact checking or refusal step before an answer is returned.

### 8.3 Tools

LLM-as-judge evaluators check claims against documents. SelfCheckGPT style consistency checks sample several answers and flag claims that disagree across samples. Tracing tools such as Langfuse store answers and citations for review.

### 8.4 When to use each

Use knowledge probing and abstention data in every fine-tuning project that answers factual questions. Add grounding whenever facts are company specific or change over time. Add verification for answers where a mistake is costly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A model that admits uncertainty is far more trustworthy than one that always answers.
- Grounding keeps answers accurate about facts the model was never trained on.
- Filtering unknown facts from SFT avoids making hallucination worse during fine-tuning.
- Citations let users and reviewers check answers quickly.

### 9.2 Drawbacks

- Too many abstention examples make the model refuse questions it could answer.
- Knowledge probes and verification add compute cost.
- Retrieval quality caps answer quality. A wrong document leads to a grounded but wrong answer.
- No method gives zero hallucinations so monitoring stays necessary.

### 9.3 Trade-offs

Every step trades coverage for reliability. Raising the abstention threshold lowers wrong answers but also lowers answered questions. Pick the balance from the business cost of a wrong answer compared with the cost of no answer.

### 9.4 Common mistakes

- Trying to teach changing company facts through fine-tuning instead of retrieval.
- Adding generic refusal examples that are unrelated to what the model actually gets wrong.
- Measuring only accuracy so that guessing looks better than abstaining.
- Testing grounded answers only when the answer is in the documents and never when it is missing.

---

## 10. Best Practices

### 10.1 Industry standards

The common approach combines clean data and knowledge aware SFT with abstention targets. It adds grounded training with absent answer cases and retrieval with citations at inference. Continuous measurement of hallucination and abstention rates completes it.

### 10.2 Optimization techniques

Use factuality preference tuning with DPO when SFT alone leaves too many confident errors. Use low temperature for factual intents. Use chain of verification or a separate checker for high risk answers.

### 10.3 Performance recommendations

Report hallucination rate and abstention rate and accuracy on answered questions together. One number hides the trade-off between them.

---

## 11. Real Company Usage

### 11.1 Google

Google offers grounding with Google Search and with your own data in Vertex AI. Gemini answers can then cite sources.

### 11.2 OpenAI

OpenAI's 2025 paper Why Language Models Hallucinate argues that accuracy-only grading rewards guessing and that evaluations should give credit for expressing uncertainty.

### 11.3 Meta

Meta researchers proposed Chain-of-Verification (2023) where the model drafts an answer and plans verification questions and answers them and then revises.

### 11.4 Anthropic

Anthropic's documentation on reducing hallucinations recommends allowing Claude to say I do not know and asking for direct quotes from documents before answering.

### 11.5 Amazon

Amazon Bedrock Guardrails includes contextual grounding checks that block answers not supported by the provided source.

### 11.6 Microsoft

Azure AI Content Safety offers groundedness detection that flags answers not supported by the given documents.

### 11.7 Production architecture

A typical production architecture pairs a fine-tuned model trained to cite and abstain with a retrieval layer and a grounding check. Hallucination and abstention metrics are tracked on every release and on sampled live traffic.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small policy question answering assistant that cites a clause or says the documents do not contain the answer.

### 12.2 Step-by-step implementation

1. Write 30 questions about a short policy document: 20 answerable and 10 not answerable.
2. Probe a small open model four times per question without documents and label known and unknown with the code from section 7.
3. Build grounded SFT examples with the document and absent answer targets and a distractor passage.
4. Fine-tune with LoRA or simulate it by prompting with a few of the examples.
5. Score with a wrong answer penalty of 1 before and after and report hallucination and abstention rates.

### 12.3 Production-ready approach

A production version uses a real retriever and requires a citation in every answer. It verifies numbers against the cited clause and tracks hallucination and abstention rates on a fixed evaluation set and on sampled traffic after each release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is over-refusal after abstention training. The model says I do not know to questions it answered well before. Another is a model that cites a document but states a number that is not in it. A third is retrieval returning the wrong section so the model faithfully repeats the wrong fact.

### 13.2 Debugging techniques

Split errors by cause. Check whether retrieval returned the right passage. If yes check whether the answer is faithful to it. If no document was relevant check whether the model abstained. Over-refusal usually means the abstention share is too high or abstention examples were built from questions the model actually knew.

### 13.3 Monitoring

Track hallucination rate and abstention rate and citation coverage over time. A jump in abstentions after a data refresh often means retrieval broke and not the model.

### 13.4 Logging

Log the question and retrieved passages and the answer and citations and any checker verdict. These logs become the next round of training and evaluation data.

### 13.5 Security

Retrieved documents can contain injected instructions that make the model state false things. Treat document text as data and check answers against trusted sources in sensitive domains.

### 13.6 Cost optimization

Run expensive verification only on high risk intents. Probe a sample of the training set rather than all of it. Compare the cost of retrieval and checks with the cost of a wrong answer in your business.

---

## 14. Summary

### 14.1 Key takeaways

- Hallucinations come from missing knowledge and noisy data and SFT on facts the model did not know and incentives that reward guessing.
- Probe the model's knowledge boundary and train abstention on what it gets wrong.
- Use retrieval with grounded training and citations to supply facts instead of fine-tuning them in.
- Evaluate with metrics that penalise wrong answers more than abstentions.

### 14.2 Important points to remember

- Tune the abstention share to avoid over-refusal.
- Test grounded answers when the answer is missing from the documents too.
- Combine several techniques because none removes hallucinations alone.
- The next lesson covers how to evaluate fine-tuned models.

### 14.3 Quick revision

Keep SFT within what the model knows and teach abstention for the rest. Supply facts through retrieval and teach the model to cite and say when documents lack the answer. Add factuality preference tuning and verification for high risk answers. Measure with scoring that penalises confident errors. The next lesson covers how to evaluate fine-tuned models.

