// Packs the Lua sources into SpeedKeyboardEscape.rbxlx, a place Roblox Studio can open.

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const src = path.join(root, "src");

let nextRef = 1;
function referent() {
  return `RBX${nextRef++}`;
}

function read(rel) {
  return fs.readFileSync(path.join(src, rel), "utf8").replace(/\r\n/g, "\n");
}

function cdata(text) {
  return `<![CDATA[${text.replaceAll("]]>", "]]]]><![CDATA[>")}]]>`;
}

function item(className, name, children = "", extraProps = "") {
  const ref = referent();
  return `<Item class="${className}" referent="${ref}">
	<Properties>
		<string name="Name">${name}</string>
		${extraProps}
	</Properties>
	${children}
</Item>`;
}

function scriptItem(className, name, source) {
  return item(
    className,
    name,
    "",
    `<ProtectedString name="Source">${cdata(source)}</ProtectedString>
		<bool name="Disabled">false</bool>`
  );
}

function rgb(r, g, b) {
  return { r: r / 255, g: g / 255, b: b / 255 };
}

function colorXml(color) {
  return `<Color3 name="Color"><R>${color.r}</R><G>${color.g}</G><B>${color.b}</B></Color3>`;
}

function cf(x, y, z, rot) {
  const r = rot || [1, 0, 0, 0, 1, 0, 0, 0, 1];
  return `<CoordinateFrame name="CFrame"><X>${x}</X><Y>${y}</Y><Z>${z}</Z><R00>${r[0]}</R00><R01>${r[1]}</R01><R02>${r[2]}</R02><R10>${r[3]}</R10><R11>${r[4]}</R11><R12>${r[5]}</R12><R20>${r[6]}</R20><R21>${r[7]}</R21><R22>${r[8]}</R22></CoordinateFrame>`;
}

function valueItem(className, name, value) {
  const tag = className === "BoolValue" ? "bool" : className === "StringValue" ? "string" : "float";
  const body = className === "BoolValue" ? (value ? "true" : "false") : value;
  return item(className, name, "", `<${tag} name="Value">${body}</${tag}>`);
}

function tagsXml(tags = {}) {
  return Object.entries(tags)
    .map(([name, value]) => {
      if (typeof value === "boolean") return valueItem("BoolValue", name, value);
      if (typeof value === "string") return valueItem("StringValue", name, value);
      return valueItem("NumberValue", name, value);
    })
    .join("\n");
}

const MATERIALS = { SmoothPlastic: 272, Neon: 288, Glass: 1568 };
const SHAPES = { Block: 1, Ball: 0, Cylinder: 2 };

function partItem(props) {
  const children = [tagsXml(props.tags), props.children || ""].filter(Boolean).join("\n");
  return item(
    props.className || "Part",
    props.name,
    children,
    `${colorXml(props.color)}
		<Vector3 name="size"><X>${props.size[0]}</X><Y>${props.size[1]}</Y><Z>${props.size[2]}</Z></Vector3>
		${cf(props.pos[0], props.pos[1], props.pos[2], props.rot)}
		<bool name="Anchored">${props.anchored === false ? "false" : "true"}</bool>
		<bool name="CanCollide">${props.canCollide === false ? "false" : "true"}</bool>
		<bool name="CanQuery">${props.canQuery === false ? "false" : "true"}</bool>
		<float name="Transparency">${props.transparency || 0}</float>
		<float name="Reflectance">${props.reflectance || 0}</float>
		<token name="Material">${MATERIALS[props.material || "SmoothPlastic"]}</token>
		<token name="shape">${SHAPES[props.shape || "Block"]}</token>
		<token name="TopSurface">0</token>
		<token name="BottomSurface">0</token>`
  );
}

