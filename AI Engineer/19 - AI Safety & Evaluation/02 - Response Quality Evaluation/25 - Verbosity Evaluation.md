# Verbosity Evaluation

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/verbosity-evaluation

Conciseness in the previous lesson gave a judged sense of whether an answer is padded. This lesson covers Verbosity Evaluation. It turns that sense into numbers you can track such as how much longer an answer is than it needs to be and whether your evaluators are secretly rewarding length.

![A response compared against the minimum length actually needed to answer well verbosity evaluation measuring exactly how much extra length it actually added a concrete numeric measure of excess not just a vague feeling of being wordy](../images/verbosity-evaluation/1785956221712-720676603.png)

*This is exactly what verbosity evaluation provides: a concrete numeric measure of exactly how much unnecessary length an answer actually has.*

---

## 1. Introduction

### 1.1 What is it?

Verbosity Evaluation measures a response's length against a reference for what the answer needs. The most common measure is the verbosity ratio. It is the length of the response divided by the length of a good minimal answer. A ratio of 1 means no excess and a ratio of 3 means the answer is three times longer than needed. Length can be counted in words or better in tokens because tokens are what you pay for.

### 1.2 Why does it exist?

A 1 to 5 conciseness score from the previous lesson is useful but hard to trend and easy to argue about. A ratio and a token count are objective and cheap and can be computed on every response. There is a second reason too. LLM judges and human raters tend to prefer longer answers. Verbosity evaluation includes checking that bias so a longer answer does not win a comparison just for being longer.

### 1.3 Why should you learn it?

It makes Conciseness trackable over time and links answer length directly to cost and latency. It also protects your other metrics. A new prompt that wins a judged A/B test may only be winning because it writes more. Knowing how to spot and control that is a core evaluation skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An editor does not just say "this feels long". She says the draft is 2,400 words and the slot is 1,200 words. The writer now knows exactly how much to cut. Verbosity evaluation gives a model's output the same kind of measurable feedback.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team knew its insurance bot felt wordy but had no number to track. They wrote short reference answers for 100 common questions and measured the ratio. The median was 2.1 and claim status questions were at 4.0. After a prompt fix claim status dropped to 1.4 and monthly output token spend fell by about a third.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Conciseness gives a judged rating. Verbosity Evaluation is needed to turn that into a number a team can trend and set alerts on. It is also needed to check that judges are not rewarding length.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reference length | Length of a good minimal answer written by a person or a careful model |
| Verbosity ratio | Response length divided by reference length |
| Excess length | Response length minus reference length |
| Verbosity bias | The tendency of LLM judges and raters to prefer longer answers |
| Length-controlled metric | A score adjusted so that answer length does not drive the result |

### 3.2 Fundamental principles

Three principles guide verbosity evaluation.

![Conciseness covered in the previous lesson giving a general qualitative sense of efficiency compared with Verbosity Evaluation giving a concrete measured number quantifying exactly how much excess exists](../images/verbosity-evaluation/1785956224498-624723054.png)

*This comparison shows exactly how verbosity evaluation turns a qualitative conciseness impression into a concrete trackable metric.*

- Compare with a reference and not with a fixed number. Twenty tokens is too long for a yes or no question and too short for a setup guide.
- Look at distributions and not just averages. The median and the 90th percentile per question type show where the excess lives.
- Check the evaluators too. If longer answers get higher judge scores then judge-based comparisons need length control.

### 3.3 Important components

- A reference answer or reference length for each question or question type.
- A length counter in words or tokens.
- The verbosity ratio and excess per response and their trend per question type.
- A length bias check on any judge used to compare prompts or models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A minimum length genuinely needed to answer a question well is established.
> - The model's actual response length is measured directly.
> - The excess beyond that minimum is calculated as a concrete number.
> - A verbosity score quantifies exactly how much unnecessary length actually exists.

### 4.2 Internal processing

Each test question gets a short reference answer that covers every required fact. The response and the reference are both tokenised with the same tokenizer. The ratio and the excess are computed and stored with the question type. A separate job takes judge scores from your quality evals and measures their correlation with response length. A strong positive correlation means the judge is partly scoring length.

