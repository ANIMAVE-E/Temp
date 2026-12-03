// Self-test: starts the server with EXECUTOR=local and checks the behaviour the site has.
//   EXECUTOR=local node test.js        (needs bash + GNU find on PATH)
'use strict';
process.env.EXECUTOR = process.env.EXECUTOR || 'local';
process.env.PORT = process.env.PORT || '18080';
process.env.RUN_TIMEOUT_MS = process.env.RUN_TIMEOUT_MS || '3000';
require('./server');
const B = `http://127.0.0.1:${process.env.PORT}/api/devops-lab`;
const post = (p, b) => fetch(B + p, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(b) }).then(async r => ({ s: r.status, j: await r.json() }));
const get = p => fetch(B + p).then(async r => ({ s: r.status, j: await r.json() }));
let fail = 0; const ok = (name, cond, extra) => { console.log((cond ? 'PASS ' : 'FAIL ') + name + (cond ? '' : '  ' + JSON.stringify(extra).slice(0, 300))); if (!cond) fail++; };
(async () => {
  await new Promise(r => setTimeout(r, 300));
  const L = await get(''); ok('list has 300 problems', L.j.data.length === 300, L.j.data.length);
  const D = await get('/slug/create-project-skeleton'); ok('detail has starting tree with notes.txt', D.j.data.tree.some(t => t.path === 'notes.txt'), D.j);
  const slug = '/create-project-skeleton';
  let r = await post(slug + '/run', { history: [], command: 'cat notes.txt' }); ok('run shows file content', r.j.output.includes('The new service lives in ~/webapp'), r.j);
  r = await post(slug + '/run', { history: ['mkdir -p a/b', 'cd a/b'], command: 'pwd' }); ok('cd from history persists', r.j.output.trim().endsWith('/tmp/home/a/b') || r.j.cwd.endsWith('/a/b'), r.j);
  r = await post(slug + '/run', { history: ['export FOO=bar'], command: 'echo $FOO' }); ok('export from history persists', r.j.output.trim() === 'bar', r.j);
  r = await post(slug + '/run', { history: ['echo HIDDEN'], command: 'echo shown' }); ok('old output is hidden', r.j.output.trim() === 'shown', r.j);
  r = await post(slug + '/run', { history: ['exit 1'], command: 'echo after' }); ok('exit in history does not end the session', r.j.output.trim() === 'after', r.j);
  r = await post(slug + '/run', { history: [], command: 'ls /nope' }); ok('stderr shown + exit code', r.j.exitCode !== 0 && /No such file/.test(r.j.output), r.j);
  r = await post(slug + '/run', { history: [], command: 'read x; echo got=$x' }); ok('read does not hang', r.j.output.trim() === 'got=', r.j);
  r = await post(slug + '/run', { history: [], command: 'sleep 10' }); ok('timeout is reported', r.j.timedOut === true, r.j);
  r = await post(slug + '/run', { history: [], command: 'seq 1 100000' }); ok('big output is cut', r.j.truncated === true && r.j.outputBytes > 500000, { t: r.j.truncated, b: r.j.outputBytes });
  r = await post(slug + '/file', { history: ['echo hi > x.txt'], path: 'x.txt' }); ok('file shows content after history', r.j.content.trim() === 'hi', r.j);
  r = await post(slug + '/file', { history: [], path: 'nope' }); ok('missing file flagged', r.j.missing === true, r.j);
  r = await post(slug + '/file', { history: [], path: '../../etc/passwd' }); ok('path escape refused', r.s === 400, r);
  r = await post(slug + '/check', { history: [] }); ok('check on fresh files: 1/6', r.j.passedCount === 1 && r.j.totalCount === 6, r.j);
  r = await post(slug + '/submit', { history: ['mkdir -p webapp/config webapp/logs webapp/src', 'touch webapp/src/main.py webapp/README.md'] }); ok('submit right answer: Accepted', r.j.verdict === 'Accepted', r.j);
  r = await post(slug + '/submit', { history: [] }); ok('submit wrong answer: Wrong Answer', r.j.verdict === 'Wrong Answer', r.j);
  r = await get(slug + '/submissions'); ok('submissions listed', r.j.data.length >= 2, r.j);
  r = await post(slug + '/run', { history: Array(81).fill('true'), command: 'true' }); ok('81 commands refused', r.s === 400, r);
  r = await post(slug + '/run', { history: [], command: 'x'.repeat(2001) }); ok('2001-char command refused', r.s === 400, r);
  r = await post('/copy-config-template/check', { history: [] }); ok('problem without checks says 501', r.s === 501, r);
  console.log(fail ? `\n${fail} FAILED` : '\nALL PASSED'); process.exit(fail ? 1 : 0);
})();
