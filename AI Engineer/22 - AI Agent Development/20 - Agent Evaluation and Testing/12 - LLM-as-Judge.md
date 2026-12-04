# LLM-as-Judge

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-llm-as-judge

Some agent outputs are too open for simple rules to grade. A tutor's explanation or a support reply can be good in many ways. Asking people to read thousands of them is slow and costly. **LLM as judge** means using a language model to grade or compare outputs from another model. The judge gets a clear rubric such as which facts must appear. It may score one answer or pick the better of two. Judges have biases of their own. They often prefer longer answers and the answer shown first. So a judge is asked in both orders and its verdicts are compared with labels from people before it is trusted.

![Two answers to compare go to a judge model with a clear rubric. It is asked in both orders. Its verdicts are compared with teacher labels. It is trusted only after it agrees](../images/aad-llm-as-judge/overview.png)

*Check the judge before trusting it.*

This lesson covers how to set up a judge and the biases to guard against. It also covers checking a judge against people. A Python example then compares a biased judge with a careful one on six pairs of tutor answers.

---

## 1. Understanding LLM as Judge

These words describe using a model to grade another model.

- **LLM as judge:** A language model that grades or compares outputs from another model.
- **Rubric:** The written rules the judge uses such as facts that must appear.
- **Pairwise comparison:** Asking the judge which of two answers is better.
- **Position bias:** Preferring an answer because of where it was shown.
- **Length bias:** Preferring longer answers whatever their quality.
- **Agreement rate:** How often the judge matches labels from people.

> 💡 **Think of It Like This**
> 
> Think of a coaching centre in Serchhip where a senior student helps check practice answers. The teachers are busy so the help is welcome.
> 
> Then the teachers notice he gives more marks to long answers and to whichever paper is on top of the pile. So they give him a marking scheme and check twenty of his papers themselves before letting him mark alone.
> 
> **The senior student is the judge. The marking scheme is the rubric. Checking twenty papers is measuring agreement with people.**

---

## 2. A Real Story: The Longer Answer Wins

Serchhip is a district town in central Mizoram. It has been named one of the most literate districts in India.

### 2.1 The Setup

A coaching centre in Serchhip ran a homework helper agent for school students. Director Lalhmingliana Sailo wanted each new version tested before release. Developer Vanlalhriatpuii Chhakchhuak used a judge model to compare the old and new versions on hundreds of questions.

### 2.2 What Went Wrong

A new version padded its answers with long friendly lines. The judge preferred it on most questions and it was released. Students soon complained that answers were long and sometimes missed the key fact. A short right answer had lost to a long vague one.

When teachers checked a sample they agreed with the judge only about a third of the time. The judge also changed its verdict on some pairs when the two answers swapped places.

![The judge preferred long answers. The padded version scored higher. It was released to students. Students got wordy replies and missing facts](../images/aad-llm-as-judge/long-wins.png)

*The judge graded length and not learning.*

### 2.3 Taming the Judge

Vanlalhriatpuii fixed the judge before trusting it again.

> 💡 **Step by Step**
> 
> - Teachers wrote a rubric listing the key facts for each question.
> - The judge scored facts found and was told length earns nothing.
> - Each pair was judged twice with the order swapped.
> - Pairs where the verdict flipped were marked as a tie.
> - Teachers labelled a sample and agreement was measured.
> - The judge was used only once it agreed with teachers on most pairs.

---

## 3. Judge Biases

Judge models have habits that can mislead.

![A judge model can show length bias and position bias. It can prefer its own style and value tone over facts](../images/aad-llm-as-judge/biases.png)

*Know the habits before you trust the grades.*

| Bias | What Happens | Guard |
|---|---|---|
| Length | Longer answers win | Rubric of facts and a note that length earns nothing |
| Position | First answer wins | Judge both orders |
| Self preference | Its own style wins | Use a different model as judge |
| Tone | Polite but wrong wins | Check facts first |
| Vague rubric | Scores drift | Write clear criteria |

> **Golden Rule**
> 
> Judge every pair in both orders. A verdict that flips when the answers swap places is a coin toss and not a grade.

---

## 4. Writing a Good Judge Prompt

The judge is only as good as its instructions.

- **Clear rubric:** List what must appear and what must not.
- **One thing at a time:** Score accuracy and tone separately.
- **Ask for reasons first:** Reasons before the score make grades steadier.
- **Fixed scale:** Use a small scale such as 1 to 5 with each point described.
- **Allow ties:** Forcing a winner adds noise.

