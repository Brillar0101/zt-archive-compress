#!/bin/bash
USER=rhel

echo "Adding wheel" > /root/post-run.log
usermod -aG wheel rhel

echo "Setup vm control01" > /tmp/progress.log

chmod 666 /tmp/progress.log

# Create lab working directory with sample project files
mkdir -p /home/rhel/archive-lab/project-alpha/{src,docs,configs,logs}

# Create source files
cat > /home/rhel/archive-lab/project-alpha/src/main.py << 'EOF'
#!/usr/bin/env python3
"""Super-Business Inventory Application"""

def get_inventory():
    return {"widgets": 150, "gadgets": 75, "sprockets": 200}

def main():
    inventory = get_inventory()
    for item, count in inventory.items():
        print(f"{item}: {count} units")

if __name__ == "__main__":
    main()
EOF

cat > /home/rhel/archive-lab/project-alpha/src/utils.py << 'EOF'
"""Utility functions for inventory management"""

def format_report(data):
    lines = []
    for key, value in data.items():
        lines.append(f"  {key}: {value}")
    return "\n".join(lines)

def validate_count(count):
    return isinstance(count, int) and count >= 0
EOF

cat > /home/rhel/archive-lab/project-alpha/src/database.py << 'EOF'
"""Database connection module"""

import sqlite3

DB_PATH = "/var/lib/inventory/inventory.db"

def connect():
    return sqlite3.connect(DB_PATH)

def get_all_items(conn):
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM items")
    return cursor.fetchall()
EOF

# Create documentation files
cat > /home/rhel/archive-lab/project-alpha/docs/README.md << 'EOF'
# Project Alpha - Inventory Management

## Overview
Internal inventory tracking system for Super-Business.

## Installation
1. Clone the repository
2. Run `python3 main.py`

## Support
Contact: nate.admin@superbiz.com
EOF

cat > /home/rhel/archive-lab/project-alpha/docs/CHANGELOG.md << 'EOF'
# Changelog

## v2.1.0 - 2026-03-01
- Added sprocket tracking
- Fixed widget count overflow

## v2.0.0 - 2026-01-15
- Complete rewrite
- New database backend

## v1.0.0 - 2025-06-01
- Initial release
EOF

# Create config files
cat > /home/rhel/archive-lab/project-alpha/configs/app.conf << 'EOF'
[database]
host = db-server-01.superbiz.com
port = 3306
name = inventory_prod

[logging]
level = INFO
file = /var/log/inventory/app.log

[server]
bind = 0.0.0.0
port = 8080
workers = 4
EOF

cat > /home/rhel/archive-lab/project-alpha/configs/backup.conf << 'EOF'
[schedule]
daily = 02:00
weekly = Sunday 03:00
retention_days = 30

[destination]
type = nfs
path = /mnt/backups/project-alpha
EOF

# Create log files with some content
for i in $(seq 1 5); do
    cat >> /home/rhel/archive-lab/project-alpha/logs/app.log << EOF
2026-03-15 08:0${i}:00 INFO  Application started successfully
2026-03-15 08:0${i}:15 INFO  Processing batch ${i} of inventory updates
2026-03-15 08:0${i}:30 INFO  Batch ${i} complete: 50 items processed
EOF
done

cat >> /home/rhel/archive-lab/project-alpha/logs/app.log << 'EOF'
2026-03-15 08:10:00 WARNING Manager Scott attempted manual database edit
2026-03-15 08:10:05 ERROR   Database integrity check failed
2026-03-15 08:10:10 INFO    Rolling back to last known good state
2026-03-15 08:10:15 INFO    Rollback complete - database restored
EOF

cat > /home/rhel/archive-lab/project-alpha/logs/error.log << 'EOF'
2026-03-14 15:30:00 ERROR Connection refused to db-server-01
2026-03-14 15:30:05 ERROR Retry 1 of 3: Connection refused
2026-03-14 15:30:10 ERROR Retry 2 of 3: Connection refused
2026-03-14 15:30:15 INFO  Connection established on retry 3
2026-03-15 08:10:05 ERROR Database integrity check failed
2026-03-15 08:10:05 ERROR Table 'items' has corrupted index
EOF

# Create a second project directory for multi-directory exercises
mkdir -p /home/rhel/archive-lab/project-beta/{data,scripts}

cat > /home/rhel/archive-lab/project-beta/scripts/deploy.sh << 'SCRIPTEOF'
#!/bin/bash
echo "Deploying Project Beta..."
systemctl restart beta-service
echo "Deploy complete"
SCRIPTEOF
chmod +x /home/rhel/archive-lab/project-beta/scripts/deploy.sh

cat > /home/rhel/archive-lab/project-beta/data/report-q1.csv << 'EOF'
month,revenue,expenses,profit
January,50000,35000,15000
February,52000,36000,16000
March,55000,34000,21000
EOF

cat > /home/rhel/archive-lab/project-beta/data/report-q2.csv << 'EOF'
month,revenue,expenses,profit
April,48000,33000,15000
May,51000,35000,16000
June,53000,36000,17000
EOF

# Create a directory with files for the extraction exercise
mkdir -p /home/rhel/archive-lab/received

# Create some pre-made archives for extraction practice
cd /home/rhel/archive-lab
tar cf received/old-configs.tar project-alpha/configs/
gzip -k received/old-configs.tar
bzip2 received/old-configs.tar

tar czf received/logs-backup.tar.gz project-alpha/logs/
tar cjf received/docs-backup.tar.bz2 project-alpha/docs/

# Create a workspace directory for students
mkdir -p /home/rhel/archive-lab/workspace

# Set ownership
chown -R rhel:rhel /home/rhel/archive-lab

echo "Lab setup complete" >> /tmp/progress.log
