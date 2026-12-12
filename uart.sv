module uart #(parameter CPB=16, AW=4) (
    input logic clk,rst,rx,tx_valid,rx_ready,
    input logic [7:0] tx_data,
    output logic tx,tx_ready,rx_valid,framing,overrun,
    output logic [7:0] rx_data
);
    wire tf,te,rf,re,busy,valid;
    wire [7:0] data,value;
    wire start = !busy && !te;
    assign tx_ready = !tf;
    assign rx_valid = !re;
    assign overrun = valid && rf;
    sync_fifo #(.AW(AW)) outgoing(clk,rst,tx_valid,start,tx_data,data,tf,te);
    serial #(CPB) port(clk,rst,rx,start,data,tx,busy,valid,framing,value);
    sync_fifo #(.AW(AW)) incoming(clk,rst,valid,rx_ready,value,rx_data,rf,re);
endmodule
