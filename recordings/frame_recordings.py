"""Place the captured animations inside the saved phone bezel, at Reel dimensions."""
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parent.parent
assets = root / 'recordings/assets'
raw = root / 'recordings/2026-09-28/raw'
destination = root / 'content/instagram/ready/framed'
destination.mkdir(parents=True, exist_ok=True)
jobs = [
    (raw / '01-add-to-cart-screen-recording.mp4', '01-add-to-cart-framed.mp4', 3.4),
    (raw / '02-vinyl-screen-recording.mp4', '02-vinyl-record-player-framed.mp4', 1.55),
    (raw / '03-portal-screen-recording.mp4', '03-portal-navigation-framed.mp4', 2.25),
    (raw / '04-rain-screen-recording.mp4', '04-rain-to-flower-framed.mp4', 1.55),
    (root / 'recordings/2026-10-27/05-airdrop-screen-recording-v2.mp4',
     '05-airdrop-transfer-framed.mp4', 1.2),
]
filters = (
    '[0:v]setpts=PTS-STARTPTS,scale=744:1618,fps=60,format=rgb24[screen];'
    '[1:v]format=gray[mask];[screen][mask]alphamerge[rounded];'
    '[2:v]fps=60,format=rgb24[bg];'
    '[bg][rounded]overlay=168:151:shortest=1,format=yuv420p[out]'
)
for source, filename, start in jobs:
    output = destination / filename
    if not output.exists():
        print('Rendering ' + filename, flush=True)
        subprocess.run([
            'ffmpeg', '-y', '-v', 'error', '-ss', str(start), '-i', str(source),
            '-loop', '1', '-framerate', '1', '-i', str(assets / 'motion-code-phone-mask.png'),
            '-loop', '1', '-framerate', '1', '-i', str(assets / 'motion-code-phone-frame.png'),
            '-filter_complex', filters, '-map', '[out]', '-t', '16', '-an',
            '-c:v', 'libx264', '-threads', '4', '-preset', 'fast', '-crf', '18',
            '-movflags', '+faststart', str(output),
        ], check=True)
    data = json.loads(subprocess.check_output([
        'ffprobe', '-v', 'error', '-show_entries',
        'format=duration:stream=width,height,avg_frame_rate,nb_frames', '-of', 'json', str(output),
    ]))
    stream = data['streams'][0]
    assert (stream['width'], stream['height'], stream['avg_frame_rate'], stream['nb_frames']) == (1080, 1920, '60/1', '960'), data
    assert abs(float(data['format']['duration']) - 16) < 0.01, data
    print('Verified ' + filename + ': 16 seconds, 1080×1920, 60 fps', flush=True)
