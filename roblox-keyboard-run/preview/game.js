import * as THREE from "three";

const KEY = 4;
const GAP = 0.55;
const UNIT = KEY + GAP;
const KEY_H = 1.35;
const PRESS = 0.38;
const ROUND = 60;
const COMBO_WINDOW = 3.2;

const TARGET_POOL = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890".split("");

const ROWS = [
  [
    ["Esc", "Esc", 1.2], ["gap", 0.6],
    ["F1", "F1", 1], ["F2", "F2", 1], ["F3", "F3", 1], ["F4", "F4", 1], ["gap", 0.45],
    ["F5", "F5", 1], ["F6", "F6", 1], ["F7", "F7", 1], ["F8", "F8", 1], ["gap", 0.45],
    ["F9", "F9", 1], ["F10", "F10", 1], ["F11", "F11", 1], ["F12", "F12", 1],
  ],
  [
    ["Backquote", "`", 1], ["1", "1", 1], ["2", "2", 1], ["3", "3", 1], ["4", "4", 1],
    ["5", "5", 1], ["6", "6", 1], ["7", "7", 1], ["8", "8", 1], ["9", "9", 1],
    ["0", "0", 1], ["Minus", "-", 1], ["Equal", "=", 1], ["Backspace", "Back", 2],
  ],
  [
    ["Tab", "Tab", 1.5], ["Q", "Q", 1], ["W", "W", 1], ["E", "E", 1], ["R", "R", 1],
    ["T", "T", 1], ["Y", "Y", 1], ["U", "U", 1], ["I", "I", 1], ["O", "O", 1],
    ["P", "P", 1], ["LBracket", "[", 1], ["RBracket", "]", 1], ["Backslash", "\\", 1.5],
  ],
  [
    ["Caps", "Caps", 1.8], ["A", "A", 1], ["S", "S", 1], ["D", "D", 1], ["F", "F", 1],
    ["G", "G", 1], ["H", "H", 1], ["J", "J", 1], ["K", "K", 1], ["L", "L", 1],
    ["Semicolon", ";", 1], ["Quote", "'", 1], ["Enter", "Enter", 2.2],
  ],
  [
    ["LShift", "Shift", 2.3], ["Z", "Z", 1], ["X", "X", 1], ["C", "C", 1], ["V", "V", 1],
    ["B", "B", 1], ["N", "N", 1], ["M", "M", 1], ["Comma", ",", 1], ["Period", ".", 1],
    ["Slash", "/", 1], ["RShift", "Shift", 2.7],
  ],
  [
    ["LCtrl", "Ctrl", 1.4], ["LWin", "Win", 1.2], ["LAlt", "Alt", 1.3],
    ["Space", "Space", 6.4],
    ["RAlt", "Alt", 1.3], ["RWin", "Win", 1.2], ["Menu", "Menu", 1.2], ["RCtrl", "Ctrl", 1.4],
  ],
];

const canvas = document.getElementById("view");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.outputColorSpace = THREE.SRGBColorSpace;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x070910);
scene.fog = new THREE.Fog(0x070910, 70, 180);

const camera = new THREE.PerspectiveCamera(60, innerWidth / innerHeight, 0.1, 400);

scene.add(new THREE.HemisphereLight(0xc5d4ff, 0x1a1e2c, 1.05));
const sun = new THREE.DirectionalLight(0xf2f6ff, 1.55);
sun.position.set(30, 50, 18);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -80;
sun.shadow.camera.right = 80;
sun.shadow.camera.top = 80;
sun.shadow.camera.bottom = -80;
scene.add(sun);

const keys = [];
const keysByLabel = new Map();

function rowUnits(row) {
  return row.reduce((sum, cell) => sum + (cell[0] === "gap" ? cell[1] : cell[2]), 0);
}

function boardSize() {
  const maxUnits = Math.max(...ROWS.map(rowUnits));
  return {
    width: maxUnits * UNIT - GAP,
    depth: ROWS.length * UNIT - GAP,
  };
}

function isModifier(id) {
  return /^(Esc|Tab|Caps|Enter|Backspace|Space|Menu|F\d+|.*Shift|.*Ctrl|.*Alt|.*Win)$/.test(id);
}

