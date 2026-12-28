import * as THREE from "three";

const KEY = 4;
const GAP = 0.45;
const UNIT = KEY + GAP;
const KEY_H = 1.2;
const LABELS = "QWERTYUIOPASDFGHJKLZXCVBNM".split("");
const PALETTE = [0xff7aa2, 0xffc454, 0x7ed6ff, 0x9ce896, 0xc49cff, 0xff9c70];

const STAGES = [
  { name: "Stage 1", wins: 1, rows: 16, width: 5, gapEvery: 0, recommend: 0 },
  { name: "Stage 2", wins: 3, rows: 18, width: 5, gapEvery: 6, recommend: 40 },
  { name: "Stage 3", wins: 10, rows: 20, width: 4, gapEvery: 5, moving: true, recommend: 90 },
  { name: "Stage 4", wins: 20, rows: 18, width: 3, gapEvery: 4, recommend: 150 },
  { name: "Stage 5", wins: 50, rows: 22, width: 4, gapEvery: 3, recommend: 220 },
];

const canvas = document.getElementById("view");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.outputColorSpace = THREE.SRGBColorSpace;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x6a3d78);
scene.fog = new THREE.Fog(0x6a3d78, 80, 220);

const camera = new THREE.PerspectiveCamera(60, innerWidth / innerHeight, 0.1, 500);
scene.add(new THREE.HemisphereLight(0xffe6f4, 0x4a2858, 1.05));
const sun = new THREE.DirectionalLight(0xfff4e8, 1.35);
sun.position.set(24, 48, 16);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -60;
sun.shadow.camera.right = 60;
sun.shadow.camera.top = 60;
sun.shadow.camera.bottom = -60;
scene.add(sun);

const keys = [];
const pads = [];
const stageStarts = [0];
let keyIndex = 0;
let treadmill;
let worldEndZ = 40;

function labelTexture(text, dark = true) {
  const c = document.createElement("canvas");
  c.width = 256;
  c.height = 256;
  const ctx = c.getContext("2d");
  ctx.fillStyle = dark ? "#2a1830" : "#4a2a08";
  ctx.font = "800 120px Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, 128, 136);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function makeKey(x, y, z, stage) {
  const label = LABELS[keyIndex % LABELS.length];
  const color = PALETTE[keyIndex % PALETTE.length];
  keyIndex += 1;
  const mesh = new THREE.Mesh(
    new THREE.BoxGeometry(KEY, KEY_H, KEY),
    new THREE.MeshStandardMaterial({ color, roughness: 0.42 })
  );
  mesh.position.set(x, y, z);
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  scene.add(mesh);

  const decal = new THREE.Mesh(
    new THREE.PlaneGeometry(2.5, 2.5),
    new THREE.MeshBasicMaterial({ map: labelTexture(label), transparent: true })
  );
  decal.rotation.x = -Math.PI / 2;
  decal.position.y = KEY_H / 2 + 0.03;
  mesh.add(decal);

  const key = { mesh, stage, label, top: y + KEY_H / 2 };
  keys.push(key);
  return key;
}

function makeSign(text, x, y, z) {
  const c = document.createElement("canvas");
  c.width = 512;
  c.height = 128;
  const ctx = c.getContext("2d");
  ctx.fillStyle = "#1c1024";
  ctx.fillRect(0, 0, 512, 128);
  ctx.fillStyle = "#ffe7a0";
  ctx.font = "700 36px Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, 256, 68);
  const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(c), transparent: true }));
  sprite.scale.set(14, 3.4, 1);
  sprite.position.set(x, y, z);
  scene.add(sprite);
}

