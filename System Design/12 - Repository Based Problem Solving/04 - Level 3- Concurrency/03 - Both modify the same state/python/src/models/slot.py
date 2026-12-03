from models.slot_status import AVAILABLE


def create_slot(slot_id):
    return {'id': slot_id, 'status': AVAILABLE}
