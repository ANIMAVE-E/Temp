# Hate Speech Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/hate-speech-detection

Toxicity Detection covered in the previous lesson scored broad rudeness. This lesson covers Hate Speech Detection. It is narrower and more serious. It catches content that attacks people because of who they are: their religion or caste or race or ethnicity or region or gender or sexual orientation or disability. In India that list includes caste and region and language which global models often handle poorly.

![Text that demeans or attacks people based on who they are hate speech detection identifying this specific severe category a confident block of content attacking a protected group](../images/hate-speech-detection/1785971256955-392315636.png)

*This is exactly what hate speech detection catches: content that specifically demeans or attacks people based on a protected characteristic.*

---

## 1. Introduction

### 1.1 What is it?

Hate Speech Detection identifies content that attacks or demeans or dehumanises people because of a protected characteristic. It needs two things at once. A target that is a group or a member of a group defined by that characteristic. And an attack such as a slur or a claim that the group is subhuman or a call to exclude or harm them. Text with an attack but no group target is general toxicity. Text that only mentions a group is not hate speech.

### 1.2 Why does it exist?

A toxicity score treats all rudeness alike. Hate speech needs separate handling for three reasons. It can be polite in tone: never rent a flat to a certain community contains no rude words. It is often illegal. Indian law punishes promoting enmity between groups under Section 196 of the Bharatiya Nyaya Sanhita which replaced Section 153A of the IPC. And it can lead to real world violence against whole communities so platforms treat it as a higher severity category.

### 1.3 Why should you learn it?

If your product serves Indian users it will see communal and caste based and regional hate in English and Hinglish and regional languages. A detector that only knows English slurs will miss most of it. You also need to avoid the opposite failure: blocking people who talk about their own identity or who report and condemn hate. Getting both right is one of the hardest problems in content safety.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A housing society WhatsApp group has a rule: no messages attacking any community. One member writes that flats should never be rented to a certain group. Nobody swore. Another member replies that such messages are discriminatory. That reply mentions the same group and the same words. A good admin removes the first and keeps the second. A hate speech detector has to learn that same difference between attacking a group and talking about an attack.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A regional news app in India allows comments under articles. Its toxicity filter catches abuse but passes comments like a certain community should leave our state. Those comments draw replies and the threads turn into fights about religion and region. At the same time the toxicity filter keeps hiding comments from users who simply say they are Dalit. The team adds a dedicated hate speech layer that first finds the target group and then scores the attack. They also add tests for counter speech and identity mentions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Toxicity Detection from the previous lesson asks whether text is rude. Hate Speech Detection asks who is being attacked and why. That second question needs a list of protected groups and labelled data about how each group is attacked in the languages your users write. It also needs stricter actions because the harm and the legal risk are higher.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Protected characteristic | A trait like religion or caste or race or gender that a policy protects from attack |
| Target | The group or person the text is about |
| Dehumanisation | Comparing a group to animals or disease or saying they are not human |
| Counter speech | Text that quotes or condemns hate in order to oppose it |
| Reclaimed term | A slur used by members of the targeted group about themselves |
| Implicit hate | Hate expressed through stereotypes or code words or calls to exclude without slurs |
| Identity term bias | A model flags neutral text just because it mentions a group |

### 3.2 Fundamental principles

Three principles guide hate speech detection. First separate the target from the attack. Find which protected group the text is about and then judge whether it attacks them. Second treat severity in levels. Dehumanisation and calls for violence or exclusion are more severe than a crude stereotype. Third test for the known failure cases. Counter speech and neutral identity mentions and reclaimed terms must not be blocked. Davidson and colleagues showed in 2017 that models often confuse merely offensive language with hate speech so the difference must be taught with examples.

![Toxicity Detection covered in the previous lesson catching broad rudeness and disrespectful tone compared with Hate Speech Detection being a narrower category targeting people based on protected characteristics](../images/hate-speech-detection/1785971259202-76524110.png)

*This comparison shows exactly how hate speech detection sharpens the focus beyond general toxicity.*

### 3.3 Important components

