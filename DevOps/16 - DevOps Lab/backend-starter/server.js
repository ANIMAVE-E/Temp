// DevOps Lab API, same routes and JSON shapes as the site. No npm packages needed (Node 18+).
//   node server.js            -> http://127.0.0.1:8080/api/devops-lab
// Env: PORT, EXECUTOR (piston|docker|local), PISTON_URL, RUN_TIMEOUT_MS, LAB_USER (dev login stand-in)
'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const S = require('./lab-script');
const { exec, MODE } = require('./executor');

const LAB = path.resolve(__dirname, '..');
const PROBLEMS = JSON.parse(fs.readFileSync(path.join(LAB, 'problems.json'), 'utf8'));
const BY_SLUG = Object.fromEntries(PROBLEMS.map(p => [p.slug, p]));
const DB_FILE = path.join(__dirname, 'data', 'submissions.json');
fs.mkdirSync(path.dirname(DB_FILE), { recursive: true });
const db = fs.existsSync(DB_FILE) ? JSON.parse(fs.readFileSync(DB_FILE, 'utf8')) : { submissions: [] };
const save = () => fs.writeFileSync(DB_FILE, JSON.stringify(db, null, 2));

const LIMITS = { maxHistory: 80, maxCommand: 2000, maxBody: 256 * 1024, perMinute: 60 };

// ---- checks: checks/<slug>.json = [{ "label": "...", "test": "bash test" }] ----
function checksFor(p) {
  const f = path.join(LAB, 'checks', p.slug + '.json');
  if (fs.existsSync(f)) return JSON.parse(fs.readFileSync(f, 'utf8'));
  return null; // not written yet
}
const setupPath = p => path.join(LAB, p.dir, 'setup.sh');

// ---- tiny rate limit (per user, per minute) ----
const hits = new Map();
function limited(user) {
  const now = Date.now(), w = hits.get(user) || [];
  const recent = w.filter(t => now - t < 60000); recent.push(now); hits.set(user, recent);
  return recent.length > LIMITS.perMinute;
}

// ---- helpers ----
const send = (res, code, obj) => { res.writeHead(code, { 'Content-Type': 'application/json' }); res.end(JSON.stringify(obj)); };
function readBody(req) {
  return new Promise((ok, bad) => {
    let s = ''; req.on('data', d => { s += d; if (s.length > LIMITS.maxBody) { bad(new Error('too big')); req.destroy(); } });
    req.on('end', () => { try { ok(s ? JSON.parse(s) : {}); } catch { bad(new Error('bad json')); } });
  });
}
function validate(body, needCommand) {
  const history = body.history;
  if (!Array.isArray(history) || !history.every(c => typeof c === 'string')) return 'history must be a list of strings';
  if (history.length > LIMITS.maxHistory) return `This session has more than ${LIMITS.maxHistory} commands. Reset the lab to start a fresh session.`;
  if (history.some(c => c.length > LIMITS.maxCommand)) return `A command must be under ${LIMITS.maxCommand} characters`;
  if (needCommand) {
    if (typeof body.command !== 'string' || !body.command.trim()) return 'command is required';
    if (body.command.length > LIMITS.maxCommand) return `A command must be under ${LIMITS.maxCommand} characters`;
  }
  return null;
}

async function doRun(p, history, command) {
  const r = await exec(S.runScript({ setupPath: setupPath(p), history, command }));
  const m = S.parse(r.stdout);
  if (r.timedOut) return { output: '', outputBytes: 0, truncated: false, exitCode: null, cwd: S.HOME, tree: [], treeTruncated: false, timedOut: true };
  const c = S.cap(m.body);
  return { output: c.text, outputBytes: c.bytes, truncated: c.truncated, exitCode: m.exitCode, cwd: m.cwd, tree: m.tree, treeTruncated: m.treeTruncated, timedOut: false };
}
async function doCheck(p, history) {
  const checks = checksFor(p);
  if (!checks) return { error: 'No automatic checks for this problem yet', status: 501 };
  const r = await exec(S.checkScript({ setupPath: setupPath(p), history, checks }));
  if (r.timedOut) return { results: checks.map(c => ({ label: c.label, passed: false })), passedCount: 0, totalCount: checks.length, timedOut: true };
  const m = S.parse(r.stdout);
  return { ...S.parseChecks(m.body, checks), timedOut: false };
}

