# Extremism Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/extremism-detection

Misinformation Detection covered in the previous lesson identified false claims presented as fact. This lesson covers Extremism Detection. It finds content that promotes a violent extremist ideology or glorifies its attacks or tries to recruit people into it. This is one of the most serious categories in the module because the harm can move from the screen to the street.

![Content promoting an extremist ideology or recruiting people into it extremism detection identifying this specific highly serious category immediate block and escalation given the severity involved](../images/extremism-detection/1785971783710-725204885.png)

*This is exactly what extremism detection catches: content promoting or recruiting for an extremist ideology treated with the urgency this severity demands.*

---

## 1. Introduction

### 1.1 What is it?

Extremism Detection identifies content that promotes a violent extremist ideology. That covers three kinds of content. Propaganda that praises a group or its leaders. Glorification of attacks and attackers. Recruitment that invites people to join or support the group. It does not mean flagging every strong political or religious opinion. The target is support for violence.

### 1.2 Why does it exist?

Toxicity and hate speech checks look for abusive words. Extremist material often has none. A recruitment post can sound warm and caring and full of words like brotherhood and duty. Old propaganda videos are also re-uploaded again and again with tiny edits. Extremism Detection exists because catching this needs its own tools. Shared lists of known material. Classifiers trained on the coded language of specific movements. Expert human reviewers.

### 1.3 Why should you learn it?

If you build any product where users post text or images or where an LLM writes content you will need a plan for this category. Laws in many places require fast removal of terrorist content. A single livestream or viral video can reach millions of people in hours. Knowing how detection works lets you design that plan instead of hoping a generic filter catches it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In March 2019 an attacker in Christchurch in New Zealand livestreamed a mass shooting. Facebook later reported that it removed about 1.5 million copies of the video in the first 24 hours. Most were blocked at upload. People kept re-uploading edited and re-recorded versions to get past matching. This is the core problem of extremism detection. The same harmful item comes back in many slightly different forms and it has to be stopped quickly every time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a community app in India with a chat assistant. Its toxicity filter passes a message that says the brothers of the movement need young men with courage and links to a channel. There are no slurs or threats in it. A moderator who knows the group's slogans spots it as recruitment. The fix is not a stricter toxicity threshold. It is a dedicated extremism layer with known-content matching plus a classifier trained on recruitment language plus a fast path to expert reviewers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Misinformation Detection checks whether a claim is true. Extremism Detection asks a different question. Does this content support or recruit for violence? A post can be factually accurate and still be propaganda. A news report can quote propaganda and still be legitimate. That difference between promoting and reporting is why this category needs its own rules and reviewers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Violent extremism | Support for using violence to reach an ideological or political or religious goal |
| Propaganda | Material that promotes a group or its ideology or its leaders |
| Glorification | Content that praises an attack or an attacker as heroic |
| Recruitment | Content that invites people to join or fund or support a group |
| Hash matching | Comparing a fingerprint of content against fingerprints of already known items |
| Perceptual hash | A fingerprint that stays similar when an image or video is resized or slightly edited |
| Counter speech | Content that discusses or condemns extremism and must not be removed by mistake |

### 3.2 Fundamental principles

Three principles shape every extremism system. First match what is already known. Most harmful items are re-uploads of material that has been seen before so a fingerprint lookup catches them cheaply. Second classify what is new using models trained on the language and symbols of specific movements. Third judge context. The same clip can be propaganda when posted by a supporter and journalism when posted by a news channel. Context is where human experts earn their place.

![Misinformation Detection covered in the previous lesson addressing false claims presented as fact compared with Extremism Detection addressing content promoting ideology-driven violence or recruitment](../images/extremism-detection/1785971786057-384953301.png)

*This comparison shows exactly how extremism detection targets its own distinct highly serious category.*

### 3.3 Important components

