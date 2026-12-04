# Input Validation

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-input-validation

Users type in their own way. They use local digits and paste text copied from chat apps that carries invisible characters. Some paste whole documents when one number was needed. Others send nothing at all or send hundreds of messages a minute. **Input validation** for an agent checks and cleans what users send before the model or tools act on it. It limits how often each user can send and turns text into one standard form. It refuses empty or oversized messages and pulls out key fields. Those fields are checked against records and the agent asks again when a value cannot be right.

![A rate limit comes first. The text is normalised. Size and empty checks follow. Key fields are pulled out and checked against records. Then the agent proceeds or asks again](../images/aad-input-validation/overview.png)

*Clean and check before the agent acts.*

This lesson covers the checks to run on user input and why normalising comes first. It also covers asking again instead of guessing. A Python example then validates messages to a land records helpdesk.

---

## 1. Understanding Input Validation

These words describe checking what users send.

- **Input validation:** Checking a user's message before the agent acts on it.
- **Normalisation:** Turning text into one standard form so equal values look equal.
- **Invisible character:** A mark such as a zero width space that takes no room on screen.
- **Length limit:** The most characters a message may have.
- **Rate limit:** The most messages a user may send in a period.
- **Field extraction:** Pulling named values such as a plot number out of free text.

> 💡 **Think of It Like This**
> 
> Think of the enquiry window at a land records office in Raiganj. The clerk reads plot numbers written in Bengali or English digits and treats them the same. He ignores stray marks on the slip. If someone hands over a thick bundle he asks for the plot number only.
> 
> If a number cannot exist in his block he asks the person to check it. He serves one person at a time so nobody can hold the window for an hour.
> 
> **Treating both digit styles alike is normalisation and ignoring stray marks removes invisible characters. Asking for the plot number only is the length limit. Serving one at a time is the rate limit.**

---

## 2. A Real Story: Record Not Found

Raiganj in Uttar Dinajpur district of West Bengal is known for its bird sanctuary. Families there often need copies of land records for loans and sales.

### 2.1 The Setup

The block land office near Raiganj launched a helpdesk agent for land record questions. Officer Mrinal Roychowdhury wanted fewer people waiting outside the office. Developer Shreya Basak passed each user message straight to the model and its record lookup tool.

### 2.2 What Went Wrong

Many people typed plot numbers in Bengali digits. The lookup tool expected English digits and replied record not found. Others copied numbers from chat apps that carried invisible characters. Those lookups failed too.

Hundreds of people believed their records were missing and travelled to the office. Some pasted whole deeds into the chat and made replies slow and costly. One night a bot sent thousands of messages and ran up a large bill.

![Plot numbers were typed in Bengali digits. Hidden characters came from copied text. Lookups said record not found. Hundreds travelled to the office](../images/aad-input-validation/digits.png)

*The records existed. The input did not match.*

### 2.3 Cleaning and Checking Input

Shreya added an input validation step.

> 💡 **Step by Step**
> 
> - Each user could send five messages a minute.
> - Text was put into a standard form and invisible characters were removed.
> - Bengali digits were turned into 0 to 9.
> - Empty messages and messages over 600 characters got a polite request.
> - Mouza and plot numbers were pulled out and checked against the block's list.
> - A number that could not exist led the agent to ask the user to check it.

---

## 3. Checks on User Input

Each check catches a different everyday problem.

| Check | Problem It Catches | Response |
|---|---|---|
| Rate limit | Bots and floods | Ask to wait a minute |
| Normalise | Local digits and odd characters | Clean silently |
| Empty | Blank or space only messages | Ask what they need |
| Length | Whole documents pasted | Ask for key details |
| Field format | Plot number with letters | Ask again with an example |
| Known values | A mouza outside the block | Ask the user to check |

> **Golden Rule**
> 
> Normalise text before any check or lookup. The same number in two scripts or with an invisible mark must not look like two different numbers.

---

## 4. Normalise Before You Check

Most failed lookups in the story came from text that looked right on screen.

![Raw text is put in standard Unicode form. Invisible marks are removed. Local digits become 0 to 9. Extra spaces are collapsed](../images/aad-input-validation/normalise.png)

*Make equal values look equal.*

- **Standard form:** Unicode NFKC folds compatibility forms such as full width digits and ligatures into one plain form. It does not merge lookalike letters from different scripts such as Cyrillic а and Latin a. Catching those needs a separate confusables check.
- **Invisible marks:** Remove zero width spaces and the byte order mark. Zero width joiners and non joiners are part of correct spelling in Bengali and Devanagari words. Strip them only from fields used for lookups such as numbers and never from the text you show back.
- **Local digits:** Bengali and Devanagari digits become 0 to 9 for lookups.
- **Spaces:** Trim the ends and collapse runs of spaces.
- **Keep the original:** Store what the user typed for the audit trail.

---

## 5. Ask Instead of Guessing

A wrong guess wastes a trip. A short question costs a few seconds.

- **Ask with a hint:** Mouza numbers in this block are three digits.
- **Confirm key values:** Repeat the extracted mouza and plot before a lookup that costs money.
- **Explain refusals:** Say why a message was refused and what to send instead.
- **Never say not found too soon:** First check that the input was clean and valid.

---

## 6. Validate User Input in Python

This example sends fourteen messages through an input validator. The same plot number arrives in English digits and in Bengali digits and with invisible characters. One message names a mouza outside the block and one is a general question. Another pastes a long deed and one is blank. A bot then sends seven messages in a few seconds.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Times are passed as numbers so the output stays the same.