function billboard(text) {
  const label = item(
    "TextLabel",
    "TextLabel",
    [
      item("UICorner", "UICorner", "", `<UDim name="CornerRadius"><S>0</S><O>12</O></UDim>`),
      item("UIStroke", "UIStroke", "", `<Color3 name="Color"><R>1</R><G>0.768</G><B>0.361</B></Color3><float name="Thickness">2</float><token name="ApplyStrokeMode">1</token>`),
    ].join("\n"),
    `<bool name="TextScaled">true</bool>
		<string name="Text">${text}</string>
		<float name="BackgroundTransparency">0.08</float>
		<Color3 name="BackgroundColor3"><R>0.243</R><G>0.125</G><B>0.086</B></Color3>
		<Color3 name="TextColor3"><R>1</R><G>0.925</G><B>0.745</B></Color3>
		<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2>
		<token name="Font">18</token>`
  );
  return item(
    "BillboardGui",
    "Sign",
    label,
    `<bool name="AlwaysOnTop">false</bool>
		<float name="MaxDistance">55</float>
		<float name="LightInfluence">0</float>
		<Vector3 name="StudsOffset"><X>0</X><Y>4.2</Y><Z>0</Z></Vector3>
		<UDim2 name="Size"><XS>0</XS><XO>220</XO><YS>0</YS><YO>44</YO></UDim2>`
  );
}

function keyLabel(text, color) {
  const label = item(
    "TextLabel",
    "TextLabel",
    "",
    `<bool name="TextScaled">true</bool>
		<string name="Text">${text}</string>
		<float name="BackgroundTransparency">1</float>
		<Color3 name="TextColor3"><R>${color.r}</R><G>${color.g}</G><B>${color.b}</B></Color3>
		<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2>
		<token name="Font">18</token>`
  );
  return item(
    "SurfaceGui",
    "LabelGui",
    label,
    `<token name="Face">1</token>
		<token name="SizingMode">1</token>
		<float name="PixelsPerStud">28</float>
		<float name="LightInfluence">0</float>`
  );
}

const KEY = 3.6;
const GAP = 0.38;
const UNIT = KEY + GAP;
const KEY_H = 1.55;
const ROWS = [
  ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
  ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
  ["Z", "X", "C", "V", "B", "N", "M"],
];
const THEMES = {
  choco: { base: rgb(92, 52, 28), top: rgb(138, 82, 46), text: rgb(48, 26, 14) },
  candy: { base: rgb(232, 112, 158), top: rgb(255, 176, 206), text: rgb(92, 36, 64) },
  cream: { base: rgb(214, 196, 176), top: rgb(255, 246, 236), text: rgb(42, 32, 28) },
};
const STAGES = [
  { name: "Stage 1", wins: 1, rows: 14, width: 8, gapEvery: 0, theme: "choco", recommend: 0 },
  { name: "Stage 2", wins: 3, rows: 16, width: 8, gapEvery: 7, theme: "candy", recommend: 40 },
  { name: "Stage 3", wins: 10, rows: 16, width: 7, gapEvery: 5, theme: "choco", moving: true, recommend: 90 },
  { name: "Stage 4", wins: 20, rows: 15, width: 6, gapEvery: 4, theme: "candy", recommend: 150 },
  { name: "Stage 5", wins: 50, rows: 18, width: 7, gapEvery: 4, theme: "cream", recommend: 220 },
];

function labelAt(row, col) {
  const line = ROWS[row % ROWS.length];
  return line[col % line.length];
}

function makeKey(x, y, z, stage, themeName, label) {
  const theme = THEMES[themeName];
  const keyRef = `RBXKEY${nextRef}`;
  const cap = partItem({
    name: "Cap",
    color: theme.top,
    size: [KEY - 0.35, 0.28, KEY - 0.35],
    pos: [x, y + KEY_H / 2 + 0.08, z],
    canCollide: false,
    canQuery: false,
    children: keyLabel(label, theme.text),
  });
  return item(
    "Part",
    "Key",
    `${tagsXml({ SpeedKey: true, Stage: stage, RestY: y })}\n${cap}`,
    `${colorXml(theme.base)}
		<Vector3 name="size"><X>${KEY + 0.28}</X><Y>${KEY_H}</Y><Z>${KEY + 0.28}</Z></Vector3>
		${cf(x, y, z)}
		<bool name="Anchored">true</bool>
		<bool name="CanCollide">true</bool>
		<token name="Material">272</token>
		<token name="shape">1</token>
		<token name="TopSurface">0</token>
		<token name="BottomSurface">0</token>`
  );
}