function buildWorld() {
  const lobbyRows = 8;
  const lobbyCols = 12;
  const originX = -(lobbyCols - 1) * UNIT / 2;
  const originZ = -(lobbyRows - 1) * UNIT / 2;
  for (let row = 0; row < lobbyRows; row++) {
    for (let col = 0; col < lobbyCols; col++) {
      makeKey(originX + col * UNIT, KEY_H / 2, originZ + row * UNIT, 0);
    }
  }

  const base = new THREE.Mesh(
    new THREE.BoxGeometry(lobbyCols * UNIT + 8, 2, lobbyRows * UNIT + 8),
    new THREE.MeshStandardMaterial({ color: 0x5c304e, roughness: 0.7 })
  );
  base.position.set(0, -1.1, 0);
  base.receiveShadow = true;
  scene.add(base);

  treadmill = new THREE.Mesh(
    new THREE.BoxGeometry(8, 1, 14),
    new THREE.MeshStandardMaterial({ color: 0x2c2c34, roughness: 0.5, metalness: 0.3 })
  );
  treadmill.position.set(-(lobbyCols * UNIT) / 2 - 10, 0.6, 0);
  treadmill.receiveShadow = true;
  scene.add(treadmill);
  makeSign("Беговая дорожка", treadmill.position.x, 6, 0);

  let cursorZ = (lobbyRows * UNIT) / 2 + 10;
  STAGES.forEach((stage, index) => {
    const stageNo = index + 1;
    const startZ = cursorZ;
    stageStarts[stageNo] = startZ;
    const origin = -(stage.width - 1) * UNIT / 2;
    makeSign(`${stage.name}  Speed ${stage.recommend}  +${stage.wins}`, 0, 7, startZ - 3);

    for (let row = 0; row < stage.rows; row++) {
      const gap = stage.gapEvery > 0 && row > 1 && row < stage.rows - 1 && row % stage.gapEvery === 0;
      if (gap) continue;
      for (let col = 0; col < stage.width; col++) {
        const y = KEY_H / 2 + (stage.moving && row % 4 === 2 ? 1.4 : 0);
        makeKey(origin + col * UNIT, y, startZ + row * UNIT, stageNo);
      }
    }

    const endZ = startZ + stage.rows * UNIT + 4;
    const safe = new THREE.Mesh(
      new THREE.BoxGeometry(stage.width * UNIT + 4, 1.4, 10),
      new THREE.MeshStandardMaterial({ color: 0x78dcaa, roughness: 0.5 })
    );
    safe.position.set(0, 0.7, endZ);
    safe.receiveShadow = true;
    scene.add(safe);

    const win = new THREE.Mesh(
      new THREE.CylinderGeometry(3.4, 3.4, 1.2, 24),
      new THREE.MeshStandardMaterial({ color: 0xffd630, emissive: 0xaa8800, emissiveIntensity: 0.45 })
    );
    win.position.set(0, 1.6, endZ);
    scene.add(win);
    makeSign(`WIN +${stage.wins}`, 0, 6.2, endZ);

    pads.push({ stage: stageNo, wins: stage.wins, x: 0, z: endZ, r: 3.6, top: 2.2, claimed: false });
    cursorZ = endZ + 10;
  });

  worldEndZ = cursorZ;
  const floor = new THREE.Mesh(
    new THREE.PlaneGeometry(280, worldEndZ + 80),
    new THREE.MeshStandardMaterial({ color: 0x3a1848, roughness: 1 })
  );
  floor.rotation.x = -Math.PI / 2;
  floor.position.set(0, -18, worldEndZ / 2);
  scene.add(floor);
}

function makeAvatar() {
  const group = new THREE.Group();
  const skin = new THREE.MeshStandardMaterial({ color: 0xf5cd30, roughness: 0.45 });
  const shirt = new THREE.MeshStandardMaterial({ color: 0xff6aa8, roughness: 0.5 });
  const pants = new THREE.MeshStandardMaterial({ color: 0x5b7cff, roughness: 0.55 });
  const torso = new THREE.Mesh(new THREE.BoxGeometry(2, 2, 1), shirt);
  torso.position.y = 3;
  torso.castShadow = true;
  group.add(torso);
  const head = new THREE.Mesh(new THREE.BoxGeometry(1.2, 1.2, 1.2), skin);
  head.position.y = 4.6;
  head.castShadow = true;
  group.add(head);
  for (const side of [-1, 1]) {
    const arm = new THREE.Mesh(new THREE.BoxGeometry(0.7, 2, 0.7), skin);
    arm.position.set(side * 1.35, 3, 0);
    group.add(arm);
    const leg = new THREE.Mesh(new THREE.BoxGeometry(0.8, 2, 0.8), pants);
    leg.position.set(side * 0.5, 1, 0);
    group.add(leg);
  }
  scene.add(group);
  return group;
}

