// What every type of game shares: title, pause, end, texts, sound and the loop. How it is played belongs to src/game.
import { Input } from './engine/input.js';
import { Picture } from './engine/picture.js';
import { Sound } from './engine/sound.js';
import { Rules } from './game/rules.js';
import { View } from './game/view.js';
import { drive } from './game/bot.js';
import data from './game/data.json';
import texts from './game/texts.json';

const $ = (id) => document.getElementById(id);
const LANGUAGES = Object.keys(texts);
// After #: bot=win or bot=lose plays alone, nivel=0 to 3 keeps one picture level, rapido=4 plays faster, semilla=1 repeats a game.
const options = new URLSearchParams(location.hash.slice(1));
const game = { phase: 'title', language: 0, frames: 0, level: 0 };
window.juego = game;

const say = (key) => texts[LANGUAGES[game.language]][key] ?? key;
const seeded = (seed) => () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
const picture = new Picture($('view'), data.look), sound = new Sound();
if (options.has('nivel')) picture.setLevel(+options.get('nivel'));
let view;

function show(phase) {
  game.phase = phase;
  document.body.className = phase;
  const ended = phase === 'ended', key = ended ? game.rules.outcome : phase;
  $('title').textContent = say(`${key}.title`);
  $('body').textContent = say(`${ended ? 'ended' : phase}.body`);
  $('go').textContent = say(`${phase}.go`);
}

function prepare() {
  view?.dispose();
  game.rules = new Rules(data, options.has('semilla') ? seeded(+options.get('semilla')) : Math.random);
  view = new View(picture, game.rules, data);
  drawTexts();
}

function begin() {
  prepare();
  show('playing');
}

function press(name) {
  sound.start();
  if (name === 'mute') sound.toggle();
  else if (name === 'language') { game.language = (game.language + 1) % LANGUAGES.length; show(game.phase); drawTexts(); }
  else if (name === 'back') { if (game.phase === 'playing') show('paused'); else if (game.phase === 'paused') show('playing'); }
  else if (name === 'confirm') { if (game.phase === 'paused') show('playing'); else if (game.phase !== 'playing') begin(); }
}

const input = new Input(press);
$('go').addEventListener('click', () => { $('go').blur(); press('confirm'); });
document.addEventListener('visibilitychange', () => { if (document.hidden && game.phase === 'playing' && !options.has('bot')) show('paused'); });

/** Everything on screen comes from one answer of the rules, so two texts can never say different things. */
function drawTexts() {
  const hud = game.hud = game.rules.hud(say);
  $('place').textContent = hud.place ?? '';
  $('top').textContent = hud.top;
  $('order').replaceChildren(...(hud.order ?? []).map(({ name, me }, i) => { const line = document.createElement('li'); line.textContent = `${i + 1}. ${name}`; line.className = me ? 'me' : ''; return line; }));
  $('hint').textContent = hud.hint ?? '';
  $('big').textContent = hud.big ?? '';
}

function step(seconds) {
  const { rules } = game;
  rules.step(seconds, options.has('bot') ? drive(rules, options.get('bot')) : input.read());
  for (const event of rules.takeEvents()) { sound.play(event.sound ?? event.kind); view.react(event); }
  if (rules.outcome === 'playing') return;
  sound.play(rules.outcome === 'won' ? 'win' : 'lose');
  drawTexts();
  show('ended');
}

let last = 0;
function frame(now) {
  requestAnimationFrame(frame);
  const seconds = Math.min(0.1, Math.max(0.0001, (now - last) / 1000));
  last = now;
  input.poll();
  if (!options.has('nivel') && !document.hidden) picture.watch(seconds);
  for (let i = 0; i < (+options.get('rapido') || 1) && game.phase === 'playing'; i++) step(seconds);
  if (game.phase === 'playing') drawTexts();
  if (game.phase !== 'paused') view.step(seconds);
  picture.draw(view.target);
  game.level = picture.level;
  game.frames++;
}

prepare();
show('title');
requestAnimationFrame(frame);
