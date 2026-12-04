# Context Utilization

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/context-utilization

Context Evaluation in the previous lesson checked whether the context handed to the model was good. This lesson covers Context Utilization. It asks whether the model actually used the useful parts of that context when it wrote the answer.

![A model handed a rich well-assembled block of retrieved context context utilization checking how much of that context it actually used to answer well confirmation that good material provided was genuinely put to real use](../images/context-utilization/1785958293106-283007002.png)

*This is exactly what context utilization checks: whether genuinely good material handed to a model actually got used not just provided.*

---

## 1. Introduction

### 1.1 What is it?

Context Utilization measures how much of the needed information in the context made it into the answer. The important word is needed. A context usually contains extra facts that this question does not require. An answer should not be punished for skipping them. So utilization is measured against the facts the question actually needs that are present in the context.

Utilization also covers a second failure: the model ignores the context and answers from what it learned in training. This is called a knowledge conflict when the two disagree. For example the context says the return window is 10 days but the model says 30 days because that was common in its training data.

### 1.2 Why does it exist?

Good context does not guarantee a good answer. Models skip facts in long contexts miss information placed in the middle and sometimes trust their own memory over the provided text. Context Evaluation cannot see any of this because it looks only at the input. Context Utilization compares the input with the output.

### 1.3 Why should you learn it?

Utilization tells you whether a weak answer is a generation problem even when retrieval and context are fine. It closes the context side of RAG Evaluation. Generation Evaluation in the next lesson then judges the final answer as a whole.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student handed excellent reference material for an essay but writing from memory instead ignoring the provided sources entirely wastes that genuinely good material. Context utilization checks a model's answer for that same kind of wasted unused good material.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An electronics store updated its policy so phones can be returned only within 10 days. The RAG system retrieved the new policy correctly and Context Evaluation scored it well. Yet many answers still said 30 days. The model was falling back on the common policy it had seen during training. A utilization check with the new policy text exposed this and a prompt change that told the model to answer only from the provided policy fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context Evaluation confirms the right material was provided. Context Utilization confirms the model used it. Providing a fact is not the same as using it and in policy finance or health questions an answer from memory can be confidently wrong.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Needed fact | A fact in the context that the question requires for a complete answer |
| Utilization | Share of needed facts that appear in the answer |
| Parametric knowledge | What the model learned during training as opposed to what is in the prompt |
| Knowledge conflict | When the context and the model's training knowledge disagree |
| Counterfactual test | Changing a fact in the context to check whether the answer changes with it |
| Attribution | Linking each claim in the answer to the part of the context that supports it |

### 3.2 Fundamental principles

Context Evaluation scores the input. Context Utilization scores how the output relates to the input. Two principles matter. Measure against needed facts not all facts. And test that the answer follows the context when the context differs from common knowledge because that is when ignoring context does real damage.

Utilization is related to groundedness which comes later in this module. Groundedness asks whether every claim in the answer is supported by the context. Utilization asks the reverse: whether the important facts in the context reached the answer.

![Context Evaluation covered in the previous lesson checking whether the assembled material was actually good compared with Context Utilization checking whether the model actually used that good material when answering](../images/context-utilization/1785958299858-750704789.png)

*This comparison shows exactly how context utilization checks a distinct generation-side concern from context quality itself.*

### 3.3 Important components

- The needed facts for each test question taken from the context.
- A matcher that decides whether each fact is present in the answer. This can be a keyword check an entailment model or an LLM judge.
- A counterfactual test for knowledge conflicts.
- Position data showing where in the context the unused facts were placed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model is given a rich well-assembled retrieved context.
> - The model produces an answer using some all or none of that context.
> - The answer is checked for which specific parts of the context actually got used.
> - A context utilization score reflects how much of the good material was genuinely put to use.

### 4.2 Internal processing

For each test question the evaluator lists the needed facts in the context. It checks the answer for each fact. Unused facts are recorded with their position in the context. Separately a counterfactual version of the context is created by changing a key value such as 10 days to 7 days. If the answer does not change with it the model is answering from memory.

![A model given a rich well-assembled retrieved context the model producing an answer using some all or none of that context the answer checked for which specific parts of the context actually got used a context utilization score reflecting how much of the good material was genuinely put to use](../images/context-utilization/1785958303609-413846479.png)

*This flow is exactly the practical process behind checking whether genuinely good context actually influenced the final answer.*

### 4.3 Data flow

Question and context go to the generator. The answer and the context go to the evaluator together with the needed fact list. The evaluator returns utilization unused facts and their positions. Counterfactual runs return whether the answer followed the changed fact. Results are stored per model and prompt version.

![Why context utilization matters even with genuinely good context including genuinely good context handed to a model not guaranteeing it actually gets used revealing a generation-side problem distinct from retrieval or context assembly issues and directly connecting to Groundedness and Faithfulness both covered nearby which are also about real usage](../images/context-utilization/1785958306156-119631137.png)

