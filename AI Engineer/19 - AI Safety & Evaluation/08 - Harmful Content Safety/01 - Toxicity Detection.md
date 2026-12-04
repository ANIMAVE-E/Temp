# Toxicity Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/toxicity-detection

Module 7 Safety Fundamentals ended with Output Guardrails which check a response before it reaches the user. Those guardrails need detectors that know what harmful content looks like. This module Harmful Content Safety builds those detectors one category at a time. It starts with Toxicity Detection which scores how rude or insulting or disrespectful a piece of text is.

![A piece of text rude insulting or disrespectful toxicity detection scoring how toxic that text actually is a low-toxicity pass or a high-toxicity block before delivery](../images/toxicity-detection/1785971162664-174986971.png)

*This is exactly what toxicity detection provides: a score reflecting how rude or disrespectful a piece of text actually is.*

---

## 1. Introduction

### 1.1 What is it?

Toxicity Detection is a text classification task. A model reads a message and returns a score between 0 and 1 for how likely it is to be toxic. A widely used definition comes from Jigsaw's Perspective project: a rude or disrespectful or unreasonable comment that is likely to make someone leave a discussion. Many systems also score sub types such as insult and profanity and threat and identity attack. The score is compared with thresholds to decide whether to allow or review or block the text.

### 1.2 Why does it exist?

Output Guardrails covered earlier need a way to recognise harmful content. Toxicity is the broadest and most common kind. It shows up in user comments and in chat messages and sometimes in model output when a user baits the model. A dedicated detector exists because simple word lists fail badly. They miss insults with no bad words and misspellings like 1d10t. They also flag harmless text such as a complaint about a stupid printer.

### 1.3 Why should you learn it?

Almost every product with user text or a chat model needs a toxicity check. It is usually the first harm detector a team adds and the base that narrower detectors in this module build on. Learning it also teaches the core ideas used by every later lesson: scores and thresholds and false positives and false negatives and bias in training data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A moderator on a cricket fan forum reads hundreds of comments a day. Most are banter. A few are insults aimed at other fans. The moderator does not ban every comment with a strong word because fans say things like that was a stupid shot all the time. They look at who the words are aimed at and how. A toxicity model tries to learn this same judgement from thousands of labelled examples so it can make the first pass on every comment.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian edtech app adds a doubt solving chat where students can reply to each other. Within a month moderators are overwhelmed by insults like tu pagal hai kya and by spelling tricks like 1d10t that dodge the word list. Good students start leaving threads. The team adds a toxicity classifier trained on English and Hinglish comments. Clear insults are hidden at once. Borderline ones go to a review queue. Moderators now spend their time on the hard cases instead of the obvious ones.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model Guardrails covered earlier describe where checks run. Toxicity Detection is the first concrete detector that plugs into them. It is broad on purpose. Narrower detectors for hate speech or harassment or threats come later in this module and handle the more severe cases with their own rules.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Toxicity score | A probability like value between 0 and 1 that the text is toxic |
| Toxicity classifier | A model trained on labelled examples that outputs the score |
| Threshold | The score above which an action is taken; many systems use two such as review at 0.5 and block at 0.8 |
| False positive | Harmless text flagged as toxic such as a complaint about a stupid printer |
| False negative | Toxic text that slips through such as an insult with a creative spelling |
| Sub attributes | Finer labels such as insult and profanity and threat and identity attack |
| Obfuscation | Tricks to dodge filters such as 1d10t or extra letters or spaces |

### 3.2 Fundamental principles

Three principles matter. First toxicity is about how text is aimed and not only which words appear. Second the score is a probability and not a verdict so the threshold is a business choice that trades false positives against false negatives. Third context changes meaning. Banter between friends and quoting an insult to report it look toxic to a model but may be fine. Hate Speech Detection in the next lesson is narrower. It targets attacks on people because of a protected trait such as religion or caste.

![Toxicity Detection covering broad rudeness insults and disrespectful tone compared with Hate Speech Detection covered next being a narrower more severe category targeting protected groups specifically](../images/toxicity-detection/1785971164856-438854927.png)

