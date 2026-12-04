# Computer Networking

*skill roadmap* · about 45 hours · Computer Science

> From IP and TCP to DNS, HTTP and real time communication

Source: https://roadmap.algorithmxlr8.io/computer-networking

Computer networking explains how data moves from one machine to another, from addresses and routing to TCP, DNS and HTTP. It is the foundation for web development, cloud and system design.
This roadmap follows the AlgorithmXlr8 Computer Networking course in learning order. Every topic opens its lesson.

## 1. Networking Basics

### Overview *(rec)*

How computers talk to each other and the layered models that describe it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/what-is-a-computer-network

- *article*: [Computer network](https://en.wikipedia.org/wiki/Computer_network)

### What is a Computer Network?

Connected devices that share data and resources.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/what-is-a-computer-network

### OSI Model

The seven layer model of how network communication works.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/osi-model

### TCP/IP Model

The four layer model the internet actually uses.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/tcp-ip-model

### How data travels

The path a packet takes from your laptop to a server.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/how-data-travels

### Encapsulation

How each layer wraps and unwraps data with its own header.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/encapsulation-decapsulation

## 2. IP Addressing and Routing

### Overview *(rec)*

How devices get addresses and how packets find their way.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/ipv4-vs-ipv6

- *article*: [IP address](https://en.wikipedia.org/wiki/IP_address)

### IPv4 vs IPv6

Why the internet needed bigger addresses.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/ipv4-vs-ipv6

### Public vs Private IP

Addresses that are reachable from the internet and those that are not.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/public-vs-private-ip

### CIDR

Write and size address ranges with slash notation.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cidr

### Subnetting Basics

Split a network into smaller networks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/subnetting-basics

### NAT

Share one public address among many private devices.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/nat

### Routing Fundamentals

How routers pick the next hop for each packet.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/routing-fundamentals

### DNS vs IP Address

Names for people, numbers for machines.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-vs-ip-address

## 3. Transport Layer

### Overview *(rec)*

Ports, TCP and UDP, and how end to end delivery is managed.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/ports

- *article*: [Transport layer](https://en.wikipedia.org/wiki/Transport_layer)

### Ports

Numbers that identify which program receives the data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/ports

### TCP Overview

Reliable, ordered, connection based delivery.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/tcp-overview

### UDP Overview

Fast, connectionless delivery without guarantees.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/udp-overview

### TCP vs UDP

When to choose reliability and when to choose speed.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/tcp-vs-udp

### Reliability in TCP

How TCP recovers from lost and reordered packets.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/reliability-in-tcp

### Flow Control

Stop a fast sender from overwhelming a slow receiver.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/flow-control

### Congestion Control

Slow down when the network itself is overloaded.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/congestion-control

## 4. TCP Deep Dive

### Overview *(rec)*

The inner workings of the most important transport protocol.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/three-way-handshake

- *article*: [Transmission Control Protocol](https://en.wikipedia.org/wiki/Transmission_Control_Protocol)

### Three-Way Handshake

SYN, SYN ACK, ACK and why three steps are needed.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/three-way-handshake

### Four way termination

How both sides close a TCP connection cleanly.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/four-way-connection-termination

### Sequence Numbers

Number every byte so data can be ordered and acknowledged.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sequence-numbers

### Acknowledgments

Confirm what has been received.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/acknowledgments

### Sliding Window

Keep many bytes in flight without waiting for each ACK.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sliding-window

### Retransmission

Resend data that was lost, with timeouts and fast retransmit.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/retransmission

### TCP interview questions

TCP questions that come up again and again.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/common-tcp-interview-questions

## 5. DNS

### Overview *(rec)*

The internet's phone book and how a name becomes an address.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/why-dns-exists

- *article*: [Domain Name System](https://en.wikipedia.org/wiki/Domain_Name_System)

### Why DNS Exists

Humans remember names, machines need addresses.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/why-dns-exists

### DNS Resolution Flow

Step by step from your browser to the authoritative server.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-resolution-flow

### DNS Hierarchy

Root, top level and authoritative name servers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-hierarchy

### DNS Records

A, AAAA, CNAME, MX, TXT and NS records.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-records

### DNS Caching

Why answers are cached and what TTL controls.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-caching

### DNS Interview Questions

DNS questions interviewers like to ask.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/dns-interview-questions

## 6. HTTP and HTTPS

### Overview *(rec)*

The request and response protocol of the web and how it is secured.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-basics

- *article*: [HTTP](https://en.wikipedia.org/wiki/HTTP)

### HTTP Basics

Requests, responses, headers and bodies.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-basics

### Request-Response Lifecycle

Everything that happens for one HTTP request.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/request-response-lifecycle

### HTTP Methods

GET, POST, PUT, PATCH and DELETE and when to use each.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-methods

### Status Codes

What 2xx, 3xx, 4xx and 5xx responses mean.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/status-codes

### Cookies

Small pieces of state the browser sends back on every request.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cookies

### Sessions

Remember a user across requests on the server side.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/sessions

### HTTPS

HTTP over TLS for privacy and integrity.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/https

### SSL/TLS Handshake

How client and server agree on keys before sending data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/ssl-tls-handshake

### HTTP/1.1 vs HTTP/2 vs HTTP/3

Multiplexing, header compression and QUIC.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/http-versions

## 7. Real Time Communication

### Overview *(rec)*

Polling, WebSockets, SSE and gRPC for live and efficient data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/polling

### Polling

Ask the server again and again for updates.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/polling

### Long Polling

Hold the request open until there is news.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/long-polling

### Server sent events

A one way stream of updates from server to browser.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/server-sent-events

### WebSockets

A full duplex connection for real time apps.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/websockets

### gRPC Basics

Fast typed RPC over HTTP/2 with Protocol Buffers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/grpc-basics

### REST vs gRPC

Choose between resource APIs and RPC.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/rest-vs-grpc

### Distributed communication patterns

Request reply, pub sub and other patterns between services.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/communication-patterns

## 8. Networking for System Design

### Overview *(rec)*

The networking pieces that show up in every design interview.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cdn

### CDN

Serve content from servers close to users.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cdn

### Load Balancer Networking

Spread traffic across servers at layer 4 or layer 7.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/load-balancer-networking

### Reverse Proxy

A server in front of your apps that routes, caches and terminates TLS.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/reverse-proxy

### Forward Proxy

A server that makes requests on behalf of clients.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/forward-proxy

### API Gateway

One entry point for routing, auth and rate limits.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/api-gateway

### Network Latency

Where delay comes from and how to reduce it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/network-latency

### Network Bottlenecks

Find the link or hop that limits throughput.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/network-bottlenecks

### Journey of a request

From the browser through the network and servers to the database.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/journey-of-a-request

### Most asked CN questions

The networking questions asked most often.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/cn-interview-questions

## FAQ

**Why do developers need networking?**

Every web request crosses a network. Knowing TCP, DNS and HTTP helps you debug slow pages, failed calls and timeouts.

**Do I need to memorize the OSI model?**

Know what each layer does and where common protocols sit. Interviewers care about understanding, not reciting.

**How long does this roadmap take?**

About 45 hours, including the TCP deep dive and interview questions.

**What should I learn after networking?**

System Design, which builds directly on load balancers, proxies, CDNs and real time communication.

## Related roadmaps

- [operating-systems](operating-systems.md)
- [system-design](system-design.md)
- [backend](backend.md)

**isNew:** true

