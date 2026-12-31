// Keyboard and gamepad. The scripted player gives the same answers, so the rules never know who plays.
const KEYS = {
  ArrowLeft: 'left', KeyA: 'left', ArrowRight: 'right', KeyD: 'right', ArrowUp: 'up', KeyW: 'up', ArrowDown: 'down', KeyS: 'down',
  KeyE: 'use', Space: 'use', Enter: 'confirm', NumpadEnter: 'confirm', Escape: 'back', KeyP: 'back', KeyL: 'language', KeyM: 'mute',
};
const BUTTONS = ['confirm', 'back', 'use'];

export class Input {
  /** @param press called once for each key that goes down, by its name in the game. */
  constructor(press) {
    this.held = {}; this.used = false; this.pad = [];
    const down = (name) => { if (name === 'use') this.used = true; press(name); };
    this.down = down;
    addEventListener('keydown', (event) => {
      const name = KEYS[event.code];
      if (!name || event.ctrlKey || event.altKey || event.metaKey) return;
      event.preventDefault();
      if (event.repeat) return;
      this.held[name] = true;
      down(name);
    });
    addEventListener('keyup', (event) => { this.held[KEYS[event.code]] = false; });
    addEventListener('blur', () => { this.held = {}; });
  }

  /** What the player wants now. x is right and y is ahead, both from -1 to 1. "use" is true once for each press. */
  read() {
    const held = this.held, use = this.used;
    this.used = false;
    let x = (held.right ? 1 : 0) - (held.left ? 1 : 0), y = (held.up ? 1 : 0) - (held.down ? 1 : 0);
    const pad = navigator.getGamepads?.().find(Boolean);
    if (pad) {
      if (Math.hypot(pad.axes[0], pad.axes[1]) > 0.2) { x = pad.axes[0]; y = -pad.axes[1]; }
    }
    const size = Math.max(1, Math.hypot(x, y));
    return { x: x / size, y: y / size, use };
  }

  /** The buttons of the gamepad have no events, so they are looked at in every frame. */
  poll() {
    const pad = navigator.getGamepads?.().find(Boolean);
    BUTTONS.forEach((name, i) => {
      const pressed = !!pad?.buttons[i]?.pressed;
      if (pressed && !this.pad[i]) this.down(name);
      this.pad[i] = pressed;
    });
  }
}
