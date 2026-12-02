# Socket Programming

*Java › Java I/O and Networking*

Source: https://algorithmxlr8.io/languages/java/module-21-java-i-o-and-networking/socket-programming

Every topic so far in Module 21 moved bytes or characters between a program and a file on the same machine. **Socket Programming** is where this module turns outward, covering how two separate programs, often on two entirely different machines, exchange data over a network using the exact same read and write style streams already covered in Byte Streams and Character Streams.  
This topic introduces the socket itself, the Socket and ServerSocket classes that create one in Java, and builds a genuinely working client and server that talk to each other over a real network connection.

---

## 1. What a Socket Actually Is

A **socket** is an endpoint for network communication, one side of a two way connection between two programs. Think of a socket as a phone handset, a program picks it up to either place a call to another program or answer one, and once both sides are connected, data flows both directions until either side hangs up.  
In Java, a socket is not a magic network specific object, once a connection is established it exposes an **InputStream** and an **OutputStream**, the exact same abstract classes covered in Byte Streams. Reading from and writing to a network connection uses the same read() and write() calls a program would use on a file, the network plumbing underneath is simply a different kind of stream source.

![Program A on one machine connects through its socket to a socket on Program B on another machine, forming a two way connection](images/socket-programming/1784367722409-409486031.png)

*A socket is one endpoint of a connection, the two sockets together form the full communication channel.*

---

## 2. Addresses, Ports, and Why They Matter

Connecting to a program over a network requires two pieces of information, not one. The **IP address** identifies which machine to reach, but a single machine typically runs many programs at once, a web server, a mail server, a game server, all potentially active simultaneously. The **port number**, an integer from 0 to 65535, identifies which specific program on that machine should receive the connection.  
Without ports, a machine could only run one network capable program at a time. With them, one machine can run a web server on port 80 and a completely unrelated chat server on port 5000, and incoming connections are routed to the correct program based purely on which port they targeted.

![An IP address identifies which machine to reach, a port number identifies which program on that machine, and a socket needs both together](images/socket-programming/1784367724212-928063974.png)

*A socket connection is always identified by the pair of address and port, never by address alone.*

| Port Range | Typical Use |
|---|---|
| 0 to 1023 | Well known ports reserved for standard services, port 80 for HTTP, port 443 for HTTPS, port 22 for SSH |
| 1024 to 49151 | Registered ports, often used by specific named applications and services |
| 49152 to 65535 | Dynamic or private ports, commonly used for custom applications and temporary client connections |

![Port 80 is reserved for HTTP, port 443 for HTTPS, and port 22 for SSH by convention, while ports above 1024 are generally free for custom programs to use](images/socket-programming/1784367730624-193849514.png)

*These specific numbers, 80, 443, 22, are conventions the whole internet relies on, not hard technical rules.*

> **Picking a Port for a Custom Program**
>
> A program written for this module's examples should pick a port above 1024 to avoid colliding with well known services and to avoid needing elevated operating system permissions, which binding to a port below 1024 typically requires on most systems.

---

## 3. The Socket and ServerSocket Classes

Java splits the two sides of a connection into two different classes, reflecting the fact that a client and a server play genuinely different roles when a connection first forms. **ServerSocket** is the class a server uses, it binds to a port and waits, listening for an incoming connection attempt.  
Calling **accept()** on a ServerSocket blocks, meaning the calling thread pauses there and does nothing else, until some client actually connects. Once a client does connect, accept() returns a brand new **Socket** object representing that specific client's connection, and the original ServerSocket goes right back to listening for the next one.  
The client side is simpler, a program creates a plain **Socket** directly, passing the server's host name or IP address and port number, and that constructor call itself performs the connection attempt.

![ServerSocket listens on a port, and accept blocks until a client connects then returns a new Socket for that client, while a client side Socket connects directly to a host and port](images/socket-programming/1784367725933-662188789.png)

*ServerSocket exists purely to listen and hand off, the actual two way conversation always happens through a Socket.*

---

## 4. The Connection Handshake, Step by Step

Setting up a socket connection always follows the same sequence regardless of what the client and server actually talk about afterward. The server creates a ServerSocket bound to an agreed upon port and calls accept(), which blocks. The client, knowing that host and port in advance, creates a Socket, which triggers the actual connection attempt.  
Once the underlying network layer completes the connection, accept() on the server unblocks and returns a new Socket representing that specific client. From that moment forward, both sides hold a connected Socket, and either one can read from and write to it using the streams it exposes.

