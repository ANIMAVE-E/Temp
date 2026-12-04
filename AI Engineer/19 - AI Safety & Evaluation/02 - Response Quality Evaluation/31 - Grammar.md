# Grammar

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/grammar

Fluency in the previous lesson asked whether a response reads smoothly. This lesson covers Grammar. It checks the response against the rules of the language such as agreement tense articles and word forms. Many of these errors can be caught by tools so grammar is the most automatable part of the fluency family.

![A sentence checked against the actual rules of grammar grammar evaluation catching a genuine error in structure agreement or usage writing that is objectively correct not just subjectively smooth](../images/grammar/1785956926302-241657779.png)

*This is exactly what grammar evaluation checks: objective well-defined correctness distinct from a purely subjective sense of smoothness.*

---

## 1. Introduction

### 1.1 What is it?

Grammar evaluation checks whether a response follows the rules of its language. Typical checks are subject verb agreement ("they are" not "they is") tense consistency articles ("an order" not "a order") number agreement ("1 message" not "1 messages") prepositions word forms and punctuation that changes meaning.

The result is usually reported as a count of errors or as errors per 100 words together with the exact spans that broke a rule. For Hindi and other Indian languages the same idea covers gender and number agreement such as "ladki gayi" rather than "ladki gaya".

### 1.2 Why does it exist?

Fluency is a holistic judgement of flow. Grammar is narrower and more rule based. A sentence can sound smooth to a quick reader and still contain an agreement error. A grammar check catches those concrete errors and points to the exact span so they can be fixed.

Large modern models rarely make grammar mistakes in plain English prose. Grammar errors in production usually come from elsewhere: template code that fills numbers and names into fixed text small or quantized models output in less resourced languages and post processing that cuts or joins strings. A grammar check catches all of these at the end of the pipeline.

### 1.3 Why should you learn it?

Grammar is the first of the three focused parts of Fluency. Readability and Naturalness come next. Grammar is the cheapest of the three to automate so it is usually the first writing quality check a team adds.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A business proposal with a genuine grammatical error like a subject-verb mismatch undermines its credibility even if the overall tone reads smoothly otherwise. Grammar checking catches a model's answer for that same kind of objective well-defined mistake.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An app generated push notifications by putting model output into a fixed template. Users saw lines like "You have 1 new messages" and "Your 2 order has shipped". The model text was fine. The template code that joined numbers and nouns was not. A grammar check on the final rendered text found the error pattern in an afternoon.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Fluency is a holistic judgement and can miss a single wrong verb form inside a smooth paragraph. Grammar is needed to catch concrete rule violations and point to the exact span. It still is not fully objective because style guides disagree on some rules such as the Oxford comma or starting a sentence with "and".

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Subject verb agreement | Subject and verb must match in number: "the results are" not "the results is" |
| Number agreement | Counts and nouns must match: "1 file" and "3 files" |
| Article usage | "a" before a consonant sound and "an" before a vowel sound such as "an hour" and "a university" |
| Grammatical error correction (GEC) | The task of detecting and fixing grammar errors automatically |
| Error rate | Number of flagged errors per 100 words so long and short texts can be compared |
| False positive | A correct construction wrongly flagged as an error |

### 3.2 Fundamental principles

Fluency is a judgement of how text flows. Grammar is a check against rules. Most rules are clear but some depend on the style guide you follow. Indian English and US English also differ in a few places such as "I have done it yesterday" being common in speech but marked as wrong in formal writing.

So decide which variety and style guide your product follows. Then configure your checker for it. LanguageTool for example has separate codes such as en-GB and en-US. Indian content usually follows British spelling so en-GB is a sensible default.

![Fluency covered in the previous lesson being a subjective sense of natural smooth reading compared with Grammar being an objective check against actual well-defined grammatical rules](../images/grammar/1785956928362-420365213.png)

*This comparison shows exactly why grammar provides an objective check that a purely subjective fluency judgment cannot fully replace.*

### 3.3 Important components

