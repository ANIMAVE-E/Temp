# Robustness Testing

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/robustness-testing

Output Stability covered in the previous lesson sent the same input many times. This lesson covers Robustness Testing. Here the input changes in small realistic ways that should not change the answer. Examples are typos and lowercase text and Hinglish and an extra irrelevant sentence. You then measure how much quality drops.

![A typo a rewording and an unexpected language mixed into the same question robustness testing checking if the answer quality holds up anyway a strong resilient prompt or a fragile one that needs work](../images/robustness-testing/1785966809425-983513591.png)

*This is exactly what robustness testing checks: whether a prompt keeps working well even when the input gets messy or varied.*

---

## 1. Introduction

### 1.1 What is it?

Robustness Testing takes inputs where you know the correct output and creates perturbed versions that keep the same meaning. It runs the prompt on both and compares results. A robust prompt gives the same correct answer for "I want a refund" and "i want a rfeund" and "order ka refund chahiye". The main numbers are accuracy on each perturbation type and the flip rate. The flip rate is the share of clean passes that break after a perturbation.

### 1.2 Why does it exist?

Output Stability covered in the previous lesson keeps the input fixed. Real users never type the way your test set is written. Indian users mix English with Hindi and other languages and use phone keyboards with typos. They often add context that is not relevant. LLMs are also known to be sensitive to surface changes. Robustness Testing exists to measure that gap before users find it.

### 1.3 Why should you learn it?

A prompt tuned on clean examples can look excellent in benchmarks and still fail a large share of real messages. Robustness tests are cheap to generate from your existing test set. They turn the vague worry that real users are messy into numbers per perturbation type that tell you exactly what to fix.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good auto driver in Delhi understands "CP chalo" and "Connaught Place please" and a badly pronounced landmark equally well. A new driver who only knows the official address gets confused by every variation. Robustness testing checks whether your prompt is the experienced driver or the new one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Lucknow bank's chatbot scored 95 percent on its clean intent test set. In the first month of real traffic about a third of messages were Hinglish or had spelling mistakes. Many of those went to the wrong queue. The team added typo and Hinglish and distractor versions of every test case. They found the Hinglish accuracy was much lower than the clean score. Adding Hinglish few shot examples to the prompt closed most of the gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Clean test sets measure the best case. Robustness testing is needed to measure the normal case for real users. It is the only way to know which kinds of messy input your prompt cannot handle yet.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Perturbation | A change to an input that keeps its meaning such as a typo or rewording or lowercase or code mixed language |
| Invariance test | A test that expects the output to stay the same after a perturbation. The idea comes from the CheckList method |
| Directional test | A test that expects the output to change in a known way such as adding not should flip the sentiment |
| Distractor | Irrelevant extra text added to an input to see whether the model gets pulled off course |
| Flip rate | Share of inputs answered correctly when clean that become wrong after a perturbation |
| Fragile prompt | A prompt whose accuracy drops sharply under small realistic perturbations |

### 3.2 Fundamental principles

Start from inputs with known correct answers and apply meaning preserving changes so the expected answer stays the same. Measure each perturbation type separately because the fixes are different for each. A typo problem and a Hinglish problem and a distractor problem need different changes to the prompt. Keep perturbations realistic and base them on what real users send.

![Output Stability covered in the previous lesson using the same fixed input checking repeat-run consistency compared with Robustness Testing using deliberately varied inputs checking how well quality holds up](../images/robustness-testing/1785966811452-462667211.png)

*This comparison shows exactly how robustness testing extends beyond the single fixed input used in output stability.*

### 3.3 Important components

- A labelled base set of clean inputs and expected outputs.
- Perturbation functions for typos and casing and punctuation and paraphrases and code mixing and distractors.
- A runner that scores clean and perturbed versions with the same scorer.
- A report with accuracy per perturbation type and the flip rate.
- A list of the flipped examples so engineers can read them.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick labelled clean inputs from your benchmark.
> - Generate perturbed versions with each perturbation type.
> - Run the prompt on clean and perturbed inputs.
> - Compute accuracy per type and the flip rate.
> - Read the flipped cases and fix the prompt and rerun.

### 4.2 Internal processing

Each clean item produces several perturbed items that carry the same expected answer and a tag for the perturbation type. The runner sends every item through the prompt and scores it. Results are grouped by tag. A clean pass that becomes a perturbed fail is counted as a flip and saved with both inputs side by side.

![A batch of deliberately varied inputs gets prepared deliberately typos rewordings extra noise and unusual phrasing included on purpose checking if the prompt still produces a good answer on every varied version a robust resilient prompt ready for messy real-world input if mostly yes a fragile prompt that needs strengthening before launch if often no](../images/robustness-testing/1785966814012-991948776.png)

