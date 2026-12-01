# Schedule A CronJob And Check Its Runs

The namespace `starfleet-167-010-03-01` has the CronJob `beacon`, scheduled once a year. The manifest `~/resources/beacon-cronjob.yaml` describes it.

1. Change the schedule of `beacon` so that it runs every minute.
2. Wait for a scheduled run of `beacon` that completes with success.
3. Create the ConfigMap `beacon-report` in `starfleet-167-010-03-01` with the key `job` set to the name of that successful Job, such as `beacon-29935461`.

You are done when `astrona submit --watch` shows every check passing. Keep the CronJob name `beacon`; a Job created with `kubectl create job --from` does not count as a scheduled run.
