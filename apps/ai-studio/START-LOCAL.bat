@echo off
cd /d "%~dp0"
where py >nul 2>&1
if errorlevel 1 (
  echo Python launcher not installed. Use VS Code Live Server or install Python 3.
  pause
  exit /b 1
)
py -3 -c "import http.server, threading, webbrowser; server=http.server.ThreadingHTTPServer(('127.0.0.1',8000),http.server.SimpleHTTPRequestHandler); threading.Timer(0.5,lambda:webbrowser.open('http://127.0.0.1:8000/')).start(); print('AI Studio: http://127.0.0.1:8000/ (Ctrl+C to stop)'); server.serve_forever()"
pause
