# TCP

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/tcp

Socket Programming built a genuinely working echo server and client without ever naming the protocol underneath them. That protocol is **TCP**, the Transmission Control Protocol, and every guarantee that example quietly relied on, the connection being there when accept() returned, the echoed line arriving intact and in order, comes directly from TCP.  
This topic names that protocol explicitly, explains what connection oriented and reliable actually mean in concrete terms, and expands the previous topic's single line echo into a short back and forth conversation between client and server.

---

## 1. Where TCP Sits Underneath Socket and ServerSocket

**TCP** is a transport layer protocol, one of the layers of software between an application and the raw physical network. When a Java program creates a plain **Socket** or **ServerSocket**, as in Socket Programming, it is, without any extra configuration, using TCP to actually move data between the two machines.  
Java exposes this as a design choice, not an accident, DatagramSocket exists as a completely separate class for the alternative protocol covered in the next topic, UDP. Choosing Socket and ServerSocket is choosing TCP.

![Application code using Socket and ServerSocket sits on top of TCP, which provides reliability and ordering, which sits on top of IP, which routes between machines, over the physical network](images/tcp/1784367812975-720685297.png)

*TCP is the specific layer responsible for turning an unreliable network into something Socket can build a dependable connection on top of.*

---

## 2. Connection Oriented, What That Actually Means

TCP is described as **connection oriented** because a formal connection is established before any real data moves, and explicitly torn down afterward. Underneath the JVM, this is done with a **three way handshake**, a short exchange of control messages between client and server that confirms both sides are ready and agree on initial sequencing information.  
This is exactly the handshake that Socket Programming's accept() and Socket constructor triggered without showing the detail. Once that handshake finishes, both sides hold what TCP treats as a stable, ongoing conversation, not a single isolated message.

![A three way handshake establishes the connection first, then data is exchanged over that open connection, and finally the connection is closed explicitly by either side](images/tcp/1784367814897-873909802.png)

*Connection oriented means the connection itself is a real, tracked thing, not just an address a packet happens to be addressed to.*

---

## 3. Reliable, What That Actually Means

TCP is described as **reliable** because it actively works to guarantee that every byte sent actually arrives, and arrives only once. Every segment of data TCP sends must be acknowledged by the receiving side, if an acknowledgment does not come back within an expected window, TCP assumes the segment was lost and **retransmits** it automatically.  
None of this retransmission logic is visible to a Java program using Socket, it happens entirely inside the operating system's TCP implementation. A program simply calls write() and can trust that, barring a genuine connection failure, the bytes will show up correctly on the other end.

![The sender transmits a segment, and if it is not acknowledged because it was lost or timed out, TCP retransmits it, otherwise the sender moves on to the next segment](images/tcp/1784367817081-228681131.png)

*This retry loop runs silently underneath every Socket read and write call, which is exactly why application code never has to implement its own retry logic for lost data.*

---

## 4. Ordering Guarantees

A real network can deliver packets out of order, a later piece of data can genuinely arrive before an earlier one due to routing differences along the way. TCP hides this completely, it numbers every segment it sends and reassembles them in the correct order before ever handing bytes to the application through a Socket's InputStream.  
This is precisely why the echo client from Socket Programming could trust that readLine() returned the exact line it had sent, in the exact order it wrote it, without writing a single line of reordering logic itself.

![Segments one, two, three are sent in order, may arrive out of order over the network, but TCP reorders them before delivery so the application receives them correctly ordered](images/tcp/1784367819121-259355385.png)

*Ordering and reliability together are what let a Java program treat a Socket like a simple, dependable stream instead of a stream of unpredictable network packets.*

> **Reliability and Ordering Come at a Real Cost**
>
> Handshakes, acknowledgments, and retransmissions are not free, they add latency and consume extra network messages beyond the actual data being sent. TCP trades some raw speed for correctness, which is exactly the tradeoff the next topic, UDP, exists to describe from the opposite direction.

---

## 5. A Real Example: Expanding the Echo Server into a Conversation

The previous topic's EchoServer handled exactly one line and then ended. This expanded version, TcpConversationServer, keeps reading and echoing lines in a loop until the client sends a specific DONE signal, turning a single exchange into a genuine short conversation over one persistent TCP connection.

