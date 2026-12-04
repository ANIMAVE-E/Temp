# Visual Question Answering

*AI Engineer › Fine-Tuning › Multimodal Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/visual-question-answering

The previous lesson covered image captioning where a model writes a general description of an image. This lesson covers visual question answering or VQA. Here a vision-language model is fine-tuned to answer a specific question about an image such as how many items are on the shelf or is the price tag visible.

![An image plus a question about it fine-tuned to answer based on visual content producing an accurate grounded answer](../images/visual-question-answering/1785873291592-532692759.png)

*This is exactly what visual question answering does: it trains a model to answer a specific question grounded in the actual visual content of an image.*

---

## 1. Introduction

### 1.1 What is it?

Visual question answering takes two inputs which are an image and a question in text. It returns a short answer in text. The answer must come from what is actually in the image. Fine-tuning for VQA trains a vision-language model on image and question and answer triples from your domain.

Earlier VQA systems treated the task as classification over the 3000 or so most common answers. Modern systems use a generative vision-language model such as PaliGemma or Qwen-VL or SmolVLM or Llama 3.2 Vision. These write the answer token by token. Fine-tuning them looks like chat fine-tuning with an image added to the user turn.

### 1.2 Why does it exist?

A caption cannot answer every question. A shopkeeper wants to know if the Maggi shelf is empty. An insurer wants to know if the windshield is cracked. A blind user wants to know if the milk packet has expired. Each needs a targeted answer about one detail in the image.

### 1.3 Why should you learn it?

General vision-language models answer many visual questions out of the box. They are often weak on domain images such as shelf photos or X-rays or crop leaves or Indian documents. Fine-tuning on a few thousand labeled triples is how teams close that gap. The recipe here also carries over to OCR in the next lesson and to other image to text tasks.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You send a photo of a restaurant menu to a friend and ask is there anything vegetarian under 200 rupees? Your friend does not describe the whole menu. They look for veg items and check prices and answer yes the paneer roll is 180. VQA trains a model to do this kind of targeted looking.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An FMCG company sends field agents to 20000 kirana stores. Agents photograph the shelves and a supervisor answers fixed questions. Is our product present? How many facings? Is the promotional strip visible? A VLM fine-tuned on a few thousand labeled shelf photos answers these questions automatically. Supervisors then only review the low confidence answers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The vision-language models lesson explained how an image encoder feeds image tokens into a language model. The captioning lesson trained that model to describe images. VQA adds the question. The model must now use the question to decide which part of the image matters.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Visual grounding | Linking an answer to the specific region of the image it comes from |
| VQA triple | One training example made of an image and a question and an answer |
| Vision-language model (VLM) | A model with an image encoder and a language model that reads image tokens and text tokens together |
| VQAv2 | A widely used benchmark with about a million questions on COCO images and 10 human answers per question |
| VQA accuracy | An answer is fully correct if at least 3 of the 10 humans gave it. Fewer matches give partial credit |
| DocVQA and ChartQA and TextVQA | Benchmarks for questions about documents and charts and text in natural images |
| Hallucination | An answer about something that is not in the image |

### 3.2 Fundamental principles

Captioning has one input which is the image. VQA has two which are the image and the question. The question tells the model where to look and what kind of answer to give. That may be a number or yes or no or a colour or a name.

![Image captioning describing an image in general compared with visual question answering answering a specific question about it](../images/visual-question-answering/1785873294088-318224401.png)

*This comparison is exactly why visual question answering requires connecting specific question wording to specific visual details not just producing a general description.*

Answers are short. That makes evaluation simpler than captioning because you can compare the answer with human answers after normalising it. It also makes errors obvious. A wrong count is simply wrong. There is no partial credit for nice wording.

### 3.3 Important components