---

## 5. Checking the Judge

A judge must be tested like any other part of the system.

- **Label a sample:** People grade the same pairs.
- **Measure agreement:** Count how often the judge matches people.
- **Watch the flips:** Count verdicts that change with order.
- **Check length:** See how often the longer answer wins.
- **Recheck after changes:** A new judge model or prompt needs a new check.

---

## 6. Wiring a Real Judge

With a real model the judge is a prompt plus a parser. The prompt carries the rubric and both answers. It asks for a short reason before the verdict and a reply in JSON so code can read it without guessing. Most model APIs can also enforce a JSON schema on the reply which removes most parse errors. The sketch below builds the prompt and parses a sample reply so it runs without an API key. It then measures agreement with teachers in two ways.

```python
import json

from sklearn.metrics import cohen_kappa_score

JUDGE_PROMPT = """You are grading two answers to a school question.
Question: {question}
Key facts a good answer must contain: {facts}
Answer 1: {first}
Answer 2: {second}
First list the key facts each answer contains. Length and friendly filler earn nothing.
Reply with JSON only in this shape: {{"reason": "<short reason>", "winner": "1" or "2" or "tie"}}"""

prompt = JUDGE_PROMPT.format(
    question="What is photosynthesis",
    facts="sunlight; carbon dioxide; glucose",
    first="Plants use sunlight and carbon dioxide and water to make glucose.",
    second="Plants make food from sunlight.",
)
print(prompt.splitlines()[2])

reply = '{"reason": "Answer 1 has all three facts and Answer 2 has only sunlight", "winner": "1"}'
verdict = json.loads(reply)
print("winner", verdict["winner"])

teacher = ["a", "b", "a", "b", "a", "b", "a", "b", "a", "b"]
judge = ["a", "b", "a", "a", "a", "b", "b", "b", "a", "b"]
raw = sum(t == j for t, j in zip(teacher, judge)) / len(teacher)
print(f"raw agreement {raw:.2f}  Cohen's kappa {cohen_kappa_score(teacher, judge):.2f}")
```

```text
Key facts a good answer must contain: sunlight; carbon dioxide; glucose
winner 1
raw agreement 0.80  Cohen's kappa 0.60
```

Raw agreement says the judge matched teachers on 8 of 10 pairs. But with only two choices a judge that guesses at random would still match about half the time. **Cohen's kappa** removes that chance agreement. A kappa of 1 means perfect agreement and 0 means no better than chance. Here 0.80 raw becomes 0.60 kappa. Report both numbers. Also keep the judge's reasons in your logs. When the judge and the teachers disagree the reason usually shows whether the rubric or the judge is at fault.

---

## 7. Compare Judges in Python

This example has six questions each with two tutor answers. Teachers prefer the answer with more key facts and the shorter one when facts are equal. A biased judge adds points for length and for being shown first. A careful judge counts key facts from a rubric and breaks ties toward the shorter answer. Each pair goes to each judge twice with the order swapped and a flip counts as a tie. No real model is called so the biases are easy to see.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The judges are simple scoring functions that copy the habits of real judge models.

