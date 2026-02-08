# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Hytale Mod Harness** - A development environment for creating and testing Hytale mods. This project uses the [hytale-server-docker](https://github.com/indifferentbroccoli/hytale-server-docker) as a test harness, which is cloned automatically via `init.sh` and excluded from version control.

### Directory Structure
- `mod-project/` - **Primary workspace for mod development**
- `hytale-server-docker/` - Server test harness (git-ignored, cloned by init.sh)
- `init.sh` - Setup script that clones the server and prepares the environment

## Common Commands

### Initial Setup
```bash
# Clone server harness and prepare environment
./init.sh

# Configure server settings
nano hytale-server-docker/.env
```

### Mod Development Workflow
```bash
# 1. Develop mods in mod-project/
cd mod-project/
# ... create your mod files ...

# 2. Build your mod (example for Java-based mod)
# ./gradlew build  # or your build command

# 3. Copy/link mod to server
cp your-mod.jar ../hytale-server-docker/server-files/mods/
# or create a symlink for live testing
ln -s $(pwd)/build/libs/your-mod.jar ../hytale-server-docker/server-files/mods/

# 4. Start/restart server to load mod
cd ../hytale-server-docker
docker-compose restart
```

### Server Management
```bash
# All commands run from hytale-server-docker/ directory
cd hytale-server-docker

# Start server
docker-compose up -d

# View live logs (watch for mod loading)
docker-compose logs -f

# Stop server (30s grace period)
docker-compose down

# Restart server (to reload mods)
docker-compose restart
```

### Testing & Debugging
```bash
# Send commands to running server
docker exec -u hytale hytale command.sh "/auth status"
docker exec -u hytale hytale command.sh "/eventtitle 'Testing mod'"

# Watch server logs for mod errors
tail -f hytale-server-docker/server-files/logs/*.log

# Check if mod is loaded
docker exec -u hytale hytale command.sh "/plugins list"
```

## Architecture

### Mod Development Flow
```
mod-project/ (your code) → build → .jar/.zip → server-files/mods/ → HytaleServer.jar loads mod
```

### Project Initialization (init.sh)
The root `init.sh` script:
1. Clones `indifferentbroccoli/hytale-server-docker` if not present
2. Checks for updates in existing clone
3. Creates `.env` from `.env.example` if missing
4. Creates `mod-project/` directory if not present
5. Provides next-steps guidance

### Server Test Harness (hytale-server-docker/)
The cloned server provides a complete Hytale server environment for testing mods. Key components:

**Server Initialization Chain:**
```
Docker ENTRYPOINT → init.sh → start.sh → HytaleServer.jar
```

**Mod Loading Process:**
1. Server starts and scans `server-files/mods/` directory
2. Loads `.jar` and `.zip` files via PluginManager
3. Mods are initialized during server boot
4. Errors/logs appear in `server-files/logs/` and console output

**Server Configuration:**
- `.env` - Environment variables (40+ settings)
- `server-files/config.json` - Server configuration (Version 3 schema)
- `server-files/permissions.json` - Role-based access control

Key settings for mod development:
- `ACCEPT_EARLY_PLUGINS=true` - Allow experimental/early plugins (may affect stability)
- `DISABLE_SENTRY=true` - Disable crash reporting during development
- `MAX_MEMORY=8G` - Adjust based on mod memory requirements
- `VIEW_DISTANCE=12` - Lower for faster testing iterations

### Important File Locations

**Mod Development:**
- `mod-project/` - Your mod source code and build files
- `hytale-server-docker/server-files/mods/` - Where mods are loaded from

**Testing & Debugging:**
- `hytale-server-docker/server-files/logs/` - Server logs (watch for mod errors)
- `hytale-server-docker/server-files/universe/` - World save data (test your mod's persistence)
- `hytale-server-docker/server-files/config.json` - Server configuration
- `hytale-server-docker/server-files/permissions.json` - Test permission systems

**Server Components (for reference):**
- `Server/HytaleServer.jar` - Main server executable (Java 25)
- `Assets.zip` - Game assets (3.3GB)
- `mods/Hytale_Shop/` - Example mod structure

## Mod Development Guidelines

### Mod Structure
Hytale mods are typically:
- `.jar` files (Java-based plugins)
- `.zip` files (resource packs, data mods)

The server's PluginManager loads mods on startup and handles:
- Dependency resolution
- Initialization order
- Event system integration

### Testing Your Mod
1. **Build:** Compile your mod to `.jar` or package to `.zip`
2. **Deploy:** Copy/link to `hytale-server-docker/server-files/mods/`
3. **Test:** Restart server and connect as client
4. **Debug:** Monitor logs for errors or use in-game commands
5. **Iterate:** Make changes and repeat

### Server Authentication for Testing
On first run, the server requires OAuth authentication:
1. Start server: `docker-compose up`
2. Watch logs for OAuth URL
3. Visit URL in browser and authenticate
4. Server continues and you can connect

Use `AUTH_MODE=offline` in `.env` for testing without authentication.

### Network Configuration
Hytale uses **QUIC over UDP** on port 5520:
- Local testing: Connect to `localhost:5520`
- LAN testing: Connect to `<server-ip>:5520` (open firewall UDP 5520)
- Internet: Port forward UDP 5520 on router

## Important Notes for Mod Development

### Git Workflow
- **hytale-server-docker/** is git-ignored and should never be committed
- Only commit your mod source code in `mod-project/`
- The server harness is cloned fresh via `init.sh` on new environments

### Development Environment
- Server requires Java 25 (bundled in Docker)
- Minimum: 4 cores, 4GB RAM, 10GB storage
- Recommended: 8+ cores, 8GB+ RAM for faster iteration

### Testing Performance
- Lower `VIEW_DISTANCE` (e.g., 8) for faster startup during development
- Reduce `MAX_MEMORY` if your system is constrained
- Enable `USE_AOT_CACHE=true` for faster subsequent startups
- Set `DOWNLOAD_ON_START=false` after first run to skip version checks

### Common Issues

**Mod not loading:**
- Check file is `.jar` or `.zip` format
- Verify file is in `server-files/mods/` (not a subdirectory)
- Check logs for dependency errors
- Ensure mod is compatible with current Hytale version

**Server authentication failing:**
- First run requires OAuth in browser (watch logs for URL)
- Use `AUTH_MODE=offline` for local testing
- Check `auth.enc` has proper permissions

**Build artifacts not updating:**
- Clear old builds: `rm hytale-server-docker/server-files/mods/your-mod.jar`
- Restart server completely: `docker-compose restart`
- Check file permissions match container user (PUID/PGID)

**Server won't start:**
- Verify HytaleServer.jar downloaded: `ls -lh hytale-server-docker/server-files/Server/`
- Run `./init.sh` to ensure server harness is properly set up
- Check Docker daemon is running: `docker ps`

### Helpful Resources
- [Official Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)
- Server harness repository: [indifferentbroccoli/hytale-server-docker](https://github.com/indifferentbroccoli/hytale-server-docker)
