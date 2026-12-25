from pathlib import Path
import subprocess,os,imageio_ffmpeg
os.chdir(Path(__file__).resolve().parents[1])
subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-hide_banner','-loglevel','error','-y','-i','out/Screminder.mp4','-filter_complex','[0:v]fps=12,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a','-loop','0','out/Screminder.gif'],check=True)
