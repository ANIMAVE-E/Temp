# Generator and Critic Pattern

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-generator-and-critic-pattern

Anyone who has written something important knows the value of a second pair of eyes. You read your own work and see what you meant to write. Someone else reads it and sees what is actually there. Models behave the same way. A model asked to grade its own output usually gives itself a good score. The Generator and Critic pattern splits the work into two roles. One writes and a separate one judges.

![A product spec goes to the generator which writes a listing. The critic checks the listing against rules and facts. If it passes the listing is published. If not the issues go back to the generator for a new draft](../images/aad-generator-and-critic-pattern/overview.png)

*One role writes and another role judges. Issues flow back until the critic is satisfied.*

This lesson explains why a separate critic catches what self review misses and how to design one well. You will see what each role should see and how the critic reports its verdict. You will also build a listing agent in Python where the critic checks facts against a spec sheet.

---

## 1. Understanding the Pattern

The pattern needs only two roles. What makes it work is how separate those roles really are.

- **Generator:** The role that writes the output. It is told how to write well and is given the facts it needs.
- **Critic:** The role that judges the output. It has its own instructions and its own copy of the facts and rules.
- **Ground truth:** The trusted source the critic checks against. It could be a spec sheet or a price list or a policy.
- **Verdict:** The critic's decision. Pass or fail along with a list of issues.
- **Issue:** One specific problem that quotes the words at fault and says what the truth is.
- **Round limit:** The most write and judge cycles before a person decides.

> 💡 **Think of It Like This**
> 
> Think of a reporter at a newspaper in Meerut filing a story about a cricket tournament. The reporter writes quickly from notes taken at the ground. The desk editor then reads the story with the scorecard open next to it.
> 
> The editor catches that a player's score is wrong and that one line praises a team in a way the paper does not allow. The reporter fixes both. The reporter never approves their own story.
> 
> **So the reporter is the generator and the desk editor is the critic. The scorecard is the ground truth. The paper's style rules are the policy the critic enforces.**

---

## 2. A Real Story: Listings the Marketplace Rejected

Meerut makes a large share of India's cricket bats. Many family workshops there now sell straight to buyers through online marketplaces.

### 2.1 The Setup

Arjun Kohli's family has made bats in Meerut for three generations. They sell about sixty models online. Arjun built an agent that writes each listing from the workshop's spec sheet. The agent also scored each listing out of ten before it went live.

### 2.2 What Went Wrong

The agent scored almost every listing 8 or 9. The marketplace rejected 14 of the 60. Some used banned claims such as best bat in India and unbreakable. One listing called a Kashmir willow bat English willow. English willow costs much more so that listing drew a warning for misleading buyers. Another said 1.1 kg for a bat that weighs 1.18 kg and a buyer returned it.

### 2.3 A Separate Critic

Arjun kept the writer as it was and added a critic with its own instructions. The critic gets the draft and the spec sheet and the marketplace rules. It never sees how the writer reasoned. It returns pass or fail with each issue spelled out.

![Comparison of a writer that graded its own listings and missed wrong willow types and banned claims against a separate critic that checks every claim against the spec sheet and the marketplace rules](../images/aad-generator-and-critic-pattern/listing-compare.png)

*The writer stayed the same. It simply stopped being the only judge of its own work.*

> 💡 **Step by Step**
> 
> - The generator writes a listing for bat MB-101 from the spec sheet.
> - The critic finds four issues. Two banned claims and the wrong willow type and a weight of 1100 g against 1180 g in the spec.
> - The issues go back to the generator. Its second draft fixes all four but adds the claim No.1 choice of club players.
> - The critic fails it again for that one claim.
> - The third draft passes and goes live.
> - Bat MB-205 passes on the first attempt. Bat MB-310 fails once for the word unbreakable and then passes.

---

## 3. Why a Separate Critic Works

The critic could even be the same model. What matters is that it works as a different role with different inputs.

| Point | Self Review | Separate Critic |
|---|---|---|
| Instructions | Write well and then check yourself | Only find problems. Never rewrite |
| What it reads | Its own reasoning and the draft | The draft and the ground truth and the rules |
| Bias | Tends to approve what it just wrote | Has nothing invested in the draft |
| Facts it checks against | Its memory of the spec | The spec sheet itself |
| Model choice | Must be the same model | Can be a different or stronger model |

Keeping the writer's reasoning away from the critic matters more than it seems. A critic that reads a confident explanation tends to accept it. A critic that sees only the draft and the facts judges what is on the page.

> **Golden Rule**
> 
> Give the critic the draft and the ground truth. Never give it the generator's reasoning.

---

