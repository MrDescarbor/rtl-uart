# UART

Full duplex 8N1, LSB first. Set CPB to the nearest integer clocks per bit
(minimum 8). RX uses one center sample after input synchronization.
Both streams transfer on valid and ready. Framing and overrun pulse for
one cycle. Bad frames and bytes arriving at a full FIFO are discarded.

The local sync_fifo.sv is maintained in this repository.

## Windows x64

Use Python 3.11+ and Git. Run from this repository.

    python setup.py
    python run.py
    python run.py serial --wave
    python run.py uart --wave

Add --xc7 for Xilinx 7-series mapping. Logs and VCD files are in build/.
