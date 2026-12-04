# Audio Models

*AI Engineer › Deep Learning Fundamentals › Multimodal Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/audio-models

The previous lesson covered video models understanding a sequence of images over time. This lesson covers audio models that understand sound as a signal changing over time instead.

![A raw audio waveform converted into a spectrogram or features giving a meaningful representation for a model](../images/audio-models/1785844235856-6555440.png)

*This is exactly what audio models do: they turn raw sound into a representation a model can actually learn from.*

---

## 1. Introduction

### 1.1 What is it?

An audio model is a neural network that takes sound as input and produces something useful from it. That output can be a label such as dog bark or siren, an embedding that describes the clip, or a timeline of which sounds happen when. Speech, music, traffic noise and machine hum are all just sound to an audio model.

A microphone records sound as a list of numbers called samples. Each sample is the air pressure at one instant. At a sample rate of 16 kHz there are 16,000 samples for every second of audio. So a 10 second clip is a list of 160,000 numbers. An audio model has to find meaning in that long list.

### 1.2 Why does it exist?

Raw samples are hard to learn from directly. A single sample means nothing on its own. The useful information is in frequencies (how fast the pressure goes up and down) and in how those frequencies change over time. A siren rises and falls in pitch. A dog bark is a short burst of energy across many frequencies.

Hand written rules such as "alert when the volume crosses a threshold" fail in real rooms full of fans, traffic and people talking. Audio models learn which patterns of frequency and time matter for a task. They do this from thousands of labelled examples instead of fixed rules.

### 1.3 Why should you learn it?

Audio is the last major input type in this multimodal module. Many ideas from earlier modules carry over directly. A spectrogram can be fed to a CNN like an image. It can be cut into patches for a transformer like a Vision Transformer. Audio embeddings can also be aligned with text in the same way CLIP aligns images with text.

Knowing how audio is turned into features also helps you debug real systems. Most failures in production audio pipelines come from the input side. Typical causes are a wrong sample rate, stereo audio fed to a mono model or clips that are cut too short.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Recognizing a song from just a few notes relies on understanding patterns in sound over time not any single instant of audio. Audio models learn to recognize these same kinds of patterns in sound signals.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to automatically detect specific sounds like an alarm or a particular type of noise within audio recordings. Audio models solve this by learning to recognize meaningful patterns directly from sound signals.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without audio models systems would have no reliable way to automatically understand or classify sound missing an entire category of useful information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Waveform | The raw sound signal stored as a sequence of amplitude samples over time |
| Sample rate | How many samples are stored per second. Speech models usually use 16 kHz and music often uses 44.1 kHz |
| Frame and hop | A short window of samples (often 25 ms) and the step between windows (often 10 ms). Features are computed per frame |
| STFT | Short time Fourier transform. It applies a Fourier transform to each frame to measure how much of each frequency is present |
| Spectrogram | A 2D grid of frequency against time where each cell holds the energy of that frequency in that frame |
| Mel spectrogram | A spectrogram whose frequency axis is grouped into mel bands. These are narrow at low frequencies and wide at high frequencies, roughly like human hearing |
| Log mel features | A mel spectrogram on a log (decibel) scale. This is the most common input to modern audio models |
| Audio classification | Assigning one or more labels to a whole clip, such as music, siren or dog bark |
| Sound event detection | Finding which sounds occur and at what time inside a longer recording |

### 3.2 Fundamental principles

A raw sound waveform gets converted into a visual-like representation called a spectrogram. The model then processes this like an image over time.

![A raw sound waveform being converted into a spectrogram a visual-like representation and the model processing this like an image over time](../images/audio-models/1785776789654-270502101.png)

*This conversion from raw sound to a visual-like spectrogram is exactly what lets many audio models reuse the image processing techniques covered in earlier modules.*

### 3.3 Important components

