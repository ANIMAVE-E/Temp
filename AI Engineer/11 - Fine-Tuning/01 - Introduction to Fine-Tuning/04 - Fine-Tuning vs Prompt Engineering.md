# Fine-Tuning vs Prompt Engineering

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/fine-tuning-vs-prompt-engineering

The previous lesson covered pretraining versus fine-tuning and showed how a base model is built first and then specialised. This lesson compares fine-tuning with prompt engineering. Both change how a model behaves but they work at very different levels and cost money in very different ways.

![Fine-tuning changing the model's weights compared with prompt engineering changing what you ask](../images/fine-tuning-vs-prompt-engineering/1785846001498-358699746.png)

*This is exactly the core difference between the two: one changes the model itself the other changes only what you say to it.*

---

## 1. Introduction

### 1.1 What is it?

Prompt engineering changes the input. You write a system prompt with rules and a few examples and the model follows them on that call. The model weights never change. Fine-tuning changes the model. You train it on hundreds or thousands of example conversations so the wanted behaviour becomes part of its weights and a short prompt is enough afterwards.

### 1.2 Why does it exist?

Both exist because a general model rarely behaves exactly the way your product needs out of the box. Prompting is the quick lever that anyone on the team can pull in minutes. Fine-tuning is the slow lever that needs data and a training run but can make the behaviour more consistent and the prompts much shorter.

### 1.3 Why should you learn it?

Teams lose weeks and lakhs of rupees by fine-tuning when a better prompt would have worked. Other teams keep stuffing a 3,000 token system prompt into every call long after fine-tuning would have been cheaper and more reliable. Knowing where the line sits is one of the first practical judgements an AI engineer makes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a new hire at a call centre in Pune. On day one you hand them a printed sheet of rules for each call. That is prompt engineering. It works at once but they must read the sheet every single time. After three weeks of training with real call recordings they simply know the rules. That is fine-tuning. It took effort up front but now no sheet is needed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team wants every loan support reply to follow a strict structure with the right disclaimer. Their system prompt has grown to 2,500 tokens and the model still slips on about one reply in twenty. At 2 lakh calls a day that long prompt is a big share of the bill and the slips create compliance risk. They need a clear way to decide whether to keep refining the prompt or to fine-tune.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The earlier lesson on why fine-tuning matters showed what fine-tuning can give you. A fair decision also needs the cheaper alternative on the table. This lesson puts the two side by side so you can choose with evidence instead of habit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt engineering | Designing the input text such as system prompt and instructions and examples so the model behaves as wanted without retraining |
| Few-shot prompting | Putting a handful of worked examples inside the prompt so the model copies their pattern |
| Fine-tuning | Continuing training of a pretrained model on your own examples so the behaviour is stored in its weights |
| Persistence | Whether a behaviour change lasts beyond a single request |
| Prompt tokens | Tokens you send on every call and pay for every call |
| Prompt caching | A provider feature that bills a repeated prompt prefix at a lower rate and makes it faster |
| Training cost | The one time cost of a fine-tuning run plus the work of building and checking the dataset |

### 3.2 Fundamental principles

Prompting has no training cost but you pay for the instructions on every call. Fine-tuning has an upfront cost and usually a higher price per token on hosted APIs but each call needs far fewer prompt tokens. Prompt caching narrows the gap because a long repeated system prompt becomes cheaper. So the real comparison is total cost and reliability over the expected number of calls.

![Fine-tuning having an upfront cost then running fast compared with prompt engineering having no training cost but repeated cost per call](../images/fine-tuning-vs-prompt-engineering/1785846003304-402777942.png)

*This trade-off is exactly why the choice between the two depends heavily on how often and how long a behavior will actually be needed.*

### 3.3 Important components

- Fine-tuning: the approach that changes the model weights so the behaviour is built in.
- Prompt engineering: the approach that changes only the input on each call.
- An evaluation set: 50 to 200 real inputs with expected outputs that you use to score both approaches fairly.
- Decision criteria: how stable the behaviour is and how often it is needed and how well the best prompt already scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the exact behaviour you want and build a small evaluation set from real inputs.
> - Write the best prompt you can with clear rules and a few examples and score it on the evaluation set.
> - If it meets the target ship it and keep improving the prompt as needs change.
> - If it keeps missing on the same kind of input after honest prompt work and the need is stable and high volume then collect training examples and fine-tune.
> - Score the fine-tuned model on the same evaluation set and keep whichever wins on quality and cost.

### 4.2 Internal processing

The decision is not a feeling. You score the best prompt and later the fine-tuned model on the same evaluation set. Fine-tuning is chosen only when the need is stable and frequent and the prompt has hit a ceiling that more prompt work does not move.

![A need to adapt a model checking if it is stable and worth baking in then choosing to fine-tune once or prompt engineer each time](../images/fine-tuning-vs-prompt-engineering/1785846004839-550255500.png)

*This flow is exactly the practical decision process for choosing between the two approaches in a real project.*

### 4.3 Data flow

A prompt change lives only in the request that carries it so you can roll it back in seconds. A fine-tuning change lives in a new model version so rolling back means switching the model name. This is why fast changing rules belong in prompts and settled behaviour belongs in weights.

![Fine-tuning's behavior persisting in the model compared with prompt engineering's behavior lasting only for that call](../images/fine-tuning-vs-prompt-engineering/1785846006399-542287753.png)

*This is exactly why fine-tuning suits a stable ongoing need while prompt engineering suits something more situational or evolving.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real system a task can take the prompt route where one shared base model gets a long crafted prompt or the fine-tuning route where a specialised model gets a short prompt. Many systems run both routes for different features.

![A task requirement following either a fine-tuning route into a specialized model or a prompt engineering route with a crafted prompt](../images/fine-tuning-vs-prompt-engineering/1785846008008-492036281.png)

*This end-to-end view is exactly how the choice between these two approaches fits within the broader model adaptation landscape covered throughout this course.*

### 5.2 Component interaction

- The next lesson compares fine-tuning with RAG which is the right tool when the model lacks facts rather than behaviour.
- This builds on why-fine-tuning from earlier in this module since that lesson listed the gains fine-tuning offers and this one weighs them against prompting.
- It also builds on the Prompting and APIs part of this course where few-shot and system prompts were covered in detail.

### 5.3 Scalability considerations

Prompting scales poorly for complex stable behaviour. Every extra rule adds tokens to every call and very long prompts also make it harder for the model to follow all rules at once. Fine-tuning moves that weight into the model so the per call prompt stays small even as volume grows.

### 5.4 Where it fits in production

Most production systems use both. A fine-tuned model learns the house style and output format while the prompt still carries things that change daily such as today's offers or the user's name.

---

## 6. Examples

### 6.1 Beginner example

You want product titles cleaned into a fixed format. A system prompt with five rules and three examples gets 96 percent right on your evaluation set. That is good enough so you ship the prompt and skip fine-tuning.

```text
System: Rewrite the product title in this format: Brand | Product | Size.
Example: "boAt airdopes 141 black" -> "boAt | Airdopes 141 | Black"
User: "samsung 55 inch crystal 4k tv"
Model: "Samsung | Crystal 4K TV | 55 inch"
```

### 6.2 Intermediate example

A legal tech startup wants clause summaries in a very particular voice. Even with a long prompt the model drifts on one in six documents. They collect 1,500 approved summaries from their lawyers and fine-tune a smaller model. The drift drops below one in fifty and each call now sends 200 prompt tokens instead of 2,000.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery support team starts with prompt engineering to fix reply tone and format. Over two months the prompt reaches 2,400 tokens and the evaluation score stops improving. Because the behaviour is stable and the volume is high they fine-tune a smaller model on 3,000 approved replies. They keep a short prompt for daily changing details such as current offers.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below compares the monthly cost of a long system prompt with a fine-tuned model that needs only the user question. All prices are made up for teaching. Replace them with your provider's current price list before using the numbers.

```python
SYSTEM_PROMPT = """You are the support assistant for ShopKart.
Always reply in polite Indian English.
Start with the customer's first name.
Give the answer in at most three bullet points.
End with the line: Team ShopKart.
""" + "Example reply: Hi Ravi\n- Your order ships today\n- Track it in the app\nTeam ShopKart\n" * 20


def estimate_tokens(text):
    return round(len(text.split()) * 1.3)


def monthly_cost(calls, prompt_tokens, price_per_million):
    return calls * prompt_tokens * price_per_million / 1_000_000


def break_even_calls(training_cost, prompt_tokens, ft_tokens, base_price, ft_price):
    saving_per_call = (prompt_tokens * base_price - ft_tokens * ft_price) / 1_000_000
    if saving_per_call <= 0:
        return None
    return round(training_cost / saving_per_call)


if __name__ == "__main__":
    question_tokens = 60
    prompt_tokens = estimate_tokens(SYSTEM_PROMPT) + question_tokens
    ft_tokens = question_tokens + 20

    base_price = 15.0
    ft_price = 30.0
    training_cost = 8000.0

    print("Tokens per call with long prompt:", prompt_tokens)
    print("Tokens per call after fine-tuning:", ft_tokens)
    for calls in [10_000, 100_000, 1_000_000]:
        p = monthly_cost(calls, prompt_tokens, base_price)
        f = monthly_cost(calls, ft_tokens, ft_price)
        print(f"{calls:>9} calls/month  prompt: Rs {p:>9.0f}  fine-tuned: Rs {f:>8.0f}")
    print("Break-even after", break_even_calls(training_cost, prompt_tokens, ft_tokens, base_price, ft_price), "calls")
```

```text
Tokens per call with long prompt: 546
Tokens per call after fine-tuning: 80
    10000 calls/month  prompt: Rs        82  fine-tuned: Rs       24
   100000 calls/month  prompt: Rs       819  fine-tuned: Rs      240
  1000000 calls/month  prompt: Rs      8190  fine-tuned: Rs     2400
Break-even after 1381693 calls
```

### 7.2 Code explanation

- SYSTEM_PROMPT is a realistic long prompt with rules and repeated examples that would be sent on every call.
- estimate_tokens is a rough rule of about 1.3 tokens per English word. Use the provider tokenizer for real numbers.
- monthly_cost multiplies calls by tokens by the price per million tokens.
- break_even_calls divides the one time training cost by the saving per call. Here the fine-tuned model costs twice as much per token but sends about seven times fewer tokens so it pays back after about 14 lakh calls.
- If your provider offers prompt caching the long prompt becomes cheaper and the break-even point moves further out. Run the numbers both ways.

### 7.3 Best coding practices

- Try prompt engineering first since it is faster and cheaper to test than fine-tuning.
- Keep prompts in version control and score every change on the same evaluation set.
- Only invest in fine-tuning once the behaviour is stable and the prompt has clearly plateaued.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as the OpenAI and Anthropic Python SDKs for sending prompts and for hosted fine-tuning jobs where offered.
- Hugging Face Transformers with PEFT and TRL for fine-tuning open models such as Llama or Qwen yourself.
- Prompt management tools such as LangSmith or Langfuse for versioning prompts and tracing calls.

### 8.2 Frameworks

Evaluation frameworks such as promptfoo or OpenAI Evals let you run the same test set against several prompts and a fine-tuned model and compare scores side by side.

### 8.3 Tools

A tokenizer such as tiktoken for OpenAI models or the tokenizer that ships with an open model tells you how many tokens a prompt really costs. Pair it with a spreadsheet or a script like the one above.

### 8.4 When to use each

| Situation | Better choice |
|---|---|
| Rules change every week | Prompt engineering |
| Low volume or early prototype | Prompt engineering |
| Stable format or tone needed on lakhs of calls | Fine-tuning |
| Long prompt still misses the same cases | Fine-tuning |
| Model lacks fresh facts | Neither alone. Use RAG which is the next lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prompt engineering needs no training data and a change goes live in minutes.
- Prompt engineering keeps one base model for many features which keeps operations simple.
- Fine-tuning removes long repeated instructions so each call is cheaper and faster.
- Fine-tuning makes format and tone more consistent because the behaviour is in the weights.

### 9.2 Drawbacks

- Long prompts add cost and latency on every call and very long rule lists are followed less reliably.
- Fine-tuning needs hundreds of good examples and a training run and every behaviour change means another run.
- A fine-tuned model is tied to one base model version so moving to a newer base model means fine-tuning again.
- Fine-tuning teaches behaviour well but is a poor way to add facts the model must quote accurately.

### 9.3 Trade-offs

You trade flexibility and a zero upfront cost against lower per call cost and steadier behaviour at scale. The more stable and frequent the behaviour the more the balance tips towards fine-tuning.

### 9.4 Common mistakes

- Fine-tuning before writing a serious prompt and before building an evaluation set to compare against.
- Fine-tuning to add knowledge such as a price list that will change next month.
- Keeping an ever longer prompt alive long after the scores stopped improving.
- Comparing a fine-tuned model with a weak prompt instead of the best prompt you can write.

---

## 10. Best Practices

### 10.1 Industry standards

The common advice from model providers is the same. Start with prompt engineering and few-shot examples and measure. Move to fine-tuning only when a measured gap remains for a stable behaviour.

### 10.2 Optimization techniques

Watch the prompt length and evaluation score together. When the prompt keeps growing but the score is flat that is the clearest signal that fine-tuning may now be worth testing.

### 10.3 Performance recommendations

Measure real latency and cost for the best prompt and for a fine-tuned candidate on the same evaluation set. Include prompt caching in the prompt side numbers if your provider offers it.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Vertex AI offers both prompt design in Vertex AI Studio and supervised tuning for Gemini models so teams can try a prompt first and tune later on the same platform.

### 11.2 OpenAI

OpenAI's fine-tuning guide advises trying prompt engineering and prompt chaining and function calling first because many tasks that seem to need fine-tuning work well with better prompts and you iterate much faster.

### 11.3 Meta

Meta releases Llama models as base and instruct versions. The instruct versions are already fine-tuned by Meta for following instructions so most users get good behaviour by prompting them and only fine-tune further for special needs.

### 11.4 Anthropic

Anthropic's documentation recommends prompt engineering as the first and fastest way to control model behaviour and offers prompt caching which lowers the cost of a long system prompt that repeats on every call.

### 11.5 Amazon

Amazon Bedrock offers Prompt Management for versioning prompts and also model customisation through fine-tuning for supported models so customers can move from one to the other when needed.

### 11.6 Microsoft

Microsoft Azure AI Foundry provides prompt flow tooling for building and testing prompts and also hosted fine-tuning for several OpenAI and open models.

### 11.7 Production architecture

A typical setup keeps all prompts versioned with an evaluation set. A feature starts on a prompt. Only when it is stable and high volume and the prompt has plateaued does the team fine-tune a smaller model and route that feature to it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small cost and quality report for one real feature such as support replies. It should compare the best prompt with a fine-tuning plan and say which one to use at your expected volume.

### 12.2 Step-by-step implementation

1. Pick a feature and write 50 test inputs with expected outputs.
2. Write the best prompt you can and count its tokens with a real tokenizer.
3. Use the break-even script above with your provider's real prices and your expected monthly calls.
4. Add one line for the one time cost of building a training set such as hours of review work.
5. Write a short recommendation with the numbers and the score the prompt reached.

### 12.3 Production-ready approach

A production ready approach keeps the evaluation set and the cost script in the repo and reruns them whenever prices or volume or the base model change. The decision is revisited instead of being made once and forgotten.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a prompt that scored well on ten hand picked tests but fails on real traffic because the tests did not cover messy inputs such as Hinglish or typos.

### 13.2 Debugging techniques

When a prompt starts failing look at which rule is being broken and on which inputs. If the same rule keeps breaking after rewording and examples the prompt may have hit its ceiling and that case becomes training data.

### 13.3 Monitoring

Track prompt tokens per call and cost per day and the evaluation score after every prompt change. Plot them together so the plateau is visible.

### 13.4 Logging

Log the prompt version or the fine-tuned model version with every response so any bad answer can be traced back to what produced it.

### 13.5 Security

Both approaches are open to prompt injection. A fine-tuned model can still be talked out of its rules by a crafted user message so keep input checks and output filters in place either way. Also never put secrets in a system prompt because users can often get the model to reveal it.

### 13.6 Cost optimization

Recheck the decision every few months. Price cuts and prompt caching can make a long prompt cheap again and a newer base model may follow the prompt well enough that the fine-tuned model is no longer needed.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt engineering changes the input on each call while fine-tuning changes the model weights.
- Prompting has zero training cost but you pay for the instructions on every call.
- Fine-tuning suits stable and high volume behaviour such as format and tone that a strong prompt still gets wrong.
- Compare both on the same evaluation set and use real token counts and prices.

### 14.2 Important points to remember

- Try the best prompt first and measure it.
- Fine-tuning teaches behaviour and is not a good way to add changing facts.
- The next lesson compares fine-tuning with RAG for giving a model knowledge.

### 14.3 Quick revision

Prompt engineering is the fast and flexible lever that changes only the input. Fine-tuning is the slower lever that changes the model and pays off for stable high volume behaviour once the best prompt has plateaued. Decide with an evaluation set and real cost numbers. The next lesson compares fine-tuning with RAG.

