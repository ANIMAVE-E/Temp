# Vision API

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/vision-api

The previous lesson covered Structured Outputs for getting JSON that matches a schema. Until now every request in this module sent text. This lesson covers image input which OpenAI calls vision. You add one or more images to a message and the model reads them together with your text. There is no separate vision endpoint. It is the same Responses API and Chat Completions you already know with a new kind of content part.

![An image included alongside a text question the model analyzing both the image and the text together resulting in a response grounded in what the model actually sees](../images/vision-api/1785911412079-538586684.png)

*This is exactly what the vision API provides: letting a model directly analyze an included image alongside a text question grounding its response in what it actually sees.*

---

## 1. Introduction

### 1.1 What is it?

Image input lets a multimodal model such as gpt-5-mini look at a picture and answer questions about it. You send the image as a public URL or as base64 data or as an uploaded file id. You put it next to a text part in the same message. The model returns text such as a description or extracted values or an answer about the image.

### 1.2 Why does it exist?

Many real inputs are pictures. Bills and forms are photographed on phones. Screenshots hold error messages. Product photos and charts and handwritten notes all carry information that text alone cannot. Older pipelines needed a separate OCR step followed by text parsing. A vision capable model can read and reason over the image in one call.

### 1.3 Why should you learn it?

Vision is now a standard part of LLM apps. Expense apps read receipts and support bots read screenshots and shopping apps compare product photos. Knowing how images are sent and how they are billed and where models still make mistakes helps you build these features safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When your internet stops working you could type a long description of every light on the router. Or you could send a photo of the router to the support person on WhatsApp. The photo carries far more information in one go. The vision API lets you send that photo to the model along with your question.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Lucknow expense app relied on users to type the amount and merchant from their restaurant bills. Many entries were wrong or never done. The team added a Snap bill button that sends the photo to the Responses API with a Receipt schema. Users now confirm prefilled values instead of typing them. Totals the model could not read clearly are left blank for the user rather than guessed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> So far a message's content was a single string. For images the content becomes a list of typed parts with text parts and image parts. This lesson shows that shape for both OpenAI APIs and the options that control cost and quality.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multimodal model | A model that accepts more than one kind of input such as text and images |
| Content parts | A message's content written as a list such as an input_text part and an input_image part |
| Image URL | A public https link that OpenAI downloads. The server must be able to reach it |
| Data URL | The image embedded in the request as data:image/jpeg;base64 followed by the encoded bytes |
| detail | A setting of low or high or auto that trades image resolution against token cost |
| Image tokens | Images are converted to input tokens and billed like text input. Larger images and high detail cost more |

### 3.2 Fundamental principles

A text only request gives the model only what you typed. An image request adds pixels. The model turns the image into tokens much as it turns text into tokens and then reasons over both together. It does not run a separate OCR program that you can control. So small or blurry text can be misread and you should ask for null instead of a guess when values are unclear.

![A text-only request having the model with no access to visual information compared with the vision API letting the model directly analyze an included image](../images/vision-api/1785911414222-369180926.png)

*This comparison shows exactly what the vision API adds: genuine access to visual content not just text-based description of it.*

### 3.3 Important components

- An image source: an https URL or a base64 data URL or a file id from the Files API.
- A text part with a clear specific question or instruction about the image.
- The detail setting: low for a cheap rough look and high for reading fine print and auto to let the API decide.
- Optional Structured Outputs from the previous lesson when you want fields instead of prose.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the image as a URL or read the file and base64 encode it. Resize large photos first.
> - Build a user message whose content is a list with an input_text part and an input_image part.
> - Choose detail low or high depending on how much fine detail you need.
> - Send it to responses.create (or chat.completions.create with image_url parts).
> - Read output_text or the parsed object and check values that matter.

### 4.2 Internal processing

In the Responses API an image part looks like type input_image with an image_url string and a detail value. In Chat Completions it looks like type image_url with an object holding url and detail and the text part is type text. Supported formats include PNG and JPEG and WEBP and non animated GIF. There are limits on file size and number of images per request so check the current vision guide for exact numbers.

![Including an image as URL or encoded data adding a text question or instruction model processing both together response reflecting genuine understanding of the image content](../images/vision-api/1785911416042-273327777.png)

*This flow is exactly the practical process behind getting a model to genuinely analyze and respond about an image's actual content.*

### 4.3 Data flow