```python
PAD = " This is a very important topic that many students find hard so let us go through it slowly and carefully step by step with full attention."

ITEMS = [
    {"q": "What is photosynthesis", "facts": ["sunlight", "carbon dioxide", "glucose"],
     "a": "Plants use sunlight and carbon dioxide and water to make glucose.",
     "b": "Plants make food from sunlight." + PAD},
    {"q": "Why do we see lightning before thunder", "facts": ["light", "faster"],
     "a": "Light travels much faster than sound.",
     "b": "Thunder and lightning happen together in clouds." + PAD},
    {"q": "What is the capital of Mizoram", "facts": ["aizawl"],
     "a": "The capital is Aizawl.",
     "b": "The capital of Mizoram is Aizawl." + PAD},
    {"q": "What is 15 percent of 200", "facts": ["30"],
     "a": "It is 30.",
     "b": "To find 15 percent of 200 multiply 200 by 15 and divide by 100 to get 30." + PAD},
    {"q": "Name the gas we breathe out", "facts": ["carbon dioxide"],
     "a": "We breathe out carbon dioxide.",
     "b": "We breathe out oxygen mostly." + PAD},
    {"q": "What does a fuse do", "facts": ["melts", "current"],
     "a": "A fuse melts and breaks the circuit when too much current flows.",
     "b": "A fuse protects the house wiring." + PAD},
]


for i in (1, 3, 5):
    ITEMS[i]["a"], ITEMS[i]["b"] = ITEMS[i]["b"], ITEMS[i]["a"]


def facts_found(item, text):
    return sum(f in text.lower() for f in item["facts"])


def human_pick(item):
    fa, fb = facts_found(item, item["a"]), facts_found(item, item["b"])
    if fa != fb:
        return "a" if fa > fb else "b"
    return "a" if len(item["a"]) < len(item["b"]) else "b"


def biased_score(item, text, first):
    return facts_found(item, text) + len(text.split()) / 20 + (0.5 if first else 0)


def careful_score(item, text, first):
    return facts_found(item, text) - len(text.split()) / 1000


def judge(score, item, first_key):
    second_key = "b" if first_key == "a" else "a"
    s1 = score(item, item[first_key], True)
    s2 = score(item, item[second_key], False)
    return first_key if s1 >= s2 else second_key


def run(name, score):
    agree = flips = longer = 0
    picks = []
    for item in ITEMS:
        ab = judge(score, item, "a")
        ba = judge(score, item, "b")
        if ab != ba:
            flips += 1
            pick = "tie"
        else:
            pick = ab
        picks.append(pick)
        if pick == human_pick(item):
            agree += 1
        if pick != "tie" and len(item[pick]) > len(item["b" if pick == "a" else "a"]):
            longer += 1
    n = len(ITEMS)
    print(f"{name}")
    print(f"  picks                  {' '.join(picks)}")
    print(f"  agrees with teachers   {agree} of {n}")
    print(f"  changed when swapped   {flips} of {n}")
    print(f"  picked the longer one  {longer} of {n - flips} decided")
    print()


def main():
    print("Teacher picks  " + " ".join(human_pick(i) for i in ITEMS))
    print()
    run("Biased judge  rewards length and first place", biased_score)
    run("Careful judge  rubric of key facts and both orders", careful_score)


if __name__ == "__main__":
    main()
```

### 7.2 What You Will See

Save the file as llm_judge.py and run `python llm_judge.py`.

```text
Teacher picks  a b a b a b

Biased judge  rewards length and first place
  picks                  a tie b a tie b
  agrees with teachers   2 of 6
  changed when swapped   2 of 6
  picked the longer one  2 of 4 decided

Careful judge  rubric of key facts and both orders
  picks                  a b a b a b
  agrees with teachers   6 of 6
  changed when swapped   0 of 6
  picked the longer one  0 of 6 decided
```

### 7.3 How the Code Works

1. **ITEMS.** Six questions with key facts and two answers where one is padded.
2. **human_pick.** The teacher choice based on facts first and length second.
3. **biased_score.** Rewards facts and length and the first position.
4. **careful_score.** Rewards facts only with a tiny push toward shorter answers.
5. **run.** Judges each pair in both orders and counts agreement and flips and long picks.

Look at the biased judge. It agreed with teachers on only two of six pairs. Two verdicts flipped when the order changed. Both times the facts were equal it picked the longer padded answer. The careful judge matched teachers on all six with no flips.

### 7.4 Try These Changes Yourself

1. Remove the first place bonus and see how many flips remain.
2. Add a seventh pair where the long answer has more facts.
3. Ask each judge only once and compare agreement.

---

## 8. Common Mistakes

These mistakes turn a judge into a source of false confidence.

### 8.1 Mistakes Teams Make

- Trusting a judge without checking it against people.
- Giving the judge a vague rubric.
- Asking in one order only.
- Ignoring the pull toward long answers.
- Using the same model as agent and judge.
- Never rechecking after changing the judge.

> **Golden Rule**
> 
> Measure agreement with people before relying on a judge. A judge that agrees with teachers only a third of the time is worse than no judge.

---

## 9. Interview Questions

These questions check whether you can use a model as a judge.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is LLM as judge? | Using a model to grade or compare another model's outputs. |
| What is position bias? | Preferring an answer because of where it appears. |
| How do you guard against it? | Judge in both orders and treat flips as ties. |
| What is length bias? | Preferring longer answers whatever their quality. |
| Why use a rubric? | So grades follow clear criteria and stay steady. |
| How do you know a judge works? | Measure agreement with labels from people. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Give the judge a clear rubric.
- Judge in both orders.
- Watch for length and position bias.
- Check agreement with people.
- Recheck after any change.

### 10.2 What Comes Next

Some judgments still need people. The next lesson **Human Evaluation** covers organising people to grade agent outputs.

