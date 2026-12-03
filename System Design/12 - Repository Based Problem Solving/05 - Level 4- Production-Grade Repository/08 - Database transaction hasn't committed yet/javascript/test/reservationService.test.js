const { ReservationRepository } = require('./repositories/ReservationRepository');
const { EventBus } = require('./repositories/EventBus');
const { ShippingConsumer } = require('./services/ShippingConsumer');
const { ReservationService } = require('./services/ReservationService');

function setup() {
  const reservationRepository = new ReservationRepository();
  const eventBus = new EventBus();
  const shippingConsumer = new ShippingConsumer(reservationRepository);
  eventBus.subscribe((reservationId) => shippingConsumer.handleEvent(reservationId));
  const reservationService = new ReservationService(reservationRepository, eventBus);
  return { reservationRepository, shippingConsumer, reservationService };
}

async function caseP1() {
  const { reservationRepository, reservationService } = setup();
  await reservationService.reserveStock('res1', 'SKU-1');
  return reservationRepository.getSku('res1') === 'SKU-1';
}

async function caseF1() {
  const { shippingConsumer, reservationService } = setup();
  await reservationService.reserveStock('res1', 'SKU-1');
  return shippingConsumer.getResult('res1') === 'SKU-1';
}

async function caseF2() {
  const { shippingConsumer, reservationService } = setup();
  await reservationService.reserveStock('res2', 'SKU-2');
  return shippingConsumer.getResult('res2') === 'SKU-2';
}

async function main() {
  const cases = [
    { id: 'P1', run: caseP1 },
    { id: 'F1', run: caseF1 },
    { id: 'F2', run: caseF2 },
  ];
  let passed = 0;
  for (const c of cases) {
    const ok = await c.run();
    if (ok) passed++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
  }
  console.log(`RESULT ${passed}/${cases.length}`);
}
main();
