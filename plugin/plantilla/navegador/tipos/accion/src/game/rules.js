// The rules, without any picture. Metres and seconds. x is right and z is towards the camera.
const STEP = 1 / 120, BODY = 0.35, REACH = 0.8, TOUCH = 0.75, EXIT_REACH = 0.9;
const clamp = (value, low, high) => Math.min(high, Math.max(low, value));

export class Rules {
  constructor(data, random = Math.random) {
    this.data = data;
    this.time = 0; this.left = 0; this.outcome = 'playing'; this.events = [];
    this.player = { x: data.spawn[0], z: data.spawn[1], turn: 0, moving: 0 };
    this.lives = data.lives; this.safe = 0;
    this.items = data.items.map(([x, z]) => ({ x, z, taken: false }));
    this.dangers = data.dangers.map((one) => ({ ...one, along: random(), way: 1, x: 0, z: 0 }));
    this.dangers.forEach((one) => this.patrol(one, 0));
  }

  get collected() { return this.items.filter((one) => one.taken).length; }
  get isOpen() { return this.collected === this.items.length; }
  say(kind, more) { this.events.push({ kind, ...more }); }
  takeEvents() { const all = this.events; this.events = []; return all; }

  /** @param input x and y from -1 to 1, and use. */
  step(seconds, input) {
    this.left += Math.min(seconds, 0.25);
    while (this.left >= STEP && this.outcome === 'playing') {
      this.left -= STEP; this.time += STEP;
      this.move(input);
      this.dangers.forEach((one) => this.patrol(one, STEP));
      this.touch();
    }
  }

  move({ x, y }) {
    const p = this.player, [wide, deep] = this.data.size;
    p.moving = Math.min(1, Math.hypot(x, y));
    if (p.moving > 0.05) p.turn = Math.atan2(-x, y);
    p.x = clamp(p.x + x * this.data.speed * STEP, BODY - wide / 2, wide / 2 - BODY);
    p.z = clamp(p.z - y * this.data.speed * STEP, BODY - deep / 2, deep / 2 - BODY);
    // Whoever walks into a block slides around it.
    for (const [bx, bz, radius] of this.data.blocks) {
      const dx = p.x - bx, dz = p.z - bz, gap = Math.hypot(dx, dz) || 0.001, need = radius + BODY;
      if (gap < need) { p.x = bx + dx / gap * need; p.z = bz + dz / gap * need; }
    }
  }

  patrol(one, step) {
    const size = Math.hypot(one.to[0] - one.from[0], one.to[1] - one.from[1]) || 1;
    one.along += one.way * one.speed * step / size;
    if (one.along >= 1 || one.along <= 0) { one.along = clamp(one.along, 0, 1); one.way = one.along ? -1 : 1; }
    one.x = one.from[0] + (one.to[0] - one.from[0]) * one.along;
    one.z = one.from[1] + (one.to[1] - one.from[1]) * one.along;
  }

  touch() {
    const p = this.player, near = (x, z, distance) => Math.hypot(p.x - x, p.z - z) < distance;
    this.safe = Math.max(0, this.safe - STEP);
    this.items.forEach((one, index) => { if (!one.taken && near(one.x, one.z, REACH)) { one.taken = true; this.say('pick', { index }); } });
    if (this.safe === 0 && this.dangers.some((one) => near(one.x, one.z, TOUCH))) {
      this.lives--; this.safe = this.data.safeSeconds; this.say('hit');
      if (this.lives <= 0) this.outcome = 'lost';
    } else if (this.isOpen && near(...this.data.exit, EXIT_REACH)) this.outcome = 'won';
  }

  /** Everything that the screen says, in one answer. */
  hud(say) {
    return { top: `${say('items')} ${this.collected}/${this.items.length} · ${say('lives')} ${this.lives}/${this.data.lives}`, hint: say(this.isOpen ? 'hint.exit' : 'hint.collect') };
  }
}
