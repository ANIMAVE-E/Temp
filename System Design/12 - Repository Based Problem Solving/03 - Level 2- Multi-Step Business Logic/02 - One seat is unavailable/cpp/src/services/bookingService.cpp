#include <string>
#include <vector>

bool isRoomAvailable(const std::string& roomId);
void reserveRoom(const std::string& roomId);

// BUG: the availability check loop stops one room short of the end of
// the list, so the LAST room in a multi-room booking request never
// gets checked.
std::string bookRooms(const std::vector<std::string>& roomIds) {
    bool allOk = true;
    for (size_t i = 0; i + 1 < roomIds.size(); i++) {
        if (!isRoomAvailable(roomIds[i])) {
            allOk = false;
        }
    }
    if (!allOk) return "FAILED";
    for (auto& roomId : roomIds) {
        reserveRoom(roomId);
    }
    return "RESERVED";
}
