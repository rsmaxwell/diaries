#!/usr/bin/env python3
"""0063-DEF source and sandbox checks; no Kubernetes, credentials or network.

Use --reader/--responder for Windows sibling checkouts, --playbooks on mango.
"""
import argparse
import os
from pathlib import Path
import re
import subprocess
import tempfile


def require(condition, description):
    if not condition:
        raise AssertionError(description)
    print('PASS:', description)


def bash_syntax(path):
    subprocess.run(['bash', '-n', str(path)], check=True)
    require(True, f'bash -n: {path.name}')


def check_pipeline(root, component):
    content = (root / 'Jenkinsfile').read_text()
    home = f'/home/gradle/.gradle-{component}'
    require(f"GRADLE_USER_HOME = '{home}'" in content, f'{component} distinct root')
    require('disableConcurrentBuilds()' in content, f'{component} same-branch serialization')
    require('sha256sum' in content and 'branches/${branch_key}' in content,
            f'{component} persistent branch isolation')
    require('gradle.properties' in content, f'{component} branch properties copied')
    pod = (root / 'KubernetesPod.yaml').read_text()
    require('claimName: gradle-pvc' in pod and 'mountPath: /home/gradle' in pod,
            f'{component} existing PVC still mounted')

    # Exercise the *actual Jenkinsfile shell selection*, without running Gradle.
    block = re.search(r'              if \[ "\$\{BRANCH_NAME:-main\}" != main \]; then\n(.*?)\n              fi',
                      content, re.S)
    require(block is not None, f'{component} shell branch block found')
    shell = 'set -eu\nif [ "${BRANCH_NAME:-main}" != main ]; then\n' + \
            block.group(1) + '\nfi\nprintf "%s" "$GRADLE_USER_HOME"'
    with tempfile.TemporaryDirectory(prefix='0063-branches-') as tmp:
        base = Path(tmp) / 'cache'
        base.mkdir()
        (base / 'gradle.properties').write_text('testMode=true\n')
        output = []
        for branch in ('main', 'feature/example', 'feature/different', 'feature/example'):
            env = dict(os.environ, GRADLE_USER_HOME=str(base), BRANCH_NAME=branch)
            p = subprocess.run(['sh', '-c', shell], env=env, check=True,
                               capture_output=True, text=True)
            output.append(Path(p.stdout))
        require(output[0] == base, f'{component} main uses base cache')
        require(output[1] != output[2] and output[1] == output[3],
                f'{component} other branch homes are distinct and stable')
        for path in output[1:3]:
            require((path / 'gradle.properties').read_text() == 'testMode=true\n',
                    f'{component} managed properties copied securely')
            require((path / 'gradle.properties').stat().st_mode & 0o777 == 0o600,
                    f'{component} branch properties mode 0600')


def check_playbooks(root):
    builder = root / 'roles/builder'
    setup = builder / 'files/sync/files/setup-gradle-home.sh'
    provision = builder / 'files/sync/scripts/provision-gradle-homes.sh'
    create = builder / 'files/sync/scripts/create.sh'
    upgrade = builder / 'files/sync/scripts/upgrade.sh'
    copy = builder / 'tasks/copy.yaml'
    for file in (setup, provision, create, upgrade):
        bash_syntax(file)
    for file in (create, upgrade):
        require('./scripts/provision-gradle-homes.sh' in file.read_text(),
                f'{file.name} installs Gradle homes')
    require('files/gradle.properties", mode: \'0600\'' in copy.read_text(),
            'Ansible renders credential-bearing properties as 0600')
    src = setup.read_text()
    require('for name in .gradle .gradle-reader .gradle-responder' in src,
            'existing and new homes provisioned')
    require('mv -f -- "$tmpfile" "$directory/gradle.properties"' in src,
            'properties installed by atomic rename')
    require('original_replicas=' in provision.read_text() and
            'scaled_up=true' in provision.read_text(),
            'helper original scale preserved')
    require('rm -f /root/gradle.properties' in provision.read_text(),
            'temporary pod credential cleanup present')

    # Run real setup algorithm under a disposable directory, replacing only
    # the fixed Kubernetes path and privileged ownership with current UID/GID.
    with tempfile.TemporaryDirectory(prefix='0063-home-') as tmp:
        home = Path(tmp) / 'gradle'
        (home / '.gradle/caches').mkdir(parents=True)
        (home / '.gradle/caches/keep').write_text('legacy')
        credential = Path(tmp) / 'gradle.properties'
        credential.write_text('testMode=first\n')
        sandbox_script = Path(tmp) / 'setup.sh'
        content = src.replace('home=/home/gradle', f'home={home}')
        require(content != src, 'sandbox path substitution applies')
        # Real helper runs as root; sandbox must also work without privileges.
        # Remove only the ownership flags in the disposable test copy.
        content = content.replace('-o 1000 -g 1000 ', '')
        sandbox_script.write_text(content)
        for iteration in ('first', 'second'):
            credential.write_text(f'testMode={iteration}\n')
            subprocess.run(['bash', str(sandbox_script), str(credential)],
                           check=True, capture_output=True, text=True)
            for name in ('.gradle', '.gradle-reader', '.gradle-responder'):
                file = home / name / 'gradle.properties'
                require(file.read_text() == f'testMode={iteration}\n',
                        f'{name} idempotent managed properties: {iteration}')
                require(file.stat().st_mode & 0o777 == 0o600,
                        f'{name} properties stay 0600: {iteration}')
        require((home / '.gradle/caches/keep').read_text() == 'legacy',
                'existing Gradle cache retained')
        require((home / '.gradle-reader').stat().st_mode & 0o777 == 0o700 and
                (home / '.gradle-responder').stat().st_mode & 0o777 == 0o700,
                'new Gradle homes mode 0700')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--reader', type=Path)
    parser.add_argument('--responder', type=Path)
    parser.add_argument('--playbooks', type=Path)
    args = parser.parse_args()
    if not (args.reader or args.responder or args.playbooks):
        parser.error('Specify at least one of --reader, --responder, --playbooks')
    if args.reader:
        check_pipeline(args.reader, 'reader')
    if args.responder:
        check_pipeline(args.responder, 'responder')
    if args.playbooks:
        check_playbooks(args.playbooks)
    print('PASS: all requested 0063-DEF sandbox checks')


if __name__ == '__main__':
    main()
