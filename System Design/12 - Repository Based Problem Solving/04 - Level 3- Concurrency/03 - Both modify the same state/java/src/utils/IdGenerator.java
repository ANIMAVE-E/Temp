import java.util.concurrent.atomic.AtomicInteger;

class IdGenerator {
  AtomicInteger next = new AtomicInteger(1);

  int nextId() {
    return next.getAndIncrement();
  }
}
