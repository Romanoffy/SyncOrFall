class GameState {
  constructor(roomCode) {
    this.roomCode = roomCode;
    this.players = {};       // { socketId: { x, y, isOnButton } }
    this.buttons = {};       // { buttonId: { activatedBy: socketId | null } }
    this.platforms = {};     // { platformId: { visible: bool } }
    this.finished = [];      // socketIds yang sudah mencapai finish
    this.started = false;
    this.readyPlayers = new Set(); // socketIds yang sudah ready
  }

  addPlayer(socketId) {
    // Player 1 = kiri, Player 2 = kanan
    const isFirst = Object.keys(this.players).length === 0;
    this.players[socketId] = {
      x: isFirst ? 100 : 160,
      y: 580,
      isOnButton: null
    };
  }

  setReady(socketId) {
    this.readyPlayers.add(socketId);
  }

  isReady(socketId) {
    return this.readyPlayers.has(socketId);
  }

  allReady() {
    const playerIds = Object.keys(this.players);
    return playerIds.length === 2 && playerIds.every(id => this.readyPlayers.has(id));
  }

  updatePlayer(socketId, data) {
    if (this.players[socketId]) {
      this.players[socketId] = { ...this.players[socketId], ...data };
    }
  }

  activateButton(socketId, buttonId) {
    this.buttons[buttonId] = { activatedBy: socketId };
    this.recalculatePlatforms();
  }

  deactivateButton(buttonId) {
    this.buttons[buttonId] = { activatedBy: null };
    this.recalculatePlatforms();
  }

  recalculatePlatforms() {
    // platform_1: aktif jika button_1 diinjak siapapun
    const b1 = this.buttons['button_1']?.activatedBy;
    this.platforms['platform_1'] = { visible: !!b1 };

    // platform_sync: aktif HANYA jika button_2 DAN button_3 diinjak BERSAMAAN oleh orang BERBEDA
    const b2 = this.buttons['button_2']?.activatedBy;
    const b3 = this.buttons['button_3']?.activatedBy;
    this.platforms['platform_sync'] = { visible: !!(b2 && b3 && b2 !== b3) };

    // platform_2: aktif jika button_4 diinjak siapapun
    const b4 = this.buttons['button_4']?.activatedBy;
    this.platforms['platform_2'] = { visible: !!b4 };
  }

  playerFinished(socketId) {
    if (!this.finished.includes(socketId)) {
      this.finished.push(socketId);
    }
    // Level selesai jika kedua pemain finish
    return this.finished.length >= 2;
  }

  serialize() {
    return {
      players:      this.players,
      buttons:      this.buttons,
      platforms:    this.platforms,
      finished:     this.finished,
      readyPlayers: Array.from(this.readyPlayers),
    };
  }
}

module.exports = GameState;