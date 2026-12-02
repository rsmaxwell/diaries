#!/usr/bin/env python3
"""Offline regression of live Playbooks templates; never invokes real Docker."""
import os, sys, tempfile, subprocess, json
from pathlib import Path
import yaml
from jinja2 import Environment, StrictUndefined

role = Path(sys.argv[1]).resolve() / 'roles/diaries'
tasks = {t['name']:t for t in yaml.safe_load((role/'tasks/copy.yaml').read_text()) if 'name' in t}
config = tasks['diaries:copy | Template files']; operator = tasks['diaries:copy | Template operator scripts']
expected = {'start.sh','stop.sh','status.sh','logs.sh', *('shell-prompt-'+x+'.sh' for x in ('database','mosquitto','responder','editor','reader','nginx'))}
assert len(operator['loop']) == 10 and {Path(i['path']).name for i in operator['loop']} == expected
assert all(str(i['mode']) == '0744' for i in operator['loop'])
assert 'notify' not in operator and config['notify'] == 'Restart diaries stack'
assert not any(i['path'].startswith('scripts/') for i in config['loop'])
opts = tasks['diaries:copy | Synchronize managed scripts']['ansible.posix.synchronize']['rsync_opts']
assert all('--filter=protect_/'+s in opts for s in expected)
print('PASS: operator task registration, permissions, protection and notifications')
mock = '''#!/usr/bin/env python3
import os,sys,json
args=sys.argv[1:]
with open(os.environ['MOCK_LOG'],'a') as f: f.write(json.dumps(args)+'\\n')
fail=os.environ.get('MOCK_FAIL','').split(',')
if args[0]=='compose':
    cmd=args[5:]
    if cmd==['config','--services']: print('diaries-reader' if 'missing' not in fail else 'diaries-editor')
    elif cmd[:1]==['ps']: print('diaries-reader' if 'stopped' not in fail else 'diaries-editor')
    elif cmd[:1]==['exec']:
        if cmd!=['exec','diaries-reader','sh']: sys.exit(99)
    elif cmd[:1]==['config'] and 'config' in fail: sys.exit(11)
    elif cmd[:1]==['pull'] and 'pull' in fail: sys.exit(12)
    elif cmd[:1]==['up'] and 'up' in fail: sys.exit(13)
    elif cmd[:1]==['down'] and 'down' in fail: sys.exit(14)
    elif cmd[:1] not in ['config','pull','up','down']: sys.exit(99)
elif args[0]=='inspect':
    if '-f' in args: print('true')
elif args[0]=='network': pass
elif args[0]=='exec':
    if args[-1]=='-t' and 'nginx-test' in fail: sys.exit(15)
    if args[-1]=='reload' and 'nginx-reload' in fail: sys.exit(16)
else: sys.exit(99)
'''
# A separate temporary sandbox for every scenario, with only a fake Docker on PATH.
cases = [
('start.sh','',0,False,True),('start.sh','config',11,False,False),('start.sh','pull',12,False,False),
('start.sh','up',13,True,False),('start.sh','nginx-test',1,True,False),('start.sh','nginx-reload',16,True,False),
('start.sh','up,down',13,True,False),('stop.sh','',0,True,False),('stop.sh','nginx-test',1,True,False),
('stop.sh','nginx-reload',1,True,False),('stop.sh','down',14,True,False),
('shell-prompt-reader.sh','',0,False,False),('shell-prompt-reader.sh','missing',1,False,False),('shell-prompt-reader.sh','stopped',1,False,False)]
for script, failure, rc, down, active in cases:
    with tempfile.TemporaryDirectory(prefix='0058-mock-') as tmp:
        root=Path(tmp); project=root/'project'; scripts=project/'scripts'; scripts.mkdir(parents=True)
        bindir=root/'bin'; bindir.mkdir(); docker=bindir/'docker'; docker.write_text(mock); docker.chmod(0o755)
        source=root/'route-source'; source.touch(); location=root/'route-active'
        (project/'compose.yaml').touch(); (project/'.env').touch(); log=root/'docker.log'
        values=dict(diaries_project_dir=str(project),diaries_frontend_mode='shared',diaries_shared_network_name='mock-network',diaries_shared_frontend_nginx_container_name='mock-nginx',diaries_shared_frontend_file=str(source),diaries_shared_frontend_location_file=str(location),diaries_shared_frontend_location_symlink_target=str(source))
        for name in ('start.sh','stop.sh','shell-prompt-reader.sh'):
            rendered=Environment(undefined=StrictUndefined,keep_trailing_newline=True).from_string((role/'templates/scripts'/ (name+'.j2')).read_text()).render(**values)
            target=scripts/name; target.write_text(rendered); target.chmod(0o700)
            subprocess.run(['bash','-n',str(target)],check=True)
        if script=='stop.sh': location.symlink_to(source)
        env=dict(os.environ,PATH=str(bindir)+':'+os.environ['PATH'],MOCK_LOG=str(log),MOCK_FAIL=failure)
        result=subprocess.run(['bash',str(scripts/script)],env=env,capture_output=True,text=True,timeout=15)
        calls=[json.loads(l) for l in log.read_text().splitlines()]
        downs=[a for a in calls if a[0]=='compose' and a[5:6]==['down']]
        assert result.returncode==rc,(script,failure,result.returncode,result.stdout,result.stderr,calls)
        assert bool(downs)==down,(script,failure,calls)
        assert all(a[5:]==['down','--remove-orphans'] for a in downs),calls
        assert location.is_symlink()==active,(script,failure)
        if script=='shell-prompt-reader.sh':
            execs=[a for a in calls if a[0]=='compose' and a[5:6]==['exec']]
            assert bool(execs)==(rc==0),calls
        if failure=='up,down': assert 'Startup cleanup failed' in result.stderr
        print(f'PASS: {script} / {failure or "success"} (exit {rc})')
print('PASS: All 14 simulated cases; no real Docker or production resources used')