buildWorld();
const avatar = makeAvatar();

const state = {
  playing: false,
  speed: 0,
  wins: 0,
  stage: 0,
  attempt: 0,
  mult: 1,
  step: 1,
  rebirths: 0,
  lastKey: null,
  treadAcc: 0,
  yaw: 0.15,
  pitch: 0.38,
  vel: new THREE.Vector3(),
  onGround: false,
  shot: null,
};

const keysDown = new Set();
const touchMove = { x: 0, y: 0 };

function levelOf(speed) {
  return 1 + Math.floor(speed / 40);
}

function walkSpeed() {
  return Math.min(90, 16 + state.speed * 0.045);
}

function hud() {
  document.getElementById("speed").textContent = `Speed ${state.speed}`;
  document.getElementById("info").textContent =
    `Level ${levelOf(state.speed)} · Wins ${state.wins} · Stage ${state.stage} · x${state.mult.toFixed(1)} · шаг +${state.step}`;
  document.getElementById("rebirth").textContent = levelOf(state.speed) >= 10 ? "Rebirth готов" : "Rebirth с Lv 10";
}

function popup(text) {
  const el = document.getElementById("popup");
  el.textContent = text;
  el.classList.add("show");
  clearTimeout(popup.timer);
  popup.timer = setTimeout(() => el.classList.remove("show"), 450);
}

function addSpeed(reason) {
  const gained = Math.max(1, Math.floor(state.mult * state.step));
  state.speed += gained;
  popup(`+${gained}`);
  hud();
  return reason;
}

function resetAvatar(stage = state.attempt) {
  if (stage <= 0) {
    avatar.position.set(0, KEY_H + 0.02, 0);
  } else {
    avatar.position.set(0, KEY_H + 0.05, stageStarts[stage] || 0);
  }
  state.vel.set(0, 0, 0);
}

function keyAt(x, z) {
  for (const key of keys) {
    if (Math.abs(x - key.mesh.position.x) <= KEY / 2 + 0.08 && Math.abs(z - key.mesh.position.z) <= KEY / 2 + 0.08) {
      return key;
    }
  }
  return null;
}

function onTreadmill(x, z) {
  return Math.abs(x - treadmill.position.x) < 4 && Math.abs(z - treadmill.position.z) < 7;
}

function groundAt(x, z) {
  if (onTreadmill(x, z)) return 1.1;
  for (const pad of pads) {
    if (Math.hypot(x - pad.x, z - pad.z) < 6.5) return 1.4;
  }
  const key = keyAt(x, z);
  return key ? key.top : null;
}

function start() {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  resetAvatar(0);
  hud();
}

resetAvatar(0);
hud();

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
  let dx = clientX - (rect.left + rect.width / 2);
  let dy = clientY - (rect.top + rect.height / 2);
  const len = Math.hypot(dx, dy) || 1;
  if (len > 36) {
    dx = (dx / len) * 36;
    dy = (dy / len) * 36;
  }
  knob.style.left = `${32 + dx}px`;
  knob.style.top = `${32 + dy}px`;
  touchMove.x = dx / 36;
  touchMove.y = dy / 36;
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

document.getElementById("start").addEventListener("click", start);
document.getElementById("shop2").addEventListener("click", () => {
  if (state.wins >= 5 && state.step < 2) {
    state.wins -= 5;
    state.step = 2;
    hud();
  }
});
document.getElementById("shop3").addEventListener("click", () => {
  if (state.wins >= 15 && state.step < 3) {
    state.wins -= 15;
    state.step = 3;
    hud();
  }
});
document.getElementById("rebirth").addEventListener("click", () => {
  if (levelOf(state.speed) < 10) return;
  state.rebirths += 1;
  state.mult = 1 + state.rebirths * 0.5;
  state.speed = 0;
  state.stage = 0;
  state.attempt = 0;
  pads.forEach((p) => { p.claimed = false; });
  resetAvatar(0);
  popup(`Rebirth x${state.mult.toFixed(1)}`);
  hud();
});

const clock = new THREE.Clock();

