from exceptions.domain_exception import DomainException


class SlotUnavailableException(DomainException):
    def __init__(self, slot_id):
        super().__init__(f'Slot {slot_id} is already booked')
        self.slot_id = slot_id
