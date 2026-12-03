function validateEmail(email) {
  const valid = typeof email === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  return { valid, errors: valid ? [] : ['Invalid email format'] };
}
module.exports = { validateEmail };
