# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.
import json


def web(deployment):
    for container in deployment['spec']['template']['spec']['containers']:
        if container['name'] == 'web':
            return container
    raise AssertionError('probe has no container named web')


def current_pods(deployment):
    revision = deployment['metadata'].get('annotations', {}).get('deployment.kubernetes.io/revision')
    sets = json.loads(kubectl('-n', NAMESPACE, 'get', 'replicasets', '-o', 'json'))['items']
    uid = deployment['metadata']['uid']
    current = [rs['metadata']['uid'] for rs in sets
               if any(ref.get('uid') == uid for ref in rs['metadata'].get('ownerReferences', []))
               and rs['metadata'].get('annotations', {}).get('deployment.kubernetes.io/revision') == revision]
    pods = json.loads(kubectl('-n', NAMESPACE, 'get', 'pods', '-o', 'json'))['items']
    return [pod for pod in pods
            if any(ref.get('uid') in current for ref in pod['metadata'].get('ownerReferences', []))
            and not pod['metadata'].get('deletionTimestamp')]


deployment = get('deployment', 'probe')
container = web(deployment)
if wants('command-fixed'):
    entry = container.get('command') or []
    extra_args = container.get('args') or []
    words = entry + extra_args
    if words:
        assert words[0] == 'nginx', 'the command of web must start nginx'
        if '-g' in words:
            directive = words[words.index('-g') + 1] if words.index('-g') + 1 < len(words) else ''
            assert directive.strip().endswith(';'), 'the -g directive of nginx must end with ;'
if wants('probe-fixed'):
    probe = container.get('readinessProbe')
    assert probe, 'web has no readiness probe'
    target = (probe.get('httpGet') or probe.get('tcpSocket') or {}).get('port')
    names = {port.get('name'): port['containerPort'] for port in container.get('ports', []) if port.get('name')}
    target = names.get(target, target)
    assert str(target) == '80', 'the readiness probe of web checks port ' + str(target) + ', not the port nginx listens on'
if wants('rollout-healthy'):
    spec = deployment['spec'].get('replicas', 1)
    status = deployment.get('status', {})
    assert status.get('observedGeneration', 0) >= deployment['metadata']['generation'], 'the rollout of probe has not been seen yet'
    assert spec >= 1, 'probe must have at least one replica'
    assert status.get('updatedReplicas', 0) == spec and status.get('readyReplicas', 0) == spec, \
        'probe has %s updated and %s ready of %s replicas' % (status.get('updatedReplicas', 0), status.get('readyReplicas', 0), spec)
    pods = current_pods(deployment)
    assert len(pods) == spec, 'probe has %d Pods of the current template, not %d' % (len(pods), spec)
    for pod in pods:
        for state in pod.get('status', {}).get('containerStatuses', []):
            assert state.get('ready'), pod['metadata']['name'] + ' is not ready'
            assert state.get('restartCount', 0) == 0, pod['metadata']['name'] + ' has restarted'
