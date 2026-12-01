# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json
import re
from datetime import datetime

EVERY_MINUTE = ('* * * * *', '*/1 * * * *')


def scheduled_runs(cronjob):
    items = json.loads(kubectl('-n', NAMESPACE, 'get', 'jobs', '-o', 'json'))['items']
    uid = cronjob['metadata']['uid']
    runs = []
    for job in items:
        owned = any(ref.get('uid') == uid for ref in job['metadata'].get('ownerReferences', []))
        manual = job['metadata'].get('annotations', {}).get('cronjob.kubernetes.io/instantiate') == 'manual'
        if owned and not manual and re.fullmatch(r'beacon-[0-9]+', job['metadata']['name']):
            runs.append(job)
    return runs


def succeeded(job):
    return job.get('status', {}).get('succeeded', 0) >= 1


cronjob = get('cronjob', 'beacon')
if wants('cronjob-schedule'):
    schedule = ' '.join(cronjob['spec']['schedule'].split())
    assert schedule in EVERY_MINUTE, 'beacon must run every minute, not on ' + repr(cronjob['spec']['schedule'])
    assert not cronjob['spec'].get('suspend'), 'beacon is suspended'
if wants('successful-run'):
    assert any(succeeded(job) for job in scheduled_runs(cronjob)), 'beacon has no scheduled run that completed with success'
if wants('run-recorded'):
    report = get('configmap', 'beacon-report')
    name = report.get('data', {}).get('job', '').strip()
    assert re.fullmatch(r'beacon-[0-9]+', name), 'The key job of beacon-report must name a scheduled run such as beacon-29935461'
    runs = {job['metadata']['name']: job for job in scheduled_runs(cronjob)}
    if name in runs:
        assert succeeded(runs[name]), name + ' did not complete with success'
    else:
        # The run may already be gone because of the history limit. Its name is
        # the scheduled minute, which must lie between the creation of beacon and
        # its last successful run.
        minute = int(name.split('-')[1]) * 60
        created = kubectl('-n', NAMESPACE, 'get', 'cronjob', 'beacon', '-o', 'jsonpath={.metadata.creationTimestamp}')
        last = cronjob.get('status', {}).get('lastSuccessfulTime')
        stamp = lambda text: datetime.strptime(text, '%Y-%m-%dT%H:%M:%SZ').timestamp()
        assert last and stamp(created) - 60 <= minute <= stamp(last), name + ' is not a successful run of beacon'
