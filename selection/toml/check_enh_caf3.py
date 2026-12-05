import glob, uproot
fe = sorted(glob.glob("/pnfs/icarus/persistent/users/dcarber/spine/NuMI_Nue_det_sys_flat_cafs/CV_sample/*.root"))[0]
fc = sorted(glob.glob("/pnfs/icarus/persistent/users/dcarber/spine/NuMI_CV_ext/v09_89_01_02p02_redo/*.flat.root"))[0]
names = uproot.open(fe)["globalTree"]["global/wgts/wgts.name"].array(library="np")[0]
print(len(names), "weight sets; 52..end:"); print(list(names[52:]))
for lab, f in (("ENH", fe), ("CVEXT", fc)):
    m = uproot.open(f)["metadata/metatree"].arrays(["key", "value"], library="np")
    print(f"\n==== {lab}: {f}")
    for k, v in zip(m["key"], m["value"]): print(f"  {k}: {str(v)[:300]}")
