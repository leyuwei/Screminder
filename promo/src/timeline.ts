export const SHOTS = [
 {id:'hero',label:'Full-screen reminder',from:0,duration:150,title:'Screminder'},
 {id:'customize',label:'Recorded customization',from:150,duration:180,title:'Make it\nyours.'},
 {id:'themes',label:'Background filmstrip',from:330,duration:180,title:'Your mood.'},
 {id:'phrases',label:'Recorded saved phrases',from:510,duration:135,title:'Save it.\nSay it again.'},
 {id:'languages',label:'Recorded language switch',from:645,duration:135,title:'Feels like\nhome.'},
 {id:'awake',label:'Recorded Keep awake',from:780,duration:150,title:'Stay seen.\nKeep awake.'},
 {id:'lock',label:'Lock-screen options',from:930,duration:120,title:'Lock screen.\nWith care.'},
 {id:'outro',label:'Screminder launch',from:1050,duration:150,title:'Screminder'},
] as const;
export const TOTAL=1200;
export const CAPTIONS=[
 {id:'fullscreen',from:0,duration:150,en:'Full screen. Every connected display.',zh:'全屏提醒，覆盖每一块相连的屏幕。'},
 {id:'custom',from:150,duration:180,en:'Your font. Your size. Your color.',zh:'字体、字号与颜色，都由你决定。'},
 {id:'backgrounds',from:330,duration:180,en:'12 backgrounds. Plus photos and color.',zh:'12 款默认背景，也能自选照片与纯色。'},
 {id:'saved',from:510,duration:135,en:'Save your phrases. Reuse in a moment.',zh:'保存常用语，下次一键调用。'},
 {id:'locales',from:645,duration:135,en:'Seven languages. One quick switch.',zh:'七种界面语言，轻松切换。'},
 {id:'awake',from:780,duration:70,en:'Prevent idle sleep and screen savers.',zh:'防止闲置睡眠与屏幕保护。'},
 {id:'remote',from:850,duration:80,en:'Power requests persist after disconnect.*',zh:'开启保持唤醒后，远程断开仍持续请求。'},
 {id:'wallpaper',from:930,duration:120,en:'Optional lock-screen wallpaper.',zh:'可选锁屏壁纸，显示效果由 macOS 决定。'},
] as const;
export const SFX:never[]=[];
export const TRANSITIONS:never[]=[];
