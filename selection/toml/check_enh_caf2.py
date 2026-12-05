import glob, uproot, numpy as np, awkward as ak
fs = sorted(glob.glob("/pnfs/icarus/persistent/users/dcarber/spine/NuMI_Nue_det_sys_flat_cafs/CV_sample/*.root"))
pot = np.array([uproot.open(f)["TotalPOT"].values().sum() for f in fs])
print(f"TotalPOT: sum {pot.sum():.6e}, per file min {pot.min():.3e} max {pot.max():.3e}, zero-POT files {(pot==0).sum()}")
f = uproot.open(fs[0]); t = f["recTree"]
n = t.arrays(["rec.mc.nu.wgt..length"], library="ak")["rec.mc.nu.wgt..length"]
print("weight sets per neutrino:", np.unique(ak.to_numpy(ak.flatten(n))))
g = f["globalTree"]; print("globalTree branches:", [k for k in g.keys() if "wgt" in k.lower()][:20])
for k in g.keys():
    if "name" in k.lower():
        try: print(k, g[k].array(library="np")[0][:60])
        except Exception as e: print(k, "(not readable:", e, ")")
mt = f["metadata/metatree"]; print("metadata:", mt.keys())
print({k: mt[k].array(library="np")[0] for k in mt.keys()[:15]})
