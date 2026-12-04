# Tools and External Integrations

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tools-and-external-integrations

An agent becomes truly useful when it connects to the systems a business already runs. Payment gateways and courier services and messaging apps and tax lookups and the company's own databases. Each connection is called an integration. Integrations are also where agents most often break in production because the outside world is slow and limited and sometimes fails at the worst moment.

![The brain asks the tool layer for a tool which calls an adapter that handles authentication and timeouts and retries and shaping before reaching the external API and returning a short clean result](../images/aad-tools-and-external-integrations/overview.png)

*Every external system sits behind an adapter. The brain only ever sees short and clean results.*

This lesson shows how to wrap outside systems so the agent can use them safely. **Tool Calling and Function Execution** covers the finer details later.

---

## 1. Understanding Integrations

A tool is the agent's view of an action. An integration is the real connection behind that tool.

### 1.1 What Is an Integration?

An integration is code that connects your agent to a system you do not control. It sends requests and reads responses and deals with all the problems that come with talking over a network.

### 1.2 Common External Systems

| System | What the Agent Uses It For |
|---|---|
| Payment gateway | Create payment links and check payment status |
| Courier service | Book pickups and track parcels |
| Messaging service | Send WhatsApp messages or SMS or email |
| Government lookups | Verify a GST number or a pincode |
| Company database | Read orders and customers and stock |

### 1.3 Why Integrations Are Hard

Outside systems can be slow. They limit how many calls you may make. They return large responses full of fields you do not need. Some calls move real money. A tiny mistake in how you call them can be expensive.

> 💡 **Think of It Like This**
> 
> Think of a travel agent's office in Ahmedabad. Every airline and the railways and each hotel chain has its own booking system with its own forms and rules. Some are slow on Monday mornings. Some allow only a few bookings a minute.
> 
> The office does not let every staff member learn every system. Instead one trained person handles each system. Staff fill one simple internal form and that person deals with the airline's quirks and brings back a clean ticket.
> 
> **Each trained person is an adapter. The simple internal form is the tool. The airline system is the external API.**

---

## 2. The Story: The Double Payment Link

This example story shows how a small detail in an integration can affect real money.

### 2.1 The Order

Hitesh runs a textile wholesale business in Surat. His agent handles orders from retailers across India. A retailer in Pune orders fabric worth ₹18,450. The agent calls the payment gateway to create a payment link and sends it on WhatsApp.

### 2.2 What Went Wrong

The payment gateway created the link but its response was lost on the way back. The agent saw a timeout and did the sensible thing. It retried. The gateway did not know this was a retry so it created a second link. The retailer received two links for the same order and nearly paid both.

### 2.3 The Fix

The team added an idempotency key to every request that creates something. It also moved all the payment logic into one adapter.

![Comparison of a plain retry that creates a second payment link and a retry carrying the same key that returns the first link again](../images/aad-tools-and-external-integrations/idempotency-compare.png)

*The same lost response handled two ways. With the key the retry is harmless.*

> 💡 **Step by Step**
> 
> - The adapter builds a key from the order number. For this order the key is order-SR-5512.
> - It sends the create link request with that key. The gateway creates PL-001 and remembers the key.
> - The response is lost and the adapter sees a timeout.
> - It retries with the very same key.
> - The gateway sees a key it already knows and simply returns PL-001 again.
> - The agent sends one link and the retailer pays once.

---

## 3. The Adapter Pattern

An adapter is a small piece of code that wraps one external service. It is the most useful pattern for agent integrations.

### 3.1 One Adapter per Service

Give each outside service its own adapter. The payment adapter knows everything about the payment gateway. The courier adapter knows everything about the courier API. The tool layer only calls simple functions like `create_payment_link`. Many services now also publish ready made MCP servers that expose their API as agent tools. The same rules still apply behind them. **Model Context Protocol (MCP)** covers this standard later in the course.

### 3.2 What an Adapter Handles

