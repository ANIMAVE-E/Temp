# Multimodal Agent Architecture

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multimodal-agent-architecture

People do not only type. A farmer sends a photo of a sick leaf with a voice note and a soil test report. Shopkeepers forward bills and screenshots. A **multimodal agent** takes in more than one kind of input. These include text and images and audio and documents and video. Its architecture decides where each input goes and how much of it the model sees. It also decides how the files are stored and how the answer points back to the input it came from. A poor design either throws away detail or floods the model with data it does not need.

![Text and photos and voice and files reach a router that checks each input type. Each goes to the right handler. A media store keeps the files and the context holds references. The agent answers and cites the inputs](../images/aad-multimodal-agent-architecture/overview.png)

*One router and one store and many handlers.*

This lesson covers the two main designs and the router and the media store. It also covers cost and privacy. A Python example then routes a planter's question with a photo and a voice note and a report.

---

## 1. Understanding Multimodal Agents

These words describe agents that handle many kinds of input.

- **Modality:** A kind of input or output such as text or image or audio or video.
- **Multimodal model:** A model that takes images and sometimes audio directly along with text.
- **Converter pipeline:** Turning every input into text first with separate models and then using a text model.
- **Router:** The part that detects each input's type and sends it to the right handler.
- **Media reference:** A short id that points to a stored file instead of the file itself.
- **Grounding:** Linking each claim in the answer to the input it came from.

> 💡 **Think of It Like This**
> 
> Think of a coffee research station near Chikmagalur that receives letters and leaf samples and phone messages from planters. A clerk at the gate sorts each item. Leaves go to the plant doctor and reports go to the soil lab and calls go to the advisor.
> 
> Samples are kept in a labelled cold room. The advisor's notes say see sample 14 instead of copying the whole leaf into the file. The final advice says which sample showed what.
> 
> **The gate clerk is the router and the cold room is the media store. See sample 14 is a media reference and the advice naming the sample is grounding.**

---

## 2. A Real Story: The Leaf That Lost Its Colour

Chikmagalur in Karnataka is where coffee was first grown in India. Its estates grow two main kinds of coffee on the hills of the Western Ghats.

### 2.1 The Setup

A planters association in Chikmagalur ran an advisory agent on a messaging app. Advisor Manjunath Shetty wanted planters to get quick help with pests and diseases. Developer Kavana Bhat turned every photo into a one line caption with a small model. A text agent then answered from the caption.

### 2.2 What Went Wrong

A planter sent a close photo of a leaf. The caption said green leaf with brown spots. It left out the orange powder on the underside that marks coffee leaf rust. The agent suggested a spray for a different problem.

Full size photos were also pasted into every later turn of the chat history. Replies slowed to half a minute and the model bill rose sharply. Before an agronomist noticed 60 planters had received the wrong spray advice.

![Each photo was turned into a one line caption. The orange powder under the leaf was lost. Full size photos went into every turn. 60 planters got the wrong spray advice](../images/aad-multimodal-agent-architecture/caption-only.png)

*A caption keeps only what the caption model chose to say.*

### 2.3 A Proper Multimodal Design

Kavana rebuilt the agent around a router and a store.

> 💡 **Step by Step**
> 
> - A router checked each file's type from its first bytes and not from its name.
> - Photos were resized and sent to a multimodal model that looked at the pixels.
> - Voice notes went to speech to text and reports went to page by page extraction.
> - Each file was stored once and the chat history kept only a short reference.
> - The answer named which input each finding came from.
> - Blurred or distant photos led the agent to ask for a closer one.

---

## 3. Two Ways to Build

Most multimodal agents use one of two designs or a mix of both.

![In the first design a photo goes to a caption model that writes a sentence and a text agent reads only the sentence. In the second design the photo is resized to a safe size and a multimodal model sees the pixels and answers from the image itself](../images/aad-multimodal-agent-architecture/two-designs.png)

*Converting to text first throws away detail.*

