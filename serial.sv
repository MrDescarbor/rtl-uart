module serial #(parameter CPB=16) (
    input logic clk, rst, rx, start,
    input logic [7:0] data,
    output logic tx, busy, valid, framing,
    output logic [7:0] value
);
    localparam N=$clog2(CPB);
    logic [N-1:0] tcnt, rcnt;
    logic [3:0] left, phase;
    logic [9:0] frame;
    (* async_reg="true" *) logic [1:0] sync;
    assign tx = frame[0];
    assign busy = left != 0;

    always_ff @(posedge clk) begin
        if (rst) begin
            frame <= '1;
            left <= 0;
            tcnt <= 0;
        end else if (!busy && start) begin
            frame <= {1'b1,data,1'b0};
            left <= 10;
            tcnt <= N'(CPB-1);
        end else if (busy) begin
            if (tcnt == 0) begin
                frame <= {1'b1,frame[9:1]};
                left <= left - 1'b1;
                tcnt <= N'(CPB-1);
            end else tcnt <= tcnt - 1'b1;
        end
    end

    // Phase 1 checks the start bit. Phases 2..9 sample the payload.
    always_ff @(posedge clk) begin
        valid <= 0;
        framing <= 0;
        if (rst) begin
            sync <= 3;
            phase <= 0;
            rcnt <= 0;
            value <= 0;
        end else begin
            sync <= {sync[0],rx};
            if (phase == 0) begin
                if (!sync[1]) begin
                    phase <= 1;
                    rcnt <= N'(CPB/2-1);
                end
            end else if (rcnt != 0) rcnt <= rcnt - 1'b1;
            else begin
                rcnt <= N'(CPB-1);
                phase <= phase + 1'b1;
                case (phase)
                    1: if (sync[1]) phase <= 0;
                    10: begin
                        valid <= sync[1];
                        framing <= !sync[1];
                        phase <= 0;
                    end
                    default: value <= {sync[1],value[7:1]};
                endcase
            end
        end
    end
endmodule