## 4. Designing the Critic

A good critic is strict about facts and rules and clear about what to fix. Its inputs decide most of its quality.

![The spec sheet and the style guide go to the generator. Only the draft goes from the generator to the critic. The critic also gets the spec sheet and the marketplace policy. It sends a verdict and issues back to the generator](../images/aad-generator-and-critic-pattern/who-sees-what.png)

*Both roles share the facts. Only the critic holds the policy and only the draft crosses between them.*

- **Return a structured verdict:** Pass or fail plus a list of issues in a fixed format so code can act on it.
- **Quote the words at fault:** An issue like *says English willow but the spec says Kashmir* is easy to fix. An issue like *willow type is wrong* leaves the writer guessing.
- **Judge and never rewrite:** If the critic writes the fix itself nobody checks that fix. Keep the writing with the generator.
- **Use code inside the critic:** Weights and banned words are checked exactly by code. The model part handles judgement such as misleading tone.
- **Test the critic on known cases:** Run it on listings you know are good and bad before trusting it.

Here is the verdict in a fixed shape for the first MB-101 draft. It is exactly what the critic function in section 6 returns.

```json
{
  "verdict": "fail",
  "issues": [
    "banned claim \"best\"",
    "banned claim \"in india\"",
    "says English willow but the spec says Kashmir",
    "weight 1100 g but the spec says 1180 g"
  ]
}
```

---

## 5. When the Critic Is Wrong

A critic is also a model and it makes mistakes too. Plan for that from the start.

- **Too strict:** It rejects good drafts and the loop burns rounds. Watch for listings that fail many rounds with different issues each time.
- **Too lenient:** It passes drafts the marketplace later rejects. Every outside rejection is a case the critic missed.
- **Endless arguments:** The generator fixes one thing and breaks another. A round limit ends this and a person decides.
- **Drift over time:** Rules change. Review a sample of critic decisions each week and update its policy.

Track two numbers for the critic. How often the drafts it passed were later rejected by the receiver. How often a person overruled its fails. Both should stay low.

> **Golden Rule**
> 
> Measure the critic like any other part of the system. A critic nobody checks slowly stops protecting anyone.

---

## 6. Build Generator and Critic in Python

This example lists three bats. A scripted generator writes drafts in turn. The critic is real code that checks banned claims and willow type and weight against the spec.

### 6.1 The Full Code

```python
import re

SPECS = {
    "MB-101": {"willow": "Kashmir", "weight_g": 1180},
    "MB-205": {"willow": "English", "weight_g": 1160},
    "MB-310": {"willow": "Poplar", "weight_g": 950},
}

DRAFTS = {
    "MB-101": [
        "Best Cricket Bat in India. Premium English Willow Bat 1.1 kg with short handle",
        "No.1 choice of club players. Kashmir Willow Cricket Bat Grade A 1.18 kg short handle",
        "Kashmir Willow Cricket Bat Grade A 1.18 kg short handle for club cricket",
    ],
    "MB-205": [
        "English Willow Grade 2 Cricket Bat 1160 g short handle with toe guard",
    ],
    "MB-310": [
        "Poplar Tennis Ball Bat 950 g light pickup and 100 percent unbreakable",
        "Poplar Tennis Ball Bat 950 g light pickup for street and box cricket",
    ],
}

BANNED = ["best", "no.1", "unbreakable", "guaranteed", "in india"]
WILLOWS = ["Kashmir", "English", "Poplar"]


def generator(sku, feedback):
    return DRAFTS[sku][len(feedback)]


def generator_self_review(sku, draft):
    return {"MB-101": 9, "MB-205": 9, "MB-310": 8}[sku]


def weight_in_grams(text):
    m = re.search(r"(\d+(?:\.\d+)?)\s*(kg|g)\b", text)
    if not m:
        return None
    value = float(m.group(1))
    return round(value * 1000) if m.group(2) == "kg" else round(value)


def critic(sku, draft):
    spec = SPECS[sku]
    low = draft.lower()
    issues = [f'banned claim "{w}"' for w in BANNED if re.search(rf"(?<!\w){re.escape(w)}(?!\w)", low)]
    named = [w for w in WILLOWS if w.lower() in low]
    if named != [spec["willow"]]:
        issues.append(f"says {' and '.join(named) or 'no'} willow but the spec says {spec['willow']}")
    grams = weight_in_grams(draft)
    if grams is None or abs(grams - spec["weight_g"]) > 10:
        issues.append(f"weight {grams} g but the spec says {spec['weight_g']} g")
    return {"verdict": "fail" if issues else "pass", "issues": issues}


def list_product(sku, max_rounds=3):
    feedback = []
    for round_no in range(1, max_rounds + 1):
        draft = generator(sku, feedback)
        result = critic(sku, draft)
        if result["verdict"] == "pass":
            print(f"  {sku} round {round_no} PASS  {draft}")
            return round_no, True
        print(f"  {sku} round {round_no} FAIL  {'; '.join(result['issues'])}")
        feedback.append(result["issues"])
    print(f"  {sku} sent to Arjun after {max_rounds} rounds")
    return max_rounds, False


print("Writer grades its own first drafts")
approved = 0
for sku in SPECS:
    score = generator_self_review(sku, DRAFTS[sku][0])
    approved += score >= 7
    print(f"  {sku} scored {score}/10")
print(f"  Writer approved {approved} of {len(SPECS)}\n")

print("Separate critic with the spec sheet and the marketplace rules")
first_time = sum(critic(sku, DRAFTS[sku][0])["verdict"] == "pass" for sku in SPECS)
results = [list_product(sku) for sku in SPECS]
calls = sum(r for r, _ in results)
passed = sum(ok for _, ok in results)
print(f"\nCritic passed {first_time} of {len(SPECS)} first drafts. {passed} of {len(SPECS)} passed after {calls} critic calls")
```

