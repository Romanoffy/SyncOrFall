// gameHandler.js mengakses rooms dari global yang di-set oleh roomHandler
function getRoom(socketId) {
  const rooms = global.syncOrFallRooms || {};
  for (const code in rooms) {
    if (rooms[code].players.includes(socketId)) {
      return rooms[code];
    }
  }
  return null;
}

module.exports = function gameHandler(io, socket) {

  // ── PLAYER MOVE ───────────────────────────────────────────
  // Dikirim tiap ~50ms dari client, broadcast ke partner
  socket.on('player_move', (data) => {
    const room = getRoom(socket.id);
    if (!room || room.status !== 'playing') return;

    // Update state di server
    room.gameState.updatePlayer(socket.id, {
      x:       data.x,
      y:       data.y,
      facing:  data.facing,
    });

    // Kirim ke partner saja (bukan pengirim)
    socket.to(room.code).emit('partner_moved', {
      playerId:  socket.id,
      x:         data.x,
      y:         data.y,
      facing:    data.facing    || 'right',
      animState: data.animState || 'idle',
    });
  });

  // ── BUTTON PRESS ──────────────────────────────────────────
  socket.on('button_press', (data) => {
    const room = getRoom(socket.id);
    if (!room || room.status !== 'playing') return;

    const { buttonId } = data;
    room.gameState.activateButton(socket.id, buttonId);

    // Broadcast state baru ke SEMUA pemain di room (termasuk pengirim)
    io.to(room.code).emit('state_update', {
      buttons:   room.gameState.buttons,
      platforms: room.gameState.platforms,
    });

    console.log(`[GAME] Button pressed: ${buttonId} by ${socket.id} in ${room.code}`);
  });

  // ── BUTTON RELEASE ────────────────────────────────────────
  socket.on('button_release', (data) => {
    const room = getRoom(socket.id);
    if (!room || room.status !== 'playing') return;

    const { buttonId } = data;
    room.gameState.deactivateButton(buttonId);

    io.to(room.code).emit('state_update', {
      buttons:   room.gameState.buttons,
      platforms: room.gameState.platforms,
    });

    console.log(`[GAME] Button released: ${buttonId} in ${room.code}`);
  });

  // ── PLAYER FINISHED ───────────────────────────────────────
  socket.on('player_finished', () => {
    const room = getRoom(socket.id);
    if (!room) return;

    const levelComplete = room.gameState.playerFinished(socket.id);

    // Beritahu semua: siapa yang sudah sampai finish
    io.to(room.code).emit('player_at_finish', { playerId: socket.id });

    if (levelComplete) {
      room.status = 'finished';
      io.to(room.code).emit('level_complete');
      console.log(`[GAME] Level complete in room ${room.code}`);
    }
  });
};