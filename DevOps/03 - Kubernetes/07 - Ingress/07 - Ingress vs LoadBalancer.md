# Ingress vs LoadBalancer

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ingress-vs-loadbalancer

Advik joined a logistics startup in Hyderabad as its second DevOps engineer. The company tracked about 9,000 trucks across South India, and everything ran on Amazon EKS in the Mumbai region. In the first week, finance forwarded the AWS bill with one line circled: Elastic Load Balancing, about ₹31,000 for the month. The CFO's question was short. Why are we paying for twelve load balancers when we have one website?

Advik opened the cluster and found the answer in five minutes. Every team that needed something reachable from outside had written `type: LoadBalancer` in its Service, because that was the first thing the tutorials showed. Eleven of the twelve were plain HTTP APIs and dashboards. Each had its own Network Load Balancer, its own long AWS DNS name, its own DNS record in Route 53 and its own TLS setup. The twelfth was the MQTT broker the trucks used to send GPS points.

The fix was not to delete everything and start again. It was to understand what a LoadBalancer Service and an Ingress each do, and to give each workload the right one.

![Map of this topic. At the top is a black header node, Ingress vs LoadBalancer, pointing to a dashed box with six parts. What each one is, layer 4 vs layer 7. Cost and limits, the bill Advik saw. How LoadBalancer works, one cloud LB per Service. Choosing between them, a simple decision. How Ingress works, one entry, many routes. And interview questions, what they really ask.](../images/kubernetes-ingress-vs-loadbalancer/1796028889580-774271757.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Each One Actually Is

> 💡 **In one line**
> 
> A LoadBalancer Service asks the cloud for one dedicated load balancer that forwards raw TCP or UDP traffic to one Service, while an Ingress is a set of HTTP routing rules that lets many Services share a single entry point, routed by host name and URL path.

They are not two versions of the same thing. A **LoadBalancer** is a Service type. It works at layer 4, which means it sees IP addresses and ports, not URLs. It does not care whether the bytes are HTTP, MQTT, PostgreSQL or a game protocol.

An **Ingress** is a separate API object, and on its own it does nothing. An Ingress controller reads it and does the actual work. It works at layer 7, so it understands HTTP: host names, paths, headers and TLS certificates. That is how one address can serve `api.example.com/orders` and `ops.example.com` from different Services.

> A LoadBalancer gives one Service its own front door. An Ingress gives the whole cluster one front door with a receptionist who reads the address on each request.

---

## 2. How a LoadBalancer Service Works

When you create a Service with `type: LoadBalancer`, Kubernetes first creates a ClusterIP and a NodePort for it. Then a cloud controller sees the Service and creates a real load balancer in your cloud account. On EKS with the AWS Load Balancer Controller, the annotations below produce a Network Load Balancer that sends traffic straight to Pod IPs.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tracking-api
  namespace: apps
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: external
    service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: ip
    service.beta.kubernetes.io/aws-load-balancer-scheme: internet-facing
spec:
  type: LoadBalancer
  selector:
    app: tracking-api
  ports:
    - name: http
      port: 80
      targetPort: 8080
```

*One Service, one NLB. The annotations are read by the AWS Load Balancer Controller.*

![Before picture, from top to bottom. A black node, users and GPS trucks on the internet, connects to three yellow load balancers: NLB 1, NLB 2 and NLB 12, each with its own DNS name and its own bill. NLB 1 sends traffic to orders-api, NLB 2 to tracking-api, and NLB 12 to mqtt-broker, all three white nodes are Services of type LoadBalancer.](../images/kubernetes-ingress-vs-loadbalancer/1796028890910-496430051.png)

*Twelve Services, twelve load balancers, twelve DNS names and twelve line items on the bill.*

Here is what Advik saw. On that EKS cluster the output looked like this; your names, IPs and ages will differ.

```bash
kubectl get svc -A | grep -c LoadBalancer
kubectl get svc -A | grep LoadBalancer | head -3
```

*Count the LoadBalancer Services, then look at the first three.*

```plaintext
12
apps   orders-api     LoadBalancer   172.20.41.17    k8s-apps-ordersap-3f9c2a71d4-6c1e0b9a4d2f7e85.elb.ap-south-1.amazonaws.com   80:31544/TCP     212d
apps   tracking-api   LoadBalancer   172.20.88.203   k8s-apps-tracking-9a1b7c3e5f-2d4f6a8c0e1b3d57.elb.ap-south-1.amazonaws.com   80:30912/TCP     198d
iot    mqtt-broker    LoadBalancer   172.20.12.94    k8s-iot-mqttbrok-5e2d8f1a6c-8b0a2c4e6f1d3a59.elb.ap-south-1.amazonaws.com    8883:32207/TCP   305d
```

---

## 3. How an Ingress Works

An Ingress needs a controller. Two common setups exist. In the first, a controller such as Traefik, HAProxy or NGINX runs as Pods inside the cluster and is itself exposed by *one* LoadBalancer Service. In the second, the AWS Load Balancer Controller turns Ingress objects directly into an Application Load Balancer. Either way, many apps share one load balancer.

Advik used the AWS Load Balancer Controller. The `group.name` annotation is the important part: every Ingress in any namespace with the same group name joins the same ALB.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: public-web
  namespace: apps
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/group.name: public
    alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
    alb.ingress.kubernetes.io/ssl-redirect: "443"
    alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:ap-south-1:111122223333:certificate/1f2e3d4c-5b6a-7980-a1b2-c3d4e5f60718
spec:
  ingressClassName: alb
  rules:
    - host: api.example.com
      http:
        paths:
          - path: /tracking
            pathType: Prefix
            backend:
              service:
                name: tracking-api
                port:
                  number: 80
          - path: /orders
            pathType: Prefix
            backend:
              service:
                name: orders-api
                port:
                  number: 80
    - host: ops.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: ops-dashboard
                port:
                  number: 80
```

*Two hosts and three Services behind one ALB, with TLS from AWS Certificate Manager and HTTP redirected to HTTPS.*

- **ingressClassName: alb:** tells the AWS Load Balancer Controller that this Ingress is its job.
- **target-type: ip:** the ALB sends traffic straight to Pod IPs instead of going through NodePorts.
- **group.name: public:** other teams can add their own Ingress with the same group and share this ALB.
- **certificate-arn:** TLS ends at the ALB using a certificate from ACM, so apps can speak plain HTTP inside.
- **ssl-redirect:** anyone who comes on port 80 is sent to 443.

```bash
kubectl get ingress -A
```

```plaintext
NAMESPACE   NAME         CLASS   HOSTS                             ADDRESS                                                          PORTS   AGE
apps        public-web   alb     api.example.com,ops.example.com   k8s-public-7d3e91b2c4-1438291756.ap-south-1.elb.amazonaws.com   80      3d
```

PORTS shows only 80 because TLS is configured through annotations, not through `spec.tls`. The ALB still listens on 443.

> **Note**
> 
> The Ingress API is stable but feature frozen. New routing features go into the Gateway API, which is the long term direction for Kubernetes traffic. Everything in this lesson still applies, and the same choice between a shared layer 7 entry and a dedicated layer 4 load balancer exists there too.

---

## 4. Side by Side

|  | Service type LoadBalancer | Ingress |
|---|---|---|
| Layer | Layer 4: IP and port | Layer 7: HTTP host, path, headers |
| Protocols | Any TCP or UDP | HTTP and HTTPS (gRPC and WebSocket ride on HTTP) |
| Load balancers created | One per Service | One shared by many Services |
| Routing by host or path | No | Yes |
| TLS | Passed through, or ended at an NLB TLS listener | Usually ended at the controller with one place for certs |
| Extra parts to run | Only the cloud controller | An Ingress controller |
| Typical use | Databases, MQTT, game servers, the Ingress controller itself | Websites, REST APIs, dashboards |

---

## 5. Cost and Limits

Each AWS load balancer has an hourly charge plus a charge for the traffic capacity it uses. In the Mumbai region the fixed part alone comes to roughly ₹1,400 to ₹2,000 a month per load balancer, before any traffic. Twelve of them add up fast, and the same pattern holds on Azure and Google Cloud.

| Item | Twelve LoadBalancer Services | One ALB plus one NLB |
|---|---|---|
| Load balancers | 12 | 2 |
| DNS records to manage | 12 | 3 host names on 2 targets |
| Places to rotate TLS certs | Up to 12 | 1 ACM cert on the ALB, 1 on the broker |
| Advik's monthly ELB line | About ₹31,000 | About ₹7,500 |

Cost is not the only limit. Each cloud account has quotas on load balancers per region, and every new LoadBalancer Service also takes a public IP or DNS name that the security team has to review.

---

## 6. When LoadBalancer Is the Right Answer

Ingress only speaks HTTP. The trucks spoke MQTT over TLS on port 8883, a long lived TCP connection that an HTTP router cannot handle. For that broker, a dedicated NLB was exactly right.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mqtt-broker
  namespace: iot
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: external
    service.beta.kubernetes.io/aws-load-balancer-nlb-target-type: ip
    service.beta.kubernetes.io/aws-load-balancer-scheme: internet-facing
spec:
  type: LoadBalancer
  selector:
    app: mqtt-broker
  ports:
    - name: mqtts
      port: 8883
      targetPort: 8883
      protocol: TCP
```

*The MQTT broker keeps its own NLB. TLS passes through to the broker, which already had its certificates.*

> 💡 **The rule Advik wrote on the team wiki**
> 
> If the traffic is HTTP or HTTPS, put it behind the shared Ingress. If it is anything else, or it needs the client's raw TCP connection, give it a LoadBalancer Service. The Ingress controller itself is often the one LoadBalancer Service that every HTTP app shares.

---

## 7. Advik's Migration

Moving a live Service from its own load balancer to the shared Ingress needs an overlap window, because users and apps are pointing at the old DNS name. Here is how Advik did it for each of the eleven HTTP Services, a few per day.

1. **Add the Ingress rule** for the Service while its old NLB still runs.
2. **Test the new path** with `curl -sI https://api.example.com/tracking/health` and compare the response with the old address.
3. **Lower the DNS TTL** on the old record to 60 seconds a day before the switch.
4. **Point the DNS record** at the ALB and watch 5xx errors on both load balancers for an hour.
5. **Change the Service** to `type: ClusterIP` once the old NLB shows no traffic for a full day, which removes the NLB.
6. **Check the bill** and the load balancer list in the console the next week.

![After picture. At the top, a black node, users and browsers on HTTPS port 443, goes to one shared ALB in yellow where TLS ends. The ALB goes to the yellow Ingress rules node that routes by host and path, which sends traffic to three white Services: orders-api at api.example.com/orders, tracking-api at api.example.com/tracking, and ops-dashboard at ops.example.com. Below, in a separate dashed box, a black node, GPS trucks using MQTT over TLS on 8883, goes left to right to one white NLB doing plain TCP pass through, which sends traffic to mqtt-broker, a Service of type LoadBalancer.](../images/kubernetes-ingress-vs-loadbalancer/1796028892224-36933384.png)

*Two load balancers in total: one shared ALB for every HTTP app and one NLB for the non HTTP broker.*

Three weeks later the ELB line on the bill was about ₹7,500. New teams now add an Ingress with `group.name: public` instead of asking for a new load balancer, and the CFO stopped circling things.

---

## 8. Common Myths

**✅ Pros**

- Reality: an Ingress usually sits behind a load balancer; it shares one instead of removing it.
- Reality: LoadBalancer is the right tool for any non HTTP protocol.
- Reality: both are normal in one cluster, each for the traffic it suits.
- Reality: you need a controller installed, or an Ingress does nothing at all.

**❌ Cons**

- Myth: Ingress replaces load balancers completely.
- Myth: LoadBalancer Services are old and should never be used.
- Myth: a cluster must pick one approach for everything.
- Myth: creating an Ingress object is enough to get traffic flowing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| type: LoadBalancer for every HTTP app | One cloud load balancer and bill per Service | Share one Ingress for all HTTP apps |
| Putting MQTT or a database behind Ingress | Connections fail because Ingress only routes HTTP | Use a LoadBalancer Service for non HTTP traffic |
| Creating an Ingress with no controller | No address appears and nothing routes | Install a controller and set ingressClassName |
| Switching DNS without an overlap | Cached DNS sends users to a deleted load balancer | Lower TTL, run both, then remove the old one |
| Forgetting the old Service type | The NLB keeps running and billing | Change it to ClusterIP after the cutover |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Ingress vs LoadBalancer, what is the difference? | Layer 7 shared routing vs layer 4 dedicated load balancer per Service |
| Why not use LoadBalancer for everything? | Cost per load balancer, quotas, many DNS names and certs |
| When must you use LoadBalancer? | Non HTTP protocols such as MQTT, databases, UDP, and to expose the Ingress controller |
| Does Ingress need a load balancer? | Usually yes, one shared one in front of or created by the controller |
| How do you migrate safely? | Add the rule, test, lower TTL, switch DNS, then retire the old one |

#### A weak answer and a strong one

> Ingress is better because it is cheaper, so we should always use Ingress.

> A LoadBalancer Service gets its own layer 4 cloud load balancer and works for any TCP or UDP protocol. Ingress is layer 7, so many HTTP Services share one entry and route by host and path. I use Ingress for HTTP apps and LoadBalancer for things like an MQTT broker. In my last team we went from twelve NLBs to one ALB and one NLB and cut the load balancer bill by about three quarters.

The strong answer explains the layers, names a case where LoadBalancer is the right tool and ends with a measured result.

---

## 11. Try This Today

You can see both models on your laptop for free in about 20 minutes.

- **Start:** run `minikube start`, then `minikube addons enable ingress`.
- **LoadBalancer:** create two Deployments, expose each with `kubectl expose deployment NAME --type=LoadBalancer --port=80`, and run `minikube tunnel` in another terminal. Watch each Service get its own EXTERNAL-IP.
- **Ingress:** change both to ClusterIP and write one Ingress with two paths. Run `kubectl get ingress` and see one address for both.
- **Compare:** count the external addresses in each case and note which one could carry a non HTTP protocol.

---

## 12. Key Takeaways

- A LoadBalancer Service creates one layer 4 cloud load balancer per Service and works for any TCP or UDP protocol.
- An Ingress is layer 7 routing by host and path that lets many HTTP Services share one entry point.
- An Ingress needs a controller, and usually one shared load balancer sits in front of it.
- Use Ingress for HTTP apps and LoadBalancer for non HTTP traffic such as MQTT or databases.
- Migrate with an overlap: add the rule, test, lower TTL, switch DNS, then retire the old load balancer.
- Next up is **ConfigMap**, which shows how to keep settings like URLs and feature flags out of your container images.