*This flow is exactly the practical process behind testing how well a prompt handles realistic messy variation.*

### 4.3 Data flow

Clean inputs flow into perturbation generators which output tagged variants. Variants flow through the prompt and model and into the scorer. Scored rows flow into a report grouped by perturbation tag. The flipped pairs flow into a review list that drives the next prompt change.

![Why robustness testing matters for handling messy real-world input including real users rarely typing clean perfectly formatted questions finding weak points before they ever reach a real frustrated user and building directly on Output Stability covered in the previous lesson testing a wider range of inputs](../images/robustness-testing/1785966816005-395539753.png)

*Recognizing these benefits together is exactly why robustness testing runs before a prompt meets real messy user input.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Robustness tests plug into the same harness as benchmarks and regression tests. A perturbation step sits between the test set and the runner. Results are stored per prompt version with the perturbation tag so you can see whether a prompt change improved Hinglish handling without hurting typo handling.

![A clean baseline input getting deliberately varied in many different ways every varied version running through the same prompt automatically answer quality getting scored consistently across all the varied versions weak spots getting flagged for strengthening before real users encounter them](../images/robustness-testing/1785966817614-472622141.png)

*This end-to-end view is exactly how robustness testing surfaces weak points before they reach real users.*

### 5.2 Component interaction

- The next lesson covers Edge Case Testing which looks at rare and extreme inputs such as empty messages or very long ones rather than small variations of normal ones.
- It builds on Output Stability covered in the previous lesson. Stability varies the run and robustness varies the input.
- Adversarial Prompts covered later in Security and Abuse Prevention test deliberately hostile inputs. Robustness testing covers honest but messy ones.

### 5.3 Scalability considerations

Each perturbation type multiplies the size of the test set. Five types on 300 items means 1500 extra calls. Generate perturbations once and store them so runs are repeatable. Run the full set before releases and a sample on every change.

### 5.4 Where it fits in production

Robustness testing runs during prompt development and before launches and whenever you change the model. Its perturbed cases can be added to the regression suite so a prompt that learned to handle Hinglish does not forget it later.

---

## 6. Examples

### 6.1 Beginner example

Take one clean input "I want a refund for order 1182" with the label refund. A typo version is "I want a rfeund for order 1182". A Hinglish version is "order 1182 ka refund chahiye". A distractor version adds "My last order was delivered fine". A robust prompt returns refund for all four. If it returns delivery for the distractor version the prompt is being pulled by the word delivered.

### 6.2 Intermediate example

The code below tests two prompt versions on six clean messages and four perturbation types. Version 1 is perfect on clean input but breaks on 12 of 24 perturbed cases. Version 2 adds fuzzy matching and Hinglish words and only looks at the first sentence. It breaks only one case. That case shows a new risk. The Hinglish word ka is close enough to kab to be read as a delivery question.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A payments company keeps typo and Hinglish and distractor and paraphrase variants of its 400 case intent benchmark. Each release reports clean accuracy and accuracy per perturbation type side by side. A release is held if any perturbation type drops by more than an agreed margin from the last release.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code builds four perturbation types from six labelled messages and runs two prompt versions. It reports clean accuracy and accuracy per perturbation type and the flip rate. Simple rule based functions stand in for the model so the example runs offline. In practice you would call your LLM with each prompt.

