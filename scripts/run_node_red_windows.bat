@echo off
cd /d "%~dp0..\node-red"
npm install
npx node-red --userDir . flows_dashboard1_classic.json