| Concern | What the Adapter Does |
|---|---|
| Authentication | Adds the API key or token to every request |
| Timeouts | Stops waiting after a set time |
| Retries | Tries again on temporary failures and waits a little longer before each new attempt |
| Rate limits | Slows down when the service says too many requests and respects its Retry-After header |
| Errors | Turns many error formats into one simple error |
| Response shaping | Returns only the fields the agent needs |

### 3.3 Shape the Response

The payment gateway returns many fields including internal metadata. The agent needs only the link and the amount. The adapter keeps those two and drops the rest. Smaller results keep the context clean as you learned in the last lesson.

---

## 4. Safe Retries and Idempotency

Retries are necessary but they can be dangerous. This section explains when and how to retry safely.

### 4.1 Why Retries Can Be Dangerous

A timeout does not tell you whether the request worked. The server may have done the job and only the reply was lost. Retrying a read is harmless. Retrying a write without protection can create duplicates such as two payment links or two orders or two messages.

### 4.2 Idempotency Keys

![A create link request with key order-SR-5512 makes PL-001 and the response is lost and a retry with the same key makes the server return PL-001 again so only one link exists](../images/aad-tools-and-external-integrations/retry.png)

*With an idempotency key the retry returns the original result instead of creating a new one.*

An operation is **idempotent** when doing it twice has the same effect as doing it once. An idempotency key makes a write idempotent. You send a unique key with the request. If the server sees the same key again it returns the first result instead of acting again. Some payment APIs support such keys directly. Stripe for example accepts an `Idempotency-Key` header. Other services offer a unique reference field such as your order number and refuse to create a second item with the same reference. Always check your provider's documentation. When neither exists the adapter must first look up whether the item already exists before creating it again.

### 4.3 Build the Key From the Task

Build the key from something stable such as the order number. A random key created fresh on each attempt would defeat the purpose because the retry would carry a different key.

> **Golden Rule**
> 
> Never retry a write without an idempotency key or a duplicate check. A lost response does not mean the action failed.

---

## 5. Secrets and Permissions

Integrations need credentials. Handling them carelessly is one of the most serious mistakes in agent design.

### 5.1 Keep Keys Away From the Model

![The LLM calls the tool layer which sees only tool names and the adapter fetches API keys from a red secret store before calling the payment API](../images/aad-tools-and-external-integrations/secrets.png)

*The model never sees an API key. Only the adapter reads it from a secret store.*

API keys belong in a secret store or environment variables. The adapter reads them when it makes a request. They should never appear in prompts or logs or tool results. If a key reaches the model a prompt injection could trick it into revealing the key.

### 5.2 Least Access

Give each integration only the permissions it needs. A key that can create payment links does not also need permission to issue refunds. **AI Agent Security** covers this in depth.

### 5.3 Use Test Mode First

Most payment and messaging services offer a test mode. Build and test the agent there first so a bug creates fake links instead of real ones.

---

## 6. Build a Payment Adapter in Python

Here is a payment adapter with a fake payment server. The server loses its first response on purpose. The program runs the same order twice. Once with no key and once with a key.

### 6.1 The Full Code

```python
class FakePaymentServer:
    def __init__(self):
        self.links = []
        self.by_key = {}
        self.lose_next_response = True

    def create_link(self, amount, order_id, idempotency_key=None):
        if idempotency_key and idempotency_key in self.by_key:
            return self.by_key[idempotency_key]
        link_id = f"PL-{len(self.links) + 1:03d}"
        link = {
            "id": link_id,
            "url": f"https://pay.example/{link_id}",
            "amount": amount,
            "order_id": order_id,
            "gateway_metadata": {"mode": "test", "region": "IN", "fee_plan": "standard", "trace": "x91-77"},
        }
        self.links.append(link)
        if idempotency_key:
            self.by_key[idempotency_key] = link
        if self.lose_next_response:
            self.lose_next_response = False
            raise TimeoutError("response lost on the way back")
        return link


class PaymentAdapter:
    def __init__(self, server, use_idempotency_key, retries=2):
        self.server = server
        self.use_idempotency_key = use_idempotency_key
        self.retries = retries

    def create_payment_link(self, order_id, amount):
        key = f"order-{order_id}" if self.use_idempotency_key else None
        last_error = None
        for attempt in range(1, self.retries + 2):
            try:
                raw = self.server.create_link(amount=amount, order_id=order_id, idempotency_key=key)
                return {"ok": True, "link": raw["url"], "amount": raw["amount"], "attempts": attempt}
            except TimeoutError as error:
                last_error = str(error)
        return {"ok": False, "error": "Payment service is not responding", "detail": last_error}


if __name__ == "__main__":
    for use_key in (False, True):
        server = FakePaymentServer()
        adapter = PaymentAdapter(server, use_idempotency_key=use_key)
        result = adapter.create_payment_link("SR-5512", 18450)
        label = "With idempotency key" if use_key else "Without idempotency key"
        print(label)
        print("  Result for the agent:", result)
        print("  Links on the server:", [link["id"] for link in server.links])
        print()
```

