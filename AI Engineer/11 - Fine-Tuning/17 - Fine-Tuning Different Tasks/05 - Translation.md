# Translation

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/translation

The previous lesson covered summarisation where the output is a shorter version of the input in the same language. This lesson covers translation fine-tuning. The output has the same meaning as the input but in another language. The training setup is almost the same. The data and the evaluation are different and they are where most of the work lies.

![Text in a source language fine-tuned to convert into a target language with translated output preserving meaning accurately](../images/translation/1785872194951-839209590.png)

*This is exactly what translation fine-tuning does: it trains a model to convert text from a source language into a target language while accurately preserving meaning.*

---

## 1. Introduction

### 1.1 What is it?

Translation fine-tuning trains a model on parallel data. These are pairs of sentences or documents that say the same thing in a source language and a target language. Most teams do not train from scratch. They start from a multilingual translation model such as NLLB-200 or IndicTrans2 or from a multilingual LLM. Then they fine-tune it on parallel data from their own domain so that terminology and tone come out right.

### 1.2 Why does it exist?

General translation models are trained mostly on news and web text. They often get domain terms wrong. They may translate "premium" in an insurance document as a word for luxury rather than the payment. They may also translate brand names that should stay in English or pick a formal register for a casual app. Fine-tuning on a few thousand in-domain pairs fixes many of these errors. This matters even more for Indian languages because public parallel data in legal or medical or banking text is scarce.

### 1.3 Why should you learn it?

India has 22 scheduled languages and most users prefer content in their own language. Government services and fintech apps and e-commerce sellers all need translation that is accurate for their domain. Translation is also the clearest example of sequence-to-sequence learning. The ideas carry over to other mapping tasks such as converting text to SQL or rewriting text into a different style.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A court translator in Chennai already knows Tamil and English well. In the first month on the job they still learn that certain legal phrases have fixed Tamil equivalents used in every judgement. They learn this by studying past translated judgements side by side. Fine-tuning a translation model on in-domain parallel text works the same way. The general language skill is already there. The examples teach the domain's fixed choices.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A health insurance app translates policy documents into Hindi and Marathi with a general model. Customers complain because "deductible" and "co-pay" are translated inconsistently and some sentences change meaning. The team collects 6,000 sentence pairs from previously human-translated policies plus a glossary. They fine-tune NLLB on them and measure the result with chrF and COMET and a bilingual reviewer. Terminology errors fall sharply and reviewers now spend less time correcting machine drafts.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The sequence-to-sequence-loss lesson in Module 9 explained how encoder-decoder models are trained and the BLEU lesson in Module 15 covered the classic metric. Translation uses both. It adds two things specific to this task. The first is how to clean noisy parallel data. The second is how to tell the model which language to produce.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parallel data or bitext | Sentence pairs that mean the same thing in two languages |
| Source and target language | The language of the input and the language the model must produce |
| Language code | A tag such as eng_Latn or hin_Deva that tells a multilingual model which language and script to use |
| Back-translation | Creating synthetic pairs by translating monolingual target-language text back into the source language |
| Low-resource language | A language with little parallel data available |
| BLEU and chrF | Overlap metrics on word n-grams and on character n-grams |
| COMET | A neural metric trained on human quality ratings that usually agrees better with people than BLEU |

### 3.2 Fundamental principles

Summarisation from the previous lesson compresses content in one language. Translation must keep all of the meaning and change the language. Three principles follow. First data quality matters more than size. Web-mined parallel data contains misaligned and untranslated pairs and these must be filtered. Second a multilingual model must be told the target language through a language code or prompt or it may answer in the wrong language. Third metrics that count exact words punish valid variation. This is a big issue for languages with rich morphology such as Hindi or Tamil.

![Summarization shortening content in the same language compared with translation converting full content into a different language](../images/translation/1785872196877-35712381.png)

*This comparison is exactly why translation despite also using sequence-to-sequence loss focuses on a fundamentally different transformation than summarization.*

### 3.3 Important components

