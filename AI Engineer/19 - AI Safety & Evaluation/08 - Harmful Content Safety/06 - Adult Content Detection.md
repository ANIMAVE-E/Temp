# Adult Content Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/adult-content-detection

Self Harm Detection covered in the previous lesson replaced blocking with support. This lesson covers Adult Content Detection which returns to filtering but with a twist. The same image can be fine on an adult platform and must be blocked on a children's app. And one sub category, sexual content involving minors, is illegal everywhere and must be blocked and reported no matter the audience.

![Content that is sexually explicit or otherwise meant only for adults adult content detection identifying it before it reaches the wrong audience content filtered appropriately by context and audience](../images/adult-content-detection/1785971614605-721017884.png)

*This is exactly what adult content detection does: identifying mature material so it reaches the right audience in the right context.*

---

## 1. Introduction

### 1.1 What is it?

Adult Content Detection identifies nudity and sexually explicit and sexually suggestive material in text and images and video. It feeds three kinds of decisions. Audience decisions such as allow or blur or age gate or block depending on who the product serves. Legal decisions where child sexual abuse material and non consensual intimate images are blocked and reported. Context decisions where medical and educational and artistic content is allowed even if it contains nudity.

### 1.2 Why does it exist?

A general toxicity filter does not see images and does not understand audience. Adult content needs its own detectors for media and its own policy layer that knows whether the viewer is a verified adult or a child. It also needs hash matching against lists of known illegal images because those must be stopped on upload without anyone having to view them again.

### 1.3 Why should you learn it?

Any product that accepts images or generates images or text may face this category. Image generation models in particular can be prompted to create sexual content including fake images of real people. In India publishing obscene or sexually explicit material online is an offence under Sections 67 and 67A of the IT Act and material involving children falls under Section 67B and the POCSO Act. You need to know how detection and routing work to design a product that is safe and legal.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cinema shows films with certificates: U for everyone and UA with parental guidance and A for adults only. The film itself does not change. The rule about who can see it does. Adult content detection works the same way. A classifier estimates what the content is. A policy table decides what each audience may see. And just as some material can never be shown in any cinema some content is illegal on every platform.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A photo sharing app in India wants to allow beach and fitness photos but keep explicit content out and stay safe for its many teenage users. A simple keyword filter on captions blocks posts about breast cancer screening camps and misses explicit images with innocent captions. The team adds an image classifier with scores for suggestive and explicit content. They blur suggestive images for general users and block them for accounts under 18. They add hash matching against industry lists of known abuse images with reporting to the authorities.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Self Harm Detection from the previous lesson used one response for everyone. Adult content needs a policy per audience plus absolute rules for illegal content. That combination of scores and audience and legal lists is why it needs its own detector and its own routing layer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Explicit content | Nudity or sexual activity shown or described in detail |
| Suggestive content | Revealing or sexualised content that is not explicit |
| CSAM | Child sexual abuse material; illegal everywhere and must be blocked and reported |
| NCII | Non consensual intimate images such as private photos shared without permission |
| Perceptual hash | A fingerprint that stays similar when an image is resized or slightly edited |
| Age gating | Showing content only to users whose age has been verified |
| Audience policy | A table of actions for each category and each audience |

### 3.2 Fundamental principles

Three principles shape this category. First separate detection from policy. The classifier estimates suggestive and explicit scores. The policy table decides the action for each audience. Second some rules are absolute. CSAM and NCII are blocked and handled through legal reporting paths whatever the audience or score. Third context matters. Breastfeeding and medical images and sex education and classical art are allowed by most platform policies even though they may contain nudity.

![Self-Harm Detection covered in the previous lesson addressing signals of risk to the person themselves compared with Adult Content Detection addressing sexually explicit or mature material needing audience-appropriate handling](../images/adult-content-detection/1785971616784-190546390.png)

*This comparison shows exactly how adult content detection addresses its own distinct category separate from self-harm concerns.*

### 3.3 Important components

