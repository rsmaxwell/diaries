#!/usr/bin/env python3
"""0062: audit, migrate and verify the controller key store without logging secrets."""
import argparse, os, pathlib, re, stat, subprocess, tempfile, sys
ROOT=pathlib.Path.home()/ 'ansible-controller/playbooks'
KEYS=ROOT/'files/keys'
VAULT=b'$ANSIBLE_VAULT;'
PRIVATE=re.compile(rb'^-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----\r?\n')
META={'authorized_keys','known_hosts','config'}
def fail(msg): raise RuntimeError(msg)
def command(args, **kw):
    p=subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, **kw)
    if p.returncode: fail('Command failed: '+str(args[0])+' (exit '+str(p.returncode)+')')
    return p.stdout

def decrypt(path,pw):
    return command(['ansible-vault','decrypt','--vault-password-file',str(pw),'--output','-',str(path)])
def tree(root):
    if not root.is_dir() or root.is_symlink(): fail('Invalid key directory')
    result={}
    for p in sorted([root,*root.rglob('*')]):
        st=p.lstat()
        if p.is_symlink() or not (stat.S_ISDIR(st.st_mode) or stat.S_ISREG(st.st_mode)): fail('Unexpected entry: '+str(p.relative_to(root)))
        if st.st_uid!=os.getuid() or st.st_mode & 0o077: fail('Unsafe ownership/mode: '+str(p.relative_to(root)))
        if p.is_dir(): continue
        if st.st_nlink!=1: fail('Hard-linked file: '+str(p.relative_to(root)))
        result[p.relative_to(root)]=p
    if not result: fail('Empty key tree')
    return result

def classify(p,data):
    if data.startswith(VAULT): return 'encrypted'
    if PRIVATE.match(data): return 'private'
    if p.name.endswith('.pub') and data.startswith((b'ssh-',b'ecdsa-',b'sk-')): return 'public'
    if p.name in META and b'PRIVATE KEY-----' not in data: return 'metadata'
    fail('Unrecognised file: '+str(p))

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('action',choices=['audit','encrypt','verify','compare-backup']); ap.add_argument('backup',nargs='?',type=pathlib.Path); ap.add_argument('--password-file',type=pathlib.Path,default=pathlib.Path.home()/'.vault_pass.txt'); a=ap.parse_args()
    os.umask(0o077)
    pw=a.password_file; st=pw.lstat()
    if not stat.S_ISREG(st.st_mode) or st.st_uid!=os.getuid() or st.st_mode & 0o077: fail('Vault password file must be owned by operator and private')
    if command(['git','-C',str(ROOT),'ls-files','--','files/keys/']).strip(): fail('Keys tracked by Git')
    entries=tree(KEYS); kinds={}; stages=[]
    try:
        for rel,p in entries.items():
            command(['git','-C',str(ROOT),'check-ignore','-q','--',str(p)])
            data=p.read_bytes(); kind=classify(rel,data); kinds[rel]=kind
            if kind=='encrypted' and not PRIVATE.match(decrypt(p,pw)): fail('Vault content is not a private key: '+str(rel))
            print(kind,rel)
            if a.action=='encrypt' and kind=='private':
                fd,name=tempfile.mkstemp(prefix='.0062-vault-',dir=p.parent); os.close(fd); q=pathlib.Path(name); stages.append((p,q,data))
                command(['ansible-vault','encrypt','--vault-password-file',str(pw),'--output',str(q),str(p)])
                q.chmod(0o600)
                if not q.read_bytes().startswith(VAULT) or decrypt(q,pw)!=data: fail('Encryption round trip mismatch: '+str(rel))
        if a.action=='encrypt':
            for p,q,data in stages:
                if p.read_bytes()!=data: fail('Source changed during conversion: '+str(p.relative_to(KEYS)))
            for p,q,data in stages: os.replace(q,p)
        if a.action!='audit':
            for rel,p in entries.items():
                kind=classify(rel,p.read_bytes())
                if kind=='private': fail('Plaintext private key remains: '+str(rel))
                if kind=='encrypted' and not PRIVATE.match(decrypt(p,pw)): fail('Invalid decrypted key: '+str(rel))
        if a.action=='compare-backup':
            if not a.backup: fail('Specify restored keys directory')
            if a.backup.resolve()==KEYS.resolve(): fail('Backup must be independently restored')
            other=tree(a.backup)
            if set(other)!=set(entries): fail('Backup file set differs')
            for rel,p in entries.items():
                q=other[rel]
                if p.read_bytes()!=q.read_bytes(): fail('Backup bytes differ: '+str(rel))
                if classify(rel,q.read_bytes())=='encrypted' and decrypt(q,pw)!=decrypt(p,pw): fail('Backup decrypt mismatch: '+str(rel))
        print('PASS:',a.action, 'files=',len(entries),'converted=',len(stages))
    finally:
        for _,q,_ in stages: q.unlink(missing_ok=True)
if __name__=='__main__':
    try: main()
    except Exception as e:
        print('FAIL:',e,file=sys.stderr); sys.exit(1)
