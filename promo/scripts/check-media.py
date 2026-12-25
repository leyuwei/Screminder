from pathlib import Path
import subprocess,json,os
from PIL import Image,ImageDraw
import imageio_ffmpeg
root=Path(__file__).resolve().parents[1];os.chdir(root)
f=imageio_ffmpeg.get_ffmpeg_exe();qa=Path('out/qa');qa.mkdir(exist_ok=True)
raw=subprocess.check_output([f,'-hide_banner','-loglevel','error','-i','out/Screminder.mp4','-vf','fps=2,scale=480:270','-f','rawvideo','-pix_fmt','rgb24','-'])
for half in range(2):
 sheet=Image.new('RGB',(1920,3000),'#dedee6');d=ImageDraw.Draw(sheet)
 for j in range(40):
  i=half*40+j;piece=raw[i*480*270*3:(i+1)*480*270*3]
  im=Image.frombytes('RGB',(480,270),piece)
  x=j%4*480;y=j//4*300
  sheet.paste(im,(x,y+26));d.text((x+10,y+7),f'{i/2:.1f}s / f{i*15}',fill='black')
 sheet.save(qa/f'film-{half+1}.jpg',quality=94)
key={60:'hero',220:'custom',380:'themes1',440:'themes2',480:'themes3',575:'phrases',720:'languages',820:'awake-idle',855:'awake',1005:'lock',1080:'outro-flight',1160:'outro'}
for frame,name in key.items():
 subprocess.run([f,'-hide_banner','-loglevel','error','-y','-i','out/Screminder.mp4','-vf',f'select=eq(n\,{frame})','-fps_mode','passthrough','-frames:v','1',str(qa/(name+'.png'))],check=True)
probe=root/'node_modules/@remotion/compositor-darwin-arm64/ffprobe'
env={**os.environ,'DYLD_LIBRARY_PATH':str(probe.parent)}
p=json.loads(subprocess.check_output([str(probe),'-v','error','-count_frames','-show_streams','-show_format','-of','json','out/Screminder.mp4'],env=env))
assert len(p['streams'])==1,p['streams']
v=p['streams'][0];assert (v['codec_name'],v['width'],v['height'],v['r_frame_rate'],int(v['nb_read_frames']))==('h264',1920,1080,'30/1',1200)
assert abs(float(p['format']['duration'])-40)<.05
report={'mp4':{'seconds':p['format']['duration'],'codec':v['codec_name'],'width':v['width'],'height':v['height'],'fps':v['r_frame_rate'],'frames':v['nb_read_frames'],'audio':False,'bytes':Path('out/Screminder.mp4').stat().st_size}}
if Path('out/Screminder.gif').exists():
 gif=Image.open('out/Screminder.gif');duration=0
 for i in range(gif.n_frames):
  gif.seek(i);duration+=gif.info.get('duration',0)
 assert gif.size==(960,540)
 assert 39900<=duration<=40100,duration
 report['gif']={'size':gif.size,'frames':gif.n_frames,'milliseconds':duration,'loop':gif.info.get('loop'),'bytes':Path('out/Screminder.gif').stat().st_size}
Path('out/media-check.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
