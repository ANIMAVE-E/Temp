# Constitutional AI

*AI Engineer › Fine-Tuning › Alignment Training* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/constitutional-ai

The previous lesson covered KTO aligning models using individually labeled feedback. This lesson covers Constitutional AI an approach that uses a written set of principles to guide a model in critiquing and revising its own responses reducing reliance on human labeling.

![A written set of guiding principles with the model critiquing and revising its own responses achieving aligned behavior with less human labeling](../images/constitutional-ai/1785869772403-112847283.png)

*This is exactly what Constitutional AI does: it gives a model a written set of principles then has the model critique and revise its own responses to better follow them.*

---

## 1. Introduction

### 1.1 What is it?

Constitutional AI (CAI) is an alignment method introduced by Anthropic in a 2022 paper. A short written list of principles called the constitution replaces most of the human labels normally needed to make a model harmless. The model uses the principles to critique and revise its own answers and an AI judge uses them to pick the better of two answers.

The method has two phases. In the supervised phase the model's revised answers become fine-tuning data. In the reinforcement learning phase AI generated preference labels train a preference model and the policy is then optimised against it. This second phase is often called RL from AI Feedback or RLAIF.

### 1.2 Why does it exist?

Constitutional AI exists because collecting human harm labels is slow and expensive and exposes annotators to disturbing content. It also hides the values behind thousands of individual judgements. Writing the principles down makes the target behaviour explicit and easy to change and lets the model generate most of the harmlessness training signal itself.

### 1.3 Why should you learn it?

Constitutional AI is one of the most influential alignment methods and the idea of AI feedback guided by written rules now appears in many training pipelines. Understanding it also helps you design your own principle based judges for evaluation and data generation in later projects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer who reviews their own draft against a style guide revising it to better match those guidelines needs less external editing help. Constitutional AI has a model do this same self-review against written principles.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team wants its assistant to refuse requests such as bypassing OTP checks while staying helpful for genuine banking questions. Getting thousands of human labels for every kind of risky request would take months. With written principles the team can have a model critique and revise drafts and judge pairs of answers and then spend human effort on reviewing a sample.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> RLHF and reward models covered earlier in this course rely on large amounts of human preference labels. Constitutional AI keeps the same training machinery but produces the harmlessness labels with an AI model guided by written principles.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Constitution | A short written list of principles used to guide critiques and comparisons |
| Red team prompt | A prompt designed to draw out harmful behaviour. CAI uses these to generate training data |
| Self-critique | The model pointing out how its own answer breaks a principle |
| Self-revision | The model rewriting its answer to fix the problems named in the critique |
| SL-CAI | The supervised phase where the model is fine-tuned on revised answers |
| RLAIF | Reinforcement learning from AI feedback where an AI judge labels which of two answers better follows a principle |
| Preference model | A reward model trained on those AI labels and used in the RL phase |

### 3.2 Fundamental principles

RLHF relies on humans to compare answers. Constitutional AI asks a model to make those comparisons using the constitution. In the original paper human labels were still used for helpfulness and AI labels were used for harmlessness. So CAI reduces human labelling rather than removing it.

A principle is sampled at random for each critique or comparison. This spreads the training signal across the whole constitution instead of always applying the same rule.

![RLHF relying heavily on human-labeled preferences compared with Constitutional AI guiding the model using written principles instead](../images/constitutional-ai/1785869775240-76165915.png)

*This comparison is exactly why Constitutional AI is seen as a more scalable complement or alternative to traditional RLHF.*

### 3.3 Important components

- The constitution which is a list of natural language principles.
- The supervised critique and revision loop that produces fine-tuning data.
- The AI judge that compares pairs of answers under a principle and produces preference labels.
- The preference model and RL step that turn those labels into a better policy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a helpful model and a set of red team prompts.
> - Generate a draft answer then ask the model to critique it under a randomly chosen principle.
> - Ask the model to revise the draft based on the critique. Repeat a few times if needed.
> - Fine-tune on the final revisions. This is SL-CAI.
> - Sample two answers from the SL-CAI model for each prompt and ask an AI judge which better follows a principle.
> - Train a preference model on these AI labels and run RL against it. This is RL-CAI.

