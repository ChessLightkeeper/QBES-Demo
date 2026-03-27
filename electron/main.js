const path = require("path");
const { app, BrowserWindow, shell } = require("electron");

app.commandLine.appendSwitch("autoplay-policy", "no-user-gesture-required");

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
  window.webContents.on("did-finish-load", () => {
    window.webContents.setAudioMuted(false);
  });
  window.once("ready-to-show", () => {
    window.show();
    window.focus();
    window.webContents
      .executeJavaScript("typeof startPrepMusic === 'function' && startPrepMusic();", true)
      .catch(() => {});
  });

  window.webContents.setWindowOpenHandler(({ url }) => {
    shell.openExternal(url);
    return { action: "deny" };
  });

  window.loadFile(path.join(__dirname, "..", "QBES_Battle_Prototype_v1.6.html"));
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
