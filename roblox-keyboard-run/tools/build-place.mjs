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
    `<ProtectedString name="Source">${cdata(source)}</ProtectedString>`
  );
}

const workspace = item(
  "Workspace",
  "Workspace",
  "",
  `<float name="FallenPartsDestroyHeight">-80</float>
		<bool name="StreamingEnabled">false</bool>`
);

const lighting = item(
  "Lighting",
  "Lighting",
  "",
  `<float name="Brightness">1.4</float>
		<float name="ClockTime">0</float>
		<Color3 name="Ambient"><R>0.11</R><G>0.125</G><B>0.188</B></Color3>
		<Color3 name="OutdoorAmbient"><R>0.07</R><G>0.086</G><B>0.141</B></Color3>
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