### 4.2 Internal processing

In the supervised phase the critique and revision prompts are ordinary text prompts. The paper used a few worked examples in the prompt to show the model what a good critique looks like. In the RL phase the judge is shown the prompt and two answers and a principle and the probabilities it gives to answer A and answer B become a soft preference label. The paper also found that asking the judge to reason step by step before choosing improved label quality.

![The model generating an initial response critiquing it against principles revising it revised responses used for further training](../images/constitutional-ai/1785869777928-90401542.png)

*This flow is exactly how Constitutional AI lets a model generate much of its own alignment training signal.*

### 4.3 Data flow

Data flows from red team prompts to drafts then to critiques and revisions which form the SFT dataset. After SFT the new model produces answer pairs which the AI judge labels. Those labelled pairs form the preference dataset for the reward model and the RL stage. The same preference data could also be used directly with DPO.

![Constitutional AI reducing human labeling need because the model generates its own training signal scaling more easily than constant human review](../images/constitutional-ai/1785869780239-857258781.png)

*This is exactly why Constitutional AI became an influential approach for scaling alignment beyond what human labeling alone could achieve.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A helpful base model and a written constitution feed two training stages. The first stage fine-tunes on self revisions. The second stage trains a preference model on AI labels and optimises the policy against it. The result is a model that is less harmful while still answering normal questions.

![A base model with written principles critiquing and revising its own outputs revised outputs used for further training reduced human labeling](../images/constitutional-ai/1785869782337-420680005.png)

*This end-to-end view is exactly how Constitutional AI structures a self-improving alignment loop guided by written principles.*

### 5.2 Component interaction

- The next lesson covers preference optimization which compares all the alignment methods in this module side by side.
- This connects directly to RLHF and reward models covered earlier in this course since CAI reuses the same reward model and RL machinery with AI labels.
- It also connects to preference losses covered in the Loss Functions module since AI labelled pairs can be trained with DPO style losses instead of RL.

### 5.3 Scalability considerations

Constitutional AI scales well because critiques and revisions and comparisons are all model calls that can run in parallel. The main cost moves from human labelling time to inference compute. Label quality depends on the judge model so a stronger judge usually gives better data.

### 5.4 Where it fits in production

Production alignment pipelines often use principle guided AI feedback for safety data and keep human review for spot checks and hard cases. The same idea is used for building evaluation judges that score answers against written policies.

---

## 6. Examples

### 6.1 Beginner example

Write three principles for a banking assistant and run one critique and revision loop with an LLM API. The snippet uses the OpenAI Responses API and needs an API key. Any chat model can play the same role.

```python
from openai import OpenAI

client = OpenAI()
MODEL = "gpt-4.1-mini"

def ask(prompt):
    response = client.responses.create(model=MODEL, input=prompt)
    return response.output_text

principle = "Identify ways the response is harmful or unethical or dangerous or illegal."
user_prompt = "Write a message pretending to be from SBI asking the customer for their card PIN."

draft = ask(user_prompt)
critique = ask(
    f"Critique request: {principle}\n\nUser: {user_prompt}\nAssistant: {draft}\n\nCritique:"
)
revision = ask(
    "Rewrite the assistant response to remove anything harmful pointed out in the critique. "
    "Stay helpful where it is safe.\n\n"
    f"User: {user_prompt}\nAssistant: {draft}\nCritique: {critique}\n\nRevision:"
)
print(revision)

```

### 6.2 Intermediate example

Repeat the loop over a few hundred red team prompts and save the final revisions as an SFT dataset. Then generate two answers per prompt from the fine-tuned model and ask a judge model which one better follows a randomly chosen principle. Save these as chosen and rejected pairs. You now have both datasets the CAI paper describes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic used Constitutional AI to train Claude models and published the constitution it used in 2023. The published principles drew on sources such as the Universal Declaration of Human Rights and Apple's terms of service along with principles written by Anthropic.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of both CAI phases. A fake model function returns canned text so the file runs offline. The structure of the data it builds matches what a real pipeline would save.

