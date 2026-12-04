# Image Understanding

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-image-understanding

Images carry facts that are hard to type. A meter reading or a damaged parcel or an ear tag on a cow can all be sent as a photo. **Image understanding** in an agent means getting reliable facts out of such photos. A vision model can describe almost anything. Turning that into a fact the agent can act on takes more work. The photo must be good enough to read. The question must be precise and the answer must come back in a fixed format. Then the answer must be checked against rules and records before anything is paid or booked.

![A photo from the user gets a quality check for light and sharpness. The model gets a precise question and a fixed format. The answer is checked against rules and matched with records](../images/aad-image-understanding/overview.png)

*Check the photo before and the answer after.*

This lesson covers quality checks and precise questions and checking answers. It also covers where vision models struggle. A Python example then checks three ear tag photos and reads the good one twice.

---

## 1. Understanding Image Understanding

These words describe getting facts from photos.

- **Vision model:** A model that takes an image and answers questions about it.
- **Quality check:** Measuring light and contrast and sharpness before sending a photo.
- **Structured answer:** A reply with fixed fields such as tag and confidence and box.
- **Bounding box:** The position and size of the part of the image the answer came from.
- **Second look:** Cropping that part and asking again with more detail.
- **Not visible:** An allowed answer that tells the model it may say it cannot read something.

> 💡 **Think of It Like This**
> 
> Think of a cattle insurance surveyor in Chamarajanagar checking an ear tag. If the light is too poor he asks the farmer to bring the cow into the sun. He reads the twelve digits and writes them in the boxes on his form.
> 
> If one digit is unclear he leans in and looks closely at that part of the tag. He writes unreadable rather than guessing. Back at the office he checks the number against the policy register.
> 
> **Asking for sunlight is the quality check and the boxes on the form are the structured answer. Leaning in is the second look. Writing unreadable is the not visible answer.**

---

## 2. A Real Story: The Digit Nobody Could See

Chamarajanagar is the southernmost district of Karnataka. Many families there keep dairy cattle and insure them through their milk cooperatives.

### 2.1 The Setup

A dairy cooperative in Chamarajanagar let farmers claim cattle insurance through an app. Farmers sent a photo of the dead animal's ear tag. Manager Mahadevaswamy Siddaiah wanted claims settled within a week. Developer Rakshitha Gowda asked a vision model what the tag number was and searched for it in the policy list.

### 2.2 What Went Wrong

Many photos were taken at night or with shaking hands. The model still returned a full number every time. Where a digit was unclear it guessed. The guess usually did not match any policy and the claim was rejected as not insured.

Nobody checked the photo quality or asked the model how sure it was. In two months 38 genuine claims were rejected. Families had to travel to the office with papers to prove their cows were insured.

![Blurred night photos were accepted. The model guessed unclear digits. There was no format or record check. 38 genuine claims were rejected](../images/aad-image-understanding/guessed-digits.png)

*A confident answer from a bad photo is still a guess.*

### 2.3 Reading Photos Carefully

Rakshitha added checks before and after the model.

> 💡 **Step by Step**
> 
> - Each photo was checked for brightness and contrast and sharpness.
> - Poor photos got a clear retake message such as move into daylight.
> - The model had to return the tag and a confidence and a box and could say not visible.
> - Tags had to be exactly twelve digits.
> - Low confidence answers got a second look at the cropped box.
> - A tag with no matching policy went to staff instead of being rejected.

---

## 3. Check Quality Before the Model

A few cheap measurements catch most bad photos.

| Check | How It Is Measured | Retake Message |
|---|---|---|
| Too dark | Average brightness is low | Please move into daylight |
| Too flat | Little spread between light and dark | Please avoid glare and shadow |
| Blurred | Low variance of edges in the image | Please hold the phone steady |
| Too small | Few pixels on the object | Please move closer |
| Wrong subject | Model says the object is not in view | Please photograph the ear tag |

> **Golden Rule**
> 
> Ask for a retake when the photo is poor. A model shown a blurred image will still give an answer and that answer will look just as confident as a good one.

---

## 4. Precise Questions and Checked Answers

A vague question gets a vague answer.

- **Ask one thing:** Read the twelve digit number printed on the yellow ear tag.
- **Fix the format:** Ask for fields such as tag and confidence and box.
- **Allow not visible:** Give the model a way out when the value is unreadable.
- **Check rules:** Length and digits and ranges must match what is possible.
- **Check records:** Compare with what the business already knows.
- **Treat confidence as a hint:** A confidence number the model writes about itself is not a true probability. Reading twice and comparing or checking against records is a stronger signal.
- **Check boxes before cropping:** General chat models can return rough or wrong boxes. Make sure the box sits inside the image and pad it a little before you crop.

