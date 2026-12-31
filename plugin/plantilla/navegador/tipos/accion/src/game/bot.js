// The scripted player. It only sees what a person sees: places, not the future.
const AFRAID = 2.6;

export function drive(rules, goal) {
  const p = rules.player, danger = rules.dangers.reduce((a, b) => (Math.hypot(a.x - p.x, a.z - p.z) < Math.hypot(b.x - p.x, b.z - p.z) ? a : b), rules.dangers[0]);
  if (goal === 'lose') return towards(danger.x - p.x, danger.z - p.z);
  const [x, z] = rules.isOpen ? rules.data.exit : nearest(rules);
  let dx = x - p.x, dz = z - p.z;
  const far = Math.hypot(dx, dz) || 1;
  dx /= far; dz /= far;
  // Things in the way push it aside, always to the side that is closer to where it goes.
  for (const [bx, bz, radius] of rules.data.blocks) [dx, dz] = avoid(dx, dz, p.x - bx, p.z - bz, radius + 1.1, 1.6);
  if (danger) [dx, dz] = avoid(dx, dz, p.x - danger.x, p.z - danger.z, AFRAID, 2.4);
  return towards(dx, dz);
}

function nearest(rules) {
  const p = rules.player, open = rules.items.filter((one) => !one.taken);
  const best = open.reduce((a, b) => (Math.hypot(a.x - p.x, a.z - p.z) <= Math.hypot(b.x - p.x, b.z - p.z) ? a : b));
  return [best.x, best.z];
}

function avoid(dx, dz, ax, az, reach, force) {
  const gap = Math.hypot(ax, az) || 0.01;
  if (gap > reach) return [dx, dz];
  const push = force * (1 - gap / reach), side = ax * dz - az * dx >= 0 ? 1 : -1;
  return [dx + (ax / gap + side * az / gap * 0.8) * push, dz + (az / gap - side * ax / gap * 0.8) * push];
}

function towards(dx, dz) {
  const size = Math.hypot(dx, dz) || 1;
  return { x: dx / size, y: -dz / size, use: false };
}