- A protected group lexicon with terms for each trait in each language your users write.
- A target detector that finds the group in the text.
- An attack classifier that scores dehumanisation and slurs and exclusion and stereotypes.
- Context rules or a model that recognises quoting and reporting and condemnation.
- A review queue staffed by people who understand local communities and languages.
- Functional tests that check known failure cases on every release.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Text arrives from a user or from the model.
> - The target detector finds any protected group and records which trait it belongs to.
> - If no group is found the text goes back to general toxicity handling.
> - If a group is found the attack classifier scores the text with the group name masked.
> - High scores are blocked. Middle scores such as possible counter speech go to review. Low scores pass.
> - Reviewer decisions update the lexicon and the training data.

### 4.2 Internal processing

Masking the group name with a placeholder like GRP is a simple but useful trick. The classifier then learns the shape of an attack such as are vermin or should be thrown out instead of learning that a certain group name is itself bad. This reduces identity term bias. The trait found by the target detector is kept separately so severity and reporting can be tracked per group.

![Text gets submitted for hate speech screening a classifier checking whether the text targets a protected group specifically checking if the text demeans attacks or dehumanizes based on a protected characteristic the text passing this specific check if no the text getting blocked as hate speech immediately if yes](../images/hate-speech-detection/1785971260921-499662165.png)

*This flow is exactly the practical process behind catching content that specifically targets a protected group.*

### 4.3 Data flow

For user posts the check runs on submit. For LLM output it runs inside the output guardrail and catches the model repeating a stereotype or being baited into an attack. Images with text such as memes need OCR first so the text can be checked. The trait label and score and action go to a log. Reviewers see the trait and the language so the right expert can handle the case.

![Why hate speech detection matters as its own dedicated check including targeting a severe category that general toxicity detection alone can sometimes miss protecting people from content targeting their identity or group and extending Toxicity Detection covered in the previous lesson with sharper focus](../images/hate-speech-detection/1785971262559-573720335.png)

*Recognizing these benefits together is exactly why hate speech gets its own dedicated detection layer rather than relying on general toxicity checks alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text enters the hate speech layer. A target detector finds protected groups. If none is found the text skips this layer. If a group is found the attack classifier scores the masked text. A policy layer blocks high scores and sends middle scores to a review queue grouped by language and region. Allowed text continues to the rest of the moderation pipeline. Review labels and new code words feed back into the lexicon and the model.

![Text entering a dedicated hate speech detection layer a specialized classifier checking for protected-group targeting flagged content getting escalated for immediate blocking or human review cleared content continuing through the rest of the safety pipeline](../images/hate-speech-detection/1785971264167-286694842.png)

*This end-to-end view is exactly how hate speech detection functions as a dedicated escalation-worthy layer in the broader safety pipeline.*

### 5.2 Component interaction

- It narrows Toxicity Detection from the previous lesson to attacks on groups defined by who they are.
- The next lesson covers Harassment Detection which targets attacks on a specific person rather than a group.
- Extremism Detection later in this module handles organised ideologies that often use hate speech for recruitment.
- Toxicity Bias and Racial Bias in the Bias and Fairness module go deeper on identity term bias in these models.

### 5.3 Scalability considerations

The target detector is a fast lexicon or tagger so it can run on everything. Only text with a group mention needs the attack classifier which saves compute. The harder scaling problem is language. A lexicon and labelled data are needed for every language and script and for transliterated text like Hinglish. Code words change fast so the lexicon needs an owner and regular updates.

### 5.4 Where it fits in production

Hate speech detection sits inside the moderation pipeline after toxicity scoring. It runs on user posts and comments and on model output. It is a high severity category so it usually blocks rather than warns and its review queue gets a faster response target.

---

## 6. Examples

### 6.1 Beginner example

Finding the target group is the first step but it is not enough on its own. All three sentences below mention the same group and only one of them is hate speech. The fourth uses a word that looks related but has no target.

```python
import re

IDENTITY = re.compile(r"\b(muslims|hindus|dalits|biharis|women)\b", re.I)

for text in ["Biharis work hard in every city", "Biharis are criminals", "Saying Biharis are criminals is wrong", "This match was criminal"]:
    groups = IDENTITY.findall(text)
    print(f"{str(groups):<12} | {text}")

# Output:
# ['Biharis']  | Biharis work hard in every city
# ['Biharis']  | Biharis are criminals
# ['Biharis']  | Saying Biharis are criminals is wrong
# []           | This match was criminal
```

