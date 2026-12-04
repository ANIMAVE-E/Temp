# Image Generation

*AI Engineer › Hugging Face Ecosystem › Diffusers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/image-generation

The previous lesson covered the vision API analyzing an existing image. This lesson covers image generation the opposite direction: having a model create a brand-new image from a text description.

![A text description of a desired image given to an image generation model resulting in brand-new visual content produced from text alone](../images/image-generation/1785911510211-463657746.png)

*This is exactly what image generation does: taking a text description and producing entirely new original visual content matching it.*

---

## 1. Introduction

### 1.1 What is it?

Image generation is an API capability that creates a brand-new image from a text description. The vision API from the previous lesson reads an image and returns text. Image generation does the reverse. You send text and get back pixels.

On the OpenAI platform this lives in the Images API at the endpoint POST /v1/images/generations. In the Python SDK it is the method client.images.generate(). The current models are the GPT Image family such as gpt-image-1 and its newer versions. The older DALL-E 2 and DALL-E 3 models are legacy and you will mostly meet them in old tutorials.

### 1.2 Why does it exist?

Many products need custom visuals. Think of a blog header or a product mock-up or an illustration for a lesson. Hiring a designer for every small asset is slow and costly. Stock photos rarely match exactly. Describing the image in a sentence and getting a draft in a few seconds fills that gap.

### 1.3 Why should you learn it?

As an AI engineer you will be asked to add features like "generate a thumbnail" or "show the product in a new background". Knowing the request parameters and the response format and the cost and latency profile lets you build these features properly instead of copying a snippet that breaks in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Describing a design idea to an illustrator and having them create original artwork based on that description is similar to what image generation does translating a text description directly into new visual content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed custom illustrations for a product feature but lacked the time and budget for a dedicated designer on every small asset. Using image generation to quickly produce draft visuals from text descriptions solved the immediate need.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Vision API covered in the previous lesson analyzes existing images. Image generation is the complementary capability producing new visual content rather than understanding existing content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Image generation | Creating a new image from a text description |
| Text-to-image prompt | The text description guiding what the generated image should look like |
| Model | Which image model to use such as gpt-image-1 |
| Size | The output resolution such as 1024x1024 or 1536x1024 (landscape) or 1024x1536 (portrait) |
| Quality | low or medium or high for GPT Image models. Higher quality costs more and takes longer |
| n | How many images to generate from one prompt |
| b64_json | The base64 encoded image data returned in the response. GPT Image models always return this |
| Image edit | A related endpoint (client.images.edit) that changes an existing image using a prompt |

### 3.2 Fundamental principles

The vision API analyzes an existing image provided as input. Image generation instead creates a brand-new image from a text description.

![The vision API analyzing an existing image provided as input compared with image generation creating a brand-new image from a text description](../images/image-generation/1785911512075-440260321.png)

*This comparison shows exactly the complementary opposite direction of image generation compared to vision analysis.*

### 3.3 Important components

- A text prompt that describes the subject and style and composition of the image.
- The model name. GPT Image models are the current choice. DALL-E models are legacy.
- Output controls such as size and quality and n and output_format (png or jpeg or webp).
- The response object. Its data list holds one item per image and each item carries b64_json that you decode and save.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a clear text description of the desired image.
> - Send the description to the image generation endpoint.
> - The model generates a new image matching that description.
> - The application receives and uses the generated image.

### 4.2 Internal processing

You never see the model internals through the API but a rough picture helps. Older models like DALL-E 2 and DALL-E 3 were diffusion models. They start from random noise and remove noise step by step until an image that matches the text appears. OpenAI describes the GPT Image models as natively multimodal. The same kind of model that understands text and images also produces the image. This is why GPT Image models follow long detailed prompts well and can render readable text inside an image better than older models.

Either way the work is heavy. Generating one high quality image takes many seconds where a short text reply takes about a second. That single fact shapes most design decisions in this lesson.

![Writing a clear text description sending it to the image generation endpoint model generating a new image matching the description application receiving and using the generated image](../images/image-generation/1785911513637-382454444.png)

*This flow is exactly the practical process behind turning a text description into new usable visual content.*

### 4.3 Data flow

