# Triggers

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-triggers

Advik was the only DevOps engineer at a travel booking company in Gurugram with 18 microservices on OpenShift. The team already had good Tekton pipelines, but nothing started them automatically. After every merge, a developer was supposed to run `tkn pipeline start build-and-deploy` from a laptop and paste in the repo URL and the commit ID.

That happened about 40 times a day, and it went wrong often. People forgot, so staging for the fare service was three days behind production at one point. Once someone pasted the wrong commit ID and a half finished feature reached staging during a client demo. Advik counted roughly 80 minutes a day of the team's time spent on starting pipelines by hand. The goal was clear: a push to `main` should start the right pipeline with the right commit, every single time, with nobody touching a keyboard.

![Map of this topic. A black header node says Triggers and points to six parts. What Triggers do: events start pipelines. The building blocks: binding, template and trigger. Bindings and templates, from payload to PipelineRun. Interceptors that verify and filter. Testing with curl, Advik's rollout. And interview questions, what they really ask.](../images/openshift-triggers/1796032310621-318280245.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tekton Triggers Are

> 💡 **In one line**
> 
> Tekton Triggers is the part of OpenShift Pipelines that listens for HTTP events such as Git webhooks, checks and filters them, pulls values out of the payload and uses those values to create Tekton resources, usually a PipelineRun, automatically.

In the last topic you created TaskRuns yourself. Triggers remove the human from that step. A Git host, a container registry, a chat bot or any system that can send an HTTP POST becomes the thing that starts your pipeline.

Triggers ship with the Red Hat OpenShift Pipelines operator. Its controller and webhook run in the `openshift-pipelines` namespace, and all its resources live in the `triggers.tekton.dev` API group, currently at version `v1beta1`.

---

## 2. The Building Blocks

Triggers split the job into small resources, each doing one thing. This makes them reusable: one binding for GitHub push events can feed many templates.

| Resource | Job | Think of it as |
|---|---|---|
| EventListener | Runs a pod that receives HTTP events | The front door |
| Interceptor | Verifies, filters or enriches an event | The security guard |
| TriggerBinding | Pulls fields from the payload into named params | The form reader |
| TriggerTemplate | Turns params into resources like a PipelineRun | The stamp |
| Trigger | Groups interceptors, bindings and a template | The rule |
| ClusterTriggerBinding | A TriggerBinding usable from every namespace | A shared form reader |

![Flow from a push to a PipelineRun, in two rows. First row: git push, GitHub sends JSON. Then the EventListener receives the POST. Then interceptors check the secret and filter, highlighted in yellow. Second row: the TriggerBinding pulls the URL and commit, highlighted in yellow. Then the TriggerTemplate fills in params. Finally a PipelineRun called fare-service-9f3c2a1 is created, shown in black.](../images/openshift-triggers/1796032311461-998791118.png)

*One event passes through the listener, the interceptors and the binding before the template creates a run.*

The EventListener gets its own topic next. In this lesson it is just the door the event comes through, so you can focus on what happens to the event after that.

---

## 3. TriggerBinding: Reading the Payload

When GitHub sends a push event, the JSON body contains the repository, the branch ref, the commits and the person who pushed. A TriggerBinding picks the fields you care about using `$(body.path.to.field)`. Headers are read with `$(header.Header-Name)`.

```yaml
apiVersion: triggers.tekton.dev/v1beta1
kind: TriggerBinding
metadata:
  name: github-push-binding
  namespace: booking-ci
spec:
  params:
    - name: git-url
      value: $(body.repository.clone_url)
    - name: git-revision
      value: $(body.head_commit.id)
    - name: repo-name
      value: $(body.repository.name)
    - name: pusher
      value: $(body.pusher.name)
```

*Four params read straight from a GitHub push payload. The same binding works for every repository.*

If a field you ask for is missing from the body, the trigger fails for that event and the reason shows up in the EventListener logs. That usually means the binding was written for one Git host and the events come from another, since GitHub, GitLab and Bitbucket all shape their payloads differently.

---

## 4. TriggerTemplate: Stamping Out a PipelineRun

The template declares the params it accepts and a list of `resourcetemplates`. Inside, `$(tt.params.NAME)` is replaced with the value from the binding.

```yaml
apiVersion: triggers.tekton.dev/v1beta1
kind: TriggerTemplate
metadata:
  name: build-deploy-template
  namespace: booking-ci
spec:
  params:
    - name: git-url
    - name: git-revision
    - name: repo-name
    - name: short-sha
    - name: pusher
      default: unknown
  resourcetemplates:
    - apiVersion: tekton.dev/v1
      kind: PipelineRun
      metadata:
        generateName: $(tt.params.repo-name)-$(tt.params.short-sha)-
        annotations:
          triggered-by: $(tt.params.pusher)
      spec:
        pipelineRef:
          name: build-and-deploy
        params:
          - name: git-url
            value: $(tt.params.git-url)
          - name: git-revision
            value: $(tt.params.git-revision)
        taskRunTemplate:
          serviceAccountName: pipeline
        workspaces:
          - name: source
            volumeClaimTemplate:
              spec:
                accessModes:
                  - ReadWriteOnce
                resources:
                  requests:
                    storage: 1Gi
```

*A fresh PVC per run through volumeClaimTemplate, so two pushes never share a workspace.*

- **generateName:** is required here. Every event creates a new run, so a fixed name would collide on the second push.
- **taskRunTemplate.serviceAccountName:** is where the service account goes in the `tekton.dev/v1` PipelineRun API.
- **default:** makes a param optional. Params without a default must be supplied by a binding.

---

## 5. Interceptors: Verifying and Filtering Events

Without interceptors, anyone who finds the listener URL could start your pipelines, and every push to every branch would build. Interceptors run before the binding and can stop an event. OpenShift Pipelines ships cluster interceptors named `github`, `gitlab`, `bitbucket`, `cel` and `slack`.

Advik put the checks, the binding and the template together in one `Trigger` resource:

```yaml
apiVersion: triggers.tekton.dev/v1beta1
kind: Trigger
metadata:
  name: github-push-main
  namespace: booking-ci
spec:
  interceptors:
    - ref:
        name: github
      params:
        - name: secretRef
          value:
            secretName: github-webhook-secret
            secretKey: token
        - name: eventTypes
          value:
            - push
    - ref:
        name: cel
      params:
        - name: filter
          value: body.ref == 'refs/heads/main'
        - name: overlays
          value:
            - key: short_sha
              expression: body.head_commit.id.truncate(7)
  bindings:
    - ref: github-push-binding
    - name: short-sha
      value: $(extensions.short_sha)
  template:
    ref: build-deploy-template
```

*Interceptors run in order. The overlay adds a computed field that the extra binding reads as extensions.short_sha.*

- **github interceptor:** checks the HMAC signature GitHub sends in the `X-Hub-Signature-256` header against the shared secret, and allows only the listed event types.
- **cel interceptor:** evaluates a CEL expression. If `filter` is false, the event stops. `overlays` add new fields under `extensions`.

![Decision flow for one event from top to bottom. The event arrives as a POST from GitHub. First check: is the signature valid, done by the github interceptor, in yellow. If no, it is dropped as a possible fake caller, in grey. If yes, is the event type push, from the eventTypes param, in yellow. If no, it is dropped, for example a pull_request event, in grey. If yes, is the branch main, checked by the cel filter, in yellow. If no, it is skipped as a feature branch push, in grey. If yes, a PipelineRun is created from the template, shown in black.](../images/openshift-triggers/1796032312200-714472185.png)

*Each interceptor can stop the event. Only events that pass all three create a run.*

The secret itself is an ordinary Secret. Generate a random value and paste the same value into the GitHub webhook settings:

```bash
oc create secret generic github-webhook-secret \
  --from-literal=token="$(openssl rand -hex 20)" -n booking-ci
```

---

## 6. Advik's Rollout, Step by Step

Advik did not point GitHub at the cluster on day one. Testing locally first made every mistake cheap.

1. **Apply the pieces:** the binding, template, Trigger, the Secret and a small EventListener named `github-listener` that references `github-push-main`.
2. **Open a local tunnel:** `oc port-forward svc/el-github-listener 8080:8080 -n booking-ci`.
3. **Send a fake push with a real signature** using the script below.
4. **Check the run:** `tkn pipelinerun list` should show a new run named after the repo and short commit.
5. **Send a push to a feature branch:** confirm no run appears and the listener log explains why.
6. **Only then** expose the listener with a Route and add the webhook in GitHub for all 18 repos.

```bash
#!/usr/bin/env bash
set -euo pipefail
payload='{"ref":"refs/heads/main","head_commit":{"id":"9f3c2a1e7b4d8c6f0a5e2b1d3c4e5f6a7b8c9d0e"},"repository":{"name":"fare-service","clone_url":"https://github.com/example-travel/fare-service.git"},"pusher":{"name":"advik"}}'
sig=$(printf '%s' "$payload" | openssl dgst -sha256 -hmac "$WEBHOOK_SECRET" | sed 's/^.* //')
curl -s -X POST http://localhost:8080 \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -H "X-Hub-Signature-256: sha256=$sig" \
  -d "$payload"
```

*Signs the body exactly the way GitHub does, so the github interceptor accepts it. Export WEBHOOK_SECRET first with the value stored in the Secret.*

The listener answers with HTTP 202 Accepted and a small JSON body. Your IDs will differ:

```plaintext
{"eventListener":"github-listener","namespace":"booking-ci","eventListenerUID":"6c1f0a2e-4b7d-4e19-9a3c-2f8d5e7b1c40","eventID":"b8e4d0f2-73a1-4c6e-8f15-9d2a6c3e4b71"}
```

```bash
tkn pipelinerun list --limit 2 -n booking-ci
```

```plaintext
NAME                           STARTED          DURATION   STATUS
fare-service-9f3c2a1-x8k2d     6 seconds ago    ---        Running
fare-service-1b77e04-p2mzq     3 hours ago      6m12s      Succeeded
```

A 202 only means the listener accepted the event for processing. It does not promise that a run was created. When Advik sent a push to `refs/heads/feature/promo-codes`, the reply was still 202, and the reason was in the listener log:

```bash
oc logs deploy/el-github-listener -n booking-ci --tail=5 | grep interceptor
```

```plaintext
{"level":"info","logger":"eventlistener","caller":"sink/sink.go:440","msg":"interceptor stopped trigger processing: rpc error: code = FailedPrecondition desc = expression body.ref == 'refs/heads/main' did not return true","eventlistener":"github-listener","namespace":"booking-ci","eventlistenerUID":"6c1f0a2e-4b7d-4e19-9a3c-2f8d5e7b1c40"}
```

> 💡 **What changed**
> 
> Advik stopped thinking of a pipeline start as a command someone types and started thinking of it as a reaction to an event. Once the binding reads the commit from the payload, nobody can paste the wrong ID, and nobody can forget, because the push itself is the trigger.

Two weeks later the team counted zero manual pipeline starts, staging never fell behind `main` by more than one pipeline run, and the 80 minutes a day went back to actual work.

---

## 7. Ways to Start a Pipeline Compared

| Method | Started by | Good for | Watch out for |
|---|---|---|---|
| tkn pipeline start | A person | Testing and one off runs | Typos and forgotten runs |
| Tekton Triggers | Any HTTP event | Custom events and full control | You write and secure every piece |
| Pipelines as Code | Git events via a Repository resource | Pipelines stored in the repo's .tekton folder | Tied to supported Git providers |
| BuildConfig webhook | Git push | Classic OpenShift builds | Starts a Build, not a pipeline |

Pipelines as Code is built on top of the same Tekton machinery and is a good default for plain Git workflows on OpenShift. Triggers stay useful when the event is not a Git push, or when you want to control exactly how payloads map to runs.

---

## 8. Common Myths

**✅ Pros**

- Reality: Triggers accept any HTTP POST, from Git hosts, registries, chat tools or your own scripts.
- Reality: a 202 reply only means the event was accepted; interceptors may still stop it.
- Reality: a template can create any Tekton resource, not only PipelineRuns.
- Reality: without the github interceptor and a secret, anyone with the URL can start runs.

**❌ Cons**

- Myth: Triggers only work with GitHub.
- Myth: if the webhook shows a green tick, a pipeline definitely started.
- Myth: a TriggerTemplate can only start a PipelineRun.
- Myth: the listener URL is hidden, so a secret is optional.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using name instead of generateName in the template | The second event fails because the run already exists | Always use generateName in resourcetemplates |
| No branch filter | Every feature branch push builds and deploys | Add a cel filter on body.ref |
| No webhook secret | Anyone who finds the URL can start pipelines | Use the github or gitlab interceptor with a secretRef |
| Binding fields from the wrong Git host | Fields are missing and no run is created | Match the binding to the provider's payload |
| Trusting the 202 reply | Rejected events look successful from GitHub | Check the EventListener logs and tkn pipelinerun list |

---

## 10. Interview Questions on This Topic

Triggers come up whenever an interviewer asks how your CI starts on OpenShift.

| Question | What a strong answer includes |
|---|---|
| What are Tekton Triggers? | Event driven creation of Tekton resources from HTTP events |
| Binding vs template? | Binding extracts params from the payload; template creates resources from params |
| How do you secure a webhook trigger? | github or gitlab interceptor with a secret, HTTPS Route, event type filter |
| How do you build only main? | cel interceptor filter on body.ref equal to refs/heads/main |
| Triggers vs Pipelines as Code? | PaC suits Git workflows with pipelines in the repo; Triggers for any event and custom mapping |

#### A weak answer and a strong one

> Triggers start the pipeline when you push code to GitHub.

> Tekton Triggers turn HTTP events into Tekton resources. An EventListener receives the event, interceptors verify the GitHub signature and filter on event type and branch with CEL, a TriggerBinding extracts the repo URL and commit, and a TriggerTemplate creates a PipelineRun with generateName. I set this up for 18 services, tested it with a signed curl request before wiring GitHub, and it removed about 40 manual pipeline starts a day.

The strong answer walks the event from start to finish, mentions security without being asked and ends with a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift and about 30 minutes.

- **Create a tiny pipeline:** one Task that echoes a param called `message`, wrapped in a Pipeline.
- **Write a binding and template:** the binding reads `$(body.message)`; the template creates a PipelineRun with `generateName`.
- **Add a Trigger with a cel filter:** only let events through when `body.env == 'dev'`.
- **Create an EventListener and port forward:** then send two curl requests, one with `env` set to dev and one to prod.
- **Compare:** the dev event should create a run, and the prod one should only appear in the listener logs.

---

## 12. Key Takeaways

- Tekton Triggers turn HTTP events into Tekton resources, usually PipelineRuns, with no human in the loop.
- A TriggerBinding reads values from the body and headers; a TriggerTemplate uses them to stamp out resources.
- Interceptors such as github and cel verify the signature, allow only certain events and filter branches.
- Always use generateName in templates, and never trust a 202 reply on its own; check the listener logs.
- Test with a signed curl request through port forwarding before pointing a real Git host at the cluster.
- Next up is **EventListeners**, which covers the pod and Service that receive events, how to expose them safely and how to run them in production.
