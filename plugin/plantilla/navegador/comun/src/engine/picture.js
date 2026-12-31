import * as THREE from 'three';

/** From the best picture to the lightest one. The game goes down by itself when the computer cannot follow. */
export const LEVELS = [
  { pixels: 2.4e6, shadow: 2048, far: 400 },
  { pixels: 1.6e6, shadow: 1024, far: 300 },
  { pixels: 0.9e6, shadow: 1024, far: 200 },
  { pixels: 0.5e6, shadow: 0, far: 140 },
];
const SLOW_FRAME = 1 / 48, PATIENCE = 90;

export class Picture {
  /** @param look colours of data.json: sky, ground light, sun. */
  constructor(canvas, look) {
    this.renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
    this.renderer.shadowMap.enabled = true;
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    this.scene = new THREE.Scene();
    this.scene.background = new THREE.Color(look.sky);
    this.scene.fog = new THREE.Fog(look.sky, 40, 400);
    this.scene.add(new THREE.HemisphereLight(look.sky, look.shade, 1.6));
    this.sun = new THREE.DirectionalLight(look.sun, 2.6);
    this.sun.castShadow = true;
    Object.assign(this.sun.shadow.camera, { left: -24, right: 24, top: 24, bottom: -24, near: 1, far: 90 });
    this.sun.shadow.normalBias = 0.04;
    this.scene.add(this.sun, this.sun.target);
    this.camera = new THREE.PerspectiveCamera(55, 1, 0.1, 500);
    this.slow = 0;
    this.setLevel(0);
    addEventListener('resize', () => this.resize());
  }

  setLevel(level) {
    this.level = level;
    const { shadow, far } = LEVELS[level];
    this.sun.castShadow = shadow > 0;
    if (shadow) { this.sun.shadow.mapSize.set(shadow, shadow); this.sun.shadow.map?.dispose(); this.sun.shadow.map = null; }
    this.scene.fog.near = far * 0.35;
    this.scene.fog.far = far;
    this.resize();
  }

  resize() {
    const wide = Math.max(2, innerWidth), high = Math.max(2, innerHeight);
    this.renderer.setPixelRatio(Math.min(devicePixelRatio || 1, Math.sqrt(LEVELS[this.level].pixels / (wide * high))));
    this.renderer.setSize(wide, high, false);
    this.camera.aspect = wide / high;
    this.camera.updateProjectionMatrix();
  }

  /** One slow frame means nothing. Many of them, one step down. */
  watch(seconds) {
    this.slow = Math.max(0, this.slow + (seconds > SLOW_FRAME ? 1 : -1));
    if (this.slow < PATIENCE || this.level === LEVELS.length - 1) return;
    this.slow = 0;
    this.setLevel(this.level + 1);
  }

  /** @param target what the camera looks at: the shadows are drawn around it. */
  draw(target) {
    this.sun.target.position.copy(target);
    this.sun.position.copy(target).add(new THREE.Vector3(-18, 34, 14));
    this.renderer.render(this.scene, this.camera);
  }
}