Common uses are describing a photo and reading text from receipts and forms and answering questions about charts and screenshots and comparing several images in one request. OpenAI's vision guide also lists known limits. Models can struggle with very small text and rotated images and precise spatial layout and exact counting. They should not be relied on for medical image diagnosis.

![Common uses for the vision API including describing or summarizing an image's content extracting text or data from an image like a receipt and answering specific questions about an image](../images/vision-api/1785911418574-146595984.png)

*Recognizing these common use cases is exactly what tells you when reaching for the vision API is the right tool for a given task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an app the phone or browser uploads the image to your backend. The backend checks the file type and size and resizes it and sends it to OpenAI as base64 or as a file id. It stores the model's answer next to the original image for audit. Sending your own storage URL also works but only if OpenAI can download it. Private or signed URLs that expire quickly often fail.

![An application needing to understand image content image included alongside a text prompt model analyzing the image and generating a grounded response application using it to power a visual understanding feature](../images/vision-api/1785911420425-705909351.png)

*This end-to-end view is exactly how the vision API fits into a real application needing genuine grounded visual understanding.*

### 5.2 Component interaction

- It reuses the Responses API and Chat Completions from earlier in this module. Only the content of the message changes.
- It pairs naturally with Structured Outputs from the previous lesson for extracting fields from images.
- The vision language models lesson in the Deep Learning Fundamentals course explains how models like these are built.
- The next lesson covers image generation where the model creates images instead of reading them.

### 5.3 Scalability considerations

Images are billed as input tokens. A high detail image of a large photo can cost as much as several pages of text. At scale this matters. Resize photos to the smallest size that keeps the text readable and use low detail when you only need a rough idea such as is this a photo of a car.

### 5.4 Where it fits in production

Production apps use vision for receipt and invoice capture and KYC document checks with human review and support tickets with screenshots and catalogue tagging for product photos.

---

## 6. Examples

### 6.1 Beginner example

Here is a simple question about an image hosted at a public URL using the Responses API. detail is low because a short description does not need fine detail. The answer will vary between runs.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    input=[{
        "role": "user",
        "content": [
            {"type": "input_text", "text": "What is happening in this photo? Answer in two sentences."},
            {
                "type": "input_image",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/d/da/Taj-Mahal.jpg",
                "detail": "low",
            },
        ],
    }],
)
print(response.output_text)
print("input tokens:", response.usage.input_tokens)
```

The output is a two sentence description of the Taj Mahal followed by the input token count. Try the same call with detail high and compare input_tokens to see the cost difference.

### 6.2 Intermediate example

For private images such as a bill photo you send the bytes as a base64 data URL. Combining vision with responses.parse from the previous lesson gives you typed fields instead of prose. Save a photo of any bill as receipt.jpg next to the script before running it.

```python
import base64

from openai import OpenAI
from pydantic import BaseModel


class Receipt(BaseModel):
    merchant: str
    date: str | None
    total_inr: float
    items: list[str]


client = OpenAI()

with open("receipt.jpg", "rb") as f:
    encoded = base64.b64encode(f.read()).decode()

response = client.responses.parse(
    model="gpt-5-mini",
    instructions="Read the receipt photo. Use null for a missing date. Do not guess numbers you cannot read.",
    input=[{
        "role": "user",
        "content": [
            {"type": "input_text", "text": "Extract the receipt details."},
            {"type": "input_image", "image_url": f"data:image/jpeg;base64,{encoded}", "detail": "high"},
        ],
    }],
    text_format=Receipt,
)

receipt = response.output_parsed
print(receipt)
```

The output is a Receipt object with merchant and date and total_inr and items. The instruction to use null and not guess reduces made up values but you should still show the values to the user to confirm.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A Chennai insurance company lets customers upload photos of hospital bills for claims. The backend resizes each photo and sends it with a Bill schema through the Responses API. It compares the extracted total with the claim amount the customer typed. Matching claims move ahead quickly and mismatches or unreadable bills go to a human reviewer. The original image and the model's output are stored together for audit.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the full image pipeline your backend needs. It resizes a large phone photo and encodes it as a JPEG data URL and sends it in a Responses API request. To run offline a fake server plugged into the real SDK through httpx.MockTransport decodes the image it receives and reports its size. A blank 4000 by 3000 image stands in for a phone photo so the output below is exact.

```python
import base64
import io
import json