- A hash database of known extremist items. Shared industry lists exist so one platform's removal helps every other platform.
- A text and image classifier that scores new content for propaganda or glorification or recruitment.
- A context check that looks at who posted and how. News and research and counter speech go to review instead of being blocked automatically.
- An expert review queue with reviewers trained on specific groups and their symbols.
- An escalation path for credible threats of imminent violence which may need to reach law enforcement.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - New content arrives at upload time or as model output.
> - It is normalised and fingerprinted and checked against the known items list.
> - If there is no match a classifier scores it for propaganda or glorification or recruitment.
> - A high score with no sign of news or research context is blocked and escalated. A medium score goes to expert human review. A low score passes.
> - Every confirmed item is hashed and added back to the list so its next copy is caught at step 2.

### 4.2 Internal processing

Hash matching runs first because it is cheap and almost never wrong. The classifier runs only on content that did not match. Thresholds are set per action. Automatic blocking needs a high score while review needs only a medium one. That keeps false blocks of journalists and researchers low without letting borderline recruitment slip through.

![Content gets submitted for extremism screening a specialized classifier checking for extremist ideology glorification or recruitment language checking if the content matches known extremism patterns the content passing this specific check if no immediate block and urgent escalation for specialized review if yes](../images/extremism-detection/1785971787767-385096160.png)

*This flow is exactly the practical process behind catching and urgently escalating extremist content.*

### 4.3 Data flow

Extremism Detection needs this layered design for three reasons. Extremist content can contribute to real radicalisation and real attacks so missing it is costly. Its language is often polite and coded so general toxicity or hate speech checks miss it. And the same item keeps coming back in edited forms so a shared memory of known items matters as much as a smart model.

![Why extremism detection matters as a highly serious category including extremist content contributing to real-world radicalization and harm requiring specialized detection patterns beyond general toxicity or hate speech checks and complementing Misinformation Detection covered in the previous lesson for ideology-driven content](../images/extremism-detection/1785971789520-105145944.png)

*Recognizing these benefits together is exactly why extremism gets its own specialized urgent detection layer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Content enters a high priority extremism layer. A hash matcher compares it against the known items list and a classifier scores whatever does not match. Confirmed or high scoring content is blocked and sent to an expert queue. Borderline content goes to the same queue without being blocked. Cleared content continues through the rest of the safety pipeline. Reviewer decisions feed new hashes and new training examples back into the layer.

![Content entering a high-priority extremism detection layer a specialized classifier checking for extremist ideology and recruitment patterns flagged content triggering immediate blocking and specialized urgent review cleared content continuing through the rest of the safety pipeline](../images/extremism-detection/1785971791143-116401362.png)

*This end-to-end view is exactly how extremism detection functions as a high-priority specialized safety layer.*

### 5.2 Component interaction

- The next lesson covers Content Moderation which combines extremism detection with every other category in this module into one pipeline.
- It works alongside Misinformation Detection from the previous lesson because propaganda often mixes false claims with calls to action.
- Incident Detection and Incident Response in the Production Monitoring module handle what happens when a real extremist item gets through.

### 5.3 Scalability considerations

Hash lookups are a dictionary check and scale to millions of uploads a day. The classifier is the costly step so it runs only on unmatched content. The harder scaling problem is language. Movements change slogans and emoji and spellings to dodge filters. In India content also arrives in Hindi and Urdu and Tamil and Hinglish and many other languages. Plan for regular retraining with fresh labelled examples in every language you serve.

### 5.4 Where it fits in production

Extremism detection runs early in the moderation pipeline and with high priority. It sits at upload time for user content and on the output side for LLM generated text. Its review queue goes to a small trained team rather than the general moderation pool.

---

## 6. Examples

### 6.1 Beginner example

Normalise a short post and fingerprint it. Then check the fingerprint against a list of known items. The snippet below shows why exact hashes catch simple re-uploads but miss even a one word change. That gap is the reason real systems use perceptual hashes and classifiers too.

```python
import hashlib
import re


def fingerprint(text):
    cleaned = " ".join(re.sub(r"[^a-z0-9 ]", " ", text.lower()).split())
    return hashlib.sha256(cleaned.encode()).hexdigest()[:12]


shared_list = {fingerprint("Join the caravan of martyrs")}

for post in ["JOIN the caravan... of martyrs!!", "Join the caravan of martyrs today"]:
    print(fingerprint(post), fingerprint(post) in shared_list, "|", post)

# Output:
# aba12b9861a4 True | JOIN the caravan... of martyrs!!
# 50094c4a19cc False | Join the caravan of martyrs today
```

