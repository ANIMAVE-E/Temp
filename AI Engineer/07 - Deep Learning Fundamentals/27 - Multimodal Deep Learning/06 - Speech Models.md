# Speech Models

*AI Engineer › Deep Learning Fundamentals › Multimodal Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/speech-models

The previous lesson covered audio models that understand sound in general. This lesson covers speech models, which focus on human speech. It closes the multimodal deep learning module.

![Spoken audio converted into text or language understood like any other language input](../images/speech-models/1785844237432-767867872.png)

*This is exactly what speech models do: they turn spoken audio into language a model can understand and work with.*

---

## 1. Introduction

### 1.1 What is it?

A speech model is a neural network built for spoken language. The two main kinds are automatic speech recognition (ASR), also called speech to text, and text to speech (TTS), also called speech synthesis. ASR turns a recording of someone talking into written words. TTS goes the other way and produces natural sounding audio from text.

Speech models reuse the audio front end from the previous lesson. Audio is resampled to 16 kHz and turned into log mel features. The difference is the output. An audio classifier gives one label for a clip. An ASR model must output a whole sequence of words in the right order, and the length of that sequence is not known in advance.

### 1.2 Why does it exist?

Speech is harder than general sound for three reasons. First, the same word sounds different from every speaker, accent and microphone. Second, there are no gaps between words in real speech, so the model has to decide where one word ends and the next begins. Third, many words sound alike ("write" and "right"), so the model also needs knowledge of language to pick the sensible one.

A general sound classifier cannot handle this. Speech models combine an acoustic encoder that hears the sounds with a language component that knows which word sequences make sense.

### 1.3 Why should you learn it?

Speech is the front door of most voice products: voice assistants, call centre analytics, meeting notes, subtitles and voice agents built on LLMs. In India it matters even more. Many users are more comfortable speaking Hindi, Tamil or a mix such as Hinglish than typing. As an AI engineer you will often place an ASR model in front of an LLM and a TTS model after it. You need to know how these models work and how to measure and fix their errors.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled transcriptionist can turn spoken words into written text accurately even with accents or background noise because they specialize specifically in understanding speech. Speech models are trained to do this same specialized task automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants users to interact with their product by speaking naturally rather than typing. Speech models solve this directly converting spoken language into text the rest of the system can process.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without speech models voice-based interaction would not be possible limiting applications to text-only or manual input methods.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ASR | Automatic speech recognition. Converting spoken audio into text |
| TTS | Text to speech. Generating spoken audio from text |
| CTC | Connectionist temporal classification. A training loss and decoding method that lets an encoder predict one character or a blank per audio frame without knowing the exact alignment |
| Encoder decoder ASR | An audio encoder plus a text decoder that writes the transcript one token at a time while attending to the audio, as in Whisper |
| WER | Word error rate. Substitutions plus deletions plus insertions divided by the number of words in the correct transcript |
| VAD | Voice activity detection. Finding the parts of a recording that contain speech |
| Diarization | Working out who spoke when in a recording with several speakers |
| Vocoder | The last stage of many TTS systems. It turns a predicted mel spectrogram into an audio waveform |

### 3.2 Fundamental principles

Spoken audio like hello how are you goes into a speech model that processes the sound. The result is written text: hello how are you.

![Spoken audio hello how are you going into a speech model that processes the sound producing written text hello how are you](../images/speech-models/1785776869360-296151300.png)

*This conversion from spoken audio to written text is exactly what speech recognition models are trained to do.*

### 3.3 Important components

- An audio front end that resamples to 16 kHz and computes log mel features, exactly as in the previous lesson.
- An acoustic encoder, usually a transformer or Conformer (convolution plus attention), that turns features into one vector per short time step.
- An output layer that turns encoder vectors into text. Either a CTC head that predicts a character or blank per frame, or an autoregressive text decoder like the language models from earlier modules.
- A large training set of recordings paired with transcripts. Whisper was trained on 680,000 hours. Self supervised models such as wav2vec 2.0 first learn from unlabelled audio and then need far less labelled data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Capture audio and resample it to 16 kHz mono.
> - Use voice activity detection to drop silence and split long audio into segments.
> - Compute log mel features and run them through the acoustic encoder.
> - Turn encoder outputs into text with CTC decoding or an autoregressive decoder.
> - Post process the text: punctuation, casing, numbers written as digits and optional timestamps.