function treadmill(x, z, title, color, tags) {
  return partItem({
    name: "Treadmill",
    color: color || rgb(78, 42, 24),
    size: [7, 1.1, 12],
    pos: [x, 0.4, z],
    tags: { Treadmill: true, Mult: 1, ...tags },
    children: `${partItem({
      name: "Belt",
      color: rgb(48, 26, 16),
      size: [5.6, 0.18, 10.2],
      pos: [x, 1.02, z],
      canCollide: false,
      canQuery: false,
    })}\n${billboard(title)}`,
  });
}

function buildWorldXml() {
  const keys = [];
  const pads = [];
  const checks = [];
  const decor = [];
  const worldKids = [];

  worldKids.push(partItem({
    name: "ChocolateRiver",
    color: rgb(72, 38, 22),
    material: "Glass",
    size: [90, 1.2, 520],
    pos: [0, -2.4, 180],
    canCollide: false,
    transparency: 0.08,
    reflectance: 0.18,
  }));

  const lobbyRows = 7;
  const lobbyCols = 10;
  const lobbyOriginX = (-(lobbyCols - 1) * UNIT) / 2;
  const lobbyOriginZ = (-(lobbyRows - 1) * UNIT) / 2;
  for (let row = 0; row < lobbyRows; row++) {
    for (let col = 0; col < lobbyCols; col++) {
      keys.push(makeKey(lobbyOriginX + col * UNIT, KEY_H / 2, lobbyOriginZ + row * UNIT, 0, col < lobbyCols / 2 ? "choco" : "candy", labelAt(row, col)));
    }
  }

  worldKids.push(partItem({
    name: "HubFloor",
    color: rgb(255, 168, 196),
    size: [lobbyCols * UNIT + 18, 1.4, lobbyRows * UNIT + 16],
    pos: [0, -0.9, -2],
  }));

  for (const spec of [
    { pos: [0, 8, -lobbyRows * UNIT / 2 - 10], size: [70, 16, 2] },
    { pos: [-36, 8, -2], size: [2, 16, 48] },
    { pos: [36, 8, -2], size: [2, 16, 48] },
  ]) {
    decor.push(partItem({ name: "CandyWall", color: rgb(255, 150, 188), size: spec.size, pos: spec.pos }));
  }

  const sprinkleColors = [rgb(255, 90, 110), rgb(90, 200, 120), rgb(80, 150, 255), rgb(255, 210, 70), rgb(180, 100, 255)];
  for (let i = 1; i <= 28; i++) {
    const angle = (((i * 37) % 180) * Math.PI) / 180;
    const c = Math.cos(angle);
    const s = Math.sin(angle);
    decor.push(partItem({
      name: "Sprinkle",
      color: sprinkleColors[i % sprinkleColors.length],
      size: [0.7, 0.28, 1.4],
      pos: [-28 + ((i * 7) % 56), 4 + (i % 5) * 2.2, -lobbyRows * UNIT / 2 - 8.8],
      rot: [c, -s, 0, s, c, 0, 0, 0, 1],
      canCollide: false,
    }));
  }

  for (const x of [-22, 22]) {
    decor.push(partItem({ name: "CandyCane", color: rgb(255, 248, 248), size: [0.7, 10, 0.7], pos: [x, 4, -16] }));
  }
  decor.push(partItem({ name: "Candy", color: rgb(255, 120, 170), shape: "Ball", size: [3.2, 3.2, 3.2], pos: [-26, 8.2, 8] }));
  decor.push(partItem({ name: "Stick", color: rgb(255, 244, 230), size: [0.35, 8, 0.35], pos: [-26, 3, 8] }));
  decor.push(partItem({ name: "Candy", color: rgb(120, 210, 255), shape: "Ball", size: [3.2, 3.2, 3.2], pos: [26, 8.2, 8] }));
  decor.push(partItem({ name: "Stick", color: rgb(255, 244, 230), size: [0.35, 8, 0.35], pos: [26, 3, 8] }));

  worldKids.push(item("SpawnLocation", "Spawn", "", `<bool name="Anchored">true</bool><int name="Duration">0</int><bool name="Neutral">true</bool><float name="Transparency">1</float><bool name="CanCollide">false</bool><Vector3 name="size"><X>6</X><Y>1</Y><Z>6</Z></Vector3>${cf(UNIT / 2, KEY_H + 3, -4)}`));
  checks.push(partItem({
    name: "Checkpoint0",
    color: rgb(255, 255, 255),
    size: [4, 1, 4],
    pos: [UNIT / 2, KEY_H + 3, -4],
    canCollide: false,
    canQuery: false,
    transparency: 1,
    tags: { Stage: 0 },
  }));

  worldKids.push(treadmill(-24, 2, "Chocolate Treadmill  x1"));
  worldKids.push(treadmill(24, 2, "Candy Treadmill  x1"));
  worldKids.push(treadmill(-24, 16, "Diamond Treadmill  x9", rgb(120, 210, 255), { Mult: 9, Pass: "diamond" }));
  worldKids.push(treadmill(24, 16, "Admin Treadmill  x100", rgb(255, 214, 72), { Mult: 100, Pass: "admin" }));
  worldKids.push(partItem({
    name: "DonateStand",
    color: rgb(255, 196, 72),
    material: "Neon",
    size: [8, 1.2, 8],
    pos: [0, 0.7, -16],
    tags: { DonateStand: true },
    children: billboard("DONATE  ·  SHOP"),
  }));
  decor.push(partItem({ name: "DonateSign", color: rgb(62, 32, 22), size: [10, 6, 0.5], pos: [0, 5, -20] }));
  decor.push(partItem({
    name: "WinsBoard",
    color: rgb(62, 32, 22),
    size: [12, 8, 0.6],
    pos: [-16, 6, -lobbyRows * UNIT / 2 - 8.4],
    children: billboard("TOP WINS"),
  }));

  let cursorZ = (lobbyRows * UNIT) / 2 + 12;
  STAGES.forEach((stage, index) => {
    const stageNo = index + 1;
    const startZ = cursorZ;
    const originX = (-(stage.width - 1) * UNIT) / 2;
    checks.push(partItem({
      name: "Checkpoint" + stageNo,
      color: rgb(255, 255, 255),
      size: [4, 1, 4],
      pos: [UNIT / 2, KEY_H + 3, startZ],
      canCollide: false,
      canQuery: false,
      transparency: 1,
      tags: { Stage: stageNo },
    }));
    worldKids.push(partItem({
      name: "Gate" + stageNo,
      color: rgb(255, 214, 72),
      material: "Neon",
      size: [stage.width * UNIT + 2, 0.4, 1.2],
      pos: [0, 0.3, startZ - 2.4],
      canCollide: false,
      children: billboard(`${stage.name}   Speed ${stage.recommend}   +${stage.wins} Wins`),
    }));

    for (let row = 0; row < stage.rows; row++) {
      const gap = stage.gapEvery > 0 && row > 1 && row < stage.rows - 1 && row % stage.gapEvery === 0;
      if (gap) continue;
      for (let col = 0; col < stage.width; col++) {
        const y = KEY_H / 2 + (stage.moving && row % 4 === 2 ? 1.6 : 0);
        keys.push(makeKey(originX + col * UNIT, y, startZ + row * UNIT, stageNo, stage.theme, labelAt(row, col)));
      }
    }

    const wallColor = stage.theme === "candy" ? rgb(255, 150, 188) : rgb(112, 64, 38);
    const midZ = startZ + (stage.rows * UNIT) / 2;
    for (const x of [-(stage.width * UNIT) / 2 - 6, (stage.width * UNIT) / 2 + 6]) {
      decor.push(partItem({ name: "StageWall", color: wallColor, size: [2, 12, stage.rows * UNIT + 4], pos: [x, 4, midZ] }));
    }

    const endZ = startZ + stage.rows * UNIT + 5;
    pads.push(partItem({
      name: "Safe" + stageNo,
      color: rgb(255, 236, 214),
      size: [stage.width * UNIT + 8, 1.5, 14],
      pos: [0, 0.75, endZ],
      tags: { Safe: true, Stage: stageNo },
    }));
    pads.push(partItem({
      name: "WinPad" + stageNo,
      color: rgb(255, 214, 48),
      material: "Neon",
      shape: "Cylinder",
      size: [1.1, 7.2, 7.2],
      pos: [0, 1.7, endZ],
      rot: [0, -1, 0, 1, 0, 0, 0, 0, 1],
      tags: { WinPad: true, Stage: stageNo, Wins: stage.wins },
      children: billboard(`+${stage.wins} Wins`),
    }));
    worldKids.push(treadmill(-(stage.width * UNIT) / 2 - 12, endZ, "Safe Zone Treadmill"));
    cursorZ = endZ + 12;
  });

  return item(
    "Folder",
    "KeyboardWorld",
    [
      item("Folder", "Keys", keys.join("\n")),
      item("Folder", "Pads", pads.join("\n")),
      item("Folder", "Checkpoints", checks.join("\n")),
      item("Folder", "Decor", decor.join("\n")),
      worldKids.join("\n"),
    ].join("\n")
  );
}