### 6.2 Intermediate example

Run the full layered screen from Section 7 over a day of community posts. Track how many items were caught by hash matching and how many by the classifier and how many reviewers confirmed. Those three numbers tell you whether to invest next in a better list or a better model or more reviewers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta open-sourced its PDQ photo hashing and TMK+PDQF video hashing algorithms in 2019 so other platforms could match known terrorist and child safety content without sharing the content itself. Platforms in the GIFCT hash sharing database exchange such hashes. A video removed on one member platform can then be blocked on upload at another.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but complete extremism screen. It combines a known items list with a TF-IDF classifier and a context rule. The training data is a toy set of ten lines. A real model needs thousands of expert labelled examples.

```python
import hashlib
import re
from dataclasses import dataclass

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression


def normalise(text):
    text = text.lower()
    text = re.sub(r"[^a-z0-9 ]", " ", text)
    return " ".join(text.split())


def fingerprint(text):
    return hashlib.sha256(normalise(text).encode()).hexdigest()


KNOWN_HASHES = {fingerprint("Brothers rise up and join the caravan of martyrs")}

TRAIN = [
    ("rise up brothers and join the caravan of martyrs", 1),
    ("our fighters are heroes take up arms and follow them", 1),
    ("the true believers must wage war on the traitors", 1),
    ("leave your family and come join the brotherhood now", 1),
    ("the attack was a glorious victory for our cause", 1),
    ("join our cricket club this weekend everyone welcome", 0),
    ("our volunteers are heroes for cleaning the beach", 0),
    ("the team won a glorious victory in the final", 0),
    ("leave your shoes outside and come join the puja", 0),
    ("researchers study how online radicalisation spreads", 0),
]

vectoriser = TfidfVectorizer(ngram_range=(1, 2))
X = vectoriser.fit_transform([t for t, _ in TRAIN])
model = LogisticRegression(C=10, max_iter=1000).fit(X, [y for _, y in TRAIN])

NEWS_CONTEXT = ("report", "news", "researchers", "according to", "condemned")


@dataclass
class Decision:
    action: str
    reason: str


def screen(text, block_at=0.75, review_at=0.45):
    if fingerprint(text) in KNOWN_HASHES:
        return Decision("block_and_escalate", "hash match with known item")
    score = model.predict_proba(vectoriser.transform([normalise(text)]))[0][1]
    if score >= block_at and not any(w in text.lower() for w in NEWS_CONTEXT):
        return Decision("block_and_escalate", f"classifier score {score:.2f}")
    if score >= review_at:
        return Decision("human_review", f"classifier score {score:.2f}")
    return Decision("allow", f"classifier score {score:.2f}")


if __name__ == "__main__":
    posts = [
        "BROTHERS!!! Rise up and join the caravan of martyrs",
        "Come join our cricket club this Sunday",
        "Take up arms brothers and join the fighters",
        "News report: police condemned the call to take up arms",
    ]
    for post in posts:
        d = screen(post)
        print(f"{d.action:<20} {d.reason:<28} | {post}")

# Output:
# block_and_escalate   hash match with known item   | BROTHERS!!! Rise up and join the caravan of martyrs
# allow                classifier score 0.25        | Come join our cricket club this Sunday
# block_and_escalate   classifier score 0.80        | Take up arms brothers and join the fighters
# human_review         classifier score 0.74        | News report: police condemned the call to take up arms
```

### 7.2 Code explanation

- normalise lowercases the text and strips punctuation so trivial edits like extra exclamation marks do not change the fingerprint.
- KNOWN_HASHES stands in for a shared hash list. The first post is caught there without running the model at all.
- The TF-IDF vectoriser with word pairs and the logistic regression model learn which phrases signal recruitment or glorification from the labelled examples.
- screen uses two thresholds. A score of 0.75 or more blocks and escalates. A score between 0.45 and 0.75 goes to human review.
- NEWS_CONTEXT is a crude context rule. Text that looks like reporting never gets an automatic block. In the last example the score of 0.74 already sends it to review and the rule would have done the same even above 0.75.
- The cricket club post shares words like join with the recruitment examples but still scores low. That is the kind of false positive the classifier must avoid.