function labelTexture(text, dark) {
  const c = document.createElement("canvas");
  c.width = 256;
  c.height = 256;
  const ctx = c.getContext("2d");
  ctx.clearRect(0, 0, 256, 256);
  ctx.fillStyle = dark ? "#1c1608" : "#e6ecff";
  ctx.font = `800 ${text.length > 2 ? 72 : 128}px Segoe UI, sans-serif`;
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, 128, 136);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.anisotropy = 8;
  return tex;
}

function buildKeyboard() {
  const { width, depth } = boardSize();
  const chassis = new THREE.Mesh(
    new THREE.BoxGeometry(width + 4.8, 2.2, depth + 4.8),
    new THREE.MeshStandardMaterial({ color: 0x10121a, metalness: 0.45, roughness: 0.4 })
  );
  chassis.position.y = -1.15;
  chassis.receiveShadow = true;
  scene.add(chassis);

  const glow = new THREE.Mesh(
    new THREE.BoxGeometry(width + 5.2, 0.18, depth + 5.2),
    new THREE.MeshStandardMaterial({ color: 0x58d6ff, emissive: 0x2aa8d8, emissiveIntensity: 1.4 })
  );
  glow.position.y = -2.28;
  scene.add(glow);

  const under = new THREE.PointLight(0x58d6ff, 18, 50);
  under.position.set(0, -1.2, 0);
  scene.add(under);

  const floor = new THREE.Mesh(
    new THREE.CircleGeometry(160, 48),
    new THREE.MeshStandardMaterial({ color: 0x06080e, roughness: 1 })
  );
  floor.rotation.x = -Math.PI / 2;
  floor.position.y = -28;
  scene.add(floor);

  const originZ = -depth / 2;
  ROWS.forEach((row, rowIndex) => {
    const widthUnits = rowUnits(row);
    const rowWidth = widthUnits * UNIT - GAP;
    let x = -rowWidth / 2;
    const z = originZ + rowIndex * UNIT + KEY / 2;
    for (const cell of row) {
      if (cell[0] === "gap") {
        x += cell[1] * UNIT;
        continue;
      }
      const [id, label, units] = cell;
      const w = units * UNIT - GAP;
      const color = isModifier(id) ? 0x2a3144 : 0x3a4258;
      const mesh = new THREE.Mesh(
        new THREE.BoxGeometry(w, KEY_H, KEY),
        new THREE.MeshStandardMaterial({ color, roughness: 0.55, metalness: 0.08 })
      );
      mesh.position.set(x + w / 2, KEY_H / 2, z);
      mesh.castShadow = true;
      mesh.receiveShadow = true;
      scene.add(mesh);

      const cap = new THREE.Mesh(
        new THREE.BoxGeometry(Math.max(0.4, w - 0.28), 0.12, KEY - 0.28),
        new THREE.MeshStandardMaterial({ color: isModifier(id) ? 0x3a435c : 0x4c5670, roughness: 0.42 })
      );
      cap.position.y = KEY_H / 2 + 0.02;
      mesh.add(cap);

      const decal = new THREE.Mesh(
        new THREE.PlaneGeometry(Math.min(w * 0.82, 3.1), 2.6),
        new THREE.MeshBasicMaterial({ map: labelTexture(label, false), transparent: true })
      );
      decal.rotation.x = -Math.PI / 2;
      decal.position.y = KEY_H / 2 + 0.09;
      mesh.add(decal);

      const key = {
        id,
        label,
        mesh,
        cap,
        decal,
        restY: KEY_H / 2,
        width: w,
        targetable: TARGET_POOL.includes(label),
        pressed: false,
      };
      keys.push(key);
      if (!keysByLabel.has(label)) keysByLabel.set(label, []);
      keysByLabel.get(label).push(key);
      x += units * UNIT;
    }
  });
}

