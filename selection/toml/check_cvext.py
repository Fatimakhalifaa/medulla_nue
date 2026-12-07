import glob, uproot
fc = sorted(glob.glob("/pnfs/icarus/persistent/users/dcarber/spine/NuMI_CV_ext/v09_89_01_02p02_redo/*.flat.root"))
print(len(fc), "files"); f = uproot.open(fc[0]); print(f.keys())
if "globalTree" in f:
    n = f["globalTree"]["global/wgts/wgts.name"].array(library="np")[0]
    print(len(n), "weight sets; non-GENIE:", [x for x in n if not x.startswith("GENIEReWeight")])
if "metadata/metatree" in f:
    m = f["metadata/metatree"].arrays(["key", "value"], library="np")
    for k, v in zip(m["key"], m["value"]): print(f"  {k}: {str(v)[:300]}")
