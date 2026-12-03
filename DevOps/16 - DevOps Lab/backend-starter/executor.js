// Runs one bash script in a sandbox and returns { stdout, timedOut }.
//   EXECUTOR=piston  -> Piston (same engine the site uses). Default.
//   EXECUTOR=docker  -> a throwaway `docker run` per call (no Piston needed).
//   EXECUTOR=local   -> plain bash on this machine. ONLY for tests. No isolation at all.
'use strict';
const { spawn } = require('child_process');

const MODE = process.env.EXECUTOR || 'piston';
const PISTON_URL = process.env.PISTON_URL || 'http://127.0.0.1:2000';
const TIMEOUT_MS = +(process.env.RUN_TIMEOUT_MS || 3000);

async function viaPiston(script) {
  const r = await fetch(`${PISTON_URL}/api/v2/execute`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      language: 'bash', version: '5.2.0',
      files: [{ name: 'main.sh', content: script }],
      stdin: '',
      run_timeout: TIMEOUT_MS,
      compile_memory_limit: -1,
      run_memory_limit: 256 * 1024 * 1024,
    }),
  });
  if (!r.ok) throw new Error('piston ' + r.status + ' ' + (await r.text()).slice(0, 200));
  const j = await r.json();
  const run = j.run || {};
  // Piston kills on timeout with signal SIGKILL; stdout is what got out before that
  const timedOut = run.signal === 'SIGKILL' || /timed out/i.test(run.message || '');
  return { stdout: (run.stdout || '') + (run.stderr || ''), timedOut };
}

function viaProcess(cmd, args, script, env) {
  return new Promise(resolve => {
    const p = spawn(cmd, args, { stdio: ['pipe', 'pipe', 'pipe'], env: { ...process.env, ...(env || {}) } });
    let out = '', killed = false;
    const t = setTimeout(() => { killed = true; p.kill('SIGKILL'); }, TIMEOUT_MS + 500);
    p.stdout.on('data', d => { if (out.length < 2e6) out += d; });
    p.stderr.on('data', d => { if (out.length < 2e6) out += d; });
    p.on('close', () => { clearTimeout(t); resolve({ stdout: out, timedOut: killed }); });
    p.stdin.end(script);
  });
}

const viaDocker = script => viaProcess('docker', ['run', '--rm', '-i',
  '--network', 'none', '--memory', '256m', '--pids-limit', '64', '--cpus', '1',
  '--ulimit', 'fsize=10240000', '--ulimit', 'nofile=2048',
  '--read-only', '--tmpfs', '/tmp:rw,exec,size=64m', '--user', '1000:1000',
  process.env.DOCKER_IMAGE || 'devops-lab', 'bash', '-s'], script);

// local: a brand-new temp home per call, deleted afterwards (still NO isolation: tests only)
const os = require('os'), fs = require('fs'), path = require('path');
async function viaLocal(script) {
  const base = fs.mkdtempSync(path.join(os.tmpdir(), 'lab-'));
  const home = path.join(base, 'home').replace(/\\/g, '/');
  const bashHome = process.platform === 'win32' ? home.replace(/^([A-Za-z]):/, (_, d) => '/' + d.toLowerCase()) : home;
  try { return await viaProcess(process.env.BASH || 'bash', ['-s'], script, { LAB_HOME: bashHome }); }
  finally { fs.rmSync(base, { recursive: true, force: true }); }
}

module.exports = { exec: MODE === 'local' ? viaLocal : MODE === 'docker' ? viaDocker : viaPiston, MODE };