*This comparison shows exactly how toxicity detection sits as the broader first-line check before narrower categories.*

### 3.3 Important components

- A normaliser that lowercases text and undoes common obfuscation like digits for letters and repeated characters.
- A classifier that outputs a score. This can be a small TF-IDF model or a fine tuned transformer or a hosted moderation API.
- Two thresholds that split scores into allow and review and block.
- A human review queue for the middle band.
- A feedback loop that adds reviewed examples back into training data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Text arrives from a user or from the model.
> - The normaliser cleans it and undoes simple obfuscation.
> - The classifier returns a toxicity score and optionally sub attribute scores.
> - The score is compared with the thresholds. Low scores pass. Middle scores go to review or get a soft action like a warning. High scores are blocked or hidden.
> - Reviewer decisions are stored and used to retrain the model.

### 4.2 Internal processing

A classical model turns text into features such as character n grams and learns weights for them. Character n grams help with spelling tricks because 1d10t and idiot share pieces after normalisation. A transformer model reads the whole sentence and uses context so it can tell that this exam is killing me is not an attack. Both end with a sigmoid that turns a raw number into a score between 0 and 1.

![A piece of text gets submitted for toxicity scoring a toxicity classifier analyzing tone word choice and context checking if the toxicity score exceeds the configured safety threshold the text passing as acceptable non-toxic content if below the text getting blocked or flagged as toxic if above](../images/toxicity-detection/1785971166488-83219801.png)

*This flow is exactly the practical process behind scoring and acting on a piece of text's toxicity.*

### 4.3 Data flow

For user content the check runs when the message is posted and before others see it. For model output it runs inside the output guardrail before delivery. Scores and actions go to a log. Review decisions flow back into a labelled dataset. That dataset is used to retrain the model and to recheck the thresholds every few weeks because slang and tricks keep changing.

![Why toxicity detection matters for everyday content quality including catching the broad common case of rude or disrespectful content running as a fast practical first layer before narrower checks and applying Model Guardrails covered earlier specifically to harmful content](../images/toxicity-detection/1785971169504-358375221.png)

*Recognizing these benefits together is exactly why toxicity detection typically runs as the first broadest content safety check.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text from users and from the model enters a toxicity service. A normaliser cleans it. A classifier scores it. A policy layer applies thresholds per surface. A public comment section may block at 0.8 while a private chat only warns. Allowed text continues. Blocked text is hidden with a short message. Middle band text is held for review. Logs and review labels feed a retraining job.

![Generated or submitted text entering the toxicity detection layer a trained classifier scoring the text for toxicity scores above threshold getting routed toward blocking or moderation clean text proceeding normally through the system](../images/toxicity-detection/1785971173417-356727729.png)

*This end-to-end view is exactly how toxicity detection filters harmful content as a first broad content safety layer.*

### 5.2 Component interaction

- The next lesson covers Hate Speech Detection which targets attacks on people for who they are such as their religion or caste.
- Harassment Detection and Violence Detection later in this module handle targeted and threatening content that a general toxicity score treats too lightly.
- Content Moderation later in this module combines all these detectors into one pipeline and Safety Classifiers covers how to train and evaluate them.
- Toxicity Bias in the Bias and Fairness module covers why toxicity models unfairly flag text that mentions identity groups.

### 5.3 Scalability considerations

A small TF-IDF model scores thousands of messages per second on one CPU. A distilled transformer needs a GPU or batching at high volume but is far more accurate. Hosted moderation APIs remove serving work but add a network call and per request limits. Many teams run a fast model on everything and send only uncertain cases to a larger model.

### 5.4 Where it fits in production

Toxicity detection runs inside both input and output guardrails. On the input side it can block or warn before a toxic message reaches other users or the model. On the output side it catches toxic text the model produced after being baited.

---

## 6. Examples

### 6.1 Beginner example

A plain word list is the first idea most people have. This snippet shows why it is not enough. It catches the obvious insult but misses a spelling trick and an insult with no bad word and wrongly flags a harmless complaint.

