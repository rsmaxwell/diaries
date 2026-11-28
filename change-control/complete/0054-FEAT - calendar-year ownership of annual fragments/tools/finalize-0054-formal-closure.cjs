#!/usr/bin/env node
'use strict';
// 0054 formal closure. Run from the Windows Diaries parent checkout (Cygwin terminal).
// Preserves every file in the feature directory, including untracked evidence.
const fs = require('node:fs');
const path = require('node:path');
const cp = require('node:child_process');
const root = process.cwd();
const name54 = '0054-FEAT - calendar-year ownership of annual fragments';
const name53 = '0053-FEAT - date-oriented public Reader navigation';
const src = path.join(root,'change-control','in-progress',name54);
const dst = path.join(root,'change-control','complete',name54);
const f53 = path.join(root,'change-control','in-progress',name53);
function requireFile(p) { if(!fs.existsSync(p) || !fs.statSync(p).isFile()) throw Error('Missing required file: '+path.relative(root,p)); }
function replaceRequired(s,from,to,label) {if (!s.includes(from)) throw Error('Expected marker not found ('+label+'); refusing to change current local document'); return s.replace(from,to);}
function read(p){requireFile(p); return fs.readFileSync(p,'utf8');}
try {
  if(!fs.existsSync(path.join(root,'.git'))) throw Error('Run from the Diaries parent repository root (where .git exists)');
  if(!fs.existsSync(src)) throw Error('0054 in-progress directory missing; perhaps already moved');
  if(fs.existsSync(dst)) throw Error('0054 complete directory already exists; inspect before attempting move');
  for(const file of ['README.md','IMPLEMENTATION-STEPS.md',
    'reports/2026-11-28-step-3-final-acceptance-review.md',
    'reports/2026-11-28-formal-feature-closure-readiness.md',
    'reports/2026-11-28-production-cutover-acceptance.md',
    'reports/2026-11-28-calendar-year-contract-for-0053.md',
    'reports/2026-11-28-formal-feature-closure-approved.md',
    'evidence/step-3/production-before-0054.txt',
    'evidence/step-3/production-migration-0054.txt',
    'evidence/step-3/production-after-0054.txt',
    'evidence/step-3/production-mqtt-years-20261128-163809.png',
    'tests/verify-local-legacy-mqtt-convergence.cjs']) requireFile(path.join(src,file));
  const readme54 = path.join(src,'README.md');
  const steps54 = path.join(src,'IMPLEMENTATION-STEPS.md');
  const readme53 = path.join(f53,'README.md');
  const steps53 = path.join(f53,'IMPLEMENTATION-STEPS.md');
  const r54=read(readme54), s54=read(steps54), r53=read(readme53), s53=read(steps53);
  if(!s54.includes('**CLOSED — 2026-11-28, explicitly approved by the user.**')) throw Error('0054 Step 3 approved-closure marker missing');
  if(!r54.includes('**Steps 1, 2 and 3 CLOSED; 0054 feature closure pending separate approval.**')) throw Error('0054 readiness README not applied');
  if(!r53.includes('**OPEN — IN PROGRESS; BLOCKED ON 0054.**')) throw Error('0053 original blocked-status marker missing; inspect local changes');
  if(!s53.includes('**Status:** IN PROGRESS — implementation blocked until 0054-FEAT annual year-ownership is accepted.')) throw Error('0053 implementation status marker missing');
  const changes = new Map();
  let a = replaceRequired(r54,
    '- **Status:** IN PROGRESS — implementation and Steps 1–3 accepted 2026-11-28; formal feature closure pending',
    '- **Status:** COMPLETE — formally approved 2026-11-28; Steps 1–3 CLOSED', '0054 front status');
  a = replaceRequired(a,
    '**Steps 1, 2 and 3 CLOSED; 0054 feature closure pending separate approval.**',
    '**Steps 1, 2 and 3 CLOSED; formal 0054 feature closure APPROVED 2026-11-28.**', '0054 accepted status');
  a = replaceRequired(a,
    'Keep this feature in `in-progress` and retain the `mars` snapshot hold until **separate formal feature closure approval**. 0053 must not be declared unblocked solely on Step 3 closure.',
    'Formal 0054 feature closure was approved 2026-11-28 and the full feature directory moved to `complete`. **Retain the `mars` snapshot hold until a separate release decision.** 0053 is now unblocked but its own implementation and acceptance remain open.', '0054 closing paragraph');
  changes.set(readme54,a);
  let b=replaceRequired(s54,
    '**Formal 0054 feature closure remains separate and pending**; keep this feature under `in-progress` until that approval.',
    '**Formal 0054 feature closure APPROVED 2026-11-28**; move the complete feature directory to `change-control/complete/` while preserving all evidence. The 0053 prerequisite is satisfied.', '0054 step 3 footer');
  changes.set(steps54,b);
  let c=replaceRequired(r53,
    '- **Status:** IN PROGRESS — design reviewed 2026-11-27; implementation deferred until 0054 is accepted',
    '- **Status:** IN PROGRESS — 0054 prerequisite formally closed 2026-11-28; 0053 implementation unblocked, Step 1 OPEN', '0053 README status');
  c=replaceRequired(c,
    '- **Prerequisite:** 0054-FEAT (calendar-year ownership of annual fragments), implemented and accepted **before** 0053 implementation.',
    '- **Prerequisite:** 0054-FEAT (calendar-year ownership of annual fragments), **COMPLETE and formally accepted 2026-11-28**. Its contract is now the required 0053 baseline.', '0053 prerequisite');
  c=c.replaceAll('PREAMBLE/POSTAMBLE','PREAMBLE/EPILOGUE').replaceAll('preambles or postambles','preambles or epilogues').replaceAll('postambles afterward','epilogues afterward');
  c=replaceRequired(c,
    '**OPEN — IN PROGRESS; BLOCKED ON 0054.** Implement 0054 and accept its ownership/migration contract before implementing 0053. Then confirm route and annual-display decisions in Step 1.',
    '**OPEN — IN PROGRESS; UNBLOCKED following formal 0054 closure on 2026-11-28.** Confirm the current checked-out Reader baseline, URL/ordering decisions and the accepted year-owned PREAMBLE/EPILOGUE contract in 0053 Step 1 before implementing calendar-first navigation.', '0053 final status');
  changes.set(readme53,c);
  let d=replaceRequired(s53,
    '**Status:** IN PROGRESS — implementation blocked until 0054-FEAT annual year-ownership is accepted.',
    '**Status:** IN PROGRESS — 0054-FEAT formally complete 2026-11-28; implementation unblocked. 0053 Step 1 remains OPEN.', '0053 steps status');
  d=d.replaceAll('PREAMBLE/POSTAMBLE','PREAMBLE/EPILOGUE');
  changes.set(steps53,d);
  // No writing until every prerequisite and replacement is validated.
  console.log('=== Source repository ===');
  for (const args of [['branch','--show-current'],['rev-parse','HEAD'],['submodule','status'],['status','--short']]) {
    const a0 = args[0]==='branch'?['branch','--show-current']:args;
    console.log('$ git '+a0.join(' '));
    const result = cp.spawnSync('git',a0,{cwd:root,encoding:'utf8'});
    if(result.status!==0)throw Error('Git inspection failed: '+result.stderr);
    process.stdout.write(result.stdout);
  }
  console.log('=== Apply four validated document updates ===');
  for(const [p,contents] of changes) {fs.writeFileSync(p,contents); console.log('UPDATED '+path.relative(root,p));}
  fs.mkdirSync(path.dirname(dst),{recursive:true});
  fs.renameSync(src,dst);
  console.log('MOVED '+path.relative(root,src)+' -> '+path.relative(root,dst));
  console.log('=== Resulting Git status (no automatic staging or commit) ===');
  cp.execFileSync('git',['status','--short'],{cwd:root,stdio:'inherit'});
  console.log('PASS: 0054 formally archived in complete; 0053 marked unblocked, Step 1 open');
  console.log('NOTE: Snapshot hold 20261128-162013Z remains active; disposable DB untouched.');
} catch(e) { console.error('FAIL: '+e.message); process.exitCode=1; }