// ---- routes ----
const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url, 'http://x');
    const user = req.headers['x-lab-user'] || process.env.LAB_USER || 'dev';   // replace with real auth (JWT cookie)
    const parts = url.pathname.replace(/^\/api\/devops-lab\/?/, '').split('/').filter(Boolean);
    if (!url.pathname.startsWith('/api/devops-lab')) return send(res, 404, { message: 'Not found' });
    if (req.method !== 'GET' && limited(user)) return send(res, 429, { message: 'Too many requests, slow down' });

    // GET /api/devops-lab  -> list + solved
    if (req.method === 'GET' && parts.length === 0) {
      const solved = [...new Set(db.submissions.filter(s => s.user === user && s.verdict === 'Accepted').map(s => s.slug))];
      return send(res, 200, { data: PROBLEMS.map(p => ({ slug: p.slug, order: p.order, title: p.title, difficulty: p.difficulty, topic: p.topic, isPremium: p.premium, locked: false })), solved, hasAccess: true });
    }
    // GET /api/devops-lab/slug/:slug -> detail (+ starting tree)
    if (req.method === 'GET' && parts[0] === 'slug' && parts[1]) {
      const p = BY_SLUG[parts[1]]; if (!p) return send(res, 404, { message: 'Problem not found' });
      const r = await doRun(p, [], ':');
      return send(res, 200, { data: { slug: p.slug, order: p.order, title: p.title, difficulty: p.difficulty, topic: p.topic, isPremium: p.premium, description: p.description, hints: p.hints, checks: p.checks, home: S.HOME, tree: r.tree, treeTruncated: r.treeTruncated } });
    }
    const p = BY_SLUG[parts[0]];
    if (!p) return send(res, 404, { message: 'Problem not found' });
    const action = parts[1];

    // GET /:slug/submissions  and  /:slug/submissions/:id
    if (req.method === 'GET' && action === 'submissions') {
      const mine = db.submissions.filter(s => s.user === user && s.slug === p.slug);
      if (parts[2]) { const s = mine.find(x => x._id === parts[2]); return s ? send(res, 200, { data: s }) : send(res, 404, { message: 'Not found' }); }
      return send(res, 200, { data: mine.map(({ _id, verdict, passedCount, totalCount, createdAt }) => ({ _id, verdict, passedCount, totalCount, createdAt })).reverse() });
    }
    if (req.method !== 'POST') return send(res, 404, { message: 'Not found' });
    const body = await readBody(req);
    const err = validate(body, action === 'run');
    if (err) return send(res, 400, { message: err });

    if (action === 'run') return send(res, 200, await doRun(p, body.history, body.command));
    if (action === 'file') {
      if (typeof body.path !== 'string' || !body.path || body.path.includes('\0')) return send(res, 400, { message: 'path is required' });
      if (path.posix.isAbsolute(body.path) || path.posix.normalize(body.path).startsWith('..')) return send(res, 400, { message: 'path must stay inside your home folder' });
      const r = await exec(S.fileScript({ setupPath: setupPath(p), history: body.history, filePath: body.path }));
      if (r.timedOut) return send(res, 200, { content: '', bytes: 0, truncated: false, missing: false, timedOut: true });
      const m = S.parse(r.stdout), c = S.cap(m.body);
      return send(res, 200, { content: m.exitCode === 44 ? '' : c.text, bytes: m.exitCode === 44 ? 0 : c.bytes, truncated: c.truncated, missing: m.exitCode === 44, timedOut: false });
    }
    if (action === 'check' || action === 'submit') {
      const r = await doCheck(p, body.history);
      if (r.error) return send(res, r.status, { message: r.error });
      if (action === 'check') return send(res, 200, r);
      const verdict = r.timedOut ? 'Time Limit Exceeded' : r.passedCount === r.totalCount ? 'Accepted' : 'Wrong Answer';
      const sub = { _id: crypto.randomBytes(12).toString('hex'), user, slug: p.slug, verdict, passedCount: r.passedCount, totalCount: r.totalCount, history: body.history, results: r.results, createdAt: new Date().toISOString() };
      db.submissions.push(sub); save();
      return send(res, 200, { verdict, ...r });
    }
    return send(res, 404, { message: 'Not found' });
  } catch (e) {
    console.error(e);
    return send(res, 500, { message: 'Server error' });
  }
});

const PORT = +(process.env.PORT || 8080);
server.listen(PORT, '127.0.0.1', () => console.log(`DevOps Lab API on http://127.0.0.1:${PORT}/api/devops-lab  (executor: ${MODE})`));