```python
import re
from difflib import get_close_matches

BASE = [
    ("I want a refund for order 1182", "refund", "order 1182 ka refund chahiye"),
    ("Please cancel order 9001", "cancel", "order 9001 cancel kar do"),
    ("Where is my order 5521", "delivery", "mera order 5521 kahan hai"),
    ("Refund my money for order 3412", "refund", "order 3412 ke paise wapas karo"),
    ("Cancel my order 7720 today", "cancel", "order 7720 aaj cancel karo"),
    ("When will order 6610 be delivered", "delivery", "order 6610 kab aayega"),
]


def typo(text):
    words = text.split()
    i = max(range(len(words)), key=lambda k: len(words[k]))
    w = words[i]
    words[i] = w[0] + w[2] + w[1] + w[3:]
    return " ".join(words)


def lower_no_punct(text):
    return re.sub(r"[^\w\s]", "", text.lower())


def distractor(text):
    return text + ". My last order was delivered fine."


PERTURBATIONS = {
    "typo": lambda text, hinglish: typo(text),
    "lowercase": lambda text, hinglish: lower_no_punct(text),
    "hinglish": lambda text, hinglish: hinglish,
    "distractor": lambda text, hinglish: distractor(text),
}


def prompt_v1(text):
    t = text.lower()
    if "deliver" in t or "where" in t:
        return "delivery"
    if "refund" in t:
        return "refund"
    if "cancel" in t:
        return "cancel"
    return "other"


VOCAB = {"refund": "refund", "wapas": "refund", "cancel": "cancel", "where": "delivery",
         "kahan": "delivery", "kab": "delivery", "deliver": "delivery", "delivered": "delivery"}


def prompt_v2(text):
    first_sentence = text.lower().split(".")[0]
    for token in re.findall(r"[a-z]+", first_sentence):
        match = get_close_matches(token, VOCAB, n=1, cutoff=0.75)
        if match:
            return VOCAB[match[0]]
    return "other"


def robustness_report(prompt_fn):
    clean = [prompt_fn(text) == label for text, label, _ in BASE]
    print(f"  clean accuracy {sum(clean)}/{len(BASE)}")
    flips = 0
    for name, perturb in PERTURBATIONS.items():
        ok = [prompt_fn(perturb(text, hin)) == label for text, label, hin in BASE]
        flips += sum(c and not o for c, o in zip(clean, ok))
        print(f"  {name:<11} accuracy {sum(ok)}/{len(BASE)}")
    print(f"  flip rate {flips}/{sum(clean) * len(PERTURBATIONS)} clean passes broken by a perturbation")


if __name__ == "__main__":
    print("Example typo:", typo(BASE[0][0]))
    print("Example distractor:", distractor(BASE[1][0]))
    for fn in (prompt_v1, prompt_v2):
        print(fn.__name__)
        robustness_report(fn)

```

Running it prints:

```text
Example typo: I want a rfeund for order 1182
Example distractor: Please cancel order 9001. My last order was delivered fine.
prompt_v1
  clean accuracy 6/6
  typo        accuracy 1/6
  lowercase   accuracy 6/6
  hinglish    accuracy 3/6
  distractor  accuracy 2/6
  flip rate 12/24 clean passes broken by a perturbation
prompt_v2
  clean accuracy 6/6
  typo        accuracy 6/6
  lowercase   accuracy 6/6
  hinglish    accuracy 5/6
  distractor  accuracy 6/6
  flip rate 1/24 clean passes broken by a perturbation
```

### 7.2 Code explanation

- typo swaps two letters inside the longest word. That usually hits the keyword such as refund or cancel.
- lowercase removes case and punctuation. Both versions handle it because they lowercase input first.
- Each base item carries its own Hinglish rewrite because good code mixed variants are best written or collected from real users and not generated by rules.
- prompt_v1 checks for delivery words first so the distractor sentence drags refund and cancel messages to delivery. Typos break its exact keyword match.
- prompt_v2 uses difflib fuzzy matching and only reads the first sentence. It fixes typos and distractors but its fuzzy match maps ka to kab. Every robustness fix needs its own check.

### 7.3 Best coding practices

- Generate perturbations from real user patterns such as common typos and code mixing and phone keyboard errors.
- Report each perturbation type separately and never only an overall robustness number.
- Store generated variants with a fixed seed so runs are repeatable.
- Add flipped cases to the regression suite after fixing them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- CheckList introduced invariance and directional tests for NLP models and has an open source library for generating perturbations.
- TextAttack and nlpaug are Python libraries that generate typos and synonym swaps and other perturbations.
- Microsoft's PromptBench evaluates how LLMs respond to perturbed prompts at the character and word and sentence level.

### 8.2 Frameworks

promptfoo and DeepEval can run any list of test cases so you can feed them your perturbed variants. Semantic Similarity covered earlier helps score free text answers when exact match is too strict.

### 8.3 Tools

For Indian languages build Hinglish and transliterated variants from real user messages or have native speakers write them. Rule based generators rarely produce natural code mixed text.

### 8.4 When to use each

Use Output Stability covered in the previous lesson for variation on a fixed input. Use Robustness Testing for meaning preserving variation of the input. Use Edge Case Testing in the next lesson for rare extreme inputs. Use Adversarial Prompts testing later for hostile inputs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Measures quality on the messy input real users send.
- Shows exactly which kind of variation the prompt cannot handle.
- Cheap to build because it reuses your existing labelled test set.

### 9.2 Drawbacks

- Realistic perturbations such as natural Hinglish take effort to create.
- No test set covers every variation real users will produce.
- Some perturbations change meaning by accident and create wrong expected labels.

### 9.3 Trade-offs

Robustness testing trades extra test cases and API calls for confidence on real input. Focus on the perturbation types that are common in your traffic instead of every possible variation.

### 9.4 Common mistakes

- Reporting only clean accuracy.
- Using unrealistic perturbations such as random character noise that no user would type.
- Not checking that the perturbed input still has the same correct answer.
- Fixing one perturbation type and not rerunning the others.

