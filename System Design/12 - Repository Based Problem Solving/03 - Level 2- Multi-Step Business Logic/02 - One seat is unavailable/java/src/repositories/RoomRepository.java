import java.util.*;

class RoomRepository {
  Set<String> reservedRooms = new HashSet<>();
  boolean isAvailable(String roomId) { return !reservedRooms.contains(roomId); }
  void reserve(String roomId) { reservedRooms.add(roomId); }
}