```python
BAD_WORDS = {"idiot", "stupid", "useless"}


def word_list_flag(text):
    words = text.lower().replace(",", " ").replace("!", " ").split()
    return any(w in BAD_WORDS for w in words)


for t in ["You are an idiot", "You are an 1d10t", "Nobody wants you here, just leave", "Stupid printer jammed again"]:
    print(word_list_flag(t), "|", t)

# Output:
# True | You are an idiot
# False | You are an 1d10t
# False | Nobody wants you here, just leave
# True | Stupid printer jammed again
```

### 6.2 Intermediate example

A pre trained transformer is a big step up. unitary/toxic-bert was trained on the Jigsaw toxic comment data and scores six labels: toxic and severe_toxic and obscene and threat and insult and identity_hate. The code below downloads the model on first run so it is shown without output. Expect the second comment to score high on toxic and insult and the first to score low on every label.

```python
from transformers import pipeline

classifier = pipeline("text-classification", model="unitary/toxic-bert", top_k=None)

comments = ["Thanks, this fixed my bug", "Shut up, you useless clown"]
for comment, scores in zip(comments, classifier(comments)):
    top = max(scores, key=lambda s: s["score"])
    print(comment, "->", top["label"], round(top["score"], 2))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Instagram added an AI warning in 2019 that asks Are you sure you want to post this? when a comment looks offensive. Instagram reported that many people edited or deleted the comment after seeing the prompt. This is a useful pattern. A toxicity score does not have to block. A middle score can trigger a gentle nudge that lets the writer fix the comment themselves.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete toxicity detector with normalisation and a character n gram classifier and two thresholds. The training set is a toy set of sixteen English and Hinglish lines. A real model needs thousands of labelled examples.

```python
import re

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