| Design | Good For | Weak At |
|---|---|---|
| Converter pipeline | Speech and scanned text where words are the point | Colour and shape and layout and anything the converter skips |
| Native multimodal model | Photos and charts and screens where detail matters | Cost when images are large or many |
| Mix of both | Voice through speech to text and images through a vision model | Needs a good router |

> **Golden Rule**
> 
> Send images to a model that can see them when the detail matters. A caption written by a small model decides in advance what the agent is allowed to know.

---

## 4. The Router and the Media Store

Two parts hold the whole design together.

- **Detect by content:** Read the first bytes of each file to find its real type. File names can lie.
- **One handler per type:** Images to the vision model and audio to speech to text and documents to extraction.
- **Store once:** Keep each file in object storage under an id made from its content.
- **Reference in context:** Put the id and a short summary in the history and fetch the file only when needed.
- **Pass references to the model too:** Most model APIs accept an image as a URL or an uploaded file id as well as inline base64 so the same file is not uploaded again on every turn.
- **Keep links:** Record which file and page or region each finding came from.

---

## 5. Cost and Privacy

Images and audio are large and often personal.

- **Resize first:** Shrink photos so the long side is around 1,500 pixels. Larger images cost more and rarely help.
- **Crop when you can:** Send the part of the image that matters.
- **Cap the count:** Limit how many images go into one request.
- **Remove location data:** Phone photos often carry GPS details in hidden EXIF fields. Strip them before storing.
- **Protect people:** Blur faces and ID numbers that the task does not need.

---

## 6. Route Multimodal Input in Python

This example creates four inputs. There is a typed question and a 4032 by 3024 leaf photo and a 14 second voice note and a three page soil report. A router detects each type from its first bytes. It plans the right handling for each and reads the photo size from the PNG header to plan a resize. Each file is stored under an id made from its content. Last it compares the size of a context with references against one with every file pasted in.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The image token figure uses the rule Anthropic publishes for Claude which is width times height divided by 750. Other providers count image tokens in their own ways such as by tiles.

```python
import base64
import hashlib
import json
import struct
import tempfile
import wave
import zlib
from pathlib import Path

MAX_SIDE = 1568


def make_png(path, width, height):
    raw = b"".join(b"\x00" + b"\x30\x80\x30" * width for _ in range(height))
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def make_wav(path, seconds):
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(16000)
        out.writeframes(b"\x00\x00" * 16000 * seconds)


def make_pdf(path, pages):
    body = "".join(f"{i + 3} 0 obj << /Type /Page >> endobj\n" for i in range(pages))
    path.write_bytes(f"%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\n{body}%%EOF\n".encode())


def kind_of(data):
    if data.startswith(b"\x89PNG"):
        return "image"
    if data[:4] == b"RIFF" and data[8:12] == b"WAVE":
        return "audio"
    if data.startswith(b"%PDF-"):
        return "document"
    return "text"


def image_plan(data):
    width, height = struct.unpack(">II", data[16:24])
    scale = min(1.0, MAX_SIDE / max(width, height))
    new_w, new_h = int(width * scale), int(height * scale)
    return f"{width}x{height} resized to {new_w}x{new_h}  about {width * height // 750} tokens -> {new_w * new_h // 750}"


def audio_plan(path):
    with wave.open(str(path), "rb") as src:
        return f"{src.getnframes() / src.getframerate():.0f} s voice note -> speech to text"


def document_plan(data):
    return f"{data.count(b'/Type /Page ')} pages -> text and tables extracted per page"


def store(media, data, kind):
    ref = f"{kind[:3]}_{hashlib.sha256(data).hexdigest()[:8]}"
    media[ref] = data
    return ref


def main():
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        make_png(folder / "leaf.png", 4032, 3024)
        make_wav(folder / "note.wav", 14)
        make_pdf(folder / "soil_test.pdf", 3)
        (folder / "question.txt").write_text("Brown spots on the arabica leaves near the lower rows. What should I spray?")
        media, context = {}, []
        for name in ("question.txt", "leaf.png", "note.wav", "soil_test.pdf"):
            path = folder / name
            data = path.read_bytes()
            kind = kind_of(data)
            if kind == "text":
                context.append({"type": "text", "text": data.decode()})
                print(f"{name:<14} {kind:<9} kept as text")
                continue
            plan = {"image": lambda: image_plan(data), "audio": lambda: audio_plan(path),
                    "document": lambda: document_plan(data)}[kind]()
            ref = store(media, data, kind)
            context.append({"type": kind, "ref": ref})
            print(f"{name:<14} {kind:<9} {plan}  stored as {ref}")
        inline = sum(len(base64.b64encode(d)) for d in media.values())
        print(f"context with references  {len(json.dumps(context))} characters")
        print(f"same media pasted inline {inline:,} characters of base64")
        print(f"media store holds {len(media)} files the agent can fetch by reference")


main()
```

