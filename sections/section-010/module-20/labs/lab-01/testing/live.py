# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json

OLD = 'docker.io/library/nginx:1.30.8-alpine'
NEW = 'docker.io/library/nginx:1.31.10-alpine'


def image(template):
    containers = template['spec']['containers']
    return next((c['image'] for c in containers if c['name'] == 'web'), None)


def revision(obj):
    return int(obj['metadata'].get('annotations', {}).get('deployment.kubernetes.io/revision', '0'))


def owned_replicasets(deployment):
    items = json.loads(kubectl('-n', NAMESPACE, 'get', 'replicasets', '-o', 'json'))['items']
    uid = deployment['metadata']['uid']
    return [rs for rs in items if any(ref.get('uid') == uid for ref in rs['metadata'].get('ownerReferences', []))]


deployment = get('deployment', 'bridge')
if wants('scaled'):
    status = deployment.get('status', {})
    assert deployment['spec']['replicas'] == 4, 'The Deployment bridge must want 4 replicas'
    assert status.get('readyReplicas', 0) == 4, 'Not all 4 replicas of bridge are ready'
if wants('rolled-out'):
    new = [rs for rs in owned_replicasets(deployment) if image(rs['spec']['template']) == NEW]
    assert new, 'bridge has no ReplicaSet with ' + NEW
    assert revision(deployment) >= 2, 'bridge has not been rolled out to a new revision'
if wants('rolled-back'):
    assert image(deployment['spec']['template']) == OLD, 'bridge must run ' + OLD + ' again'
    assert any(image(rs['spec']['template']) == NEW for rs in owned_replicasets(deployment)), 'bridge has no rollout to ' + NEW + ' to roll back from'
    assert revision(deployment) >= 3, 'bridge shows no rollback: its revision must be 3 or higher'
    status = deployment.get('status', {})
    assert status.get('updatedReplicas', 0) == deployment['spec']['replicas'] == status.get('readyReplicas', 0), 'The rollback has not finished'
