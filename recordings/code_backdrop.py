"""Frame a simulator recording over a screenshot of its source code open in Zed, at Reel size.

Steps:
  1. Open the demo's source file in a new Zed window, with its project as the workspace so the
     analyzer resolves imports and shows no error underlines.
  2. Screenshot only that window (screencapture -l), even if it sits on another Space.
  3. Crop the editor area to 9:16, dim it, and put the phone (rounded
     screen recording inside the transparent bezel) on top.

Example:
  python3 recordings/code_backdrop.py \
    --project flutter/motionandcode_flutter \
    --code lib/demos/airdrop_transfer.dart \
    --recording recordings/2026-10-27/05-airdrop-screen-recording-v2.mp4 --start 1.2 \
    --output content/instagram/ready/code/05-airdrop-transfer-code.mp4

Pass --backdrop <png> to reuse a saved Zed screenshot instead of capturing a new one.
"""
import argparse
import json
from pathlib import Path
import subprocess
import time

root = Path(__file__).resolve().parent.parent
here = root / 'recordings'
assets = here / 'assets'

parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument('--recording', required=True, help='simulator screen recording (.mp4)')
parser.add_argument('--output', required=True)
parser.add_argument('--start', type=float, default=0, help='seconds to trim from the recording start')
parser.add_argument('--duration', type=float, default=16)
parser.add_argument('--project', help='workspace folder to open in Zed')
parser.add_argument('--code', help='file to show, relative to --project')
parser.add_argument('--backdrop', help='existing Zed window screenshot; skips the capture')
parser.add_argument('--settle', type=float, default=10, help='seconds to let Zed index before capture')
parser.add_argument('--phone-scale', type=float, default=0.68, help='phone size relative to the full frame')
parser.add_argument('--phone-x', default='right', help="'left', 'center', 'right' or pixels")
parser.add_argument('--dim', type=float, default=0.6, help='backdrop brightness, 0–1')
parser.add_argument('--drift', type=float, default=0, help='fraction of the code height to scroll (0 = still)')
args = parser.parse_args()

output = Path(args.output).resolve()
output.parent.mkdir(parents=True, exist_ok=True)
bezel = assets / 'motion-code-phone-bezel.png'
if not bezel.exists():
    subprocess.run(['swift', str(here / 'phone_bezel.swift'), str(bezel)], check=True)


def zed_window(title):
    result = subprocess.run(['swift', str(here / 'zed_window.swift'), title],
                            capture_output=True, text=True)
    if result.returncode != 0:
        return None
    number, width, height = result.stdout.split()
    return int(number), float(width), float(height)


if args.backdrop:
    backdrop = Path(args.backdrop).resolve()
    meta = json.loads(backdrop.with_suffix('.json').read_text()) if backdrop.with_suffix('.json').exists() else {}
    points_width = meta.get('points_width')
else:
    if not (args.project and args.code):
        parser.error('--project and --code are required unless --backdrop is given')
    project = (root / args.project).resolve()
    before = zed_window(project.name)
    subprocess.Popen(['zed', '-n', str(project), str(project / args.code) + ':1'],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    window = None
    for _ in range(40):
        time.sleep(0.5)
        window = zed_window(project.name + ' — ' + Path(args.code).name)
        if window and (before is None or window[0] != before[0]):
            break
    if window is None:
        raise RuntimeError('Zed window did not appear')
    print(f'Zed window {window[0]}; waiting {args.settle:g}s for the analyzer', flush=True)
    time.sleep(args.settle)
    backdrop = output.with_name(output.stem + '-backdrop.png')
    subprocess.run(['screencapture', '-x', '-o', '-l', str(window[0]), str(backdrop)], check=True)
    points_width = window[1]
    backdrop.with_suffix('.json').write_text(json.dumps(
        {'project': str(project), 'code': args.code, 'points_width': points_width}))
    print('Captured ' + str(backdrop.relative_to(root)), flush=True)

probe = json.loads(subprocess.check_output([
    'ffprobe', '-v', 'error', '-show_entries', 'stream=width,height', '-of', 'json', str(backdrop)]))
cap_w, cap_h = probe['streams'][0]['width'], probe['streams'][0]['height']
px = cap_w / points_width if points_width else 2.0
# Editor text area: below the title bar, tab bar and breadcrumb (112 pt), above the status bar (36 pt).
top, bottom = round(112 * px), cap_h - round(36 * px)
crop_h = int((bottom - top) * (1 - args.drift)) // 2 * 2
crop_w = int(crop_h * 1080 / 1920) // 2 * 2
travel = bottom - top - crop_h

phone_w, phone_h = round(1080 * args.phone_scale) // 2 * 2, round(1920 * args.phone_scale) // 2 * 2
# The bezel PNG has ~148 px of transparent margin on each side; let it hang into the frame edge.
margin = round(148 * args.phone_scale) - 36
phone_x = {'left': -margin, 'center': (1080 - phone_w) // 2,
           'right': 1080 - phone_w + margin}.get(args.phone_x)
phone_x = int(args.phone_x) if phone_x is None else phone_x
phone_y = (1920 - phone_h) // 2

d = args.dim
filters = (
    f'[3:v]crop={crop_w}:{crop_h}:0:{top}+{travel}*min(t/{args.duration}\\,1),'
    f'scale=1080:1920:flags=lanczos,fps=60,'
    f'colorchannelmixer=rr={d}:gg={d}:bb={d},format=rgb24[bg];'
    '[0:v]setpts=PTS-STARTPTS,scale=744:1618,fps=60,format=rgba[screen];'
    '[1:v]format=gray[mask];[screen][mask]alphamerge[rounded];'
    '[2:v]fps=60,format=rgba[bezel];'
    '[bezel][rounded]overlay=168:151:shortest=1:format=auto,'
    f'scale={phone_w}:{phone_h}:flags=lanczos[phone];'
    f'[bg][phone]overlay={phone_x}:{phone_y}:shortest=1:format=auto,format=yuv420p[out]'
)
print('Rendering ' + str(output.relative_to(root)), flush=True)
subprocess.run([
    'ffmpeg', '-y', '-v', 'error', '-ss', str(args.start), '-i', str(Path(args.recording).resolve()),
    '-loop', '1', '-framerate', '60', '-i', str(assets / 'motion-code-phone-mask.png'),
    '-loop', '1', '-framerate', '60', '-i', str(bezel),
    '-loop', '1', '-framerate', '60', '-i', str(backdrop),
    '-filter_complex', filters, '-map', '[out]', '-t', str(args.duration), '-an',
    '-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-movflags', '+faststart', str(output),
], check=True)

data = json.loads(subprocess.check_output([
    'ffprobe', '-v', 'error', '-show_entries',
    'format=duration:stream=width,height,avg_frame_rate', '-of', 'json', str(output)]))
stream = data['streams'][0]
assert (stream['width'], stream['height'], stream['avg_frame_rate']) == (1080, 1920, '60/1'), data
assert abs(float(data['format']['duration']) - args.duration) < 0.05, data
print(f'Verified {output.name}: {args.duration:g} seconds, 1080×1920, 60 fps', flush=True)