function tick() {
  const dt = Math.min(0.033, clock.getDelta());

  if (state.playing) {
    let ix = 0;
    let iz = 0;
    if (keysDown.has("KeyA") || keysDown.has("ArrowLeft")) ix -= 1;
    if (keysDown.has("KeyD") || keysDown.has("ArrowRight")) ix += 1;
    if (keysDown.has("KeyW") || keysDown.has("ArrowUp")) iz -= 1;
    if (keysDown.has("KeyS") || keysDown.has("ArrowDown")) iz += 1;
    ix += touchMove.x;
    iz += touchMove.y;

    const pace = walkSpeed() * 0.55;
    if (Math.hypot(ix, iz) > 0.08) {
      const len = Math.hypot(ix, iz);
      ix /= len;
      iz /= len;
      const sin = Math.sin(state.yaw);
      const cos = Math.cos(state.yaw);
      const wx = ix * cos + iz * sin;
      const wz = -ix * sin + iz * cos;
      state.vel.x = wx * pace;
      state.vel.z = wz * pace;
      avatar.rotation.y = Math.atan2(wx, wz);
    } else {
      state.vel.x *= 0.78;
      state.vel.z *= 0.78;
    }

    if (keysDown.has("Space") && state.onGround) {
      state.vel.y = 15;
      state.onGround = false;
    }

    state.vel.y -= 42 * dt;
    avatar.position.x += state.vel.x * dt;
    avatar.position.z += state.vel.z * dt;
    avatar.position.y += state.vel.y * dt;

    const ground = groundAt(avatar.position.x, avatar.position.z);
    if (ground != null && avatar.position.y <= ground && state.vel.y <= 0) {
      avatar.position.y = ground;
      state.vel.y = 0;
      state.onGround = true;
    } else {
      state.onGround = false;
    }

    if (avatar.position.y < -8) resetAvatar(state.attempt);

    if (state.onGround && onTreadmill(avatar.position.x, avatar.position.z)) {
      state.treadAcc += dt;
      if (state.treadAcc >= 0.22) {
        state.treadAcc = 0;
        addSpeed("treadmill");
      }
    }

    const standing = state.onGround ? keyAt(avatar.position.x, avatar.position.z) : null;
    if (standing && standing !== state.lastKey) {
      state.lastKey = standing;
      if (standing.stage > state.stage + 1) {
        resetAvatar(state.attempt);
      } else {
        state.attempt = standing.stage;
        addSpeed("step");
      }
    }

    for (const pad of pads) {
      if (!pad.claimed && pad.stage === state.stage + 1 && Math.hypot(avatar.position.x - pad.x, avatar.position.z - pad.z) < pad.r) {
        pad.claimed = true;
        state.stage = pad.stage;
        state.attempt = pad.stage;
        state.wins += pad.wins;
        popup(`+${pad.wins} Wins`);
        hud();
      }
    }
  }

  if (state.shot === "overview") {
    camera.position.set(28, 42, -18);
    camera.lookAt(0, 0, 36);
  } else if (state.shot === "stage") {
    camera.position.set(16, 18, 48);
    camera.lookAt(0, 1, 70);
  } else if (state.shot === "treadmill") {
    camera.position.set(treadmill.position.x + 12, 10, 12);
    camera.lookAt(treadmill.position.x, 1, 0);
  } else {
    const dist = 16;
    camera.position.lerp(new THREE.Vector3(
      avatar.position.x + Math.sin(state.yaw) * Math.cos(state.pitch) * dist,
      avatar.position.y + 4 + Math.sin(state.pitch) * dist,
      avatar.position.z + Math.cos(state.yaw) * Math.cos(state.pitch) * dist
    ), 1 - Math.pow(0.001, dt));
    camera.lookAt(avatar.position.x, avatar.position.y + 2.2, avatar.position.z);
  }

  renderer.render(scene, camera);
  requestAnimationFrame(tick);
}

addEventListener("resize", () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});

if (shotView === "overview" || shotView === "stage" || shotView === "treadmill") {
  state.shot = shotView;
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  if (shotView === "stage") {
    avatar.position.set(0, KEY_H + 0.05, 52);
    state.speed = 46;
    state.attempt = 1;
  } else if (shotView === "treadmill") {
    avatar.position.set(treadmill.position.x, 1.15, 0);
    state.speed = 18;
  } else {
    state.speed = 12;
  }
  hud();
}

requestAnimationFrame(tick);
