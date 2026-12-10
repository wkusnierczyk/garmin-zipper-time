#!/usr/bin/env python3
"""Capture the store gallery and the README's images from the face itself (make graphics).

garmin-graphics-generator runs the Connect IQ simulator in a container, under a virtual display,
and returns each frame as the screen and as the watch around it. What is here is what is this
face's: which moments, with which settings, under which names.

Each image is a build of its own, through graphics.jungle, with capture/Frame.mc rewritten to its
moment and, for Premium, the properties' defaults to its settings; the repository is copied and
never written to but for the images. The same face draws the same images.

  store/<edition>/graphics/<App>1.png ...   the watch at 200 px, for the gallery and the README
  store/<edition>/graphics/<App>Capture.png the first one's raw screen

  tools/make-graphics.py                    both editions
  tools/make-graphics.py --full DIR         full-size images into DIR instead, for review

Needs Docker, the tester image CI uses, and garmin-graphics-generator in this Python. Adapted from
Climber Time's.
"""
import argparse
import os
import re
import sys
import tempfile

from PIL import Image
from garmin_graphics_generator.shots import Build, take_builds

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEVICE = 'epix2pro47mm'
# .github/workflows/build.yml's: bump together.
IMAGE = 'ghcr.io/wkusnierczyk/connectiq-tester@sha256:43c0f915cf5dbb721c87dabf36bcb0109ce33d42414e05c9472b53bc0b14914e'
PROPERTIES = 'premium/resources-base/properties/properties.xml'
APPS = {'lite': 'ZipperTime', 'premium': 'ZipperTimePremium'}
WIDTH = 200

# (edition, (hour, minute, second or None for always-on), settings by property). Colours are
# Options.COLOURS' indices.
SHOTS = [
    ('lite', (10, 8, 36), {}),
    ('lite', (18, 45, 22), {}),
    ('lite', (6, 30, 12), {}),
    ('lite', (10, 8, None), {}),
    ('premium', (10, 8, 36), {'orientation': 1}),
    ('premium', (14, 52, 20), {'hourColor': 5, 'secondsColor': 6}),
    ('premium', (7, 20, 41), {'orientation': 1, 'unzip': 'false', 'hourColor': 3, 'secondsColor': 2}),
    ('premium', (21, 34, 48), {'cumulative': 'false', 'axisDirection': 1, 'hourColor': 8, 'zipperColor': 7}),
]


def files(moment, settings):
    """The files a shot's build lays over the tree."""
    hour, minute, second = moment
    out = {'capture/Frame.mc': f'''import Toybox.Lang;

module Frame {{
    const HOUR = {hour};
    const MINUTE = {minute};
    const SECOND = {second or 0};
    const ALWAYS_ON = {'true' if second is None else 'false'};
}}
'''}
    if settings:
        text = open(os.path.join(ROOT, PROPERTIES), encoding='utf-8').read()
        for key, value in settings.items():
            text, n = re.subn(rf'(<property id="{key}" [^>]*>)[^<]*', rf'\g<1>{value}', text)
            if n != 1:
                sys.exit(f'{PROPERTIES} has no property {key}')
        out[PROPERTIES] = text
    return out


parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
parser.add_argument('--full', metavar='DIR', help='write full-size images into DIR, and no store image')
parser.add_argument('--platform', default='linux/amd64')
arguments = parser.parse_args()

with tempfile.TemporaryDirectory() as work:
    frames = take_builds(
        project=ROOT, product=DEVICE, output_directory=os.path.join(work, 'shots'),
        work_directory=os.path.join(work, 'work'), count=1, settle=2.0, image=IMAGE, platform=arguments.platform,
        builds=[Build(f'{i:02d}', f'monkey.jungle;graphics.jungle;{edition}.jungle', files(moment, settings))
                for i, (edition, moment, settings) in enumerate(SHOTS, 1)])
    count = dict.fromkeys(APPS, 0)
    for (edition, _, _), captured in zip(SHOTS, frames):
        count[edition] += 1
        n, frame = count[edition], captured[0]
        directory = arguments.full or os.path.join(ROOT, 'store', edition, 'graphics')
        os.makedirs(directory, exist_ok=True)
        watch = Image.open(frame.watch_path).convert('RGBA')
        screen = Image.open(frame.screen_path).convert('RGB')
        path = os.path.join(directory, f'{APPS[edition]}{n}.png')
        if arguments.full:
            screen.save(path)
        else:
            watch = watch.resize((WIDTH, round(WIDTH * watch.height / watch.width)), Image.LANCZOS)
            flat = Image.new('RGBA', watch.size, 'white')
            flat.alpha_composite(watch)
            flat.convert('RGB').save(path, optimize=True)
            if n == 1:
                screen.save(os.path.join(directory, f'{APPS[edition]}Capture.png'), optimize=True)
        print(f'  {os.path.relpath(path, ROOT)}')
