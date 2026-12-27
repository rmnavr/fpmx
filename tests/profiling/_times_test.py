import subprocess
from time import time as _get_time

def run_cmd_str(command):
    subprocess.run(command, shell=True, check=False, text=True, capture_output=True)

# run from /fpmx
_t = _get_time()
subprocess.run("python tests/profiling/empty_python.py")
_r1 = f"{(_get_time() - _t) :.3f} sec | <empty Python>"

_t = _get_time()
subprocess.run("hy tests/profiling/empty_hy.hy")
_r2 = f"{(_get_time() - _t) :.3f} sec | <empty Hy>"

_t = _get_time()
subprocess.run("hy tests/profiling/normal_prelude.hy")
_r3 = f"{(_get_time() - _t) :.3f} sec | normal_prelude"

_t = _get_time()
subprocess.run("hy tests/profiling/loader_prelude.hy")
_r4 = f"{(_get_time() - _t) :.3f} sec | loader_prelude"

_t = _get_time()
subprocess.run("hy tests/profiling/normal_all.hy")
_r5 = f"{(_get_time() - _t) :.3f} sec | normal_all"

_t = _get_time()
subprocess.run("hy tests/profiling/loader_all.hy")
_r6 = f"{(_get_time() - _t) :.3f} sec | loader_all"

print("\n\n=======================================================")
print(_r1)
print(_r2)
print(_r3)
print(_r4)
print(_r5)
print(_r6)


