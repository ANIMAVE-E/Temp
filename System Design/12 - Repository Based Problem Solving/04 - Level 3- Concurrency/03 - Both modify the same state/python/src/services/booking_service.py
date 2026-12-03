import asyncio
from models.booking import create_booking
from models.slot_status import BOOKED
from utils.id_generator import create_id_generator
from exceptions.not_found_exception import NotFoundException
from exceptions.slot_unavailable_exception import SlotUnavailableException


class BookingService:
    def __init__(self, slot_repository, booking_repository):
        self.slot_repository = slot_repository
        self.booking_repository = booking_repository
        self.next_id = create_id_generator()

    async def book_slot(self, slot_id, user_id):
        slot = await self.slot_repository.find_by_id(slot_id)
        if not slot:
            raise NotFoundException(f'Slot {slot_id} not found')
        if slot['status'] == BOOKED:
            raise SlotUnavailableException(slot_id)
        await asyncio.sleep(0.005)
        booking_id = self.next_id()
        booking = create_booking(booking_id, slot_id, user_id)
        self.booking_repository.save(booking)
        self.slot_repository.mark_booked(slot_id)
        return booking
