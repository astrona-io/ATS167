# Starting Environment

The namespace `starfleet-167-010-03-01` has the CronJob `beacon`. Its container `signal` (docker.io/library/busybox:1.37.0) prints the date and `beacon signal sent`. The CronJob is scheduled once a year, so it has not run yet.

The lab terminal has the manifest `~/resources/beacon-cronjob.yaml`, which describes the same CronJob.