![The server creates a ServerSocket and calls accept which blocks, the client creates a Socket to the host and port, the connection is established, accept returns a Socket on the server side, and both sides now hold a connected Socket](images/socket-programming/1784367727497-805282300.png)

*This exact sequence, listen, connect, accept returns, repeats for every single socket based program in this module.*

---

## 5. A Real Minimal Example: An Echo Server

An **echo server** is the simplest possible useful server, whatever a client sends, it reads and immediately sends straight back. It is small enough to read in full, yet it exercises every concept covered so far, ServerSocket, accept(), the Socket it returns, and reading and writing through that socket's streams.

```java
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;

public class EchoServer {
    public static void main(String[] args) throws IOException {
        int port = 5000;
        try (ServerSocket serverSocket = new ServerSocket(port)) {
            System.out.println("Echo server listening on port " + port);

            try (Socket clientSocket = serverSocket.accept();
                 BufferedReader in = new BufferedReader(
                         new InputStreamReader(clientSocket.getInputStream()));
                 PrintWriter out = new PrintWriter(clientSocket.getOutputStream(), true)) {

                System.out.println("Client connected");
                String line;
                while ((line = in.readLine()) != null) {
                    System.out.println("Received: " + line);
                    out.println(line); // echo it straight back
                }
            }
        }
    }
}
```

---

## 6. The Matching Echo Client

The client side connects to that same port, sends a line of text, and prints back whatever the server echoes. Notice it uses **getInputStream()** and **getOutputStream()** on its Socket exactly the same way the server does, a Socket looks identical from either side once it is connected.

```java
import java.io.*;
import java.net.Socket;

public class EchoClient {
    public static void main(String[] args) throws IOException {
        try (Socket socket = new Socket("localhost", 5000);
             BufferedReader in = new BufferedReader(
                     new InputStreamReader(socket.getInputStream()));
             PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
             BufferedReader keyboard = new BufferedReader(new InputStreamReader(System.in))) {

            System.out.println("Type a message to send to the echo server:");
            String message = keyboard.readLine();

            out.println(message);
            String response = in.readLine();
            System.out.println("Server echoed: " + response);
        }
    }
}
```

![The client writes a line, the server reads that line, the server writes the same line back, and the client reads the echoed line](images/socket-programming/1784367729095-413059241.png)

*Run EchoServer first, then EchoClient, in two separate terminals against localhost port 5000.*

> **Running the Two Programs Together**
>
> EchoServer and EchoClient are two separate programs, run in two separate terminal windows, in that order. EchoServer must already be listening before EchoClient tries to connect, otherwise the connection attempt fails immediately with a ConnectException. This two program, two terminal pattern is how every socket example in this module is meant to be run.

> **PrintWriter's Second Constructor Argument Matters**
>
> Passing true as PrintWriter's second constructor argument turns on autoFlush, which forces buffered output to actually be sent over the network every time println() is called. Without it, text can sit in an internal buffer indefinitely and the other side never receives it, a very common first bug when writing socket code.

---

## 7. What This Minimal Example Does Not Yet Handle

EchoServer above accepts exactly one client, handles it fully, and then the server program ends. A real server needs to accept many clients, one after another or even simultaneously, which is a natural next step once the basic connection mechanics covered here are solid.  
This topic also leaves open exactly which underlying network protocol Socket and ServerSocket are actually using to guarantee that bytes written on one side really do arrive, in order, on the other. That guarantee is not automatic for every kind of network communication, and it is the exact subject the next topic, **TCP**, covers directly.

---

## 8. Key Takeaways

- A **socket** is an endpoint for network communication, and in Java a connected socket exposes an InputStream and OutputStream, the same abstract stream classes covered in Byte Streams.
- A connection needs both an **IP address**, identifying which machine, and a **port number**, identifying which program on that machine, ports 0 to 1023 are conventionally reserved for well known services.
- **ServerSocket** binds to a port and its accept() method blocks until a client connects, then returns a new **Socket** representing that specific client.
- A client creates a **Socket** directly with a host and port, and that constructor call performs the actual connection attempt.
- An echo server, reading a line and immediately writing it back, is small enough to demonstrate the entire connect, read, write cycle end to end, and is a genuinely common first program for learning sockets.
- The next topic, **TCP**, covers the reliable, connection oriented protocol that Socket and ServerSocket use under the hood to make the guarantees this topic's example quietly depended on.