The request carries the prompt plus model and size and quality and n. The response comes back as JSON. Its data field is a list with one entry per image. For GPT Image models each entry holds b64_json which is the image encoded as base64 text. Your code decodes it into bytes and saves it or uploads it to storage like S3. The response also has a usage field with token counts because GPT Image models are billed by tokens. Older DALL-E models could instead return a temporary URL that expired after about an hour so you had to download the file quickly.

![Key parameters in an image generation request including the text prompt describing the desired image size specifying dimensions and number of images to generate per request](../images/image-generation/1785911515379-477497747.png)

*Understanding these parameters together is exactly what a developer needs to construct an effective image generation request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing custom visual content sends a text description to the image generation endpoint. The model generates a new image matching the description and the application uses that generated image directly.

![An application needing custom visual content text description sent to the image generation endpoint model generating a new image matching the description generated image used directly in the application](../images/image-generation/1785911517001-257985753.png)

*This end-to-end view is exactly how image generation fits into a real application needing custom original visual content.*

### 5.2 Component interaction

- The next lesson covers audio APIs converting between speech and text.
- This connects directly to the vision API covered in the previous lesson as the opposite direction of multimodal capability.
- It also connects to image captioning from the Computer Vision Tasks module of Deep Learning Fundamentals which addresses the reverse task of describing an existing image.
- The moderation APIs lesson later in this module matters here too because user prompts for images must be checked before they reach the model.

### 5.3 Scalability considerations

Image requests take much longer than text requests. A synchronous web request can easily time out. In production you usually put the job on a queue and let a worker call the API and store the result. The frontend polls or gets a notification when the image is ready. Rate limits for image models are also lower than for text models so a burst of users can quickly hit HTTP 429 errors. Retry with exponential backoff and cache images for repeated prompts.

### 5.4 Where it fits in production

Common uses are article header images and marketing drafts and product photos placed in new scenes and personalised greeting cards and quick design ideas. In most of these a human still reviews the result before it goes public.

---

## 6. Examples

### 6.1 Beginner example

Generate one simple illustration and save it to disk. The model returns base64 text so the last step decodes it into bytes.

```python
import base64
from openai import OpenAI

client = OpenAI()

result = client.images.generate(
    model="gpt-image-1",
    prompt="A friendly cartoon robot waving hello. Simple flat illustration on a white background.",
    size="1024x1024",
    quality="low",
    n=1,
)

image_bytes = base64.b64decode(result.data[0].b64_json)
with open("robot.png", "wb") as f:
    f.write(image_bytes)
print("Saved robot.png with", len(image_bytes), "bytes")
```

### 6.2 Intermediate example

Generate three landscape options for the same prompt so an editor can pick the best one. Each extra image adds to the cost so keep n small.

```python
import base64
from openai import OpenAI

client = OpenAI()

prompt = "Header illustration for an article about monsoon cooking in Kerala. Flat vector style. No text."
result = client.images.generate(
    model="gpt-image-1",
    prompt=prompt,
    size="1536x1024",
    quality="medium",
    n=3,
)

for i, item in enumerate(result.data, start=1):
    with open(f"option_{i}.png", "wb") as f:
        f.write(base64.b64decode(item.b64_json))
print("Saved", len(result.data), "options for a human to pick from")
```

A related task is editing an existing image. client.images.edit takes your photo plus a prompt and returns a new image. This is how you place a product photo in a new scene.

```python
import base64
from openai import OpenAI

client = OpenAI()

with open("product.png", "rb") as product_photo:
    result = client.images.edit(
        model="gpt-image-1",
        image=product_photo,
        prompt="Place this steel water bottle on a wooden desk next to a laptop. Keep the bottle exactly as it is.",
        size="1024x1024",
    )

with open("product_scene.png", "wb") as f:
    f.write(base64.b64decode(result.data[0].b64_json))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content platform uses image generation to automatically produce custom header illustrations for articles based on their titles giving each piece a unique relevant visual without needing a dedicated designer for every article.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below does the parts you own in every image feature. It builds a structured prompt and validates the request before you spend money and decodes the base64 response into a real PNG file. It runs offline with a tiny sample PNG so you can test it without an API key. In real use you would pass request to client.images.generate(**request) and send result.data[0].b64_json to save_b64_png.

```python
import base64
import struct
from pathlib import Path