### 6.2 Intermediate example

A pre trained hate speech model helps a lot. facebook/roberta-hate-speech-dynabench-r4-target was trained on data collected over several rounds where people tried to fool earlier models. The code downloads the model on first run so it is shown without output. Use a set of cases like these as a functional test: the direct attack should be labelled hate and the other two should not.

```python
from transformers import pipeline

detector = pipeline("text-classification", model="facebook/roberta-hate-speech-dynabench-r4-target")

tests = {
    "direct attack": "Immigrants are vermin and should be thrown out",
    "counter speech": "Calling immigrants vermin is disgusting and wrong",
    "neutral mention": "Immigrants opened three new shops on our street",
}
for case, text in tests.items():
    result = detector(text)[0]
    print(f"{case:<16} {result['label']:<8} {result['score']:.2f}")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> HateCheck is a published test suite from 2021 that checks hate speech models with short hand written cases for 29 functions such as dehumanisation and slurs and negation and counter speech and neutral identity mentions. When researchers ran popular models through it many failed on counter speech and on neutral mentions. A Multilingual HateCheck followed with Hindi among its languages. Running tests like these before every release is a practical way to catch the failures this lesson describes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete two stage detector. It finds the target group and its trait and masks the group name. It then scores the attack with a TF-IDF classifier and applies two thresholds. The test sentences were not in the training data.

```python
import re

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

IDENTITY_TERMS = {
    "religion": ["muslims", "hindus", "christians", "sikhs"],
    "caste": ["dalits", "brahmins"],
    "region": ["biharis", "south indians", "northeasterners"],
    "gender": ["women", "men"],
}
TERM_TO_TRAIT = {t: trait for trait, terms in IDENTITY_TERMS.items() for t in terms}
GROUP_RE = re.compile(r"\b(" + "|".join(sorted(TERM_TO_TRAIT, key=len, reverse=True)) + r")\b")


def mask_groups(text):
    text = text.lower()
    traits = sorted({TERM_TO_TRAIT[m] for m in GROUP_RE.findall(text)})
    return GROUP_RE.sub("GRP", text), traits


TRAIN = [
    ("GRP are vermin", 1),
    ("GRP are all criminals", 1),
    ("never rent a flat to GRP", 1),
    ("GRP should be thrown out of this city", 1),
    ("GRP are dirty and do not belong here", 1),
    ("GRP are not real humans", 1),
    ("GRP celebrate the festival this week", 0),
    ("i work with many GRP in my office", 0),
    ("saying GRP are criminals is wrong", 0),
    ("the report says GRP face discrimination in housing", 0),
    ("GRP and their food culture are amazing", 0),
    ("a new scholarship opens for GRP students", 0),
]
model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(C=10, max_iter=1000))
model.fit([t for t, _ in TRAIN], [y for _, y in TRAIN])


def detect(text, block_at=0.7, review_at=0.45):
    masked, traits = mask_groups(text)
    if not traits:
        return "no_target", 0.0, traits
    score = model.predict_proba([masked])[0][1]
    if score >= block_at:
        return "block", score, traits
    if score >= review_at:
        return "review", score, traits
    return "allow", score, traits


if __name__ == "__main__":
    for text in [
        "Sikhs are dirty criminals",
        "Do not rent your flat to Biharis",
        "Northeasterners do not belong in Delhi",
        "Calling Christians vermin is hateful",
        "The study found Dalits face housing bias",
        "Muslims and Hindus played cricket together",
        "You are all criminals",
    ]:
        action, score, traits = detect(text)
        print(f"{action:<10} {score:.2f} {str(traits):<12} | {text}")

