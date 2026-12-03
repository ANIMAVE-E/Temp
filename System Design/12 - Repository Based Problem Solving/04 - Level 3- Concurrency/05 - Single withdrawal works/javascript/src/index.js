const { WalletRepository } = require('./repositories/WalletRepository');
const { WalletService } = require('./services/WalletService');

const walletRepository = new WalletRepository(0);
const walletService = new WalletService(walletRepository);
module.exports = { walletRepository, walletService };