- The final rendered text exactly as the user will see it including filled templates.
- A rule set or checker configured for the right language variety.
- A list of flagged spans with the rule broken and a suggested fix.
- An error rate per 100 words that can be tracked over time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model produces a response with its own sentence structure.
> - The text is checked against actual rules of grammar agreement and usage.
> - Any genuine grammatical error is identified directly.
> - A grammar score reflects how well the response follows objective well-defined rules.

### 4.2 Internal processing

Grammar checkers work in one of three ways. Rule based tools such as LanguageTool match thousands of hand written patterns over tagged words. Neural grammatical error correction models rewrite the sentence and the differences are treated as errors. LLM judges are asked to list grammar errors with the exact span. Rule based tools are fast and explainable. Neural and LLM approaches catch more varied errors but cost more and can rewrite text that was already correct.

![A model producing a response with its own sentence structure the text checked against actual rules of grammar agreement and usage any genuine grammatical error identified directly a grammar score reflecting how well the response follows objective well-defined rules](../images/grammar/1785956930143-142976457.png)

*This flow is exactly the practical process behind checking a response against actual objective grammatical rules.*

### 4.3 Data flow

The final rendered response goes to the checker with its language code. The checker returns matches with an offset a length a message a rule id and suggested replacements. Your code turns matches into flagged spans and an error rate. Known false positive rules are filtered out. The result is stored with the response id and model and prompt versions so you can track error rate per release.

![Why grammar matters as an objective checkable standard including a genuine grammatical error undermining trust even in an otherwise fluent answer being able to be checked automatically and objectively unlike a purely subjective fluency judgment and being especially important for professional or formal communication contexts](../images/grammar/1785956931797-286915544.png)

*Recognizing these benefits together is exactly why grammar checking provides an objective complement to subjective fluency.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A response generated for a professional or formal context has its text checked against well-defined grammatical rules automatically. A genuine grammatical error is flagged at the exact point it occurs producing a score reflecting whether the response meets an objective professional standard.

![A response generated for a professional or formal context the text checked against well-defined grammatical rules automatically a genuine grammatical error flagged at the exact point it occurs a grammar score reflecting whether the response meets an objective professional standard](../images/grammar/1785956933529-383171208.png)

*This end-to-end view is exactly how grammar checking confirms whether a response meets an objective professional standard.*

### 5.2 Component interaction

- The next lesson covers Readability checking how easy a response actually is to read and understand.
- This is one of three specific pieces of Fluency covered in the previous lesson.
- It also connects to Naturalness covered later that checks something more subjective than grammar's objective rules.

### 5.3 Scalability considerations

Rule based checkers are cheap and fast and can run on every response. LanguageTool can be self hosted as a server so text never leaves your network and there are no rate limits. Reserve LLM based grammar judging for samples or for languages where rule based tools are weak.

### 5.4 Where it fits in production

Grammar checks matter most for formal or published content: emails notifications product descriptions reports and anything legal or financial. Run them on the final text after templates and post processing because that is where many errors are created.

---

## 6. Examples

### 6.1 Beginner example

A few regular expressions can already catch some common errors. This is only a teaching example but it shows how rule based checking works and where it fails.

```python
import re

RULES = [
    (r"\b(they|we|you) (is|was)\b", "Subject-verb agreement: use 'are' or 'were' after they/we/you"),
    (r"\b(he|she|it) (are|were)\b", "Subject-verb agreement: use 'is' or 'was' after he/she/it"),
    (r"\b1 (?:\w+ )?(\w+s)\b", "Number agreement: a count of 1 needs a singular noun"),
    (r"\ba ([aeiou]\w*)", "Article: use 'an' before a vowel sound"),
]

def check_basic_grammar(text):
    errors = []
    for pattern, message in RULES:
        for m in re.finditer(pattern, text, re.IGNORECASE):
            errors.append(f"{m.group(0)!r}: {message}")
    return errors

reply = "They is going to the store and he are already there. You have 1 new messages and a order to review. Here is a useful tip."
for error in check_basic_grammar(reply):
    print(error)
```

