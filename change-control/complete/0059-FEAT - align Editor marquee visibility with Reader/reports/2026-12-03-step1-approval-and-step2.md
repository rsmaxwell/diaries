# 0059 — Step 1 closure and Step 2 implementation

User approved the interaction contract on 2026-12-03 after reviewing the Windows baseline. Parent 88cf3eb, Editor d9046b9, Reader 42c865b, Responder 0a1b6d7. Prerequisite closure commits: 338fdbe, db63969, 8290f70, cb8f625. See evidence/2026-12-03-step1-baseline.txt and prior source review. Step 1 closed; no production release authorised.

Step 2 changes four Editor viewer files only. Default current; tab-local Editor-specific session preference; clear cutouts for visible regions; Reader dimming and secondary outlines; no dimming without same-page selection. Hidden secondary regions are not hit targets. Existing selected-region edit priority is preserved; selected region also wins overlapping ordinary hit tests. Secondary keyboard activation uses existing navigation. Show all fits page, as Reader does. No Reader, Responder, MQTT, pipeline or Playbooks changes.

Focused class tests added for persistence, mode, same-page filtering, hit-testing, no selection/no image/zero regions and keyboard activation. Angular template compilation, unit execution, browser rendering and edit/lock regressions remain pending. Do not close Step 2 before verification.