- A raw audio waveform, resampled to the rate the model expects and usually converted to mono.
- A feature extractor that turns the waveform into log mel features. Some models such as wav2vec 2.0 skip this and learn their own features from the raw waveform with a stack of 1D convolutions.
- An encoder that reads the features. It can be a CNN (as in PANNs and Google's YAMNet) or a transformer that splits the spectrogram into patches (as in the Audio Spectrogram Transformer, AST).
- A task head. This is a linear layer with softmax for single label tasks or sigmoid for multi label tasks where several sounds can be present at once.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Capture or load a raw audio waveform.
> - Convert this waveform into a spectrogram representation.
> - Process the spectrogram using a model architecture similar to those used for images or sequences.
> - Use the resulting understanding for tasks like classification or recognition.

### 4.2 Internal processing

The feature extractor slides a window of about 25 ms across the waveform. It moves 10 ms each step, so one second of audio gives about 100 frames. For each frame the STFT measures energy at each frequency. The frequencies are then pooled into 64 to 128 mel bands and converted to a log scale. The result is a small 2D grid. For example, AST turns about 10 seconds of 16 kHz audio into 1024 frames by 128 mel bands.

A CNN then treats this grid like a single channel image. Early layers find local patterns such as a short click or a steady tone. Deeper layers combine them into whole events. A transformer such as AST cuts the grid into 16 by 16 patches and adds position embeddings. It then lets every patch attend to every other patch, exactly like a Vision Transformer from the earlier module.

One difference from images matters a lot. In a spectrogram the vertical position is frequency, so moving a pattern up or down changes the sound itself. A 300 Hz hum and a 3000 Hz beep have the same shape at different heights. Good audio architectures keep track of frequency position instead of throwing it away. The intermediate example below shows this.

### 4.3 Data flow

Audio file or stream → decode and resample to the model rate → mono waveform → log mel features of shape frames by mel bands → encoder → pooled embedding → task head → labels with scores. In streaming systems the same flow runs on overlapping windows of one or two seconds so results come out continuously.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An audio model input flows into a shared audio understanding component. This understanding then supports several different tasks: speech recognition sound classification and music analysis.

![Audio model input flowing into a shared audio understanding component supporting speech recognition sound classification and music analysis](../images/audio-models/1785776791502-197133269.png)

*This shared understanding supporting multiple different tasks shows how flexible audio models can be once trained on a broad range of sound data.*

### 5.2 Component interaction

- Audio models often reuse image processing techniques covered in an earlier module applied to spectrograms.
- They also relate to the sequence models covered in an earlier module since audio is inherently a signal over time.
- Speech models covered in the next lesson apply these same ideas specifically to human speech.

### 5.3 Scalability considerations

Most audio classifiers are trained on fixed length clips such as 10 seconds. Long recordings like a two hour podcast or a full day of CCTV audio are split into overlapping windows. Each window is processed and the results are merged. Because each window is independent this work is easy to batch on a GPU and to spread across many machines. Transformer cost grows with the square of the number of patches, so feeding one very long spectrogram is far more expensive than many short windows.

### 5.4 Where it fits in production

Production audio models power sound event detection in smart speakers and phones, song recognition, music tagging and recommendation, audio content moderation and machine fault detection from motor sounds. Small CNNs run on device for always on detection. Larger transformer models run on servers for batch tagging of large audio libraries.

---

## 6. Examples

### 6.1 Beginner example

Turn one second of a 440 Hz tone into a spectrogram with torch.stft and check that the loudest frequency is 440 Hz. A window of 400 samples is 25 ms at 16 kHz and a hop of 160 samples is 10 ms. These are the same settings that speech models such as Whisper use.

```python
import numpy as np
import torch

sample_rate = 16000
t = np.arange(sample_rate) / sample_rate
tone = 0.5 * np.sin(2 * np.pi * 440 * t)
waveform = torch.tensor(tone, dtype=torch.float32)
print("Waveform samples:", waveform.shape[0])

n_fft = 400
hop = 160
window = torch.hann_window(n_fft)
stft = torch.stft(waveform, n_fft=n_fft, hop_length=hop, window=window, return_complex=True)
power = stft.abs() ** 2
print("Spectrogram shape (freq bins, frames):", tuple(power.shape))

freqs = torch.fft.rfftfreq(n_fft, d=1 / sample_rate)
peak_bin = power.mean(dim=1).argmax().item()
print("Loudest frequency bin:", peak_bin, "=", freqs[peak_bin].item(), "Hz")

log_spec = 10 * torch.log10(power + 1e-10)
print("Log power range (dB):", round(log_spec.min().item()), "to", round(log_spec.max().item()))
```

```text
Waveform samples: 16000
Spectrogram shape (freq bins, frames): (201, 101)
Loudest frequency bin: 11 = 440.0 Hz
Log power range (dB): -100 to 34
```

A 400 point FFT gives 201 frequency bins spaced 40 Hz apart, so bin 11 is exactly 440 Hz. The 16,000 samples become 101 frames because torch.stft pads the signal at both ends by default. The lowest value of -100 dB is just the 1e-10 floor added to avoid taking the log of zero.

### 6.2 Intermediate example

Train a small CNN to tell apart three kinds of half second clips: a low hum, a high beep and plain noise. Every clip also has background noise added. The clips are generated in code, so the example runs in a few seconds without downloading anything. Note the pooling layer. It averages over time but keeps 8 bands of frequency. If you swap it for nn.AdaptiveAvgPool2d(1), which averages over both axes, test accuracy on this data falls to about 0.77. The model then loses the information about where the energy sits on the frequency axis.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
sample_rate = 8000
labels = ["low hum", "high beep", "noise"]

def make_clip(label):
    t = torch.arange(sample_rate // 2) / sample_rate
    if label == 0:
        wave = torch.sin(2 * torch.pi * torch.empty(1).uniform_(100, 300) * t)
    elif label == 1:
        wave = torch.sin(2 * torch.pi * torch.empty(1).uniform_(2000, 3000) * t)
    else:
        wave = torch.zeros_like(t)
    return wave + 0.3 * torch.randn_like(t)

def log_spectrogram(wave):
    spec = torch.stft(wave, n_fft=256, hop_length=128, window=torch.hann_window(256), return_complex=True)
    log_spec = torch.log(spec.abs() ** 2 + 1e-6)
    return (log_spec - log_spec.mean()) / log_spec.std()

def make_dataset(n):
    y = torch.randint(0, 3, (n,))
    x = torch.stack([log_spectrogram(make_clip(int(label))) for label in y]).unsqueeze(1)
    return x, y

x_train, y_train = make_dataset(300)
x_test, y_test = make_dataset(90)
print("Input shape (batch, channel, freq, time):", tuple(x_train.shape))

model = nn.Sequential(
    nn.Conv2d(1, 8, kernel_size=3, padding=1), nn.ReLU(), nn.MaxPool2d(2),
    nn.Conv2d(8, 16, kernel_size=3, padding=1), nn.ReLU(),
    nn.AdaptiveAvgPool2d((8, 1)), nn.Flatten(), nn.Linear(16 * 8, 3),
)
optimizer = torch.optim.Adam(model.parameters(), lr=1e-2)

for epoch in range(30):
    optimizer.zero_grad()
    loss = nn.functional.cross_entropy(model(x_train), y_train)
    loss.backward()
    optimizer.step()

model.eval()
with torch.no_grad():
    accuracy = (model(x_test).argmax(1) == y_test).float().mean().item()
print(f"Test accuracy: {accuracy:.2f}")
```

```text
Input shape (batch, channel, freq, time): (300, 1, 129, 32)
Test accuracy: 0.97
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Apple's Sound Recognition accessibility feature (added in iOS 14) listens on the iPhone itself for sounds such as fire alarms, doorbells, a baby crying or running water and shows a notification. This helps people who are deaf or hard of hearing. It follows the pattern in this lesson. A compact model runs on short windows of log mel features entirely on device, so audio does not need to be sent to a server.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using a real pretrained model. The Audio Spectrogram Transformer checkpoint from MIT was fine tuned on Google's AudioSet with 527 sound labels. AudioSet is multi label because one clip can contain speech and music together, so the scores use sigmoid instead of softmax. The first run downloads about 350 MB of weights from the Hugging Face Hub.

```python
import numpy as np
import torch
from transformers import AutoFeatureExtractor, AutoModelForAudioClassification

checkpoint = "MIT/ast-finetuned-audioset-10-10-0.4593"
extractor = AutoFeatureExtractor.from_pretrained(checkpoint)
model = AutoModelForAudioClassification.from_pretrained(checkpoint)
model.eval()

sample_rate = extractor.sampling_rate
t = np.arange(2 * sample_rate) / sample_rate
waveform = (0.5 * np.sin(2 * np.pi * 1000 * t)).astype(np.float32)

inputs = extractor(waveform, sampling_rate=sample_rate, return_tensors="pt")
print("Model input shape:", tuple(inputs["input_values"].shape))

with torch.no_grad():
    logits = model(**inputs).logits

probs = torch.sigmoid(logits)[0]
top = probs.topk(3)
for score, idx in zip(top.values, top.indices):
    print(f"{model.config.id2label[idx.item()]}: {score:.2f}")
```

The input shape printed is (1, 1024, 128). The extractor pads the two second clip to 1024 frames of 128 mel bands, which is the fixed size this model was trained on. The top labels for a pure 1 kHz tone should be tone related AudioSet classes such as Sine wave. To classify a real file, decode it to a mono float array at 16 kHz first (for example with soundfile or librosa) and pass that array instead.

### 7.2 Code explanation

- AutoFeatureExtractor loads the exact preprocessing the checkpoint was trained with: sample rate, mel bands, normalisation mean and standard deviation, and target length.
- extractor.sampling_rate is 16000 here. Passing sampling_rate explicitly makes the extractor raise an error if your audio uses a different rate instead of silently producing wrong features.
- model.eval() and torch.no_grad() switch off dropout and gradient tracking for inference.
- torch.sigmoid gives an independent probability for each of the 527 labels. topk picks the three highest and model.config.id2label maps their indices to label names.

### 7.3 Best coding practices

- Resample every input to the model's sampling rate before feature extraction. Audio at 44.1 kHz labelled as 16 kHz plays almost three times slower in the model's eyes and the predictions become meaningless.
- Convert stereo to mono by averaging the channels unless the model was trained on stereo input.
- Split long recordings into windows close to the training clip length with some overlap. Then merge the window scores by taking the max or the mean per label.
- Use sigmoid with a tuned threshold per label for multi label tasks. Use softmax only when exactly one label is correct.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: pretrained audio models such as AST, wav2vec 2.0, HuBERT, CLAP and Whisper with matching feature extractors.
- torchaudio: audio loading, resampling and spectrogram and mel transforms as PyTorch modules that can run on the GPU.
- librosa: the standard Python library for audio analysis, spectrograms, mel filters and pitch and tempo features.
- soundfile: fast reading and writing of WAV and FLAC files into NumPy arrays.

### 8.2 Frameworks

Hugging Face pipelines wrap the extractor and model in one call: pipeline("audio-classification", model=...). Google's YAMNet (trained on AudioSet) is available for TensorFlow and TensorFlow Lite for on device use. Microsoft's CLAP and LAION's CLAP models embed audio and text in a shared space. This enables zero shot audio classification with free text labels, the same idea as CLIP for images.

### 8.3 Tools

Public datasets make it easy to start. Examples are AudioSet (about 2 million ten second YouTube clips with 527 labels), ESC-50 (2,000 environmental sound clips in 50 classes) and UrbanSound8K. Audacity is useful to listen to and inspect clips. Label Studio supports labelling audio with time ranges for sound event detection.

### 8.4 When to use each

Start with a pretrained AudioSet model when your sounds are common everyday sounds. Fine tune it, or train a small head on its embeddings, when you have a few hundred labelled clips of your own sounds. Use CLAP for quick zero shot experiments. Use a speech specific model from the next lesson when the goal is to understand spoken words rather than sounds in general.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables automatic understanding and classification of sound signals.
- Reuses proven image and sequence processing techniques applied to spectrograms.

### 9.2 Drawbacks

- Real audio is messy. Background noise, echo, cheap microphones and compression all change the features and can hurt accuracy badly.
- Fixed input length means long recordings must be windowed and merged, which adds engineering work and can miss events at window edges.
- Labelled audio is expensive because someone has to listen to each clip in real time. Weak labels like AudioSet's clip level tags do not say when inside the clip a sound happens.

### 9.3 Trade-offs

Log mel spectrograms are compact and work well with CNNs and transformers, but they throw away phase information and fix the frequency resolution in advance. Raw waveform encoders such as wav2vec 2.0 learn their own features and can keep more detail, but they need much more data and compute to train. Small on device CNNs are fast and private but less accurate than large server side transformers.

### 9.4 Common mistakes

- Using a sample rate that does not match the pretrained model's feature extractor.
- Using softmax and taking only the top label on multi label data where several sounds overlap.
- Testing only on clean clips and then deploying in noisy rooms. Accuracy can drop sharply.
- Using global average pooling over frequency as well as time, which throws away the pitch information that separates many sounds.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to resample to a fixed rate (16 kHz for most sound and speech models), use 25 ms windows with a 10 ms hop and 64 to 128 mel bands on a log scale, and normalise features with the mean and standard deviation of the training data. Multi label sound models are usually reported with mean average precision (mAP), the metric used on AudioSet.

### 10.2 Optimization techniques

Data augmentation gives the biggest gains on small audio datasets. Common choices are mixing in background noise at different volumes, small time shifts, SpecAugment (masking random time and frequency stripes in the spectrogram) and mixup of two clips with their labels combined. For speed, compute features on the GPU with torchaudio and use a small CNN for always on detection.

### 10.3 Performance recommendations

Evaluate on recordings from the real devices and rooms where the model will run, not just on clean studio clips. Report results per label because a model can score well on average while missing rare but important sounds such as a smoke alarm.

---

## 11. Real Company Usage

### 11.1 Google

Google released AudioSet in 2017. It is a dataset of about 2 million ten second YouTube clips labelled with 527 sound classes and it is still the main benchmark for audio classification. Google also published YAMNet, a MobileNet style CNN trained on AudioSet, and Pixel phones use on device audio models for the Now Playing song recognition feature.

### 11.2 OpenAI

OpenAI released Whisper in 2022. It was trained on 680,000 hours of audio and is covered in the next lesson. Its encoder uses exactly the log mel features from this lesson: 80 mel bands with a 25 ms window and 10 ms hop.

### 11.3 Meta

Meta released AudioCraft in 2023. It includes MusicGen for music generation, AudioGen for sound effects and the EnCodec neural audio codec that compresses audio into discrete tokens. These tokens let transformer models generate audio the same way language models generate text.

### 11.4 Apple

Apple's Sound Recognition feature in iOS detects sounds such as alarms, doorbells and a baby crying directly on the iPhone and notifies the user. All the processing happens on the device.

### 11.5 Amazon

Amazon's Alexa Guard feature, launched in 2019, used audio models on Echo devices to listen for smoke alarms, carbon monoxide alarms and glass breaking while the owner was away and send an alert to their phone.

### 11.6 Microsoft

Microsoft researchers published CLAP (Contrastive Language Audio Pretraining), which trains an audio encoder and a text encoder together like CLIP. The released model can classify sounds using any text labels without extra training.

### 11.7 Production architecture

A typical production audio system decodes and resamples incoming audio, cuts it into overlapping windows, computes log mel features, runs a batched encoder on a GPU or a small model on device, then merges window scores into events with start and end times. Thresholds are tuned per label to balance missed events against false alarms.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an environmental sound classifier on the ESC-50 dataset (2,000 five second clips in 50 classes such as dog, rain, siren and clock tick) and compare training from scratch with fine tuning a pretrained AudioSet model.

### 12.2 Step-by-step implementation

- Download ESC-50 and use its five predefined folds so clips from the same source recording never appear in both training and test.
- Resample all clips to 16 kHz mono and compute log mel features. Plot a few spectrograms to see what each class looks like.
- Train the small CNN from the intermediate example as a baseline and record the test accuracy.
- Fine tune the AST checkpoint from section 7.1 with a new 50 class softmax head and compare accuracy and training time.
- Add noise and SpecAugment during training and measure how much accuracy improves on noisy test clips.

### 12.3 Production-ready approach

Wrap the best model in an API that accepts an audio file, validates its format and length, resamples it and returns labels with scores and time ranges. Test it on recordings from a phone microphone in a noisy room before calling it done.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Wrong sample rate. Audio decoded at 44.1 kHz but passed as 16 kHz produces features for a sound almost three times lower and slower.
- Stereo arrays with shape (samples, 2) passed where the extractor expects a 1D mono array.
- Integer PCM audio in the range -32768 to 32767 passed where the model expects floats between -1 and 1.
- Silent or very short clips that produce empty or fully padded features.

### 13.2 Debugging techniques

Print the sample rate, duration, dtype and min and max values of every input in a failing case. Plot the log mel spectrogram and compare it with one from the training data. If they look very different in brightness or shape, the problem is in preprocessing, not in the model.

### 13.3 Monitoring

Track the distribution of input loudness, clip length and predicted labels over time. A sudden rise in one label or in silent inputs usually means a microphone, codec or client change rather than a real change in the world.

### 13.4 Logging

Log the model version, feature extractor settings, input sample rate and duration, and the top scores for each request. Store a small sample of inputs with consent so that hard cases can be listened to and relabelled.

### 13.5 Security

Validate file type, duration and sample rate before decoding, and decode in an isolated worker because media parsers are a common attack surface. Treat recorded audio as personal data. Get consent, keep it only as long as needed and prefer on device processing when it is enough.

### 13.6 Cost optimization

Run a cheap voice activity or energy detector first and send only non silent windows to the main model. Batch windows from many requests together on the GPU, and use a small distilled or quantized model for always on detection.

---

## 14. Summary

### 14.1 Key takeaways

- An audio model turns a waveform of samples into labels, embeddings or timed events.
- Most models first convert audio to log mel spectrograms with about 25 ms windows and a 10 ms hop.
- CNNs and transformers like AST read these spectrograms like images, but frequency position carries meaning.
- AudioSet style tasks are multi label, so they use sigmoid outputs and per label thresholds.

### 14.2 Important points to remember

- Preprocessing must match the pretrained model exactly: sample rate, mono, float range and feature settings.
- Noise, echo and microphones change accuracy, so test on real recordings.
- The next lesson covers speech models focused on turning human speech into text and text into speech.

### 14.3 Quick revision

Audio models convert sound into log mel spectrograms and process them with CNNs or transformers to classify sounds or detect events. Matching the sample rate and features to the pretrained model is the most important practical rule. The next lesson covers speech models that apply these ideas to spoken language.

