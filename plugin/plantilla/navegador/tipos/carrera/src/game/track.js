// The middle line of the road. A place on it is "along" (metres from its beginning) and "side" (metres to the right).
const SPACING = 2, DETAIL = 40, REACH = 4;

export class Track {
  /** @param points [x, z] places of the road, which become one smooth line. Ahead is -Z. */
  constructor(points) {
    const fine = [];
    for (let i = 0; i < points.length - 1; i++) {
      const [a, b, c, d] = [points[Math.max(0, i - 1)], points[i], points[i + 1], points[Math.min(points.length - 1, i + 2)]];
      for (let k = 0; k < DETAIL; k++) fine.push([0, 1].map((axis) => smooth(a[axis], b[axis], c[axis], d[axis], k / DETAIL)));
    }
    fine.push(points.at(-1));
    // Equal steps, so that one metre along is one metre everywhere.
    this.x = [fine[0][0]]; this.z = [fine[0][1]];
    let missing = SPACING;
    for (let i = 1; i < fine.length; i++) {
      const [x, z] = fine[i - 1], dx = fine[i][0] - x, dz = fine[i][1] - z, size = Math.hypot(dx, dz);
      let at = missing;
      for (; at <= size; at += SPACING) { this.x.push(x + dx * at / size); this.z.push(z + dz * at / size); }
      missing = at - size;
    }
    const last = this.x.length - 1, around = (i) => [Math.max(0, i - REACH), Math.min(last, i + REACH)];
    this.length = last * SPACING;
    this.heading = [];
    for (let i = 0; i <= last; i++) {
      const [a, b] = around(i), heading = Math.atan2(this.x[b] - this.x[a], -(this.z[b] - this.z[a])), before = this.heading[i - 1] ?? heading;
      this.heading.push(before + Math.atan2(Math.sin(heading - before), Math.cos(heading - before)));
    }
    this.curve = this.heading.map((_, i) => { const [a, b] = around(i); return (this.heading[b] - this.heading[a]) / ((b - a) * SPACING); });
  }

  at(along) {
    const place = Math.min(Math.max(along, 0), this.length) / SPACING, i = Math.min(Math.floor(place), this.x.length - 2), part = place - i;
    const mix = (list) => list[i] + (list[i + 1] - list[i]) * part;
    return { x: mix(this.x), z: mix(this.z), heading: mix(this.heading), curve: mix(this.curve) };
  }

  /** The point of the scene for that place of the road. */
  place(along, side) {
    const { x, z, heading } = this.at(along);
    return { x: x + Math.cos(heading) * side, z: z + Math.sin(heading) * side, heading };
  }
}

const smooth = (a, b, c, d, t) => 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