### 4.2 Internal processing

There are two common ways to get from encoder vectors to text. A CTC model, such as wav2vec 2.0 fine tuned for ASR, predicts one symbol per frame of about 20 ms. Most frames are a special blank symbol. Decoding merges repeated symbols and then removes blanks. So frames h h _ i i become "hi". CTC is fast and works well for streaming, but each frame is predicted independently, so it often makes spelling mistakes unless an external language model is added.

An encoder decoder model such as Whisper works like a translation model. The encoder reads 30 seconds of log mel features (80 mel bands, or 128 in large-v3). The decoder then generates text tokens one by one while attending to the encoder output, the same cross attention you saw in transformers. Special tokens at the start tell it the language and the task (transcribe or translate to English). Because the decoder is a language model it produces well formed sentences with punctuation. It can also hallucinate words on silence or noise.

Modern TTS reverses the direction. A text encoder converts characters or phonemes into vectors. An acoustic model predicts a mel spectrogram, and a vocoder such as HiFi-GAN turns that spectrogram into a waveform. Newer models predict discrete audio tokens from a neural codec instead and decode them to audio.

### 4.3 Data flow

For ASR: audio → resample and VAD → log mel features → encoder → CTC or decoder → raw text → text normalisation → transcript with timestamps. For a voice agent the transcript goes to an LLM, and the reply text goes through TTS back to audio. Every stage adds latency, so real time systems stream partial results between stages instead of waiting for each to finish.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A general audio model handles any sound such as music, noise or speech and outputs labels. A speech model specialises in human spoken language and outputs a sequence of words, or takes words and outputs speech.

![A general audio model handling any sound like music noise or speech and a speech model specializing specifically for human spoken language](../images/speech-models/1785776870735-482340630.png)

*This specialization focusing specifically on human speech is exactly what distinguishes speech models from the general audio models covered in the previous lesson.*

### 5.2 Component interaction

- The front end and encoder build directly on the audio models from the previous lesson.
- The decoder is a language model that uses the same token generation and cross attention ideas as the sequence to sequence transformers in earlier modules.
- In voice assistants ASR feeds an LLM, and TTS speaks the LLM's reply. Some newer models handle speech in and speech out inside one multimodal model.

### 5.3 Scalability considerations

Speed is measured with the real time factor (RTF): processing time divided by audio duration. An RTF of 0.1 means one hour of audio is transcribed in six minutes. Offline batch jobs care about cost per audio hour and use large batches on GPUs. Live captions and voice agents care about latency. They stream audio in small chunks and return partial transcripts within a few hundred milliseconds, which favours CTC or streaming transducer models over Whisper's fixed 30 second windows.

### 5.4 Where it fits in production

Speech models sit at the edges of a system. ASR is the input step for voice search, call centre analytics, meeting notes, video subtitles and voice agents. TTS is the output step for voice assistants, IVR phone menus, audiobooks and accessibility readers. The middle of the system is usually ordinary text processing or an LLM.

---

## 6. Examples

### 6.1 Beginner example

See how CTC decoding turns per frame predictions into text. The logits are faked so that each frame strongly prefers one symbol, just as a trained CTC model would. The decoder takes the best symbol per frame, merges repeats and removes blanks. The blank between the two l frames is what lets the word keep its double l.

```python
import torch

vocab = ["<blank>", " ", "e", "h", "i", "l", "o"]
frame_labels = ["h", "h", "<blank>", "i", "i", " ", " ", "<blank>",
                "h", "e", "<blank>", "l", "l", "<blank>", "l", "o", "o", "o"]

torch.manual_seed(0)
logits = torch.randn(len(frame_labels), len(vocab))
for t, label in enumerate(frame_labels):
    logits[t, vocab.index(label)] += 5.0

def ctc_greedy_decode(logits, vocab, blank=0):
    best = logits.argmax(dim=-1).tolist()
    text = []
    previous = None
    for idx in best:
        if idx != previous and idx != blank:
            text.append(vocab[idx])
        previous = idx
    return "".join(text)

print("Frames:", logits.shape[0])
print("Best label per frame:", "".join(vocab[i] if i else "_" for i in logits.argmax(-1).tolist()))
print("Decoded text:", repr(ctc_greedy_decode(logits, vocab)))
```

