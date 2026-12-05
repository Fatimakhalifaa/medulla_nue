import glob, uproot, numpy as np, awkward as ak
fs = sorted(glob.glob("/pnfs/icarus/persistent/users/dcarber/spine/NuMI_Nue_det_sys_flat_cafs/CV_sample/*.root"))
print(len(fs), "files")
f = uproot.open(fs[0]); print(f.keys()[:20])
t = f["recTree"]; ks = t.keys()
print("weight branches:", [k for k in ks if "wgt" in k][:10])
print("SPINE/dlp branches:", sum("dlp" in k for k in ks))
a = t.arrays(["rec.hdr.pot", "rec.mc.nu.pdg", "rec.mc.nu.iscc"], library="ak")
pdg, cc = ak.flatten(a["rec.mc.nu.pdg"]), ak.flatten(a["rec.mc.nu.iscc"])
print("POT (file 0):", ak.sum(a["rec.hdr.pot"]))
for p in (12, -12, 14, -14):
    print(p, "CC", int(ak.sum((pdg == p) & cc)), "NC", int(ak.sum((pdg == p) & ~cc)))