function makeAvatar() {
  const group = new THREE.Group();
  const skin = new THREE.MeshStandardMaterial({ color: 0xf5cd30, roughness: 0.45 });
  const shirt = new THREE.MeshStandardMaterial({ color: 0x2f6bff, roughness: 0.5 });
  const pants = new THREE.MeshStandardMaterial({ color: 0x3aa35a, roughness: 0.55 });

  const torso = new THREE.Mesh(new THREE.BoxGeometry(2, 2, 1), shirt);
  torso.position.y = 3;
  torso.castShadow = true;
  group.add(torso);

  const head = new THREE.Mesh(new THREE.BoxGeometry(1.2, 1.2, 1.2), skin);
  head.position.y = 4.6;
  head.castShadow = true;
  group.add(head);

  const face = new THREE.Mesh(
    new THREE.PlaneGeometry(0.7, 0.28),
    new THREE.MeshBasicMaterial({ color: 0x1a1a1a })
  );
  face.position.set(0, 4.55, 0.61);
  group.add(face);

  for (const side of [-1, 1]) {
    const arm = new THREE.Mesh(new THREE.BoxGeometry(0.7, 2, 0.7), skin);
    arm.position.set(side * 1.35, 3, 0);
    arm.castShadow = true;
    group.add(arm);
    const leg = new THREE.Mesh(new THREE.BoxGeometry(0.8, 2, 0.8), pants);
    leg.position.set(side * 0.5, 1, 0);
    leg.castShadow = true;
    group.add(leg);
  }
  scene.add(group);
  return group;
}

buildKeyboard();
const avatar = makeAvatar();

const beamGeo = new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]);
const beam = new THREE.Line(beamGeo, new THREE.LineBasicMaterial({ color: 0xffd25a, transparent: true, opacity: 0.9 }));
scene.add(beam);

const targetLight = new THREE.PointLight(0xffc440, 0, 16);
scene.add(targetLight);

const state = {
  playing: false,
  score: 0,
  combo: 1,
  best: 0,
  endsAt: 0,
  target: null,
  targetAt: 0,
  standing: null,
  yaw: 0.35,
  pitch: 0.42,
  vel: new THREE.Vector3(),
  onGround: false,
  shot: null,
};

const keysDown = new Set();
const touchMove = { x: 0, y: 0 };

function spaceKey() {
  return keys.find((k) => k.id === "Space");
}

function resetAvatar() {
  const spawn = spaceKey();
  avatar.position.set(spawn.mesh.position.x, KEY_H + 0.02, spawn.mesh.position.z);
  state.vel.set(0, 0, 0);
}

function setTarget(next) {
  if (state.target) {
    const prev = state.target;
    prev.mesh.material.color.set(isModifier(prev.id) ? 0x2a3144 : 0x3a4258);
    prev.mesh.material.emissive.set(0x000000);
    prev.cap.material.color.set(isModifier(prev.id) ? 0x3a435c : 0x4c5670);
    prev.decal.material.map = labelTexture(prev.label, false);
    prev.decal.material.needsUpdate = true;
  }
  state.target = next;
  state.targetAt = performance.now() / 1000;
  if (next) {
    next.mesh.material.color.set(0xffc440);
    next.mesh.material.emissive.set(0xcc8a10);
    next.cap.material.color.set(0xffd978);
    next.decal.material.map = labelTexture(next.label, true);
    next.decal.material.needsUpdate = true;
    targetLight.position.copy(next.mesh.position).add(new THREE.Vector3(0, 2.4, 0));
    targetLight.intensity = 8;
    document.getElementById("target").textContent = next.label;
  }
}

function pickTarget() {
  const pool = keys.filter((k) => k.targetable && k !== state.target);
  return pool[Math.floor(Math.random() * pool.length)];
}

function hud() {
  const left = state.playing ? Math.max(0, Math.ceil(state.endsAt - performance.now() / 1000)) : ROUND;
  document.getElementById("stats").textContent = `Счёт ${state.score} · Комбо x${state.combo} · ${left}с`;
}

function startRound() {
  state.playing = true;
  state.score = 0;
  state.combo = 1;
  state.endsAt = performance.now() / 1000 + ROUND;
  resetAvatar();
  setTarget(pickTarget());
  document.getElementById("overlay").classList.add("hidden");
  document.getElementById("result").classList.add("hidden");
  hud();
}

