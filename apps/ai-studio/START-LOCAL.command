#!/bin/bash
cd "$(dirname "$0")" || exit 1
if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is not installed. Use VS Code Live Server or another local static server."
  exit 1
fi
python3 -c 'import http.server, threading, webbrowser; server=http.server.ThreadingHTTPServer(("127.0.0.1",8000),http.server.SimpleHTTPRequestHandler); threading.Timer(0.5,lambda:webbrowser.open("http://127.0.0.1:8000/")).start(); print("AI Studio: http://127.0.0.1:8000/ (Ctrl+C to stop)"); server.serve_forever()'
