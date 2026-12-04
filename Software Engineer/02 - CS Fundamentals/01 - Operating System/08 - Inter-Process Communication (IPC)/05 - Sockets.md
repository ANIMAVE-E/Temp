# Sockets

*Operating System › Inter-Process Communication (IPC)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/sockets

*Sockets are the mechanism that finally delivers on a promise made back in the message passing chapter: a communication model that works identically whether the two communicating processes sit on the same machine or on entirely separate machines connected only by a network. Every pipe, shared memory segment, and message queue covered so far in this course has been strictly limited to processes on one single machine.*

This chapter closes out the practical IPC mechanisms covered in this module by showing how sockets extend the same send and receive spirit from the message passing chapter into a genuinely general purpose, network capable communication endpoint.

![sockets](../images/sockets/1785409507613-227386864.png)

---

## 1. What a Socket Actually Is

A socket is a communication endpoint, an abstraction the operating system provides that a process can send data to and receive data from, without needing to know or care whether the process on the other end is running locally or across a network entirely. This uniformity is the single most important idea in this chapter.

Underneath, a socket is represented, exactly like an open file, as a file descriptor, tying directly back to the file operations chapter. This is a deliberate design choice: once a socket connection is established, the exact same read, write, and close system calls used on ordinary files work on it too, no separate, socket specific data transfer API is required.

![What a Socket Actually Is](../images/sockets/1785409507613-80270813.png)

---

## 2. Unix Domain Sockets vs Internet Sockets

Two broad families of sockets exist, distinguished by how an endpoint is addressed. A Unix domain socket is identified by a path on the local file system, exactly like a named pipe from the pipes chapter, and can only ever be used for communication between processes on the same machine.

An internet socket is instead identified by an IP address and a port number, and works across an actual network connecting genuinely separate machines, or equally well between two processes on the very same machine addressing each other through the local loopback address.

![Unix Domain Sockets vs Internet Sockets](../images/sockets/1785409507614-786484826.png)

| Socket type | Addressed by | Can communicate across a network |
|---|---|---|
| Unix domain socket | A local file system path | No, same machine only |
| Internet socket | An IP address and a port number | Yes |

---

## 3. TCP vs UDP: Two Very Different Reliability Guarantees

Internet sockets come in two fundamentally different flavors, matching two different underlying network protocols. A TCP, stream, socket is connection oriented: it establishes an explicit connection first, and then guarantees data arrives reliably and in the exact order it was sent, retransmitting anything lost along the way.

A UDP, datagram, socket makes no such guarantee at all. It is connectionless, sends individual, independent packets with no ordering or delivery guarantee whatsoever, and in exchange carries meaningfully lower overhead, no connection setup, no retransmission bookkeeping, making it the right choice for workloads that value low latency over perfect reliability, like real time video or certain gaming traffic.

![TCP vs UDP: Two Very Different Reliability Guarantees](../images/sockets/1785409507614-130715607.png)

| Property | TCP, stream socket | UDP, datagram socket |
|---|---|---|
| Connection required first | Yes | No |
| Delivery guaranteed | Yes, retransmits lost data | No |
| Ordering guaranteed | Yes | No |
| Relative overhead | Higher | Lower |

---

## 4. The Server Side Sequence

Setting up a server socket follows a well defined, standard sequence of calls. socket creates a new communication endpoint. bind attaches that endpoint to a specific local address and port, claiming it for this server. listen marks the socket as ready to accept incoming connection requests. accept then blocks until a client actually connects, and returns a brand new, separate connected socket specifically for that one client, letting the original listening socket keep waiting for further new connections.

![The Server Side Sequence](../images/sockets/1785409507614-492931555.png)

**c**

```c
int server_fd = socket(AF_INET, SOCK_STREAM, 0);
bind(server_fd, (struct sockaddr *)&address, sizeof(address));
listen(server_fd, 10);                          // queue up to 10 pending connections

int client_fd = accept(server_fd, NULL, NULL);  // blocks until a client connects
read(client_fd, buffer, sizeof(buffer));         // ordinary file descriptor operations
write(client_fd, response, response_len);
```

---

## 5. The Client Side Sequence

A client follows a much shorter sequence. socket creates its own endpoint, exactly like on the server side, and connect requests an actual connection to a specific server address and port. Once connect succeeds, the client can read and write on that socket exactly like the server does on its own accepted connection.

![The Client Side Sequence](../images/sockets/1785409507614-456245681.png)

**c**

```c
int fd = socket(AF_INET, SOCK_STREAM, 0);
connect(fd, (struct sockaddr *)&server_address, sizeof(server_address));
write(fd, request, request_len);
read(fd, buffer, sizeof(buffer));
```

---

## 6. The Handshake: Server and Client Together

Putting both sides together completes the picture. A client sends a connection request toward a server address it already knows. The server, already listening, has its accept call return with a brand new connected socket specifically dedicated to that one client. From that point forward, both sides simply read and write on their respective connected sockets, exactly like ordinary file descriptors.

![The Handshake: Server and Client Together](../images/sockets/1785409507940-348695436.png)

---

## 7. Why Sockets Generalize Where Other IPC Mechanisms Cannot

Every other IPC mechanism covered across this module, pipes, shared memory, message queues, is fundamentally restricted to processes running on the same physical machine. Sockets specifically do not carry this restriction, the exact same API, socket, connect or bind and listen, read, write, close, works completely identically whether the other endpoint is a process on the same machine or halfway around the world across a real network.

![Why Sockets Generalize Where Other IPC Mechanisms Cannot](../images/sockets/1785409507940-93877817.png)

> **Tying directly back to the message passing chapter**
> 
> This is exactly the property the message passing chapter identified as message passing central advantage over shared memory: no requirement for directly shared physical memory means the same model extends naturally across a network. Sockets are the concrete, real world mechanism that actually delivers on that promise.

---

## 8. Common Mistakes and Interview Angle

- Assuming a socket needs an entirely separate API from ordinary file operations, when a connected socket is itself just a file descriptor, and read, write, and close all work on it exactly as they do on any open file.
- Assuming TCP is always the right choice simply because it is more reliable, when UDP lower overhead is a genuine, deliberate tradeoff appropriate for latency sensitive workloads that can tolerate occasional loss.
- Forgetting that a Unix domain socket, despite using the same general socket API, is still restricted to local, same machine communication, exactly like a named pipe.

> **Interview angle**
> 
> Be ready to walk through the standard server sequence, socket, bind, listen, accept, and the client sequence, socket, connect, from memory, and to explain the TCP versus UDP tradeoff precisely in terms of reliability versus overhead, not just as a vague distinction.

This closes the concrete IPC mechanisms covered in this module. The remaining chapters revisit pipes and signals specifically through the lens of this module IPC framework, tying every mechanism in this course together into one coherent picture.

