/**
 * 404 – Not Found handler
 */
const notFoundHandler = (req, res, _next) => {
  res.status(404).json({
    status: 'error',
    message: `Route ${req.originalUrl} not found`,
  });
};

/**
 * Global error handler
 */
const errorHandler = (err, _req, res, _next) => {
  console.error('🔥 Error:', err);

  const statusCode = err.statusCode || 500;
  const message =
    process.env.NODE_ENV === 'production'
      ? 'Internal Server Error'
      : err.message || 'Internal Server Error';

  res.status(statusCode).json({
    status: 'error',
    message,
    ...(process.env.NODE_ENV !== 'production' && { stack: err.stack }),
  });
};

module.exports = { notFoundHandler, errorHandler };
