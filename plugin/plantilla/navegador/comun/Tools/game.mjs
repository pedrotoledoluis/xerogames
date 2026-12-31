// The only tool of a browser game. Run it from the folder of the game: node Tools/game.mjs <action>
//   level     builds the game, lets the scripted player win it in a browser that nobody sees, and leaves it ready to play
//   build     only builds dist/juego.html, one file that opens with a double click and needs no network
//   bot       the scripted player: --lose to lose, --burst=2 for 12 pictures in a row from that second
//   measure   frames per second at 1920x1080 on the graphics card
//   test      the tests of the rules
//   play      opens the game for the person
import { spawn, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
process.chdir(root);
const [action = 'level', ...rest] = process.argv.slice(2);
const option = (name) => rest.find((one) => one === `--${name}` || one.startsWith(`--${name}=`))?.split('=')[1] ?? (rest.includes(`--${name}`) ? '' : undefined);
const page = path.resolve('dist/juego.html'), shots = 'Docs/capturas';
const stop = (message) => { console.error(message); process.exit(1); };

/** The packages live inside the game. Their own install scripts never run. */
function packages() {
  if (fs.existsSync('node_modules/three') && fs.existsSync('node_modules/esbuild') && fs.existsSync('node_modules/playwright-core')) return;
  // npm.cmd needs a shell on Windows. The line is fixed: nothing of the person goes in it.
  const done = spawnSync(`npm ${fs.existsSync('package-lock.json') ? 'ci' : 'install'} --ignore-scripts --no-audit --no-fund`, { shell: true, stdio: 'inherit', windowsHide: true });
  if (done.status !== 0) stop('No se pudieron bajar las piezas del juego. Revisa la conexión a internet y repite.');
}

async function build() {
  packages();
  const { build: bundle } = await import('esbuild');
  const result = await bundle({
    entryPoints: ['src/main.js'], bundle: true, minify: true, format: 'iife', target: 'es2022', write: false, legalComments: 'none',
    loader: { '.glb': 'binary', '.png': 'dataurl', '.jpg': 'dataurl', '.webp': 'dataurl', '.ogg': 'dataurl', '.mp3': 'dataurl', '.wav': 'dataurl' },
  });
  const script = result.outputFiles[0].text.replaceAll('</script', '<\\/script');
  const html = fs.readFileSync('src/index.html', 'utf8').replace('/*STYLE*/', () => fs.readFileSync('src/style.css', 'utf8')).replace('/*SCRIPT*/', () => script);
  fs.mkdirSync('dist', { recursive: true });
  fs.writeFileSync(page, html);
  console.log(`dist/juego.html: ${(html.length / 1048576).toFixed(1)} MB`);
}

/** Chrome or Edge, which Windows already has. It shows no window and makes no sound. */
async function open(options, width, height) {
  packages();
  if (!fs.existsSync(page)) await build();
  const { chromium } = await import('playwright-core');
  const args = ['--mute-audio', '--enable-gpu', '--ignore-gpu-blocklist', '--disable-background-timer-throttling', '--disable-renderer-backgrounding'];
  let browser;
  for (const channel of ['chrome', 'msedge']) { try { browser = await chromium.launch({ channel, headless: true, args }); break; } catch { /* not installed */ } }
  if (!browser) stop('No encuentro Chrome ni Edge.');
  const tab = await browser.newPage({ viewport: { width, height } }), problems = [];
  tab.on('console', (message) => { if (message.type() === 'error') problems.push(message.text().slice(0, 500)); });
  tab.on('pageerror', (error) => problems.push(String(error.stack).slice(0, 800)));
  tab.on('request', (request) => { if (/^https?:/.test(request.url())) problems.push(`Pide algo a internet: ${request.url()}`); });
  await tab.goto(`${pathToFileURL(page)}#${options}`);
  await tab.waitForFunction(() => window.juego?.frames > 2, null, { timeout: 60000 }).catch(() => problems.push('El juego no llegó a dibujar.'));
  return { browser, tab, problems };
}

async function bot() {
  const goal = option('lose') === undefined ? 'win' : 'lose', burst = option('burst');
  const { browser, tab, problems } = await open(`bot=${goal}&semilla=${option('seed') || 1}&nivel=0&rapido=${burst === undefined ? 3 : 1}`, 1280, 720);
  const picture = (name) => tab.screenshot({ path: `${shots}/${goal}-${name}.png` });
  const state = () => tab.evaluate(() => ({ phase: juego.phase, outcome: juego.rules.outcome, time: juego.rules.time, details: juego.hud.top, place: juego.hud.place }));
  fs.mkdirSync(shots, { recursive: true });
  try {
    await picture('title');
    // In every frame the big place and the list have to say the same.
    await tab.evaluate(() => {
      window.disagreements = 0;
      const look = () => { const place = parseInt(document.getElementById('place').textContent), mine = [...document.querySelectorAll('#order li')].findIndex((one) => one.className === 'me') + 1; if (mine && place !== mine) window.disagreements++; requestAnimationFrame(look); };
      look();
    });
    await tab.keyboard.press('Enter');
    await tab.waitForFunction(() => juego.phase === 'playing' && juego.rules.time > 0.8, null, { timeout: 20000 });
    await picture('start');
    if (burst !== undefined) {
      await tab.waitForFunction((from) => juego.rules.time >= from || juego.phase !== 'playing', +burst || 0, { timeout: 60000 });
      for (let i = 1; i <= 12; i++) await picture(`frame-${String(i).padStart(2, '0')}`);
    } else {
      await tab.waitForFunction(() => juego.rules.time > 6 || juego.phase !== 'playing', null, { timeout: 30000 });
      await picture('middle');
    }
    await tab.waitForFunction(() => juego.phase === 'ended', null, { timeout: 120000 }).catch(() => problems.push('La partida no terminó en 2 minutos.'));
    const end = await state();
    await tab.waitForTimeout(300);
    await picture('end');
    await tab.keyboard.press('Enter');
    await tab.waitForTimeout(400);
    const again = await state();
    const wrong = await tab.evaluate(() => window.disagreements);
    if (wrong) problems.push(`El puesto y la lista no coincidieron en ${wrong} cuadros.`);
    if (again.phase !== 'playing') problems.push('No se puede jugar otra vez.');
    const report = { goal, reached: end.phase === 'ended' && end.outcome === (goal === 'win' ? 'won' : 'lost'), seconds: +end.time.toFixed(1), place: end.place, details: end.details, problems: [...new Set(problems)].slice(0, 5) };
    fs.writeFileSync(`${shots}/bot-${goal}.json`, JSON.stringify(report, null, 2));
    console.log(JSON.stringify(report));
    if (!report.reached || problems.length) stop(`El jugador automático no logró '${goal}' sin errores.`);
  } finally { await browser.close(); }
}

async function measure() {
  const level = option('level');
  const { browser, tab, problems } = await open(`bot=win&semilla=1${level ? `&nivel=${level}` : ''}`, 1920, 1080);
  try {
    await tab.keyboard.press('Enter');
    const result = await tab.evaluate((seconds) => new Promise((done) => {
      const all = [], begun = performance.now();
      let last = begun;
      const tick = (now) => {
        all.push(now - last); last = now;
        if (now - begun < seconds * 1000) return requestAnimationFrame(tick);
        const sorted = all.slice(1).sort((a, b) => a - b), gl = document.getElementById('view').getContext('webgl2'), more = gl.getExtension('WEBGL_debug_renderer_info');
        done({ averageFps: +(1000 * sorted.length / sorted.reduce((a, b) => a + b)).toFixed(1), slowestFrameMs: +sorted.at(-1).toFixed(1), level: juego.level, card: gl.getParameter(more ? more.UNMASKED_RENDERER_WEBGL : gl.RENDERER) });
      };
      requestAnimationFrame(tick);
    }), +(option('seconds') || 10));
    fs.mkdirSync(shots, { recursive: true });
    fs.writeFileSync(`${shots}/fluidez.json`, JSON.stringify({ ...result, problems }, null, 2));
    console.log(JSON.stringify(result));
  } finally { await browser.close(); }
}

function test() {
  const done = spawnSync(process.execPath, ['--test', 'tests/'].concat(fs.readdirSync('tests').map((name) => `tests/${name}`)).filter((one) => one !== 'tests/'), { stdio: 'inherit', windowsHide: true });
  if (done.status !== 0) stop('Hay pruebas que fallan.');
}

switch (action) {
  case 'build': await build(); break;
  case 'level': await build(); await bot(); console.log('Listo: el nivel se puede jugar y ganar.'); break;
  case 'bot': await bot(); break;
  case 'measure': await measure(); break;
  case 'test': test(); break;
  case 'play':
    if (!fs.existsSync(page)) stop('Todavía no hay una versión para jugar. Ejecuta antes la acción level.');
    spawn('explorer.exe', [page], { detached: true, stdio: 'ignore' }).unref();
    break;
  default: stop(`No existe la acción '${action}'.`);
}
