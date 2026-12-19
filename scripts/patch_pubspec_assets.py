#!/usr/bin/env python3
"""Registers assets/siren.wav in pubspec.yaml. Safe to run twice."""
import pathlib, re, sys
p = pathlib.Path(__file__).resolve().parent.parent / "pubspec.yaml"
s = p.read_text(encoding="utf-8")
if "assets/siren.wav" in s:
    print("pubspec.yaml: siren asset already registered"); sys.exit(0)
if re.search(r"^  assets:\s*$", s, re.M):
    s = re.sub(r"^(  assets:\s*\n)", r"\1    - assets/siren.wav\n", s, count=1, flags=re.M)
elif "  uses-material-design: true" in s:
    s = s.replace("  uses-material-design: true", "  uses-material-design: true\n  assets:\n    - assets/siren.wav", 1)
else:
    sys.exit("Could not find the flutter: section. Add this by hand under flutter:\n  assets:\n    - assets/siren.wav")
p.write_text(s, encoding="utf-8")
print("pubspec.yaml: siren asset registered")
