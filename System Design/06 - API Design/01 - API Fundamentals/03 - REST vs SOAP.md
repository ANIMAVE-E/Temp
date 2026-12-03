# REST vs SOAP

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/rest-vs-soap

Two styles shaped how systems talked over the web for twenty years. **SOAP** came first and ruled the enterprise world in the 2000s. **REST** took over as web and mobile apps grew because it was simpler and lighter. Today most new APIs are REST. Yet SOAP still runs inside many banks and insurers and government systems. If you build a fintech or an insurance product you will almost surely call a SOAP service one day.

![REST uses many URLs with one per resource and the methods GET POST PUT and DELETE. It usually sends JSON and reports errors with status codes. Its contract lives in docs or OpenAPI. SOAP uses one URL for every operation and almost always POST. It sends only XML envelopes and reports errors as a SOAP Fault. Its contract is a strict WSDL file](../images/rest-vs-soap/overview.png)

*The same job done in two very different ways.*

This lesson shows what each style looks like on the wire and how they differ. You will read a real SOAP envelope and learn where SOAP still makes sense. A real story from a lending startup in Ajmer shows the most common trap when REST developers meet SOAP. Then you will run a demo that builds both payloads and maps SOAP errors for a REST client.

---

## 1. Understanding the Words

Learn these terms first. Both styles use words that sound alike but mean different things.

- **REST:** Short for Representational State Transfer. It is a style for designing APIs around resources and plain HTTP.
- **Resource:** A thing your API exposes such as an account or a loan. Each resource has its own URL.
- **SOAP:** Short for Simple Object Access Protocol. It is a strict protocol where every message is an XML document.
- **Envelope:** The outer XML element that wraps every SOAP message. It holds an optional Header and a Body.
- **WSDL:** Web Services Description Language. An XML file that lists every operation and every field and every type a SOAP service accepts.
- **SOAP Fault:** The standard XML block a SOAP service sends back when something fails.
- **WS Security:** A SOAP standard for signing and encrypting parts of the message itself.
- **Stateless:** Each request carries everything the server needs. The server keeps no memory of earlier calls.

> 💡 **Think of It Like This**
> 
> Think about two ways of making an agreement with your landlord. The first way is a rent agreement printed on stamp paper. It has a fixed format and fixed sections. Both sides sign every page and a notary stamps it. It takes a day to make but any court will accept it.
> 
> The second way is a short WhatsApp message that says the rent for March is paid. Anyone can send it in seconds from any phone. It works well for daily life. Nobody bothers to notarise it.
> 
> **SOAP is the stamp paper. The fixed format is the WSDL and the notary seal is WS Security. REST is the quick message. It rides on tools everyone already has and it is good enough for most daily work.**

---

## 2. How a REST Call Looks

A REST API gives each resource its own URL and uses the HTTP method to say what to do with it.

```plaintext
POST /loans/disbursements HTTP/1.1
Host: api.lender.example
Content-Type: application/json
Authorization: Bearer t_93f1

{ "accountNo": "AJM00412", "amount": 50000 }

HTTP/1.1 201 Created
Content-Type: application/json

{ "disbursementId": "D7781", "status": "queued" }
```

Everything the server needs sits in familiar places. The URL names the resource. The method POST asks the server to make a fresh record. The status code 201 says it worked. Any language with an HTTP client can make this call with no extra tools.

---

## 3. How a SOAP Call Looks

A SOAP service usually has one URL. The name of the operation and all its data travel inside an XML envelope.

```xml
POST /LoanService HTTP/1.1
Content-Type: text/xml; charset=utf-8
SOAPAction: "http://bank.example/loans/DisburseLoan"

<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"
               xmlns:ln="http://bank.example/loans">
  <soap:Header>
    <ln:Auth><ln:Token>t_93f1</ln:Token></ln:Auth>
  </soap:Header>
  <soap:Body>
    <ln:DisburseLoan>
      <ln:AccountNo>AJM00412</ln:AccountNo>
      <ln:Amount>50000</ln:Amount>
    </ln:DisburseLoan>
  </soap:Body>
</soap:Envelope>
```

Every SOAP message has the same skeleton. The picture shows its parts from the outside in.

![The Envelope wraps the whole message. The Header carries the token and message id. The Body carries the DisburseLoan call. A Fault sits in the Body when there is an error](../images/rest-vs-soap/envelope.png)

*Every SOAP message follows this fixed skeleton.*

The WSDL file describes every operation like DisburseLoan and every field inside it. Tools in Java and C# read the WSDL and generate client code for you. That makes SOAP strict and easy to call from those languages. It also makes it painful to call by hand.

When something fails a SOAP service sends back a Fault inside the Body. In SOAP 1.1 the faultcode Client means the caller sent something wrong. The faultcode Server means the service itself failed. The HTTP status is often just 500 for both.

