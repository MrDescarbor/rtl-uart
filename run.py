from pathlib import Path
import os
import subprocess
import sys

os.chdir(Path(__file__).resolve().parent)
suite = Path("work/oss-cad-suite").resolve()
os.environ["PATH"] = str(suite / "bin") + os.pathsep + str(suite / "lib") + os.pathsep + os.environ["PATH"]
os.environ["VERILATOR_ROOT"] = "work/oss-cad-suite/share/verilator"
Path("build").mkdir(exist_ok=True)


def run(*args):
    subprocess.run(args, check=True)


def check(top, *rtl):
    if selected and top not in selected:
        return
    print("Checking", top, flush=True)
    run("verilator_bin", "--quiet", "--lint-only", "--top-module", top, *rtl)
    run("yosys", "-q", "-l", f"build/{top}.log", "-p",
        f"read_verilog -sv {' '.join(rtl)}; synth -noabc -top {top}; check -assert; stat")
    if "--xc7" in sys.argv:
        run("yosys", "-q", "-l", f"build/{top}_xc7.log", "-p",
            f"read_verilog -sv {' '.join(rtl)}; synth_xilinx -family xc7 -top {top}; check -assert; stat")
    flags = []
    flags.append(f'-DWAVEFILE="build/{top}.vcd"')
    run("iverilog", *flags, f"-DCORE={top}", r"-Bwork\oss-cad-suite\lib\ivl", "-g2012", "-s", "tb", "-o", f"build/{top}", *rtl,
        str(Path(rtl[-1]).with_name(top + "_tb.sv")))
    run("vvp", f"build/{top}", *(["+wave"] if "--wave" in sys.argv else []))


selected = {arg for arg in sys.argv[1:] if not arg.startswith("--")}
if selected - {'serial', 'uart'}:
    sys.exit("Unknown design")
check("serial", "serial.sv")
check("uart", "sync_fifo.sv", "serial.sv", "uart.sv")