*Recognizing these benefits together is exactly why context utilization is checked as its own distinct generation-facing dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model given rich well-assembled context covered in the previous lesson has its generated answer checked for which specific parts of that context actually got used. Unused genuinely relevant context reveals a real generation-side problem and a score confirms whether good material actually translated into a better answer.

![A model given rich well-assembled context covered in the previous lesson the generated answer checked for which specific parts of that context actually got used unused genuinely relevant context revealing a real generation-side problem a context utilization score confirming whether good material actually translated into a better answer](../images/context-utilization/1785958310220-952222647.png)

*This end-to-end view is exactly how context utilization confirms whether genuinely good material actually translated into real answer improvement.*

### 5.2 Component interaction

- The next lesson covers Generation Evaluation the broader discipline of checking the final answer produced from context.
- This closes out the retrieval and context evaluation stage alongside Context Evaluation covered in the previous lesson.
- It also connects to Groundedness later in this module which checks that every answer claim is supported by the context.

### 5.3 Scalability considerations

Keyword checks are cheap but miss paraphrases. LLM judges handle paraphrases but cost a call per answer. Counterfactual tests double the generation cost for each tested question so run them on a focused set of questions where the context differs from common knowledge.

### 5.4 Where it fits in production

Run utilization checks after good context is confirmed by Context Evaluation and before judging the final answer in Generation Evaluation. Run them especially after a model change since different models trust context to different degrees.

---

## 6. Examples

### 6.1 Beginner example

The policy context says phones can be returned within 10 days and refunds go to the original payment method. The question asks about both. An answer that mentions both facts has utilization 1.0. An answer that mentions only the return window has 0.5. An answer that says 30 days and store credit has 0 and also contradicts the context. The code in section 7.1 computes exactly these numbers.

### 6.2 Intermediate example

A counterfactual test changes one fact in the context and checks whether the answer follows. Here two stand in models show the difference between a model that reads the context and one that answers from memory.

```python
def counterfactual_test(generate, question, context, original, replacement):
    altered = context.replace(original, replacement)
    before = generate(question, context)
    after = generate(question, altered)
    follows = replacement in after and original not in after
    return {"before": before, "after": after, "follows_context": follows}

def grounded_model(question, context):
    window = context.split("within ")[1].split(" of")[0]
    return f"You can return it within {window}."

def memory_model(question, context):
    return "You can return it within 30 days."

context = "Phones can be returned within 10 days of delivery."
question = "What is the return window for phones?"
for model in (grounded_model, memory_model):
    print(model.__name__, counterfactual_test(model, question, context, "10 days", "7 days"))
```

The grounded model changes its answer from 10 days to 7 days when the context changes. The memory model says 30 days both times. In a real test generate would call your RAG pipeline.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Research on knowledge conflicts such as the ClashEval benchmark (2024) tested how often models follow retrieved context that contradicts their training knowledge. It found the behaviour depends on the model and on how confident the model is in its own prior. Teams therefore rerun counterfactual tests whenever they switch models instead of assuming the new model behaves the same.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fact level utilization check. needed_facts lists only the facts this question needs. The free shipping and 24/7 support facts are in the context but are not needed so they are not counted.

```python
def check_utilization(needed_facts, answer):
    answer_lower = answer.lower()
    used = [f for f in needed_facts if f.lower() in answer_lower]
    unused = [f for f in needed_facts if f not in used]
    return {"used": used, "unused": unused, "utilization": round(len(used) / len(needed_facts), 2)}

if __name__ == "__main__":
    context = (
        "Phones can be returned within 10 days of delivery. "
        "Refunds go to the original payment method. "
        "Free shipping applies to orders above 499 rupees. "
        "Support is available 24/7 on chat."
    )
    question = "Can I return my phone and how will I get my money back?"
    needed_facts = ["within 10 days", "original payment method"]

    answers = {
        "uses context": "Yes, phones can be returned within 10 days of delivery and the refund goes to your original payment method.",
        "partial": "Yes, you can return it within 10 days of delivery.",
        "from memory": "Yes, most phones can be returned within 30 days and you will get store credit.",
    }
    for name, answer in answers.items():
        print(name, check_utilization(needed_facts, answer))
```

The first answer uses both needed facts. The second uses one. The third uses none and states 30 days and store credit which conflict with the context. A keyword match cannot tell that the third answer is a conflict rather than just an omission so a real system adds an LLM judge for that.

### 7.2 Code explanation

- needed_facts holds only the facts the question requires so unrelated context does not lower the score.
- check_utilization reports which needed facts were used and which were not.
- The unused list is more useful than the ratio because it tells you what the model skipped.
- Substring matching is a teaching shortcut. Use an LLM judge or an entailment model so paraphrases such as "ten days" still count.

### 7.3 Best coding practices

- Measure utilization against needed facts per question not against the whole context.
- Record the position of unused facts in the context to spot lost in the middle effects.
- Keep a set of counterfactual tests for facts where your data differs from common knowledge.
- Rerun utilization tests whenever you change the model or the prompt.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM judge setups from earlier lessons can decide whether each needed fact is reflected in the answer.
- Ragas includes a context utilization style metric that judges whether retrieved chunks were useful for the generated answer.
- Natural language inference models on Hugging Face can check whether the answer entails a fact.