Four real errors are caught. The last match "a useful" is a false positive. "useful" starts with a vowel letter but a consonant sound so "a useful tip" is correct. Real rule based tools handle such cases with large curated rule sets and exception lists.

### 6.2 Intermediate example

Many grammar errors in AI products come from code not the model. The fix for the notification bug from section 2.2 is to choose the word form in code instead of hard coding a plural.

```python
def pluralise(count, singular, plural):
    return singular if count == 1 else plural

def notification(count):
    return f"You have {count} new {pluralise(count, 'message', 'messages')}."

for n in [0, 1, 5]:
    print(notification(n))
```

After a fix like this run the grammar checker across thousands of generated outputs and group matches by rule id. A rule that fires far more often than others usually points to one root cause such as a template or a prompt instruction.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce team generates product descriptions with an LLM and fills prices and sizes from a catalogue. A nightly job runs a self hosted LanguageTool server on a sample of descriptions. Most rules fire rarely. One agreement rule fires on 4 percent of items. All of them come from the size field being inserted as "1 pieces". One template fix removes the whole group.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version calls the LanguageTool HTTP API which returns real grammar matches with suggestions. The public endpoint has rate limits so production teams usually self host the same server.

```python
import requests

LT_URL = "https://api.languagetool.org/v2/check"

def check_grammar(text, language="en-GB"):
    response = requests.post(LT_URL, data={"text": text, "language": language}, timeout=10)
    response.raise_for_status()
    issues = []
    for match in response.json()["matches"]:
        bad = text[match["offset"]: match["offset"] + match["length"]]
        fixes = [r["value"] for r in match["replacements"][:3]]
        issues.append({"text": bad, "message": match["message"], "rule": match["rule"]["id"], "suggestions": fixes})
    return issues

def errors_per_100_words(text, issues):
    words = max(len(text.split()), 1)
    return round(len(issues) / words * 100, 1)

if __name__ == "__main__":
    reply = "They is going to the store and he are already there."
    found = check_grammar(reply)
    for issue in found:
        print(issue["text"], "->", issue["suggestions"], "|", issue["message"])
    print("Errors per 100 words:", errors_per_100_words(reply, found))
```

For the example sentence LanguageTool flags the verb "is" after "They" and the verb "are" after "he" and suggests "are" and "is" as the first fixes. With two errors in eleven words the error rate is 18.2 per 100 words.

### 7.2 Code explanation

- check_grammar sends the text and a language code such as en-GB to LanguageTool and reads the matches list from the JSON reply.
- Each match has an offset and length which point to the exact wrong span plus a message a rule id and suggested replacements.
- errors_per_100_words normalises the count so a long answer is not punished just for being long.
- raise_for_status and a timeout stop a slow or failed request from hanging your evaluation job.

### 7.3 Best coding practices

- Use a maintained checker such as LanguageTool instead of your own regex list in production.
- Check the final rendered text not the raw model output.
- Keep a list of rule ids that cause false positives in your domain and filter them out.
- Track grammar separately from fluency so you know which one moved.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LanguageTool is an open source rule based checker for many languages. It runs as a server and has a Python wrapper called language_tool_python.
- Neural grammatical error correction models are available on Hugging Face for English and some other languages.
- LLM judges from earlier lessons can list grammar errors when given a strict output format.

### 8.2 Frameworks

Content pipelines usually add grammar as one step after generation and before publishing. Evaluation frameworks such as DeepEval or promptfoo can call a custom grammar check as one assertion in a test suite.

### 8.3 Tools

Commercial writing assistants such as Grammarly help human editors. Human proofreading is still worth it for high visibility content such as a legal notice or a launch email.

### 8.4 When to use each

Use a rule based checker on every response. Use an LLM judge for languages where rule tools are weak or to explain errors in more detail. Use human proofreading for a small number of high stakes texts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A genuine grammatical error undermines trust even in an otherwise fluent answer.
- It can be checked automatically and objectively unlike a purely subjective fluency judgment.

### 9.2 Drawbacks