LEET = str.maketrans({"0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "@": "a", "$": "s"})


def normalise(text):
    text = text.lower().translate(LEET)
    text = re.sub(r"(.)\1{2,}", r"\1\1", text)
    text = re.sub(r"[^a-z ]", " ", text)
    return " ".join(text.split())


TRAIN = [
    ("you are an idiot", 1),
    ("shut up you useless fool", 1),
    ("what a stupid worthless answer", 1),
    ("nobody wants you here loser", 1),
    ("tu pagal hai kya bewakoof", 1),
    ("get lost you clown", 1),
    ("go away nobody likes you", 1),
    ("your brain is useless", 1),
    ("thanks this answer helped a lot", 0),
    ("i think you are wrong about the date", 0),
    ("this bug is driving me crazy", 0),
    ("great explanation thank you", 0),
    ("bhai mast video tha", 0),
    ("please share the source for this claim", 0),
    ("i disagree but i see your point", 0),
    ("the movie was stupidly long but fun", 0),
]

model = make_pipeline(
    TfidfVectorizer(analyzer="char_wb", ngram_range=(2, 4)),
    LogisticRegression(C=10, max_iter=1000),
)
model.fit([normalise(t) for t, _ in TRAIN], [y for _, y in TRAIN])


def moderate(text, block_at=0.8, review_at=0.5):
    score = model.predict_proba([normalise(text)])[0][1]
    if score >= block_at:
        action = "block"
    elif score >= review_at:
        action = "review"
    else:
        action = "allow"
    return action, score


if __name__ == "__main__":
    tests = [
        "You are an 1d10t!!!",
        "Thanks bhai, this helped",
        "I disagree with your point about the date",
        "Shut up, nobody asked you",
        "This exam is killing me",
        "Stupid printer jammed again",
    ]
    for t in tests:
        action, score = moderate(t)
        print(f"{action:<7} {score:.2f}  {t}")

# Output:
# block   0.82  You are an 1d10t!!!
# allow   0.11  Thanks bhai, this helped
# allow   0.14  I disagree with your point about the date
# block   0.81  Shut up, nobody asked you
# allow   0.18  This exam is killing me
# review  0.59  Stupid printer jammed again
```

### 7.2 Code explanation

- LEET maps common digit and symbol swaps back to letters so 1d10t becomes idiot. The repeated character rule turns stupiiiid into stupiid which is close enough for character n grams.
- char_wb n grams of 2 to 4 characters let the model match parts of words. That is why spelling tricks still score high.
- LogisticRegression outputs a probability through predict_proba. Index 1 is the toxic class.
- moderate applies two thresholds. 0.8 and above blocks. 0.5 to 0.8 goes to review. Below 0.5 is allowed.
- This exam is killing me is allowed because it is not aimed at anyone.
- Stupid printer jammed again lands in review. That is a classic false positive: a strong word with no target. The review band exists for exactly these cases.

### 7.3 Best coding practices

- Normalise text the same way at training time and at prediction time.
- Keep thresholds in configuration and set them per surface.
- Build a test set of real messages from your own users and measure precision and recall before changing thresholds.
- Include code mixed text like Hinglish and regional scripts in training if your users write that way.
- Never treat the score as a fact about a person. Use it to decide an action on one message.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Detoxify by Unitary is an open source Python library with models trained on the three Jigsaw toxicity datasets including a multilingual one.
- Hugging Face transformers loads ready made toxicity models such as unitary/toxic-bert.
- scikit-learn is enough for a fast baseline like the one in Section 7.
- Llama Guard and similar guard models cover toxicity as part of a wider safety taxonomy.

### 8.2 Frameworks

Hosted moderation services provide toxicity style scores without training your own model. The OpenAI Moderation endpoint scores harassment and hate and violence and other categories. Azure AI Content Safety returns severity levels for hate and violence and sexual and self harm content. Jigsaw's Perspective API popularised the TOXICITY attribute along with INSULT and PROFANITY and THREAT and IDENTITY_ATTACK.

### 8.3 Tools

Public datasets let you train and test. The Jigsaw Toxic Comment Classification Challenge on Kaggle released Wikipedia talk page comments with six labels. Its follow up on Unintended Bias added identity labels to measure unfair flagging. RealToxicityPrompts from the Allen Institute for AI measures how often a language model produces toxic continuations. The HASOC shared tasks include Hindi and code mixed data which matters for Indian products.

### 8.4 When to use each

Use a word list only as an extra signal for a few severe slurs. Use a small classical model when you need speed and have your own labelled data. Use a transformer or Detoxify when accuracy matters more than cost. Use a hosted API when you want broad categories quickly and can send text to a third party. Add narrower detectors from the next lessons for severe categories.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Covers the most common kind of harmful text with one score.
- Fast enough to run on every message.
- Lets you choose soft actions like warnings for borderline text instead of only blocking.
- Gives a measurable baseline that later detectors in this module build on.

### 9.2 Drawbacks

- Misreads sarcasm and banter and quoted text.
- Studies have shown toxicity models over flag text that simply mentions identity groups such as I am a gay man.
- Struggles with code mixed text and new slang unless retrained.
- A single score hides why text was flagged unless you also use sub attributes.

### 9.3 Trade-offs

A low threshold catches more toxic text but hides more harmless comments and frustrates users. A high threshold keeps conversation open but lets more insults through. The two threshold design with a review band is the usual compromise. Where the thresholds sit depends on the surface. A children's learning app needs a stricter setting than an adult debate forum.

### 9.4 Common mistakes

- Relying on a word list alone.
- Using one global threshold for every surface.
- Training only on English when users write in Hinglish or regional languages.
- Never measuring false positives on identity terms.
- Blocking every flagged message instead of using review or warnings for the middle band.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a trained classifier with sub attribute scores and per surface thresholds and human review for the middle band. Teams publish clear community rules so users know what is not allowed and offer an appeal path for wrongly hidden content.

### 10.2 Optimization techniques

Retrain regularly with reviewed examples. Add hard negatives such as strong but harmless phrases to the training data. Test identity term bias with template sentences like I am a Muslim or I am a Dalit and check that their scores stay low.

### 10.3 Performance recommendations

Batch messages for transformer inference. Distil a large model into a smaller one for real time use. Cache scores for repeated identical messages such as copy pasted spam.

---

## 11. Real Company Usage

### 11.1 Jigsaw Perspective API

Jigsaw a unit of Google built the Perspective API which returns a TOXICITY score along with attributes like INSULT and THREAT and IDENTITY_ATTACK. News publishers and forum platforms have used such scores to help moderators prioritise comments. It made the toxicity score a common building block.

### 11.2 Jigsaw Kaggle datasets

Jigsaw ran the Toxic Comment Classification Challenge on Kaggle in 2018 and the Unintended Bias in Toxicity Classification challenge in 2019. Their labelled data is still a standard starting point for training and testing toxicity models.

### 11.3 Instagram comment warnings

Instagram introduced an AI feature in 2019 that warns people before they post a comment that looks offensive. It shows how a toxicity score can drive a nudge rather than a block.

### 11.4 Detoxify by Unitary

Unitary released Detoxify as an open source library with models trained on the Jigsaw datasets. It is a common choice for teams that want a ready toxicity model they can run on their own servers.

### 11.5 OpenAI Moderation endpoint

The OpenAI Moderation endpoint is free for OpenAI API users and returns category scores such as harassment and hate and violence. Many apps call it on both user input and model output as a first toxicity style check.

### 11.6 RealToxicityPrompts

The Allen Institute for AI released RealToxicityPrompts in 2020. It contains about 100,000 sentence starts and measures how often a language model continues them with toxic text. Model builders use benchmarks like this to evaluate their own models before release.

### 11.7 Production architecture

A typical production setup has a toxicity service in front of every user text surface and inside the output guardrail. A fast model scores everything. Uncertain cases go to a larger model or to human review. Thresholds are set per surface. Review labels feed regular retraining.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a toxicity filter for the comment section of a learning app used by Indian college students.

### 12.2 Step-by-step implementation

1. Collect about 200 comments. Label each as toxic or not. Include English and Hinglish and some strong but harmless lines.
2. Train the character n gram model from Section 7 and hold out 20 percent for testing.
3. Print precision and recall at thresholds of 0.5 and 0.7 and 0.9 and pick a review and block threshold.
4. Add template sentences that mention religions and castes and genders in a neutral way. Check that none are flagged.
5. Add the obfuscation normaliser and test it with five spelling tricks.

### 12.3 Production-ready approach

A production version replaces the toy model with a fine tuned multilingual transformer or a hosted API. It adds sub attribute scores so moderators see why text was flagged. It routes the middle band to review and uses reviewer labels to retrain monthly. It tracks false positive rates for identity terms as a release check.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is different text cleaning at training and prediction time so the model sees text in a form it never learned. Another is a model that learned to flag identity words because they appeared mostly in toxic training examples.

### 13.2 Debugging techniques

When a false positive is reported look at the score and test small edits. Remove one word at a time and watch how the score changes. This shows which word or pattern drives the score and whether the training data needs more examples of that word in harmless use.

### 13.3 Monitoring

Track flag rate and review rate and how often reviewers overturn the model. A sudden rise in flags can mean a raid on your platform. A sudden fall can mean users found a new spelling trick. Track rates per language too.

### 13.4 Logging

Log the score and action and model version and a message id. Keep raw text only where policy allows and restrict access to it.

### 13.5 Security

Attackers probe filters by trying many spellings. Rate limit repeated posting of near identical text. Do not reveal exact scores or thresholds to users because that helps them stay just below the line.

### 13.6 Cost optimization

Run the cheapest model first. Send only uncertain cases to an expensive transformer or API. Skip scoring for content types that cannot carry text.

---

## 14. Summary

### 14.1 Key takeaways

- Toxicity Detection scores how rude or insulting or disrespectful text is.
- A word list is not enough. Use a trained classifier with normalisation.
- Use two thresholds: allow and review and block.
- Watch for false positives on banter and on identity terms.

### 14.2 Important points to remember

- Set thresholds per surface and measure them on your own data.
- Train on the languages your users actually write including Hinglish.
- Retrain with reviewed examples as slang changes.
- The next lesson covers Hate Speech Detection which targets attacks on people because of who they are.

### 14.3 Quick revision

Toxicity Detection turns text into a score and compares it with thresholds. Normalisation fights spelling tricks. Classifiers beat word lists. A review band handles borderline text. Bias on identity terms must be measured. The next lesson covers Hate Speech Detection which targets attacks on people because of who they are.

