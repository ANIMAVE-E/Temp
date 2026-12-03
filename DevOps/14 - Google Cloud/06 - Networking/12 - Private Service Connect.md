# Private Service Connect

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-private-service-connect

Atharv was the platform engineer at a health insurance startup in Pune that settled about 9,000 claims a day. Every claim needed a KYC check, and the KYC engine belonged to a sister company that ran it in its own Google Cloud organisation. The call path was clumsy. Atharv's claims service went out through Cloud NAT to the public internet, hit the partner's external load balancer, and got through only because the partner had allowlisted Atharv's two NAT IP addresses.

One Tuesday at 11 AM, Atharv added a third NAT IP to handle a traffic spike. The partner's allowlist did not know about it, so roughly a third of KYC calls started failing with 403 errors. In 25 minutes, 3,800 claims were stuck and the support team was flooded. A week later the partner's security audit said the public endpoint had to go. VPC Network Peering was the obvious idea, but both companies had built their VPCs on 10.0.0.0/16, and renumbering 140 VMs was weeks of risky work. Atharv needed a private path that did not care about overlapping ranges. That path is Private Service Connect.

![Map of this topic. At the top is Private Service Connect. Below it are six parts: what PSC is, a private IP for a service. Producer side, the attachment and NAT subnet. Consumer side, the endpoint. Google APIs endpoint, all-apis or vpc-sc. PSC versus peering, when to use which. And interview questions, what they really ask.](../images/gcp-private-service-connect/1796026728760-217258650.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Private Service Connect Actually Is

> 💡 **In one line**
> 
> Private Service Connect (PSC) lets a consumer reach a service in another VPC network, project or organisation, or a Google API, through an internal IP address inside the consumer's own VPC, with traffic staying on Google's network and the two networks never joined together.

The key idea is that PSC connects **a service**, not **a network**. With peering, two VPCs exchange routes and every VM can potentially talk to every other VM. With PSC, the consumer gets one IP address, say `10.20.0.50`, that leads to exactly one published service and nothing else.

Because the consumer only ever sees its own IP and the producer only ever sees addresses from its own NAT subnet, the two sides can use the same IP ranges. That is why PSC solved Atharv's 10.0.0.0/16 clash without touching a single VM.

Connections are one way. The consumer opens connections to the producer. The producer cannot start a connection back into the consumer's network through the endpoint, which is exactly what a security team wants to hear.

---

## 2. Producers, Consumers and the Pieces in Between

Every PSC setup has two roles. Learn these names, because they appear in the console, in `gcloud` and in interviews.

- **Service producer:** the team that runs the service. In Atharv's case, the partner's KYC team. Google is also a producer for its own APIs and for managed services such as Cloud SQL and AlloyDB.
- **Internal load balancer:** the producer puts the service behind an internal passthrough Network Load Balancer, an internal Application Load Balancer or an internal proxy Network Load Balancer.
- **PSC NAT subnet:** a producer subnet created with purpose `PRIVATE_SERVICE_CONNECT`. Traffic from consumers is translated to source addresses from this range, so backends see producer side IPs.
- **Service attachment:** the published face of the service. It points at the load balancer's forwarding rule and decides who may connect.
- **Service consumer:** the team that calls the service, here Atharv's claims platform.
- **PSC endpoint:** a forwarding rule in the consumer VPC with an internal IP address. Sending packets to this IP sends them to the service attachment.

![Architecture of the KYC setup. Top row: the claims app VM in the consumer VPC 10.0.0.0/16 sends traffic to the PSC endpoint, the address 10.20.0.50 in the consumer's own subnet, highlighted in yellow. The endpoint connects to the second row: the service attachment with its accept list and NAT subnet, highlighted in yellow, which forwards to the internal LB in the producer VPC, also 10.0.0.0/16, which sends traffic to the KYC backends shown in black, which see NAT source IPs.](../images/gcp-private-service-connect/1796026729584-620812778.png)

*Both VPCs use 10.0.0.0/16 and it does not matter, because neither side ever learns the other's routes.*

---

## 3. The Producer Side: Publishing a Service

These are the commands the partner's KYC team ran in their own project. The internal load balancer with the forwarding rule `kyc-ilb-fr` already existed in `asia-south1`.

#### Step 1: a NAT subnet for PSC

```bash
gcloud compute networks subnets create psc-nat-kyc \
  --network=producer-vpc \
  --region=asia-south1 \
  --range=10.100.0.0/24 \
  --purpose=PRIVATE_SERVICE_CONNECT
```

*This subnet cannot hold VMs. It exists only to supply source addresses for consumer traffic. Every connected consumer endpoint uses addresses from it, so size it for growth.*

#### Step 2: the service attachment

```bash
gcloud compute service-attachments create kyc-attachment \
  --region=asia-south1 \
  --producer-forwarding-rule=kyc-ilb-fr \
  --connection-preference=ACCEPT_MANUAL \
  --consumer-accept-list=insure-claims-prod=5 \
  --nat-subnets=psc-nat-kyc
```

*`ACCEPT_MANUAL` means only projects or networks on the accept list get in. The number after the equals sign is the connection limit for that project.*

#### Step 3: let NAT traffic reach the backends

```bash
gcloud compute firewall-rules create allow-psc-nat-to-kyc \
  --network=producer-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:8080 \
  --source-ranges=10.100.0.0/24 \
  --target-tags=kyc-backend
```

*Backends see the NAT subnet as the source, so the firewall must allow that range. Health check ranges need their own rule as with any internal load balancer.*

The partner then shared one string with Atharv, the attachment's URI: `projects/kyc-partner-prod/regions/asia-south1/serviceAttachments/kyc-attachment`.

---

## 4. The Consumer Side: Creating an Endpoint

On Atharv's side, two commands create the endpoint. The endpoint must be in the same region as the service attachment.

```bash
gcloud compute addresses create kyc-psc-ip \
  --region=asia-south1 \
  --subnet=claims-subnet \
  --addresses=10.20.0.50

gcloud compute forwarding-rules create kyc-psc-endpoint \
  --region=asia-south1 \
  --network=consumer-vpc \
  --address=kyc-psc-ip \
  --target-service-attachment=projects/kyc-partner-prod/regions/asia-south1/serviceAttachments/kyc-attachment
```

*Reserve an internal IP in an existing subnet, then create a forwarding rule that targets the partner's service attachment.*

Now check whether the producer accepted the connection. On a working setup the output looks like this.

```bash
gcloud compute forwarding-rules describe kyc-psc-endpoint \
  --region=asia-south1 \
  --format="value(IPAddress,pscConnectionStatus)"
```

```plaintext
10.20.0.50	ACCEPTED
```

If the project was not on the accept list, the status would be `PENDING` and packets would go nowhere. The producer can see every connection from their side too.

```bash
gcloud compute service-attachments describe kyc-attachment \
  --region=asia-south1 \
  --format="yaml(connectionPreference,connectedEndpoints)"
```

```plaintext
connectedEndpoints:
- consumerNetwork: https://www.googleapis.com/compute/v1/projects/insure-claims-prod/global/networks/consumer-vpc
  endpoint: https://www.googleapis.com/compute/v1/projects/insure-claims-prod/regions/asia-south1/forwardingRules/kyc-psc-endpoint
  pscConnectionId: '41537826104229892'
  status: ACCEPTED
connectionPreference: ACCEPT_MANUAL
```

![Connection approval flow from top to bottom. The consumer creates an endpoint, a forwarding rule pointing to the attachment. Its status starts as PENDING, shown in grey, because the attachment uses ACCEPT_MANUAL. A yellow accept list check asks whether the project is listed. If yes, the status becomes ACCEPTED, shown in black, and traffic flows through NAT. If no, it stays PENDING or becomes REJECTED and no packets reach the producer.](../images/gcp-private-service-connect/1796026730273-150247402.png)

*The producer stays in control. An endpoint is useless until the service attachment accepts it.*

#### A friendly name instead of an IP

Apps should not hard code `10.20.0.50`. A Cloud DNS private zone gives the endpoint a name that only Atharv's VPC can resolve.

```bash
gcloud dns managed-zones create kyc-partner-zone \
  --dns-name=kyc.partner.internal. \
  --visibility=private \
  --networks=consumer-vpc \
  --description="PSC endpoint for the KYC partner"

gcloud dns record-sets create api.kyc.partner.internal. \
  --zone=kyc-partner-zone \
  --type=A \
  --ttl=300 \
  --rrdatas=10.20.0.50

curl -s -w "\n%{http_code} %{time_total}s\n" http://api.kyc.partner.internal:8080/healthz
```

*Create the private zone, add an A record for the endpoint, then test from a VM in the consumer VPC.*

```plaintext
{"status":"ok"}
200 0.004213s
```

That response came from a claims VM in `asia-south1`; your timing will differ.

---

## 5. Endpoints for Google APIs

PSC has a second use that many teams meet first: reaching Google APIs such as Cloud Storage and BigQuery through an internal IP that you choose. You create a global internal address with purpose `PRIVATE_SERVICE_CONNECT`, and it must sit outside every subnet range in the VPC.

```bash
gcloud compute addresses create psc-googleapis-ip \
  --global \
  --purpose=PRIVATE_SERVICE_CONNECT \
  --addresses=10.255.255.254 \
  --network=consumer-vpc

gcloud compute forwarding-rules create pscapis \
  --global \
  --network=consumer-vpc \
  --address=psc-googleapis-ip \
  --target-google-apis-bundle=all-apis
```

*The forwarding rule name for a Google APIs endpoint must be short, lowercase letters and digits only, and start with a letter.*

| Bundle | What it reaches | Typical use |
|---|---|---|
| `all-apis` | Most Google APIs and services | General private access to Google APIs |
| `vpc-sc` | Only APIs supported by VPC Service Controls | Locked down projects inside a service perimeter |

With the Service Directory API enabled, Google creates DNS names under `p.googleapis.com` for the endpoint, such as `storage-pscapis.p.googleapis.com`. Many teams also add a private `googleapis.com` zone that points at the endpoint IP, so existing client libraries work with no code change. On premises systems connected through Cloud VPN or Cloud Interconnect can use the same endpoint.

---

## 6. PSC Compared With the Other Private Options

|  | Private Service Connect | VPC Network Peering | Private services access |
|---|---|---|---|
| What connects | One service to one endpoint IP | Two whole VPC networks | Your VPC to a Google managed service network |
| Overlapping IP ranges | Allowed | Not allowed | Allocated range must not overlap |
| Who starts connections | Consumer only | Both directions | Both directions |
| Approval | Producer accept or reject lists | Both admins create a peering | One time setup per VPC |
| Transitive routing | Not needed, endpoint is local | Not transitive | Not transitive |
| Good fit | Sharing a service across teams, orgs or SaaS customers | Two trusted networks that need broad access | Older setups for Cloud SQL, Memorystore and similar |

A simple rule of thumb: if the other side is a *service* with a clear owner, prefer PSC. If you truly need many VMs on both sides to talk freely, peering or a Shared VPC is the better fit.

---

## 7. Atharv's Migration, Done Properly

Atharv moved KYC traffic off the public internet in one afternoon, with zero downtime.

1. **Agree on the contract:** the partner created `kyc-attachment` with `ACCEPT_MANUAL` and put `insure-claims-prod` on the accept list with a limit of 5.
2. **Create the endpoint:** Atharv reserved `10.20.0.50` and created `kyc-psc-endpoint` pointing at the attachment.
3. **Confirm acceptance:** `pscConnectionStatus` showed `ACCEPTED` within a minute.
4. **Add DNS:** a private zone mapped `api.kyc.partner.internal` to the endpoint.
5. **Shift traffic gradually:** a config flag sent 10% of calls to the new hostname, then 50%, then 100% over two hours while error rates stayed flat.
6. **Close the old door:** the partner deleted the public load balancer and the IP allowlist, and Atharv removed the extra NAT IPs.

> 💡 **What changed**
> 
> Nothing was renumbered and no routes were shared. The partner kept full control through the accept list, Atharv got one stable private IP, and adding NAT addresses can never break KYC calls again because the partner no longer cares about Atharv's public IPs.

The next month the claims app handled a 2.5 times traffic spike during a monsoon related claims surge. KYC calls stayed under 10 ms and not a single 403 appeared.

---

## 8. Common Myths

**✅ Pros**

- Reality: PSC works across projects and even across organisations, as long as the producer accepts the consumer.
- Reality: overlapping IP ranges are fine because the producer sees NAT addresses and the consumer sees its own endpoint IP.
- Reality: PSC also reaches Google APIs and managed services like Cloud SQL and AlloyDB, not just your own services.
- Reality: the producer cannot open connections into the consumer VPC through an endpoint.

**❌ Cons**

- Myth: PSC only works between VPCs in the same project.
- Myth: you must fix overlapping ranges before you can connect privately.
- Myth: PSC is only for third party SaaS vendors.
- Myth: connecting with PSC exposes your whole VPC to the producer.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No firewall rule for the NAT subnet | Endpoint shows ACCEPTED but every request times out | Allow the PSC NAT range to the backends on the service port |
| Using ACCEPT_AUTOMATIC for a private service | Any project that knows the URI can connect | Use ACCEPT_MANUAL with an accept list |
| Endpoint in a different region | Creation fails or the endpoint cannot reach the attachment | Create the endpoint in the attachment's region |
| Tiny NAT subnet | New consumers cannot connect once addresses run out | Plan the NAT subnet size for future consumers |
| Hard coding the endpoint IP in apps | Every IP change needs a redeploy | Use a Cloud DNS private zone name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Private Service Connect? | Private IP endpoint in the consumer VPC that leads to one service, traffic stays on Google's network |
| PSC vs VPC peering? | Service level vs network level, overlapping ranges allowed, one way connections, producer approval |
| What is a service attachment? | Producer resource pointing to an internal load balancer, with connection preference and NAT subnets |
| Why does the producer need a NAT subnet? | Consumer traffic is translated to those addresses so backends see producer side IPs |
| Endpoint shows ACCEPTED but requests time out. Why? | Producer firewall missing the NAT range, backend health, wrong port or DNS |

#### A weak answer and a strong one

> PSC is a way to connect two VPCs privately, like peering but newer.

> PSC publishes a single service, not a network. The producer puts the service behind an internal load balancer and a service attachment with an accept list and a NAT subnet. The consumer creates an endpoint, which is a forwarding rule with a local internal IP. Ranges can overlap and only the consumer can start connections. I used it to move a partner KYC API off the public internet when both VPCs were on 10.0.0.0/16.

The strong answer names the real resources, explains why overlap is fine and ends with a real use.

---

## 11. Try This Today

You can build a full producer and consumer setup in one project using two VPCs with the same range. Use the Google Cloud free trial credit and delete everything within an hour so the cost stays tiny.

- **Create two VPCs:** `producer-vpc` and `consumer-vpc`, each with a `10.0.0.0/24` subnet in `asia-south1`, to prove overlap works.
- **Producer:** run a small nginx VM, put it behind an internal passthrough Network Load Balancer, add a PSC NAT subnet and a service attachment with `ACCEPT_MANUAL`.
- **Consumer:** reserve an internal IP and create an endpoint that targets your attachment, then check `pscConnectionStatus`.
- **Break it on purpose:** remove your project from the accept list and watch the status change, then delete the NAT firewall rule and see requests time out.
- **Clean up:** delete the endpoint, the attachment, the load balancer and the VMs.

---

## 12. Key Takeaways

- Private Service Connect gives a consumer one internal IP that leads to one service, not to a whole network.
- The producer publishes a service attachment in front of an internal load balancer, with a NAT subnet and accept lists.
- The consumer creates an endpoint forwarding rule and checks pscConnectionStatus for ACCEPTED.
- Overlapping IP ranges are fine and only the consumer can start connections.
- PSC endpoints also reach Google APIs through the all-apis or vpc-sc bundles.
- Next up is **Private Google Access**, which lets VMs with no external IP reach Google APIs using the default Google routes, without creating any endpoint.
