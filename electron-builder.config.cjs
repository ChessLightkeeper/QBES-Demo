const { entryHtml, executableName } = require("./electron/qbes-runtime");

module.exports = {
  appId: "com.qbes.battleprototype",
  productName: "QBES Battle Prototype",
  executableName,
  artifactName: `${executableName}.\${ext}`,
  icon: "assets/icon.ico",
  asar: true,
  files: [
    "assets/**/*",
    "electron/**/*",
    entryHtml,
    "Cyber_Clash.mp3",
    "package.json"
  ],
  directories: {
    output: "dist"
  },
  win: {
    target: [
      {
        target: "portable",
        arch: ["x64"]
      }
    ]
  }
};
