# Hytale Mod Harness - Technical Specification

## Project Purpose

**Hytale Mod Harness** is a development environment designed to streamline the creation, testing, and iteration of Hytale game mods. The project separates mod development (tracked in git) from the test server infrastructure (external dependency).

### Core Objectives
1. **Separation of Concerns**: Mod code is versioned separately from server infrastructure
2. **Easy Setup**: Single command (`./init.sh`) to prepare development environment
3. **Rapid Iteration**: Quick build-test-debug cycle for mod development
4. **Reproducibility**: Consistent test environment across different machines

## Architecture Decisions

### Repository Structure

```
hytale-mod-harness/          # Git repository (THIS PROJECT)
├── mod-project/             # Primary development workspace
│   └── [mod source code]    # User's mod implementations
├── hytale-server-docker/    # Test harness (git-ignored, external)
│   ├── server-files/mods/   # Mod deployment target
│   └── [docker config]      # Server configuration
├── init.sh                  # Environment setup script
├── CLAUDE.md                # AI assistant guidelines
├── SPEC.md                  # This file
└── README.md                # User documentation
```

### Key Design Decisions

#### 1. Server as External Dependency
**Decision**: The Hytale server Docker container is NOT part of this repository.

**Rationale**:
- Server infrastructure is maintained by [indifferentbroccoli/hytale-server-docker](https://github.com/indifferentbroccoli/hytale-server-docker)
- Separating concerns keeps mod code clean and focused
- Reduces repository size (server + assets = ~3.6GB)
- Allows server updates without affecting mod version control

**Implementation**:
- `hytale-server-docker/` is git-ignored
- `init.sh` clones the server on first setup
- Updates are pulled automatically on subsequent `init.sh` runs

#### 2. Mod Deployment Strategy
**Decision**: Manual copy/symlink from `mod-project/` to `server-files/mods/`

**Rationale**:
- Gives developers control over when mods are deployed
- Supports both copy (production-like) and symlink (live development) workflows
- Clear separation between source and runtime

**Implementation**:
```bash
# Production-like testing
cp mod-project/build/your-mod.jar hytale-server-docker/server-files/mods/

# Live development (changes reflect on server restart)
ln -s $(pwd)/mod-project/build/your-mod.jar hytale-server-docker/server-files/mods/
```

#### 3. Build System Agnostic
**Decision**: No prescribed build system (Gradle, Maven, etc.) in the harness

**Rationale**:
- Mod developers may have different preferences
- Hytale's mod API may evolve
- Flexibility for different mod types (Java plugins vs resource packs)

**Implementation**:
- `mod-project/` starts empty
- CLAUDE.md provides examples but doesn't mandate tools
- Developers initialize their own build system

## Development Workflow

### Initial Setup Flow
```
1. Clone repository: git clone https://github.com/therickwillis/hytale-mod-harness.git
2. Run setup: ./init.sh
3. Configure server: edit hytale-server-docker/.env
4. Start server: cd hytale-server-docker && docker-compose up
5. Authenticate: Follow OAuth URL in logs (first time only)
```

### Development Iteration Flow
```
1. Code: Edit files in mod-project/
2. Build: Run your build command (gradle, maven, etc.)
3. Deploy: Copy/link .jar to server-files/mods/
4. Test: Restart server (docker-compose restart)
5. Debug: Monitor logs (docker-compose logs -f)
6. Repeat: Go to step 1
```

### Testing Modes

#### Local Development Mode
- `AUTH_MODE=offline` - No authentication required
- `VIEW_DISTANCE=8` - Faster startup
- `MAX_MEMORY=4G` - Lower resource usage
- `DOWNLOAD_ON_START=false` - Skip version checks after initial setup
- `USE_AOT_CACHE=true` - Faster subsequent startups

#### Production Testing Mode
- `AUTH_MODE=authenticated` - Real authentication
- `VIEW_DISTANCE=12` - Standard settings
- `MAX_MEMORY=8G` - Full performance
- `DOWNLOAD_ON_START=true` - Stay updated

## Technical Constraints

### Server Requirements
- **Platform**: Docker + Docker Compose required
- **Java**: 25 (bundled in Docker image)
- **Resources**:
  - Minimum: 4 cores, 4GB RAM, 10GB storage
  - Recommended: 8+ cores, 8GB+ RAM, 20GB storage
- **Network**: UDP port 5520 (QUIC protocol)

### Mod Format Requirements
- **Java Plugins**: `.jar` files (compiled Java bytecode)
- **Resource Packs**: `.zip` files (assets, data, configurations)
- **Target**: Java 25 runtime (server version)
- **Loading**: Via Hytale's PluginManager

### File System Constraints
- Server runs as `hytale:1000` user in Docker
- File permissions must match PUID/PGID (default 1000)
- Mods must be in `server-files/mods/` root (not subdirectories)

## Security Considerations

### Authentication
- **Development**: `AUTH_MODE=offline` for local testing only
- **Production**: OAuth2 via Hytale account required
- **Credentials**: Stored encrypted in `auth.enc`
- **Machine ID**: Persistent identifier in `.machine-id/`

### Network Exposure
- **Local**: localhost:5520 (no firewall needed)
- **LAN**: Requires UDP 5520 firewall rule
- **Internet**: Requires port forwarding + public IP

### Sensitive Files (git-ignored)
- `hytale-server-docker/server-files/auth.enc` - OAuth credentials
- `hytale-server-docker/.env` - May contain tokens
- `.claude/` - Claude Code memory (may contain paths/data)

## Integration Points

### Server Harness Integration
The external server harness provides:
- **OAuth Flow**: Browser-based authentication on first run
- **Auto-updates**: Downloads latest server version
- **Console Commands**: Execute via `docker exec -u hytale hytale command.sh`
- **Health Checks**: Docker health monitoring
- **Graceful Shutdown**: 30-second save period

### Mod Loading Integration
Hytale server's PluginManager:
- Scans `server-files/mods/` on startup
- Loads `.jar` and `.zip` files
- Handles dependency resolution
- Manages initialization order
- Provides event system

## Performance Characteristics

### Startup Time
- **First boot**: 2-5 minutes (download + extract + authenticate)
- **Subsequent boots**: 30-60 seconds (with AOT cache)
- **Mod reload**: 10-30 seconds (server restart)

### Resource Usage
- **Base server**: ~2GB RAM, ~1 CPU core idle
- **With players**: Scales with view distance and player count
- **Disk**: 3.6GB (server) + world data growth

### Optimization Strategies
1. **AOT Cache**: Enable `USE_AOT_CACHE=true`
2. **Lower View Distance**: Reduce during development
3. **Disable Downloads**: Set `DOWNLOAD_ON_START=false` after initial setup
4. **Offline Mode**: Use `AUTH_MODE=offline` for rapid iteration

## Future Considerations

### Potential Enhancements
- **Multi-mod Support**: Template structure for multiple mods in `mod-project/`
- **CI/CD Integration**: GitHub Actions for mod builds/tests
- **Mod Scaffolding**: Templates for common mod types
- **Docker Dev Container**: VS Code devcontainer for consistent environment
- **Hot Reload**: Investigate mod hot-reloading without server restart

### Known Limitations
- **Server Restart Required**: Mods can't be reloaded without restart
- **OAuth Required**: First-time setup needs browser access
- **Platform Specific**: ARM64 uses QEMU emulation for downloader
- **Version Coupling**: Mods may break on server updates

### Migration Path
If Hytale's official tooling changes:
1. Update `init.sh` to use new official tools
2. Update CLAUDE.md with new workflow
3. Keep git history of mod code intact
4. Server harness is disposable (re-clone)

## Debugging Guidelines

### Common Issues and Solutions

#### Mod Not Loading
1. Check format: Must be `.jar` or `.zip`
2. Verify location: Must be in `mods/` root, not subdirectory
3. Check logs: `tail -f server-files/logs/*.log`
4. Verify permissions: Match PUID/PGID
5. Check compatibility: Mod version matches server version

#### Server Won't Start
1. Verify Docker: `docker ps`
2. Check server files: `ls -lh server-files/Server/HytaleServer.jar`
3. Re-run init: `./init.sh`
4. Check resources: Ensure 4GB+ RAM available
5. Review logs: `docker-compose logs`

#### Build Not Updating
1. Clean old artifacts: `rm server-files/mods/your-mod.jar`
2. Rebuild: Run your build command
3. Verify copy: `ls -lh server-files/mods/`
4. Full restart: `docker-compose down && docker-compose up`

### Logging Strategy
- **Server logs**: `server-files/logs/YYYY-MM-DD_server.log`
- **Docker logs**: `docker-compose logs -f`
- **Build logs**: Developer's build system output
- **Console output**: Real-time via `docker attach hytale`

## Version Control Strategy

### What to Commit
- ✅ All mod source code in `mod-project/`
- ✅ Build configuration (gradle, maven, etc.)
- ✅ Documentation and specs
- ✅ Test data/fixtures for mods
- ✅ CI/CD configuration

### What to Ignore
- ❌ `hytale-server-docker/` (entire directory)
- ❌ `.claude/` (Claude Code memory)
- ❌ IDE files (`.vscode/`, `.idea/`)
- ❌ Build artifacts (`.class`, compiled JARs in mod-project)
- ❌ OS files (`.DS_Store`, `Thumbs.db`)

### Branching Strategy (Suggested)
- `main` - Stable, working mods
- `develop` - Active development
- `feature/*` - Individual features/mods
- `hotfix/*` - Bug fixes

## Documentation Hierarchy

1. **README.md** - User-facing quick start and overview
2. **SPEC.md** - This file: technical decisions and architecture
3. **CLAUDE.md** - AI assistant context and guidelines
4. **init.sh comments** - Inline documentation of setup process
5. **Server docs** - External: hytale-server-docker repository

## Maintenance Guidelines

### Regular Updates
- **Weekly**: Check for server harness updates (`./init.sh`)
- **Monthly**: Review and update CLAUDE.md based on lessons learned
- **Per Release**: Update SPEC.md if architecture changes

### Breaking Changes
If upstream server harness introduces breaking changes:
1. Document in SPEC.md
2. Update init.sh to handle migration
3. Update CLAUDE.md with new workflow
4. Tag repository before major changes

## Contact and Resources

- **Repository**: https://github.com/therickwillis/hytale-mod-harness
- **Server Harness**: https://github.com/indifferentbroccoli/hytale-server-docker
- **Hytale Manual**: https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual
- **Issues**: https://github.com/therickwillis/hytale-mod-harness/issues

---

**Last Updated**: 2026-02-07
**Spec Version**: 1.0
**Server Version**: 2026.02.06-aa1b071c2
