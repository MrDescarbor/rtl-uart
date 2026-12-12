module sync_fifo #(
    parameter WIDTH = 8, AW = 4
) (
    input logic clk, rst, push, pop,
    input logic [WIDTH-1:0] din,
    output logic [WIDTH-1:0] dout,
    output logic full, empty
);
    logic [WIDTH-1:0] mem [0:(1<<AW)-1];
    logic [AW:0] w, r;
    assign empty = w == r;
    assign full = w == {~r[AW], r[AW-1:0]};
    assign dout = mem[r[AW-1:0]];

    always_ff @(posedge clk) begin
        if (rst) begin
            w <= 0;
            r <= 0;
        end else begin
            if (push && !full) begin
                mem[w[AW-1:0]] <= din;
                w <= w + 1'b1;
            end
            if (pop && !empty) r <= r + 1'b1;
        end
    end
endmodule
