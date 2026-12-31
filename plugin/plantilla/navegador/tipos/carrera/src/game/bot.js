// The scripted player. To win it follows the pads, avoids the rocks and uses the boost. To lose it lets go of the controls.
export function drive(rules, goal) {
  if (goal === 'lose') return { x: 0, y: 0, use: false };
  const p = rules.player, pad = rules.data.pads.find(([along]) => along > p.along && along < p.along + 60);
  const lane = rules.clear(p, pad ? pad[1] : 0), push = rules.track.at(p.along + 4).curve * p.speed * p.speed * 0.28 / rules.data.player.steering;
  return { x: Math.max(-1, Math.min(1, (lane - p.side) * 0.6 + push)), y: 0, use: p.wait === 0 && p.boost === 0 };
}