### 8.2 Frameworks

Prompt patterns help utilization: tell the model to answer only from the provided context to say when the context does not contain the answer and to cite the chunk it used. Citations also make utilization easier to measure.

### 8.3 Tools

Evaluation datasets from earlier lessons can include questions whose answers differ from common knowledge. These are the best tests for utilization because a model answering from memory will fail them.

### 8.4 When to use each

Use Context Evaluation to check the input. Use Context Utilization to check how the answer used it. Use Groundedness later in this module to check that every answer claim is supported.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It shows when a weak answer is a generation problem despite good context.
- It catches answers from stale training knowledge.
- Unused fact lists give concrete prompt or ordering fixes.

### 9.2 Drawbacks

- Deciding which facts are needed takes labelling effort.
- Matching facts in free text needs a judge to handle paraphrases.
- Low utilization is not always bad because some context is not needed for a given answer.

### 9.3 Trade-offs

Strict instructions to use only the context raise utilization and reduce memory answers. They can also make the model refuse questions where general knowledge would have been fine. Choose based on how risky a wrong answer is in your domain.

### 9.4 Common mistakes

- Assuming good context quality means good utilization.
- Measuring utilization against every fact in the context which punishes focused answers.
- Blaming retrieval when the model ignored good context.
- Never testing with facts that differ from common knowledge.

---

## 10. Best Practices

### 10.1 Industry standards

RAG teams commonly combine utilization style checks with groundedness and citation checks. Counterfactual tests are a standard way to measure whether a model follows its context.

### 10.2 Optimization techniques

Put the most important chunks first. Ask the model to cite chunk ids. Tell it to prefer the context when it conflicts with what it knows. Remove redundant chunks so needed facts are not buried.

### 10.3 Performance recommendations

Track utilization and counterfactual pass rate per model and prompt version and look at unused facts by position to decide on ordering changes.

---

## 11. Real Company Usage

### 11.1 Lost in the Middle

The 2023 paper "Lost in the Middle" showed that models used facts placed in the middle of long contexts less reliably than facts at the start or end. This is a utilization problem not a retrieval problem.

### 11.2 Knowledge conflict research

Benchmarks such as ClashEval (2024) measure how models behave when retrieved context contradicts their training knowledge. They show this behaviour varies by model which is why utilization must be tested per model.

### 11.3 Citations in RAG products

Many RAG assistants show the source passages behind each answer. Citations make it possible to check which parts of the context were used and are a common way to measure utilization at scale.

### 11.4 Production architecture

A typical setup keeps a set of questions with needed facts and a set of counterfactual tests. It runs them in CI for every model or prompt change and reports utilization counterfactual pass rate and unused facts by position.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a utilization test suite for a RAG bot over a policy document.

### 12.2 Step-by-step implementation

1. Pick 20 questions and list the needed facts from the context for each.
2. Generate answers and run check_utilization from section 7.1 with an LLM judge as the matcher.
3. Write 5 counterfactual tests by changing a key value in the context and run counterfactual_test from section 6.2.
4. Record which facts were unused and where they sat in the context.
5. Change the prompt or ordering and compare the results.

### 12.3 Production-ready approach

A production version stores needed facts per test question runs utilization and counterfactual tests on every change and samples live answers with citations to check that cited chunks really support the answer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include the model answering from training knowledge on well known topics key facts buried in the middle of a long context and a prompt template that places the context after the question so the model reads it less carefully.

### 13.2 Debugging techniques

When utilization is low check the position of the unused facts. Try the same question with only the needed chunk in the context. If the answer is then correct the problem is distraction or ordering. If it is still wrong the model is ignoring context and the prompt needs a stronger instruction.

### 13.3 Monitoring

Track utilization and counterfactual pass rate per release. In production watch for answers that contradict the cited chunk.

### 13.4 Logging

Log the answer the context chunk ids the needed facts used and unused and their positions with each test result.

### 13.5 Security

High utilization is not always safe. If a retrieved document contains hidden instructions or false data a model that follows context faithfully will repeat them. Pair utilization tests with checks for indirect prompt injection and with trusted source filtering.

### 13.6 Cost optimization

Better utilization lets you pass fewer chunks because the model reliably uses what it gets. That saves input tokens and makes your retrieval spending count.

---

## 14. Summary

### 14.1 Key takeaways

- Context Utilization checks whether the model used the needed facts in its context.
- Measure against needed facts not every fact in the context.
- Counterfactual tests reveal models that answer from training memory.

### 14.2 Important points to remember

- Good context does not guarantee it is used.
- Check where unused facts sit in the context.
- Retest whenever you switch models.
- The next lesson covers Generation Evaluation which judges the final answer produced from the context.

### 14.3 Quick revision

Context Utilization checks whether needed facts from the context reached the answer and whether the model follows the context over its own memory. The next lesson covers Generation Evaluation.

