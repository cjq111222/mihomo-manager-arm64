#!/usr/bin/python3 -I
import os, runpy, subprocess, time, tempfile, socket
from pathlib import Path
with tempfile.TemporaryDirectory() as td:
    os.environ.update(HOME=td, XDG_CONFIG_HOME=td+'/.config', GSETTINGS_BACKEND='memory')
    m=runpy.run_path('usr/bin/mihomo-manager')['init'].__globals__
    m['init']()
    c=m['load']()
    assert not c['proxies']
    m['validate'](m['dump'](c))
    with socket.socket() as s:
        s.bind(('127.0.0.1',0))
        c['mixed-port']=s.getsockname()[1]
    m['merge'](c,[dict(name='sample',type='socks5',server='127.0.0.1',port=1)])
    m.update(active=lambda:False,yes=lambda _:True)
    m['apply'](m['dump'](c),b'https://example.org')
    p=subprocess.Popen([str(m['LIB']/'mihomo'),'-d',str(m['D'])],stdout=subprocess.DEVNULL)
    try:
        for _ in range(60):
            if m['S'].exists(): break
            time.sleep(.1)
        m['select'](c,'DIRECT')
        m['select'](c,'sample')
        m.update(active=lambda:True,ready=lambda:None)
        for k in ['15','16']:m['action'](k)
        assert not (Path(td)/'.bashrc').read_bytes()
    finally:
        p.terminate()
        p.wait(timeout=10)
    m.update(active=lambda:False)
    m['action']('12')
    assert not m['load']()['proxies']
    print('ARM64 smoke OK')
