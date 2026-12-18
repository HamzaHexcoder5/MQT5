import json, os, re, sys

ROOT = r"D:\RiskManagedGrid_v2"
SRC = os.path.join(ROOT, "src", "RiskManagedGridEA.mq5")

def input_order():
    text = open(SRC, encoding="utf-8", errors="ignore").read()
    names = re.findall(r"^\s*input\s+\w+\s+(\w+)\s*=", text, re.M)
    return names

def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    return str(v)

def write_set(path, name, profile, order):
    lines = [f"; {name} - ATFR-CBG v4.00 preset", f"; generated from profiles.json"]
    keys = [k for k in order if k in profile]
    for k in profile:
        if k not in keys:
            keys.append(k)
    for k in keys:
        lines.append(f"{k}={fmt(profile[k])}")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w", encoding="ascii").write("\n".join(lines) + "\n")

def main():
    cfg = json.load(open(os.path.join(ROOT, "presets", "profiles.json"), encoding="utf-8"))
    order = input_order()
    profiles = cfg["profiles"]
    windows = cfg["windows"]
    for name, prof in profiles.items():
        write_set(os.path.join(ROOT, "presets", name + ".set"), name, prof, order)
    rows = []
    for name, prof in profiles.items():
        for sym, frm, to in windows:
            tag = f"{name}_{sym}_{frm[0:4]}{frm[5:7]}"
            extra = dict(prof)
            extra["InpReportTag"] = tag
            extra["InpShowPanel"] = False
            ex = ";".join(f"{k}={fmt(v)}" for k, v in extra.items())
            rows.append("|".join([tag, sym, "M5", frm, to, "5000", "500", ex]))
    os.makedirs(os.path.join(ROOT, "tests"), exist_ok=True)
    open(os.path.join(ROOT, "tests", "spec_final.txt"), "w").write("\n".join(rows) + "\n")
    print(f"wrote {len(profiles)} presets and {len(rows)} test specs")

if __name__ == "__main__":
    main()