---

## 4. REST and SOAP Side by Side

This is the table interviewers expect you to talk through.

| Point | REST | SOAP |
|---|---|---|
| What it is | An architectural style | A protocol with a formal standard |
| Endpoints | Many URLs with one per resource | Usually one URL for the whole service |
| HTTP methods | GET and POST and PUT and DELETE carry meaning | Almost always POST |
| Data format | Usually JSON but any format works | XML only |
| Contract | Docs or an OpenAPI file | A strict WSDL file |
| Errors | HTTP status codes and a JSON body | A SOAP Fault inside the XML |
| Caching | GET responses can be cached by browsers and CDNs | POST bodies are hard to cache |
| Security | HTTPS plus tokens such as OAuth | HTTPS plus WS Security inside the message |
| Message size | Small | Large because of the XML wrapper |
| Best fit | Web and mobile apps and public APIs | Banks and insurers and older enterprise systems |

Neither one is always better. REST wins on simplicity and speed and reach. SOAP wins when an old system demands a strict contract or message level signing.

- **Pick REST When**: You build a new API for web or mobile clients. You want small messages and caching. Many teams in many languages must call it with no special tools.
- **Accept SOAP When**: A bank or insurer or government system only offers SOAP. You need each message signed for audits. Both sides already use tools that generate code from WSDL.

> **Golden Rule**
> 
> You rarely choose SOAP for a new API. You meet it when you connect to an older system. Wrap it once and keep the rest of your code in REST.

---

## 5. A Real Story: The Shop Name That Broke the Bank

Ajmer has thousands of small shops that need quick working capital before festivals.

A lending startup in Ajmer gave small loans to these shopkeepers. CTO Sneha Mathur signed a deal with a district cooperative bank to send the money. The bank's core system offered only a SOAP service with a forty page WSDL.

Her team wrote only REST and JSON. Developer Yusuf Qureshi found the WSDL hard to read. So he copied a sample envelope from the bank's PDF and filled the values in with string templates. It worked on every test account.

On the first day of Navratri a loan for a shop named Gupta and Sons Kirana failed. The shop name was saved with an ampersand. In XML a bare ampersand starts a special code. The bank could not read the message and sent back a Fault. The app showed every shopkeeper the same line that the bank was down.

![The shop name Gupta and Sons Kirana with an ampersand is pasted into XML as plain text. The bank rejects the broken XML. The app says the bank is down](../images/rest-vs-soap/break.png)

*One unescaped character broke the whole message.*

Forty more loans failed that week for shops with ampersands or angle brackets in their names. Yusuf also found that his code treated every Fault as a network failure and retried it five times.

> 💡 **Step by Step**
> 
> - He generated a typed client from the WSDL instead of building XML with string templates.
> - Every text value now passed through proper XML escaping.
> - He put all bank calls behind one small adapter service with a clean REST API.
> - The adapter turned a Client Fault into status 400 and a Server Fault into status 502.
> - Only Server Faults were retried. Client Faults went straight to the support team.
> - Every raw envelope was logged with the token hidden so the bank could match failures.

The rest of the startup never touched XML again.

![The loan app speaks JSON and makes a REST call to the adapter service. The adapter escapes values and maps faults. It sends a SOAP envelope to the bank core system which speaks XML](../images/rest-vs-soap/adapter.png)

*One adapter speaks SOAP so nothing else has to.*

Failed loans dropped to almost none. When the bank later changed its WSDL only the adapter needed a fix.

---

## 6. Build Both Payloads in JavaScript

This demo builds the same loan request as REST JSON and as a SOAP envelope. It shows the ampersand bug and maps SOAP Faults to HTTP status codes.

The code needs Node.js 18 or newer and uses no packages.

```js
const request = { accountNo: "AJM00412", shopName: "Gupta & Sons Kirana", amount: 50000 };

const escapeXml = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

const soapEnvelope = (r, esc) => `<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:ln="http://bank.example/loans">
  <soap:Header>
    <ln:Auth><ln:Token>t_93f1</ln:Token></ln:Auth>
  </soap:Header>
  <soap:Body>
    <ln:DisburseLoan>
      <ln:AccountNo>${esc(r.accountNo)}</ln:AccountNo>
      <ln:ShopName>${esc(r.shopName)}</ln:ShopName>
      <ln:Amount>${esc(r.amount)}</ln:Amount>
    </ln:DisburseLoan>
  </soap:Body>
