import React from 'react';
import {AbsoluteFill,Sequence} from 'remotion';
import {SHOTS,CAPTIONS} from './timeline';
import {SCENES,Caption,TOKENS} from './scenes';
export const Main:React.FC=()=> <AbsoluteFill style={{background:TOKENS.bg}}>{SHOTS.map(s=>{const C=SCENES[s.id];return <Sequence key={s.id} from={s.from} durationInFrames={s.duration}><AbsoluteFill style={{opacity:1,transform:"translate(0px, 0px) scale(1)"}}><C title={s.title}/></AbsoluteFill></Sequence>})}{CAPTIONS.map(c=><Sequence key={c.id} from={c.from} durationInFrames={c.duration}><AbsoluteFill style={{opacity:1,transform:"translate(0px, 0px) scale(1)"}}><Caption en={c.en} zh={c.zh}/></AbsoluteFill></Sequence>)}</AbsoluteFill>;