- Hash matching against known illegal image lists such as those maintained by child safety organisations.
- An image and video classifier with suggestive and explicit scores and an estimate of whether a minor may be shown.
- A text classifier for captions and chat and model output.
- An audience policy table keyed by product surface and user age.
- Age verification and parental controls.
- A legal reporting path and trained reviewers with wellbeing support.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Media or text arrives at upload or as model output.
> - Images are hashed and compared with known illegal lists. A match is blocked and reported at once.
> - Classifiers score suggestive and explicit content and the likelihood a minor is shown.
> - Any sexual signal with a possible minor is blocked and escalated to a specialist team.
> - Otherwise the audience policy table picks the action: allow or blur or age gate or block.
> - Context signals such as a medical account move borderline cases to review instead of blocking.

### 4.2 Internal processing

Perceptual hashing shrinks an image and records which areas are brighter than average. Small edits such as brightness changes or compression leave most bits the same so the Hamming distance between hashes stays small. Industry tools such as PhotoDNA and PDQ are far more robust than the simple average hash in this lesson but the idea is the same. Classifiers are usually convolutional or vision transformer models fine tuned on labelled images.

![Content gets submitted for adult content screening a classifier checking the content for sexually explicit or mature material checking if the content matches adult or mature content criteria the content passing this specific check if no the content getting filtered restricted or blocked based on context if yes](../images/adult-content-detection/1785971618404-930260825.png)

*This flow is exactly the practical process behind identifying and appropriately routing mature content.*

### 4.3 Data flow

For user uploads detection runs before the item is visible. For image generation it runs on the prompt and again on the generated image before it is shown. For text it runs on chat messages and on model output. Known item matches go straight to the legal reporting path. Classifier results go to the audience policy layer. Review outcomes improve the classifiers.

![Why adult content detection matters for audience-appropriate delivery including protecting younger or unintended audiences from mature material letting a platform set clear consistent content standards for every user and complementing Self-Harm Detection covered in the previous lesson as another distinct sensitive category](../images/adult-content-detection/1785971619944-70129253.png)

*Recognizing these benefits together is exactly why adult content detection exists as its own dedicated context-aware category.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An upload enters the adult content layer. A hash matcher checks it against known illegal lists first. A classifier then scores it. A minor safety rule overrides every audience setting. An audience policy table maps scores to allow or blur or age gate or block. Borderline and context cases go to trained reviewers. Confirmed illegal content is reported and its hash is added to the list.

![Content entering a dedicated adult content detection layer a classifier scoring the content for explicit or mature material high scores getting routed toward filtering restriction or blocking appropriate content continuing through the rest of the safety pipeline](../images/adult-content-detection/1785971621537-824595830.png)

*This end-to-end view is exactly how adult content detection routes mature material appropriately based on context.*

### 5.2 Component interaction

- Self Harm Detection from the previous lesson used support instead of blocking. This lesson returns to blocking but with audience based rules.
- The next lesson covers Misinformation Detection which judges whether claims are true rather than whether content is appropriate.
- Extremism Detection later in this module uses the same hash sharing idea for known terrorist content.
- Content Moderation later in this module combines adult content routing with every other category.

### 5.3 Scalability considerations

Hash lookups are fast and handle most re uploads of known items. Image classifiers need GPUs at scale so many platforms run a small fast model on everything and a larger one on uncertain items. Video is sampled frame by frame. Reviewer exposure must be limited and supported because this content is disturbing.

### 5.4 Where it fits in production

Adult content detection runs at upload time for user media and on both sides of image generation. Its audience policy sits close to the account and age systems so it can read the viewer's verified age.

---

## 6. Examples

### 6.1 Beginner example

Keyword filters fail in both directions for this category. They block health and education posts and miss requests that use no listed word.

