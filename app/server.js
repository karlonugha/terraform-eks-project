const express = require('express');
const os = require('os');

const app = express();
const PORT = process.env.PORT || 3000;

// Health check endpoint (used by Kubernetes liveness/readiness probes)
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

// Main endpoint - shows which pod is serving the request
app.get('/', (req, res) => {
  res.json({
    message: '🚀 Hello from EKS!',
    pod: os.hostname(),          // Shows the pod name (proves load balancing)
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
    node_info: {
      platform: os.platform(),
      arch: os.arch(),
      cpus: os.cpus().length,
      memory_mb: Math.round(os.totalmem() / 1024 / 1024)
    }
  });
});

// Endpoint to simulate load (for testing HPA autoscaling)
app.get('/load', (req, res) => {
  const start = Date.now();
  // Burn CPU for ~500ms
  while (Date.now() - start < 500) {
    Math.random() * Math.random();
  }
  res.json({ message: 'Load generated', duration_ms: Date.now() - start });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
  console.log(`Pod hostname: ${os.hostname()}`);
});