---

## 10. Best Practices

### 10.1 Industry standards

Research on LLM evaluation has repeatedly shown sensitivity to surface changes. That includes prompt formatting and irrelevant added text and changed names and numbers. Teams that ship to diverse users report accuracy per perturbation type alongside clean accuracy before launches.

### 10.2 Optimization techniques

Collect real messy inputs from logs and turn them into labelled test cases over time. Add few shot examples with typos and code mixed text to the prompt. Tell the model to ignore unrelated context when that is a known problem.

### 10.3 Performance recommendations

Start with the perturbation types most common in your traffic. For Indian consumer products that is usually typos and Hinglish and transliteration and missing punctuation. Then add distractors and paraphrases.

---

## 11. Real Company Usage

### 11.1 CheckList

CheckList by Marco Tulio Ribeiro and colleagues won the best paper award at ACL 2020. It showed that commercial and research NLP models that scored well on benchmarks failed many simple invariance and directional tests such as typos and name changes.

### 11.2 PromptBench

PromptBench from Microsoft researchers in 2023 measured how LLM accuracy changes when prompts are perturbed with typos and synonyms and added sentences. It found that small changes could cause large drops and released an open source library for these tests.

### 11.3 GSM-Symbolic

Apple researchers published GSM-Symbolic in 2024. They took grade school maths problems and changed names and numbers or added an irrelevant clause. Accuracy dropped for many models which shows that a clean benchmark score can overstate real robustness.

### 11.4 Prompt format sensitivity

A 2023 study by Sclar and colleagues at the University of Washington and the Allen Institute for AI showed that meaning preserving formatting changes such as separators and spacing could change few shot accuracy by large amounts. They recommended reporting a range of scores across formats.

### 11.5 TextAttack

TextAttack is an open source Python framework from the University of Virginia for generating perturbations and attacks on NLP models. It is widely used to build robustness test sets.

### 11.6 nlpaug

nlpaug is an open source Python library for text augmentation. It can produce keyboard typos and character swaps and synonym replacements. It is a quick way to create typo variants of an existing test set.

### 11.7 Production architecture

A typical setup stores perturbed variants of the benchmark tagged by type. It runs them with every release and reports accuracy per type next to clean accuracy. It moves fixed flips into the regression suite.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a robustness test set for a support intent classifier.

### 12.2 Step-by-step implementation

1. Take 30 labelled clean messages from your benchmark.
2. Create typo and lowercase and Hinglish and distractor variants of each and check that every label still holds.
3. Run the prompt and report accuracy per type and the flip rate.
4. Read every flip and change the prompt and rerun all types to check nothing else broke.

### 12.3 Production-ready approach

A production ready approach builds perturbations from real traffic patterns and stores them with fixed seeds. It reports accuracy per perturbation type with every release and keeps fixed flips in the regression suite.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a prompt that keys on one exact word. Typos and Hinglish both remove that word and accuracy collapses. Another is a prompt that reacts to the last topic mentioned so any extra sentence changes the answer.

### 13.2 Debugging techniques

Group flips by perturbation type and read them in pairs of clean and perturbed. The pattern is usually obvious such as every flip containing a misspelt keyword or every distractor flip mentioning delivery.

### 13.3 Monitoring

Sample real production messages each month and check how much of your traffic matches each perturbation type. If a new pattern appears such as a new language mix add it to the test set.

### 13.4 Logging

Log the perturbation tag and the clean input id with every robustness result so flips can be traced back to their clean version.

### 13.5 Security

Messy input and hostile input overlap. Odd spelling and mixed scripts and hidden characters are also used in attacks covered later in Adversarial Prompts. Include a few of these in robustness tests.

### 13.6 Cost optimization

Generate perturbations once and reuse them. Run the full robustness set on releases and model changes and a small sample on everyday prompt edits.

---

## 14. Summary

### 14.1 Key takeaways

- Robustness Testing applies meaning preserving changes to inputs and checks that answers stay correct.
- Report accuracy per perturbation type and the flip rate.
- Typos and Hinglish and distractors are the most important types for Indian user traffic.

### 14.2 Important points to remember

- Base perturbations on real user input and check that labels still hold.
- Every fix can introduce a new failure so rerun all types.
- The next lesson covers Edge Case Testing which checks behaviour on rare and extreme inputs.

### 14.3 Quick revision

Robustness Testing measures how much quality drops when inputs are varied in realistic meaning preserving ways such as typos and code mixing and extra sentences. It reports accuracy per perturbation type and the flip rate so you know exactly what to fix. The next lesson covers Edge Case Testing which checks behaviour on rare and extreme inputs.

