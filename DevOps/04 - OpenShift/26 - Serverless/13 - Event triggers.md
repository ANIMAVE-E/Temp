# Event triggers

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-event-triggers

Aarav worked on the claims platform of a general insurance company in Pune. Every claim moved through a Knative broker: `claims.submitted`, `claims.updated`, `claims.approved`, `claims.rejected` and a few more. Under deadline pressure, the team had connected each of its seven services to the broker with a trigger that had no filter at all. Every service received every event and threw away what it did not need with an `if` statement.

It held up until the monsoon. After heavy rain in Mumbai, motor claims jumped to about 1.4 million events a day. The fraud scoring service needed only the 60,000 submitted claims, but it received all 1.4 million and scaled to 25 pods just to ignore most of them. Then one Tuesday the claim enricher started replying to `claims.updated` events with another `claims.updated` event. Its own trigger matched the reply, and in 20 minutes the broker carried 400,000 events that nobody had asked for. Kafka disk alarms went off and claims stopped moving. Aarav was asked to fix the triggers before the next storm.

![Map of this topic. A black header node reads Event triggers and points to six parts. What a trigger is, a filter plus a subscriber. Your first trigger, with YAML, kn and status checks. Filter rules, covering exact matches, extensions and prefix. Replies and loops, events that come back. Delivery and order, per trigger settings. And interview questions, what they really ask.](../images/openshift-event-triggers/1796031961497-349982968.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Trigger Is

> 💡 **In one line**
> 
> A trigger is a Knative Eventing object that subscribes one consumer to a broker, with a filter that decides which events that consumer receives.

In the previous topic, the broker became the single place where events arrive. A trigger is the other half. It has three parts: the **broker** it listens to, a **filter** on CloudEvent attributes, and a **subscriber**, which is the service or URL that receives matching events.

Each trigger works on its own. If three triggers match one event, three copies go out, one to each subscriber. If no trigger matches, the event is simply not delivered anywhere. The producer never knows or cares which triggers exist.

> The broker decides where events live. Triggers decide who hears about them.

---

## 2. How Filtering Works

For every event, the broker dispatcher checks every trigger on that broker. Here is a `claims.submitted` event meeting three of Aarav's triggers.

![One event meeting three triggers. At the top, an event in the claims broker with type claims.submitted. It goes to three triggers in a row. fraud-on-submit, in yellow, filters on type equals claims.submitted. payout-on-approve, in white, filters on type equals claims.approved. all-claim-events, in yellow, matches any type that starts with claims. Below them: fraud-scorer gets a copy, payout gets nothing because there is no match, shown in grey, and audit-log gets a copy.](../images/openshift-event-triggers/1796031962935-150058101.png)

*Filtering happens in the broker, before any consumer pod has to wake up.*

That last point is the reason filters matter for cost. A Knative service with a filter that matches nothing does not receive a single request, so it can stay at zero pods. With no filter, every event is an HTTP request, and every request can wake a pod.

---

## 3. Writing Your First Trigger

Here is the trigger that should have existed from day one for the fraud service:

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: fraud-on-submit
  namespace: claims
spec:
  broker: claims
  filter:
    attributes:
      type: claims.submitted
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: fraud-scorer
```

*`broker` names a broker in the same namespace. `filter.attributes` is an exact match. `subscriber.ref` points to a Knative service.*

The same trigger with the `kn` CLI, then a status check. The output is from an OpenShift 4.18 cluster with OpenShift Serverless; ages will differ.

```bash
kn trigger create fraud-on-submit --broker claims \
  --filter type=claims.submitted \
  --sink ksvc:fraud-scorer -n claims

oc get triggers -n claims
```

```plaintext
Trigger 'fraud-on-submit' successfully created in namespace 'claims'.

NAME               BROKER   SUBSCRIBER_URI                                    AGE   READY   REASON
fraud-on-submit    claims   http://fraud-scorer.claims.svc.cluster.local      8s    True
payout-on-approve  claims   http://payout.claims.svc.cluster.local            3d    True
risk-on-submit     clams                                                      40s   False   BrokerDoesNotExist
```

The last line is a real mistake from Aarav's team: a typo in the broker name. The trigger is created without complaint, but it shows `READY False` and never receives anything. Always read the READY and REASON columns after creating a trigger. For more detail, `kn trigger describe risk-on-submit -n claims` lists each condition, such as BrokerReady and SubscriberResolved.

---

## 4. Filter Rules: Exact Matches, Extensions and Prefix

The classic `filter.attributes` block has a few simple rules that cover most real work.

| Rule | Example | Result |
|---|---|---|
| No filter at all | `filter: {}` or no filter field | Every event in the broker matches |
| One attribute | `type: claims.submitted` | Exact, case sensitive match |
| Several attributes | `type` plus `source` | All must match, an AND |
| Extension attribute | `region: west` | Matches a custom attribute sent as Ce-Region |
| Prefix or suffix | `filters` with `prefix` | Needs the newer filters field |

Extension attributes are custom CloudEvent attributes that producers add, such as `region` or `tenant`. Names must be lowercase letters and digits. A producer sends them as headers like `Ce-Region: west`, and a trigger can filter on them just like `type`.

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: west-motor-approvals
  namespace: claims
spec:
  broker: claims
  filter:
    attributes:
      type: claims.approved
      source: /motor
      region: west
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: payout-west
    uri: /approved
```

*Three attributes must all match. The `uri` under `ref` is a path added to the service address.*

#### The newer filters field

Recent Knative releases add a `filters` field with `exact`, `prefix`, `suffix`, `all`, `any`, `not` and CESQL expressions. Check that your OpenShift Serverless version supports it before you rely on it. Aarav used it for the audit trigger, which should see every claim event but nothing else.

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: all-claim-events
  namespace: claims
spec:
  broker: claims
  filters:
    - prefix:
        type: claims.
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: audit-log
```

> **Note**
> 
> Pick a naming scheme for event types early, such as `domain.entity.action`. Clean names like `claims.approved` make exact and prefix filters easy, and messy ones make every trigger a guessing game.

---

## 5. Subscribers, Replies and Loops

A subscriber is usually a Knative service through `ref`, but it can also be a plain Kubernetes Service or an absolute `uri`. When the dispatcher POSTs an event, the subscriber answers with an HTTP status. It can also put a new CloudEvent in the response body and headers. That **reply** goes back into the same broker as a fresh event, and every trigger gets a chance to match it.

Replies are useful: the enricher can receive a claim and answer with an enriched version without knowing any broker URL. They are also exactly how Aarav's storm happened.

![How a reply loop forms. The claims broker, in yellow, stores every event. A trigger filters on type equals claims.updated and sends events to claim-enricher, which adds policy details. The enricher replies with an event typed claims.updated, which goes back into the broker and matches the same trigger again, forming a loop. The fix arrow shows the enricher replying as claims.enriched instead, which reaches other triggers, shown in black, where audit and payout pick it up.](../images/openshift-event-triggers/1796031964292-794239485.png)

*A reply with the same type as the filter goes round and round. A new type breaks the loop.*

The rule is simple: **a service should never reply with an event type that its own trigger accepts**. Aarav changed the enricher to reply with `claims.enriched`. If a service has nothing to say, it returns `202` or `200` with an empty body, and no reply event is created.

---

## 6. Delivery Settings and Ordering per Trigger

Broker delivery settings apply to all triggers. A trigger can override them for one subscriber. Payouts mattered most, so Aarav gave that trigger more retries and its own dead letter sink.

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: payout-on-approve
  namespace: claims
  annotations:
    kafka.eventing.knative.dev/delivery.order: ordered
spec:
  broker: claims
  filter:
    attributes:
      type: claims.approved
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: payout
  delivery:
    retry: 10
    backoffPolicy: exponential
    backoffDelay: PT1S
    deadLetterSink:
      ref:
        apiVersion: serving.knative.dev/v1
        kind: Service
        name: payout-dlq
```

*The delivery block overrides the broker's. The annotation turns on ordered delivery on a Kafka broker.*

- **Unordered (default):** the Kafka broker sends many events in parallel. Fast, but an approval can overtake the update before it.
- **Ordered:** events from the same Kafka partition go to the subscriber one at a time, in order. Slower, but a claim's events arrive in sequence when they share a partition key.
- **Per trigger retries:** a critical consumer can retry longer without making every other trigger slow to give up.

---

## 7. Aarav's Triggers, Fixed

Aarav rolled out the changes over three days, one service at a time, with Kafka lag dashboards open the whole time.

1. **List every trigger** with `oc get triggers -n claims` and mark the seven with no filter.
2. **Ask each team** which event types their code actually used, by searching for the `if` statements that dropped events.
3. **Add exact filters** on `type`, and on `source` or `region` where a team handled only one product or region.
4. **Fix the loop** by making the enricher reply with `claims.enriched` and adding a test that fails if any service replies with a type its own trigger accepts.
5. **Give payouts** ordered delivery, ten retries and its own dead letter sink.
6. **Check READY** on every trigger and send one test event per type through curl.

The fraud scorer went from 1.4 million requests a day to about 60,000, and from 25 pods to a peak of 4. Across all seven services, the cluster ran about 70% fewer consumer pods during the next storm. The loop test caught one more service replying with its own type before it ever reached production.

> 💡 **What changed**
> 
> The services stopped doing the broker's job. Filtering moved out of `if` statements and into triggers, where it costs nothing, and replies got their own event types so nothing could feed itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: an unfiltered trigger sends every event in the broker to its subscriber.
- Reality: filtering in the trigger keeps unwanted events from waking pods at all.
- Reality: a trigger with a typo in the broker name is created, but stays not ready.
- Reality: a reply event re-enters the broker and can match any trigger, including its sender's.

**❌ Cons**

- Myth: a trigger without a filter only gets events meant for it.
- Myth: filtering in code is just as cheap as filtering in the trigger.
- Myth: if kn trigger create succeeds, the trigger is working.
- Myth: reply events go only back to the original producer.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving filters empty | Every service gets every event and scales for nothing | Filter on type at minimum |
| Replying with the same type you filter on | An event loop floods the broker | Reply with a new type such as claims.enriched |
| Wrong case in a filter value | `Claims.Approved` never matches anything | Copy types exactly; matching is case sensitive |
| Not checking READY | A typo in the broker name silently drops all events | Run `oc get triggers` and read REASON |
| Expecting order by default | An approval is processed before the update it depends on | Use the ordered delivery annotation on Kafka brokers |

---

## 10. Interview Questions on This Topic

Triggers are where interviewers test whether you have actually run Knative Eventing or only read about it.

| Question | What a strong answer includes |
|---|---|
| What is a Knative trigger? | Broker plus filter plus subscriber, one consumer per trigger |
| How do filter attributes combine? | Exact, case sensitive, ANDed; no filter means everything |
| Can you filter on custom data? | Yes, on extension attributes; the body is not filtered by the classic filter |
| What is a reply event? | A CloudEvent in the subscriber's response, sent back into the broker |
| How do you get ordered delivery? | Kafka broker with the delivery.order ordered annotation on the trigger |

#### A weak answer and a strong one

> A trigger connects a service to a broker so it can get events.

> A trigger subscribes one consumer to a broker with a filter on CloudEvent attributes. Attributes match exactly and are ANDed, and an empty filter matches everything. On our claims platform every trigger had no filter, so the fraud service received 1.4 million events a day for the 60,000 it needed. Adding a type filter cut its pods from 25 to 4. We also had a reply loop, because the enricher replied with the type its own trigger accepted, so now replies always get a new type and a test checks it.

The strong answer covers the matching rules, mentions replies and backs both with numbers from a real incident.

---

## 11. Try This Today

Use a free local Knative cluster and spend about 30 minutes on it.

- **Set up:** run `kn quickstart kind`, then `kn broker create default`.
- **Two consumers:** create two event_display services, `orders-log` and `refunds-log`, from `gcr.io/knative-releases/knative.dev/eventing/cmd/event_display`.
- **Two triggers:** `kn trigger create orders --broker default --filter type=shop.order --sink ksvc:orders-log`, and the same for `shop.refund` to `refunds-log`.
- **Send events:** use the curl pod from the brokers topic with `Ce-Type: shop.order`, then `shop.refund`, then `Shop.Order`. Check which log shows each one.
- **Break it:** create a trigger with a misspelt broker name and read its REASON with `kubectl get triggers`.

---

## 12. Key Takeaways

- A trigger joins one subscriber to a broker, with a filter that picks the events it receives.
- Classic filters are exact, case sensitive and ANDed; no filter means every event.
- Filtering in the trigger keeps idle services at zero; filtering in code does not.
- Reply events go back into the broker, so never reply with a type your own trigger accepts.
- Triggers can override delivery settings, and Kafka brokers can deliver in order per trigger.
- Next up is **OpenShift Service Mesh**, which starts a new module on managing traffic, security and observability between services with Istio based tooling.
