# Blue-Green Deployment

*CI/CD › Deployment Strategies*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-blue-green-deployment

Om was a DevOps engineer at an insurance tech company in Pune. The policy renewal portal ran as 6 pods on Amazon EKS, and every release went out at 11 PM with a maintenance banner and about 20 minutes of downtime. Nobody liked it, but it was predictable.

Then came the night of release v3.7. The new build had a broken payment gateway callback. Payments were taken, but policies stayed in a pending state. By the time the team noticed, rolling back meant rebuilding and redeploying the old version, and that took 47 minutes. Around 2,100 customers had paid without getting a renewed policy, and the support team spent two days fixing records by hand. In the review, the CTO asked a simple question: why can we not just switch back to the old version in seconds? Om went looking for an answer, and found blue-green deployment.

![Map of this topic. A black header node reads Blue-Green Deployment and points to six parts. The core idea, two full environments. The switch, one change moves traffic. How the pieces fit, router, blue and green. Cloud platforms, ALB, ECS and App Service. On Kubernetes, labels and a Service. Interview questions, what they really ask.](../images/ci-cd-blue-green-deployment/1796024612051-488402094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Blue-Green Deployment Actually Is

> 💡 **In one line**
> 
> Blue-green deployment runs two identical production environments, sends all live traffic to one of them, deploys the new version to the other, and then moves all traffic across in a single switch that can be reversed just as fast.

Think of a wedding hall with two identical stages. The ceremony runs on the blue stage while the decorators prepare the green stage for the reception. When green is ready and checked, guests simply walk across. If the sound system on green fails, everyone walks back. Nobody waits for a stage to be rebuilt.

- **Blue:** the environment serving users right now.
- **Green:** the identical environment where the new version is installed and tested.
- **Router:** the single place that decides which colour gets traffic: a load balancer, a Kubernetes Service or DNS.
- **Switch:** changing the router so all traffic goes to the other colour.

The colours are only labels. After a successful release green is live and blue becomes the idle side for the next release.

---

## 2. How the Pieces Fit

![Blue-green architecture from top to bottom. Users reach renew.example.com. The black router node, a Kubernetes Service or load balancer, sends live traffic to Blue, version 3.7.2 with 6 pods, which is live. A dashed arrow labelled after the switch points to Green, version 3.8.0 with 6 pods, idle and highlighted in yellow. Both Blue and Green connect to one grey shared database whose schema must work for both versions.](../images/ci-cd-blue-green-deployment/1796024612895-566837405.png)

*Only the router changes during a release. Both colours talk to the same database.*

Three things make this work. Both environments must be truly identical in size and configuration, or green will behave differently under real load. The router must switch quickly and reliably. And the database, which is usually shared, must accept both versions at once, because during testing and right after the switch both colours may be connected.

---

## 3. Blue-Green on Kubernetes: Two Deployments, One Service

Kubernetes has no built in blue-green strategy for Deployments, but labels make it simple. Om created two Deployments that differ only in a `color` label, a live Service that selects one colour, and a preview Service that always points at the idle colour for testing.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: renewal-green
spec:
  replicas: 6
  selector:
    matchLabels:
      app: renewal
      color: green
  template:
    metadata:
      labels:
        app: renewal
        color: green
    spec:
      containers:
        - name: renewal
          image: registry.example.com/renewal:3.8.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: renewal
spec:
  selector:
    app: renewal
    color: blue
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: renewal-preview
spec:
  selector:
    app: renewal
    color: green
  ports:
    - port: 80
      targetPort: 8080
```

*renewal.yaml, the green Deployment, the live Service on blue and a preview Service on green. renewal-blue is the same Deployment with color: blue.*

- **color label:** the only difference between the two Deployments. The Service selector picks a colour.
- **renewal Service:** what the Ingress and users hit. Changing its selector is the switch.
- **renewal-preview Service:** lets the team and automated tests reach green before any customer does.
- **readinessProbe:** green pods join a Service only after `/healthz` returns 200.

---

## 4. The Switch and the Rollback

![Release flow in two rows. First row: deploy to green while blue still serves users. Smoke test green through the preview URL, in yellow. Switch the router with one selector change, also yellow. Second row: watch metrics, errors and latency. Keep blue warm as the instant rollback path. Blue becomes idle and the next release goes there, shown in black as the final outcome.](../images/ci-cd-blue-green-deployment/1796024613598-760894916.png)

*Test before the switch, watch after it, and keep the old side running until you are sure.*

Om wrote a small script that the pipeline calls with the target colour. It refuses to switch unless green is fully rolled out and passes five smoke checks.

```bash
#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:?usage: switch.sh blue|green}"
PREVIEW_URL="https://preview.renew.example.com/healthz"

kubectl rollout status "deployment/renewal-${TARGET}" --timeout=300s

for i in 1 2 3 4 5; do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$PREVIEW_URL")
  echo "smoke test ${i}: HTTP ${code}"
  if [ "$code" != "200" ]; then
    echo "smoke test failed, live traffic not switched"
    exit 1
  fi
done

kubectl patch service renewal \
  -p "{\"spec\":{\"selector\":{\"app\":\"renewal\",\"color\":\"${TARGET}\"}}}"
kubectl get service renewal -o jsonpath='{.spec.selector.color}{"\n"}'
```

*switch.sh, checked with shellcheck. Run it as ./switch.sh green.*

A successful run against the cluster prints this; timings will differ.

```plaintext
deployment "renewal-green" successfully rolled out
smoke test 1: HTTP 200
smoke test 2: HTTP 200
smoke test 3: HTTP 200
smoke test 4: HTTP 200
smoke test 5: HTTP 200
service/renewal patched
green
```

Rollback is the same script with the other colour: `./switch.sh blue`. Because blue pods are still running and warm, traffic moves back in a second or two. That is the whole point. Existing keep alive connections may stay on the old pods for a short while, so give the old side a minute before scaling it down.

> **Note**
> 
> Do not scale blue to zero right after the switch. Om keeps it running for 30 minutes, the window in which most bad releases show up, then scales it down to save cost.

---

## 5. Blue-Green on Cloud Platforms and Tools

Most platforms have a ready made way to do the switch. The idea is identical; only the router changes.

| Platform or tool | How the switch happens | Rollback |
|---|---|---|
| AWS Application Load Balancer | Listener forwards to the green target group instead of blue | Point the listener back at blue |
| Amazon ECS | Built in blue/green strategy, or AWS CodeDeploy on older setups | Automatic on failed alarms or lifecycle hooks |
| AWS Elastic Beanstalk | Swap environment URLs between two environments | Swap the URLs again |
| Azure App Service | Swap a staging deployment slot with production | Swap the slots back |
| Argo Rollouts on Kubernetes | blueGreen strategy with activeService and previewService | kubectl argo rollouts undo or abort |
| DNS records | Change the record to the green address | Slow, because resolvers cache by TTL |

On an ALB the switch is one AWS CLI call. The ARNs come from your own account.

```bash
aws elbv2 modify-listener --listener-arn "$LISTENER_ARN" --default-actions Type=forward,TargetGroupArn="$GREEN_TG_ARN"
```

*Every new connection now goes to the green target group.*

Argo Rollouts turns the Kubernetes pattern into one object and handles the selector switch and the delayed scale down for you.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: renewal
spec:
  replicas: 6
  selector:
    matchLabels:
      app: renewal
  template:
    metadata:
      labels:
        app: renewal
    spec:
      containers:
        - name: renewal
          image: registry.example.com/renewal:3.8.0
  strategy:
    blueGreen:
      activeService: renewal
      previewService: renewal-preview
      autoPromotionEnabled: false
      scaleDownDelaySeconds: 1800
```

*With autoPromotionEnabled false, a person or a pipeline step promotes green after testing. Old pods stay for 1800 seconds.*

---

## 6. The Hard Part: Databases and State

Switching stateless pods is easy. Data is where blue-green gets serious, because blue and green almost always share one database.

- **Backward compatible schema:** green's migration must not break blue. Add columns and tables; remove old ones in a later release once blue no longer needs them.
- **Sessions:** keep user sessions in Redis or a signed cookie, not in pod memory, or users get logged out at the switch.
- **Background jobs:** make sure only one colour runs scheduled jobs and queue consumers, or payments can be processed twice.
- **Cost:** you pay for double capacity during the release window. That is the price of instant rollback.

Om's v3.7 incident would have been worse with a careless migration. A rollback to blue only helps if blue can still read the data green has written.

---

## 7. Om's Release Night, Replayed

Release v3.8.0 went out at 4 PM on a weekday, with no banner and no downtime.

1. **Deploy to green:** the pipeline applies renewal-green with image 3.8.0 while blue serves users.
2. **Test privately:** automated checks and a QA engineer run a full renewal against the preview URL.
3. **Switch:** ./switch.sh green moves all traffic in about two seconds.
4. **Watch:** for 30 minutes the team watches payment callback success and error rates in Grafana.
5. **Roll back if needed:** one command, ./switch.sh blue, with blue still warm.
6. **Clean up:** after 30 quiet minutes blue scales to zero and waits for the next release.

Three weeks later a release did break the callback again. This time the alert fired at minute four, Om ran the switch back, and only 38 renewals needed a retry instead of 2,100.

> 💡 **What changed**
> 
> Releases stopped being events. The old version stays alive next to the new one, so going back is a router change, not a rebuild.

---

## 8. Common Myths

**✅ Pros**

- Reality: rollback is instant only while the old environment is still running and the database is compatible.
- Reality: blue and green usually share one database, so schema changes need care.
- Reality: a load balancer or Service switch is near instant; DNS switches are slowed by caching.
- Reality: the switch moves all users at once, so a bug reaches everyone. Canary limits that.

**❌ Cons**

- Myth: blue-green always gives instant rollback, no matter what.
- Myth: each colour has its own separate database.
- Myth: changing a DNS record switches every user immediately.
- Myth: blue-green removes all release risk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Green is smaller than blue | Green falls over under full traffic | Give both colours the same size and config |
| Destructive migration before the switch | Blue breaks, so rollback fails | Expand now, contract in a later release |
| Scaling blue to zero at once | No warm environment to roll back to | Keep blue running for a watch window |
| Switching with DNS | Some users stay on old IPs for minutes | Switch at the load balancer or Service |
| Both colours run cron jobs | Duplicate emails or double charges | Run jobs from only the live colour |
| No preview testing | The first real test is on customers | Smoke test green through a preview route |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is blue-green deployment? | Two identical environments, one router switch, instant rollback |
| How would you do it on Kubernetes? | Two Deployments with a colour label, patch the Service selector, or Argo Rollouts |
| How do you handle the database? | Shared database, backward compatible migrations, expand and contract |
| Blue-green vs rolling? | Blue-green costs double for a while but reverts instantly and never mixes versions for users |
| Blue-green vs canary? | Blue-green moves all traffic at once; canary moves a small share first |

#### A weak answer and a strong one

> Blue-green means we have two servers and we switch between them when we deploy.

> Blue-green runs two identical environments behind one router. We deploy to the idle colour, test it through a preview route, then switch the load balancer or the Kubernetes Service selector in one step. The old colour stays warm for about 30 minutes so rollback is a single command. The catch is the shared database, so migrations must be backward compatible. After we moved to it, a broken payment release was reverted in four minutes instead of 47.

The strong answer explains the router, the testing step, the rollback window and the database catch, then gives a real number.

---

## 11. Try This Today

Practise the whole pattern free on kind or minikube in about 30 minutes.

- **Create:** two Deployments, web-blue with `nginx:1.27` and web-green with `nginx:1.28`, each labelled app: web and a color.
- **Expose:** a Service named web whose selector includes color: blue, then `kubectl port-forward service/web 8080:80`.
- **Check:** `curl -sI localhost:8080 | grep Server` shows nginx/1.27.x.
- **Switch:** patch the selector to green, restart the port-forward, and the same curl shows nginx/1.28.x. Patch it back to practise rollback.

---

## 12. Key Takeaways

- Blue-green keeps two identical environments and moves all traffic with a single router change.
- Rollback is instant only while the old colour is still running and the data is compatible.
- On Kubernetes, a colour label and a Service selector patch are enough; Argo Rollouts automates it.
- Switch at a load balancer or Service, not DNS, and test green through a preview route first.
- It costs double capacity during the release, and every user moves at once.
- Next up is **Canary Deployment**, which sends a small share of real traffic to the new version first and grows it only when metrics look healthy.
