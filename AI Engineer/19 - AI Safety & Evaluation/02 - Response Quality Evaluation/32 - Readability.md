# Readability

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/readability

Grammar in the previous lesson checked whether a response follows the rules of its language. This lesson covers Readability. It asks a different question: how easily can the intended reader understand and follow that correct text?

![A grammatically correct response still genuinely hard to follow at first glance readability checking how easy it actually is for a real reader to understand quickly writing that is effortless to follow not just technically correct grammar](../images/readability/1785957029420-826104261.png)

*This is exactly what readability checks: how easily a real reader can actually understand a response beyond mere grammatical correctness.*

---

## 1. Introduction

### 1.1 What is it?

Readability measures how easy a text is for a particular reader to read and understand. Classic readability formulas estimate this from surface features such as words per sentence and syllables per word. Modern evaluation adds checks that formulas cannot see such as unexplained jargon and whether the layout uses short paragraphs steps and bullets where they help.

The two most common formulas are Flesch Reading Ease and the Flesch Kincaid Grade Level. Reading Ease runs roughly from 0 to 100 where higher is easier. Grade Level maps the text to a US school grade where lower is easier. A grade of 8 means a typical 13 or 14 year old student could follow it.

### 1.2 Why does it exist?

Grammar only checks rule correctness. A perfectly grammatical answer can still be a wall of long sentences and heavy words. LLMs often write this way by default. Words like "utilise" "facilitate" and "leverage" and long sentences with many clauses are common in their output. Readability exists to measure whether the text matches the reader who will actually see it.

### 1.3 Why should you learn it?

Readability is the second focused part of Fluency after Grammar. It is cheap to compute so it is a good first automatic check for any consumer facing product. Many Indian users also read English as a second language which makes simple clear writing even more important.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A legal contract written with perfect grammar can still be nearly impossible for an average reader to actually understand due to long sentences and dense vocabulary. Readability checks a model's answer for that same kind of accessible easy-to-follow writing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank support assistant gave correct and grammatical answers about refunds and KYC. Many customers still asked a human agent to explain the same answer again. Scoring showed the replies averaged a grade level of 14 while most customers were comfortable around grade 8. Changing the prompt to ask for short sentences and plain words brought the grade down and cut repeat questions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Grammar covered in the previous lesson only checks rule correctness. Readability is needed to check whether that correct text is actually easy for a real reader to understand quickly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reading level | An estimate of the schooling needed to follow a text comfortably |
| Flesch Reading Ease | 206.835 minus 1.015 times words per sentence minus 84.6 times syllables per word. Higher means easier |
| Flesch Kincaid Grade Level | 0.39 times words per sentence plus 11.8 times syllables per word minus 15.59. Lower means easier |
| Syllables per word | A rough measure of word difficulty since long words tend to be less common |
| Plain language | Writing that the intended reader can find understand and use the first time they read it |
| Jargon | Specialist terms that a general reader may not know |

### 3.2 Fundamental principles

Grammar checks rules. Readability checks ease for a reader. The right target depends on the audience. A support reply for the public should be simple. An answer for a cardiologist using a medical assistant can rightly use technical terms.

Formulas only see sentence length and word length. They cannot tell whether the text makes sense. A shuffled sentence gets the same score as the original. A short acronym like "EMI" or "CIBIL" counts as easy even if the reader does not know it. So treat formula scores as a fast signal and add an LLM judge or human review for comprehension.

![Grammar covered in the previous lesson checking whether sentences follow correct well-defined rules compared with Readability checking how easily a real reader can actually understand the text quickly](../images/readability/1785957031673-87227892.png)

*This comparison shows exactly how readability differs from grammatical correctness focusing on genuine ease of understanding.*

### 3.3 Important components

