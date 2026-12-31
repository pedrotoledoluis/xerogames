/** Sounds made by the page itself, so there are no files and no licences. The browser only lets them begin after a key. */
const RECIPES = {
  pick: [[660, 0.07], [990, 0.12]], hit: [[180, 0.1], [90, 0.2]], use: [[330, 0.06], [520, 0.16]], pass: [[520, 0.08], [780, 0.1]],
  win: [[523, 0.14], [659, 0.14], [784, 0.14], [1047, 0.4]], lose: [[392, 0.2], [330, 0.2], [262, 0.45]], count: [[440, 0.12]], go: [[880, 0.35]],
};

export class Sound {
  constructor() { this.on = true; }

  start() {
    if (this.context) return;
    const context = this.context = new AudioContext();
    this.master = context.createGain();
    this.master.gain.value = this.on ? 0.5 : 0;
    this.master.connect(context.destination);
    // The background: two soft notes that never stop.
    for (const note of [98, 147]) this.tone(note, 0, 0, 0.03, 'triangle');
  }

  tone(note, wait, seconds, volume, type) {
    const { context } = this, wave = context.createOscillator(), gain = context.createGain(), begin = context.currentTime + wait;
    wave.type = type;
    wave.frequency.value = note;
    gain.gain.setValueAtTime(volume, begin);
    if (seconds) gain.gain.exponentialRampToValueAtTime(0.001, begin + seconds);
    wave.connect(gain).connect(this.master);
    wave.start(begin);
    if (seconds) wave.stop(begin + seconds);
  }

  play(name) {
    if (!this.context || !RECIPES[name]) return;
    let wait = 0;
    for (const [note, seconds] of RECIPES[name]) { this.tone(note, wait, seconds, 0.22, name === 'hit' ? 'sawtooth' : 'sine'); wait += seconds * 0.8; }
  }

  toggle() {
    this.on = !this.on;
    if (this.master) this.master.gain.value = this.on ? 0.5 : 0;
  }
}
