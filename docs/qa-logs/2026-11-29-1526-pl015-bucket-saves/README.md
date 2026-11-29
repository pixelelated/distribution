# #1526 PL-015: a one-part saves folder on a bucket remote

**Can this be done on the VM?** Yes. The cloud is the local MinIO from `tools/cloud-test-backend`, used with the image's own rclone and scripts, and the bucket `qa-pl015` was made for this run and removed after it. The edited `cloud_restore` and `cloud_setup` were bind-mounted over the image's copies. That is a synthetic input: the checkbox on #1526 stays open until a rebuilt image shows the same. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 13:50 to 13:51 UTC. The fix is `212fed3ff5` on `feature/m7-audit-fixes-20261129`.

The bucket held `gb/PL015.srm`. `SAVES_REMOTE=qa-pl015`, without a slash, was stored by the image's own setter, which accepts it.

| Step | Result |
| --- | --- |
| The image's startup restore (`cloud_restore --yes --method=copy --update --saves-only --automatic`) | `Nothing to restore yet.` and `>>> offer create-saves-folder\|qa-pl015`; the save is absent |
| The edited restore, same command | the save is restored with the cloud's bytes |
| The edited setter, `qa-pl015` | refused: "This provider keeps things in buckets, and a saves folder can't be a whole bucket. Try qa-pl015/Saves." |
| The edited setter, `qa-pl015/Saves` | accepted |

`cloud_backup`'s copy of the corrected listing is byte-identical to `cloud_restore`'s. It was not run on its own here; its one caller is the check for a superseded saves folder.

**Not covered.** A device that already stores a one-part saves folder on a bucket keeps the setting, and its replaced copies still go to a second bucket, `<bucket>-replaced`. The setter now refuses that setting only when it is typed.