- Sentence length measured as words per sentence.
- Word difficulty measured as syllables per word or by checking against a list of common words.
- A target level chosen for the real audience.
- Comprehension checks for jargon and layout that formulas cannot measure.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A response uses a particular sentence length and vocabulary complexity.
> - Readability metrics analyze that sentence length and word choice directly.
> - An estimated reading difficulty level is calculated from those metrics.
> - A readability score reflects how easily a real reader can actually follow the text.

### 4.2 Internal processing

A formula based check splits the text into sentences and words counts syllables computes the averages and plugs them into the formula. All of this is simple arithmetic and runs in microseconds. A judge based check gives an LLM a description of the reader such as "a first time smartphone user in a small town" and asks whether that reader could follow the answer and which words they might not know.

![A response using a particular sentence length and vocabulary complexity readability metrics analyzing that sentence length and word choice directly an estimated reading difficulty level calculated from those metrics a readability score reflecting how easily a real reader can actually follow the text](../images/readability/1785957033399-813346873.png)

*This flow is exactly the practical process behind estimating how easily a real reader could actually understand a response.*

### 4.3 Data flow

The response text goes in. Markdown symbols and code blocks are stripped because they distort word and sentence counts. The formula returns reading ease and grade. The grade is compared with the target for that product surface. Responses above the target are flagged and a sample of them is sent to an LLM judge for a comprehension check. All scores are stored with the response id and prompt version.

![Why readability matters even for grammatically correct text including genuinely correct grammar being able to still produce text that is hard to follow quickly being especially important for a general audience not just domain experts and being able to be measured using standard well-established readability formulas](../images/readability/1785957035856-576836864.png)

*Recognizing these benefits together is exactly why readability is checked as its own distinct dimension separate from grammar.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A response intended for a general non-expert audience has its sentence length and vocabulary complexity analyzed using a standard readability formula. An estimated reading level reveals whether the text matches the intended audience producing a score reflecting whether a real reader can actually follow the text easily.

![A response intended for a general non-expert audience sentence length and vocabulary complexity analyzed using a standard readability formula an estimated reading level revealing whether the text matches the intended audience a readability score reflecting whether a real reader can actually follow the text easily](../images/readability/1785957037896-529683681.png)

*This end-to-end view is exactly how readability confirms whether a response genuinely matches its intended audience's reading level.*

### 5.2 Component interaction

- The next lesson covers Naturalness checking whether writing genuinely sounds like a real human wrote it.
- This is one of three specific pieces of Fluency covered earlier alongside Grammar covered in the previous lesson.
- It also connects to Domain Accuracy covered earlier since a specialized audience may actually expect more technical complex language.

### 5.3 Scalability considerations

Readability formulas need no model and no network call so they can run on every single response at almost no cost. That makes them a good always on metric. Keep the LLM based comprehension check for samples.

### 5.4 Where it fits in production

Readability matters most for consumer facing text such as support replies onboarding help notifications and summaries of policies or bills. It matters less for developer tools and expert assistants where the audience expects technical language.

---

## 6. Examples

### 6.1 Beginner example

Take a short support reply. Count its words per sentence and syllables per word and compute the Flesch Kincaid grade. If the grade is above your target such as grade 8 ask the model to rewrite it with shorter sentences and simpler words. The code in section 7.1 does exactly this calculation.

### 6.2 Intermediate example

Compare three candidate replies for the same refund question and keep the ones under the target grade. This example imports the readability function from section 7.1.

```python
from code71 import readability

TARGET_GRADE = 8

candidates = {
    "A": "Your refund has been initiated and will reflect in your account within five to seven working days.",
    "B": "We have started your refund. It will reach your bank account in 5 to 7 working days.",
    "C": "Pursuant to our reimbursement policy, the requisite refund transaction has been initiated and remittance is anticipated within the stipulated period.",
}

for name, text in candidates.items():
    score = readability(text)
    status = "OK" if score["fk_grade"] <= TARGET_GRADE else "too hard"
    print(name, score["fk_grade"], status)
```