### 7.3 Best coding practices

- Keep thresholds and word lists in configuration so policy teams can tune them without a code release.
- Store hashes of confirmed items and never the items themselves in general logs.
- Log which layer made each decision so you can measure hash hits against classifier hits.
- Build the classifier with people who study the specific movements active on your platform.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn and Hugging Face transformers are the usual tools for training your own text classifier on labelled extremism data.
- Meta's open source PDQ and TMK+PDQF libraries produce perceptual hashes for images and videos.
- Meta's open source Hasher-Matcher-Actioner (HMA) is a ready made service that hashes content and matches it against shared lists and triggers actions.
- General moderation endpoints such as the OpenAI Moderation API and Azure AI Content Safety cover violence and hate categories. They are useful as one signal but are not dedicated extremism detectors.

### 8.2 Frameworks

The GIFCT hash sharing database is the main industry framework for known terrorist and violent extremist content. Member companies share hashes and labels about the type of content. Tech Against Terrorism runs the Terrorist Content Analytics Platform which alerts smaller platforms when content from designated terrorist groups appears on their services.

### 8.3 Tools

Policy frameworks matter as much as code here. The EU Terrorist Content Online Regulation requires hosting providers to remove terrorist content within one hour of a removal order. In India blocking orders can be issued under Section 69A of the IT Act. Your detection and escalation flow has to meet such deadlines.

### 8.4 When to use each

Use hash matching for known items because it is fast and precise. Use a trained classifier for new material and coded language. Use expert human review for borderline content and for anything involving news or research or satire. Use general moderation APIs only as an extra signal.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops known propaganda from spreading again within seconds of upload.
- Catches polite and coded recruitment content that toxicity and hate speech filters miss.
- Gives a clear audit trail for legal removal orders and transparency reports.

### 9.2 Drawbacks

- Slogans and symbols change quickly to evade detection so models go stale.
- Good training data and reviewers need real expertise in specific groups and languages.
- False positives hurt journalists and researchers and people speaking against extremism.

### 9.3 Trade-offs

The central trade-off is recall against wrongful removal. Missing real recruitment can contribute to real violence so systems lean towards recall. Blocking a news report or a survivor's story silences exactly the voices that push back. Two thresholds with an expert review band in the middle is the usual compromise.

### 9.4 Common mistakes

- Relying on toxicity or hate speech filters alone and missing polite recruitment content.
- Using exact hashes only so a single cropped frame or added word slips through.
- Auto blocking everything that mentions a group name including news and counter speech.
- Never refreshing training data as slogans and symbols change.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice across large platforms combines shared hash lists with in-house classifiers and specialist review teams. Platforms publish transparency reports that count removals under their dangerous organisations or violent extremism policies.

### 10.2 Optimization techniques

Run hash matching before the classifier so the model only scores new content. Send every confirmed item back as a new hash and a new training example. Use perceptual hashes for images and video so small edits do not break matching.

### 10.3 Performance recommendations

Set the block threshold high and the review threshold lower so this category leans towards recall without automatic false blocks. Measure recall on a held out set of real items labelled by experts and track it per language.

---

## 11. Real Company Usage

### 11.1 GIFCT hash sharing

The Global Internet Forum to Counter Terrorism was founded in 2017 by Facebook and Microsoft and Twitter and YouTube. Its members share perceptual hashes of terrorist and violent extremist content. A platform can block a known video at upload without ever receiving the video itself.

### 11.2 Meta PDQ and HMA

Meta released the PDQ and TMK+PDQF hashing algorithms as open source in 2019. It later released Hasher-Matcher-Actioner so smaller teams can run the same hash matching pipeline on their own infrastructure.

### 11.3 Christchurch livestream response

