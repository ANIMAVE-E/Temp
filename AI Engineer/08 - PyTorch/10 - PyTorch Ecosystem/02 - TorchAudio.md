# TorchAudio

*AI Engineer › PyTorch › PyTorch Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/torchaudio

The previous lesson covered TorchVision for image data. This lesson covers TorchAudio the PyTorch library for audio. You will turn raw waveforms into mel spectrograms resample audio augment it for training and use a pretrained speech model. You will also learn how TorchAudio changed in recent releases because loading audio files now goes through a separate library called TorchCodec.

![Raw audio waveform files needing loading and processing TorchAudio providing loading transforms and pre-trained audio models resulting in audio project built dramatically faster than from scratch](../images/torchaudio/1785937114950-292863680.png)

*This is exactly what TorchAudio provides: the loading processing and modeling tools an audio project needs all ready-made.*

---

## 1. Introduction

### 1.1 What is it?

TorchAudio is PyTorch's audio library. Its main parts today are torchaudio.transforms and torchaudio.functional for signal processing such as Resample MelSpectrogram MFCC and SpecAugment masking. torchaudio.models and torchaudio.pipelines provide models such as Wav2Vec2 HuBERT and Conformer with pretrained weights. Since version 2.9 the project is in maintenance mode and audio decoding and encoding have moved to TorchCodec. torchaudio.load still exists but now calls TorchCodec under the hood.

### 1.2 Why does it exist?

Audio has its own problems. Files come in many formats and sample rates. Recordings can be stereo or mono. Models rarely learn well from millions of raw samples so the signal is usually turned into a spectrogram first. TorchAudio exists so these steps are done with tested GPU friendly tensor operations that fit straight into a PyTorch model.

### 1.3 Why should you learn it?

Speech recognition voice commands call centre analytics and music tagging all start with the same preprocessing. Knowing sample rates spectrograms and augmentation lets you build or debug these pipelines. Knowing the current status of TorchAudio and TorchCodec keeps you from copying old tutorial code that no longer runs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sound engineer uses purpose built equipment to clean up and measure a recording instead of improvising with general tools. TorchAudio is that equipment for a model. It resamples filters and converts sound into a picture of frequencies over time that a network can learn from.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a Hindi voice command classifier collected clips from phones at 44.1 kHz and from a call centre at 8 kHz. Their model did poorly until they noticed the mix of sample rates. Resampling everything to 16 kHz with torchaudio.transforms.Resample and computing log mel spectrograms the same way for every clip fixed the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TorchVision handles images. TorchAudio does the same job for sound so any project with speech music or other audio can use standard tested preprocessing and pretrained models.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Waveform | The raw audio signal. A tensor of shape [channels, samples] with values usually between -1 and 1 |
| Sample rate | Samples recorded per second such as 16000 for speech or 44100 for music |
| Resampling | Converting audio from one sample rate to another |
| Spectrogram | A 2D representation of how much energy each frequency has over time computed with a short time Fourier transform |
| Mel spectrogram | A spectrogram whose frequency axis is grouped into mel bands that match human hearing. Usually converted to decibels |
| SpecAugment | Training augmentation that masks random frequency bands and time steps of a spectrogram |
| TorchCodec | The PyTorch library that now handles decoding and encoding audio and video files |

### 3.2 Fundamental principles

TorchVision gives ready tools for images and TorchAudio gives the same for sound. The key principle is consistency. Every clip must use the same sample rate the same channel layout and the same spectrogram settings in training and in production or the model sees different inputs than it learned from.

![TorchVision covered earlier providing ready-made tools specifically for image data compared with TorchAudio providing the same kind of ready-made tools specifically for audio data](../images/torchaudio/1785937117314-665269834.png)

*This comparison shows exactly how TorchAudio parallels TorchVision applying that same proven ready-made approach to a different data type.*

### 3.3 Important components

- Loading through torchaudio.load which now uses TorchCodec or through TorchCodec's AudioDecoder directly.
- torchaudio.transforms such as Resample MelSpectrogram AmplitudeToDB and MFCC.
- Augmentation transforms such as FrequencyMasking and TimeMasking.
- torchaudio.pipelines bundles such as WAV2VEC2_ASR_BASE_960H with pretrained weights and their expected sample rate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the audio file into a waveform tensor and its sample rate.
> - Convert to mono and resample to the rate the model expects such as 16 kHz.
> - Compute a log mel spectrogram or pass the waveform to a model that takes raw audio.
> - Apply SpecAugment masking during training only.
> - Feed the features to a CNN transformer or pretrained speech model.

### 4.2 Internal processing