</soap:Envelope>`;

const hasBareAmpersand = (xml) => /&(?!amp;|lt;|gt;|quot;|apos;)/.test(xml);

const faultToHttp = (xml) => {
  const code = xml.match(/<faultcode>(?:\w+:)?(\w+)<\/faultcode>/)?.[1];
  const text = xml.match(/<faultstring>(.*?)<\/faultstring>/)?.[1];
  if (!code) return { status: 200, body: { ok: true } };
  return { status: code === "Client" ? 400 : 502, body: { error: text } };
};

const restBody = JSON.stringify(request);
const naive = soapEnvelope(request, (v) => String(v));
const safe = soapEnvelope(request, escapeXml);

console.log("REST request");
console.log(`POST /loans/disbursements  ${Buffer.byteLength(restBody)} bytes`);
console.log(restBody);
console.log("");
console.log("SOAP request");
console.log(`POST /LoanService  ${Buffer.byteLength(safe)} bytes`);
console.log(`Naive envelope is valid XML: ${!hasBareAmpersand(naive)}`);
console.log(`Escaped envelope is valid XML: ${!hasBareAmpersand(safe)}`);
console.log("");

const clientFault = `<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><soap:Fault><faultcode>soap:Client</faultcode><faultstring>Account AJM00412 is frozen</faultstring></soap:Fault></soap:Body></soap:Envelope>`;
const serverFault = `<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><soap:Fault><faultcode>soap:Server</faultcode><faultstring>Core banking timeout</faultstring></soap:Fault></soap:Body></soap:Envelope>`;

console.log("SOAP faults mapped for the REST client");
console.log(JSON.stringify(faultToHttp(clientFault)));
console.log(JSON.stringify(faultToHttp(serverFault)));
```

Save the file as rest_vs_soap.mjs and run `node rest_vs_soap.mjs` in a terminal.

```plaintext
REST request
POST /loans/disbursements  72 bytes
{"accountNo":"AJM00412","shopName":"Gupta & Sons Kirana","amount":50000}

SOAP request
POST /LoanService  457 bytes
Naive envelope is valid XML: false
Escaped envelope is valid XML: true

SOAP faults mapped for the REST client
{"status":400,"body":{"error":"Account AJM00412 is frozen"}}
{"status":502,"body":{"error":"Core banking timeout"}}
```

Here is what each part of the code does.

1. **request.** The loan data with a shop name that holds an ampersand.
2. **escapeXml.** Turns the ampersand and angle brackets into safe XML codes.
3. **soapEnvelope.** Builds the envelope with a Header and a Body. It takes the escape function as an argument.
4. **hasBareAmpersand.** A tiny check that finds an ampersand which is not part of a safe code.
5. **faultToHttp.** Reads the faultcode and turns Client into 400 and Server into 502.

Look at the sizes first. The JSON body is 72 bytes while the envelope is 457 bytes for the same data. Then look at the two validity lines. Only the escaped envelope is valid XML.

Try these changes yourself.

1. Put an angle bracket in the shop name and extend the check to catch it.
2. Return the disbursement id from a fake success envelope and map it to a 201 response.
3. Measure both payloads again with ten loans in one request.

---

## 7. Common Mistakes

These mistakes show up when teams meet SOAP for the first time.

- Building SOAP envelopes with string templates and no escaping.
- Treating every SOAP Fault as a network error and retrying it.
- Letting XML and WSDL types leak into every part of your own code.
- Saying SOAP is dead in an interview. Many banks still run on it.
- Calling an API RESTful just because it uses JSON over HTTP.
- Choosing SOAP for a brand new mobile API with no old system forcing it.

---

## 8. Interview Questions

These questions come up often when an interviewer checks your API basics.

| Question | Short Answer |
|---|---|
| What is the main difference between REST and SOAP? | REST is a style built on resources and plain HTTP. SOAP is a strict protocol that wraps every message in XML. |
| Which data formats do they use? | REST usually uses JSON but can use any format. SOAP uses only XML. |
| What is a WSDL? | An XML file that describes every operation and field and type of a SOAP service. |
| How does SOAP report errors? | With a Fault element inside the Body. The faultcode says if the client or the server is at fault. |
| Why are REST responses easier to cache? | GET requests on resource URLs can be cached by browsers and CDNs. SOAP sends everything as POST. |
| When would you still use SOAP? | When a bank or insurer or government system only offers SOAP or when each message must be signed. |
| How do you call a SOAP service from a REST codebase? | Generate a client from the WSDL and hide it behind one adapter that exposes REST. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- REST is a style built on resources and HTTP methods and usually JSON.
- SOAP is a protocol where every message is an XML envelope sent by POST.
- SOAP has a strict WSDL contract and reports errors as a Fault.
- REST is smaller and easier to cache and works from any language.
- SOAP still lives in banks and insurers and older enterprise systems.
- Escape every XML value and hide SOAP behind one adapter.

The next lesson **REST vs RPC** compares designing around resources with designing around actions.
