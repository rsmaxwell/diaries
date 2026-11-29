# 0053-FEAT Step 3 — Physical diary name heading typography

The Reader manuscript viewer shows the selected physical Diary name above the scanned page name.

Requested adjustment: style the physical Diary name like the page/image name immediately beneath it, rather than using the small uppercase eyebrow styling.

Changes:
- `month-reader.peb`: render `data-diary-name` as an h2, matching the existing page name h2.
- `diaries.css`: reduce vertical separation between the two headings without affecting other controls.

The JavaScript `data-diary-name` update hook remains unchanged. No navigation or model changes.

Verification: source substitution and ZIP integrity inspected. Windows build/browser confirmation pending.
