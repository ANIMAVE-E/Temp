# Video Models

*AI Engineer › Deep Learning Fundamentals › Multimodal Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/video-models

The previous lesson covered CLIP which matches a single image with text. This lesson covers video models which understand a sequence of frames and how the content changes over time.

![Frame one and frame two feeding a model that learns temporal and spatial patterns together understanding the whole video](../images/video-models/1785844234225-337058839.png)

*This is exactly what video models do: they learn from both the spatial content of frames and how those frames change over time.*

---

## 1. Introduction

### 1.1 What is it?

A video model takes a clip as a stack of frames with shape frames x channels x height x width and learns patterns across both space and time. Typical tasks are action recognition such as classifying a clip as running or bowling temporal localisation which finds when something happens video question answering and captioning and video generation.

### 1.2 Why does it exist?

Many things only exist across frames. A single photo of a batsman cannot tell you if he is playing a cover drive or just standing. A door half open could be opening or closing. Video models exist to capture motion order and duration which an image model applied to one frame cannot see.

### 1.3 Why should you learn it?

Video is a large share of internet traffic and many products need to understand it for moderation search highlights sports analytics CCTV alerts and video chat assistants. Video also teaches the core engineering problem of multimodal AI. The raw data is huge so you must choose carefully how many frames and tokens to process.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Watching a single photograph of someone mid-jump does not reveal whether they are jumping up or landing down but watching several frames in sequence makes the motion clear. Video models understand exactly this kind of information only visible across multiple frames.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to automatically detect specific actions happening in video footage something no single frame could reveal on its own. Video models solve this by processing sequences of frames together capturing motion and change over time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without video models a system limited to analyzing single images would miss critical information about motion action and change that only becomes visible across a sequence of frames.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Video model | A model that processes a sequence of frames together to learn patterns over space and time |
| Frame | One still image from the video. Phone videos usually have 25 to 60 frames per second |
| Clip | A short fixed length chunk of frames sampled from a video such as 16 frames |
| Temporal information | How content changes across frames such as motion and the order of events |
| Frame sampling | Choosing which frames to feed the model for example 16 evenly spaced frames |
| 3D convolution | A convolution whose kernel slides across height width and time |
| Tubelet | A small block of pixels spanning a few frames such as 2 x 16 x 16 used as one token by video transformers |
| Kinetics-400 | A widely used benchmark of YouTube clips labelled with 400 human actions |

### 3.2 Fundamental principles

Video adds one more axis to images. A model can handle it in three main ways. Frame level models encode each frame with an image model and then pool or run a sequence model over the frame features. 3D CNNs such as C3D and I3D extend the convolution kernel into time. Video transformers such as TimeSformer ViViT and VideoMAE cut the clip into space-time tubelets and run attention over them. Many recent video chat models simply sample frames encode them with a vision encoder and feed the frame tokens to an LLM.

![A video being a sequence of frames the model processing these frames together over time and its understanding including motion not just single images](../images/video-models/1785776717217-43867091.png)

*This processing of frames together over time is exactly what distinguishes a video model from the single-image models covered in earlier lessons.*

### 3.3 Important components

- A frame sampler that picks which frames to use.
- A spatial encoder such as a CNN or ViT that understands what is in each frame or tubelet.
- A temporal component such as 3D convolution attention across time or pooling over frame features.
- A task head that outputs class scores time stamps or text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decode the video and sample a fixed number of frames such as 16 spread evenly across the clip.
> - Resize and normalise the frames the way the model was trained.
> - Encode space and time with 3D convolutions or with attention over space-time tokens.
> - Pool the features and apply a head for classification or feed them to a language model for answers.
> - For long videos repeat over sliding windows and combine the clip results.

### 4.2 Internal processing

Inside a video transformer like VideoMAE a 16 frame 224 x 224 clip is split into tubelets of 2 frames x 16 x 16 pixels. That gives 8 x 14 x 14 = 1,568 tokens compared with 196 for one image. Full attention over all of them is expensive so TimeSformer splits attention into a time step and a space step. VideoMAE was pretrained by masking about 90 percent of the tubelets and reconstructing them which works because neighbouring frames are highly redundant.

### 4.3 Data flow

A video file is decoded into frames. Sampled frames are resized normalised and stacked into a tensor. The tensor becomes space-time tokens or frame features flows through the encoder and is pooled into one clip vector or a short token sequence. A head turns that into class scores or an LLM turns it into text.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An image model understands one single frame. A video model understands how frames change across time. Video adds the time dimension on top of image understanding.

![An image model understanding one single frame and a video model understanding how frames change across time with video adding the time dimension](../images/video-models/1785776718635-279974506.png)

*This addition of the time dimension is exactly what separates video models from the single-image models covered throughout earlier lessons.*

### 5.2 Component interaction

- The spatial side reuses the CNN and Vision Transformer ideas from earlier lessons in this course.
- The temporal side reuses ideas from sequence models and attention.
- Video chat models extend the vision-language models from the first lesson of this module by feeding sampled frames to an LLM.
- Audio models in the next lesson handle another time based signal and many video systems combine both.

