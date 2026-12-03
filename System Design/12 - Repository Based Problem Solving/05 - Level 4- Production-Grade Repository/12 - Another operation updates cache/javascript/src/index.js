const { ProductRepository } = require('./repositories/ProductRepository');
const { ProductService } = require('./services/ProductService');

const productRepository = new ProductRepository();
const productService = new ProductService(productRepository);
module.exports = { productRepository, productService };
