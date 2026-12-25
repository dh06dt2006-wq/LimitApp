#!/usr/bin/env python3
"""Kiểm tra mọi chuỗi hiển thị trong code đều có bản dịch, và hai ngôn ngữ khớp nhau."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = ["App", "Shared", "MonitorExtension", "ShieldExtension", "ShieldActionExtension", "WidgetExtension"]
VIETNAMESE = re.compile(r"[^\x00-\x7f·▶⚠️“”…]")
ARGUMENT = re.compile(r"%(?:\d+\$)?(?:lld|@)")


def table(path):
    pairs = re.findall(r'^"((?:[^"\\]|\\.)*)" = "((?:[^"\\]|\\.)*)";$', path.read_text(), re.M)
    keys = [key for key, _ in pairs]
    lines = [line for line in path.read_text().splitlines() if line.startswith('"')]
    assert len(lines) == len(pairs), f"{path}: có dòng sai cú pháp"
    assert len(keys) == len(set(keys)), f"{path}: trùng khóa"
    return dict(pairs)


def literals(text):
    """Trả về các chuỗi trong code, phần nội suy \\(...) thay bằng ký tự \\0."""
    text = "\n".join(line for line in text.splitlines() if not line.lstrip().startswith("//")
                     and "fatalError(" not in line)  # Lỗi cho lập trình viên, không cần dịch.
    i = 0
    while (i := text.find('"', i)) >= 0:
        i, out = i + 1, ""
        while text[i] not in '"\n':
            if text.startswith("\\(", i):
                depth, i, out = 1, i + 2, out + "\0"
                while depth:
                    depth += {"(": 1, ")": -1}.get(text[i], 0)
                    i += 1
            else:
                out += text[i]
                i += 1
        i += 1
        yield out


errors = []
en, vi = (table(ROOT / f"Shared/Localization/{lang}.lproj/Localizable.strings") for lang in ("en", "vi"))
errors += [f"chỉ có ở một ngôn ngữ: {key}" for key in en.keys() ^ vi.keys()]
for key, value in en.items():
    if sorted(ARGUMENT.findall(re.sub(r"\d+\$", "", key))) != sorted(ARGUMENT.findall(re.sub(r"\d+\$", "", value))):
        errors.append(f"sai tham số: {key}")

known = {ARGUMENT.sub("\0", key) for key in en}
shortcuts = {re.sub(r"\$\{\w+\}", "\0", key) for key in table(ROOT / "App/Localization/en.lproj/AppShortcuts.strings")}
used = set()
for folder in SOURCES:
    for path in (ROOT / folder).rglob("*.swift"):
        for text in literals(path.read_text()):
            used.add(text)
            if VIETNAMESE.search(text) and text not in known | shortcuts:
                errors.append(f"{path.relative_to(ROOT)}: chưa dịch: {text!r}")
errors += [f"không còn dùng: {key!r}" for key in known - used]

print("\n".join(errors) or f"OK: {len(en)} chuỗi, đủ 2 ngôn ngữ")
sys.exit(bool(errors))