### 6.2 What You Will See

Save the file as `payment_adapter.py` and run `python payment_adapter.py`.

```text
Without idempotency key
  Result for the agent: {'ok': True, 'link': 'https://pay.example/PL-002', 'amount': 18450, 'attempts': 2}
  Links on the server: ['PL-001', 'PL-002']

With idempotency key
  Result for the agent: {'ok': True, 'link': 'https://pay.example/PL-001', 'amount': 18450, 'attempts': 2}
  Links on the server: ['PL-001']
```

### 6.3 How the Code Works

1. **FakePaymentServer.** Creates links and remembers idempotency keys. It loses the first response to simulate a network problem.
2. **The key.** `create_payment_link` builds the key from the order number so every retry for the same order carries the same key.
3. **Retries.** The adapter tries up to three times and catches the timeout each time.
4. **Shaping.** The result returned to the agent holds only the link and the amount and the number of attempts. The gateway metadata is dropped.
5. **The comparison.** Without a key the server ends with two links. With the key it ends with one.

### 6.4 Try These Changes Yourself

1. Set `retries` to 0. The adapter should give up after one attempt and return an error. Look at the server list. PL-001 was still created even though the agent was told it failed. This is exactly why a timeout does not mean the action failed.
2. Change the key to include the attempt number such as `order-SR-5512-1`. Notice that duplicates come back even with a key because each retry now looks like a fresh request.
3. Add a second order with a different number and check that it gets its own link.

---

## 7. Common Mistakes

Most integration bugs come from treating outside systems as if they were local functions.

### 7.1 Mistakes Teams Make

- Retrying writes such as payments without an idempotency key.
- Passing the full raw response to the model and filling the context with noise.
- Putting API keys in prompts or logs.
- Calling external APIs directly from many places instead of through one adapter.
- Testing against live payment systems instead of test mode.

> **Golden Rule**
> 
> Wrap every external service in one adapter. Retries and limits and secrets then live in one place you can test.

---

## 8. Interview Questions

Integration questions often focus on failures. Show that you think about what happens when the network misbehaves.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an adapter in an agent? | Code that wraps one external service and handles auth and timeouts and retries and errors and shaping. |
| Why can retrying a write be dangerous? | The first request may have worked and only the response was lost. A retry can create a duplicate. |
| What is an idempotency key? | A unique key sent with a request so the server returns the first result if it sees the same key again. |
| Where should API keys live? | In a secret store or environment variables. Never in prompts or logs. |
| Why shape API responses? | To keep only the fields the agent needs and keep the context small and clear. |

---

## 9. Quick Revision

Here are the key ideas about integrations.

### 9.1 Points to Remember

- An integration connects the agent to a system you do not control.
- Wrap each external service in its own adapter.
- Adapters handle auth and timeouts and retries and rate limits and errors and shaping.
- A timeout does not mean the action failed.
- Use idempotency keys built from stable values for every write.
- Keep API keys in a secret store and test in test mode first.

### 9.2 What Comes Next

Tools fetch fresh data. Agents also need to remember things and look up stored knowledge. In the next lesson **Memory and Knowledge** you will learn how these two work in the architecture.

