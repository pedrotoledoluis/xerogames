// Draws what the rules say. It never decides anything.
import * as THREE from 'three';
import { box, figure, many, paint, post } from '../engine/shapes.js';

const BACK = 7.5, HIGH = 3.9;

export class View {
  constructor(picture, rules, data) {
    this.picture = picture; this.rules = rules; this.time = 0; this.shake = 0; this.kick = 0;
    const { look, half } = data, { track } = rules, group = this.group = new THREE.Group();
    const spot = ([along, side], high = 0) => { const { x, z, heading } = track.place(along, side); return [x, high, z, -heading]; };
    group.add(this.ground = plane(look.ground), ribbon(track, -half, half, 0.02, look.road));
    for (const side of [-1, 1]) group.add(ribbon(track, side * half - 0.2, side * half + 0.2, 0.05, look.edge));
    group.add(many(box(3, 0.08, 3, look.pad, 0.7), data.pads.map((one) => spot(one))), many(box(1.9, 1.3, 1.7, look.rock), data.rocks.map((one) => spot(one))));
    const trees = [];
    for (let along = 0; along < track.length; along += 13) for (const side of [-1, 1]) trees.push(spot([along + (side > 0 ? 6 : 0), side * (half + 5 + (along * 7 % 11))]));
    const crown = new THREE.Mesh(new THREE.ConeGeometry(1.7, 4, 8).translate(0, 3.6, 0), paint(look.tree));
    group.add(many(post(0.25, 1.8, look.trunk), trees), many(crown, trees));
    const goal = track.place(data.finish, 0), gate = new THREE.Group();
    for (const side of [-1, 1]) { const leg = box(0.5, 6, 0.5, look.goal); leg.position.x = side * (half + 0.4); gate.add(leg); }
    const top = box(half * 2 + 1.3, 1.1, 0.5, look.player); top.position.y = 5.4; gate.add(top);
    gate.position.set(goal.x, 0, goal.z); gate.rotation.y = -goal.heading; group.add(gate);
    this.bodies = rules.runners.map((_, i) => { const body = figure(i ? data.rivals[i - 1].color : look.player, 1.5); group.add(body); return body; });
    this.target = new THREE.Vector3(); this.eye = null;
    picture.scene.add(group);
    this.step(0);
  }

  react({ kind }) { if (kind === 'hit') this.shake = 0.4; if (kind === 'use' || kind === 'pick') this.kick = 1; }

  step(seconds) {
    const { rules, picture: { camera } } = this, p = rules.player;
    this.time += seconds;
    this.shake = Math.max(0, this.shake - seconds); this.kick = Math.max(0, this.kick - seconds);
    rules.runners.forEach((one, i) => {
      const { x, z, heading } = rules.track.place(one.along, one.side), body = this.bodies[i];
      // The steps follow the real speed: feet that slide look wrong at once.
      body.position.set(x, Math.abs(Math.sin(one.along * 0.55 + i)) * 0.22 * Math.min(1, one.speed / 8), z);
      body.rotation.set(-one.speed * 0.006, -heading - one.sideways * 0.03, -one.sideways * 0.025, 'YXZ');
    });
    const behind = rules.track.place(p.along - BACK, p.side * 0.75), ahead = rules.track.place(p.along + 9, p.side * 0.6);
    const eye = new THREE.Vector3(behind.x, HIGH, behind.z);
    this.eye = this.eye?.lerp(eye, 1 - Math.exp(-12 * seconds)) ?? eye;
    camera.position.copy(this.eye).y += Math.sin(this.time * 60) * this.shake * 0.4;
    camera.lookAt(ahead.x, 1.1, ahead.z);
    camera.fov = 58 + p.speed * 0.25 + this.kick * 7;
    camera.updateProjectionMatrix();
    this.target.set(ahead.x, 0, ahead.z);
    this.ground.position.set(p.along ? ahead.x : 0, 0, ahead.z);
  }

  dispose() { this.picture.scene.remove(this.group); this.group.traverse((one) => one.geometry?.dispose()); this.picture.camera.fov = 55; }
}

function plane(color) {
  const mesh = new THREE.Mesh(new THREE.PlaneGeometry(1200, 1200).rotateX(-Math.PI / 2), paint(color));
  mesh.receiveShadow = true;
  return mesh;
}

/** A strip of the road between two sides. */
function ribbon(track, from, to, high, color) {
  const points = [], faces = [], count = Math.floor(track.length / 2);
  for (let i = 0; i <= count; i++) {
    for (const side of [from, to]) { const { x, z } = track.place(i * 2, side); points.push(x, high, z); }
    if (i < count) faces.push(i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2);
  }
  const geometry = new THREE.BufferGeometry().setAttribute('position', new THREE.Float32BufferAttribute(points, 3)).setIndex(faces);
  geometry.computeVertexNormals();
  const mesh = new THREE.Mesh(geometry, paint(color));
  mesh.receiveShadow = true;
  return mesh;
}
