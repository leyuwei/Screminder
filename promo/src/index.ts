import React from 'react';
import {registerRoot,Composition} from 'remotion';
import {Main} from './Main';
import {WordRelayFilmstrip} from '../reference/typography/word-relay-filmstrip/WordRelayFilmstrip';
import {OutroGroupPhotoLaunch} from '../reference/outro/outro-group-photo-launch/OutroGroupPhotoLaunch';
import {TOTAL} from './timeline';
registerRoot(()=>React.createElement(React.Fragment,null,React.createElement(Composition,{id:'ScreminderPromo',component:Main,width:1920,height:1080,fps:30,durationInFrames:TOTAL}),React.createElement(Composition,{id:'ReferenceFilmstrip',component:WordRelayFilmstrip,width:1920,height:1080,fps:30,durationInFrames:180}),React.createElement(Composition,{id:'ReferenceOutro',component:OutroGroupPhotoLaunch,width:1920,height:1080,fps:30,durationInFrames:145})));