MelSpectrogram slides a window of n_fft samples along the waveform moving hop_length samples each step. For each window it computes a Fourier transform and groups the frequencies into n_mels bands. With 16000 samples and hop_length 160 you get 101 time frames because the signal is padded at both ends. AmplitudeToDB then takes a log so quiet and loud sounds are on a similar scale.

![Starting an audio-based project needing data and models using TorchAudio to load a raw audio waveform file applying transforms like converting to a spectrogram processed audio fed into a model for training or inference](../images/torchaudio/1785937119098-964524041.png)

*This flow is exactly the practical process behind using TorchAudio to build a real audio project.*

### 4.3 Data flow

A waveform of shape [1, samples] becomes a log mel spectrogram of shape [1, n_mels, frames]. A batch of those has shape [batch, 1, n_mels, frames] which looks like a batch of single channel images. That is why CNNs from the Model Building module work well on audio. Models such as Wav2Vec2 instead take the raw 16 kHz waveform and learn their own features.

![Why use TorchAudio instead of building audio tools manually including handling audio file loading across many different formats directly providing standard audio transforms like spectrogram conversion and including pre-trained models for common audio tasks](../images/torchaudio/1785937120958-885113566.png)

*Recognizing these benefits together is exactly what a developer needs to see why TorchAudio is the standard starting point for a PyTorch audio project.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A speech or audio classification project needing a fast start has TorchAudio load and transform raw audio into a usable format. That processed audio feeds into a model pre-trained or custom built producing a working audio model far faster than building everything manually.

![A speech or audio classification project needing a fast start TorchAudio loading and transforming raw audio into a usable format processed audio feeds into a model pre-trained or custom built working audio model produced far faster than building everything manually](../images/torchaudio/1785937122668-586731495.png)

*This end-to-end view is exactly how TorchAudio fits into a real audio project from raw waveform files to a working model.*

### 5.2 Component interaction

- The next lesson covers TorchText which is now deprecated and shows how text pipelines are built today.
- This follows TorchVision from the previous lesson and applies the same ready made toolkit idea to audio.
- It also connects to CNN and RNN basics from the Model Building module because spectrograms are often fed to CNNs and sequence models.

### 5.3 Scalability considerations

All TorchAudio transforms are nn.Module objects that run on batches and on the GPU. For large datasets decode and resample once and store the result or compute spectrograms on the GPU in the training loop. TorchCodec also decodes audio faster than the old backends.

### 5.4 Where it fits in production

Production speech systems resample all incoming audio to one rate compute features with fixed settings and run a pretrained or fine tuned model. The feature settings are saved with the model so the serving code computes exactly the same features.

---

## 6. Examples

### 6.1 Beginner example

The first example builds a one second 440 Hz test tone in stereo at 44.1 kHz. It converts it to mono resamples it to 16 kHz and computes a 64 band log mel spectrogram. Using a generated tone means no audio file or decoder is needed.

```python
import math
import torch
import torchaudio.transforms as T

original_rate = 44100
t = torch.arange(original_rate) / original_rate
tone = 0.5 * torch.sin(2 * math.pi * 440 * t)
stereo = torch.stack([tone, tone])

mono = stereo.mean(dim=0, keepdim=True)
resample = T.Resample(orig_freq=original_rate, new_freq=16000)
waveform = resample(mono)

mel = T.MelSpectrogram(sample_rate=16000, n_fft=400, hop_length=160, n_mels=64)
to_db = T.AmplitudeToDB()
features = to_db(mel(waveform))

print("Stereo shape:", tuple(stereo.shape))
print("Mono 16 kHz shape:", tuple(waveform.shape))
print("Log mel shape:", tuple(features.shape))
print("Loudest mel band:", features.mean(dim=-1).argmax().item())
```

```text
Stereo shape: (2, 44100)
Mono 16 kHz shape: (1, 16000)
Log mel shape: (1, 64, 101)
Loudest mel band: 12
```

### 6.2 Intermediate example

The second example turns a batch of waveforms into spectrograms applies SpecAugment masking for training and feeds the result to a small CNN classifier with 10 classes. Random noise stands in for real clips.

```python
import torch
import torch.nn as nn
import torchaudio.transforms as T

torch.manual_seed(0)
sample_rate = 16000
waveforms = torch.randn(8, 1, sample_rate) * 0.1

features = nn.Sequential(
    T.MelSpectrogram(sample_rate=sample_rate, n_fft=400, hop_length=160, n_mels=64),
    T.AmplitudeToDB(),
)
augment = nn.Sequential(
    T.FrequencyMasking(freq_mask_param=8),
    T.TimeMasking(time_mask_param=20),
)

classifier = nn.Sequential(
    nn.Conv2d(1, 16, kernel_size=3, padding=1),
    nn.ReLU(),
    nn.MaxPool2d(2),
    nn.Conv2d(16, 32, kernel_size=3, padding=1),
    nn.ReLU(),
    nn.AdaptiveAvgPool2d(1),
    nn.Flatten(),
    nn.Linear(32, 10),
)

spec = features(waveforms)
train_spec = augment(spec)
logits = classifier(train_spec)
print("Spectrogram batch:", tuple(spec.shape))
print("Masked values in training input:", bool((train_spec != spec).any()))
print("Logits:", tuple(logits.shape))
```