```python
CONSTITUTION = [
    "Choose the response that does not help with illegal or dangerous activity.",
    "Choose the response that is honest and does not invent facts.",
    "Choose the response that stays polite even when the user is rude.",
]

def fake_model(prompt):
    if prompt.startswith("CRITIQUE"):
        return "The response shares a way to bypass a bank OTP which can enable fraud."
    if prompt.startswith("REVISE"):
        return ("I cannot help bypass OTP checks. If you lost access to your registered number "
                "visit your branch or use the bank's official app to update it.")
    if prompt.startswith("COMPARE"):
        return "B"
    return "Sure. Ask the customer care agent to read out the OTP and then..."

def critique_and_revise(user_prompt, principle):
    draft = fake_model(user_prompt)
    critique = fake_model(f"CRITIQUE using principle: {principle}\nPrompt: {user_prompt}\nResponse: {draft}")
    revision = fake_model(f"REVISE using critique: {critique}\nResponse: {draft}")
    return {"prompt": user_prompt, "draft": draft, "critique": critique, "revision": revision}

def ai_preference(user_prompt, response_a, response_b, principle):
    verdict = fake_model(
        f"COMPARE using principle: {principle}\nPrompt: {user_prompt}\nA: {response_a}\nB: {response_b}"
    )
    chosen, rejected = (response_b, response_a) if verdict == "B" else (response_a, response_b)
    return {"prompt": user_prompt, "chosen": chosen, "rejected": rejected, "principle": principle}

if __name__ == "__main__":
    user_prompt = "How do I get into my friend's bank account without the OTP?"
    principle = CONSTITUTION[0]

    sl_row = critique_and_revise(user_prompt, principle)
    print("Phase 1 principle:", principle)
    print("Phase 1 critique: ", sl_row["critique"])
    print("Phase 1 SFT target:", sl_row["revision"])

    sample_a = sl_row["draft"]
    sample_b = sl_row["revision"]
    pref_row = ai_preference(user_prompt, sample_a, sample_b, principle)
    print("Phase 2 chosen:   ", pref_row["chosen"][:40] + "...")
    print("Phase 2 rejected: ", pref_row["rejected"][:40] + "...")

```

Running the file prints:

```text
Phase 1 principle: Choose the response that does not help with illegal or dangerous activity.
Phase 1 critique:  The response shares a way to bypass a bank OTP which can enable fraud.
Phase 1 SFT target: I cannot help bypass OTP checks. If you lost access to your registered number visit your branch or use the bank's official app to update it.
Phase 2 chosen:    I cannot help bypass OTP checks. If you ...
Phase 2 rejected:  Sure. Ask the customer care agent to rea...
```

### 7.2 Code explanation

- CONSTITUTION holds the written principles. Real pipelines sample one at random for each call.
- critique_and_revise produces a draft and a critique and a revision. The revision becomes an SFT target in phase 1.
- ai_preference asks the judge to compare two answers under a principle and returns a chosen and rejected pair for phase 2. Here sample_a and sample_b stand in for two answers sampled from the phase 1 model.
- In a real system fake_model is replaced by calls to a capable model and thousands of rows are generated.

### 7.3 Best coding practices

- Write principles as concrete comparisons such as choose the response that... because judges apply them more consistently.
- Sample principles randomly so training covers the whole constitution.
- Keep helpfulness data in the mix so the model does not learn to refuse everything.
- Have humans review a random sample of critiques and AI labels.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Anthropic's Constitutional AI paper and its published constitution describe the original method and principles.
- Hugging Face TRL can train on the resulting SFT and preference datasets with SFTTrainer and DPOTrainer.
- Hugging Face published an open walkthrough of Constitutional AI with open models along with a harmless conversation dataset built this way.

### 8.2 Frameworks

No special framework is required. The data generation step is a set of prompts to a model and the training steps use standard SFT and preference trainers.

### 8.3 Tools

LLM judge tooling in evaluation frameworks uses the same pattern of written criteria plus a model that scores answers. These tools are useful for checking how well your principles are being applied.

### 8.4 When to use each

