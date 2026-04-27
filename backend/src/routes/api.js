const express = require('express');
const router = express.Router();

router.get('/health', (req, res) => {
  res.json({ status: 'ok', game: 'Sync or Fall' });
});

// Cek apakah room tersedia
router.get('/room/:code', (req, res) => {
  const room = global.syncOrFallRooms?.[req.params.code];
  if (!room) return res.json({ exists: false });
  res.json({
    exists: true,
    playerCount: room.players.length,
    status: room.status
  });
});

module.exports = router;