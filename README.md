# pgModeler Docker Setup

This repository provides a Docker setup to run [pgModeler](https://pgmodeler.io/) (PostgreSQL Database Modeler) on macOS using XQuartz for X11 forwarding.

## 📋 Prerequisites

### 1. Install XQuartz
XQuartz is required to run GUI applications from Docker containers on macOS:

```bash
brew install --cask xquartz
```

### 2. Install Docker Desktop
Docker Desktop is required to run containers on macOS:

```bash
# Download from https://www.docker.com/products/docker-desktop/
# Or install via Homebrew:
brew install --cask docker
```

Make sure Docker Desktop is installed and running on your macOS system.

## 🚀 Quick Start

### 1. Configure XQuartz
Run the setup script to properly configure XQuartz for Docker:

```bash
./scripts/mac-xquartz-allow.sh
```

This script will:
- Configure XQuartz to accept network connections
- Restart XQuartz with proper TCP listening enabled
- Set up access control for Docker containers
- Create necessary X11 socket directories

### 2. Launch pgModeler
Start the pgModeler container:

```bash
docker compose up
```

The pgModeler GUI should appear in XQuartz within a few seconds.

## 📁 Project Structure

```
pgmodeler-docker/
├── .gitignore                  # Git ignore file
├── LICENSE                     # MIT License
├── README.md                   # This file
├── docker-compose.yml          # Docker Compose configuration
├── data/                       # Persistent data directory
│   └── .gitkeep               # Keep data directory in Git
└── scripts/
    └── mac-xquartz-allow.sh    # XQuartz configuration script
```

## ⚙️ Configuration Details

### Docker Compose Configuration
The `docker-compose.yml` file is configured with:
- **Image**: `apazga/docker-pgmodeler:latest`
- **Display**: `host.docker.internal:0` (for macOS Docker Desktop)
- **Environment**: `QT_X11_NO_MITSHM=1` for better Qt compatibility
- **Volume**: `./data` mounted for persistent storage

### XQuartz Setup
The setup script ensures:
- XQuartz accepts TCP connections (`nolisten_tcp = 0`)
- Proper access control with `xhost` permissions
- Network client connections are allowed

## 🔧 Troubleshooting

### Common Issues

#### 1. "could not connect to display" Error
**Symptoms**: 
```
qt.qpa.xcb: could not connect to display host.docker.internal:0
```

**Solution**:
1. Ensure XQuartz is running
2. Run the setup script again: `./scripts/mac-xquartz-allow.sh`
3. Verify XQuartz preferences: **XQuartz > Preferences > Security > ✅ Allow connections from network clients**

#### 2. XQuartz Not Starting Properly
**Solution**:
1. Manually restart XQuartz: `pkill -f Xquartz && open -a XQuartz`
2. Wait 10-15 seconds before running Docker
3. Check if XQuartz is listening on TCP: `ps aux | grep Xquartz` (should show `-listen tcp`)

#### 3. Container Exits Immediately
**Solution**:
1. Check container logs: `docker compose logs`
2. Ensure Docker Desktop is running
3. Try rebuilding: `docker compose down && docker compose up`

#### 4. GUI Application Doesn't Appear
**Solution**:
1. Switch to XQuartz (Cmd+Tab)
2. Check XQuartz > Applications menu
3. Verify `$DISPLAY` variable: `echo $DISPLAY` should show `:0`

### Debug Commands

```bash
# Check if XQuartz is accepting connections
ps aux | grep Xquartz

# Verify DISPLAY variable
echo $DISPLAY

# Check container status
docker compose ps

# View container logs
docker compose logs

# Test X11 forwarding
xhost +localhost
```

## 🛠 Advanced Usage

### Persistent Data
All pgModeler projects and configurations are stored in the `./data` directory, which persists between container restarts.

### Custom Configuration
To modify the Docker configuration:

1. Edit `docker-compose.yml`
2. Restart the container: `docker compose down && docker compose up`

### Different pgModeler Version
To use a different version, update the image in `docker-compose.yml`:
```yaml
image: apazga/docker-pgmodeler:specific-version
```

## 🔍 Architecture Notes

### Why XQuartz?
macOS doesn't have a native X11 server. XQuartz provides X11 forwarding capability, allowing Linux GUI applications running in Docker to display on macOS.

### Why host.docker.internal?
On macOS with Docker Desktop, `host.docker.internal` resolves to the host machine from within containers, enabling X11 connection from container to XQuartz.

### Platform Compatibility
This setup is specifically designed for:
- **macOS** with Docker Desktop
- **Apple Silicon (M1/M2)** and Intel Macs
- **XQuartz** as the X11 server

## 📝 Contributing

1. Fork the repository
2. Create your feature branch
3. Test your changes thoroughly
4. Submit a pull request

## 🐛 Issues

If you encounter issues:
1. Check the troubleshooting section above
2. Review container logs: `docker compose logs`
3. Ensure XQuartz is properly configured
4. Open an issue with detailed error messages

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

**Note**: pgModeler is a separate project by Raphael Araújo e Silva. This repository only provides Docker configuration for running it on macOS.
