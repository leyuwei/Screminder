from pathlib import Path
from PIL import Image,ImageDraw
import subprocess,imageio_ffmpeg
ff=imageio_ffmpeg.get_ffmpeg_exe()
for name in ['customize','phrases-language','languages-awake']:
 folder=Path('promo/capture/raw')/name;folder.mkdir(exist_ok=True)
 subprocess.run([ff,'-y','-i',f'promo/capture/raw/{name}.mov','-vf','fps=1/3,scale=465:324',str(folder/'%03d.png')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=True)
 files=sorted(folder.glob('*.png'));out=Image.new('RGB',(465*4,350*((len(files)+3)//4)), '#e9e6fb');d=ImageDraw.Draw(out)
 for i,p in enumerate(files):
  x=i%4*465;y=i//4*350;out.paste(Image.open(p),(x,y));d.text((x+12,y+328),f'{name} · {i*3+1.5:.1f}s',fill='#18223c')
 out.save(f'promo/capture/{name}-contact.jpg')
