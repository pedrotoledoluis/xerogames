import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import { drive } from '../src/game/bot.js';
import { Rules } from '../src/game/rules.js';

const read = (name) => JSON.parse(fs.readFileSync(new URL(`../src/game/${name}`, import.meta.url), 'utf8'));
const data = read('data.json'), seeded = (seed) => () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };

function race(goal, seed, look = () => {}) {
  const rules = new Rules(data, seeded(seed));
  for (let i = 0; i < 60 * 200 && rules.outcome === 'playing'; i++) { rules.step(1 / 60, drive(rules, goal)); look(rules); }
  return rules;
}

test('a good driver wins in 30 to 70 seconds', () => {
  for (let seed = 1; seed <= 12; seed++) {
    const rules = race('win', seed);
    assert.equal(rules.outcome, 'won', `seed ${seed}: place ${rules.place}`);
    assert.ok(rules.time > 30 && rules.time < 70, `${rules.time} seconds`);
  }
});

test('whoever does not steer loses, and still reaches the end', () => {
  const rules = race('lose', 2);
  assert.equal(rules.outcome, 'lost');
  assert.ok(rules.player.finished > 0);
});

test('the big place and the list always say the same, also in the last step', () => {
  race('win', 5, (rules) => {
    const { place, order } = rules.hud((key) => key), mine = order.findIndex((one) => one.me) + 1;
    assert.equal(parseInt(place), mine);
    assert.equal(rules.place, mine);
    for (let i = 1; i < 4; i++) assert.ok(rules.order[i].finished || rules.order[i - 1].finished || rules.order[i - 1].along >= rules.order[i].along);
  });
});

test('nobody moves before the start', () => {
  const rules = new Rules(data, seeded(1)), before = rules.player.along;
  rules.step(0.2, { x: 1, use: true });
  assert.equal(rules.player.along, before);
  assert.equal(rules.player.boost, 0);
});

test('every language has the same texts', () => {
  const [first, ...others] = Object.values(read('texts.json')).map((one) => Object.keys(one).sort());
  for (const other of others) assert.deepEqual(other, first);
});