- A base VLM that already follows instructions about images.
- A dataset of image and question and answer triples from your domain with a mix of question types.
- A chat template that puts the image and question in the user turn and the answer in the assistant turn.
- Label masking so the loss is computed only on answer tokens and not on image or question tokens.
- Parameter efficient fine-tuning such as LoRA so training fits on a single GPU.
- An evaluation set scored with normalised exact match or VQA accuracy for each question type.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the questions your product needs answered and collect images that cover them.
> - Label answers with a written guide. For example write counts as digits and yes or no in lower case.
> - Measure the base VLM zero shot on a held out set.
> - Fine-tune with LoRA on the triples. Mask everything except the answer tokens.
> - Evaluate again for each question type and inspect failures.
> - Deploy with a confidence check or a review step for high stakes answers.

### 4.2 Internal processing

The image encoder turns the image into a grid of patch vectors. A projector maps these into the language model's embedding space as image tokens. The chat template places them before the question tokens. The language model reads image tokens and question tokens together and generates the answer. During fine-tuning cross entropy is computed only on the answer tokens. So the model learns to answer and not to repeat the question.

![Images questions and answers used to fine-tune a vision-language model connecting visual details to question wording answering new questions](../images/visual-question-answering/1785873296048-589259542.png)

*This flow is exactly how visual question answering fine-tuning teaches a model to reliably ground its answers in actual image content.*

### 4.3 Data flow

Question types change what the model must do. Counting needs it to find and count objects. Yes or no needs it to check one fact. Attribute questions need colour or size or material. Reading questions need text in the image. Spatial questions ask what is left of the bottle.

![Types of questions VQA models handle including counting how many objects and identification like what color or object](../images/visual-question-answering/1785873298470-34975268.png)

*This is exactly the kind of specific targeted question visual question answering is trained to handle accurately.*

Counting and reading small text are the usual weak spots. Track them separately in evaluation.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Images and questions arrive from an app. The processor resizes and tiles the image and builds the chat prompt. The fine-tuned VLM generates a short answer. A post processing step normalises it. For example four becomes 4. The answer then goes to the app or to a review queue if it fails a check.

![A vision-language model plus VQA training data fine-tuned to ground answers in visual content deployed for accessibility or visual assistant applications](../images/visual-question-answering/1785873300390-840041791.png)

*This end-to-end view is exactly how visual question answering fine-tuning fits into building a practical grounded visual assistant.*

### 5.2 Component interaction

- Vision-language models from the first lesson of this module provide the base architecture.
- Image captioning from the previous lesson uses the same training setup without a question.
- LoRA and other PEFT methods from earlier in this course make VLM fine-tuning affordable.
- The next lesson covers OCR models. Many VQA questions about documents depend on reading text well.

### 5.3 Scalability considerations

Image tokens dominate cost. One high resolution image can become hundreds or thousands of tokens. Lower the image resolution or the number of tiles where detail is not needed. Batch requests and use an inference server with VLM support for high volume.

### 5.4 Where it fits in production

VQA is used in retail shelf audits and insurance claim photos and quality inspection and accessibility apps. It also appears in document workflows that ask a fixed question on every page. For example what is the invoice total?

---

## 6. Examples

### 6.1 Beginner example

Run the scoring code in section 7.1 to see how VQA accuracy gives credit when several humans agree. Then ask a small pretrained VLM five questions about your own photos and score its answers by hand.

### 6.2 Intermediate example

Collect 500 shelf or product photos with three questions each. Fine-tune SmolVLM-256M-Instruct with LoRA using the script in section 7.1. Compare accuracy on counting and yes or no and brand questions before and after.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An agritech app lets farmers photograph a leaf and ask in Hindi is this disease or a nutrient problem? The team fine-tunes a multilingual VLM on labeled leaf photos with questions and answers in Hindi and English written by agronomists. Answers below a confidence threshold are routed to a human expert instead of being shown.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block builds one training example in the chat format VLMs use. It also scores answers the way the VQA benchmark does. It runs offline.

