module tb;
    initial if ($test$plusargs("wave")) begin
        $dumpfile(`WAVEFILE);
        $dumpvars(0,tb);
    end
    bit clk,rst=1,tx_valid,rx_ready;
    wire tx,tx_ready,rx_valid,framing,overrun;
    wire [7:0] rx_data;
    logic [7:0] tx_data;
    uart #(.AW(2)) dut(.rx(tx),.*);
    always #5 clk=!clk;
    int lost,received;
    always @(posedge clk) begin
        if(framing) $fatal(1,"framing");
        if(overrun) lost++;
        if(rx_ready && rx_valid) begin
            if(rx_data!==received[7:0]) $fatal(1,"loopback");
            received++;
        end
    end
    initial begin
        repeat(2) @(negedge clk); rst=0;
        for(int i=0;i<70;i++) begin
            while(!tx_ready) @(negedge clk);
            tx_data=i;
            tx_valid=1;
            @(negedge clk);
            tx_valid=0;
            if(i==63) begin
                wait(received==64);
                @(negedge clk);
                rx_ready=0;
            end else if(i<63) rx_ready=1;
        end
        wait(lost==2);
        @(negedge clk);
        rx_ready=1;
        repeat(10) @(negedge clk);
        if(received!=68 || rx_valid) $fatal(1,"drain");
        $display("PASS UART loopback and overflow");
        $finish;
    end
    initial #200000 $fatal(1,"timeout");
endmodule
