const { contextBridge } = require("electron");

contextBridge.exposeInMainWorld(
  "qbesDesktop",
  Object.freeze({
    isElectron: true
  })
);