```python
import re
from collections import Counter

NUMBERS = {"zero": "0", "one": "1", "two": "2", "three": "3", "four": "4",
           "five": "5", "six": "6", "seven": "7", "eight": "8", "nine": "9", "ten": "10"}

def normalize(answer):
    words = re.sub(r"[^\w\s]", "", answer.lower()).split()
    words = [NUMBERS.get(w, w) for w in words if w not in {"a", "an", "the"}]
    return " ".join(words)

def vqa_accuracy(prediction, human_answers):
    counts = Counter(normalize(a) for a in human_answers)
    return min(counts[normalize(prediction)] / 3, 1.0)

def to_chat_example(image_path, question, answer):
    return {
        "image": image_path,
        "messages": [
            {"role": "user", "content": [
                {"type": "image"},
                {"type": "text", "text": question},
            ]},
            {"role": "assistant", "content": [
                {"type": "text", "text": answer},
            ]},
        ],
    }

if __name__ == "__main__":
    example = to_chat_example("shop_001.jpg", "How many packets of Parle-G are on the shelf?", "4")
    print(example["messages"][0]["content"][1]["text"], "->", example["messages"][1]["content"][0]["text"])

    humans = ["4", "four", "4", "4 packets", "5", "4", "four", "4", "4", "3"]
    for pred in ["Four.", "5", "4 packets", "6"]:
        print(f"{pred!r:12} accuracy = {vqa_accuracy(pred, humans):.2f}")
```

Output:

```text
How many packets of Parle-G are on the shelf? -> 4
'Four.'      accuracy = 1.00
'5'          accuracy = 0.33
'4 packets'  accuracy = 0.33
'6'          accuracy = 0.00
```

Four. normalises to 4 and seven humans said 4 or four so it gets full credit. Only one human said 5 so it gets one third. The official VQAv2 script averages this rule over subsets of 9 of the 10 humans. The simple form above is the version usually quoted.

The second block fine-tunes a small VLM with LoRA and then answers a question about a new photo. It downloads the model and expects your own image files. It needs a GPU for practical speed. The key step is in collate. Every token up to the end of the question is set to -100 so the loss is only on the answer.

```python
import torch
from peft import LoraConfig, get_peft_model
from PIL import Image
from transformers import (AutoModelForImageTextToText, AutoProcessor, Trainer,
                          TrainingArguments)

MODEL = "HuggingFaceTB/SmolVLM-256M-Instruct"
processor = AutoProcessor.from_pretrained(MODEL)
model = AutoModelForImageTextToText.from_pretrained(MODEL, dtype=torch.bfloat16)
model = get_peft_model(model, LoraConfig(r=8, lora_alpha=16, lora_dropout=0.05,
                                         target_modules=["q_proj", "k_proj", "v_proj", "o_proj"]))
model.print_trainable_parameters()

train_rows = [
    {"image": "shop_001.jpg", "question": "How many packets of Parle-G are on the shelf?", "answer": "4"},
    {"image": "shop_002.jpg", "question": "Is the price tag visible?", "answer": "yes"},
]

def messages_for(question, answer=None):
    msgs = [{"role": "user", "content": [{"type": "image"}, {"type": "text", "text": question}]}]
    if answer is not None:
        msgs.append({"role": "assistant", "content": [{"type": "text", "text": answer}]})
    return msgs

def collate(rows):
    images = [[Image.open(r["image"]).convert("RGB")] for r in rows]
    full = [processor.apply_chat_template(messages_for(r["question"], r["answer"])) for r in rows]
    prompts = [processor.apply_chat_template(messages_for(r["question"]), add_generation_prompt=True) for r in rows]
    batch = processor(text=full, images=images, return_tensors="pt", padding=True)
    labels = batch["input_ids"].clone()
    labels[batch["attention_mask"] == 0] = -100
    for i, (prompt, image) in enumerate(zip(prompts, images)):
        prompt_len = processor(text=[prompt], images=[image], return_tensors="pt")["input_ids"].shape[1]
        start = int((batch["attention_mask"][i] == 0).sum()) if processor.tokenizer.padding_side == "left" else 0
        labels[i, start:start + prompt_len] = -100
    batch["labels"] = labels
    return batch

args = TrainingArguments(output_dir="vqa-lora", num_train_epochs=3, per_device_train_batch_size=2,
                         learning_rate=1e-4, remove_unused_columns=False, report_to="none")
Trainer(model=model, args=args, train_dataset=train_rows, data_collator=collate).train()

model.eval()
image = Image.open("shop_003.jpg").convert("RGB")
prompt = processor.apply_chat_template(messages_for("How many packets of Parle-G are on the shelf?"),
                                       add_generation_prompt=True)
inputs = processor(text=[prompt], images=[[image]], return_tensors="pt")
out = model.generate(**inputs, max_new_tokens=10)
print(processor.batch_decode(out[:, inputs["input_ids"].shape[1]:], skip_special_tokens=True)[0])
```

