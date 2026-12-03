def create_seat(seat_id, status, reserved_by=None):
    return {'id': seat_id, 'status': status, 'reservedBy': reserved_by}