- Parallel data: in-domain pairs plus a glossary of fixed term translations.
- A base model: a translation model such as MarianMT or NLLB-200 or IndicTrans2 or a multilingual LLM.
- Language control: src_lang and tgt_lang codes for NLLB or an instruction such as Translate to Marathi for an LLM.
- Evaluation: chrF and COMET on a held-out in-domain test set plus human review by bilingual speakers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect parallel pairs from past human translations and public corpora such as OPUS or Samanantar.
> - Clean them: drop empty and duplicate and untranslated and badly misaligned pairs.
> - Pick a pretrained translation model and set the source and target language codes.
> - Fine-tune with sequence-to-sequence loss usually for a few epochs with a small learning rate.
> - Evaluate on a held-out in-domain test set with chrF and COMET and check glossary terms. Then have bilingual reviewers read a sample.

### 4.2 Internal processing

In an encoder-decoder model the encoder reads the source sentence. The decoder writes the target while attending to the encoder output and the labels are the target token ids. Multilingual models such as NLLB force the first decoder token to be the target language code so the decoder knows which language to write. With a decoder-only LLM the source sits in the prompt with an instruction. The target follows and only target tokens are graded just as in earlier lessons.

![Source and target language sentence pairs used to fine-tune with sequence-to-sequence loss model learning to map meaning across languages](../images/translation/1785872198694-411160077.png)

*This flow is exactly how translation fine-tuning teaches a model to reliably convert meaning between two different languages.*

### 4.3 Data flow

Translation brings its own problems. Word order differs: English is subject verb object while Hindi is usually subject object verb. Gender and honorifics may need information the source does not state. Idioms rarely translate word for word. Code-mixed input like Hinglish is common in Indian user text and needs to be in the training data if it appears in production.

![Challenges specific to translation including preserving meaning across different grammar structures and handling idioms and culturally specific phrases](../images/translation/1785872200591-241556688.png)

*This is exactly why translation quality depends heavily on training data that covers these tricky nuanced cases well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Source text goes through sentence splitting and glossary protection for terms that must not change. The fine-tuned translation model generates the target with the right language code. A post-check verifies the output language and the glossary terms and numbers. Low-confidence outputs go to human post-editors whose corrections become new training pairs.

![A base model plus parallel language data fine-tuned using sequence-to-sequence loss mapping between source and target languages deployed for automatic translation](../images/translation/1785872202246-747600427.png)

*This end-to-end view is exactly how translation fine-tuning fits into building a practical deployable translation system.*

### 5.2 Component interaction

- The previous lesson on summarisation uses the same input to output setup in one language.
- The sequence-to-sequence-loss lesson in Module 9 explains the training loss used here.
- The BLEU lesson in Module 15 covers the classic metric. chrF and COMET are added here because they suit Indian languages better.
- The next lesson covers classification which predicts a label instead of generating text.

### 5.3 Scalability considerations

Quality depends on how much clean in-domain data you have. A few thousand good pairs can noticeably improve a strong pretrained model in a narrow domain. Back-translation of monolingual target text is the standard way to add more data cheaply. For serving, translation is usually done sentence by sentence in batches so throughput scales well.

### 5.4 Where it fits in production

In production, teams rarely train translation models from scratch. They fine-tune an open pretrained model or use a cloud service's custom translation feature. A human post-editing step remains common for legal and medical and published content.

---

## 6. Examples

### 6.1 Beginner example

The beginner example shows the cleaning step that real parallel data always needs. It removes empty and duplicate and untranslated and badly misaligned pairs before any training.

```python
pairs = [
    ("Where is the bus stand?", "बस स्टैंड कहाँ है?"),
    ("Where is the bus stand?", "बस स्टैंड कहाँ है?"),
    ("Please call me tomorrow.", ""),
    ("Thank you", "Thank you"),
    ("The meeting is at 5 pm.", "मीटिंग शाम 5 बजे है। कृपया समय पर आएँ और अपने साथ सभी दस्तावेज़ लाएँ ताकि चर्चा पूरी हो सके।"),
    ("My order has not arrived.", "मेरा ऑर्डर नहीं आया है।"),
]

def clean(pairs, max_ratio=2.5):
    seen, kept, dropped = set(), [], []
    for src, tgt in pairs:
        if not src.strip() or not tgt.strip():
            dropped.append((src, "empty side"))
        elif src.strip() == tgt.strip():
            dropped.append((src, "untranslated copy"))
        elif max(len(src), len(tgt)) / min(len(src), len(tgt)) > max_ratio:
            dropped.append((src, "length ratio"))
        elif (src, tgt) in seen:
            dropped.append((src, "duplicate"))
        else:
            seen.add((src, tgt))
            kept.append((src, tgt))
    return kept, dropped

kept, dropped = clean(pairs)
print("kept:", len(kept))
for src, reason in dropped:
    print("dropped:", reason, "|", src)
```

