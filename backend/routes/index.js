const express = require('express');
const router = express.Router();

// Health check / welcome route
router.get('/', (req, res) => {
  res.json({
    status: 'success',
    message: 'Welcome to Sync or Fall API 🎮',
    version: '1.0.0',
    timestamp: new Date().toISOString(),
  });
});

// Mount sub-routers here as the app grows, e.g.:
// const userRouter = require('./userRoutes');
// router.use('/users', userRouter);

module.exports = router;
