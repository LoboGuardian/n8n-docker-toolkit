# n8n Docker Toolkit

Complete Docker setup for n8n with Makefile utilities, docker-compose orchestration, and automated backups.

## Quick Start

### Option 1: Using Makefile (Recommended)

```bash
# View all available commands
make help

# Start n8n
make start

# View logs in real-time
make logs

# Stop n8n
make stop
```

### Option 2: Using Docker Compose

```bash
# Copy example configuration
cp .env.example .env

# Edit configuration (optional)
nano .env

# Start n8n
docker-compose up -d

# View logs
docker-compose logs -f

# Stop n8n
docker-compose down
```

### Option 3: Manual Docker

```bash
# Create volume
docker volume create n8n_data

# Run n8n
docker run -it --rm --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n
```

## Access

Once started, access n8n at: **http://localhost:5678**

## Makefile Commands

### Basic Management
- `make start` - Start n8n
- `make stop` - Stop n8n
- `make restart` - Restart n8n
- `make status` - Show container status
- `make logs` - Show logs in real-time
- `make logs-tail` - Show last 100 lines of logs

### Development
- `make start-dev` - Start n8n with tunnel enabled (for webhooks)
- `make shell` - Open shell inside the container
- `make open` - Open n8n in browser

### Maintenance
- `make update` - Update n8n to latest version
- `make backup` - Create a data backup
- `make restore` - Restore from latest backup
- `make list-backups` - List all available backups
- `make clean` - Remove container and volume (WARNING!)

### Information
- `make help` - Show all available commands
- `make inspect-volume` - Inspect data volume

## Docker Compose Commands

```bash
# Start in background
docker-compose up -d

# Start in foreground (view logs)
docker-compose up

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# View logs
docker-compose logs -f n8n

# Restart service
docker-compose restart n8n

# View status
docker-compose ps

# Update to latest version
docker-compose pull
docker-compose up -d
```

## Configuration

### Environment Variables

Copy `.env.example` to `.env` and customize the variables:

```bash
cp .env.example .env
```

Important variables:

- `N8N_PORT` - Port where n8n listens (default: 5678)
- `TIMEZONE` - Timezone (default: UTC)
- `N8N_BASIC_AUTH_ACTIVE` - Enable basic authentication
- `N8N_TUNNELING_ENABLED` - Enable tunnel for webhooks
- `N8N_LOG_LEVEL` - Log level (error, warn, info, verbose, debug)

### Enable PostgreSQL (Production)

1. Uncomment the PostgreSQL section in `docker-compose.yml`
2. Configure variables in `.env`:

```env
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=your_secure_password

POSTGRES_USER=n8n
POSTGRES_PASSWORD=your_secure_password
POSTGRES_DB=n8n
```

3. Restart services:

```bash
docker-compose down
docker-compose up -d
```

## Backups

### Create Backup

```bash
# With Makefile
make backup

# With Docker directly
docker run --rm \
  -v n8n_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/n8n_backup_$(date +%Y%m%d_%H%M%S).tar.gz -C /data .
```

### Restore Backup

```bash
# With Makefile (restores most recent)
make restore

# With Docker directly
docker run --rm \
  -v n8n_data:/data \
  -v $(pwd)/backups:/backup \
  alpine sh -c "rm -rf /data/* && tar xzf /backup/your_backup.tar.gz -C /data"
```

## File Structure

```
.
├── Makefile              # Utility commands
├── docker-compose.yml    # Docker Compose configuration
├── .env.example          # Environment variables template
├── .env                  # Your configuration (not versioned)
├── README.md             # This documentation
└── backups/              # Backups directory (created automatically)
```

## Troubleshooting

### n8n doesn't start

```bash
# View logs
make logs

# Check status
make status

# Completely restart
make stop
make start
```

### Port already in use

Change the port in `.env`:

```env
N8N_PORT=5679
```

Or using Makefile:

```bash
PORT=5679 make start
```

### Webhook issues

Enable tunnel in development mode:

```bash
make start-dev
```

Or in `.env`:

```env
N8N_TUNNELING_ENABLED=true
```

### Clean everything and start fresh

```bash
# WARNING: This deletes all data
make clean
make start
```

## Resources

- [n8n Official Documentation](https://docs.n8n.io/)
- [n8n Community](https://community.n8n.io/)
- [n8n GitHub](https://github.com/n8n-io/n8n)
- [n8n Environment Variables](https://docs.n8n.io/hosting/environment-variables/)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

n8n itself has its own license, please check [n8n.io](https://n8n.io/) for more details.