```java
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;

public class TcpConversationServer {
    public static void main(String[] args) throws IOException {
        int port = 5001;
        try (ServerSocket serverSocket = new ServerSocket(port)) {
            System.out.println("TCP conversation server listening on port " + port);

            try (Socket clientSocket = serverSocket.accept();
                 BufferedReader in = new BufferedReader(
                         new InputStreamReader(clientSocket.getInputStream()));
                 PrintWriter out = new PrintWriter(clientSocket.getOutputStream(), true)) {

                System.out.println("Client connected");
                String line;
                while ((line = in.readLine()) != null) {
                    if (line.equals("DONE")) {
                        out.println("Goodbye");
                        break;
                    }
                    System.out.println("Received: " + line);
                    out.println("Echo: " + line);
                }
            }
        }
        System.out.println("Connection closed, server exiting");
    }
}
```

---

## 6. The Matching Client, Sending Several Messages

TcpConversationClient sends a small fixed list of messages one after another over the same connection, printing each response as it arrives, then sends DONE to signal it is finished before the connection closes.

```java
import java.io.*;
import java.net.Socket;

public class TcpConversationClient {
    public static void main(String[] args) throws IOException {
        try (Socket socket = new Socket("localhost", 5001);
             BufferedReader in = new BufferedReader(
                     new InputStreamReader(socket.getInputStream()));
             PrintWriter out = new PrintWriter(socket.getOutputStream(), true)) {

            String[] messages = { "Hello server", "How are you", "This is TCP", "DONE" };

            for (String message : messages) {
                out.println(message);
                String response = in.readLine();
                System.out.println("Server said: " + response);
            }
        }
    }
}
```

![The client sends message one, the server reads and replies, the client sends message two, the server reads and replies, the client sends DONE, and the server closes the connection](images/tcp/1784367821203-482825638.png)

*A single TCP connection, opened once, carries every message in this whole conversation, unlike a fresh connection per message.*

> **One Connection, Many Messages, Is the Whole Point**
>
> Notice the connection from Socket Programming's accept() call is opened exactly once and reused for every message exchanged in TcpConversationServer. Establishing a TCP connection has real overhead from its handshake, so real applications keep a connection open across many messages rather than reconnecting for each one.

---

## 7. When TCP Is the Right Choice

TCP is the right choice whenever correctness matters more than shaving off every millisecond of latency. **File transfer** is the clearest case, a corrupted or reordered chunk of a downloaded file is a real bug, not a minor imperfection, so the retransmission and ordering guarantees TCP provides are worth their overhead.  
The same reasoning applies to loading a web page, sending an email, or transferring money between bank accounts, in every one of these, losing or misordering even a small piece of data produces a genuinely broken result, not just a slightly degraded one.

![File transfer, web pages, email, and banking transactions are all cases where correctness matters more than raw speed, making TCP the right choice](images/tcp/1784367823305-80301664.png)

*This is the single deciding question for TCP: can this data tolerate being lost, or does every byte actually have to arrive.*

| Scenario | Why TCP Fits |
|---|---|
| Downloading a file | A missing or corrupted chunk makes the whole file broken, not just slightly degraded |
| Loading a web page | Missing HTML or image bytes produce a visibly broken page |
| Sending an email | Losing part of the message is not an acceptable outcome |
| Bank transaction data | Every byte of the request must arrive correctly and exactly once |

---

## 8. Key Takeaways

- **TCP** is the transport layer protocol that Java's Socket and ServerSocket use by default, and every guarantee the Socket Programming example relied on comes from it.
- TCP is **connection oriented**, a three way handshake establishes the connection before any data moves, and the connection is explicitly closed afterward.
- TCP is **reliable**, every segment must be acknowledged, and unacknowledged segments are automatically retransmitted, all invisibly to the Java program using Socket.
- TCP guarantees **ordering**, segments that arrive out of order over the network are reassembled into the correct sequence before the application ever sees them.
- A single TCP connection can and should carry many messages back and forth, as TcpConversationServer and TcpConversationClient demonstrate, rather than opening a new connection per message.
- TCP is the right choice whenever correctness matters more than raw speed, file transfer, web pages, email, and financial transactions all fit this shape, and the next topic, **UDP**, covers the opposite tradeoff directly.
