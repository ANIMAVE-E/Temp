# Public vs Private vs Hybrid Cloud

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-public-vs-private-vs-hybrid-cloud

Kiara was the platform engineer for a diagnostics chain in Chennai with 30 collection labs across Tamil Nadu. Every lab report and scan lived on two servers in the head office: 9 TB of data on machines that were five years old. Every morning between 7 and 10 AM, about 40,000 patients tried to download their reports, and the portal crawled. Last month a failed disk controller took it down for three hours, and the call centre took 2,300 angry calls in a single day.

The vendor quoted ₹62 lakh to replace the servers. A cloud consultant said "just move everything to Google Cloud". The lab head warned that the blood analysers in each lab talked to the lab information system (LIS) over the local network and could not stop working just because the internet went down. Management gave Kiara one week to compare public, private and hybrid properly and come back with a number, not an opinion.

![Map of this topic. At the top is Public vs Private vs Hybrid Cloud. Below it are six parts: the three side by side, rent, own or mix. Cost and control, 5 year numbers and security. Compliance and speed, Indian rules, latency and spikes. The hybrid link, HA VPN and Cloud Router. Kiara's decision, lab reports for 30 labs. And interview questions, what they really ask.](../images/gcp-public-vs-private-vs-hybrid-cloud/1796026296853-4298582.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Three Side by Side

> 💡 **In one line**
> 
> Public cloud rents shared capacity from a provider, private cloud dedicates infrastructure to one organisation, and hybrid cloud connects the two so each workload runs where it fits best.

The previous topic introduced these models. This one puts them head to head on the six things a real decision depends on: cost, control, compliance, performance, scaling and the skills your team needs.

| Factor | Public cloud | Private cloud | Hybrid cloud |
|---|---|---|---|
| Upfront cost | Nothing to buy | Servers, storage, network, space | A smaller private footprint |
| Running cost | Monthly bill that follows usage | Power, support contracts, staff | Both, but each side is smaller |
| Scaling | Minutes, close to unlimited | Weeks, limited by hardware | Burst on the public side |
| Control | Provider runs the platform | Full control down to the hardware | Full where you need it |
| Works without internet | No | Yes, on the local network | The private side does |
| Skills | One cloud plus automation | Virtualisation, storage, hardware | Both plus networking |

> There is no winner in this table. There is only a best fit for each workload.

---

## 2. Cost: Capex, Opex and the 5 Year View

Private cloud is mostly **capex**: a large payment upfront for hardware you use for about five years. Public cloud is **opex**: a monthly bill. Comparing a ₹62 lakh quote with a ₹95,000 monthly estimate is meaningless until both are put on the same time frame. Kiara wrote a tiny script so everyone could see and change the assumptions.

```bash
#!/usr/bin/env bash
set -euo pipefail

years=5

private_capex=6200000
private_yearly=900000

public_monthly=95000

hybrid_capex=1800000
hybrid_yearly=300000
hybrid_monthly=55000

private_total=$(( private_capex + private_yearly * years ))
public_total=$(( public_monthly * 12 * years ))
hybrid_total=$(( hybrid_capex + hybrid_yearly * years + hybrid_monthly * 12 * years ))

echo "${years} year cost estimate in lakh rupees"
echo "Private, new servers:      $(( private_total / 100000 ))"
echo "Public, all on GCP:        $(( public_total / 100000 ))"
echo "Hybrid, small rack + GCP:  $(( hybrid_total / 100000 ))"
```

*tco.sh: yearly costs cover power, space, support and part of an engineer's time. Cloud figures came from the Google Cloud pricing calculator.*

```plaintext
5 year cost estimate in lakh rupees
Private, new servers:      107
Public, all on GCP:        57
Hybrid, small rack + GCP:  66
```

On cost alone, full public cloud wins. That surprised the management team, and it is a good lesson: the cheapest option is not automatically the right one. Kiara also flagged two costs that estimates often miss.

- **Network egress:** data leaving Google Cloud to the internet is charged per GB, so 40,000 report downloads a day must be in the estimate.
- **Idle private capacity:** hardware bought for the 7 AM peak sits mostly idle for the other 21 hours, but you pay for all 24.

---

## 3. Control and Security: Who Secures What

Security is not weaker in one model and stronger in another by default. What changes is who is responsible for each layer.

| Layer | Public cloud (Compute Engine) | Private cloud | Hybrid |
|---|---|---|---|
| Buildings and power | Google | You or your colocation provider | Split by side |
| Servers and hypervisor | Google | You | Split by side |
| Network firewall rules | You, with VPC firewall rules | You, with your firewalls | You, on both sides plus the link |
| Operating system patches | You | You | You |
| Identity and access | You, with Cloud IAM | You, with your directory | You, ideally one identity source |
| Data and encryption keys | You decide; Google encrypts at rest by default | You | You |

On GCP, data is encrypted at rest by default. Teams that want to hold the keys themselves can use **customer managed encryption keys** in Cloud KMS, which many compliance teams ask for.

---

## 4. Compliance and Data Residency in India

For Indian companies, the compliance question is usually about where personal data lives and who can access it.

- **DPDP Act 2023:** the Digital Personal Data Protection Act sets duties for anyone processing personal data of people in India, such as purpose limits, security safeguards and breach reporting.
- **RBI payment data rule:** since 2018 the Reserve Bank of India has required payment system data to be stored only in India.
- **Sector rules:** health, insurance and government bodies often add contract or audit requirements on top.

None of these rules ban public cloud. With GCP regions in Mumbai (`asia-south1`) and Delhi (`asia-south2`), data can stay in India. An organisation policy can stop anyone creating resources elsewhere.

```bash
gcloud resource-manager org-policies allow gcp.resourceLocations \
  in:asia-south1-locations in:asia-south2-locations \
  --project=labchain-reports
```

*Allow resources only in the Mumbai and Delhi regions for this project.*

> **Note**
> 
> Private cloud does not make you compliant on its own either. An unpatched server in your own rack with a shared admin password fails an audit just as fast as a public bucket.

---

## 5. Performance and Scaling

Performance has two parts: how close the compute is to the users and devices, and how fast you can add capacity.

- **Local devices:** machines on a factory floor or lab analysers on a LAN need the server nearby and working even when the internet link drops. This favours private or edge.
- **Internet users:** patients downloading reports from their phones are spread across the state, so a Mumbai region with Google's network serves them well.
- **Spikes:** a portal that needs 10 times the capacity for three hours a day is the classic public cloud case.

This is exactly where Kiara's two workloads split apart, and it shaped the final design below.

![Kiara's hybrid design in two rows. First row: lab analysers on the Chennai LAN send results to the LIS servers, which stay on premises and are highlighted in yellow, and they connect through HA VPN with two encrypted tunnels. Second row: reports land in Cloud Storage in asia-south1, also in yellow, then the Cloud Run portal, which scales for the 7 AM rush, serves them to patients, shown in black, who download reports.](../images/gcp-public-vs-private-vs-hybrid-cloud/1796026297537-809518176.png)

*Devices that need the local network stay private. Users on the internet get public cloud scale.*

---

## 6. Building the Hybrid Link

A hybrid design is only as reliable as the link between its halves. For Kiara, HA VPN was enough to start; Cloud Interconnect can come later if traffic grows. Here are the commands, with a single on premises device that has one public IP. The shared secret comes from an environment variable so it never lands in shell history.

```bash
gcloud compute vpn-gateways create ha-vpn-gw \
  --network=core-vpc --region=asia-south1

gcloud compute external-vpn-gateways create chennai-gw \
  --interfaces=0=203.0.113.10

gcloud compute routers create vpn-router \
  --network=core-vpc --region=asia-south1 --asn=65001

gcloud compute vpn-tunnels create tunnel-0 \
  --region=asia-south1 --vpn-gateway=ha-vpn-gw --interface=0 \
  --peer-external-gateway=chennai-gw --peer-external-gateway-interface=0 \
  --ike-version=2 --shared-secret="$VPN_SECRET" --router=vpn-router

gcloud compute routers add-interface vpn-router \
  --region=asia-south1 --interface-name=if-tunnel-0 \
  --vpn-tunnel=tunnel-0 --ip-address=169.254.0.1 --mask-length=30

gcloud compute routers add-bgp-peer vpn-router \
  --region=asia-south1 --peer-name=chennai-peer-0 \
  --interface=if-tunnel-0 --peer-ip-address=169.254.0.2 --peer-asn=65002
```

*Gateway, peer, Cloud Router, first tunnel, router interface and BGP peer. Repeat the last three steps for tunnel-1 with --interface=1 and 169.254.1.0/30 addresses.*

![HA VPN layout. Cloud Router, shown in black, runs BGP with ASN 65001 and controls the HA VPN gateway, in yellow, which has interfaces 0 and 1. tunnel-0 starts from interface 0 and tunnel-1 starts from interface 1. Both tunnels end at the on premises VPN device, in yellow, at 203.0.113.10 with ASN 65002.](../images/gcp-public-vs-private-vs-hybrid-cloud/1796026298336-908654350.png)

*Two tunnels from two gateway interfaces give the link a 99.99% availability SLA.*

Once the on premises side is configured, check both tunnels. The output below is from Cloud Shell after Kiara's network team finished the Chennai router.

```bash
gcloud compute vpn-tunnels list
gcloud compute vpn-tunnels describe tunnel-0 \
  --region=asia-south1 --format="value(status,detailedStatus)"
```

```plaintext
NAME      REGION       GATEWAY    PEER_ADDRESS
tunnel-0  asia-south1  ha-vpn-gw  203.0.113.10
tunnel-1  asia-south1  ha-vpn-gw  203.0.113.10
ESTABLISHED	Tunnel is up and running.
```

---

## 7. Kiara's Decision

Kiara presented the numbers and the constraints together, and recommended hybrid even though it cost more than full public cloud.

1. **Keep the LIS private:** two smaller servers for ₹18 lakh, so analysers keep working when the internet drops.
2. **Move reports to GCP:** 9 TB of reports and scans into a Cloud Storage bucket in `asia-south1`, with an org policy that keeps resources in India.
3. **Rebuild the portal on Cloud Run:** it scales out for the 7 AM rush and back down by noon.
4. **Serve files with signed URLs:** each patient gets a link that expires after 15 minutes.
5. **Link the two sides:** HA VPN with two tunnels syncs new reports from the LIS every few minutes.
6. **Review in a year:** revisit moving the LIS once the labs get dual internet links.

The extra ₹9 lakh over five years bought something the cheapest option could not: labs that keep testing samples during an internet outage. The next Monday morning, 41,000 patients downloaded reports with no slowdown, and the call centre had a quiet day.

> 💡 **What changed**
> 
> Kiara stopped asking which model is best and asked which constraint each workload has. Cost decided the portal, the local network decided the LIS, and the hybrid link joined them.

---

## 8. Common Myths

**✅ Pros**

- Reality: on a 5 year view, public cloud is often cheaper, but only after egress and support are counted.
- Reality: security depends on how each layer is run, not on which model you pick.
- Reality: Indian rules mostly care where data lives and how it is protected, and Indian regions help.
- Reality: hybrid adds a link to run and monitor, so choose it for a real constraint.

**❌ Cons**

- Myth: private cloud is always cheaper because you own the hardware.
- Myth: private cloud is always more secure than public cloud.
- Myth: Indian regulations forbid public cloud for sensitive data.
- Myth: hybrid is always the safe middle choice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Comparing a one time quote with a monthly bill | One option looks cheap or costly for the wrong reason | Compare total cost over the same 3 or 5 years |
| Leaving out egress in cloud estimates | The real bill is far higher than the plan | Estimate GB downloaded per month and price it |
| Sizing private hardware for average load | The system falls over at peak | Size for peak or burst the peak to public cloud |
| Putting secrets in command lines | Shared secrets end up in shell history | Read secrets from environment variables or Secret Manager |
| Ignoring offline needs | Local devices stop when the internet drops | Keep workloads that depend on the LAN close to them |

---

## 10. Interview Questions on This Topic

Interviewers love "which would you pick" questions because they show how you reason under constraints.

| Question | What a strong answer includes |
|---|---|
| Public vs private: which is cheaper? | Depends; compare total cost over years, include egress, staff and idle capacity |
| Is public cloud less secure? | No; shared responsibility, IAM, encryption, and who runs each layer |
| When is hybrid the right answer? | Real constraints like local devices, data rules or a gradual migration |
| How do you link on premises to GCP reliably? | HA VPN with two tunnels or Interconnect, Cloud Router with BGP |
| How do you keep data in India on GCP? | asia-south1 and asia-south2, resource location org policy, CMEK if needed |

#### A weak answer and a strong one

> Private cloud is more secure and public cloud is cheaper, so hybrid gives the best of both.

> It depends on each workload's constraints. For a diagnostics chain, I compared 5 year costs: public was ₹57 lakh, hybrid ₹66 lakh and new servers ₹107 lakh. Public was cheapest, but lab analysers needed the LIS on the local network, so we kept it private, moved reports to Cloud Storage in Mumbai with Cloud Run, and joined them with HA VPN.

The strong answer refuses the easy slogan, shows real numbers and explains why the cheapest option was not chosen.

---

## 11. Try This Today

Do your own comparison in about 30 minutes, at no cost.

- **Run the script:** save `tco.sh` from section 2, run `bash tco.sh`, and change the numbers for a system you know.
- **Price the cloud side:** open the Google Cloud pricing calculator and estimate two e2-standard-2 VMs and 1 TB of Cloud Storage in Mumbai.
- **Add egress:** add 500 GB of internet egress per month and see how much the total moves.
- **Decide:** write one line per workload saying public, private or hybrid, with the constraint that decided it.

---

## 12. Key Takeaways

- Public rents shared capacity, private dedicates it, and hybrid connects both.
- Compare costs over the same 3 or 5 years, including egress, staff and idle hardware.
- Security depends on who runs each layer, not on the model's name.
- Indian data rules can be met on GCP with Indian regions and location policies.
- Choose hybrid for a real constraint, and build its link with HA VPN or Interconnect.
- Next up is **IaaS, PaaS, SaaS**, which explains how much of the stack the provider manages in each service model, with GCP examples of each.
