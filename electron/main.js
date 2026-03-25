const path = require("path");
const { app, BrowserWindow, shell } = require("electron");

const WINDOW_OPTIONS = {
  width: 1280,
  height: 840,
  minWidth: 960,
  minHeight: 640,
  backgroundColor: "#000000",
  autoHideMenuBar: true,
  show: false,
  webPreferences: {
    preload: path.join(__dirname, "preload.js"),
    contextIsolation: true,
    sandbox: true,
    nodeIntegration: false,
    spellcheck: false
  }
};

function createWindow() {
  const window = new BrowserWindow(WINDOW_OPTIONS);

  window.removeMenu();
  window.once("ready-to-show", () => {
    window.show();
  });

  window.webContents.setWindowOpenHandler(({ url }) => {
    shell.openExternal(url);
    return { action: "deny" };
  });

  window.loadFile(path.join(__dirname, "..", "QBES_Battle_Prototype_v1.3.html"));
}

app.whenReady().then(() => {
  createWindow();

  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) {
      createWindow();
    }
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") {
    app.quit();
  }
});