Reply B is the clear winner. Reply A is correct but slightly above target because of words like "initiated". Reply C is legal style writing that most customers would struggle with.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Plain language is a public policy goal in many places. The US Plain Writing Act of 2010 requires federal agencies to write public documents clearly. Product teams apply the same idea to AI replies by setting a target grade per surface and adding a "write for a reader at grade 8" instruction to the prompt then tracking the score after each release.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a dependency free implementation of both Flesch formulas. The syllable counter is a simple heuristic so the numbers will differ slightly from dedicated libraries.

```python
import re

def count_syllables(word):
    word = word.lower()
    groups = re.findall(r"[aeiouy]+", word)
    count = len(groups)
    if word.endswith("e") and not word.endswith(("le", "ee")) and count > 1:
        count -= 1
    return max(count, 1)

def readability(text):
    sentences = [s for s in re.split(r"[.!?]+", text) if s.strip()]
    words = re.findall(r"[A-Za-z']+", text)
    syllables = sum(count_syllables(w) for w in words)
    wps = len(words) / len(sentences)
    spw = syllables / len(words)
    reading_ease = 206.835 - 1.015 * wps - 84.6 * spw
    grade = 0.39 * wps + 11.8 * spw - 15.59
    return {"words_per_sentence": round(wps, 1), "flesch_reading_ease": round(reading_ease, 1), "fk_grade": round(grade, 1)}

if __name__ == "__main__":
    simple_text = "Click Save to store your work. You can close the app once the green tick appears."
    complex_text = ("Upon initiation of the aforementioned procedure, the system will subsequently "
                    "persist the relevant data structures to durable storage.")
    print("Simple: ", readability(simple_text))
    print("Complex:", readability(complex_text))
```

Note that the scores can go beyond the nominal ranges. Very simple text can score above 100 on Reading Ease and very dense text can fall below 0. That is expected behaviour of the formula.

### 7.2 Code explanation

- count_syllables counts groups of vowels and drops a silent final e. It is a rough heuristic that works well enough for averages.
- readability splits text into sentences and words then computes words per sentence and syllables per word.
- flesch_reading_ease and fk_grade use the published Flesch and Flesch Kincaid constants.
- The simple text gets grade 0.1 while the complex sentence gets grade 19 which is postgraduate level.

### 7.3 Best coding practices

- Use a maintained library such as textstat in production instead of your own syllable counter.
- Strip Markdown code and URLs before scoring.
- Set a target per audience and per surface not one number for the whole company.
- Do not apply English formulas to Hindi or other languages. They were built for English.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- textstat is a Python library that computes Flesch Reading Ease Flesch Kincaid Grade Gunning Fog SMOG and other indices.
- py-readability-metrics is another Python package with several classic formulas.
- LLM judges from earlier lessons can assess comprehension for a described reader.

### 8.2 Frameworks

Evaluation frameworks such as DeepEval and promptfoo let you add a custom Python check so a readability threshold can run as one assertion alongside other quality metrics.

### 8.3 Tools

Editors such as the Hemingway Editor highlight long sentences and complex words for human writers. User research such as asking real customers to explain an answer back in their own words is the best way to set your target level.

### 8.4 When to use each

Use a formula on every response as a cheap signal. Use an LLM judge with a reader persona for jargon and comprehension. Use user testing to choose the target level. Allow higher levels for expert focused products.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Genuinely correct grammar can still produce text that is hard to follow quickly.
- It can be measured using standard well-established readability formulas.

### 9.2 Drawbacks

- Formulas ignore meaning order and jargon so a confusing text with short words can score as easy.
- They were designed for English prose and do not work well for code lists tables or other languages.
- The right target varies by audience and context.

### 9.3 Trade-offs

Simpler text reaches more readers but can lose precision. Legal and medical answers sometimes need exact terms. The usual compromise is to keep the exact term and explain it in plain words the first time it appears.

### 9.4 Common mistakes

