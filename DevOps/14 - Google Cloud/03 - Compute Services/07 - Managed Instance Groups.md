# Managed Instance Groups

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-managed-instance-groups

Nitya was an SRE at an insurance tech company in Chennai. The policy renewal API ran on six Compute Engine VMs in the Mumbai region, created by hand and placed behind a load balancer. One night at 3:40 AM, the VM in zone asia-south1-b crashed after its Java process ran out of memory and took the box down with it. The load balancer did its job and stopped sending traffic there, but nothing brought the VM back. Nobody noticed until 9 AM.

For five hours the other five VMs carried everything at about 90% CPU. The p99 latency of renewal payments went from 300 ms to over 4 seconds, and about 1,100 payments timed out. The same week, a Tuesday deploy meant SSHing into all six VMs one by one, which took 90 minutes, and a bad config file reached all six before anyone saw the errors. Nitya did not need more VMs. Nitya needed the VMs to look after themselves, which is exactly what a managed instance group does.

![Map of this topic. At the top is Managed Instance Groups in a black box. Below it are six parts: what a MIG is, a self managing fleet. Zonal or regional, one zone or three. Creating one, gcloud step by step. Autohealing, where health checks recreate VMs. Rolling updates with canary, surge and rollback. And interview questions, what they really ask.](../images/gcp-managed-instance-groups/1796026799985-488872554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Managed Instance Group Is

> 💡 **In one line**
> 
> A managed instance group (MIG) is a Compute Engine resource that creates and runs a set of identical VMs from one instance template, keeps their number at a target size, recreates VMs that crash or fail health checks, and rolls out new template versions gradually.

You stop managing VMs and start managing a **desired state**: this template, this many VMs, in these zones. The MIG keeps comparing what you asked for with what actually exists and fixes any gap. Delete a VM by mistake and a new one appears. A host fails and the VM comes back on healthy hardware.

MIGs are also the base for other features. Autoscaling changes the target size based on load, and load balancers send traffic to a MIG as a backend. The MIG itself has no extra charge; you pay for the VMs it runs.

> With a MIG you describe the fleet once, and Google Cloud keeps it that way at 3:40 AM.

---

## 2. How a MIG Keeps Its Promise

![Two white boxes at the top, the instance template, what each VM looks like, and the target size, how many VMs, six, both point to a yellow box: the MIG controller, which compares wanted with actual. It points to six VMs in three zones, asia-south1 a, b and c. The VMs are probed by a health check, GET /healthz every 10 seconds. When a VM fails three times, a black box: recreate that VM, same name, fresh from the template.](../images/gcp-managed-instance-groups/1796026800909-739993980.png)

*The template says what, the target size says how many, and the health check says whether each VM is really working.*

- **Instance template:** the recipe for every VM. The MIG names VMs from a base name plus a random suffix, like `policy-api-3k9d`.
- **Target size:** how many VMs should exist. You set it, or an autoscaler sets it for you.
- **Health check:** an HTTP, HTTPS or TCP probe. A running VM whose app does not answer counts as unhealthy.
- **Recreate:** an unhealthy VM is deleted and created again from the template, keeping its name. Anything stored only on its boot disk is lost, so stateless apps fit best.

For apps that must keep their disks or IP addresses, such as a self hosted database, a **stateful MIG** can preserve chosen disks, metadata and IPs when it recreates a VM. Most web and API tiers use the normal stateless kind.

---

## 3. Zonal or Regional, and Unmanaged Groups

The first choice when creating a MIG is where its VMs live.

|  | Unmanaged instance group | Zonal MIG | Regional MIG |
|---|---|---|---|
| VMs | Any VMs you add by hand | Identical, from a template | Identical, from a template |
| Placement | One zone | One zone | Spread across zones, usually 3 |
| Autohealing and rolling updates | No | Yes | Yes |
| Survives a zone outage | No | No | Yes, other zones keep serving |
| Maximum size | 2,000 VMs | 1,000 VMs | 2,000 VMs |
| Good for | Old or mixed VMs behind a load balancer | Batch jobs, zone pinned workloads | Production web and API tiers |

For anything customer facing, start with a **regional** MIG. Nitya's crash would have hurt far less with six VMs spread as two per zone, and it removes the single zone risk you met in the Zones topic.

---

## 4. Creating a MIG Step by Step

This assumes the template `policy-api-v1` already exists, built as in the Instance Templates topic, with the network tag `policy-api` and an app listening on port 8080.

#### 1. Let Google's health checkers in

```bash
gcloud compute firewall-rules create allow-gcp-health-checks \
  --network=default \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:8080 \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --target-tags=policy-api
```

*Health check probes come from these two Google ranges. Without this rule every VM looks unhealthy.*

#### 2. Create a health check

```bash
gcloud compute health-checks create http web-hc \
  --port=8080 \
  --request-path=/healthz \
  --check-interval=10s \
  --timeout=5s \
  --healthy-threshold=2 \
  --unhealthy-threshold=3
```

*Three failures in a row, about 30 seconds, mark a VM unhealthy.*

#### 3. Create the regional MIG with autohealing

```bash
gcloud compute instance-groups managed create policy-api-mig \
  --region=asia-south1 \
  --template=policy-api-v1 \
  --size=6 \
  --base-instance-name=policy-api \
  --health-check=web-hc \
  --initial-delay=180

gcloud compute instance-groups managed set-named-ports policy-api-mig \
  --region=asia-south1 \
  --named-ports=http:8080
```

*The named port lets a load balancer backend refer to port 8080 by the name http.*

#### 4. See what the MIG built

```bash
gcloud compute instance-groups managed list-instances policy-api-mig \
  --region=asia-south1
```

A few minutes after creation the output looks like this; your VM suffixes will differ.

```plaintext
NAME             ZONE           STATUS   HEALTH_STATE  ACTION  INSTANCE_TEMPLATE  VERSION_NAME  LAST_ERROR
policy-api-3k9d  asia-south1-a  RUNNING  HEALTHY       NONE    policy-api-v1
policy-api-x7q2  asia-south1-a  RUNNING  HEALTHY       NONE    policy-api-v1
policy-api-m4tz  asia-south1-b  RUNNING  HEALTHY       NONE    policy-api-v1
policy-api-p8wn  asia-south1-b  RUNNING  HEALTHY       NONE    policy-api-v1
policy-api-c2hv  asia-south1-c  RUNNING  HEALTHY       NONE    policy-api-v1
policy-api-r6jb  asia-south1-c  RUNNING  HEALTHY       NONE    policy-api-v1
```

Two VMs per zone, all from the same template. To change the count by hand, run `gcloud compute instance-groups managed resize policy-api-mig --size=8 --region=asia-south1`. Automatic sizing is the next topic.

---

## 5. Autohealing: VMs That Fix Themselves

Autohealing is the health check from step 2 attached to the MIG. If an app hangs while the VM stays up, the MIG still notices, because the check asks the app itself. Here is what you see a minute after stopping the app on one VM to test it.

```plaintext
NAME             ZONE           STATUS    HEALTH_STATE  ACTION      INSTANCE_TEMPLATE  VERSION_NAME  LAST_ERROR
policy-api-m4tz  asia-south1-b  STOPPING  UNHEALTHY     RECREATING  policy-api-v1
```

The `--initial-delay=180` flag matters more than it looks. It gives each new VM three minutes to boot and run its startup script before health checks count. Set it too short and the MIG recreates VMs that were simply still starting, in an endless loop.

> **Note**
> 
> Autohealing health checks and load balancer health checks do different jobs. The load balancer check decides where traffic goes. The autohealing check decides whether a VM gets recreated. Many teams use a slightly more patient check for autohealing, so a brief slowdown does not trigger a mass recreate.

---

## 6. Rolling Updates and Canaries

Instead of SSHing into six VMs, you tell the MIG to move to a new template, and it replaces VMs in a controlled way.

![Top row from left to right: six VMs on v1, stable today. A yellow canary box, one VM moves to v2. Watch for an hour, errors and latency. Second row: a yellow box, roll v2 to all with surge 3 and unavailable 0, then a black box, six VMs on v2 with v1 ready for rollback.](../images/gcp-managed-instance-groups/1796026801693-227995154.png)

*A canary first, then a full rollout that never drops below full capacity.*

```bash
gcloud compute instance-groups managed rolling-action start-update policy-api-mig \
  --region=asia-south1 \
  --version=template=policy-api-v1 \
  --canary-version=template=policy-api-v2,target-size=1
```

*Step one: one VM runs v2, five stay on v1.*

```bash
gcloud compute instance-groups managed rolling-action start-update policy-api-mig \
  --region=asia-south1 \
  --version=template=policy-api-v2 \
  --max-surge=3 \
  --max-unavailable=0

gcloud compute instance-groups managed wait-until policy-api-mig \
  --version-target-reached \
  --region=asia-south1
```

*Step two: move everyone to v2, then wait until the rollout finishes.*

- **max-surge:** how many extra VMs the MIG may create above target size during the update. Higher means faster.
- **max-unavailable:** how many VMs may be out of service at once. Zero means capacity never drops.
- **Regional rule:** for a regional MIG, a fixed surge or unavailable value must be 0 or at least the number of zones, which is why the example uses 3.
- **Rollback:** run `start-update` again with `--version=template=policy-api-v1`. It is just another rolling update.

There are two more rolling actions worth knowing: `rolling-action replace` recreates all VMs on the same template, and `rolling-action restart` restarts them in place. Both are handy after fixing something outside the template, like a secret in Secret Manager.

---

## 7. MIGs in Terraform

In production the health check and MIG live in code next to the template. This uses the template resource from the Instance Templates topic.

```hcl
resource "google_compute_health_check" "web" {
  name                = "web-hc"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port         = 8080
    request_path = "/healthz"
  }
}

resource "google_compute_region_instance_group_manager" "web" {
  name               = "policy-api-mig"
  region             = "asia-south1"
  base_instance_name = "policy-api"
  target_size        = 6

  version {
    name              = "primary"
    instance_template = google_compute_instance_template.web.self_link_unique
  }

  named_port {
    name = "http"
    port = 8080
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.web.id
    initial_delay_sec = 180
  }

  update_policy {
    type                  = "PROACTIVE"
    minimal_action        = "REPLACE"
    max_surge_fixed       = 3
    max_unavailable_fixed = 0
  }
}
```

*Passes terraform fmt and terraform validate with the hashicorp/google provider.*

Changing anything in the template makes Terraform create a new template, and the MIG's `version` block points at it. Because `update_policy` is `PROACTIVE`, the MIG then rolls VMs to the new version using the surge and unavailable settings, so one `terraform apply` becomes a safe rolling deploy.

---

## 8. Nitya's Night, Replayed Properly

Nitya moved the renewal API to a MIG over one sprint. This is the order it happened in.

1. **Health endpoint:** asked the app team for `/healthz` that checks the database connection, not just returns 200.
2. **Template:** captured the app setup in `policy-api-v1` with a startup script and the `policy-api` tag.
3. **Firewall and check:** opened port 8080 to 35.191.0.0/16 and 130.211.0.0/22 and created `web-hc`.
4. **Regional MIG:** six VMs across three zones with `--initial-delay=180`, then swapped it in as the load balancer backend.
5. **Test the healing:** killed the Java process on one VM during office hours. The MIG recreated it in about four minutes, with no alert needed.
6. **New deploy routine:** canary one VM, watch dashboards for an hour, then full update with surge 3 and unavailable 0.

> 💡 **What changed**
> 
> Nitya stopped being the thing that keeps servers alive. The MIG compares the desired state with reality every moment, so a crashed VM at 3:40 AM is replaced in minutes instead of hours, and a bad release reaches one VM instead of six.

A month later the same memory bug crashed a VM at night. The MIG recreated it in under five minutes, latency barely moved and no payments failed. Deploys dropped from 90 minutes of SSH to one command and a coffee.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the MIG itself is free; you pay only for its VMs.
- Reality: autohealing recreates VMs, so anything stored only on a VM's disk can be lost.
- Reality: health checks test the app, so a hung app on a running VM is still caught.
- Reality: a regional MIG spreads VMs across zones and survives a zone outage.

**❌ Cons**

- Myth: managed instance groups cost extra on top of the VMs.
- Myth: autohealing repairs a VM and keeps all its local data.
- Myth: if the VM status says RUNNING, the app must be fine.
- Myth: a MIG in one zone is enough for high availability.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No firewall rule for health check ranges | Every VM shows UNHEALTHY and keeps getting recreated | Allow 35.191.0.0/16 and 130.211.0.0/22 on the app port |
| Initial delay shorter than boot time | VMs are recreated before the app starts | Set it longer than the slowest real boot |
| Health check that only returns 200 | Broken VMs stay in service | Check real dependencies in /healthz |
| Full rollout with no canary | A bad release hits every VM at once | Use --canary-version with a small target size |
| max-unavailable above 0 at peak | Capacity drops while users are busy | Use surge with unavailable 0 |

---

## 10. Interview Questions on This Topic

MIGs are a favourite in GCP interviews because they connect templates, health checks, load balancing and autoscaling.

| Question | What a strong answer includes |
|---|---|
| What is a MIG? | Identical VMs from a template, target size, autohealing, rolling updates |
| Zonal vs regional MIG? | One zone vs spread across zones; regional survives a zone outage |
| How does autohealing work? | Health check on the app, initial delay, unhealthy VM recreated from the template |
| How do you deploy safely? | New template, canary version, then rolling update with surge and unavailable 0 |
| Why are VMs stuck UNHEALTHY? | Firewall for 35.191.0.0/16 and 130.211.0.0/22, wrong port, short initial delay |

#### A weak answer and a strong one

> A MIG is a group of VMs that can scale. Google manages them for you.

> A MIG runs identical VMs from an instance template and keeps them at a target size. I use regional MIGs for production so the VMs spread across three zones. Autohealing uses a health check on a real /healthz endpoint with an initial delay longer than boot time, and unhealthy VMs are recreated from the template. For deploys I create a new template, send it to one VM as a canary, then run a rolling update with max surge 3 and max unavailable 0, and roll back by pointing at the old template.

The strong answer covers placement, healing and updates, and includes numbers that show hands on experience. It also opens the door to autoscaling, which is the natural next question.

---

## 11. Try This Today

About 30 minutes. Use e2-micro VMs in us-central1 and delete everything after; the free tier covers one e2-micro, so two or three for half an hour cost only a few rupees.

- **Build:** a template with an nginx startup script, a health check on port 80 and a firewall rule for the two health check ranges.
- **Create:** a zonal MIG of size 2 with `--health-check` and `--initial-delay=120`, then run `list-instances` until both are HEALTHY.
- **Break it:** SSH into one VM, run `sudo systemctl stop nginx` and watch `list-instances` show UNHEALTHY and then RECREATING.
- **Clean up:** delete the MIG, the template, the health check and the firewall rule.

---

## 12. Key Takeaways

- A MIG runs identical VMs from one template and keeps them at a target size.
- Regional MIGs spread VMs across zones and are the default for production.
- Autohealing recreates VMs that fail an app level health check after the initial delay.
- Rolling updates with a canary, max surge and max unavailable 0 make deploys safe and reversible.
- Health check probes come from 35.191.0.0/16 and 130.211.0.0/22, so the firewall must allow them.
- Next up is **Autoscaling**, which lets the MIG change its own target size based on CPU, load balancer traffic or schedules.
