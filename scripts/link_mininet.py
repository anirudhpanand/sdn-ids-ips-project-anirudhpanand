"""Expose only the distro's pure-Python Mininet package to this virtualenv.

Fedora may ship Mininet for a newer Python than the controller supports.
Do not add that interpreter's entire site-packages (including binary modules).
The distro package also supplies mnexec, which pip alone cannot provide.
"""
import importlib.util
from pathlib import Path
import subprocess
import sys
import sysconfig


def main():
    if sys.prefix == sys.base_prefix:
        raise SystemExit('Run this helper with .venv/bin/python.')
    if importlib.util.find_spec('mininet') is not None:
        print('Mininet is already available to this interpreter.')
        return
    source = subprocess.check_output(
        ['/usr/bin/python3', '-c',
         'import mininet; print(next(iter(mininet.__path__)))'], text=True).strip()
    source = Path(source).resolve()
    if not (source / 'net.py').is_file():
        raise SystemExit(f'Invalid distro Mininet package: {source}')
    target = Path(sysconfig.get_path('purelib')) / 'mininet'
    if target.is_symlink() and not target.exists():
        target.unlink()
    target.symlink_to(source, target_is_directory=True)
    print(f'Mininet linked: {target} -> {source}')


if __name__ == '__main__':
    main()