const workspace = item(
  "Workspace",
  "Workspace",
  buildWorldXml(),
  `<float name="FallenPartsDestroyHeight">-40</float>
		<bool name="StreamingEnabled">false</bool>`
);

const lighting = item(
  "Lighting",
  "Lighting",
  [
    item("Atmosphere", "Atmosphere", "", `<float name="Density">0.22</float><Color3 name="Color"><R>1</R><G>0.839</G><B>0.886</B></Color3><Color3 name="Decay"><R>0.706</R><G>0.431</G><B>0.353</B></Color3><float name="Haze">0.8</float>`),
    item("BloomEffect", "Bloom", "", `<float name="Intensity">0.35</float><float name="Size">18</float><float name="Threshold">1</float>`),
  ].join("\n"),
  `<float name="Brightness">2.6</float>
		<float name="ClockTime">13.2</float>
		<Color3 name="Ambient"><R>0.549</R><G>0.392</G><B>0.353</B></Color3>
		<Color3 name="OutdoorAmbient"><R>0.667</R><G>0.510</G><B>0.471</B></Color3>
		<bool name="GlobalShadows">true</bool>`
);

const replicated = item(
  "ReplicatedStorage",
  "ReplicatedStorage",
  scriptItem("ModuleScript", "Config", read("ReplicatedStorage/Config.lua"))
);