### 6.2 What You Will See

Save the file as multimodal_router.py and run `python multimodal_router.py`.

```text
question.txt   text      kept as text
leaf.png       image     4032x3024 resized to 1568x1176  about 16257 tokens -> 2458  stored as ima_8c974535
note.wav       audio     14 s voice note -> speech to text  stored as aud_948be39b
soil_test.pdf  document  3 pages -> text and tables extracted per page  stored as doc_2a7f307a
context with references  234 characters
same media pasted inline 651,744 characters of base64
media store holds 3 files the agent can fetch by reference
```

### 6.3 How the Code Works

1. **make_png and make_wav and make_pdf.** Write real files of each type into a temporary folder.
2. **kind_of.** Checks the first bytes for the PNG and WAVE and PDF signatures.
3. **image_plan.** Reads width and height from the PNG header and plans a resize to 1568 pixels on the long side.
4. **audio_plan and document_plan.** Read the voice note length and count report pages.
5. **store.** Saves each file under an id built from a hash of its bytes.
6. **The context.** Holds the text and one short reference for each file.

Look at the photo line. The rule puts the full photo at about 16,000 tokens and the resized one at about 2,500. A provider such as Anthropic shrinks an oversized photo on its own before the model reads it. So the real gain from resizing first is a far smaller upload and a faster reply. You also decide what detail is kept. Then look at the last lines. The context with references was 234 characters while pasting the files inline would have needed over 650,000.

### 6.4 Try These Changes Yourself

1. Rename leaf.png to leaf.txt and check that the router still finds an image.
2. Lower MAX_SIDE to 1000 and compare the token figure.
3. Store the same photo twice and see that it gets the same id.

---

## 7. Common Mistakes

These mistakes lose detail or waste money.

### 7.1 Mistakes Teams Make

- Turning every image into a short caption.
- Trusting file names to tell the type.
- Sending full size photos to the model.
- Pasting files into every turn of the history.
- Leaving GPS data and faces in stored photos.
- Answers that do not say which input they used.

> **Golden Rule**
> 
> Keep files in a store and put only references in the context. The history stays small and the agent can still fetch any file when it needs a closer look.

---

## 8. Interview Questions

These questions check whether you can design a multimodal agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a multimodal agent? | An agent that handles more than one kind of input such as text and images. |
| What does the router do? | Detects each input's type and sends it to the right handler. |
| Why not caption every image? | The caption drops details the agent may need. |
| Why store media outside the context? | To keep the history small and fetch files only when needed. |
| Why resize images? | Smaller images cost less and rarely lose useful detail. |
| What is grounding here? | Linking each finding to the input it came from. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Route each input by its real type.
- Let a model see images when detail matters.
- Store files once and pass references.
- Resize and crop and strip private data.
- Point each finding back to its input.

### 9.2 What Comes Next

Photos are the most common extra input. The next lesson **Image Understanding** covers getting reliable answers from them.