- Checkers produce false positives on valid but unusual constructions names and code mixed text such as Hinglish.
- Rules vary by style guide and language variety.
- Grammatically correct text can still be awkward unclear or robotic which is why Fluency Readability and Naturalness are separate checks.

### 9.3 Trade-offs

A strict checker catches more real errors but annoys reviewers with false positives. A loose one is quiet but misses errors. Tune the rule list on a sample of your own content.

### 9.4 Common mistakes

- Assuming grammatically correct text must also be fluent or natural sounding.
- Relying entirely on an automated grammar checker without any human review for high-visibility content.

---

## 10. Best Practices

### 10.1 Industry standards

Teams usually run an automated checker on generated content and reserve human proofreading for important published material. Research on grammatical error correction uses shared benchmarks such as CoNLL 2014 and BEA 2019.

### 10.2 Optimization techniques

Self host the checker to remove rate limits and network delay. Batch requests and cache results for repeated texts such as fixed templates.

### 10.3 Performance recommendations

Combine grammar with fluency and readability for a full picture of writing quality. Report error rate per language and per output type such as emails versus chat replies.

---

## 11. Real Company Usage

### 11.1 LanguageTool

LanguageTool is an open source grammar and style checker that supports more than 20 languages. Its server can be self hosted and is widely used inside editors and content pipelines.

### 11.2 Grammarly

Grammarly is a commercial writing assistant used by millions of people. Its product combines rule based checks with machine learning models for grammatical error correction.

### 11.3 Shared research benchmarks

The CoNLL 2014 and BEA 2019 shared tasks gave the research community common datasets for grammatical error correction. Results on them are still used to compare GEC systems.

### 11.4 Production architecture

A typical architecture runs a self hosted checker on every final rendered response. It filters known false positive rules and stores flagged spans with model and prompt versions. Human review is reserved for high visibility content and for a weekly sample.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a grammar report for generated order notifications and product descriptions.

### 12.2 Step-by-step implementation

1. Collect 200 final rendered outputs from your system.
2. Run check_grammar from section 7.1 on each one.
3. Group matches by rule id and count them.
4. Read 10 examples from the top three rules and mark each as a real error or a false positive.
5. Fix the root cause of the biggest real group and re run to confirm the rate drops.

### 12.3 Production-ready approach

A production version self hosts the checker runs it on all final outputs filters false positive rules and alerts when the error rate per 100 words rises after a release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include template plurals like "1 items" missing articles when names are inserted and sentences cut in half by a token limit. In the checker itself a wrong language code such as en-US for Indian content causes needless spelling flags.

### 13.2 Debugging techniques

When a flag looks wrong read the rule id and message. If the rule keeps misfiring on valid domain text add it to the ignore list. If a real error repeats trace it back to the template or prompt that produced it.

### 13.3 Monitoring

Track error rate per 100 words per release and per output type. A jump right after a deploy usually points to a template or post processing change.

### 13.4 Logging

Log the flagged span rule id suggestion and response id. Mask personal data if you send text to an external checking service.

### 13.5 Security

Sending user facing text to a public grammar API sends that data outside your network. Responses can contain names phone numbers or addresses. Self host the checker or mask personal data first to stay within privacy rules such as India's DPDP Act.

### 13.6 Cost optimization

Rule based checking costs very little per response compared with an LLM judge. Self hosting removes per request fees. Cache results for repeated template text.

---

## 14. Summary

### 14.1 Key takeaways

- Grammar checks a response against the rules of its language such as agreement tense and articles.
- It is the most automatable part of the fluency family.
- Many grammar errors in AI products come from templates and post processing not the model.

### 14.2 Important points to remember

- Check the final rendered text with the right language variety.
- Filter false positives using your own data.
- Correct grammar does not guarantee fluent readable or natural text.
- The next lesson covers Readability which checks how easy a response is to read and understand.

### 14.3 Quick revision

Grammar checks rule violations such as agreement and articles and reports flagged spans and an error rate. Use a maintained checker on the final text and filter false positives. The next lesson covers Readability.

