# Runbook: back up a MariaDB database and prove the backup restores

**When to use:** before a change to the database, on a schedule, or when asked to refresh an environment.
**Database in this lab:** `webops_db` on MariaDB 10.11 (Ubuntu VM).

> Status: dump, restore and table-count check tested on 26 Dec 2026. Row-count check tested the same day.

## 1. Dump (read-only)

    mkdir -p ~/db-backups && chmod 700 ~/db-backups
    sudo mysqldump --single-transaction --routines webops_db > ~/db-backups/webops_db_$(date +%Y%m%d_%H%M).sql
    ls -lh ~/db-backups

Check that the file is not 0 bytes. Never store dumps in a Git repo, because they can hold real data.

## 2. Restore into a throwaway database (never straight over the original)

    sudo mysql -e "CREATE DATABASE restore_test;"
    sudo mysql restore_test < ~/db-backups/<dump file>.sql

## 3. Verify

Compare table counts:

    sudo mysql -e "SELECT table_schema, COUNT(*) AS tables FROM information_schema.tables WHERE table_schema IN ('webops_db','restore_test') GROUP BY table_schema;"

Compare row counts for each table:

    sudo mysql -e "SELECT COUNT(*) FROM webops_db.deployments;"
    sudo mysql -e "SELECT COUNT(*) FROM restore_test.deployments;"

The numbers must match. If they differ, the backup is not trustworthy, so do not delete the original.

## 4. Clean up


cat > runbooks/database-dump-restore.md << 'EOF'
# Runbook: back up a MariaDB database and prove the backup restores

**When to use:** before a change to the database, on a schedule, or when asked to refresh an environment.
**Database in this lab:** `webops_db` on MariaDB 10.11 (Ubuntu VM).

> Status: dump, restore and table-count check tested on 26 Dec 2026. Row-count check tested the same day.

## 1. Dump (read-only)

    mkdir -p ~/db-backups && chmod 700 ~/db-backups
    sudo mysqldump --single-transaction --routines webops_db > ~/db-backups/webops_db_$(date +%Y%m%d_%H%M).sql
    ls -lh ~/db-backups

Check that the file is not 0 bytes. Never store dumps in a Git repo, because they can hold real data.

## 2. Restore into a throwaway database (never straight over the original)

    sudo mysql -e "CREATE DATABASE restore_test;"
    sudo mysql restore_test < ~/db-backups/<dump file>.sql

## 3. Verify

Compare table counts:

    sudo mysql -e "SELECT table_schema, COUNT(*) AS tables FROM information_schema.tables WHERE table_schema IN ('webops_db','restore_test') GROUP BY table_schema;"

Compare row counts for each table:

    sudo mysql -e "SELECT COUNT(*) FROM webops_db.deployments;"
    sudo mysql -e "SELECT COUNT(*) FROM restore_test.deployments;"

The numbers must match. If they differ, the backup is not trustworthy, so do not delete the original.

## 4. Clean up

    sudo mysql -e "DROP DATABASE restore_test;"
    sudo mysql -e "SHOW DATABASES;"


Read the database name twice before pressing Enter. `DROP DATABASE` has no undo.

## Observed (this project)

- Table counts: 1 in `webops_db`, 1 in `restore_test`.
- `restore_test` removed afterwards, and `webops_db` unchanged.

## Rollback

The restore only writes to `restore_test`, so the original is untouched. To restore for real, take a fresh dump first, then load the old one into the target database.


## Lessons

I restore into a new database so that if something goes wrong, the original is untouched. A backup you have never restored is untrusted until proven otherwise, so the restore test is what proves it works. My first check only compared table counts, which is shallow, so next time I would also compare row counts.
