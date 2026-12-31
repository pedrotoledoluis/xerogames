// Draws what the rules say. It never decides anything.
import * as THREE from 'three';
import { ball, box, figure, post } from '../engine/shapes.js';

export class View {
  constructor(picture, rules, data) {
    this.picture = picture; this.rules = rules; this.time = 0; this.shake = 0;
    const { look, size: [wide, deep] } = data, group = this.group = new THREE.Group();
    const add = (mesh, x = 0, z = 0, y = 0) => { mesh.position.set(x, y, z); group.add(mesh); return mesh; };
    add(box(wide, 0.4, deep, look.floor), 0, 0, -0.4);
    add(box(wide + 1, 1.4, 0.5, look.wall), 0, -deep / 2 - 0.25);
    for (const side of [-1, 1]) add(box(0.5, 1.4, deep, look.wall), side * (wide / 2 + 0.25), 0);
    data.blocks.forEach(([x, z, radius]) => add(post(radius, 1.1, look.block), x, z));
    this.items = data.items.map(([x, z]) => add(ball(0.28, look.item, 0.6), x, z, 0.3));
    this.dangers = data.dangers.map(() => add(figure(look.danger, 1.25)));
    this.exit = add(box(1.6, 0.12, 1.6, look.exit, 0.1), ...data.exit);
    this.door = add(box(1.6, 1.2, 0.2, look.block), ...data.exit);
    this.player = add(figure(look.player));
    this.target = new THREE.Vector3();
    picture.scene.add(group);
    picture.camera.position.set(0, 12.6, 9.6);
    picture.camera.lookAt(0, 0, 0.4);
    this.step(0);
  }

  react({ kind }) { if (kind === 'hit') this.shake = 0.35; }

  step(seconds) {
    const { rules, player } = this, p = rules.player;
    this.time += seconds;
    this.shake = Math.max(0, this.shake - seconds);
    player.position.set(p.x, Math.abs(Math.sin(this.time * 11)) * 0.12 * p.moving, p.z);
    player.rotation.y = p.turn;
    player.visible = rules.safe === 0 || Math.floor(this.time * 12) % 2 === 0;
    rules.items.forEach((one, i) => { this.items[i].visible = !one.taken; this.items[i].position.y = 0.3 + Math.sin(this.time * 3 + i) * 0.1; });
    rules.dangers.forEach((one, i) => { this.dangers[i].position.set(one.x, Math.abs(Math.sin(this.time * 6)) * 0.08, one.z); this.dangers[i].rotation.y = Math.atan2(-(one.to[0] - one.from[0]) * one.way, -(one.to[1] - one.from[1]) * one.way); });
    this.door.visible = !rules.isOpen;
    this.group.position.x = Math.sin(this.time * 70) * this.shake * 0.25;
  }

  dispose() { this.picture.scene.remove(this.group); this.group.traverse((one) => one.geometry?.dispose()); }
}