Output:

```text
kept: 2
dropped: duplicate | Where is the bus stand?
dropped: empty side | Please call me tomorrow.
dropped: untranslated copy | Thank you
dropped: length ratio | The meeting is at 5 pm.
```

### 6.2 Intermediate example

The intermediate example compares a simple word overlap score with a simplified chrF (character n-gram F-score) in Hindi. chrF gives partial credit for a spelling variant of the same word and scores a sentence with a different meaning much lower in this case.

```python
from collections import Counter

def char_ngrams(text, n):
    text = text.replace(" ", "")
    return Counter(text[i:i + n] for i in range(len(text) - n + 1))

def chrf(hypothesis, reference, max_n=6, beta=2):
    precisions, recalls = [], []
    for n in range(1, max_n + 1):
        h, r = char_ngrams(hypothesis, n), char_ngrams(reference, n)
        if not h or not r:
            continue
        overlap = sum((h & r).values())
        precisions.append(overlap / sum(h.values()))
        recalls.append(overlap / sum(r.values()))
    p, r = sum(precisions) / len(precisions), sum(recalls) / len(recalls)
    if p + r == 0:
        return 0.0
    return round(100 * (1 + beta**2) * p * r / (beta**2 * p + r), 1)

def word_match(hypothesis, reference):
    h, r = hypothesis.split(), reference.split()
    return round(100 * sum((Counter(h) & Counter(r)).values()) / len(r), 1)

reference = "मैं कल दिल्ली जाऊँगा"
candidates = {
    "exact": "मैं कल दिल्ली जाऊँगा",
    "close form": "मैं कल दिल्ली जाऊंगा",
    "wrong meaning": "मैं कल मुंबई गया",
}
for name, hyp in candidates.items():
    print(f"{name:14} word match {word_match(hyp, reference):5}  chrF {chrf(hyp, reference):5}")
```

Output:

```text
exact          word match 100.0  chrF 100.0
close form     word match  75.0  chrF  82.0
wrong meaning  word match  50.0  chrF  19.0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A government services portal translates scheme notices from English into several Indian languages. The team fine-tunes an IndicTrans2 or NLLB checkpoint on past notices translated by staff. They protect scheme names with a glossary and route every output through a bilingual reviewer before publishing. Corrections go into the next training round.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example teaches GPT-2 a tiny English to Hinglish phrasebook with completion-only loss and tests it on sentences it never saw. GPT-2 is English-only so romanised Hinglish keeps the example small and runnable on a laptop.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tok = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

PROMPT = "English: {src}\nHinglish:"
pairs = [
    ("Where is the station?", "Station kahan hai?"),
    ("Where is the market?", "Market kahan hai?"),
    ("Where is the hospital?", "Hospital kahan hai?"),
    ("I want tea.", "Mujhe chai chahiye."),
    ("I want water.", "Mujhe paani chahiye."),
    ("I want a ticket.", "Mujhe ticket chahiye."),
]

def encode(src, tgt):
    prompt_ids = tok(PROMPT.format(src=src))["input_ids"]
    target_ids = tok(" " + tgt)["input_ids"] + [tok.eos_token_id]
    return torch.tensor([prompt_ids + target_ids]), torch.tensor([[-100] * len(prompt_ids) + target_ids])

def translate(src):
    ids = tok(PROMPT.format(src=src), return_tensors="pt")
    out = model.generate(**ids, max_new_tokens=12, do_sample=False, pad_token_id=tok.eos_token_id)
    return tok.decode(out[0][ids["input_ids"].shape[1]:], skip_special_tokens=True).strip()

tests = ["Where is the hotel?", "I want a taxi."]
model.eval()
print("before:", [translate(s) for s in tests])
optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(5):
    total = 0.0
    for src, tgt in pairs:
        input_ids, labels = encode(src, tgt)
        loss = model(input_ids=input_ids, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch + 1} mean loss {total / len(pairs):.2f}")
model.eval()
print("after:", [translate(s) for s in tests])
```