```python
import re
import unicodedata

MAX_CHARS = 600
ZERO_WIDTH = dict.fromkeys(map(ord, "​‌‍⁠﻿"))
PLOT = re.compile(r"mouza\s*(\d{3})\D+plot\s*(\d{1,5})", re.I)
KNOWN_MOUZAS = {"112", "245", "318"}


def normalise(text):
    text = unicodedata.normalize("NFKC", text).translate(ZERO_WIDTH)
    text = "".join(str(unicodedata.digit(c)) if c.isdigit() and not c.isascii() else c for c in text)
    return re.sub(r"\s+", " ", text).strip()


class RateLimit:
    def __init__(self, per_minute=5):
        self.capacity, self.tokens, self.last = per_minute, {}, {}

    def allow(self, user, now):
        tokens = self.tokens.get(user, self.capacity)
        tokens = min(self.capacity, tokens + (now - self.last.get(user, now)) * self.capacity / 60)
        self.last[user] = now
        if tokens < 1:
            self.tokens[user] = tokens
            return False
        self.tokens[user] = tokens - 1
        return True


def validate(user, raw, now, limiter):
    if not limiter.allow(user, now):
        return "refused: too many messages so please wait a minute"
    text = normalise(raw)
    if not text:
        return "refused: empty message"
    if len(text) > MAX_CHARS:
        return f"refused: {len(text)} characters is over the {MAX_CHARS} limit so please send the key details only"
    m = PLOT.search(text)
    if not m:
        return f"ok as a question: '{text[:60]}'"
    mouza, plot = m.groups()
    if mouza not in KNOWN_MOUZAS:
        return f"asked again: mouza {mouza} is not in this block so please check the number"
    return f"ok: look up mouza {mouza} plot {plot}"


def main():
    limiter = RateLimit()
    messages = [
        ("u1", "Record for mouza 245 plot 1187", 0),
        ("u2", "Record for mouza ২৪৫ plot ১১৮৭ please", 1),
        ("u3", "Record for mouza 2​45 plot 11‍87", 2),
        ("u4", "Record for mouza 999 plot 12", 3),
        ("u5", "What documents do I need for mutation?", 4),
        ("u6", "Here is my whole deed " + "lorem ipsum dolor " * 60, 5),
        ("u7", "   ", 6),
    ] + [("bot", f"mouza 112 plot {n}", 10 + n * 0.5) for n in range(7)]
    for user, raw, now in messages:
        print(f"{user:<4} {validate(user, raw, now, limiter)}")


main()
```

### 6.2 What You Will See

Save the file as input_validation.py and run `python input_validation.py`.

```text
u1   ok: look up mouza 245 plot 1187
u2   ok: look up mouza 245 plot 1187
u3   ok: look up mouza 245 plot 1187
u4   asked again: mouza 999 is not in this block so please check the number
u5   ok as a question: 'What documents do I need for mutation?'
u6   refused: 1101 characters is over the 600 limit so please send the key details only
u7   refused: empty message
bot  ok: look up mouza 112 plot 0
bot  ok: look up mouza 112 plot 1
bot  ok: look up mouza 112 plot 2
bot  ok: look up mouza 112 plot 3
bot  ok: look up mouza 112 plot 4
bot  refused: too many messages so please wait a minute
bot  refused: too many messages so please wait a minute
```

### 6.3 How the Code Works

1. **normalise.** Applies NFKC and removes invisible characters and turns any digit into 0 to 9 and collapses spaces.
2. **RateLimit.** A token bucket that refills five messages a minute for each user.
3. **validate.** Checks the rate and the empty and length rules and then the plot pattern.
4. **KNOWN_MOUZAS.** The mouza numbers that exist in this block.
5. **main.** Runs the messages and prints each result.

Look at the first three lines. English digits and Bengali digits and copied text with hidden marks all became the same lookup of mouza 245 plot 1187. The unknown mouza got a question instead of not found. The pasted deed and the blank message were refused politely. The bot got five messages through and was then asked to wait.

### 6.4 Try These Changes Yourself

1. Send a plot number in Devanagari digits and check the result.
2. Raise the limit to ten messages a minute and run the bot again.
3. Add a confirmation step before the lookup runs.

---

## 7. Common Mistakes

These mistakes turn valid requests into failures.

### 7.1 Mistakes Teams Make

- Comparing text before normalising it.
- Ignoring local digit scripts.
- Leaving invisible characters in lookups.
- No limit on message length.
- No rate limit per user.
- Saying not found when the input was the problem.

> **Golden Rule**
> 
> Ask the user to check a value that cannot exist rather than reporting not found. A false not found sends people on wasted journeys.

---

## 8. Interview Questions

These questions check whether you can validate user input.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why normalise before checking? | So the same value in different forms matches. |
| What is an invisible character? | A mark such as a zero width space that shows nothing. |
| Why limit message length? | Long pastes slow replies and raise cost. |
| What does a rate limit stop? | Bots and floods of messages. |
| What should happen to an impossible value? | Ask the user to check it with a hint. |
| Should the original text be kept? | Yes for the audit trail. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Rate limit each user.
- Normalise text before any check.
- Refuse empty and oversized messages politely.
- Pull out fields and check them against records.
- Ask again instead of guessing.

### 9.2 What Comes Next

Checking what comes in is half the job. The next lesson **Output Validation** covers checking what the agent sends back.