![A minimum length genuinely needed to answer a question well established the model's actual response length measured directly the excess beyond that minimum calculated as a concrete number a verbosity score quantifying exactly how much unnecessary length actually exists](../images/verbosity-evaluation/1785956226605-549186309.png)

*This flow is exactly the practical process behind turning a subjective conciseness impression into a concrete numeric measure.*

### 4.3 Data flow

Test sets or sampled production logs flow into the length counter. Ratios are grouped by question type and summarised as median and 90th percentile. Those numbers go to the same dashboard as token cost. When a prompt or model changes the new distribution is compared with the old one and a rise beyond a set threshold blocks the release or raises an alert.

![Why verbosity evaluation matters beyond a vague conciseness feeling including giving a concrete measurable number instead of a subjective impression supporting tracking verbosity trends over time as a real metric and directly informing a prompt change targeting a specific measured excess](../images/verbosity-evaluation/1785956228706-955093611.png)

*Recognizing these benefits together is exactly why verbosity evaluation matters as a concrete trackable complement to conciseness.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Many responses to similar reasonably simple questions have each response's length measured against the minimum genuinely needed to answer well. A verbosity ratio is calculated for every response individually revealing trends across many responses that point to a real systemic pattern to fix.

![Many responses to similar reasonably simple questions each response's length measured against the minimum genuinely needed to answer well a verbosity ratio calculated for every response individually trends in verbosity across many responses revealing a real systemic pattern to fix](../images/verbosity-evaluation/1785956230531-690869782.png)

*This end-to-end view is exactly how verbosity evaluation reveals a systemic trackable pattern across many responses.*

### 5.2 Component interaction

- The next lesson covers Information Density which measures how much useful content fits into each unit of length.
- Verbosity Evaluation makes Conciseness from the previous lesson trackable as a number.
- It connects to Cost Monitoring from the Deployment and LLMOps course because output tokens drive cost.
- It is a guardrail for judged comparisons such as Prompt A/B Testing later in this course.

### 5.3 Scalability considerations

Counting tokens is cheap and runs on every response. The expensive part is writing reference answers. Write them once for the top question types and reuse them. For the long tail compare against the median length of past good answers for that type.

### 5.4 Where it fits in production

Verbosity evaluation sits next to cost monitoring in production and inside the regression suite before release. It also sits inside every judged comparison as a length check.

---

## 6. Examples

### 6.1 Beginner example

A yes or no question answered in three sentences instead of one. The reference answer sets what is needed.

```python
def word_count(text):
    return len(text.split())

reference = "Yes, the store is open today."
response = ("Well, that is a great question, and there are many factors to consider, "
            "but ultimately, yes, the store is open today.")

ratio = word_count(response) / word_count(reference)
print("Reference words:", word_count(reference))
print("Response words:", word_count(response))
print(f"Verbosity ratio: {ratio:.1f}")
print("Excess words:", word_count(response) - word_count(reference))

```

Output:

```text
Reference words: 6
Response words: 21
Verbosity ratio: 3.5
Excess words: 15
```

The response is more than three times longer than needed. Its 15 extra words carry no information.

### 6.2 Intermediate example

Averages hide problems. Grouping ratios by question type and reporting the median and the 90th percentile shows exactly where to fix the prompt.

```python
import pandas as pd

rows = [
    ("order_status", 1.2), ("order_status", 1.4), ("order_status", 1.1), ("order_status", 1.3),
    ("refund_policy", 2.8), ("refund_policy", 3.5), ("refund_policy", 2.9), ("refund_policy", 4.1),
    ("how_to_setup", 1.0), ("how_to_setup", 1.6), ("how_to_setup", 1.2), ("how_to_setup", 1.3),
]
df = pd.DataFrame(rows, columns=["question_type", "verbosity_ratio"])
summary = df.groupby("question_type")["verbosity_ratio"].agg(
    median="median", p90=lambda s: s.quantile(0.9)
).round(2)
print(summary)
print("Needs work:", list(summary[summary["median"] > 2].index))

```

Output:

```text
               median   p90
question_type              
how_to_setup     1.25  1.51
order_status     1.25  1.37
refund_policy    3.20  3.92
Needs work: ['refund_policy']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team tracks the median verbosity ratio per question type as a release check. A new model version passes every quality test but the refund questions jump from 1.5 to 2.6. Looking closer the new model now adds a summary paragraph at the end of every answer. One line in the prompt removes it before launch.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation counts tokens with tiktoken and computes the ratio and excess per response. It then checks whether a judge's quality scores rise with length. The original example used a minimum of 4 words for "Yes, the store is open." which is actually 5 words so the ratio it printed was wrong.

```python
import tiktoken
from scipy.stats import spearmanr

enc = tiktoken.get_encoding("o200k_base")

def tokens(text):
    return len(enc.encode(text))

def verbosity_report(response, reference, limit=2.0):
    ratio = tokens(response) / tokens(reference)
    return {
        "ratio": round(ratio, 2),
        "excess_tokens": tokens(response) - tokens(reference),
        "too_verbose": ratio > limit,
    }

def length_bias(lengths, judge_scores):
    rho, p_value = spearmanr(lengths, judge_scores)
    return round(rho, 2), round(p_value, 4)

if __name__ == "__main__":
    reference = "Yes, the store is open today until 9 PM."
    response = ("Thanks for reaching out! Yes, the store is open today. "
                "Our timings are 10 AM to 9 PM. We look forward to seeing you, "
                "and do let us know if there is anything else we can help with.")
    print(verbosity_report(response, reference))

    lengths = [40, 55, 80, 120, 150, 200, 260, 310]
    judge_scores = [3, 3, 4, 4, 4, 5, 5, 5]
    rho, p_value = length_bias(lengths, judge_scores)
    print("Length vs judge score Spearman rho:", rho, "p =", p_value)

```

Output:

```text
{'ratio': 3.83, 'excess_tokens': 34, 'too_verbose': True}
Length vs judge score Spearman rho: 0.94 p = 0.0004
```

### 7.2 Code explanation

- tokens counts with the o200k_base tokenizer used by recent OpenAI models. Use your own model's tokenizer when you can because token counts differ between tokenizers.
- verbosity_report returns the ratio and the excess tokens and a flag when the ratio passes the limit for that question type.
- length_bias uses a Spearman rank correlation. A rho close to 1 with a small p value means the judge gives higher scores to longer answers. In this sample the judge is strongly length biased so any judged comparison should control for length.

### 7.3 Best coding practices

- Write reference answers that are minimal but complete so the ratio does not punish needed detail.
- Set the limit per question type rather than one global number.
- Run the length bias check whenever you adopt a new judge model or rubric.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken counts tokens for OpenAI models and Hugging Face tokenizers do the same for open models.
- pandas and scipy give per type summaries and correlation checks in a few lines.
- AlpacaEval 2.0 reports a length-controlled win rate that corrects for the judge's preference for longer outputs.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course often report output length next to quality metrics. promptfoo can also assert on cost and latency per test case which catches verbose regressions.

### 8.3 Tools

Cost Monitoring tools from the Deployment and LLMOps course link a rising ratio to rising spend. Tracing tools such as LangSmith and Langfuse record token usage for every call so you can compute ratios on production traffic.

### 8.4 When to use each

Use Conciseness for a judged view of padding. Use Verbosity Evaluation when you need a number to trend and alert on. Use the length bias check before trusting any judged comparison between prompts or models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an objective number instead of an impression.
- Cheap enough to run on every response and easy to trend.
- Exposes judges that reward length so prompt comparisons stay fair.

### 9.2 Drawbacks

- Reference answers take effort to write and need updating when policies change.
- A low ratio does not mean a good answer. A short wrong answer still scores well.
- Token counts depend on the tokenizer so numbers are not comparable across model families.

### 9.3 Trade-offs

Verbosity evaluation trades some effort in establishing a fair minimum length for a concrete genuinely trackable metric over time.

### 9.4 Common mistakes

- Setting an artificially strict minimum length unfairly penalizing a genuinely needed level of detail.
- Optimizing purely for a low verbosity ratio without also checking correctness and completeness.

---

## 10. Best Practices

### 10.1 Industry standards

Public leaderboards now correct for length. AlpacaEval 2.0 uses a length-controlled win rate and LMArena added style control that adjusts for answer length and formatting. Internal evals should do the same when comparing prompts or models.

### 10.2 Optimization techniques

Write reference answers for the top question types and reuse them. Use the median length of past approved answers as a fallback reference for the rest.

### 10.3 Performance recommendations

Always pair verbosity numbers with correctness and completeness so the team is never rewarded for cutting needed information.

---

## 11. Real Company Usage

### 11.1 LMSYS MT-Bench study

The 2023 paper that introduced MT-Bench and Chatbot Arena (Zheng and others) documented verbosity bias. LLM judges often preferred a longer answer even when it added no new information.

### 11.2 AlpacaEval 2.0

AlpacaEval 2.0 from Stanford introduced a length-controlled win rate in 2024. It uses a regression to estimate what the win rate would be if the model's answers had the same length as the baseline's.

### 11.3 LMArena style control

In 2024 the Chatbot Arena team (now LMArena) added style control to its leaderboard. It separates the effect of answer length and markdown formatting from the effect of content quality on human votes.

### 11.4 NVIDIA HelpSteer2

NVIDIA's HelpSteer2 dataset rates each response on separate attributes including helpfulness and correctness and verbosity. Keeping verbosity as its own label lets reward models learn quality without simply learning to prefer length.

### 11.5 Production architecture

A typical setup stores token counts for every response and computes ratios against reference lengths per question type. It shows median and 90th percentile next to cost and runs a length bias check on any judge used for comparisons.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a verbosity tracker for an insurance support bot.

### 12.2 Step-by-step implementation

1. Write minimal complete reference answers for the 20 most common questions.
2. Collect five bot answers per question and count tokens for each answer and its reference.
3. Compute ratio and excess and summarise the median and 90th percentile per question type.
4. Score the same answers with an LLM judge and run the Spearman length bias check.
5. Fix the prompt for the worst question type and show the new distribution.

### 12.3 Production-ready approach

In production compute ratios on a daily sample and block releases that raise the median ratio for any key question type by more than a set amount.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a prompt or model change that quietly adds a closing summary and an outdated reference answer that makes good answers look verbose. Mixing tokenizers between response and reference is another.

### 13.2 Debugging techniques

When the ratio rises compare old and new answers for the same question side by side. The added part is usually a repeated pattern such as a summary or a disclaimer that you can trace to one prompt line.

### 13.3 Monitoring

Monitor the median and 90th percentile ratio per question type and output tokens per request. Alert on step changes after deployments.

### 13.4 Logging

Log input and output token counts and the model version and prompt version with each response so ratios can be recomputed later.

### 13.5 Security

Count required disclosures in the reference answer so they are never pushed out to lower the ratio.

### 13.6 Cost optimization

Every excess output token is paid for and adds generation time. Cutting the median ratio on a high traffic question type is often the cheapest cost saving available.

---

## 14. Summary

### 14.1 Key takeaways

- Verbosity Evaluation measures response length against a reference using the ratio and excess tokens.
- Look at medians and percentiles per question type rather than one average.
- Check judges for length bias and use length-controlled comparisons.

### 14.2 Important points to remember

- Write minimal but complete reference answers.
- Always pair verbosity numbers with correctness and completeness checks.
- The next lesson covers Information Density which measures how much useful content fits into each unit of length.

### 14.3 Quick revision

Verbosity Evaluation turns the feeling of a long answer into a ratio you can trend and alert on. It also checks that judges are not rewarding length. The next lesson covers Information Density which measures how much useful content fits into each unit of length.

