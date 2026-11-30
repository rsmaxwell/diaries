# Step 1 — GitHub read-only verification (2026-11-30)

Connected GitHub repository metadata and the `main` branch endpoint were checked for all four repository identities. This is read-only verification, **not** a repository rename.

| Repository | GitHub repository ID | `main` HEAD | Admin permission | Status |
| --- | --- | --- | --- | --- |
| rsmaxwell/diaries-client | 838955947 | 2bc3c38c34c4173dc5d650605eb8a7c4e01b7ab3 | true | public, not archived; main unprotected |
| rsmaxwell/diaries-web | 1353301708 | 78af4ee72809dc2972f828a2458006ccfafa521d | true | public, not archived; main unprotected |
| rsmaxwell/diaries-client-pipeline | 1193482534 | 60f6aa21315608291a5ad364aad5a76b793d2564 | true | public, not archived; main unprotected |
| rsmaxwell/diaries-web-pipeline | 1353856292 | 6eaf3144a325bff230c6a3568a7cfb9f609565be | true | public, not archived; main unprotected |

All four default branches are `main`. Existing Windows submodule revisions match both GitHub source heads. Repository administrator permissions are available to the connected GitHub account, but no repository settings were modified.

Remaining Step 1: inspect live Jenkins jobs/SCM/history without displaying secrets; capture manual design approval. Jenkins Kubernetes inspection script in `tools/step-01-verify-jenkins.sh`; run from Windows Cygwin at Diaries repository root. Results are evidence, not automatic acceptance.
