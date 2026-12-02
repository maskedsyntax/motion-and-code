"""Capture an installed simulator app, including launch padding for later trimming."""
import argparse
import json
from pathlib import Path
import signal
import subprocess
import time

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--simulator', required=True)
parser.add_argument('--app', required=True)
parser.add_argument('--output', required=True)
parser.add_argument('--launch-arg', action='append', default=[])
parser.add_argument('--seconds', type=float, default=23)
args = parser.parse_args()
output = Path(args.output).resolve()
output.parent.mkdir(parents=True, exist_ok=True)
recorder = subprocess.Popen(
    ['xcrun', 'simctl', 'io', args.simulator, 'recordVideo', '--codec=h264',
     '--mask=ignored', '--force', str(output)],
    stderr=subprocess.PIPE, text=True,
)
started = None
try:
    for line in recorder.stderr:
        print(line.strip(), flush=True)
        if 'Recording started' in line:
            started = time.monotonic()
            break
    if started is None:
        raise RuntimeError('Simulator recorder failed to start')
    subprocess.run(['xcrun', 'simctl', 'terminate', args.simulator, args.app],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run(['xcrun', 'simctl', 'launch', args.simulator, args.app,
                    *args.launch_arg], check=True)
    launched = time.monotonic() - started
    time.sleep(args.seconds)
finally:
    if recorder.poll() is None:
        recorder.send_signal(signal.SIGINT)
        try:
            recorder.wait(timeout=15)
        except subprocess.TimeoutExpired:
            recorder.terminate()
            recorder.wait()
if recorder.returncode != 0 or not output.exists() or output.stat().st_size == 0:
    raise RuntimeError('Simulator did not finish a usable recording')
output.with_suffix('.json').write_text(json.dumps({
    'app': args.app, 'launch_args': args.launch_arg,
    'launch_return_seconds': launched,
}, indent=2) + '\n')
print(output, flush=True)
