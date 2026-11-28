#!/usr/bin/env node
'use strict';
// 0054 isolated local published-smoke retained-topic reconciliation test.
// Requires existing diaries-client/node_modules/mqtt; never echoes credentials.
const cp = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const process = require('node:process');
const mqtt = require(path.resolve('diaries-client/node_modules/mqtt'));

const container = 'diaries-published-smoke-responder';
const broker = 'diaries-published-smoke-mqtt';
const canonical = 'diaries/years/1828/preamble/1';
const legacy = 'diaries/years/1/1828/preamble/1';
const fragmentId = 1;
const outputDir = 'change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments/evidence/step-3';
const stamp = new Date().toISOString().replace(/[-:]/g,'').replace(/\..+/,'Z');
fs.mkdirSync(outputDir, {recursive:true});
const output = path.join(outputDir, `local-legacy-mqtt-convergence-${stamp}.txt`);
const lines=[];
const write = line => { const s=String(line); lines.push(s); console.log(s); fs.writeFileSync(output, lines.join('\n')+'\n'); };
function docker(...args) { return cp.execFileSync('docker',args,{encoding:'utf8',timeout:30000,stdio:['ignore','pipe','pipe']}).trim(); }
function guard() {
  const running = n => docker('inspect','-f','{{.State.Running}}',n)==='true';
  if (!running(container)||!running(broker)) throw Error('Required local published-smoke containers not running');
  if (!docker('inspect','-f','{{.Config.Image}}',container).endsWith(':0.0.9-build-88')) throw Error('Unexpected local Responder release');
  const port = docker('port',broker,'1883/tcp').split('\n')[0].trim();
  const match=port.match(/:(\d+)$/); if (!match) throw Error('Could not determine broker host port');
  return Number(match[1]);
}
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function waitHealth() {
  for(let i=0;i<80;i++) {
    let state = docker('inspect','-f','{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}',container);
    if (state==='healthy') return;
    if(state==='unhealthy'||state==='exited') throw Error(`Responder is ${state}`);
    await sleep(2000);
  }
  throw Error('Responder did not become healthy');
}
async function retained(client,topic,timeout=2500) {
  const records=[];
  const handler=(name,payload,packet)=>{if(name===topic&&packet.retain&&payload.length) records.push(payload.toString('utf8'));};
  client.on('message',handler);
  try {
    await new Promise((resolve,reject)=>client.subscribe(topic,{qos:1},err=>err?reject(err):resolve()));
    await sleep(timeout);
    await new Promise((resolve,reject)=>client.unsubscribe(topic,err=>err?reject(err):resolve()));
  } finally {client.removeListener('message',handler);}
  return records;
}
async function publish(client,topic,payload) {
  await new Promise((resolve,reject)=>client.publish(topic,payload,{qos:1,retain:true},err=>err?reject(err):resolve()));
}
async function main() {
  write(`Evidence: ${output}`);
  const port=guard();
  write(`Local broker: ${broker} on host port ${port}; responder: ${container}`);
  write(`Legacy topic: ${legacy}`);
  write(`Canonical topic: ${canonical}`);
  // Read the responder's already-mounted configuration, only in memory.
  const config=JSON.parse(docker('exec',container,'cat','/config/responder.json'));
  const user=config?.mqtt?.user;
  if(!user?.username||!user?.password) throw Error('MQTT credentials not found in existing local responder configuration');
  const client=mqtt.connect(`mqtt://127.0.0.1:${port}`,{
    protocolVersion:5,clientId:`0054-retained-check-${process.pid}`,
    username:user.username,password:user.password,clean:true,reconnectPeriod:0,connectTimeout:10000
  });
  await new Promise((resolve,reject)=>{client.once('connect',resolve);client.once('error',reject);});
  let seeded=false;
  try {
    const initial=await retained(client,canonical);
    if(initial.length!==1) throw Error(`Expected one retained canonical payload, got ${initial.length}`);
    const data=JSON.parse(initial[0]);
    if(data.id!==fragmentId||data.year!==1828||data.placement!=='PREAMBLE'||data.diaryId!=null) throw Error('Canonical payload is not expected 0054 annual Fragment 1');
    const existing=await retained(client,legacy);
    if(existing.length) throw Error('Legacy topic already has retained data; refuse to overwrite user data');
    write('PASS: canonical annual Fragment 1 retained, legacy topic initially absent');
    await publish(client,legacy,initial[0]); seeded=true;
    if((await retained(client,legacy)).length!==1) throw Error('Legacy seed did not become retained');
    write('PASS: deliberately seeded one obsolete local retained annual topic');
    for(let i=1;i<=2;i++) {
      const since=new Date().toISOString();
      docker('restart',container);
      await waitHealth();
      // Startup readiness may become healthy shortly before logs or client subscriber receive is settled.
      let absent=false;
      for(let j=0;j<6;j++) {
        if((await retained(client,legacy,1200)).length===0) {absent=true;break;}
        await sleep(1000);
      }
      if(!absent) throw Error(`Legacy retained topic still present after restart ${i}`);
      if((await retained(client,canonical,1500)).length!==1) throw Error(`Canonical retained topic missing after restart ${i}`);
      if(i===1) seeded=false; // Responder has removed the test-only orphan.
      const logResult=cp.spawnSync('docker',['logs','--since',since,container],{encoding:'utf8',timeout:30000});
      if(logResult.status!==0) throw Error(`Cannot inspect Responder logs after restart ${i}`);
      const logs=(logResult.stdout||'')+'\n'+(logResult.stderr||'');
      if(/\s(ERROR|FATAL)\s/.test(logs)) throw Error(`Responder reported ERROR/FATAL after restart ${i}`);
      if(i===1 && !logs.includes(`removeOrphanEntries: removing: topic: ${legacy}`))
        throw Error('Broker deletion observed, but expected orphan-removal log was not found');
      write(`PASS: restart ${i} healthy; legacy retained topic absent; canonical topic retained; no ERROR/FATAL`);
    }
    write('PASS: local legacy-topic tombstone and second-restart convergence verified');
  } finally {
    if(seeded) {
      // Safety cleanup when a test assertion fails after creating the synthetic topic.
      await publish(client,legacy,Buffer.alloc(0));
      write('CLEANUP: removed synthetic legacy topic after incomplete test (test is NOT accepted)');
    }
    await new Promise(resolve=>client.end(true,{},resolve));
  }
}
main().catch(err=>{write(`FAIL: ${err.message}`);process.exitCode=1;});