### 7.2 Code explanation

- normalize lower cases the answer and strips punctuation and articles and maps number words to digits. Without this four and 4 would be counted as different answers.
- vqa_accuracy gives min(matches / 3, 1). Three matching humans are enough for full credit.
- to_chat_example uses an image placeholder in the user content. The processor replaces it with image tokens.
- AutoModelForImageTextToText loads a VLM for generation. dtype is the current name of the old torch_dtype argument.
- get_peft_model adds LoRA adapters to the attention projections so only a small share of weights train.
- In collate the prompt length is found by processing the prompt alone with add_generation_prompt=True. Those positions and padding become -100.
- At inference the generated ids after the prompt are decoded to get only the answer.

### 7.3 Best coding practices

- Fix the answer format in your labeling guide and normalise model output the same way.
- Mask image and question tokens in the labels.
- Keep a held out set for each question type.
- Start from the smallest VLM that meets accuracy. Image tokens make large models costly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with AutoModelForImageTextToText and AutoProcessor.
- PEFT for LoRA and QLoRA adapters.
- TRL whose SFTTrainer supports vision-language fine-tuning with its own collators.
- Datasets for loading public VQA sets such as VQAv2 and DocVQA and ChartQA.

### 8.2 Frameworks

Unsloth and LLaMA-Factory and ms-swift offer ready recipes for VLM fine-tuning with LoRA. They wrap the same idea of chat template plus masked labels plus adapters.

### 8.3 Tools

Label Studio supports image plus text question and answer labeling. vLLM and TGI can serve many popular VLMs for inference after fine-tuning.

### 8.4 When to use each

| Situation | Approach |
|---|---|
| General photos and open questions | A strong general VLM with good prompts |
| Fixed questions on domain images | Fine-tune a small VLM with LoRA |
| Questions mostly about printed text | Combine OCR with a text LLM or use a document VLM |
| Exact counts or measurements are critical | A detection model that counts objects plus VQA for the rest |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Targeted answers about exactly the detail a user cares about.
- Small fine-tuned VLMs can match large general models on narrow domains at lower cost.
- Short answers are easy to score and to check with rules.

### 9.2 Drawbacks

- Counting and tiny text remain hard.
- Models may answer from language priors instead of the image. Asked what colour is the banana they say yellow even when it is green.
- Image tokens make training and inference costlier than text tasks.

### 9.3 Trade-offs

A larger VLM handles more question types but costs more per image. A small fine-tuned VLM is cheap and accurate on its trained questions but weak outside them. For a fixed set of business questions the small fine-tuned model usually wins.

### 9.4 Common mistakes

- Computing loss on the image and question tokens as well as the answer.
- Inconsistent answer formats in training labels such as 4 and four and 4 packets.
- Evaluating with exact string match without normalisation.
- Leaking near duplicate photos of the same shelf into both train and test sets.

---

## 10. Best Practices

### 10.1 Industry standards

Report accuracy for each question type with a clear normalisation rule. For public comparisons use the standard VQAv2 or DocVQA or ChartQA metrics. Split train and test by location or by session so similar photos do not appear in both.

### 10.2 Optimization techniques

Use LoRA or QLoRA to fit training on one GPU. Lower the image resolution if your questions do not need fine detail. Add targeted examples for the weakest question type. Include some unanswerable questions with the answer cannot tell so the model learns to say so.

### 10.3 Performance recommendations