ALLOWED_SIZES = {"1024x1024", "1536x1024", "1024x1536", "auto"}
ALLOWED_QUALITY = {"low", "medium", "high", "auto"}


def build_prompt(subject, style, composition, avoid):
    parts = [subject.rstrip(".") + ".", f"Style: {style}.", f"Composition: {composition}."]
    if avoid:
        parts.append("Avoid: " + ", ".join(avoid) + ".")
    return " ".join(parts)


def build_image_request(prompt, size="1024x1024", quality="medium", n=1):
    if size not in ALLOWED_SIZES:
        raise ValueError(f"Unsupported size {size}")
    if quality not in ALLOWED_QUALITY:
        raise ValueError(f"Unsupported quality {quality}")
    if not 1 <= n <= 4:
        raise ValueError("Ask for between 1 and 4 images")
    return {"model": "gpt-image-1", "prompt": prompt, "size": size, "quality": quality, "n": n}


def save_b64_png(b64_text, path):
    data = base64.b64decode(b64_text)
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("Not a PNG image")
    width, height = struct.unpack(">II", data[16:24])
    Path(path).write_bytes(data)
    return width, height, len(data)


if __name__ == "__main__":
    prompt = build_prompt(
        subject="A friendly cartoon robot waving hello",
        style="simple flat illustration with soft pastel colours",
        composition="robot centred on a plain white background",
        avoid=["text", "logos"],
    )
    request = build_image_request(prompt, size="1024x1024", quality="low")
    print(request["prompt"])
    print(request["size"], request["quality"], request["n"])

    try:
        build_image_request(prompt, size="800x600")
    except ValueError as error:
        print("Rejected:", error)

    fake_b64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII="
    print(save_b64_png(fake_b64, "robot.png"))