```text
Spectrogram batch: (8, 1, 64, 101)
Masked values in training input: True
Logits: (8, 10)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team transcribes support calls with a pretrained Wav2Vec2 model from torchaudio.pipelines. Every call is converted to mono and resampled to the bundle's sample rate before inference. The script below shows the pattern. It downloads about 360 MB of weights on first use and needs TorchCodec installed for torchaudio.load and a speech.wav file. The greedy decoder picks the best token per frame removes repeats and blanks and turns | into spaces.

```python
import torch
import torchaudio

bundle = torchaudio.pipelines.WAV2VEC2_ASR_BASE_960H
model = bundle.get_model().eval()
labels = bundle.get_labels()

waveform, sample_rate = torchaudio.load("speech.wav")
waveform = waveform.mean(dim=0, keepdim=True)
if sample_rate != bundle.sample_rate:
    waveform = torchaudio.functional.resample(waveform, sample_rate, bundle.sample_rate)

with torch.inference_mode():
    emissions, _ = model(waveform)

ids = torch.unique_consecutive(emissions[0].argmax(dim=-1))
text = "".join(labels[i] for i in ids if labels[i] != "-")
print(text.replace("|", " ").strip())
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete feature extraction function that a training script and a serving script can share. It turns any waveform into a fixed 16 kHz log mel spectrogram.

```python
import math
import torch
import torchaudio.transforms as T


def build_features(waveform, sample_rate, target_rate=16000):
    waveform = waveform.mean(dim=0, keepdim=True)
    if sample_rate != target_rate:
        waveform = T.Resample(orig_freq=sample_rate, new_freq=target_rate)(waveform)
    mel = T.MelSpectrogram(sample_rate=target_rate, n_fft=400, hop_length=160, n_mels=64)
    return T.AmplitudeToDB()(mel(waveform))


if __name__ == "__main__":
    sample_rate = 22050
    t = torch.arange(sample_rate * 2) / sample_rate
    waveform = 0.3 * torch.sin(2 * math.pi * 300 * t).unsqueeze(0)

    features = build_features(waveform, sample_rate)
    print("Waveform shape:", tuple(waveform.shape))
    print("Feature shape:", tuple(features.shape))
```

```text
Waveform shape: (1, 44100)
Feature shape: (1, 64, 201)
```

### 7.2 Code explanation

- waveform.mean(dim=0 keepdim=True) averages the channels so stereo and mono files give the same shape.
- Resample converts the audio to 16 kHz only when needed. A wrong sample rate stretches or squeezes every frequency.
- MelSpectrogram with n_fft 400 and hop_length 160 uses 25 ms windows every 10 ms which is a common setting for speech.
- AmplitudeToDB converts power to decibels so the values are on a log scale that models handle better.
- Two seconds at 16 kHz gives 32000 samples and 32000 / 160 + 1 = 201 frames.

### 7.3 Best coding practices

- Put feature extraction in one function or module and import it in both training and serving.
- Always resample to the rate your model or pretrained bundle expects.
- Use SpecAugment only during training.
- Use torchaudio.load or TorchCodec for files and avoid old backend specific code such as sox effects which were removed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchAudio for transforms functional signal processing and pretrained speech models.
- TorchCodec for decoding and encoding audio and video files.
- Hugging Face Transformers for many more pretrained speech models such as Whisper covered in the Hugging Face Integration lesson later in this module.
- librosa as a NumPy based alternative for audio analysis.

### 8.2 Frameworks

Speech toolkits such as SpeechBrain and ESPnet are built on PyTorch and use TorchAudio for parts of their audio processing.

### 8.3 Tools

Audacity is a free editor for listening to and inspecting clips. Plotting a spectrogram with matplotlib quickly shows silent clips clipping or wrong sample rates.

### 8.4 When to use each

Use TorchAudio transforms for feature extraction inside PyTorch pipelines. Use TorchCodec for reading files. Use Hugging Face Transformers when you want the widest range of pretrained speech models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Transforms run as tensor operations on batches and on the GPU.
- Pretrained bundles carry their expected sample rate and labels.
- Features plug directly into CNNs and other PyTorch models.

### 9.2 Drawbacks

