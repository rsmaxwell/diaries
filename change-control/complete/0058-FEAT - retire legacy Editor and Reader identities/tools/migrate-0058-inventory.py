#!/usr/bin/env python3
"""0058: rename inventory keys and account names, retaining passwords. Run on mango."""
import os, re, subprocess, tempfile
from pathlib import Path
root=Path.home()/"ansible-controller/inventory"
plain=root/"host_vars/pluto/diaries.yaml"
vault=root/"host_vars/pluto/vault.yaml"
args=["--vault-password-file",str(Path.home()/".vault_pass.txt")]
keys={"mosquitto_client_user":"mosquitto_editor_user","mosquitto_client_password":"mosquitto_editor_password","mosquitto_web_user":"mosquitto_reader_user","mosquitto_web_password":"mosquitto_reader_password","vault_mosquitto_client_password":"vault_mosquitto_editor_password","vault_mosquitto_web_password":"vault_mosquitto_reader_password"}
def run(a, **kw):
    return subprocess.run(a, cwd=root, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, **kw).stdout
def rewrite(data, pairs):
    for old,new in pairs.items():
        pattern=rb"(?<![A-Za-z0-9_])"+old.encode()+rb"(?![A-Za-z0-9_])"
        data=re.sub(pattern,new.encode(),data)
    return data
def main():
    if run(["git","status","--porcelain"]):
        raise RuntimeError("Inventory working tree must be clean before migration")
    original=plain.read_bytes()
    encrypted=vault.read_bytes()
    decrypted=run(["ansible-vault","view",*args,str(vault)])
    for key in list(keys)[:4]:
        if not re.search(rb"(?m)^\s*"+key.encode()+rb"\s*:",original):
            raise RuntimeError("Expected inventory key absent: "+key)
    for key in list(keys)[4:]:
        if not re.search(rb"(?m)^\s*"+key.encode()+rb"\s*:",decrypted):
            raise RuntimeError("Expected Vault key absent: "+key)
    updated=rewrite(original,keys)
    for old,new in [(b"diaries-client",b"diaries-editor"),(b"diaries-web",b"diaries-reader")]:
        updated=re.sub(rb"(?m)^(\s*mosquitto_(?:editor|reader)_user\s*:\s*['\"]?)"+old+rb"(?=['\"]?\s*(?:#|$))",lambda m:m.group(1)+new,updated)
    new_secret=decrypted
    for k,v in keys.items():
        if k.startswith("vault_"):
            new_secret=re.sub(rb"(?m)^(\s*)"+k.encode()+rb"(?=\s*:)",lambda m:m.group(1)+v.encode(),new_secret)
    # Only ciphertext is persisted. Verify round trip before replacing files.
    with tempfile.TemporaryDirectory(dir=vault.parent) as tmp:
        dest=Path(tmp)/"vault.yaml"
        run(["ansible-vault","encrypt",*args,"--output",str(dest),"-"],input=new_secret)
        if run(["ansible-vault","view",*args,str(dest)])!=new_secret:
            raise RuntimeError("Vault round-trip failed")
        os.chmod(dest,vault.stat().st_mode & 0o777)
        try:
            os.replace(dest,vault)
            plain.write_bytes(updated)
        except BaseException:
            vault.write_bytes(encrypted); plain.write_bytes(original); raise
    print("PASS: inventory and Vault variable names migrated; passwords unchanged")
if __name__=="__main__":
    try: main()
    except Exception as exc:
        print("FAIL: migration stopped ("+type(exc).__name__+"); inspect repository status without displaying secret values")
        raise SystemExit(1)