When the model is unsure a closer look often helps.

![The first look covers the whole photo. If confidence is above 0.85 the answer is used. If not the box is cropped and the model looks again](../images/aad-image-understanding/second-look.png)

*Zoom into the part that matters.*

### 4.1 Asking a Real Vision Model

The example in section 6 uses a stand in so it runs offline. This is what the real call looks like with the OpenAI Python SDK. The photo goes in as a base64 data URL next to one precise question. A Pydantic class fixes the answer format so the reply always has the same fields.

```python
import base64
import os
from pathlib import Path

from openai import OpenAI
from pydantic import BaseModel, Field


class EarTagRead(BaseModel):
    visible: bool
    tag: str | None = Field(description="Twelve digits in three groups of four or null when unreadable")
    confidence: float = Field(description="How sure the model is from 0 to 1")
    box: list[int] = Field(description="x y width height of the tag in pixels")


def read_tag(path):
    data_url = "data:image/png;base64," + base64.b64encode(Path(path).read_bytes()).decode()
    client = OpenAI()
    response = client.responses.parse(
        model=os.environ["VISION_MODEL"],
        input=[{
            "role": "user",
            "content": [
                {"type": "input_text", "text": "Read the twelve digit number printed on the yellow ear tag. "
                 "If any digit cannot be read set visible to false and tag to null. Do not guess."},
                {"type": "input_image", "image_url": data_url, "detail": "high"},
            ],
        }],
        text_format=EarTagRead,
    )
    return response.output_parsed


if __name__ == "__main__":
    print(read_tag("tag_day.png"))
```

Set OPENAI_API_KEY and set VISION_MODEL to any vision model on your account. The detail setting high asks the model to look at the image at full resolution which costs more tokens but helps with small digits. The parsed answer is an EarTagRead object so the format and record checks from this section can run on it directly.

---

## 5. Where Vision Models Struggle

Some tasks need extra care or a different tool.

- **Tiny text:** Crop and enlarge or use a text reading tool.
- **Counting many items:** Counts above a handful are often wrong.
- **Dials and meters:** Needle positions and odd fonts are misread.
- **Rotated or mirrored photos:** Straighten the image before asking.
- **Exact sizes:** Photos lack scale unless a known object is in view.

---

## 6. Read an Ear Tag in Python

This example draws a grey ear tag image with bright digit blocks. It makes a shaky copy by blurring and a night copy by darkening. Each photo gets brightness and contrast and sharpness scores. Only the good photo goes to a stand in vision model. Its first answer has low confidence so the code crops the box for a second look. The final tag is checked against the policy record.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Sharpness uses the variance of a Laplacian edge filter. That is a common blur test.