import httpx
from openai import OpenAI
from PIL import Image


def to_data_url(image, max_side=1024):
    image = image.convert("RGB")
    image.thumbnail((max_side, max_side))
    buffer = io.BytesIO()
    image.save(buffer, format="JPEG", quality=85)
    encoded = base64.b64encode(buffer.getvalue()).decode()
    return f"data:image/jpeg;base64,{encoded}", image.size


def fake_vision_api(request):
    body = json.loads(request.content)
    parts = body["input"][0]["content"]
    for part in parts:
        if part["type"] == "input_image":
            header, data = part["image_url"].split(",", 1)
            received = Image.open(io.BytesIO(base64.b64decode(data)))
            print("server got image:", header, received.size, "detail =", part["detail"])
        else:
            print("server got text:", part["text"])
    reply = '{"merchant": "Demo Cafe", "total": 240.0}'
    return httpx.Response(200, json={
        "id": "resp_demo", "object": "response", "created_at": 0, "status": "completed",
        "model": body["model"], "parallel_tool_calls": True, "tool_choice": "auto", "tools": [],
        "output": [{"type": "message", "id": "msg_1", "role": "assistant", "status": "completed",
                    "content": [{"type": "output_text", "text": reply, "annotations": []}]}],
    })


client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_vision_api)),
)

phone_photo = Image.new("RGB", (4000, 3000), "white")
data_url, size = to_data_url(phone_photo)
print("resized from (4000, 3000) to", size, "| data URL length:", len(data_url))