function endRound() {
  state.playing = false;
  state.best = Math.max(state.best, state.score);
  setTarget(null);
  targetLight.intensity = 0;
  document.getElementById("resultText").textContent = `Счёт ${state.score}. Рекорд ${state.best}.`;
  document.getElementById("result").classList.remove("hidden");
}

function keyAt(x, z) {
  let best = null;
  for (const key of keys) {
    const dx = Math.abs(x - key.mesh.position.x);
    const dz = Math.abs(z - key.mesh.position.z);
    if (dx <= key.width / 2 + 0.05 && dz <= KEY / 2 + 0.05) {
      best = key;
      break;
    }
  }
  return best;
}

function groundHeight(x, z) {
  const key = keyAt(x, z);
  if (!key) return null;
  return key.mesh.position.y + KEY_H / 2;
}

resetAvatar();
document.getElementById("overlay").classList.remove("hidden");

addEventListener("keydown", (e) => {
  keysDown.add(e.code);
  if (e.code === "Space") e.preventDefault();
});
addEventListener("keyup", (e) => keysDown.delete(e.code));

let dragging = false;
let lastX = 0;
let lastY = 0;
canvas.addEventListener("pointerdown", (e) => {
  dragging = true;
  lastX = e.clientX;
  lastY = e.clientY;
});
addEventListener("pointerup", () => { dragging = false; });
addEventListener("pointermove", (e) => {
  if (!dragging) return;
  state.yaw -= (e.clientX - lastX) * 0.005;
  state.pitch = Math.min(1.15, Math.max(0.12, state.pitch + (e.clientY - lastY) * 0.004));
  lastX = e.clientX;
  lastY = e.clientY;
});

const stick = document.getElementById("stick");
const knob = document.getElementById("knob");
function setStick(clientX, clientY) {
  const rect = stick.getBoundingClientRect();
  const cx = rect.left + rect.width / 2;
  const cy = rect.top + rect.height / 2;
  let dx = clientX - cx;
  let dy = clientY - cy;
  const len = Math.hypot(dx, dy) || 1;
  const max = 36;
  if (len > max) {
    dx = (dx / len) * max;
    dy = (dy / len) * max;
  }
  knob.style.left = `${32 + dx}px`;
  knob.style.top = `${32 + dy}px`;
  touchMove.x = dx / max;
  touchMove.y = dy / max;
}
stick.addEventListener("pointerdown", (e) => {
  stick.setPointerCapture(e.pointerId);
  setStick(e.clientX, e.clientY);
});
stick.addEventListener("pointermove", (e) => {
  if (stick.hasPointerCapture(e.pointerId)) setStick(e.clientX, e.clientY);
});
stick.addEventListener("pointerup", () => {
  touchMove.x = 0;
  touchMove.y = 0;
  knob.style.left = "32px";
  knob.style.top = "32px";
});
document.getElementById("jump").addEventListener("pointerdown", () => keysDown.add("Space"));
document.getElementById("jump").addEventListener("pointerup", () => keysDown.delete("Space"));

const shotView = new URLSearchParams(location.search).get("view");
if (!shotView && matchMedia("(pointer: coarse)").matches && innerWidth < 980) {
  document.getElementById("touch").classList.remove("hidden");
}

document.getElementById("start").addEventListener("click", startRound);
document.getElementById("again").addEventListener("click", startRound);

const clock = new THREE.Clock();

