import asyncio
from models.slot import create_slot
from models.slot_status import BOOKED


class SlotRepository:
    def __init__(self):
        self.slots = {}

    def add_slot(self, slot_id):
        self.slots[slot_id] = create_slot(slot_id)

    async def find_by_id(self, slot_id):
        await asyncio.sleep(0.01)
        return self.slots.get(slot_id)

    def mark_booked(self, slot_id):
        if slot_id in self.slots:
            self.slots[slot_id]['status'] = BOOKED
