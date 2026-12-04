# Multimodal Inputs

*AI Engineer › Prompting & APIs › Google Gemini APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multimodal-inputs

The previous lesson covered text generation the core capability of Gemini APIs. This lesson covers multimodal inputs combining text image and audio together in a single request.

![Text image and audio combined in one request processed together by Gemini resulting in a reply grounded in every provided input type](../images/multimodal-inputs/1785912603773-655439665.png)

*This is exactly what multimodal inputs provide: combining several types of content in one request and getting a reply grounded in all of them.*

---

## 1. Introduction

### 1.1 What is it?

Multimodal inputs let you send text together with images and audio and video and PDF documents in one request to Gemini. Gemini models were trained on these modalities together so one request can ask a question that needs all of them. For example a photo of a pump plus a voice note from the technician plus a written question.

### 1.2 Why does it exist?

Multimodal inputs exist because many real tasks genuinely mix content types like a photo with a spoken question about it. Combining them in one request lets Gemini reason about all of it together.

### 1.3 Why should you learn it?

This connects directly to vision support covered in the Anthropic APIs module and audio APIs covered in the OpenAI APIs module. Gemini takes images and audio and video in the same contents list without a separate audio endpoint. Knowing how to build that list and how much each modality costs in tokens is a core skill for any Gemini based product.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Showing someone a photo while asking a spoken question about it rather than describing everything in writing is how multimodal inputs let an application communicate with Gemini.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed an assistant that could analyze an uploaded chart image while also reading the user's written question about it. Sending both together as a multimodal request let Gemini answer accurately in one step.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Text generation covered in the previous lesson handles text alone. Multimodal inputs extend that same request to include image and audio content together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multimodal request | A request combining more than one type of content such as text and image |
| contents | The list you pass to client.models.generate_content. It can mix plain strings and Part objects and PIL images |
| Part | One piece of content. types.Part.from_bytes holds inline media and types.Part.from_uri points to an uploaded file |
| mime_type | The format label of a media part such as image/jpeg or audio/mp3 or video/mp4 or application/pdf |
| Modality | A specific type of content such as text or image or audio or video |
| Inline data versus Files API | Small media can be sent inline as bytes. Large or reused files are uploaded once and referenced by URI |

### 3.2 Fundamental principles

A single modal input has only one type of content such as text alone. Multimodal inputs combine several in one request. Gemini turns every part into tokens in the same context window and reasons over them together. So the order of parts matters. Short text labels such as Photo of the pump placed before each media part help the model link your question to the right input.

![Single-modal input having only one type of content like text alone compared with multimodal inputs combining text image and audio in one request](../images/multimodal-inputs/1785912605864-951990381.png)

*This comparison shows exactly what makes multimodal inputs powerful: several content types reasoned about together not separately.*

### 3.3 Important components

- A text part carrying written instructions or questions. Plain Python strings become text parts automatically.
- An image part carrying a photo or chart or screenshot.
- An audio part carrying speech or other sound. Gemini can transcribe and understand it directly.
- A video part carrying recorded footage. Gemini samples frames and also hears the audio track.
- A document part such as a PDF which Gemini reads page by page including tables and images.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Gather the different input types needed for the task.
> - Combine them into a single multimodal request.
> - Gemini processes every input type together.
> - The reply draws on all the provided input types.

### 4.2 Internal processing

The SDK turns your contents list into one user turn made of parts. Inline media is base64 encoded in the request body. On Google's side each part is converted to tokens. On Gemini 2.x models a small image costs 258 tokens and larger images are split into tiles of 258 tokens each. Audio costs about 32 tokens per second and video about 263 tokens per second. Newer models let you trade detail for tokens with a media_resolution setting. Use client.models.count_tokens to measure the real number for your model before you go to production.

All parts share the same context window. A ten minute video can use well over a hundred thousand tokens so a long video and a long document in the same request can fill the window quickly.

![Gathering the different input types needed combining them into a single multimodal request Gemini processing every input type together reply drawing on all provided input types](../images/multimodal-inputs/1785912607479-889923062.png)

*This flow is exactly the practical process behind reasoning across combined text image and audio content.*

### 4.3 Data flow

Data moves from your app as raw files. Each file becomes either an inline Part with bytes and mime_type or a reference to a file uploaded through the Files API. The parts and your question go out in one contents list. The reply comes back as text in response.text with token counts per modality in response.usage_metadata.

![Input types Gemini supports including text written words and instructions image photos charts and screenshots and audio and video spoken or recorded content](../images/multimodal-inputs/1785912609541-59914723.png)

*Recognizing these input types together is exactly what a developer needs to build a genuinely multimodal request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing to reason across multiple input types combines text image and audio into a single request. Gemini processes every input type together and the application uses a reply grounded in all provided context.