Test language prior bias on purpose. Ask questions where the common answer is wrong for that image. A model that relies on priors will fail these and that tells you it is not looking closely enough.

---

## 11. Real Company Usage

### 11.1 Google PaliGemma

Google released PaliGemma as an open VLM designed to be fine-tuned. Google also published fine-tuned checkpoints for tasks such as VQAv2 and DocVQA and TextVQA.

### 11.2 OpenAI and Be My Eyes

Be My Eyes built its Be My AI feature on OpenAI's GPT-4 with vision. Blind and low vision users photograph something and ask questions about it. This is VQA through a general model rather than a fine-tuned small one.

### 11.3 Meta

Meta's Llama 3.2 Vision models accept an image and a question and can be fine-tuned with common open source tooling for domain VQA.

### 11.4 Hugging Face SmolVLM

Hugging Face released the SmolVLM family including a 256M parameter model. It is small enough to fine-tune on a single consumer GPU. Hugging Face also published guides for fine-tuning VLMs with TRL.

### 11.5 Amazon

Amazon Bedrock hosts multimodal models such as Amazon Nova that take images with a text question. Teams use them for document and image question answering without hosting a model.

### 11.6 Microsoft

Microsoft's Seeing AI app describes scenes and reads text for blind and low vision users. Microsoft also releases small open multimodal models in the Phi family that accept images.

### 11.7 Production architecture

A typical pipeline has image upload and quality checks for blur and size. Then the fine-tuned VLM with a fixed question template. Then answer normalisation and rule checks. Then storage and a review queue for low confidence or failed checks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a shelf checker. Take 200 photos of a shelf at home or in a shop. Label answers to three fixed questions. How many bottles are there? Is brand X present? Is any slot empty? Fine-tune a small VLM and score it.

### 12.2 Step-by-step implementation

1. Write the labeling guide with answer formats.
2. Label 200 photos and convert them with to_chat_example.
3. Score the base model with vqa_accuracy for each question type.
4. Fine-tune with the LoRA script and keep 40 photos for testing.
5. Score again and look at every wrong counting answer.

### 12.3 Production-ready approach

Ship the LoRA adapter with a pinned base model version. Normalise and validate answers. Log the image id and question and answer and score. Retrain when new store layouts or packaging appear.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between training and inference templates. If training used one chat template and inference builds the prompt by hand the model sees a different format and quality drops. Another is images loaded in the wrong colour mode such as RGBA or CMYK. Always convert to RGB.

### 13.2 Debugging techniques

Ask the same question about a blank image. If the model still answers confidently it is relying on priors. Check per question type accuracy and look at the images for the failures. Is the object too small or cut off or blurred?

### 13.3 Monitoring

Watch answer distributions. A sudden rise in yes or in one count value often means a new camera or a new layout. Sample answers each week for human review.

### 13.4 Logging

Log the model and adapter version with the question template and the normalised answer. Store image ids rather than raw images in logs when images contain people or documents.

### 13.5 Security

Images can contain faces and ID cards and addresses. Get consent and blur or remove sensitive regions in training data where possible. Images can also carry prompt injection text. Do not let text read from an image change system behaviour.

### 13.6 Cost optimization

Use the smallest VLM that meets accuracy. Reduce image resolution and tiles. Fine-tune only LoRA adapters so one base model can serve several tasks.

---

## 14. Summary

### 14.1 Key takeaways

- VQA answers a specific question about an image using a vision-language model.
- Fine-tuning uses image and question and answer triples in a chat template with loss only on the answer.
- Normalise answers and score each question type separately.
- Counting and small text and language priors are the usual weak points.

### 14.2 Important points to remember

- Mask image and question tokens in the labels.
- Keep answer formats consistent.
- The next lesson covers OCR models which read text inside images.

### 14.3 Quick revision

Visual question answering fine-tunes a VLM to answer targeted questions about images. Data is image and question and answer triples. Training uses LoRA with loss on the answer only. Evaluation uses normalised answers scored for each question type. The next lesson covers OCR models.

