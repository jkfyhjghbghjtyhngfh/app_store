#!/bin/bash
# ==========================================================
# Self-contained Node signaling server setup for iPad (a-Shell)
# Just save this file as "server.sh" and run:  bash server.sh
# ==========================================================

set -e

echo "🧩 Setting up local signaling server..."

# Create a working folder
mkdir -p ~/signaling-server
cd ~/signaling-server

# Check for Node.js (a-Shell has one via javascriptcore)
if ! command -v node >/dev/null 2>&1; then
    echo "⚠️ Node.js not found on this iPad environment."
    echo "👉 Install the app 'a-Shell' from the App Store (it includes a mini Node runtime)."
    exit 1
fi

# Create simple server file
cat <<'EOF' > index.js
try {
  const http = require('http');
  const WebSocket = require('ws');

  const server = http.createServer();
  const wss = new WebSocket.Server({ server });

  wss.on('connection', (ws) => {
    console.log('Client connected');
    ws.on('message', (msg) => {
      console.log('Received:', msg.toString());
      ws.send(JSON.stringify({ echo: msg.toString() }));
    });
  });

  server.listen(6767, () => console.log('✅ Server running on http://localhost:6767'));
} catch (err) {
  console.error('❌ Error:', err.message);
  console.error('If you see "Cannot find module \'ws\'", run: npm install ws');
}
EOF

# Initialize npm project if needed
if [ ! -f package.json ]; then
  echo "{}" > package.json
fi

# Install ws dependency if missing
if [ ! -d node_modules/ws ]; then
  echo "⬇️ Installing ws dependency..."
  npm install ws
fi

echo "🚀 Starting signaling server..."
node index.js