Output:

```text
before: ["It's in the middle of nowhere.\nHinglish", 'I want a taxi.\nHinglish: I want']
epoch 1 mean loss 4.79
epoch 2 mean loss 1.66
epoch 3 mean loss 0.69
epoch 4 mean loss 0.23
epoch 5 mean loss 0.11
after: ['Hotel kahan hai?', 'Mujhe taxi chahiye.']
```

For real Indian language translation you would fine-tune a multilingual translation model instead. The sketch below shows the current Transformers API for one NLLB training step and generation. Running it downloads the 600M model.

```python
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer

name = "facebook/nllb-200-distilled-600M"
tok = AutoTokenizer.from_pretrained(name, src_lang="eng_Latn", tgt_lang="hin_Deva")
model = AutoModelForSeq2SeqLM.from_pretrained(name)

batch = tok(["Your parcel will arrive tomorrow."], text_target=["आपका पार्सल कल पहुँचेगा।"], return_tensors="pt")
loss = model(**batch).loss
loss.backward()

model.eval()
inputs = tok("Where is the railway station?", return_tensors="pt")
out = model.generate(**inputs, forced_bos_token_id=tok.convert_tokens_to_ids("hin_Deva"), max_new_tokens=40)
print(tok.batch_decode(out, skip_special_tokens=True)[0])
```

### 7.2 Code explanation

- PROMPT names the source and target so the model knows which direction to translate. Multilingual models use language codes for the same purpose.
- Before training GPT-2 continues in English. After training it translates the unseen sentences by reusing the patterns it learned: kahan hai for where is and mujhe ... chahiye for I want.
- Six pairs only show the mechanics. Real fine-tuning needs thousands of clean pairs.
- In the NLLB sketch src_lang and tgt_lang set the language codes and text_target creates the labels. forced_bos_token_id makes the decoder start in Hindi.

### 7.3 Best coding practices

- Clean and deduplicate parallel data before training. Keep test sentences out of training data.
- Always set the target language explicitly through language codes or the prompt.
- Report chrF and COMET rather than BLEU alone especially for Indian languages.
- Use a glossary check for terms that must be translated one fixed way or left untranslated.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides AutoModelForSeq2SeqLM and Seq2SeqTrainer for MarianMT and NLLB and mBART. PEFT adds LoRA for larger models.
- Datasets: OPUS collections and AI4Bharat Samanantar and BPCC for Indian languages and FLORES-200 for evaluation.

### 8.2 Frameworks

Translation fine-tuning usually uses the Transformers translation example script or a plain Seq2SeqTrainer loop. For LLM-based translation the same SFT tools from Module 16 apply. fairseq was used by Meta for NLLB research.

### 8.3 Tools

sacreBLEU computes BLEU and chrF in a standard reproducible way. The unbabel-comet package computes COMET. Bilingual reviewers with a simple error categorisation remain the final check.

### 8.4 When to use each

Fine-tune when you have a fixed domain or language pair and enough clean pairs. Use a cloud custom translation service when you want no infrastructure. Use a prompted LLM when volume is low and you need flexibility more than consistency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Domain fine-tuning fixes terminology and tone that general models get wrong.
- A small fine-tuned translation model is fast and cheap to serve at high volume.
- Human corrections feed back as new training pairs and improve the model over time.

### 9.2 Drawbacks

- Clean in-domain parallel data is scarce for many Indian languages and domains.
- Idioms and honorifics and gender still need human review.
- Overlap metrics can miss meaning errors and penalise valid paraphrases.

### 9.3 Trade-offs

Narrow domain fine-tuning improves in-domain output but can make general text worse. Mixing some general parallel data into training reduces that loss.

### 9.4 Common mistakes

- Training on uncleaned web-mined pairs with misaligned or untranslated sentences.
- Forgetting to set the target language code so the model writes the wrong language.
- Letting test sentences leak into training data which gives inflated scores.
- Relying on BLEU alone for morphologically rich languages.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice reports chrF and COMET on a held-out test set and FLORES-200 for general quality. It is backed by human evaluation for anything published. Glossaries and do-not-translate lists are maintained alongside the model.