![An application needing to reason across multiple input types text image and audio combined into a single request Gemini processing every input type together application using a reply grounded in all provided context](../images/multimodal-inputs/1785912611260-104608174.png)

*This end-to-end view is exactly how multimodal inputs fit into a real application reasoning across several content types.*

### 5.2 Component interaction

- The previous lesson covered text generation where contents was a single string. Multimodal inputs extend that same contents list with media parts.
- This connects directly to vision support covered in the Anthropic APIs module and audio APIs covered in the OpenAI APIs module.
- The File Upload APIs lesson later in this module covers how to send large media that is too big to send inline.
- The next lesson covers function calling letting Gemini request a real action.

### 5.3 Scalability considerations

Inline data has a per request size limit so large videos and long recordings should go through the Files API instead. Media tokens are billed like text tokens. Resize images and trim audio and video to the part that matters before sending them in high volume systems.

### 5.4 Where it fits in production

Production applications use multimodal inputs for tasks like analyzing a chart with an accompanying question or reviewing a video alongside written notes.

---

## 6. Examples

### 6.1 Beginner example

Send one photo and one question. This needs the google-genai package and a GEMINI_API_KEY environment variable. gemini-flash-latest is an alias that always points to the current Flash model. Pin a specific model name in production if you need stable behaviour.

```python
from google import genai
from google.genai import types

client = genai.Client()

with open("pump.jpg", "rb") as f:
    photo_bytes = f.read()

response = client.models.generate_content(
    model="gemini-flash-latest",
    contents=[
        types.Part.from_bytes(data=photo_bytes, mime_type="image/jpeg"),
        "What maintenance issue does this photo show? Answer in three bullet points.",
    ],
)

print(response.text)
print(response.usage_metadata.prompt_token_count)

```

### 6.2 Intermediate example

Combine a photo and a voice note with labels so Gemini knows which input is which. count_tokens shows the cost before you send the real request.

```python
from google import genai
from google.genai import types

client = genai.Client()

with open("pump.jpg", "rb") as f:
    photo = types.Part.from_bytes(data=f.read(), mime_type="image/jpeg")
with open("technician_note.mp3", "rb") as f:
    voice = types.Part.from_bytes(data=f.read(), mime_type="audio/mp3")

contents = [
    "Photo of the pump:",
    photo,
    "Technician's voice note:",
    voice,
    "Combine both. List the fault, how sure you are and the next step.",
]

print(client.models.count_tokens(model="gemini-flash-latest", contents=contents).total_tokens)

response = client.models.generate_content(
    model="gemini-flash-latest",
    contents=contents,
    config=types.GenerateContentConfig(
        system_instruction="You are a maintenance assistant for a water utility in Pune.",
        temperature=0.2,
    ),
)
print(response.text)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A field inspection tool sends a photo of equipment along with a recorded voice note describing the issue letting Gemini produce a single grounded assessment from both inputs together.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs offline. It creates a small photo and a five second voice note in memory and wraps both as Part objects with the right mime types. It then checks the total size to decide between inline data and the Files API.

```python
import io
import math
import struct
import wave

from google.genai import types
from PIL import Image

INLINE_LIMIT_MB = 20


def make_photo() -> bytes:
    buffer = io.BytesIO()
    Image.new("RGB", (1024, 768), color=(90, 120, 160)).save(buffer, format="JPEG", quality=85)
    return buffer.getvalue()


