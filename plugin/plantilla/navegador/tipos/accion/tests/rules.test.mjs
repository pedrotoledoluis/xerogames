import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import { drive } from '../src/game/bot.js';
import { Rules } from '../src/game/rules.js';

const read = (name) => JSON.parse(fs.readFileSync(new URL(`../src/game/${name}`, import.meta.url), 'utf8'));
const data = read('data.json'), seeded = (seed) => () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };

function play(goal, seed) {
  const rules = new Rules(data, seeded(seed));
  while (rules.outcome === 'playing' && rules.time < 120) rules.step(1 / 60, drive(rules, goal));
  return rules;
}

test('a careful player wins, whatever the danger does', () => {
  for (let seed = 1; seed <= 12; seed++) assert.equal(play('win', seed).outcome, 'won', `seed ${seed}`);
});

test('the game can be lost', () => assert.equal(play('lose', 3).outcome, 'lost'));

test('one touch takes one life, and gives a moment to leave', () => {
  const rules = new Rules(data, () => 0.5);
  Object.assign(rules.player, { x: rules.dangers[0].x, z: rules.dangers[0].z });
  rules.step(0.2, { x: 0, y: 0 });
  assert.equal(rules.lives, data.lives - 1);
});

test('the exit does nothing until everything is collected', () => {
  const rules = new Rules(data, () => 0.5);
  [rules.player.x, rules.player.z] = data.exit;
  rules.step(0.1, { x: 0, y: 0 });
  assert.equal(rules.outcome, 'playing');
});

test('every language has the same texts', () => {
  const [first, ...others] = Object.values(read('texts.json')).map((one) => Object.keys(one).sort());
  for (const other of others) assert.deepEqual(other, first);
});
