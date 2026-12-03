from models.booking_status import ACTIVE


def create_booking(booking_id, slot_id, user_id):
    return {'id': booking_id, 'slotId': slot_id, 'userId': user_id, 'status': ACTIVE}