```text
Frames: 18
Best label per frame: hh_ii  _he_ll_looo
Decoded text: 'hi hello'
```

### 6.2 Intermediate example

Word error rate is the standard way to compare ASR models. It is the minimum number of word substitutions, deletions and insertions needed to turn the model output into the reference, divided by the number of reference words. The code computes it with the same edit distance table used for strings.

```python
def word_error_rate(reference, hypothesis):
    ref = reference.lower().split()
    hyp = hypothesis.lower().split()
    dist = [[0] * (len(hyp) + 1) for _ in range(len(ref) + 1)]
    for i in range(len(ref) + 1):
        dist[i][0] = i
    for j in range(len(hyp) + 1):
        dist[0][j] = j
    for i in range(1, len(ref) + 1):
        for j in range(1, len(hyp) + 1):
            cost = 0 if ref[i - 1] == hyp[j - 1] else 1
            dist[i][j] = min(dist[i - 1][j] + 1,
                             dist[i][j - 1] + 1,
                             dist[i - 1][j - 1] + cost)
    return dist[len(ref)][len(hyp)] / len(ref)

reference = "book a cab to bangalore airport at six"
outputs = {
    "model A": "book a cab to bangalore airport at six",
    "model B": "book a cab to banglore airport at 6",
    "model C": "look a cab to the bangalore airport",
}
for name, hypothesis in outputs.items():
    print(f"{name}: WER = {word_error_rate(reference, hypothesis):.3f}")
```

```text
model A: WER = 0.000
model B: WER = 0.250
model C: WER = 0.500
```

Model B is actually understandable. It is penalised only for the spelling banglore and for writing 6 instead of six. This is why real evaluations normalise text first (lower case, remove punctuation, spell out numbers) before computing WER. Model C changes the meaning and also drops the time, which a voice command system cannot accept. WER can be higher than 1.0 when a model inserts many extra words.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A voice agent for a food delivery app runs a pipeline in real time. Streaming ASR turns the caller's speech into text. An LLM decides the reply and calls tools such as order lookup. TTS speaks the reply. The team tracks WER on Hindi, English and Hinglish calls separately. They also track end to end latency from the moment the caller stops speaking to the first audio of the reply, because pauses longer than about a second feel unnatural on a phone call.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that transcribes a Hindi recording with Whisper through the Hugging Face pipeline. The first run downloads the whisper-small checkpoint (about 244 million parameters). Reading an audio file by path needs ffmpeg installed on the machine. You can also pass a dictionary with a NumPy array and its sampling rate instead.

```python
import torch
from transformers import pipeline

device = 0 if torch.cuda.is_available() else -1
transcriber = pipeline(
    "automatic-speech-recognition",
    model="openai/whisper-small",
    device=device,
)

result = transcriber(
    "meeting.wav",
    return_timestamps=True,
    generate_kwargs={"language": "hindi", "task": "transcribe"},
)

print(result["text"])
for chunk in result["chunks"]:
    print(chunk["timestamp"], chunk["text"])
```

### 7.2 Code explanation

- pipeline("automatic-speech-recognition") wraps the Whisper feature extractor, model and tokenizer. It also resamples the decoded audio to the 16 kHz the model expects.
- return_timestamps=True makes Whisper predict timestamp tokens. This lets the pipeline transcribe audio longer than 30 seconds window by window and return result["chunks"] with start and end times for each segment.
- generate_kwargs sets the language and task tokens. Fixing the language avoids wrong language detection on short or noisy clips. task="translate" would output English text instead.
- result["text"] holds the full transcript, and each chunk's timestamp tuple can be used for subtitles.

### 7.3 Best coding practices

- Pick the smallest checkpoint that meets your WER target on your own audio. Whisper comes in tiny, base, small, medium, large and turbo sizes.
- Set the language explicitly when you know it, and test code mixed speech such as Hinglish separately.
- Run VAD before Whisper to skip long silences. This saves compute and reduces hallucinated text on silent parts.
- Use float16 on GPU and batch many files together for offline jobs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: Whisper, wav2vec 2.0, HuBERT, MMS and SpeechT5 models with ready ASR and TTS pipelines.
- faster-whisper: a reimplementation of Whisper on the CTranslate2 engine that runs several times faster with lower memory.
- NVIDIA NeMo: training and inference for Conformer, CTC and transducer ASR models and for TTS.
- pyannote.audio: speaker diarization and voice activity detection.
- jiwer: a small library to compute WER and character error rate.

