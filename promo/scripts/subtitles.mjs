import fs from 'node:fs';
import {SHOTS,CAPTIONS} from '../src/timeline.ts';
const stamp=(f)=>{const ms=Math.round(f/30*1000);return `${String(Math.floor(ms/3600000)).padStart(2,'0')}:${String(Math.floor(ms/60000)%60).padStart(2,'0')}:${String(Math.floor(ms/1000)%60).padStart(2,'0')},${String(ms%1000).padStart(3,'0')}`};
for(const lang of ['en','zh','bilingual'])fs.writeFileSync(`out/Screminder.${lang}.srt`,CAPTIONS.map((c,i)=>`${i+1}\n${stamp(c.from)} --> ${stamp(c.from+c.duration)}\n${lang==='bilingual'?c.en+'\n'+c.zh:c[lang]}\n`).join('\n'));
fs.writeFileSync('out/timeline.json',JSON.stringify({fps:30,shots:SHOTS,captions:CAPTIONS,audio:[]},null,2));
