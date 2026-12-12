module tb;
    initial if ($test$plusargs("wave")) begin
        $dumpfile(`WAVEFILE);
        $dumpvars(0,tb);
    end
    bit clk,rst=1,rx=1,start;
    logic [7:0] data,value;
    wire tx,busy,valid,framing;
    serial dut(.*);
    always #5 clk=!clk;
    int good,bad;
    always @(posedge clk) begin
        if(valid) begin
            if(value!==8'h39) $fatal(1,"RX");
            good++;
        end
        if(framing) bad++;
    end
    task send(input bit stop);
        logic [9:0] word_in;
        word_in={stop,8'h39,1'b0};
        for(int i=0;i<10;i++) begin
            rx=word_in[i];
            #162;
        end
        rx=1;
        #320;
    endtask
    logic [9:0] expected;
    initial begin
        #20 rst=0;
        data=8'ha7;
        expected={1'b1,data,1'b0};
        start=1;
        #10 start=0;
        fork
            begin
                #75;
                for(int i=0;i<10;i++) begin
                    if(tx!==expected[i]) $fatal(1,"TX");
                    #160;
                end
            end
            begin
                #3 rx=0;
                #30 rx=1;
                #200;
                send(1);
                send(0);
            end
        join
        if(good!=1 || bad!=1 || busy || !tx) $fatal(1,"status");
        $display("PASS UART serial");
        $finish;
    end
endmodule
