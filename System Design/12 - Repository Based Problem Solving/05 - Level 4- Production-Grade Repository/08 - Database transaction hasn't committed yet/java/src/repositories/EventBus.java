import java.util.function.Consumer;

class EventBus {
  Consumer<String> listener;
  void subscribe(Consumer<String> listener) { this.listener = listener; }
  void publish(String reservationId) {
    if (listener != null) listener.accept(reservationId);
  }
}
