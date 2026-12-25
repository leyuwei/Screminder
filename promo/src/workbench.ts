import {Main} from './Main';
import {SHOTS,CAPTIONS,TOTAL} from './timeline';
import {SCENES,Caption,TOKENS} from './scenes';
const headingSizes:Record<string,number>={hero:104,customize:104,themes:116,phrases:94,languages:104,awake:100,lock:96,outro:144};
const schema=(title:string,size:number)=>[{type:'textarea',key:'title',label:'Heading',default:title},{type:'color',key:'accent',label:'Accent color',default:TOKENS.accent},{type:'number',key:'fontSize',label:'Heading size',default:size,min:60,max:180}];
export const WORKBENCH={name:'Screminder · Full-screen reminders',fps:30,width:1920,height:1080,total:TOTAL,background:TOKENS.bg,revision:'2',original:Main,
 shots:SHOTS.map(s=>({...s,component:SCENES[s.id],props:{title:s.title,fontSize:headingSizes[s.id]},schema:schema(s.title,headingSizes[s.id]),cardId:s.id,cardName:s.label})),
 captions:CAPTIONS.map(c=>({...c,label:c.en,component:Caption,props:{en:c.en,zh:c.zh},schema:[{type:'text',key:'en',label:'English',default:''},{type:'text',key:'zh',label:'Chinese',default:''},{type:'number',key:'fontSize',label:'English size',default:78,min:56,max:100},{type:'color',key:'accent',label:'Chinese color',default:TOKENS.accent}],cardId:'bilingual-caption',cardName:'Bilingual captions'})),transitions:[],overlays:[],sfx:[],bgm:[],order:['transitions','captions','overlays']};
