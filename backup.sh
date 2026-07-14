#!/bin/bash

# ==========================================
# 1. Usage & Argument Checking
# ==========================================
function display_usage {
    echo "Useage: ./backup.sh <path to your source> <path to backup folder>"
}

if [ $# -eq 0 ]; then
    display_usage
    exit 1
fi

source_dir=$1
timestamp=$(date '+%Y-%m-%d-%H-%M-%S')
backup_dir=$2

# ==========================================
# 2. Backup Creation
# ==========================================
function create_backup {
    zip -r "${backup_dir}/backup_${timestamp}.zip" "${source_dir}" 

    if [ $? -eq 0 ]; then
        echo "backup generated successfully for ${timestamp}"
    fi
}

# ==========================================
# 3. Backup Rotation (Keeping last 5)
# ==========================================
function perform_rotation {
    backups=($(ls -t "${backup_dir}/backup_"*.zip 2>/dev/null))

    if [ "${#backups[@]}" -gt 5 ]; then
        echo "Performing rotation for 5 days"

        backups_to_remove=("${backups[@]:5}")
        echo "${backups_to_remove[@]}"

        for backup in "${backups_to_remove[@]}";
        do
            rm -f ${backup}
        done
    fi
}

# ==========================================
# 4. Execution
# ==========================================
create_backup
perform_rotation