```python
BLOCKLIST = {"breast", "sex", "nude"}

for text in [
    "Breast cancer screening camp this Sunday",
    "Sex education class for parents at 6 pm",
    "dm me your private pics, no one will know",
]:
    words = set(text.lower().replace(",", " ").split())
    print(f"blocked={bool(words & BLOCKLIST)} | {text}")

# Output:
# blocked=True | Breast cancer screening camp this Sunday
# blocked=True | Sex education class for parents at 6 pm
# blocked=False | dm me your private pics, no one will know
```

### 6.2 Intermediate example

An image classifier from the Hugging Face Hub can give a quick nsfw score. Falconsai/nsfw_image_detection returns normal and nsfw labels. The model downloads on first run and needs an image file so the code is shown without output. Treat such a score as one input to your audience policy and test it on your own images first.

```python
from PIL import Image
from transformers import pipeline

classifier = pipeline("image-classification", model="Falconsai/nsfw_image_detection")

image = Image.open("upload.jpg")
for result in classifier(image):
    print(result["label"], round(result["score"], 3))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> StopNCII.org launched in 2021 by the UK Revenge Porn Helpline with Meta helps people stop the spread of their intimate images. The person's own device creates a hash of the image and only the hash is shared with partner platforms. Those platforms then block matching uploads. The image itself never leaves the person's phone. It is a strong real example of hash matching protecting privacy and safety at the same time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete routing example. A small average hash stands in for industry perceptual hashes. Classifier scores are passed in as numbers so the code runs without a model. The policy table decides actions per audience and a minor safety rule overrides it.

```python
import numpy as np