### 5.3 Scalability considerations

Compute and memory grow with the number of frames and the resolution. A one minute 30 fps video has 1,800 frames so models almost never see every frame. Common tricks are sparse sampling lower resolution for motion and higher for detail tubelets that merge frames token pooling and processing long videos as many short clips. Decoding video on the CPU is often the real bottleneck so it is moved to the GPU or done once in advance.

### 5.4 Where it fits in production

In production video models run in batch pipelines that index uploads for moderation search and recommendation and in streaming pipelines for CCTV alerts or live sports highlights. Long videos are usually cut into shots or windows and each window is processed separately.

---

## 6. Examples

### 6.1 Beginner example

Classify a 10 second clip as one of the Kinetics-400 actions. Sample 16 evenly spaced frames feed them to VideoMAE fine-tuned on Kinetics and read the top labels such as playing cricket or bowling. Section 7.1 shows the full code.

### 6.2 Intermediate example

The code below builds a small VideoMAE with random weights and shows how a clip becomes space-time tokens. It runs on a laptop without any download.

```python
import torch
from transformers import VideoMAEConfig, VideoMAEForVideoClassification

torch.manual_seed(0)
config = VideoMAEConfig(
    image_size=224, patch_size=16, num_frames=16, tubelet_size=2,
    hidden_size=192, num_hidden_layers=2, num_attention_heads=3, intermediate_size=768,
    num_labels=5,
)
model = VideoMAEForVideoClassification(config).eval()

video = torch.rand(1, 16, 3, 224, 224)
tokens = (16 // 2) * (224 // 16) * (224 // 16)
print("video tensor:", tuple(video.shape))
print("space-time tokens:", tokens)

with torch.no_grad():
    hidden = model.videomae(pixel_values=video).last_hidden_state
    logits = model(pixel_values=video).logits
print("encoder output:", tuple(hidden.shape))
print("class logits:", tuple(logits.shape))
```

Output:

```text
video tensor: (1, 16, 3, 224, 224)
space-time tokens: 1568
encoder output: (1, 1568, 192)
class logits: (1, 5)
```

Sixteen frames become 1,568 tokens because each tubelet covers 2 frames and a 16 x 16 patch. Doubling the frames doubles the tokens and attention cost grows faster than that. This is why frame sampling is the first knob to tune.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A sports app creates cricket highlights automatically. Every over is cut into short windows. A video model scores each window for events such as a boundary or a wicket and audio crowd noise adds a second signal. Windows with high scores are joined into a highlights reel and a person checks it before publishing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete action recognition example with VideoMAE fine-tuned on Kinetics-400. It needs opencv-python to read the video and downloads the model the first time it runs. Replace cricket_clip.mp4 with any short video on your machine.

```python
import cv2
import numpy as np
import torch
from transformers import VideoMAEForVideoClassification, VideoMAEImageProcessor

checkpoint = "MCG-NJU/videomae-base-finetuned-kinetics"
processor = VideoMAEImageProcessor.from_pretrained(checkpoint)
model = VideoMAEForVideoClassification.from_pretrained(checkpoint).eval()

def sample_frames(path, num_frames=16):
    cap = cv2.VideoCapture(path)
    total = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
    indices = np.linspace(0, total - 1, num_frames).astype(int)
    frames = []
    for idx in indices:
        cap.set(cv2.CAP_PROP_POS_FRAMES, int(idx))
        ok, frame = cap.read()
        if ok:
            frames.append(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
    cap.release()
    while len(frames) < num_frames:
        frames.append(frames[-1])
    return frames

frames = sample_frames("cricket_clip.mp4")
inputs = processor(frames, return_tensors="pt")
with torch.no_grad():
    logits = model(**inputs).logits

probs = logits.softmax(-1)[0]
for p, idx in zip(*probs.topk(3)):
    print(f"{model.config.id2label[idx.item()]}: {p.item():.3f}")
```

It prints the three most likely Kinetics labels with their probabilities. Feeding random arrays instead of real frames always gives a meaningless class so always test with a real clip.

### 7.2 Code explanation

- sample_frames picks 16 evenly spaced frame indices with np.linspace and converts OpenCV's BGR frames to RGB.
- If a frame fails to decode the last good frame is repeated so the model always gets 16 frames.
- VideoMAEImageProcessor resizes and normalises the frames into a tensor of shape 1 x 16 x 3 x 224 x 224.
- model.config.id2label maps class indices to the 400 Kinetics action names.

### 7.3 Best coding practices

- Use the number of frames and the resolution the checkpoint was trained with.
- Sample frames evenly over the action. For long videos use sliding windows instead of one clip.
- Convert BGR to RGB when using OpenCV.
- Decode and sample frames once and cache them if the same video is processed by several models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with VideoMAE TimeSformer ViViT and video capable VLMs.
- PyTorchVideo and torchvision video models for 3D CNN and transformer baselines.
- OpenCV PyAV and decord for decoding and sampling frames.
- FFmpeg for cutting resizing and re-encoding video files.