```python
import json
import random
import re

W, H = 200, 120


def sharp_photo():
    random.seed(5)
    img = [[60] * W for _ in range(H)]
    for x0 in range(20, 180, 16):
        for y in range(40, 80):
            for x in range(x0, x0 + 10):
                if random.random() < 0.7:
                    img[y][x] = 230
    return img


def blur(img, r=3):
    out = [[0] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            ys, xs = range(max(0, y - r), min(H, y + r + 1)), range(max(0, x - r), min(W, x + r + 1))
            out[y][x] = sum(img[j][i] for j in ys for i in xs) // (len(ys) * len(xs))
    return out


def darken(img, factor=0.15):
    return [[int(v * factor) for v in row] for row in img]


def quality(img):
    pixels = [v for row in img for v in row]
    mean = sum(pixels) / len(pixels)
    contrast = (sum((v - mean) ** 2 for v in pixels) / len(pixels)) ** 0.5
    lap = [img[y - 1][x] + img[y + 1][x] + img[y][x - 1] + img[y][x + 1] - 4 * img[y][x]
           for y in range(1, H - 1) for x in range(1, W - 1)]
    lmean = sum(lap) / len(lap)
    sharpness = sum((v - lmean) ** 2 for v in lap) / len(lap)
    problems = []
    if mean < 50:
        problems.append("too dark")
    if contrast < 25:
        problems.append("too flat")
    if sharpness < 2000:
        problems.append("blurred")
    return mean, contrast, sharpness, problems


def vision_model(name, crop=False):
    answers = {
        "tag_day.png": '{"tag": "1029 4471 3858", "confidence": 0.71, "box": [20, 40, 160, 40], "visible": true}',
        "tag_day.png crop": '{"tag": "1029 4471 3868", "confidence": 0.94, "box": [0, 0, 160, 40], "visible": true}',
    }
    return answers[name + (" crop" if crop else "")]


def check(raw):
    data = json.loads(raw)
    if set(data) != {"tag", "confidence", "box", "visible"}:
        return None, "fields missing"
    if not re.fullmatch(r"\d{4} \d{4} \d{4}", data["tag"]):
        return None, "tag is not 12 digits"
    return data, "ok"


def main():
    base = sharp_photo()
    photos = {"tag_day.png": base, "tag_shaky.png": blur(base), "tag_night.png": darken(base)}
    policy_tags = {"1029 4471 3868"}
    for name, img in photos.items():
        mean, contrast, sharpness, problems = quality(img)
        verdict = "send to model" if not problems else "ask for a retake: " + " and ".join(problems)
        print(f"{name:<14} brightness {mean:5.1f}  contrast {contrast:5.1f}  sharpness {sharpness:8.0f}  -> {verdict}")
        if problems:
            continue
        data, note = check(vision_model(name))
        print(f"  first look   tag {data['tag']}  confidence {data['confidence']}  {note}")
        if data["confidence"] < 0.85:
            x, y, w, h = data["box"]
            print(f"  low confidence so crop the box {w}x{h} at ({x},{y}) and look again")
            data, note = check(vision_model(name, crop=True))
            print(f"  second look  tag {data['tag']}  confidence {data['confidence']}  {note}")
        print(f"  matches the policy record: {data['tag'] in policy_tags}")


main()
```

### 6.2 What You Will See

Save the file as ear_tag.py and run `python ear_tag.py`.

```text
tag_day.png    brightness  79.9  contrast  54.7  sharpness    21998  -> send to model
  first look   tag 1029 4471 3858  confidence 0.71  ok
  low confidence so crop the box 160x40 at (20,40) and look again
  second look  tag 1029 4471 3868  confidence 0.94  ok
  matches the policy record: True
tag_shaky.png  brightness  79.7  contrast  36.9  sharpness       52  -> ask for a retake: blurred
tag_night.png  brightness  11.9  contrast   8.0  sharpness      476  -> ask for a retake: too dark and too flat and blurred
```

### 6.3 How the Code Works

1. **sharp_photo and blur and darken.** Make the three test photos as grids of grey values.
2. **quality.** Works out mean brightness and contrast and Laplacian variance and lists problems.
3. **vision_model.** A stand in that returns structured answers for the full photo and the crop.
4. **check.** Parses the answer and checks the fields and that the tag is twelve digits.
5. **The second look.** Runs when confidence is below 0.85 using the returned box.

Look at the three photos. The shaky photo scored 52 for sharpness against nearly 22,000 for the good one and was sent back. A night photo was too dark and flat. On the good photo the first read had a wrong digit at confidence 0.71. The cropped second look read 3868 and matched the policy.

### 6.4 Try These Changes Yourself

1. Change the blur radius to 1 and see if the shaky photo passes.
2. Make the stand in return a tag with eleven digits and watch check refuse it.
3. Add a visible false answer and write the message the farmer should hear.

---

## 7. Common Mistakes

These mistakes turn a vision model into a guessing machine.

### 7.1 Mistakes Teams Make

- Sending every photo without a quality check.
- Asking open questions such as what is in this image.
- Accepting free text instead of fixed fields.
- Not letting the model say it cannot read something.
- Skipping format and record checks.
- Rejecting users when a read fails instead of asking staff.

> **Golden Rule**
> 
> Give the model a way to say not visible. Without it the model fills the gap with a guess.

---

## 8. Interview Questions

These questions check whether you can use images in an agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why check photo quality first? | Models give confident answers even from bad photos. |
| How can blur be measured? | Variance of an edge filter such as the Laplacian. |
| Why ask for a fixed format? | So the answer can be checked by code. |
| What is a second look? | Cropping the relevant box and asking again. |
| Why allow a not visible answer? | So the model does not guess. |
| What should happen when a read fails? | Ask for a retake or send it to staff. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check light and contrast and sharpness first.
- Ask one precise question with fixed fields.
- Allow the model to say not visible.
- Crop and look again when unsure.
- Check answers against rules and records.

### 9.2 What Comes Next

Many images are really documents. The next lesson **Document and PDF Processing** covers bills and forms and reports.