function tick() {
  const dt = Math.min(0.033, clock.getDelta());
  const now = performance.now() / 1000;

  if (state.playing && now >= state.endsAt) endRound();

  let ix = 0;
  let iz = 0;
  if (keysDown.has("KeyA") || keysDown.has("ArrowLeft")) ix -= 1;
  if (keysDown.has("KeyD") || keysDown.has("ArrowRight")) ix += 1;
  if (keysDown.has("KeyW") || keysDown.has("ArrowUp")) iz -= 1;
  if (keysDown.has("KeyS") || keysDown.has("ArrowDown")) iz += 1;
  ix += touchMove.x;
  iz += touchMove.y;

  const moving = Math.hypot(ix, iz) > 0.08;
  if (moving) {
    const len = Math.hypot(ix, iz);
    ix /= len;
    iz /= len;
    const sin = Math.sin(state.yaw);
    const cos = Math.cos(state.yaw);
    const wx = ix * cos + iz * sin;
    const wz = -ix * sin + iz * cos;
    state.vel.x = wx * 18;
    state.vel.z = wz * 18;
    avatar.rotation.y = Math.atan2(wx, wz);
  } else {
    state.vel.x *= 0.78;
    state.vel.z *= 0.78;
  }

  if ((keysDown.has("Space") || keysDown.has("Jump")) && state.onGround) {
    state.vel.y = 16;
    state.onGround = false;
  }

  state.vel.y -= 42 * dt;
  avatar.position.x += state.vel.x * dt;
  avatar.position.z += state.vel.z * dt;
  avatar.position.y += state.vel.y * dt;

  const ground = groundHeight(avatar.position.x, avatar.position.z);
  if (ground != null && avatar.position.y <= ground && state.vel.y <= 0) {
    avatar.position.y = ground;
    state.vel.y = 0;
    state.onGround = true;
  } else {
    state.onGround = false;
  }

  if (avatar.position.y < -12) {
    state.combo = 1;
    resetAvatar();
  }

  const standing = state.onGround ? keyAt(avatar.position.x, avatar.position.z) : null;
  for (const key of keys) {
    const want = standing === key;
    const goal = want ? key.restY - PRESS : key.restY;
    key.mesh.position.y += (goal - key.mesh.position.y) * Math.min(1, dt * 16);
  }

  if (state.playing && standing && state.target && standing === state.target && state.standing !== standing) {
    const elapsed = now - state.targetAt;
    state.combo = elapsed <= COMBO_WINDOW ? Math.min(8, state.combo + 1) : 1;
    state.score += 10 * state.combo;
    state.best = Math.max(state.best, state.score);
    setTarget(pickTarget());
  }
  state.standing = standing;

  if (state.target) {
    const pulse = 0.55 + Math.sin(now * 6) * 0.2;
    state.target.mesh.material.emissiveIntensity = pulse;
    const positions = beam.geometry.attributes.position;
    positions.setXYZ(0, avatar.position.x, avatar.position.y + 3.2, avatar.position.z);
    positions.setXYZ(1, state.target.mesh.position.x, state.target.mesh.position.y + 2.4, state.target.mesh.position.z);
    positions.needsUpdate = true;
    beam.visible = true;
  } else {
    beam.visible = false;
  }

  if (state.shot === "overview") {
    camera.position.set(6, 34, 40);
    camera.lookAt(0, 0, 1);
  } else if (state.shot === "play") {
    camera.position.set(avatar.position.x + 7, avatar.position.y + 9, avatar.position.z + 13);
    camera.lookAt(state.target ? state.target.mesh.position.x : avatar.position.x, 2.2, state.target ? state.target.mesh.position.z : avatar.position.z);
  } else {
    const camDist = 16;
    const cx = avatar.position.x + Math.sin(state.yaw) * Math.cos(state.pitch) * camDist;
    const cy = avatar.position.y + 4 + Math.sin(state.pitch) * camDist;
    const cz = avatar.position.z + Math.cos(state.yaw) * Math.cos(state.pitch) * camDist;
    camera.position.lerp(new THREE.Vector3(cx, cy, cz), 1 - Math.pow(0.001, dt));
    camera.lookAt(avatar.position.x, avatar.position.y + 2.4, avatar.position.z);
  }

  hud();
  renderer.render(scene, camera);
  requestAnimationFrame(tick);
}

addEventListener("resize", () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});

const shot = new URLSearchParams(location.search).get("view");
if (shot === "overview") {
  state.shot = "overview";
  document.getElementById("overlay").classList.add("hidden");
  setTarget(keys.find((k) => k.label === "R") || pickTarget());
} else if (shot === "play") {
  state.shot = "play";
  startRound();
}

requestAnimationFrame(tick);
