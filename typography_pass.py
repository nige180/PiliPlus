#!/usr/bin/env python3
"""把 lib 下所有 TextStyle / copyWith 的字号收敛到 8 段阶梯，并补上缺失的行高。"""
import os, re, sys

SIZE_MAP = {
    '8': 10, '9': 10, '10': 10, '10.5': 10,
    '11': 11, '11.9': 11,
    '12': 12, '12.0': 12, '12.5': 12,
    '13': 13, '13.0': 13, '13.5': 13,
    '14': 14, '14.0': 14,
    '15': 15,
    '16': 17, '17': 17, '18': 17,
    '20': 20, '22.4': 20, '25': 20,
}
HEIGHT = {10: 1.3, 11: 1.27, 12: 1.42, 13: 1.46, 14: 1.5, 15: 1.47, 17: 1.41, 20: 1.3}

SIZE_RE = re.compile(r'fontSize:\s*([0-9]+(?:\.[0-9]+)?)')


def match_paren(s, i):
    depth = 0
    for j in range(i, len(s)):
        c = s[j]
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth == 0:
                return j
    return -1


def fmt(v):
    return str(int(v)) if float(v) == int(v) else str(v)


def transform(src):
    stat = {'fs': 0, 'h': 0}
    # 1) 字号归一
    def fs_sub(m):
        raw = m.group(1)
        new = SIZE_MAP.get(raw)
        if new is None:
            return m.group(0)
        stat['fs'] += 1
        return 'fontSize: %s' % fmt(new)
    src = SIZE_RE.sub(fs_sub, src)

    # 2) 给 TextStyle(...) / copyWith(...) 补行高
    out = []
    pos = 0
    for m in re.finditer(r'\b(TextStyle|copyWith)\s*\(', src):
        if m.start() < pos:
            continue
        end = match_paren(src, m.end() - 1)
        if end < 0:
            continue
        body = src[m.end():end]
        fsm = re.search(r'fontSize:\s*([0-9]+(?:\.[0-9]+)?)', body)
        if not fsm or re.search(r'\bheight:\s*[0-9.]', body):
            continue
        size = int(float(fsm.group(1)))
        h = HEIGHT.get(size)
        if h is None:
            continue
        abs_start = m.end() + fsm.start()
        abs_end = m.end() + fsm.end()
        out.append(src[pos:abs_start])
        out.append('fontSize: %s, height: %s' % (fsm.group(1), h))
        pos = abs_end
        stat['h'] += 1
    out.append(src[pos:])
    return ''.join(out), stat


def main():
    root = 'lib'
    total = {'fs': 0, 'h': 0, 'files': 0}
    for dirpath, _, files in os.walk(root):
        for f in files:
            if not f.endswith('.dart'):
                continue
            p = os.path.join(dirpath, f)
            if p.endswith('typography.dart') or p.endswith('font_setting.dart'):
                continue
            s = open(p, encoding='utf-8').read()
            new, st = transform(s)
            if new != s:
                open(p, 'w', encoding='utf-8').write(new)
                total['files'] += 1
                total['fs'] += st['fs']
                total['h'] += st['h']
    print('改动文件 %(files)d 个，字号归一 %(fs)d 处，补行高 %(h)d 处' % total)


if __name__ == '__main__':
    main()