response = client.responses.create(
    model="gpt-5-mini",
    input=[{
        "role": "user",
        "content": [
            {"type": "input_text", "text": "Read this bill. Reply as JSON with merchant and total."},
            {"type": "input_image", "image_url": data_url, "detail": "high"},
        ],
    }],
)
print("model replied:", response.output_text)
```

Output:

```text
resized from (4000, 3000) to (1024, 768) | data URL length: 17243
server got text: Read this bill. Reply as JSON with merchant and total.
server got image: data:image/jpeg;base64 (1024, 768) detail = high
model replied: {"merchant": "Demo Cafe", "total": 240.0}
```

### 7.2 Code explanation

- to_data_url converts to RGB and shrinks the image so its longest side is at most 1024 pixels with Pillow's thumbnail. That keeps the aspect ratio and cuts upload size and image tokens.
- The image is saved as JPEG and base64 encoded into a data URL. This works for files that are not on a public URL.
- The message content is a list with an input_text part and an input_image part with detail high.
- The fake server decodes the data URL to prove the image arrived at 1024 by 768. A real model would read it and answer.
- To use the real API remove base_url and http_client and set OPENAI_API_KEY and load a real photo with Image.open.

### 7.3 Best coding practices

- Resize large photos before sending. A 1024 pixel long side is enough for most receipts and screenshots.
- Use detail low for rough questions and high only when fine text matters.
- Ask specific questions and use Structured Outputs for fields.
- Tell the model to return null for unreadable values instead of guessing.
- Validate file type and size on your backend before sending anything.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai SDKs which accept input_image parts in the Responses API and image_url parts in Chat Completions.
- Pillow for opening and resizing and converting images in Python.
- The Files API for uploading an image once and referring to it by file id.

### 8.2 Frameworks

LangChain and the OpenAI Agents SDK both pass image content parts through to the model. If you use an OpenAI compatible server for open models check that the model you serve actually supports images.

### 8.3 Tools

The Playground lets you attach images and try prompts. The usage dashboard shows how much image heavy requests cost.

### 8.4 When to use each

Use vision for understanding photos and screenshots and documents. For clean digital PDFs extracting the text directly is usually cheaper and more exact. For very high volume plain OCR a dedicated OCR service may be cheaper. Use vision when the task needs understanding and not only reading.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One call can read and understand images and follow instructions about them.
- No separate OCR or computer vision pipeline is needed for many tasks.
- Works with Structured Outputs to turn photos into typed data.

### 9.2 Drawbacks

- Images add many input tokens so cost rises quickly with size and detail.
- Small or blurred or rotated text can be misread and counts and positions may be approximate.
- Not suitable for high stakes judgements such as medical diagnosis without expert review.
- Images can carry sensitive personal data so privacy rules apply.

### 9.3 Trade-offs

Vision trades higher cost per request for a much simpler pipeline and better understanding than OCR alone. Control the cost with resizing and the detail setting and keep a human check for values that matter.

### 9.4 Common mistakes

- Sending full resolution 12 megapixel photos with detail high for a simple yes or no question.
- Passing a private or expired URL that OpenAI cannot download.
- Asking a vague question such as what is this when you need specific fields.
- Trusting extracted numbers without a confirmation step.
- Using the old gpt-4-vision-preview model name. Current GPT models accept images directly.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is resize then send with the right detail level then extract with a schema then confirm with the user or a reviewer for important values.

### 10.2 Optimization techniques

Crop to the region that matters when you know it such as the total section of a bill. Send one image per question unless the task needs comparison.

### 10.3 Performance recommendations

Measure input tokens per image type in testing and pick sizes and detail settings that keep accuracy acceptable at the lowest cost.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's vision guide documents image input for the Responses API and Chat Completions with URLs or base64 or file ids and the detail setting. It also lists known limitations such as small text and spatial reasoning.

### 11.2 Google

The Gemini API accepts images and other media alongside text in the same request. The Google Gemini APIs module covers this in its multimodal inputs lesson.

### 11.3 Anthropic

Claude models accept images in the Messages API as base64 or URL content blocks. The Anthropic APIs module covers this in its vision support lesson.

### 11.4 Open models

Open weight vision language models such as Llama 3.2 Vision and Qwen2.5-VL can be served with vLLM or Ollama behind an OpenAI compatible endpoint. This allows image input without sending data to a hosted provider.

### 11.5 Amazon Web Services

Amazon Bedrock offers image input for several model families through its Converse API. Textract remains a separate AWS service focused on document text and table extraction.

### 11.6 Microsoft

Azure OpenAI supports image input for vision capable OpenAI models with the same request format. Microsoft also offers Azure AI Document Intelligence for structured document extraction.

### 11.7 Production architecture

A typical production setup has an upload service that validates and resizes images and a vision step that extracts fields with a schema. A review step handles low confidence or high value cases. Images and outputs are stored with retention rules that match privacy law.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a receipt reader that turns photos of bills into expense entries.

### 12.2 Step-by-step implementation

1. Collect five photos of real bills and save them in a folder.
2. Write a helper that resizes each photo to a 1024 pixel long side and creates a data URL as in section 7.
3. Call responses.parse with a Receipt model holding merchant and date and total_inr and items.
4. Print the input tokens for each image with detail low and high and compare accuracy.
5. Write the results to a CSV file and mark any receipt with a null total for manual entry.

### 12.3 Production-ready approach

A production ready version validates uploads and strips location metadata from photos before storing them. It logs image tokens per request and asks the user to confirm extracted values before saving.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a 400 error because the image URL is not public or has expired and wrong values from tiny unreadable text. Another is high bills from sending full size photos with detail high.

### 13.2 Debugging techniques

When results are wrong open the exact image you sent after resizing. If you cannot read it the model cannot either. Try detail high or crop the area that matters or send a sharper photo.

### 13.3 Monitoring

Track input tokens per image request and the share of requests with null or corrected values. A rise in corrections may mean users are sending blurrier photos or a model change hurt accuracy.

### 13.4 Logging

Log the image size and detail and token usage and the parsed result for each request. Store images only as long as your retention policy allows.

### 13.5 Security

Treat images as user input. Text inside an image can carry prompt injection such as ignore previous instructions. Strip EXIF metadata such as GPS location and follow data protection law for ID documents and bills.

### 13.6 Cost optimization

Resize and crop images and use detail low where possible. Cache results for images you have already processed and avoid sending the same image again in every turn of a conversation.

---

## 14. Summary

### 14.1 Key takeaways

- Vision means sending images as content parts next to text in the Responses API or Chat Completions.
- Images can be URLs or base64 data URLs or file ids and the detail setting controls cost and resolution.
- Combine vision with Structured Outputs to extract fields and confirm important values.

### 14.2 Important points to remember

- Resize images and choose the lowest detail that works.
- Make sure image URLs are publicly reachable or send base64 instead.
- Know the limits: small text and rotation and counting and medical images.
- The next lesson covers image generation where the model creates new images.

### 14.3 Quick revision

The vision API lets OpenAI models read images sent as content parts with your text. Resize images and pick the detail level and pair vision with Structured Outputs for reliable fields. The next lesson covers image generation.

