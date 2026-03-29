const pkg = require("../package.json");

function derivePublicVersion(version) {
  const parts = String(version || "").split(".");
  if (parts.length >= 2 && parts[2] === "0") {
    return `v${parts[0]}.${parts[1]}`;
  }
  return `v${String(version || "0.0.0")}`;
}

const publicVersion = pkg.qbes?.publicVersion || derivePublicVersion(pkg.version);
const entryHtml = `QBES_Battle_Prototype_${publicVersion}.html`;
const executableName = `QBES Battle Prototype ${publicVersion}`;

module.exports = {
  publicVersion,
  entryHtml,
  executableName
};
