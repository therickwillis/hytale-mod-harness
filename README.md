# Hytale Mod Harness

A development environment for creating and testing Hytale mods using a Dockerized test server.

## Quick Start

1. **Clone this repository:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/hytale-mod-harness.git
   cd hytale-mod-harness
   ```

2. **Run the setup script:**
   ```bash
   ./init.sh
   ```
   This will:
   - Clone the [hytale-server-docker](https://github.com/indifferentbroccoli/hytale-server-docker) test harness
   - Set up the mod-project directory
   - Create initial configuration files

3. **Configure the server:**
   ```bash
   nano hytale-server-docker/.env
   ```

4. **Start the test server:**
   ```bash
   cd hytale-server-docker
   docker-compose up -d
   ```

5. **Develop your mods:**
   ```bash
   cd ../mod-project
   # Create and build your mods here
   ```

## Project Structure

```
hytale-mod-harness/
├── init.sh                      # Setup script
├── mod-project/                 # Your mod development workspace
├── hytale-server-docker/        # Test server (git-ignored, cloned by init.sh)
└── CLAUDE.md                    # Development guide for Claude Code
```

## Development Workflow

1. Develop your mod in `mod-project/`
2. Build your mod (`.jar` or `.zip`)
3. Copy/link it to `hytale-server-docker/server-files/mods/`
4. Restart the server to test: `docker-compose restart`
5. Monitor logs: `docker-compose logs -f`

## Requirements

- Docker and Docker Compose
- 8GB+ RAM recommended
- 20GB+ disk space
- Git

## Server Authentication

On first startup, you'll need to authenticate via your browser. The server will display a URL in the console - visit it and log in with your Hytale account.

For local testing without authentication, set `AUTH_MODE=offline` in the `.env` file.

## Resources

- [Official Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)
- [Server Docker Repository](https://github.com/indifferentbroccoli/hytale-server-docker)

## License

MIT License - See LICENSE file for details
