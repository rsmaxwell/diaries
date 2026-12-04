# 0068 Step 1 approval and Step 2 implementation

Baseline 2026-12-04: parent 88cf3eb06937547cb08eb715dfcd31266cc3c8bb; Reader 42c865b3354088ef0e4074020cfe9eac8aeb939b clean; Responder 0a1b6d7ff1a43a7ea3d396bc72e421b576fa52ab clean; Editor d9046b902f4d92d15cd4ac12bcc5ffedef1d3aa8 with four expected 0059 modifications. 0068 unique; personal configuration exists, contents not inspected. User approved Step 1 design on 2026-12-04.

Step 2: remove optional MQTT credential fields from JSON tree before mapping AppConfig; atomic environment precedence; reject non-string credential fields even if overridden; redact both username and password in diagnostic representations; suppress parser details and reject duplicate keys and trailing tokens; preserve strict mapping and existing default. Windows launcher delegates credential resolution to Reader. Tracked JSON templates unchanged. No Editor, Responder or infrastructure changes.

Verification: ZIP integrity and source review; standalone credentials class smoke check. Full Java 25 Gradle compilation/tests pending on Windows; container only Java 21 and no Gradle dependencies. No deployment or commit performed.
