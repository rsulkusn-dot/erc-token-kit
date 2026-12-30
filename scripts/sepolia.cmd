@echo off
rem Sepolia helper: keystore, deployment with verification, status.
rem Uses the portable Node.js and npx.cmd, so it works when PowerShell blocks .ps1 scripts.
rem Secrets are typed by the user at Hardhat prompts and are never stored in project files.
rem   scripts\sepolia.cmd list                 - names stored in the Hardhat keystore
rem   scripts\sepolia.cmd set NAME [--force]   - store (or overwrite) a value (SEPOLIA_RPC_URL, SEPOLIA_PRIVATE_KEY, ETHERSCAN_API_KEY)
rem   scripts\sepolia.cmd deploy-token         - deploy ProjectToken and verify
rem   scripts\sepolia.cmd deploy-nft           - deploy AssetCertificate and verify
rem   scripts\sepolia.cmd mint-nft [N]         - mint N certificates (default 3) to the owner account
rem   scripts\sepolia.cmd verify               - retry verification of the deployment
rem   scripts\sepolia.cmd status               - deployment status and transactions
setlocal
chcp 65001 >nul
set "PATH=%~dp0..\..\_tools_bin\node-v26.14.0-win-x64;%PATH%"
cd /d "%~dp0.."
if "%1"=="list" npx.cmd hardhat keystore list & goto :eof
rem The secret itself is never passed on the command line (it would stay in the shell history);
rem only the optional --force flag is forwarded, and the value is typed at the hidden prompt.
if "%1"=="set" if "%3"=="--force" npx.cmd hardhat keystore set %2 --force & goto :eof
if "%1"=="set" if not "%3"=="" echo Do not put the secret on the command line. Run: scripts\sepolia.cmd set %2 [--force] and paste it at the prompt. & goto :eof
if "%1"=="set" npx.cmd hardhat keystore set %2 & goto :eof
if "%1"=="deploy-token" npx.cmd hardhat ignition deploy ignition/modules/ProjectToken.ts --network sepolia --verify & goto :eof
if "%1"=="deploy-nft" npx.cmd hardhat ignition deploy ignition/modules/AssetCertificate.ts --network sepolia --verify & goto :eof
if "%1"=="mint-nft" (
  if not "%2"=="" set "MINT_COUNT=%2"
  npx.cmd hardhat run scripts/mint-nft.ts --network sepolia
  goto :eof
)
if "%1"=="verify" npx.cmd hardhat ignition verify chain-11155111 & goto :eof
if "%1"=="status" (
  npx.cmd hardhat ignition status chain-11155111
  npx.cmd hardhat ignition transactions chain-11155111
  goto :eof
)
echo Usage: scripts\sepolia.cmd list ^| set NAME ^| deploy-token ^| deploy-nft ^| mint-nft [N] ^| verify ^| status