### 6.2 What You Will See

Save the file as `bat_listings.py` and run `python bat_listings.py`.

```text
Writer grades its own first drafts
  MB-101 scored 9/10
  MB-205 scored 9/10
  MB-310 scored 8/10
  Writer approved 3 of 3

Separate critic with the spec sheet and the marketplace rules
  MB-101 round 1 FAIL  banned claim "best"; banned claim "in india"; says English willow but the spec says Kashmir; weight 1100 g but the spec says 1180 g
  MB-101 round 2 FAIL  banned claim "no.1"
  MB-101 round 3 PASS  Kashmir Willow Cricket Bat Grade A 1.18 kg short handle for club cricket
  MB-205 round 1 PASS  English Willow Grade 2 Cricket Bat 1160 g short handle with toe guard
  MB-310 round 1 FAIL  banned claim "unbreakable"
  MB-310 round 2 PASS  Poplar Tennis Ball Bat 950 g light pickup for street and box cricket

Critic passed 1 of 3 first drafts. 3 of 3 passed after 6 critic calls
```

### 6.3 How the Code Works

1. **SPECS.** The ground truth for each bat. The willow type and the weight in grams.
2. **generator.** Returns the next scripted draft based on how many rounds of feedback it has had.
3. **generator_self_review.** Shows the writer grading itself. Every draft scores 8 or 9.
4. **critic.** Checks banned words and compares the willow type and the weight with the spec. It returns a verdict and a list of issues.
5. **list_product.** Runs write and judge rounds until the critic passes the draft or three rounds are used.

### 6.4 Try These Changes Yourself

1. Remove `no.1` from `BANNED` and see MB-101 pass in round two.
2. Change the spec weight of MB-205 to 1200 and watch its first draft fail.
3. Set `max_rounds` to 2 and see MB-101 go to Arjun.

---

## 7. Common Mistakes

Most failures of this pattern come from roles that are not truly separate.

### 7.1 Mistakes Teams Make

- Giving the critic the generator's reasoning so it gets talked into passing.
- Letting the critic rewrite the draft so nobody checks its changes.
- Giving the critic no ground truth so it checks facts from memory.
- Returning free text verdicts that code cannot act on.
- Running with no round limit when the two roles keep disagreeing.
- Never measuring how often the critic is wrong.

> **Golden Rule**
> 
> The critic must never be the writer in disguise. Separate instructions and separate inputs and a separate verdict.

---

## 8. Interview Questions

These questions test whether you understand what makes the critic independent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the Generator and Critic pattern? | One role writes the output and a separate role judges it and sends back issues. |
| How is it different from reflection? | Reflection reviews its own work. Here a separate role with its own inputs judges. |
| What should the critic see? | The draft and the ground truth and the rules. Not the writer's reasoning. |
| Should the critic fix the draft? | No. It judges and the generator writes so every change gets checked. |
| How do you know the critic is good? | Test it on known cases and track rejections it missed and fails people overruled. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Split writing and judging into two roles with separate instructions.
- The critic checks against ground truth such as a spec sheet.
- Keep the writer's thinking away from the critic.
- Return a structured verdict that quotes the words at fault.
- Set a round limit and measure the critic's mistakes.

### 9.2 What Comes Next

A pass or fail verdict tells the writer when to stop. Some tasks need a score that keeps improving instead. The next lesson **Evaluator-Optimizer Pattern** covers that loop.