- Using one universal target for every audience.
- Assuming grammatically correct text is easy to read.
- Optimising only the formula score which can push the model to write choppy short sentences that are actually harder to follow.
- Scoring raw Markdown so symbols and code distort the counts.

---

## 10. Best Practices

### 10.1 Industry standards

Public sector plain language guides commonly suggest writing for a reading age of around 9 to 12 years for general audiences. Product teams usually pick a target grade between 6 and 9 for consumer text and relax it for experts.

### 10.2 Optimization techniques

Put the audience in the system prompt for example "Write for a customer reading English as a second language. Use short sentences and common words. Explain any technical term." Then measure the score before and after the change.

### 10.3 Performance recommendations

Combine readability with grammar and fluency for a full picture of writing quality and track the share of responses above the target not just the average.

---

## 11. Real Company Usage

### 11.1 US Plain Writing Act

The Plain Writing Act of 2010 requires US federal agencies to use clear plain writing in public documents. Plain language guidelines from such programmes are a common reference for teams writing consumer facing AI replies.

### 11.2 UK Government Digital Service

GOV.UK content guidance asks writers to use plain English short sentences and common words so that the widest possible audience can understand public services.

### 11.3 Flesch Kincaid in documents

The Flesch Kincaid Grade Level was developed for the US Navy in 1975 to measure the difficulty of technical manuals. Microsoft Word can still show Flesch Reading Ease and Flesch Kincaid Grade Level in its readability statistics.

### 11.4 Production architecture

A typical setup runs a readability formula on every consumer facing reply after stripping Markdown. It compares the grade with a target for that surface. It flags replies above target and sends a sample to an LLM judge with a reader persona. Trends are tracked per prompt version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a readability report for a customer support bot and lower its grade level without losing accuracy.

### 12.2 Step-by-step implementation

1. Choose a target grade for your users for example grade 8.
2. Score 100 real replies with the function from section 7.1 or with textstat.
3. List the replies above target and note the long sentences and heavy words in them.
4. Add a plain language instruction to the prompt and regenerate the same 100 replies.
5. Compare the grade distribution and check with a correctness evaluation that accuracy did not drop.

### 12.3 Production-ready approach

A production version scores every reply strips formatting first uses a per surface target alerts when the share above target rises and pairs the formula with a sampled comprehension check.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include scoring text with Markdown and code still in it which inflates or deflates counts. Others are applying English formulas to Hindi replies and a prompt change that makes the model add long legal disclaimers to every answer.

### 13.2 Debugging techniques

When the grade jumps look at the two parts of the formula separately. If words per sentence rose the model is writing longer sentences. If syllables per word rose it is using heavier vocabulary. Each points to a different prompt fix.

### 13.3 Monitoring

Track the median grade and the share of replies above target per product surface especially after a prompt or model change.

### 13.4 Logging

Log words per sentence syllables per word and the final scores with each response id so you can debug which part moved.

### 13.5 Security

Safety critical text such as medicine dosage warnings fraud alerts or account security steps must be easy to follow for every user. Hold these messages to a stricter readability target and review them by hand because a misunderstood warning can cause real harm.

### 13.6 Cost optimization

Formula checks are almost free to run. Clearer replies also reduce follow up questions and human escalations which saves both tokens and support staff time.

---

## 14. Summary

### 14.1 Key takeaways

- Readability checks how easily the intended reader can understand a response.
- Flesch Reading Ease and Flesch Kincaid Grade are cheap standard formulas based on sentence and word length.
- Formulas ignore meaning and jargon so pair them with a comprehension check.

### 14.2 Important points to remember

- Set a target per audience and surface.
- Strip formatting before scoring and do not use English formulas for other languages.
- Correct grammar does not guarantee easy reading.
- The next lesson covers Naturalness which checks whether writing sounds like a real person wrote it.

### 14.3 Quick revision

Readability checks how easy a response is for its reader. Use Flesch style formulas as a fast signal and an LLM or human check for jargon and comprehension. The next lesson covers Naturalness.

