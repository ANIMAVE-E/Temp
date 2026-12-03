const { SeatRepository } = require('./repositories/SeatRepository');
const { WalletRepository } = require('./repositories/WalletRepository');
const { SeatService } = require('./services/SeatService');
const { CheckoutService } = require('./services/CheckoutService');

const seatRepository = new SeatRepository();
const walletRepository = new WalletRepository(0);
const seatService = new SeatService(seatRepository);
const checkoutService = new CheckoutService(seatService, walletRepository);
module.exports = { seatRepository, walletRepository, seatService, checkoutService };
