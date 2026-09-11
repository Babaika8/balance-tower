"""Flatten the supplied vector reference without rasterizing its artwork."""
import json
import math
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from fontTools.pens.basePen import BasePen
from fontTools.svgLib.path import parse_path


class Contours(BasePen):
    def __init__(self):
        super().__init__(None)
        self.loops = []
        self.current = []

    def _moveTo(self, p):
        self._endPath()
        self.current = [p]

    def _lineTo(self, p):
        self.current.append(p)

    def _curveToOne(self, a, b, c):
        p = self._getCurrentPoint()
        length = sum(math.dist(x, y) for x, y in zip([p, a, b], [a, b, c]))
        steps = max(4, min(80, math.ceil(length / 18)))
        for i in range(1, steps + 1):
            t = i / steps
            u = 1 - t
            self.current.append(tuple(u**3*p[j] + 3*u*u*t*a[j] + 3*u*t*t*b[j] + t**3*c[j] for j in range(2)))

    def _closePath(self):
        self._endPath()

    def _endPath(self):
        if len(self.current) > 2:
            if self.current[0] == self.current[-1]:
                self.current.pop()
            self.loops.append(self.current)
        self.current = []


root = ET.parse(sys.argv[1]).getroot()
group = next(n for n in root.iter() if n.get('id') == 'g16')
shapes = {}
for node in group:
    if not node.tag.endswith('path'):
        continue
    pen = Contours()
    parse_path(node.get('d'), pen)
    pen._endPath()
    style = dict(p.split(':', 1) for p in node.get('style', '').split(';') if ':' in p)
    shapes[node.get('id')] = {'color': style.get('fill', '#ffffff'), 'loops': pen.loops}
Path(sys.argv[2]).write_text(json.dumps(shapes, separators=(',', ':')))
print(f'Extracted {len(shapes)} vector shapes')