const serverScripts = item(
  "ServerScriptService",
  "ServerScriptService",
  [
    scriptItem("Script", "BuildMap", read("ServerScriptService/BuildMap.server.lua")),
    scriptItem("Script", "Game", read("ServerScriptService/Game.server.lua")),
  ].join("\n")
);

const starterPlayer = item(
  "StarterPlayer",
  "StarterPlayer",
  item(
    "StarterPlayerScripts",
    "StarterPlayerScripts",
    scriptItem("LocalScript", "Client", read("StarterPlayer/StarterPlayerScripts/Client.client.lua"))
  ),
  `<bool name="CharacterUseJumpPower">true</bool>
		<float name="CharacterWalkSpeed">22</float>
		<float name="CharacterJumpPower">52</float>`
);

const starterGui = item("StarterGui", "StarterGui");
const players = item("Players", "Players", "", `<int name="MaxPlayers">12</int>`);
const sound = item("SoundService", "SoundService");

const xml = `<?xml version="1.0" encoding="utf-8"?>
<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
	<Meta name="ExplicitAutoJoints">true</Meta>
	<External>null</External>
	<External>nil</External>
	${workspace}
	${lighting}
	${replicated}
	${serverScripts}
	${starterPlayer}
	${starterGui}
	${players}
	${sound}
</roblox>
`;

const out = path.join(root, "SpeedKeyboardEscape.rbxlx");
fs.writeFileSync(out, xml, "utf8");
console.log(`Wrote ${out} (${xml.length} bytes)`);