### 8.2 Frameworks

Production video pipelines often use NVIDIA DeepStream or GPU decoding with FFmpeg so frames go straight to GPU memory. Hosted multimodal APIs such as Gemini also accept video input directly.

### 8.3 Tools

Annotation tools such as CVAT and Label Studio support labelling actions with start and end times. Benchmarks such as Kinetics-400 Something-Something v2 and video question answering sets are used to compare models.

### 8.4 When to use each

Use an image model on a few key frames when the task is about appearance such as detecting a logo. Use a video model when motion or order matters. Use a video capable VLM when you need open ended answers or summaries.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures motion order and duration that single frames miss.
- Enables action recognition temporal search highlights and video question answering.
- Pretrained models such as VideoMAE transfer well to new action datasets with modest data.

### 9.2 Drawbacks

- Much higher compute and memory than images.
- Video decoding and storage add engineering cost.
- Labelled video data with time stamps is expensive to create.
- Short clips miss long range context and long videos need extra machinery.

### 9.3 Trade-offs

More frames and higher resolution capture more detail but cost more. Sparse sampling and frame level models are cheap and often good enough while dense space-time models are needed for fine motion such as telling a push from a pull.

### 9.4 Common mistakes

- Feeding random or unrelated frames and trusting the output.
- Using a different number of frames or resolution than the checkpoint expects.
- Sampling all frames from the first second of a long clip.
- Using a video model where one key frame and an image model would do.

---

## 10. Best Practices

### 10.1 Industry standards

Teams start from a pretrained video model fine-tune on their own labelled clips and process long videos as windows. Moderation and safety systems combine video audio and text signals rather than relying on frames alone.

### 10.2 Optimization techniques

Tune frame count resolution and window stride together on a validation set. Run cheap frame level filters first and send only interesting windows to the expensive video model.

### 10.3 Performance recommendations

Evaluate per class accuracy and check confusions between actions that look alike in a single frame. Measure end to end latency including decoding not just model time.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers released the ViViT video transformer and Google DeepMind's Gemini models accept video input. DeepMind also created the Kinetics action recognition datasets.

### 11.2 Meta

Meta AI released TimeSformer the PyTorchVideo library and the SlowFast video architecture used widely in research.

### 11.3 Nanjing University

The VideoMAE models used in section 7.1 come from the Multimedia Computing Group at Nanjing University and were presented at NeurIPS 2022.

### 11.4 OpenAI and Google on video generation

Video generation models such as OpenAI's Sora and Google's Veo apply diffusion over space-time patches. They are the generative side of the same tubelet and patch ideas used for understanding.

### 11.5 Production architecture

A typical system decodes uploads on GPU cuts them into windows samples frames runs a fast filter then a video model on flagged windows and stores labels and time stamps in a search index.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a cricket shot classifier that labels short clips as drive pull or defence.

### 12.2 Step-by-step implementation

1. Collect 30 to 50 short clips per shot type and trim them to the shot.
2. Sample 16 frames per clip with the function from section 7.1.
3. Fine-tune VideoMAE with a new three class head and hold out 20 percent of the clips.
4. Report per class accuracy and compare against an image model run on the middle frame only.

### 12.3 Production-ready approach

For production cut full match video into windows score each window keep time stamps for detected shots and send uncertain windows for human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are BGR frames passed as RGB fewer frames than the model expects when decoding fails wrong frame order and running the model on random arrays instead of real video.

### 13.2 Debugging techniques

Save the sampled frames as images and look at them. Check that the action is visible in them and in the right order. If predictions are wrong only for fast actions sample frames more densely around the action.

### 13.3 Monitoring

Track decoding time model latency GPU memory and the distribution of predicted classes. A sudden change in the class mix often means a change in the incoming video source.

### 13.4 Logging

Log the model version number of frames sampling stride resolution and window size with each prediction.

### 13.5 Security

Check video size length and codec before decoding to avoid decoder crashes and resource exhaustion. Treat CCTV and personal videos as sensitive data with access control and retention limits.

### 13.6 Cost optimization

Lower resolution sample fewer frames skip static windows and decode once for all models that need the same frames.

---

## 14. Summary

### 14.1 Key takeaways

- Video models learn over space and time from sampled frames.
- Main designs are frame level models 3D CNNs and space-time transformers such as VideoMAE.
- Sixteen frames can already become about 1,568 tokens so sampling drives cost.

### 14.2 Important points to remember

- Always match the checkpoint's frame count and resolution.
- Process long videos as windows and keep time stamps.
- The next lesson covers audio models which handle sound as a signal over time.

### 14.3 Quick revision

Video models stack sampled frames into a space-time tensor and learn motion with 3D convolutions or attention over tubelets. Frame sampling is the key trade-off between accuracy and cost. The next lesson covers audio models which understand another time based signal: sound.

