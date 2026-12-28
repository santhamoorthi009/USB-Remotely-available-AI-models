@echo off
cd /d E:\llama
llama-server.exe --models-dir E:\models --models-max 1 --host 0.0.0.0 --port 8080 -ngl 99 -c 8192 --api-key YOUR-API-KEY
pause
