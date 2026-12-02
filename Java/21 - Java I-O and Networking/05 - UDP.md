# UDP

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/udp

TCP covered a protocol built entirely around correctness, a handshake before anything moves, acknowledgment of every segment, automatic retransmission of anything lost, and guaranteed ordering. **UDP**, the User Datagram Protocol, makes essentially the opposite set of tradeoffs, and Java exposes it through a completely different pair of classes, **DatagramSocket** and **DatagramPacket**, rather than Socket and ServerSocket.  
This topic covers what connectionless and unreliable actually mean in concrete terms, builds a real UDP sender and receiver, and lays out exactly when trading reliability for speed is the right engineering call.

---

## 1. Connectionless, What That Actually Means

UDP is described as **connectionless** because there is no handshake, no setup phase, and no ongoing connection tracked by either side. A UDP sender simply addresses a self contained packet to a destination address and port and sends it, with no prior confirmation that anything is even listening there.  
This is a structural difference from TCP, not just a missing feature. TCP's Socket represents an ongoing, stateful conversation between two specific endpoints, while UDP's DatagramSocket is closer to a mailbox, it can send a packet to any address at any moment and receive packets from any sender, all without ever establishing a dedicated connection to any one of them.

![With no handshake, a sender simply fires a packet at an address, the receiver may or may not be listening, and no ongoing connection is tracked by either side](images/udp/1784367905618-48663227.png)

*This is the exact absence of the three way handshake covered for TCP in the previous topic.*

---

## 2. DatagramSocket and DatagramPacket

Java represents UDP communication with two classes working together. **DatagramSocket** is the actual socket, a program creates one to both send and receive packets, and unlike Socket and ServerSocket, the very same DatagramSocket class handles both roles, there is no separate server side class for UDP.  
A **DatagramPacket** is one complete, self contained message, it bundles the actual data being sent together with the destination address and port, or, on the receiving side, is filled in with the data and the sender's address and port once a packet actually arrives. Every single packet carries its own destination information, because there is no persistent connection remembering it.

![DatagramSocket sends and receives packets, and a DatagramPacket is one self contained message carrying data plus a destination address and port](images/udp/1784367907770-851326167.png)

*One socket class, one packet class, no separate client or server variant, unlike Socket and ServerSocket.*

```java
import java.net.DatagramSocket;
import java.net.DatagramPacket;
import java.net.InetAddress;

public class QuickPacketExample {
    public static void main(String[] args) throws Exception {
        byte[] data = "Hello over UDP".getBytes();
        InetAddress address = InetAddress.getByName("localhost");

        DatagramPacket packet = new DatagramPacket(data, data.length, address, 6000);

        try (DatagramSocket socket = new DatagramSocket()) {
            socket.send(packet);
        }
    }
}
```

---

## 3. Unreliable, What That Actually Means

UDP is described as **unreliable**, or more precisely, **best effort**, because a sent packet might arrive, might arrive late, or might simply be dropped somewhere along the network path, and UDP itself does absolutely nothing about it. There is no acknowledgment sent back, and no automatic retransmission of a packet that never arrives, unlike the retry behavior TCP performs invisibly.  
If an application actually needs to know a packet arrived, or needs a lost one resent, it has to build that logic itself, UDP simply does not provide it. This is a genuine tradeoff, not a defect, removing acknowledgment and retransmission is exactly what makes UDP lighter weight and faster than TCP.

![A sender sends a packet, which may arrive, arrive late, or be dropped, and there is no acknowledgment and no automatic retransmission](images/udp/1784367909440-449501473.png)

*Contrast this directly with the acknowledgment and retransmission loop TCP performs for every single segment.*

> **Best Effort Is a Real Engineering Choice, Not a Flaw**
>
> It is tempting to read unreliable as broken, but UDP is unreliable entirely on purpose. Skipping handshakes, acknowledgments, and retransmission removes real overhead and latency, which is exactly why UDP is the correct choice for the use cases covered later in this topic, where a late retransmitted packet is actually worse than simply dropping it.

---

## 4. No Ordering Guarantees Either

Beyond simply not guaranteeing delivery, UDP also makes no promise about the **order** packets arrive in. Three packets sent one after another can genuinely arrive in a different order, or not at all, and UDP hands each one to the receiving application exactly as it arrives, with no reordering step in between.  
This is the direct opposite of TCP's ordering guarantee covered in the previous topic. An application built on UDP that actually cares about order has to include its own sequence numbers inside the data itself and handle reordering in its own code.

![Packets one, two, three are sent but may arrive as two, three, one or two, one, and UDP delivers them exactly as they arrive, unordered](images/udp/1784367911067-408478470.png)

*TCP reorders for the application automatically, UDP delivers whatever arrives, in whatever order it arrives.*

---

## 5. A Real Example: A UDP Sender and Receiver