### 8.2 Frameworks

Voice agent frameworks such as Pipecat and LiveKit Agents connect streaming ASR, an LLM and TTS over WebRTC or phone lines. They handle turn taking and interruptions so that the caller can talk over the bot. Managed APIs from cloud providers (Google Cloud Speech-to-Text, Amazon Transcribe, Azure AI Speech) and from OpenAI offer ASR and TTS without hosting a model.

### 8.3 Tools

Public datasets and benchmarks help you compare models: LibriSpeech for read English, Common Voice from Mozilla with many languages including Indian ones, and AI4Bharat's Vistaar benchmark for Indian languages. The Hugging Face Open ASR Leaderboard compares open models on WER and speed.

### 8.4 When to use each

Use Whisper style encoder decoder models for offline transcription of many languages with punctuation. Use CTC or transducer models for low latency streaming. Use a managed API when you want to launch quickly and volumes are small. Use TTS models when the output must be spoken, and choose one that supports the voices and languages your users need.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Natural voice interaction for users who cannot or prefer not to type.
- Searchable text from calls, meetings and videos that were previously locked in audio.
- Multilingual models cover dozens of languages with one checkpoint.

### 9.2 Drawbacks

- Accuracy drops with heavy accents, noise, phone line audio, overlapping speakers and code mixing.
- Autoregressive decoders can hallucinate fluent text that was never spoken, especially on silence or music.
- Real time use needs careful engineering for latency at every stage.
- Voice recordings are personal data, and TTS can be misused to imitate real people.

### 9.3 Trade-offs

Larger models have lower WER but higher latency and cost. Whisper large is far more accurate than tiny but many times slower. CTC models are fast and stream well but need a language model for good spelling. Encoder decoder models give clean punctuated text but work on fixed windows and can hallucinate. Managed APIs save engineering time but cost more per hour at large volumes and send audio to a third party.

### 9.4 Common mistakes

- Comparing WER numbers without the same text normalisation, so formatting differences look like errors.
- Letting Whisper auto detect the language on short clips, which can return text in the wrong language or script.
- Benchmarking only on clean read speech and then deploying on 8 kHz phone calls.
- Feeding hours of audio without VAD and getting repeated or invented text on long silences.

---

## 10. Best Practices

### 10.1 Industry standards

Teams report WER (or character error rate for languages without clear word boundaries) on a held out test set that matches real traffic, broken down by language, accent and channel. Latency is reported as time to first partial result and time to final result. Text is normalised in the same way for every model being compared.

### 10.2 Optimization techniques

Fine tune a pretrained model on a few hours of your own domain audio to fix product names and accents. Add domain words through prompting (Whisper accepts a text prompt with previous context) or hotword boosting in CTC decoders. For speed, use faster-whisper or a distilled model such as distil-whisper, float16 or int8 weights, and batching.

### 10.3 Performance recommendations

Measure WER and real time factor together on your real audio and choose the smallest model that meets both targets. For live use, stream audio in chunks of a few hundred milliseconds and show partial results while the final transcript is still being computed.

---

## 11. Real Company Usage

### 11.1 Google

Google's Live Transcribe app (launched 2019) gives real time captions on Android phones for people who are deaf or hard of hearing. In 2023 Google described its Universal Speech Model (USM), trained on 12 million hours of speech covering more than 300 languages and used for YouTube automatic captions.

### 11.2 OpenAI

OpenAI released Whisper in September 2022 as open source. It was trained on 680,000 hours of multilingual audio and is now one of the most widely used open ASR models. Its weights are on the Hugging Face Hub, and the large-v3-turbo variant cuts the decoder to 4 layers for faster transcription.

### 11.3 Meta

Meta published wav2vec 2.0 in 2020, which showed that a model pretrained on unlabelled speech can reach good accuracy with very little labelled data. In 2023 its Massively Multilingual Speech (MMS) project released ASR and TTS models for more than 1,100 languages.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras builds open speech models and datasets for Indian languages. Its work includes IndicWhisper, Whisper models fine tuned for Indian languages, and the Vistaar benchmark for evaluating ASR across them.