### 10.2 Optimization techniques

Use back-translation to add data. Fine-tune with a low learning rate to avoid forgetting. Use LoRA when fine-tuning large multilingual LLMs.

### 10.3 Performance recommendations

Test on your real content types: short UI strings and long paragraphs and code-mixed user messages and text with numbers and names. Each of these fails in different ways.

---

## 11. Real Company Usage

### 11.1 Google

Google moved Google Translate to neural machine translation (GNMT) in 2016. The Transformer architecture itself was introduced by Google researchers in 2017 with translation as its main benchmark.

### 11.2 AI4Bharat

AI4Bharat at IIT Madras released the Samanantar parallel corpus and the IndicTrans2 models. IndicTrans2 covers all 22 scheduled Indian languages and is used as a base for fine-tuning.

### 11.3 Meta

Meta released NLLB-200 in 2022. It is a model family translating between 200 languages including many low-resource ones and comes with the FLORES-200 evaluation set.

### 11.4 Helsinki-NLP

The University of Helsinki's OPUS-MT project publishes over a thousand MarianMT models trained on OPUS data. These are small enough to fine-tune on one GPU.

### 11.5 Amazon

Amazon Translate offers Active Custom Translation where you supply your own parallel data to adapt translations to your domain without training a model yourself.

### 11.6 Microsoft

Microsoft Translator's Custom Translator lets organisations upload parallel documents and build a custom translation model for their terminology.

### 11.7 Production architecture

A typical pipeline is: sentence splitting then glossary protection then the fine-tuned model with explicit target language then automatic checks then human post-editing for important content then feeding corrections back into training data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small domain translator for railway announcements from English to Hindi or to Hinglish. Collect 50 pairs and train a model and measure it with chrF.

### 12.2 Step-by-step implementation

1. Collect and clean 50 pairs with the cleaning function from the beginner example and keep 10 aside for testing.
2. Fine-tune GPT-2 for Hinglish as in section 7. Or fine-tune NLLB or a MarianMT model if you have a GPU.
3. Score test outputs with the chrF function from the intermediate example.
4. Ask a Hindi speaker to mark each test output as correct or minor error or wrong meaning and compare that with chrF.

### 12.3 Production-ready approach

A production version starts from IndicTrans2 or NLLB. It uses cleaned in-domain data plus back-translated data and checks glossary terms. It reports chrF and COMET and has bilingual reviewers in the loop.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are output in the wrong language or script because the target language code was missing. Others are numbers or names that change during translation and very long inputs that get truncated so the end of a paragraph is silently dropped.

### 13.2 Debugging techniques

Check the output language automatically with a language ID model. Compare numbers between source and output. Look at the worst chrF sentences in the test set and check whether similar pairs in training were misaligned.

### 13.3 Monitoring

Monitor how much post-editors change machine output. This is often measured with an edit distance score such as TER and is a direct signal of quality in production.

### 13.4 Logging

Log the model version and the language pair and the glossary version with each translation. Then a bad output can be traced and fixed.

### 13.5 Security

Legal and medical text sent for translation may contain personal data. Keep it inside approved infrastructure and scrub it from training corpora.

### 13.6 Cost optimization

Fine-tune a small dedicated model for high volume pairs. Cache repeated strings such as UI labels and batch sentences during inference.

---

## 14. Summary

### 14.1 Key takeaways

- Translation fine-tuning adapts a pretrained translation model to a domain using clean parallel data.
- Multilingual models need an explicit target language code or instruction.
- chrF and COMET plus human review give a truer picture than BLEU alone.

### 14.2 Important points to remember

- Clean parallel data before training and keep test data separate.
- Protect glossary terms and check numbers and names.
- For Indian languages start from IndicTrans2 or NLLB rather than a general English model.
- The next lesson covers classification fine-tuning.

### 14.3 Quick revision

Translation fine-tuning trains a pretrained model on clean in-domain parallel data with sequence-to-sequence loss and explicit language codes. It is evaluated with chrF and COMET and human review. The next lesson covers classification fine-tuning.

