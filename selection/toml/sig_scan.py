import glob, os, sys, csv, uproot, numpy as np
from concurrent.futures import ProcessPoolExecutor
pat, out = sys.argv[1], sys.argv[2]
def sig(f):
    try:
        u = uproot.open(f); t = u["recTree"]; n = t.num_entries
        E = t["rec.mc.nu.E"].array(library="np") if n else []
        first = tuple(np.round(E[0], 6)) if n else ()
        last  = tuple(np.round(E[-1], 6)) if n else ()
        return (os.path.basename(f), f"{u['TotalPOT'].values().sum():.6e}", n, str(first), str(last))
    except Exception as e:
        return (os.path.basename(f), "ERR", -1, str(e)[:80], "")
fs = sorted(glob.glob(pat))
with ProcessPoolExecutor(8) as ex: rows = list(ex.map(sig, fs, chunksize=50))
with open(out, "w", newline="") as fh: csv.writer(fh).writerows([("file","pot","n","first","last")] + rows)
from collections import defaultdict
g = defaultdict(list)
for r in rows: g[r[1:]].append(r[0])
d = [v for v in g.values() if len(v) > 1]
print(f"{len(fs)} files, {sum(len(v)-1 for v in d)} duplicate files in {len(d)} groups; errors {sum(r[1]=='ERR' for r in rows)}")
for v in d[:20]: print("  ", v)
