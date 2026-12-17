"""F1 CE BCUS98142. Restore incomplete profile writes only, never a deleted profile."""
import ctypes, os, shutil, time
from pathlib import Path
base = Path(os.environ.get("XDG_DATA_HOME") or Path.home()/".local/share")/"f1ce-recomp/ps3_data/dev_hdd0/home/00000001"
slot = base/"savedata/BCUS98142455146632P000"
hist = base/"f1ce-history"
sizes={"USR-DATA":146632, "_params.bin":1552, "ICON0.PNG":47417, "PIC1.PNG":710784, "ICON1.PAM":231424}
def complete(p):
    return p.is_dir() and not p.is_symlink() and all((p/f).is_file() and not (p/f).is_symlink() and (p/f).stat().st_size==n for f,n in sizes.items())
def exchange(a,b):
    lib=ctypes.CDLL(None,use_errno=True)
    if lib.renameat2(-100,os.fsencode(a),-100,os.fsencode(b),2):
        e=ctypes.get_errno()
        raise OSError(e,os.strerror(e))
def main():
    if not slot.is_dir() or slot.is_symlink() or hist.is_symlink(): return
    hist.mkdir(exist_ok=True)
    previous=sorted((p for p in hist.glob("previous-*") if p.name[9:].isdigit() and complete(p)),reverse=True)
    if not complete(slot):
        if not previous: raise RuntimeError("Incomplete P000 and no valid backup")
        if any((slot/f).is_file() and (slot/f).stat().st_size>n for f,n in sizes.items()): raise RuntimeError("Unrecognized format")
        tmp=hist/("incomplete-"+str(time.time_ns()))
        shutil.copytree(previous[0],tmp)
        if not complete(tmp): raise RuntimeError("Failed to stage recovery")
        exchange(tmp,slot)
        print("Recovered",previous[0].name,"saved damaged copy as",tmp.name)
    # Keep all valid user backups. Rotation is left to the player.
if __name__=="__main__":
    main()