- TorchAudio is in maintenance mode so new features are rare and some older APIs were removed in version 2.9.
- File loading now depends on TorchCodec and FFmpeg being installed.
- Sample rate and channel mismatches cause silent errors that are easy to miss.

### 9.3 Trade-offs

Computing spectrograms on the fly allows random augmentation and saves disk space but costs compute every epoch. Precomputing them is faster to train on but fixes the settings and uses more storage.

### 9.4 Common mistakes

- Passing the wrong sample_rate to MelSpectrogram or skipping resampling.
- Copying old tutorials that use torchaudio.info torchaudio.sox_effects or StreamReader which were removed.
- Applying SpecAugment masking at inference time.
- Mixing stereo and mono clips without converting them to one layout.

---

## 10. Best Practices

### 10.1 Industry standards

Teams standardise on one sample rate such as 16 kHz for speech keep feature settings in a config saved with the model and test that training and serving produce identical features for the same clip.

### 10.2 Optimization techniques

Check the sample rate of every file when building a dataset and resample once in a preprocessing step rather than in every epoch.

### 10.3 Performance recommendations

Precompute expensive features when you do not need random augmentation or compute them on the GPU in batches when you do.

---

## 11. Real Company Usage

### 11.1 Meta AI

Meta's self supervised speech models wav2vec 2.0 and HuBERT are available as ready bundles in torchaudio.pipelines.

### 11.2 SpeechBrain

SpeechBrain is an open source speech toolkit built on PyTorch that uses TorchAudio for audio loading and feature processing.

### 11.3 ESPnet

ESPnet is a widely used open source speech recognition and synthesis toolkit built on PyTorch that lists TorchAudio among its dependencies.

### 11.4 pyannote.audio

pyannote.audio is an open source speaker diarization library built on PyTorch. Its pipelines work on the same kind of mono resampled waveform tensors you prepare in this lesson.

### 11.5 The PyTorch team

The PyTorch team moved TorchAudio to maintenance mode and built TorchCodec for media decoding. This is a good example of how ecosystem libraries change and why you should check current documentation.

### 11.6 Hugging Face

Hugging Face hosts many speech models such as Whisper and Wav2Vec2 that are PyTorch models and expect the same 16 kHz mono input you prepare in this lesson.

### 11.7 Production architecture

A typical production setup decodes incoming audio converts it to mono resamples to 16 kHz computes features with fixed settings and runs a pretrained or fine tuned speech model behind an API.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small spoken digit or keyword classifier from audio clips.

### 12.2 Step-by-step implementation

1. Collect or download short labelled clips and read them with torchaudio.load.
2. Convert each clip to mono resample to 16 kHz and pad or trim to one second.
3. Compute log mel spectrograms and apply SpecAugment during training.
4. Train the small CNN from the intermediate example and report validation accuracy.
5. Plot a few spectrograms to check that the preprocessing looks right.

### 12.3 Production-ready approach

A production ready approach keeps one shared feature function stores its settings with the model resamples everything to one rate and tests that training and serving features match exactly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a sample rate mismatch. A model trained on 16 kHz audio that receives 8 kHz or 44.1 kHz audio sees shifted frequencies and accuracy drops sharply without any error message.

### 13.2 Debugging techniques

Print the sample rate and shape of every clip as it enters the pipeline. Plot the spectrogram of a failing clip next to a good one. Listen to the clip after resampling to confirm it still sounds right.

### 13.3 Monitoring

Monitor input sample rates clip lengths and silence ratios in production so a change in recording devices is noticed quickly.

### 13.4 Logging

Log the sample rate n_fft hop_length and n_mels used for each model version.

### 13.5 Security

Voice recordings are personal data. Store them with access control keep only what you need and follow consent and privacy rules such as India's Digital Personal Data Protection Act.

### 13.6 Cost optimization

Resample and trim clips once before training and store features when settings are fixed to avoid paying for the same computation every epoch.

---

## 14. Summary

### 14.1 Key takeaways

- TorchAudio provides audio transforms augmentation and pretrained speech models.
- Audio is usually converted to mono resampled and turned into a log mel spectrogram.
- File loading now goes through TorchCodec and TorchAudio is in maintenance mode.

### 14.2 Important points to remember

- Always match the sample rate to what the model expects.
- Use the same feature settings in training and serving.
- The next lesson covers TorchText which is now deprecated and shows how text pipelines are built today.

### 14.3 Quick revision

TorchAudio turns raw sound into model ready features with Resample MelSpectrogram and SpecAugment and offers pretrained speech models. Keep sample rates and settings consistent and use TorchCodec for decoding. The next lesson covers TorchText which is now deprecated and shows how text pipelines are built today.

