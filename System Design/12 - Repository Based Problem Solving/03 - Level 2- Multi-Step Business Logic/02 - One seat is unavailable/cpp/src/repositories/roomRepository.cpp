#include <string>
#include <set>

std::set<std::string>& getReservedRooms() {
    static std::set<std::string> reservedRooms;
    return reservedRooms;
}

void resetRooms() {
    getReservedRooms().clear();
}

bool isRoomAvailable(const std::string& roomId) {
    return getReservedRooms().find(roomId) == getReservedRooms().end();
}

void reserveRoom(const std::string& roomId) {
    getReservedRooms().insert(roomId);
}