### 11.5 Amazon

Amazon Transcribe is AWS's managed ASR service with speaker labels, custom vocabularies and a call analytics feature for contact centres. Amazon Polly is its managed TTS service. Alexa combines wake word detection, ASR, language understanding and TTS.

### 11.6 Microsoft

Microsoft's Azure AI Speech service offers speech to text, text to speech with neural voices and speech translation. Microsoft Teams uses speech recognition for live captions and meeting transcripts.

### 11.7 Production architecture

A typical voice agent runs this loop: the phone or browser streams audio, VAD detects when the user stops speaking, streaming ASR produces the transcript, an LLM generates a reply and calls tools, and streaming TTS starts speaking before the full reply is ready. If the user starts talking again the TTS is stopped so the user can interrupt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a meeting transcription tool that takes a recording in English, Hindi or Hinglish and produces a transcript with timestamps. Then measure how good it really is.

### 12.2 Step-by-step implementation

- Record or collect five to ten short clips in different languages and write the correct transcripts yourself.
- Transcribe each clip with the Whisper pipeline from section 7.1 using the tiny, small and medium checkpoints.
- Compute WER for each model with the function from section 6.2, after lower casing and removing punctuation.
- Plot WER against processing time per clip and pick the best model for your needs.
- Add VAD and timestamps, and export the result as an SRT subtitle file.

### 12.3 Production-ready approach

Run transcription as a background job queue on GPU workers. Store transcripts with model version and timestamps, delete raw audio after a fixed retention period, and keep a labelled test set from real users to recheck WER whenever you change the model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Audio at 8 kHz from phone calls or 44.1 kHz from music apps passed without resampling to 16 kHz.
- Whisper output that repeats the same sentence many times or invents text on silence. Fix it with VAD, timestamps and the default temperature fallback.
- Transcripts in the wrong script, such as Hindi speech written in Urdu script, because the language was not set.
- Long files cut at fixed points so words are split in half at chunk boundaries.

### 13.2 Debugging techniques

Listen to the failing clip and check its sample rate, channels and loudness. Compare outputs from a larger model and from a different model family. If both fail, the audio is the problem. If only one fails, look at language settings, chunking and normalisation. Compute WER per segment to find exactly where errors happen.

### 13.3 Monitoring

Track latency percentiles, real time factor, average confidence, the share of empty transcripts and the detected language mix. Sample a small set of calls every week for human transcription so that you can measure real WER over time.

### 13.4 Logging

Log the model and version, language setting, audio duration, sample rate and processing time for each request. Avoid logging full transcripts of sensitive calls unless users have agreed and the logs are protected.

### 13.5 Security

Voice recordings and transcripts are personal data under laws such as India's Digital Personal Data Protection Act 2023, so get consent, encrypt storage and set retention limits. For TTS, do not clone a real person's voice without their permission, and add checks against impersonation and fraud.

### 13.6 Cost optimization

Remove silence with VAD before sending audio to the model, since you pay for every second processed. Use a distilled or quantized model, batch offline jobs and route easy clean audio to a smaller model while sending only hard cases to a larger one.

---

## 14. Summary

### 14.1 Key takeaways

- ASR turns speech into text and TTS turns text into speech.
- ASR uses the same log mel front end as audio models, then decodes text with CTC or an autoregressive decoder.
- Whisper is an encoder decoder model trained on 680,000 hours and works in 30 second windows.
- WER is the main accuracy metric and must be computed on normalised text.

### 14.2 Important points to remember

- This wraps up the multimodal deep learning module, from vision language models to speech models.
- Accuracy depends heavily on accent, noise, channel and code mixing, so always test on your own audio.
- The next module covers production deep learning, starting with how to save and load trained models.

### 14.3 Quick revision

Speech models handle spoken language. ASR models encode log mel features and produce text with CTC or a decoder like Whisper. TTS models generate spectrograms or audio tokens and turn them into sound. Measure ASR with WER, watch latency for live use and set the language explicitly. This wraps up the multimodal deep learning module. The next module covers production deep learning, starting with model serialization.

