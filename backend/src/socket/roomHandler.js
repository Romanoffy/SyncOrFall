const GameState = require('../game/GameState');

// ── Simpan rooms di global agar bisa diakses gameHandler ──
if (!global.syncOrFallRooms) {
  global.syncOrFallRooms = {};
}
const rooms = global.syncOrFallRooms;

function generateRoomCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

module.exports = function roomHandler(io, socket) {

  // ── CREATE ROOM ───────────────────────────────────────────
  socket.on('create_room', (data, callback) => {
    if (typeof callback !== 'function') return;

    let code;
    let attempts = 0;
    do {
      code = generateRoomCode();
      attempts++;
    } while (rooms[code] && attempts < 100);

    if (attempts >= 100) {
      return callback({ success: false, error: 'Server penuh, coba lagi' });
    }

    rooms[code] = {
      code,
      hostId:    socket.id,
      players:   [socket.id],
      gameState: new GameState(code),
      status:    'waiting',        // waiting → ready_check → playing → finished
    };

    socket.join(code);
    rooms[code].gameState.addPlayer(socket.id);

    console.log(`[ROOM] Created: ${code} by ${socket.id}`);
    callback({ success: true, roomCode: code });
  });

  // ── JOIN ROOM ─────────────────────────────────────────────
  socket.on('join_room', (data, callback) => {
    if (typeof callback !== 'function') return;

    const roomCode = (data?.roomCode || '').toString().trim().toUpperCase();

    if (!roomCode) {
      return callback({ success: false, error: 'Kode room tidak boleh kosong' });
    }

    const room = rooms[roomCode];

    if (!room) {
      return callback({ success: false, error: 'Room tidak ditemukan' });
    }
    if (room.players.length >= 2) {
      return callback({ success: false, error: 'Room sudah penuh (2/2)' });
    }
    if (room.status !== 'waiting') {
      return callback({ success: false, error: 'Game sudah berjalan' });
    }

    room.players.push(socket.id);
    socket.join(roomCode);
    room.gameState.addPlayer(socket.id);

    console.log(`[ROOM] ${socket.id} joined ${roomCode}`);
    callback({ success: true, roomCode });

    // Jika sudah 2 pemain → masuk fase ready_check (bukan langsung main)
    if (room.players.length === 2) {
      room.status = 'ready_check';

      // Beritahu semua pemain untuk tampilkan UI ready
      io.to(roomCode).emit('waiting_ready', {
        hostId:   room.hostId,
        playerIds: room.players,
      });

      console.log(`[ROOM] Room ${roomCode} now in ready_check phase`);
    } else {
      // Beritahu host bahwa partner sudah bergabung
      io.to(room.hostId).emit('partner_joined', { partnerId: socket.id });
    }
  });

  // ── PLAYER READY ──────────────────────────────────────────
  socket.on('player_ready', (data, callback) => {
    const roomCode = (data?.roomCode || '').toString().trim().toUpperCase();
    const room = rooms[roomCode];

    if (!room || room.status !== 'ready_check') {
      if (typeof callback === 'function') callback({ success: false });
      return;
    }

    room.gameState.setReady(socket.id);
    console.log(`[ROOM] ${socket.id} ready in ${roomCode}`);

    const readyList = Array.from(room.gameState.readyPlayers);
    const allReady  = room.gameState.allReady();

    // Broadcast status ready ke semua pemain di room
    io.to(roomCode).emit('ready_update', {
      readyPlayers: readyList,
      allReady,
      hostId: room.hostId,
    });

    if (typeof callback === 'function') callback({ success: true });
  });

  // ── START GAME (hanya host) ───────────────────────────────
  socket.on('start_game', (data, callback) => {
    const roomCode = (data?.roomCode || '').toString().trim().toUpperCase();
    const room = rooms[roomCode];

    if (!room) {
      if (typeof callback === 'function') callback({ success: false, error: 'Room tidak ditemukan' });
      return;
    }
    if (socket.id !== room.hostId) {
      if (typeof callback === 'function') callback({ success: false, error: 'Hanya host yang bisa memulai' });
      return;
    }
    if (!room.gameState.allReady()) {
      if (typeof callback === 'function') callback({ success: false, error: 'Belum semua pemain ready' });
      return;
    }
    if (room.status !== 'ready_check') {
      if (typeof callback === 'function') callback({ success: false, error: 'Status room tidak valid' });
      return;
    }

    room.status = 'playing';
    room.gameState.started = true;

    io.to(roomCode).emit('game_start', {
      gameState: room.gameState.serialize(),
      playerIds: room.players,
    });

    if (typeof callback === 'function') callback({ success: true });
    console.log(`[ROOM] Game started in room ${roomCode} by host ${socket.id}`);
  });

  // ── DISCONNECT ────────────────────────────────────────────
  socket.on('disconnect', () => {
    for (const code in rooms) {
      const room = rooms[code];
      const idx  = room.players.indexOf(socket.id);

      if (idx !== -1) {
        room.players.splice(idx, 1);
        room.gameState.readyPlayers.delete(socket.id);
        console.log(`[ROOM] ${socket.id} left room ${code}`);

        // Beritahu partner yang masih ada
        if (room.players.length > 0) {
          io.to(code).emit('partner_disconnected');
        }

        // Hapus room jika kosong
        if (room.players.length === 0) {
          delete rooms[code];
          console.log(`[ROOM] Room ${code} deleted (empty)`);
        } else {
          // Reset ke waiting agar bisa join ulang
          room.status = 'waiting';
        }
        break;
      }
    }
  });
};