UdpReceiver below creates a single DatagramSocket bound to a fixed port and calls receive(), which blocks until a packet actually arrives, then prints the sender's address and the message contained in that packet.

```java
import java.net.DatagramSocket;
import java.net.DatagramPacket;

public class UdpReceiver {
    public static void main(String[] args) throws Exception {
        int port = 6000;
        try (DatagramSocket socket = new DatagramSocket(port)) {
            System.out.println("UDP receiver listening on port " + port);

            byte[] buffer = new byte[1024];
            DatagramPacket packet = new DatagramPacket(buffer, buffer.length);

            socket.receive(packet); // blocks until a packet arrives
            String message = new String(packet.getData(), 0, packet.getLength());
            System.out.println("Received from " + packet.getAddress() + ": " + message);
        }
    }
}
```

```java
import java.net.DatagramSocket;
import java.net.DatagramPacket;
import java.net.InetAddress;

public class UdpSender {
    public static void main(String[] args) throws Exception {
        byte[] data = "Hello from a UDP sender".getBytes();
        InetAddress address = InetAddress.getByName("localhost");

        try (DatagramSocket socket = new DatagramSocket()) {
            DatagramPacket packet = new DatagramPacket(data, data.length, address, 6000);
            socket.send(packet);
        }
        System.out.println("Packet sent");
    }
}
```

![UdpSender builds a DatagramPacket and sends it over a DatagramSocket, and UdpReceiver receives it through its own DatagramSocket and reads the packet data out](images/udp/1784367912751-926506157.png)

*Run UdpReceiver first so it is listening, then run UdpSender, exactly the same run order convention used for the TCP examples.*

> **No Constructor Level Connection Attempt Here**
>
> Notice UdpSender's DatagramSocket is created with no arguments at all, and nothing fails even if UdpReceiver is not running yet, the send() call simply fires the packet. This is a direct, visible consequence of UDP being connectionless, there is no connection to fail, only a packet that may or may not ever be read by anything.

---

## 6. TCP Versus UDP, Side by Side

Every difference covered across this topic and the previous one comes down to one underlying tradeoff, guaranteed correctness against raw speed and low overhead. Laid out directly side by side, the contrast becomes concrete.

| Aspect | TCP | UDP |
|---|---|---|
| Connection model | Connection oriented, three way handshake first | Connectionless, packets sent with no setup |
| Reliability | Reliable, lost segments are automatically retransmitted | Best effort, lost packets are simply gone |
| Ordering | Guaranteed, segments delivered in the order sent | Not guaranteed, packets delivered as they arrive |
| Java classes | Socket, ServerSocket | DatagramSocket, DatagramPacket |
| Overhead | Higher, handshake plus acknowledgments | Lower, no handshake, no acknowledgments |
| Typical use case | File transfer, web pages, email, banking | Video streaming, live gaming, VoIP calls |

---

## 7. When UDP Is the Right Choice

UDP is the right choice whenever **speed and low latency** matter more than a perfect, complete copy of every byte sent. **Live video streaming** is the clearest example, if one video frame's data arrives late or is lost, the right behavior is to skip it and keep playing the next frame, not to pause the entire stream waiting for a retransmission that would already be stale by the time it arrived.  
Live multiplayer gaming and voice over IP calls follow the exact same reasoning, a single dropped position update or a fraction of a second of audio is a minor, often unnoticeable glitch, whereas the latency added by TCP's retransmission and reordering guarantees would actually make the experience noticeably worse.

![Video streaming, live gaming, and VoIP are cases where speed and low latency matter more than a perfect copy, making UDP the right choice](images/udp/1784367914345-549571995.png)

*This mirrors the TCP use case diagram from the previous topic exactly, but points to the opposite conclusion.*

> **Real Video and Voice Protocols Add Their Own Reliability Layer**
>
> Applications like video calling do not use raw UDP with zero correctness features, they build a thin custom layer on top of it, sequence numbers to detect gaps, and strategies like skipping a lost frame rather than waiting for it. This is exactly the kind of custom reliability logic UDP leaves entirely up to the application, as covered earlier in this topic.

---

## 8. Key Takeaways

- **UDP** is **connectionless**, a sender simply addresses and fires a packet with no handshake and no ongoing connection tracked by either side.
- Java represents UDP with **DatagramSocket**, which both sends and receives, and **DatagramPacket**, a single self contained message carrying its own destination address and port.
- UDP is **unreliable**, or best effort, lost packets are simply gone, with no acknowledgment and no automatic retransmission the way TCP provides.
- UDP gives **no ordering guarantee**, packets can arrive in a different order than they were sent, and reordering, if needed, is entirely the application's own responsibility.
- The core tradeoff is speed and low overhead against guaranteed correctness, TCP for file transfer, web pages, email, and banking, UDP for live video streaming, gaming, and voice calls.
- The final topic, **Client Server Applications**, pulls Socket, ServerSocket, and the threading covered in an earlier module together into a small multi client server built on top of TCP.
