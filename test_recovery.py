"""Exercise P000 recovery with placeholder files in an isolated directory."""
import os, tempfile
from pathlib import Path
with tempfile.TemporaryDirectory() as td:
    os.environ['XDG_DATA_HOME']=td
    import recover as r
    assert r.slot.is_relative_to(Path(td))
    r.main()
    assert not r.slot.exists()
    r.slot.mkdir(parents=True)
    (r.slot/'USR-DATA').write_bytes(b'short')
    try:
        r.main()
    except RuntimeError:
        pass
    else:
        raise AssertionError('An incomplete save without a backup must stop launch')
    prev=r.hist/'previous-123'
    prev.mkdir()
    for fn,n in r.sizes.items():
        (prev/fn).write_bytes(bytes(n))
    r.main()
    assert r.complete(r.slot) and r.complete(prev)
    broken=next(r.hist.glob('incomplete-*'))
    assert (broken/'USR-DATA').read_bytes()==b'short'
    r.main()
    assert len(list(r.hist.glob('incomplete-*')))==1
    print('Isolated save recovery passed')
