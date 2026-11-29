module power_controller #(
    parameter WAKE_CYCLES = 10
) (
    input wire clk,
    input wire reset_n,
    input wire [2:0] wake_req,          // One-hot, {REG, ADD, ALU}
    input wire [2:0] sleep_req,         // One-hot, {REG, ADD, ALU}
    output wire [2:0] fu_active,        // One only in ACTIVE
    output wire [2:0] fu_waking         // One only in WAKING
);

    // State encodings
    localparam [1:0] SLEEP = 2'b00;
    localparam [1:0] WAKING = 2'b01;
    localparam [1:0] ACTIVE = 2'b10;

    // Counter holding WAKE_CYCLES-1 (default is 9)
    localparam CNT_W = (WAKE_CYCLES > 2) ? ($clog2(WAKE_CYCLES)) : 1;
    localparam [CNT_W-1:0] CNT_LOAD = WAKE_CYCLES - 1;
    localparam [CNT_W-1:0] CNT_ZERO = {CNT_W{1'b0}};

    // One FSM and counter per FU
    genvar i;
    generate
        for (i = 0; i < 3; i = i + 1) begin : g_fu
            reg [1:0] state, next_state;
            reg [CNT_W-1:0] cnt, next_cnt;

            // State and counter registers
            always @(posedge clk or negedge reset_n) begin
                if (!reset_n) begin
                    state <= SLEEP;
                    cnt <= CNT_ZERO;
                end
                else begin
                    state <= next_state;
                    cnt <= next_cnt;
                end
            end

            // Next state and counter logic
            always @(*) begin
                next_state = state;
                next_cnt = cnt;
                case (state)
                    SLEEP: begin
                        if (wake_req[i]) begin
                            next_state = WAKING;
                            next_cnt = CNT_LOAD;
                        end
                    end
                    WAKING: begin
                        if (cnt == CNT_ZERO)
                            next_state = ACTIVE;
                        else
                            next_cnt = cnt - 1'b1;
                    end
                    ACTIVE: begin
                        if (sleep_req[i])
                            next_state = SLEEP;
                    end
                    default: begin
                        next_state = SLEEP;
                        next_cnt = CNT_ZERO;
                    end
                endcase
            end

            // Output logic
            assign fu_waking[i] = state[0];
            assign fu_active[i] = state[1];
        end
    endgenerate

endmodule