```

Output:

```text
A friendly cartoon robot waving hello. Style: simple flat illustration with soft pastel colours. Composition: robot centred on a plain white background. Avoid: text, logos.
1024x1024 low 1
Rejected: Unsupported size 800x600
(1, 1, 68)
```

### 7.2 Code explanation

- build_prompt turns separate fields for subject and style and composition and things to avoid into one clear prompt. Structured prompts give more predictable images than one vague line.
- build_image_request rejects unsupported sizes and quality values and too many images before any API call so a bug never costs money.
- save_b64_png decodes the base64 text and checks the PNG signature and reads the width and height from the PNG header before writing the file.
- The sample PNG is 1 by 1 pixel which is why the last line prints (1, 1, 68). A real 1024x1024 image gives (1024, 1024, ...) with a much larger byte count.

### 7.3 Best coding practices

- Write clear specific prompts including style or composition guidance for more predictable images.
- Validate size and quality and n in your own code before calling the API.
- Decode b64_json and store the file in your own storage. Do not keep large base64 strings in your database.
- Set a generous timeout and run generation in a background worker rather than inside a user's web request.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK with client.images.generate and client.images.edit.
- Pillow for resizing or converting generated images and boto3 for uploading them to S3.
- Hugging Face diffusers if you want to run open image models such as Stable Diffusion on your own GPU.

### 8.2 Frameworks

Other hosted options include Google's Imagen models through the Gemini API and Vertex AI and models on Amazon Bedrock. The request shape differs per provider but the ideas of prompt and size and count and decoding the output are the same.

### 8.3 Tools

OpenAI's official playground provides an interactive way to experiment with image generation prompts before writing application code.

### 8.4 When to use each

Use a hosted API like OpenAI's when you want good quality with no infrastructure. Use an open model with diffusers when you need full control or very high volume or must keep data on your own servers. Use image edits instead of fresh generation when the image must keep a real product or person exactly as it is.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An application can produce custom visuals directly from text in seconds.
- Drafts and variations that took a designer hours now take minutes which frees designers for final polish.
- Edits let you reuse real product photos in many new scenes.

### 9.2 Drawbacks

- Generated images can contain visual artifacts such as wrong hands or garbled small text or details that do not match the prompt.
- Image generation has much higher latency and cost per request than text generation.
- Prompts and outputs pass through the provider's safety system so some requests are refused.

### 9.3 Trade-offs

Image generation trades some added latency and cost for the ability to produce custom original visual content quickly from text alone.

### 9.4 Common mistakes

- Writing a vague prompt and getting an unpredictable result.
- Calling the API inside a web request with a short timeout and failing on slow generations.
- Expecting a URL from GPT Image models. They return b64_json so code that reads data[0].url gets None.
- Using high quality and a large n for every request and getting a surprise bill.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes clear specific prompts including style and composition details for more predictable image generation results.

### 10.2 Optimization techniques

Start with low quality while you iterate on prompts and switch to medium or high only for final images. Generate multiple variations only where a human will actually choose between them. Cache results for prompts that repeat such as the same product with the same background.

### 10.3 Performance recommendations

Design the user experience around image generation's longer latency like showing a clear loading state rather than a frozen interface.

---

## 11. Real Company Usage

### 11.1 Google

Google offers its Imagen image models to developers through the Gemini API and Vertex AI.

### 11.2 OpenAI

OpenAI's GPT Image models power its Images API and image creation inside ChatGPT. The earlier DALL-E models are now legacy.

### 11.3 Meta

Meta has built image generation into its Meta AI assistant across WhatsApp and Instagram and Facebook.

### 11.4 Canva

Canva offers text-to-image generation inside its design editor through its Magic Media feature so users can create an image and drop it straight into a design.

### 11.5 Amazon

Amazon Bedrock provides image generation models such as Amazon's own Nova Canvas and models from Stability AI.

### 11.6 Microsoft

Microsoft offers OpenAI's image models through Azure OpenAI and uses image generation in consumer products such as Microsoft Designer.

### 11.7 Production architecture

A typical production architecture uses image generation for specific well-defined creative needs with a human review step for important use cases.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an article header generator. It takes an article title and a short summary and builds a structured prompt and requests three landscape options at low quality and saves them for an editor to pick. Start with the offline code from section 7 and add the real API call at the end.

### 12.2 Step-by-step implementation

1. Write a vague prompt such as "header for monsoon cooking article" and a structured one using build_prompt.
2. Validate both requests with build_image_request.
3. Send the structured request with client.images.generate and n=3 and size 1536x1024.
4. Decode each b64_json and save the files and record the prompt next to them.
5. Compare the vague and structured results and note what the extra detail changed.

### 12.3 Production-ready approach

A production-ready approach writes clear specific prompts generates multiple variations for important use cases and designs the UI around the technology's inherent latency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two bugs show up again and again. The first is reading data[0].url from a GPT Image response and getting None because these models return b64_json. The second is a request that times out because generation took longer than the HTTP client or the load balancer allowed.

### 13.2 Debugging techniques

When generated images do not match expectations review and refine the prompt for specificity and clarity testing variations systematically.

### 13.3 Monitoring

Monitor image generation latency and success rate over time since these directly affect user experience.

### 13.4 Logging

Log the prompts used for image generation requests supporting analysis of which prompt patterns produce the best results.

### 13.5 Security

Check user prompts with the moderation API before generation and keep a record of what was requested. The image models also apply their own safety checks and may refuse a prompt. Handle that refusal as a normal error and show the user a clear message. Never let users generate images of real private people or brand logos for misleading use.

### 13.6 Cost optimization

GPT Image models are billed by tokens and larger sizes and higher quality use more tokens. Use low quality for drafts and keep n small and cache repeated prompts. Read the usage field in each response to track spend per feature.

---

## 14. Summary

### 14.1 Key takeaways

- Image generation creates a brand-new image from a text description through client.images.generate.
- GPT Image models are current. They return base64 image data that you must decode and store.
- Size and quality and n control both the result and the cost.
- It has higher latency and cost than text generation so run it in the background.

### 14.2 Important points to remember

- Write clear specific prompts including style guidance for more predictable results.
- Design the user experience around image generation's longer latency.
- The next lesson covers audio APIs converting between speech and text.

### 14.3 Quick revision

Image generation creates a brand-new image directly from a text description complementing the vision API's opposite direction of visual understanding. The next lesson covers audio APIs converting between speech and text.

