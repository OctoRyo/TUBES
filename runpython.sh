#!/bin/bash

# Navigate to backend directory
cd "$(dirname "$0")/backend"

# Start the backend server
echo "🚀 Starting Tracko Object Tracking Backend..."
echo "Backend will run on: http://192.168.0.177:8000"
echo "Press Ctrl+C to stop"
echo ""

python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