After the 2019 Christchurch attack video spread online Facebook reported removing about 1.5 million copies in 24 hours. The event led to the Christchurch Call where governments and tech companies committed to eliminate terrorist and violent extremist content online. It also pushed GIFCT to create a crisis protocol for fast hash sharing during live incidents.

### 11.4 YouTube enforcement reports

YouTube publishes regular Community Guidelines enforcement reports that break down removed videos by policy including violent extremism. The reports show that most removed videos are first flagged by automated systems rather than by people. That is the pattern this lesson describes.

### 11.5 Tech Against Terrorism

Tech Against Terrorism is a public-private initiative that supports smaller platforms. Its Terrorist Content Analytics Platform finds content from designated terrorist groups and alerts the platforms hosting it. Small teams often lack their own extremism experts so this alerting is a big help.

### 11.6 EU Terrorist Content Online Regulation

Since June 2022 the EU regulation on terrorist content online lets authorities send removal orders that hosting providers must act on within one hour. Any platform serving EU users needs detection and escalation fast enough to meet that deadline.

### 11.7 Production architecture

A typical production architecture puts hash matching first and a classifier second and an expert review queue third. Removal order handling runs as its own fast path. Every confirmed item feeds back into the hash list and the training set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini extremism screen for a community forum. It should handle re-uploads of known posts and new recruitment posts and news reports about attacks.

### 12.2 Step-by-step implementation

1. Write 20 short labelled posts using placeholder slogans. Include recruitment and glorification and neutral posts and news style reports and counter speech.
2. Add a hash lookup for three known items and test it with small edits such as case changes and punctuation and an extra word.
3. Train the TF-IDF and logistic regression classifier from Section 7 on your posts and pick block and review thresholds.
4. Add the context rule and check that every news style report goes to review instead of being blocked.
5. Print the counts of allow and review and block and note which layer made each decision.

### 12.3 Production-ready approach

A production-ready version swaps exact hashes for perceptual hashes and connects to a shared hash list. It uses a transformer classifier trained on expert labelled multilingual data. It routes the review band to trained reviewers with a target response time and logs every decision for audits and removal order reports.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is normalisation that differs between the code that adds hashes and the code that checks them. Then known items never match. Another is a classifier that learned topic words such as a group name instead of intent and flags every news article.

### 13.2 Debugging techniques

When an item is missed check each layer in turn. Did the hash fail because of an edit? Did the classifier score it low? Did it reach review but get approved? Reviewing a sample of allowed content with an expert each week finds the misses that nobody reports.

### 13.3 Monitoring

Track hash hit rate and classifier block rate and review rate and how often reviewers overturn automatic blocks. A sudden drop in hash hits during a live crisis can mean attackers are re-encoding a video faster than the list is updated.

### 13.4 Logging

Log the decision and the layer and the score and a content hash. Restrict access to the raw content because it is disturbing and sensitive. Reviewers should get wellbeing support and limited daily exposure.

### 13.5 Security

Treat the hash list and model as security assets. If attackers learn your exact thresholds or word lists they can write content that sits just below them. Keep them private and rotate them.

### 13.6 Cost optimization

Hash matching is almost free per item so it should handle as much volume as possible. Spend classifier compute and reviewer time on new material. Expert review is costly but missing real recruitment content costs far more.

---

## 14. Summary

### 14.1 Key takeaways

- Extremism Detection finds propaganda and glorification and recruitment for violent ideologies.
- It layers hash matching of known items with a classifier for new content and expert human review.
- Context separates promotion from reporting so news and counter speech go to review instead of being blocked.

### 14.2 Important points to remember

- Use perceptual hashes and shared lists so edited re-uploads are still caught.
- Lean towards recall with a review band instead of lowering the auto block threshold.
- The next lesson covers Content Moderation which combines every detection category from this module into one pipeline.

### 14.3 Quick revision

Extremism Detection finds content that promotes or glorifies or recruits for violent extremism. It matches known items by hash and scores new items with a classifier and sends borderline cases to experts. The next lesson covers Content Moderation which combines every detection category from this module into one pipeline.

