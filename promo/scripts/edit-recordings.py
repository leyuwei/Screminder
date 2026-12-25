from pathlib import Path
import subprocess,imageio_ffmpeg,json
ff=imageio_ffmpeg.get_ffmpeg_exe();root=Path('promo');raw=root/'capture/raw';out=root/'public/recordings'
def clip(src,start,length,dest,duration,crop=None):
 vf=[]
 if crop:vf.append('crop='+crop)
 vf+= [f'setpts={duration/length}*(PTS-STARTPTS)','fps=30','setsar=1']
 subprocess.run([ff,'-y','-ss',str(start),'-t',str(length),'-i',str(raw/(src+'.mov')),'-an','-vf',','.join(vf),'-c:v','libx264','-preset','fast','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(out/(dest+'.mp4'))],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
def join(parts,name):
 listing=out/(name+'.txt');listing.write_text(''.join(f"file '{p}.mp4'\n" for p in parts))
 subprocess.run([ff,'-y','-f','concat','-safe','0','-i',str(listing),'-c','copy',str(out/(name+'.mp4'))],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
clip('customize',5.5,3,'typing',2)
clip('customize',11.6,6.4,'size-theme',2)
clip('customize',20.5,8,'font-color',2)
join(['typing','size-theme','font-color'],'customize')
clip('phrases-language',29,4,'phrase-write',1.5)
clip('phrases-language',37.5,4,'phrase-save',1.5)
clip('phrases-language',45.5,3,'phrase-reuse',1.5)
join(['phrase-write','phrase-save','phrase-reuse'],'phrases')
# Window recordings include 56pt shadows at left and 38pt at top, captured at 2x.
clip('localization',18.5,5,'languages',4.5,'1860:1296:112:76')
print('Edited actual native app recordings, without audio.')
clip('power-lock',90.5,6.5,'awake',5,'1860:1296:112:76')
clip('power-lock',96,4,'lock',4,'1860:1296:112:76')
