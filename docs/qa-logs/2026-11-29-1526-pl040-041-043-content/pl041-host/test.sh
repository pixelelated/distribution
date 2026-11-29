#!/bin/bash
# The BIOS decision of cloud_content_restore --selected, old and new, with a stub rclone whose every listing fails.
T=/workspace/tmp/rocknix-session/pl-041-host; export PATH="$T/bin:$PATH"; RCLONE_LIST_OPTS=(); ROOT="qa:/vm/Content/"
fn(){ awk -v f="$2" '$0 ~ "^"f"\\(\\) \\{"{on=1} on{print} on && /^}/{exit}' "$1"; }
eval "$(fn $T/old exists_remote)" || exit 2
if exists_remote "${ROOT}BIOS"; then echo "old: BIOS present -> restored"; else echo "old: BIOS read as absent -> the restore goes on without it (fail-open)"; fi
unset -f exists_remote
eval "$(fn $T/new absent_not_broken)"; eval "$(fn $T/new list_content_dirs)" || exit 2
list_content_dirs "${ROOT}"; rc=$?
if [ "$rc" -ne 0 ]; then echo "new: the content root could not be listed (rc $rc) -> the restore refuses: couldn't be read"; else echo "new: listed (LISTED='$LISTED')"; fi
