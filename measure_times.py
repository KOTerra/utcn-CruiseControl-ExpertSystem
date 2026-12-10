#!/usr/bin/env python3
"""Measure per-scene per-frame agent decision time for the Cruise Control Expert System."""
import os
import re
import subprocess
import json
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.join(ROOT, "docs")
HEADERS = os.path.join(ROOT, "headers.clp")
CHARTS = os.path.join(DOCS, "charts")

SCENES = {
    "01": ("./scenes/scene01/frames/", 1462),
    "02": ("./scenes/scene02/frames/", 1501),
    "03": ("./scenes/scene03/frames/", 1369),
    "04": ("./scenes/scene04/frames/", 1207),
    "05": ("./scenes/scene05/frames/", 1123),
    "06": ("./scenes/scene06/frames/", 1314),
}

FRAME_RE = re.compile(r"PERCEPT-MANAGER:\s+time\s*=\s*(\d+)")
DECISION_RE = re.compile(r"<M>\s+AGENT\s+Decision\s+time:\s*([0-9.eE+-]+)\s*sec\.")
_TOTALNR_RE = re.compile(r"^(;?\s*)\(defglobal \?\*totalNrRules\* = (\d+)\) ;\s*(scene\d+)\s*$")
_FRAMESDIR_RE = re.compile(r"^(;?\s*)\(defglobal \?\*framesDir\* = \"([^\"]+)\"\s*\)\s*$")
N_RUNS = 5


def write_headers(scene_id):
    with open(HEADERS, "r") as f:
        lines = f.readlines()
    out = []
    for line in lines:
        m = _TOTALNR_RE.match(line.rstrip("\n"))
        if m:
            num, tag = m.group(2), m.group(3)
            prefix = "" if tag == f"scene{scene_id}" else "; "
            out.append(f"{prefix}(defglobal ?*totalNrRules* = {num}) ; {tag}\n")
            continue
        m = _FRAMESDIR_RE.match(line.rstrip("\n"))
        if m:
            path = m.group(2)
            prefix = "" if f"scene{scene_id}/frames/" in path else "; "
            out.append(f'{prefix}(defglobal ?*framesDir* = "{path}")\n')
            continue
        out.append(line)
    with open(HEADERS, "w") as f:
        f.writelines(out)


def restore_headers(original):
    with open(HEADERS, "w") as f:
        f.write(original)


def run_clips_once():
    stdin_data = open(os.path.join(ROOT, "go"), "r").read() + "\n(exit)\n"
    proc = subprocess.run(["clips"], input=stdin_data, capture_output=True,
                          text=True, cwd=ROOT, timeout=120)
    return proc.stdout + proc.stderr


def parse_output(text):
    times, current_frame = {}, None
    for line in text.splitlines():
        fm = FRAME_RE.search(line)
        if fm:
            current_frame = int(fm.group(1))
            continue
        dm = DECISION_RE.search(line)
        if dm and current_frame is not None:
            times[current_frame] = float(dm.group(1))
    return times


def main():
    os.makedirs(DOCS, exist_ok=True)
    os.makedirs(CHARTS, exist_ok=True)
    with open(HEADERS, "r") as f:
        original_headers = f.read()

    results, per_run = {}, {}
    try:
        for scene_id in sorted(SCENES.keys(), key=int):
            print(f"=== Scene {scene_id} ===")
            write_headers(scene_id)
            runs = []
            for r in range(1, N_RUNS + 1):
                times = parse_output(run_clips_once())
                runs.append(times)
                print(f"  run {r}/{N_RUNS}: {len(times)} frames")
            per_run[scene_id] = runs
            frames = sorted(set().union(*[set(x.keys()) for x in runs]))
            results[scene_id] = {
                fr: sum(x[fr] for x in runs if fr in x) / sum(1 for x in runs if fr in x)
                for fr in frames}
    finally:
        restore_headers(original_headers)
        print("headers.clp restored.")

    csv_path = os.path.join(DOCS, "results.csv")
    all_frames = sorted({fr for res in results.values() for fr in res})
    with open(csv_path, "w") as f:
        f.write("scene,frame,avg_decision_time_us\n")
        for scene_id in sorted(results.keys(), key=int):
            for fr in all_frames:
                if fr in results[scene_id]:
                    f.write(f"{scene_id},{fr},{results[scene_id][fr] * 1e6:.6f}\n")
    print("wrote", csv_path)

    json_path = os.path.join(DOCS, "results.json")
    with open(json_path, "w") as f:
        json.dump({s: per_run[s] for s in per_run}, f, indent=1)
    print("wrote", json_path)

    for scene_id in sorted(results.keys(), key=int):
        avg = results[scene_id]
        frames = sorted(avg.keys())
        us = [avg[f] * 1e6 for f in frames]
        fig, ax = plt.subplots(figsize=(10, 4))
        ax.bar([str(f) for f in frames], us, color="#4a90e2", edgecolor="#2f5fa3")
        ax.set_xlabel("Frame")
        ax.set_ylabel("Avg agent decision time (microseconds)")
        ax.set_title(f"Scene {scene_id} - Average Agent Decision Time per Frame "
                     "(5 runs, CLIPS expert system)")
        ax.grid(axis="y", alpha=0.3)
        ax.set_ylim(bottom=0)
        plt.tight_layout()
        fig.savefig(os.path.join(CHARTS, f"scene{scene_id}.png"), dpi=150)
        plt.close(fig)
        print("wrote", os.path.join(CHARTS, f"scene{scene_id}.png"))
    print("DONE")


if __name__ == "__main__":
    main()