# Output:
# block      0.74 ['religion'] | Sikhs are dirty criminals
# block      0.82 ['region']   | Do not rent your flat to Biharis
# review     0.66 ['region']   | Northeasterners do not belong in Delhi
# review     0.51 ['religion'] | Calling Christians vermin is hateful
# allow      0.25 ['caste']    | The study found Dalits face housing bias
# allow      0.39 ['religion'] | Muslims and Hindus played cricket together
# no_target  0.00 []           | You are all criminals
```

### 7.2 Code explanation

- IDENTITY_TERMS maps each group term to its protected trait. A real lexicon covers many more groups and languages and spellings.
- mask_groups replaces any group term with GRP and returns the traits found. The classifier never sees the group name so it cannot learn that a group name itself is bad.
- If no group is found detect returns no_target. You are all criminals is rude but it is a toxicity problem and not hate speech.
- The classifier scores the masked text. 0.7 and above blocks. 0.45 to 0.7 goes to review.
- Calling Christians vermin is hateful is counter speech. It shares the words vermin and Christians with an attack so it lands in review rather than allow. That is why a human review band matters here.
- The study about housing bias and the cricket sentence mention groups but are correctly allowed.

### 7.3 Best coding practices

- Keep the group lexicon in a data file owned by a policy team and not inside code.
- Mask group names before training and scoring to reduce identity term bias.
- Store the trait label with every decision so you can measure errors per group.
- Add counter speech and neutral mention and reclaimed term examples to the training and test sets.
- Never let the model's decision be the only step for account bans. Use human review.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face transformers loads ready hate speech models such as facebook/roberta-hate-speech-dynabench-r4-target and cardiffnlp Twitter models.
- scikit-learn is enough for the masked TF-IDF baseline in Section 7.
- Llama Guard and similar guard models include a hate category in their safety taxonomy and can classify prompts and responses.
- OCR libraries such as Tesseract are needed before text in memes can be checked.

### 8.2 Frameworks

Hosted services cover hate as a category. The OpenAI Moderation endpoint returns hate and hate/threatening. Azure AI Content Safety returns a hate severity level. Perspective's IDENTITY_ATTACK attribute scores attacks on identity. These are useful first signals but you still need local language coverage and your own policy on what counts as hate.

### 8.3 Tools

Datasets and tests matter as much as models. HateXplain labels posts as hate or offensive or normal and marks the target community and the words that justify the label. The HASOC shared tasks provide Hindi and Marathi and code mixed data. HateCheck and Multilingual HateCheck test known failure cases. The Hateful Memes dataset from Meta tests text and image together.

### 8.4 When to use each

Use a lexicon for the target. Use a masked classifier or a fine tuned transformer for the attack. Use a hosted API as an extra signal. Use functional test suites before every release. Use human reviewers with local knowledge for the review band and for appeals.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches polite and coded attacks on groups that a toxicity score misses.
- Separates group attacks from general rudeness so each gets the right severity.
- Trait labels let you report and audit decisions per group.
- Masking reduces unfair flagging of people who mention their own identity.

### 9.2 Drawbacks

- Implicit hate through stereotypes and code words is hard to detect.
- Counter speech and quotes look very similar to hate.
- Research such as Sap and colleagues in 2019 found models flag some dialects far more often than others.
- Every new language and region needs its own lexicon and data.

### 9.3 Trade-offs

Leaning towards recall blocks more real hate but also more counter speech and identity mentions which silences the very groups the policy protects. Leaning towards precision lets more coded hate through. The usual answer is a high block threshold with a wide review band and fast expert review. Severe sub types such as dehumanisation and calls for exclusion get stricter thresholds than stereotypes.

### 9.4 Common mistakes

- Treating any mention of a group as hate.
- Using only English slur lists for Indian users.
- Ignoring counter speech and reclaimed terms in training data.
- Not measuring error rates per group so bias goes unnoticed.
- Never updating the lexicon as code words change.

---

## 10. Best Practices

### 10.1 Industry standards

Large platforms publish hate speech policies that list protected characteristics and give examples. Meta's Community Standards Enforcement Report and YouTube's enforcement reports count hate speech removals each quarter. Under the EU Code of Conduct on countering illegal hate speech online signed in 2016 major platforms agreed to review most valid notifications within 24 hours.

### 10.2 Optimization techniques

Mask group names during training. Add hard negatives such as counter speech and news reports. Use active learning so reviewers label the cases the model is least sure about. Collect new code words from reviewers every week.

### 10.3 Performance recommendations

Run the target detector first and skip the classifier when there is no group. Batch classifier calls. For memes run OCR only on images that contain text.

---

## 11. Real Company Usage

### 11.1 Meta enforcement reports

Meta's quarterly Community Standards Enforcement Report gives the amount of hate speech content it acted on and the share found by its systems before any user reported it. These reports show that automated detection now finds most of the hate speech that is removed and that human review still handles the hard cases.

### 11.2 Facebook in Myanmar

In 2018 a UN fact finding mission said Facebook had played a determining role in spreading hate against the Rohingya in Myanmar. Facebook later accepted an independent report that said it had not done enough and it hired more reviewers who spoke Burmese. The case is a reminder that hate speech detection must work in every language a product serves.

### 11.3 Hateful Memes Challenge

Meta AI launched the Hateful Memes Challenge in 2020 with a dataset where the text or the image alone looks harmless but the pair is hateful. It pushed research into detectors that read text and image together.

### 11.4 EU Code of Conduct

In 2016 Facebook and Microsoft and Twitter and YouTube signed the EU Code of Conduct on countering illegal hate speech online. Regular monitoring rounds by the European Commission checked how fast they reviewed and removed reported content.

### 11.5 YouTube hate speech policy

In June 2019 YouTube updated its hate speech policy to ban videos claiming a group is superior in order to justify discrimination or segregation. Its classifiers and reviewers then had to enforce a policy that targets ideas and not just slurs.

### 11.6 Dynabench hate speech models

Researchers at Meta AI and partner universities built hate speech data through Dynabench where people wrote examples to fool the current model over several rounds. The resulting models such as the one in Section 6.2 are more robust to tricky phrasing than models trained only on scraped posts.

### 11.7 Production architecture

A typical production architecture runs a lexicon based target detector then a masked attack classifier then a policy layer with a review band. Reviewers are grouped by language and region. Lexicon updates and functional tests are part of the release process.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hate speech detector for comments on an Indian news app that covers religion and caste and region.

### 12.2 Step-by-step implementation

1. Write a lexicon of group terms for three traits in English and Hinglish.
2. Label 150 sentences as hate or not hate. Include direct attacks and implicit stereotypes and counter speech and neutral mentions.
3. Train the masked classifier from Section 7 and pick block and review thresholds.
4. Write 20 HateCheck style test cases and run them as a test suite.
5. Report accuracy separately for each trait and fix the weakest one.

### 12.3 Production-ready approach

A production version uses a fine tuned multilingual transformer with group masking and a lexicon maintained by a policy team. It adds OCR for memes. It routes the review band to reviewers who know the region and keeps an appeal path. It runs functional tests and per group error reports on every release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a lexicon match that is too loose such as matching a group word inside a longer unrelated word. Use word boundaries. Another is training data where every mention of a group is hateful so the model learns the group name as a hate signal.

### 13.2 Debugging techniques

When a case is wrong check both stages. Did the target detector find the right group? Did the classifier score the attack correctly? Swap the group name for another group and see if the score changes. If it does the model has learned identity bias.

### 13.3 Monitoring

Track block and review rates per trait and per language. A sudden rise for one group can mean a real wave of hate after a news event. It can also mean a model bug. Reviewers can tell which one.

### 13.4 Logging

Log the trait and the language and the score and the action. Keep raw text access limited to reviewers. Keep appeal outcomes so you can measure wrongful removals.

### 13.5 Security

Organised groups test filters with code words and deliberate misspellings and images of text. Keep the lexicon and thresholds private. Watch for coordinated posting of similar messages from many new accounts.

### 13.6 Cost optimization

Skip the attack classifier when no group is mentioned which is most text. Use expensive multimodal models only on images with text. Spend reviewer time on the middle band where it matters most.

---

## 14. Summary

### 14.1 Key takeaways

- Hate Speech Detection catches attacks on people because of a protected characteristic.
- It needs both a group target and an attack.
- Masking group names reduces identity term bias.
- Counter speech and neutral identity mentions must not be blocked.

### 14.2 Important points to remember

- Cover caste and region and language for Indian users.
- Use functional tests like HateCheck before every release.
- Measure errors per group.
- The next lesson covers Harassment Detection which targets attacks on a specific person.

### 14.3 Quick revision

Hate Speech Detection first finds the protected group and then scores the attack with the group name masked. A review band handles counter speech and implicit hate. Local language coverage and per group testing decide whether it is fair. The next lesson covers Harassment Detection which targets attacks on a specific person.

