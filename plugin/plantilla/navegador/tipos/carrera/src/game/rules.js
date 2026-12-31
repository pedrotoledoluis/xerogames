// The rules of the race, without any picture. Metres and seconds.
import { Track } from './track.js';

const STEP = 1 / 120, GRASS = 3, GRASS_TOP = 17, BRAKE = 20, BEND = 0.28, PAD_REACH = 1.8, PAD_SECONDS = 1, ROCK_REACH = 1.5, SAFE = 1.2, BODY = 1.5;
const clamp = (value, low, high) => Math.min(high, Math.max(low, value));

export class Rules {
  constructor(data, random = Math.random) {
    this.data = data; this.random = random; this.track = new Track(data.line);
    this.time = 0; this.left = 0; this.outcome = 'playing'; this.events = []; this.countdown = data.countdown;
    const runner = (one, i) => ({ top: one.top, name: one.name, along: data.start - (i % 2) * 2, side: [-1.5, 1.5, -4, 4][i], speed: 0, sideways: 0, boost: 0, wait: 2, safe: 0, finished: 0, lane: 0, nextLane: 0, nextBoost: 4 + i * 2 });
    this.runners = [data.player, ...data.rivals].map(runner);
    this.player = this.runners[0];
    this.sort();
  }

  say(kind, more) { this.events.push({ kind, ...more }); }
  takeEvents() { const all = this.events; this.events = []; return all; }

  /** The only place where the order of the race is decided. The place, the list and the result all read it from here. */
  sort() {
    const before = this.order?.indexOf(this.player);
    this.order = [...this.runners].sort((a, b) => (a.finished || Infinity) - (b.finished || Infinity) || b.along - a.along || this.runners.indexOf(a) - this.runners.indexOf(b));
    this.place = this.order.indexOf(this.player) + 1;
    if (before !== undefined && this.place < before + 1) this.say('pass');
  }

  /** @param input x from -1 (left) to 1 (right), and use for the boost. */
  step(seconds, input) {
    if (input.use) this.boost(this.player);
    this.left += Math.min(seconds, 0.25);
    while (this.left >= STEP && this.outcome === 'playing') {
      this.left -= STEP;
      if (this.countdown > 0) { this.count(); continue; }
      this.time += STEP;
      this.runners.forEach((one) => this.move(one, one === this.player ? input.x : this.think(one)));
      this.sort();
      if (this.player.finished) this.outcome = this.place === 1 ? 'won' : 'lost';
    }
  }

  count() {
    const before = Math.ceil(this.countdown);
    this.countdown = Math.max(0, this.countdown - STEP);
    if (Math.ceil(this.countdown) !== before) this.say(this.countdown > 0 ? 'count' : 'go');
  }

  boost(one) {
    if (this.countdown > 0 || one.wait > 0 || one.finished) return false;
    one.boost = this.data.boost.seconds; one.wait = this.data.boost.wait;
    if (one === this.player) this.say('use');
    return true;
  }

  move(one, steer) {
    const { data, track } = this, { half } = data, mine = one === this.player;
    for (const timer of ['boost', 'wait', 'safe']) one[timer] = Math.max(0, one[timer] - STEP);
    const road = track.at(one.along), onGrass = Math.abs(one.side) > half;
    let top = one.boost > 0 ? data.boost.speed : one.top;
    if (onGrass) top = one.boost > 0 ? top * 0.75 : GRASS_TOP;
    // Whoever is behind tries harder, but it cannot fly: a good race can be won and a bad one is lost.
    if (!mine) top += clamp((this.player.along - one.along) * 0.06, -3, 3);
    if (one.finished) top = 0;
    one.speed = one.speed > top ? Math.max(top, one.speed - BRAKE * STEP) : Math.min(top, one.speed + (one.boost > 0 ? 45 : data.player.acceleration) * STEP);
    one.sideways += (clamp(steer, -1, 1) * data.player.steering * Math.min(1, one.speed / 10) - one.sideways) * Math.min(1, 9 * STEP);
    one.along += one.speed * STEP;
    // A bend pushes outwards. Rivals know their road and are not pushed.
    one.side = clamp(one.side + (one.sideways - (mine ? road.curve * one.speed * one.speed * BEND : 0)) * STEP, -half - GRASS, half + GRASS);
    this.touch(one);
    if (!one.finished && one.along >= data.finish) one.finished = this.time;
  }

  touch(one) {
    const near = ([along, side], reach) => Math.abs(along - one.along) < reach && Math.abs(side - one.side) < reach;
    if (one.boost < PAD_SECONDS && this.data.pads.some((pad) => near(pad, PAD_REACH))) { one.boost = PAD_SECONDS; if (one === this.player) this.say('pick'); }
    if (one.safe === 0 && this.data.rocks.some((rock) => near(rock, ROCK_REACH))) { one.safe = SAFE; one.speed *= 0.4; one.boost = 0; if (one === this.player) this.say('hit'); }
    for (const other of this.runners) {
      if (other === one || Math.abs(other.along - one.along) > 1.6 || Math.abs(other.side - one.side) > BODY) continue;
      one.side += (one.side < other.side || (one.side === other.side && this.runners.indexOf(one) < this.runners.indexOf(other)) ? -1 : 1) * 3 * STEP;
    }
  }

  /** What a rival wants to do: a lane that changes now and then, away from the rocks. */
  think(one) {
    if ((one.nextLane -= STEP) <= 0) { one.nextLane = 2 + this.random() * 3; one.lane = (this.random() * 2 - 1) * 4; }
    if ((one.nextBoost -= STEP) <= 0 && this.boost(one)) one.nextBoost = 8 + this.random() * 6;
    return clamp((this.clear(one, one.lane) - one.side) * 0.7, -1, 1);
  }

  /** The closest free place to that lane, looking at the rocks ahead. */
  clear(one, lane) {
    const keep = ROCK_REACH + 0.9, rock = this.data.rocks.find(([along]) => along > one.along - 1 && along < one.along + one.speed * 1.4);
    if (!rock || Math.abs(rock[1] - lane) > keep) return lane;
    const way = lane === rock[1] ? (rock[1] > 0 ? -1 : 1) : Math.sign(lane - rock[1]), free = rock[1] + way * keep;
    return Math.abs(free) < this.data.half ? free : rock[1] - way * keep;
  }

  /** Everything that the screen says, in one answer. */
  hud(say) {
    const { place, order, player, data } = this, left = Math.max(0, Math.ceil(data.finish - player.along));
    return {
      place: `${place}º`,
      order: order.map((one) => ({ name: one === player ? say('me') : one.name, me: one === player })),
      top: `${say('left')} ${left} m`,
      hint: this.countdown > 0 ? say('hint.steer') : player.wait === 0 ? say('hint.boost') : '',
      big: this.countdown > 0 ? String(Math.ceil(this.countdown)) : this.time < 0.8 ? say('go') : '',
    };
  }
}
