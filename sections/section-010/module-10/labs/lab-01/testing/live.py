# This lab's own checks. check.py runs this file in its own globals, so
# wants(), kubectl(), kubectl_result() and get() are available here.

NGINX = 'docker.io/library/nginx:1.30.8-alpine'
CURL = 'docker.io/curlimages/curl:8.22.0'


def containers(pod):
    return {container['name']: container for container in pod['spec']['containers']}


if wants('two-containers'):
    pod = get('pod', 'shuttle')
    spec = containers(pod)
    assert 'relay' in spec, 'The Pod shuttle has no container named relay'
    assert spec['relay']['image'] == CURL, 'The relay container must run ' + CURL
    assert spec.get('web', {}).get('image') == NGINX, 'The web container must run ' + NGINX
    assert len(spec) == 2, 'The Pod shuttle must have exactly the containers web and relay'
    statuses = {status['name']: status for status in pod.get('status', {}).get('containerStatuses', [])}
    assert pod['status'].get('phase') == 'Running', 'The Pod shuttle is not running'
    assert all(statuses.get(name, {}).get('ready') for name in ('web', 'relay')), 'Both containers must be ready'
if wants('localhost-requests'):
    pod = get('pod', 'shuttle')
    assert 'relay' in containers(pod), 'The Pod shuttle has no container named relay'
    web = kubectl('-n', NAMESPACE, 'logs', 'shuttle', '-c', 'web')
    served = [line for line in web.splitlines() if '"GET / HTTP/1.1" 200' in line and 'curl/' in line]
    assert served, 'web has not logged a request from curl yet'
    assert any(line.split()[0] in ('127.0.0.1', '::1') for line in served), 'The requests must come from localhost'