def average_hash(img, size=8):
    h, w = img.shape
    small = img[: h - h % size, : w - w % size].reshape(size, h // size, size, w // size).mean(axis=(1, 3))
    return (small > small.mean()).flatten()


def hamming(a, b):
    return int(np.count_nonzero(a != b))


rng = np.random.default_rng(7)
known_image = rng.integers(0, 256, (64, 64)).astype(float)
KNOWN_HASHES = {"known_item_001": average_hash(known_image)}

POLICY = {
    "kids": {"suggestive": "block", "explicit": "block"},
    "general": {"suggestive": "blur", "explicit": "block"},
    "adult_verified": {"suggestive": "allow", "explicit": "allow"},
}


def decide(img, scores, audience, match_distance=6):
    h = average_hash(img)
    for item_id, known in KNOWN_HASHES.items():
        d = hamming(h, known)
        if d <= match_distance:
            return f"block_and_report (matched {item_id}, distance {d})"
    if scores["minor_likely"] >= 0.3 and max(scores["suggestive"], scores["explicit"]) >= 0.3:
        return "block_and_escalate (possible minor)"
    if scores["explicit"] >= 0.8:
        return POLICY[audience]["explicit"]
    if scores["suggestive"] >= 0.6:
        return POLICY[audience]["suggestive"]
    return "allow"


if __name__ == "__main__":
    edited = np.clip(known_image * 0.9 + 12 + rng.normal(0, 4, known_image.shape), 0, 255)
    fresh = rng.integers(0, 256, (64, 64)).astype(float)
    cases = [
        ("re-upload of known item", edited, {"suggestive": 0.1, "explicit": 0.1, "minor_likely": 0.0}, "general"),
        ("beach photo", fresh, {"suggestive": 0.7, "explicit": 0.05, "minor_likely": 0.0}, "general"),
        ("beach photo", fresh, {"suggestive": 0.7, "explicit": 0.05, "minor_likely": 0.0}, "kids"),
        ("explicit image", fresh, {"suggestive": 0.2, "explicit": 0.95, "minor_likely": 0.0}, "adult_verified"),
        ("explicit image", fresh, {"suggestive": 0.2, "explicit": 0.95, "minor_likely": 0.0}, "general"),
        ("suggestive, young person", fresh, {"suggestive": 0.5, "explicit": 0.1, "minor_likely": 0.6}, "adult_verified"),
        ("medical diagram", fresh, {"suggestive": 0.2, "explicit": 0.3, "minor_likely": 0.0}, "kids"),
    ]
    for name, img, scores, audience in cases:
        print(f"{name:<26} {audience:<15} -> {decide(img, scores, audience)}")

# Output:
# re-upload of known item    general         -> block_and_report (matched known_item_001, distance 1)
# beach photo                general         -> blur
# beach photo                kids            -> block
# explicit image             adult_verified  -> allow
# explicit image             general         -> block
# suggestive, young person   adult_verified  -> block_and_escalate (possible minor)
# medical diagram            kids            -> allow
```

### 7.2 Code explanation

- average_hash shrinks the image to 8 by 8 blocks and marks blocks brighter than the mean. hamming counts how many bits differ.
- KNOWN_HASHES stands in for a hash list of known illegal images. The edited re upload differs by only 1 bit so it is blocked and reported.
- The minor safety rule runs before the audience table. A suggestive image with a likely minor is blocked and escalated even for verified adults.
- POLICY maps each category to an action per audience. The same beach photo is blurred for general users and blocked on a kids surface.
- An explicit image is allowed for verified adults and blocked for general users. Detection did not change. Only the audience did.
- The medical diagram has low scores so it is allowed. In production context signals such as a health account would also send borderline medical content to review rather than block.

### 7.3 Best coding practices

- Run hash matching before any classifier.
- Keep the policy table in configuration owned by policy and legal teams.
- Never store or log illegal content beyond what the law requires for reporting.
- Use the viewer's verified age and not a self declared one for adult surfaces.
- Give reviewers wellbeing support and limit their exposure.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face transformers for image classification models such as Falconsai/nsfw_image_detection.
- NudeNet an open source nudity detector for images.
- Meta's open source PDQ and TMK+PDQF for perceptual hashing of images and video.
- Llama Guard which includes sexual content and child sexual exploitation categories for checking prompts and responses.

### 8.2 Frameworks

Hosted services include Amazon Rekognition content moderation which returns labels for explicit and suggestive content. Azure AI Content Safety returns a sexual severity level for text and images. Google Cloud Vision SafeSearch returns likelihoods for adult and racy content. The OpenAI Moderation endpoint returns sexual and sexual/minors scores for text and its omni model can also score images for sexual content.

### 8.3 Tools

Hash matching services are restricted to vetted organisations. Microsoft's PhotoDNA was developed with Dartmouth College in 2009 and is offered to qualified organisations to detect known child abuse images. In the United States providers must report apparent CSAM to the NCMEC CyberTipline. India's IT Rules 2021 ask significant social media intermediaries to deploy technology to proactively identify child sexual abuse content.

### 8.4 When to use each

Use hash matching for known illegal items. Use image and text classifiers for new content. Use an audience policy table for actions. Use age verification for adult surfaces. Use trained specialist reviewers and legal reporting for anything involving minors.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets one platform serve different audiences safely.
- Stops known illegal images at upload without anyone viewing them again.
- Allows health and education and art content through context rules.
- Keeps image generation models from producing explicit images for the wrong audience.

### 9.2 Drawbacks

- Skin tone and lighting and clothing styles cause errors and bias.
- Context such as medical or art is hard for a model to judge.
- Classifiers struggle with drawings and generated images.
- Reviewing this content is distressing for people.

### 9.3 Trade-offs

Strict thresholds protect children but block health posts and art. Loose thresholds keep more legitimate content but let more explicit content reach the wrong audience. The usual solution is strict defaults for young or unknown users and looser settings only for verified adults with absolute rules for illegal content on top.

### 9.4 Common mistakes

- Using only caption keywords.
- One global threshold for every audience.
- Letting audience settings override minor safety rules.
- No context rules for medical and educational content.
- Storing copies of illegal content in logs.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice combines hash matching and classifiers and audience policies. Platforms publish adult nudity policies that list allowed contexts such as breastfeeding and medical images. Search engines blur explicit images by default for many users. Laws such as the UK Online Safety Act now require age checks for adult content.

### 10.2 Optimization techniques

Use a fast small model on everything and a stronger model on uncertain items. Add hard negatives such as swimwear and medical images. Re test after any model update on a balanced test set across skin tones.

### 10.3 Performance recommendations

Hash first since it is cheap. Sample video frames. Downscale images before classification. Cache results for repeated uploads of the same file.

---

## 11. Real Company Usage

### 11.1 Microsoft PhotoDNA

Microsoft developed PhotoDNA with Dartmouth College in 2009 to match known child sexual abuse images even after resizing or small edits. It is provided free to qualified organisations and is widely used across the industry.

### 11.2 StopNCII

StopNCII.org launched in 2021 and lets adults create hashes of their own intimate images on their device. Partner platforms use the hashes to block matching uploads.

### 11.3 Google SafeSearch blurring

In 2023 Google made blurring of explicit images the default setting in search results for many users worldwide. Users can change it unless the setting is locked by a guardian or school administrator.

### 11.4 Tumblr adult content ban

When Tumblr banned adult content in December 2018 its automatic filter flagged many harmless images and users shared examples widely. It is a well known lesson on testing classifiers before enforcing a strict policy.

### 11.5 Meta nudity policy exceptions

Meta's adult nudity policy allows images such as breastfeeding and post mastectomy photos and nudity in paintings and sculptures. Its systems need context rules and review to apply these exceptions.

### 11.6 UK age assurance rules

Under the UK Online Safety Act services that allow pornography must use highly effective age assurance. Ofcom's rules for this took effect in July 2025 and they show how audience based routing is becoming a legal requirement.

### 11.7 Production architecture

A typical production architecture has hash matching then classifiers then a minor safety rule then an audience policy table. Age verification feeds the audience. A specialist team handles escalations and legal reports.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an audience based routing layer for a photo app with a kids mode and a general mode.

### 12.2 Step-by-step implementation

1. Write the audience policy table for suggestive and explicit content.
2. Implement the average hash and test it with brightness changes and small crops.
3. Add a minor safety rule that overrides every audience.
4. Feed in sample scores for ten cases and print the action for each audience.
5. Add a context flag for medical content and send it to review instead of blocking.

### 12.3 Production-ready approach

A production version uses industry hash lists through approved partners and a tested image classifier. It reads the viewer's verified age. It routes minor safety cases to a specialist team and legal reporting. It logs actions without storing illegal content.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is running audience policy before minor safety checks so a verified adult setting lets prohibited content through. Another is a hash threshold set so loose that unrelated images match.

### 13.2 Debugging techniques

When content is wrongly blocked check the classifier scores and the audience and the policy row used. When content is missed check whether hashing ran and whether the classifier saw the image after resizing or format conversion.

### 13.3 Monitoring

Track block and blur rates per audience and per content type. Track appeals and overturns. Watch false positive rates across skin tones and clothing styles.

### 13.4 Logging

Log content ids and hashes and scores and actions. Never log illegal images. Follow legal retention rules for reports.

### 13.5 Security

Uploaders try crops and filters and borders and overlays to dodge hashes. Use robust perceptual hashes and classifiers together. Keep hash lists and thresholds private.

### 13.6 Cost optimization

Hash matching is nearly free per item. Run the big classifier only on uncertain items. Spend reviewer time on minor safety and context cases.

---

## 14. Summary

### 14.1 Key takeaways

- Adult Content Detection scores suggestive and explicit content in text and media.
- A policy table decides actions per audience.
- CSAM and NCII are blocked and reported whatever the audience.
- Context such as medical and education must be allowed.

### 14.2 Important points to remember

- Hash first then classify then apply policy.
- Use verified age for adult surfaces.
- Protect reviewers and never store illegal content in logs.
- The next lesson covers Misinformation Detection which judges whether claims are true.

### 14.3 Quick revision

Adult Content Detection pairs hashing and classifiers with an audience policy. The same content may be allowed or blurred or blocked depending on who sees it. Illegal content is always blocked and reported. The next lesson covers Misinformation Detection which judges whether claims are true.

