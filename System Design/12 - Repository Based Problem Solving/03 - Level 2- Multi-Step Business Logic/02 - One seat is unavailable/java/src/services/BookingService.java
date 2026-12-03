import java.util.*;

class BookingService {
  RoomRepository roomRepository;
  BookingService(RoomRepository roomRepository) { this.roomRepository = roomRepository; }

  String bookRooms(List<String> roomIds) {
    boolean allOk = true;
    for (int i = 0; i < roomIds.size() - 1; i++) {
      if (!roomRepository.isAvailable(roomIds.get(i))) {
        allOk = false;
      }
    }
    if (!allOk) return "FAILED";
    for (String roomId : roomIds) {
      roomRepository.reserve(roomId);
    }
    return "RESERVED";
  }
}
