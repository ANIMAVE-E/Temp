function createIdGenerator(start = 1) {
  let next = start;
  return () => next++;
}
module.exports = { createIdGenerator };