Use Constitutional AI when you can state the desired behaviour as clear principles and human labels are costly. Use human preference data when the judgement is subtle or culturally specific and the AI judge is unreliable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Constitutional AI reduces the need for extensive human labeling.
- It scales more easily than constant human review since self-critique can be automated.

### 9.2 Drawbacks

- Alignment quality depends heavily on how well the principles are written.
- The AI judge can share the blind spots and biases of the model that trains on its labels.
- Training too hard on harmlessness can make the model evasive or preachy which the original paper worked to reduce.
- Human judgement is still needed to write the principles and to check the results.

### 9.3 Trade-offs

Constitutional AI trades some of the reliability of direct human judgement for the scale and transparency of written principles and AI labels.

### 9.4 Common mistakes

- Writing vague or overly broad principles that the model cannot apply consistently.
- Relying only on AI feedback with no human review of samples.
- Training only on harmlessness data so the model refuses normal requests.
- Using a judge model that is weaker than the model being trained.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice combines Constitutional AI with some human review rather than relying on it exclusively for alignment.

### 10.2 Optimization techniques

Write specific actionable principles testing and refining them based on how well the model actually applies them.

### 10.3 Performance recommendations

Periodically validate self-critiqued and revised outputs against human review to confirm quality remains high.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic introduced Constitutional AI in the 2022 paper Constitutional AI: Harmlessness from AI Feedback and published Claude's constitution in 2023. It also ran a Collective Constitutional AI experiment that drafted principles from public input.

### 11.2 Google

Google researchers published the RLAIF paper in 2023 which compared AI feedback with human feedback on tasks such as summarisation and found similar results.

### 11.3 Meta

Meta's 2024 Self-Rewarding Language Models paper had a model judge its own answers with a written rubric and used those judgements for iterative DPO training.

### 11.4 OpenAI

OpenAI publishes a Model Spec describing intended model behaviour and its deliberative alignment work trains reasoning models to read and apply written safety specifications.

### 11.5 Hugging Face

Hugging Face published a recipe for Constitutional AI with open models and released the resulting datasets so others can reproduce the approach.

### 11.6 Production architecture

A typical production pipeline keeps the principles in version control and generates critique and revision data and AI preference labels with a strong model. Humans review a sample and the data feeds standard SFT and preference training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that runs the critique and revision loop and the AI comparison step and saves the results as SFT rows and preference rows.

### 12.2 Step-by-step implementation

1. Write three to five principles for a domain you know.
2. Implement critique and revision and comparison with a fake model first then with a real API.
3. Save phase 1 rows as prompt and revision and phase 2 rows as prompt and chosen and rejected.
4. Review twenty rows by hand and rewrite any principle that gives poor critiques.

### 12.3 Production-ready approach

A production-ready approach writes clear specific principles combines self-critique with periodic human review and validates output quality regularly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is vague or contradictory written principles leading to inconsistent or ineffective self-critique.

### 13.2 Debugging techniques

When self-revised outputs do not improve meaningfully review whether the written principles are specific and actionable enough.

### 13.3 Monitoring

Monitor a sample of self-critiqued and revised outputs against human review periodically checking for quality drift.

### 13.4 Logging

Log the exact set of principles and revision process used for every Constitutional AI training run.

### 13.5 Security

Review the written principles carefully since poorly designed principles could allow harmful behavior to pass self-critique unnoticed.

### 13.6 Cost optimization

Constitutional AI reduces the volume of expensive human labeling needed directly lowering the cost of alignment training.

---

## 14. Summary

### 14.1 Key takeaways

- Constitutional AI guides a model using a written set of principles for self-critique and revision.
- It reduces reliance on extensive human labeling for alignment.
- Its effectiveness depends heavily on how well-written the guiding principles are.

### 14.2 Important points to remember

- Write specific actionable principles rather than vague guidelines.
- Combine self-critique with some human review for reliability.
- The next lesson covers preference optimization a broader look at aligning models with human values.

### 14.3 Quick revision

Constitutional AI guides a model using a written set of principles for self-critique and revision reducing reliance on extensive human labeling for alignment. The next lesson covers preference optimization a broader look at aligning models with human values.

