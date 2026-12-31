// Simple shapes for level 1, and models made in Blender for the next ones.
import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

const materials = {};
export const paint = (color, glow = 0) => (materials[`${color} ${glow}`] ??= new THREE.MeshStandardMaterial({ color, roughness: 0.75, emissive: glow ? color : 0, emissiveIntensity: glow }));

function solid(geometry, color, glow) {
  const mesh = new THREE.Mesh(geometry, paint(color, glow));
  mesh.castShadow = mesh.receiveShadow = true;
  return mesh;
}

/** All of them stand on the ground: the origin is in the middle of the base. */
export const box = (wide, high, deep, color, glow) => solid(new THREE.BoxGeometry(wide, high, deep).translate(0, high / 2, 0), color, glow);
export const ball = (radius, color, glow) => solid(new THREE.SphereGeometry(radius, 24, 16).translate(0, radius, 0), color, glow);
export const post = (radius, high, color, glow) => solid(new THREE.CylinderGeometry(radius, radius, high, 20).translate(0, high / 2, 0), color, glow);

/** A small body with eyes that look ahead (-Z), so everybody sees where it goes. */
export function figure(color, size = 1) {
  const group = new THREE.Group(), body = solid(new THREE.CapsuleGeometry(0.32, 0.5, 6, 16).translate(0, 0.57, 0), color);
  group.add(body);
  for (const side of [-1, 1]) { const eye = ball(0.07, '#ffffff'); eye.position.set(side * 0.12, 0.72, -0.28); group.add(eye); }
  group.scale.setScalar(size);
  return group;
}

/** Only one draw for many equal objects. places: [x, y, z, turn]. */
export function many(mesh, places) {
  const all = new THREE.InstancedMesh(mesh.geometry, mesh.material, places.length), dummy = new THREE.Object3D();
  places.forEach(([x, y, z, turn = 0], i) => { dummy.position.set(x, y, z); dummy.rotation.y = turn; dummy.updateMatrix(); all.setMatrixAt(i, dummy.matrix); });
  all.castShadow = all.receiveShadow = true;
  all.computeBoundingSphere();
  return all;
}

/** A .glb file goes inside the page: import bytes from '../../assets/hero.glb'; const { scene, animations } = await model(bytes). */
export const model = (bytes) => new GLTFLoader().parseAsync(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength), '');