def make_voice_note(seconds: int = 5, rate: int = 16000) -> bytes:
    buffer = io.BytesIO()
    with wave.open(buffer, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        frames = b"".join(
            struct.pack("<h", int(8000 * math.sin(2 * math.pi * 440 * i / rate)))
            for i in range(seconds * rate)
        )
        wav.writeframes(frames)
    return buffer.getvalue()


photo = types.Part.from_bytes(data=make_photo(), mime_type="image/jpeg")
voice = types.Part.from_bytes(data=make_voice_note(), mime_type="audio/wav")
question = "The photo shows a water pump and the voice note is the technician. What is wrong and what should be done next?"

contents = [photo, voice, question]

total_mb = sum(len(p.inline_data.data) for p in (photo, voice)) / 1_000_000
print("Parts:", [p.inline_data.mime_type for p in (photo, voice)] + ["text"])
print(f"Inline media size: {total_mb:.2f} MB")
print("Send inline" if total_mb < INLINE_LIMIT_MB else "Upload with the Files API first")

```

### 7.2 Code explanation

Running it prints:

```text
Parts: ['image/jpeg', 'audio/wav', 'text']
Inline media size: 0.17 MB
Send inline
```

- make_photo and make_voice_note create sample media so the script needs no files. In a real app you read bytes from an upload.
- types.Part.from_bytes wraps bytes with a mime_type. A plain file name string would be sent as text and not as an image.
- contents mixes Part objects and a normal string. The SDK converts the string to a text part.
- The size check uses 20 MB as a safe inline budget. Check the current limit in the Gemini docs and switch to the Files API above it.

### 7.3 Best coding practices

- Only include the input types genuinely needed for the task.
- Label each media part with a short text part placed before it.
- Always set the correct mime_type. A wrong type gives an error or a poor answer.
- Measure tokens with count_tokens for your real media sizes before estimating cost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The google-genai Python SDK (imported as from google import genai). It replaced the older google-generativeai package which is deprecated.
- Pillow for resizing images and ffmpeg or pydub for trimming and converting audio and video before sending them.

### 8.2 Frameworks

LangChain and LlamaIndex both have Gemini integrations that accept multimodal messages. Vertex AI offers the same models with enterprise controls through the same google-genai SDK.

### 8.3 Tools

The Files API in the Gemini API stores large media for about 48 hours so you can reference it in many requests. Google AI Studio is useful for trying a multimodal prompt by hand before writing code.

### 8.4 When to use each

Use multimodal inputs whenever a task genuinely depends on reasoning across more than one type of content together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multimodal inputs let Gemini reason about several content types together in a single request.
- They avoid the need to manually describe one content type like an image in text before sending it.

### 9.2 Drawbacks

- Combining large media files increases request size and token cost.
- Poor quality in any one input such as a blurry image or a noisy recording can reduce overall accuracy.
- Long videos and audio can fill the context window and leave little room for the answer.

### 9.3 Trade-offs

Multimodal inputs trade some added request size and complexity for genuinely richer more grounded reasoning.

### 9.4 Common mistakes

- Including unnecessary input types that add size without contributing to the answer.
- Sending low quality media such as a blurry image or noisy audio clip.
- Passing a file path string instead of the file bytes so Gemini only sees the text of the path.
- Sending a large video inline instead of uploading it with the Files API.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice includes only the input types genuinely relevant to the task and keeps media quality reasonably high.

### 10.2 Optimization techniques

Resize or compress large media files to a reasonable size before including them balancing accuracy against request size.

### 10.3 Performance recommendations

Test multimodal accuracy against the real-world combinations of content types your application will actually encounter.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini app and Google AI Studio accept images and audio and video and documents in one conversation which is the same capability the API exposes.

### 11.2 Field service

Inspection and maintenance apps combine a photo of equipment with a voice note from the technician and ask the model for a fault summary.

### 11.3 Media and education

Learning platforms send lecture videos with a question to produce chapter summaries and quiz questions.

### 11.4 Retail catalogues

Online sellers send a product photo with a few spec lines and ask for a listing title and description.

### 11.5 Document processing

Finance teams send scanned PDFs and photos of bills together to extract totals and dates into structured data.

### 11.6 Language learning

Speaking practice apps send a learner's recorded answer together with the expected sentence and ask for pronunciation feedback.

### 11.7 Production architecture

A typical production architecture validates each upload type and size. It sends small media inline and uploads large media through the Files API. It labels each part and logs token usage by modality.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a field inspection helper. It takes a photo and a short voice note and returns a fault summary with a confidence level and a next step.

### 12.2 Step-by-step implementation

1. Write a function that turns an uploaded file into a Part with the correct mime_type.
2. Build a contents list with a text label before each media part and a final question.
3. Call count_tokens and print the token count before calling generate_content.
4. Print the reply and the usage_metadata.
5. Discuss what would happen if the image were very low quality or the audio were silent.

### 12.3 Production-ready approach

A production-ready approach validates and resizes media inputs includes only relevant content types and pairs media with a specific guiding question.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is unexpectedly poor accuracy caused by low-quality media like a blurry image or noisy audio clip.

### 13.2 Debugging techniques

When a multimodal reply seems inaccurate check the quality of each included input type individually.

### 13.3 Monitoring

Monitor multimodal request volume and average request size especially as media file sizes grow.

### 13.4 Logging

Log which input types were included in each request supporting debugging of unexpected replies.

### 13.5 Security

Handle uploaded media that may contain sensitive visual or audio information with the same privacy care applied to other sensitive user data.

### 13.6 Cost optimization

Resize images and trim audio and video before sending them since media is billed as tokens. Use a lower media resolution setting on models that support it when fine detail is not needed. Reuse uploaded files instead of sending the same bytes again.

---

## 14. Summary

### 14.1 Key takeaways

- Multimodal inputs combine text with images and audio and video and documents in one contents list.
- Media goes in as types.Part.from_bytes for small files or as an uploaded file reference for large ones.
- Every modality becomes tokens in the same context window.
- Media quality and clear labels significantly affect accuracy.

### 14.2 Important points to remember

- Include only the input types genuinely relevant to the task.
- Keep media quality reasonably high across all input types.
- The next lesson covers function calling letting Gemini request a real action.

### 14.3 Quick revision

Multimodal inputs combine text image and audio in a single request letting Gemini reason across every content type together. The next lesson covers function calling letting Gemini request a real action.

