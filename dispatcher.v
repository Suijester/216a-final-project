module dispatcher (
    input wire clk,
    input wire reset_n,

    // FIFO interface
    input wire fifo_empty,
    input wire [138:0] fifo_head,
    output wire fifo_pop,

    // power controller interface
    output reg [2:0] wake_req,
    output reg [2:0] sleep_req,
    input wire [2:0] fu_active,

    // functional unit inputs
    output reg [2:0] fu_start,

    output wire [7:0] ALU_a,
    output wire [7:0] ALU_b,
    output wire [2:0] ALU_opcode,

    output wire [3:0] rf_addr,
    output wire rf_write,
    output wire [15:0] rf_wdata,

    output wire [63:0] adder_a,
    output wire [63:0] adder_b,
    output wire adder_cin,

    // functional unit outputs
    input wire [2:0] fu_done,

    input wire [15:0] ALU_result,
    input wire [15:0] rf_result,
    input wire [63:0] adder_result,
    input wire adder_cout,

    // external interface
    output reg resp_valid,
    output reg [1:0] resp_unit,
    output reg [64:0] resp_data
);

    // dispatcher states
    localparam IDLE = 2'd0;
    localparam WAKE = 2'd1;
    localparam EXECUTE = 2'd2;
    localparam RESPOND = 2'd3;

    reg [1:0] state_q, state_d;

    // pop on transition
    assign fifo_pop = (state_q == IDLE && !fifo_empty);

    // current request's states
    reg [1:0] req_unit;
    reg [2:0] req_opcode;
    reg [63:0] req_a, req_b;
    reg [3:0] req_addr;
    reg req_cin;
    reg req_write;

    // transition from wake -> ex and ex -> resp
    wire ex_start, resp_start;

    assign ex_start = fu_active[req_unit] && state_q == WAKE;
    assign resp_start = fu_done[req_unit] && state_q == EXECUTE;

    // generate onehot signals based on current served request and next request
    wire [2:0] head_onehot, req_onehot; 
    
    assign head_onehot = 3'b001 << fifo_head[138:137];
    assign req_onehot = 3'b001 << req_unit;

    // all inputs to FUs from currently served req
    assign ALU_a = req_a[7:0];
    assign ALU_b = req_b[7:0];
    assign ALU_opcode = req_opcode;
    
    assign rf_addr = req_addr;
    assign rf_write = req_write;
    assign rf_wdata = req_a[15:0];

    assign adder_a = req_a;
    assign adder_b = req_b;
    assign adder_cin = req_cin;

    // next-state logic
    always @(*) begin
        case (state_q)
            IDLE: state_d = (fifo_empty) ? IDLE : WAKE;
            WAKE: state_d = (fu_active[req_unit]) ? EXECUTE : WAKE;
            EXECUTE: state_d = (fu_done[req_unit]) ? RESPOND : EXECUTE;
            RESPOND: state_d = IDLE; // static one cycle latency
            default: state_d = IDLE;
        endcase
    end

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state_q <= IDLE;
            resp_valid <= 1'b0;
            
            sleep_req <= 3'd0;
            wake_req <= 3'd0;
            fu_start <= 3'd0;

        end else begin
            state_q <= state_d;
            resp_valid <= 1'b0;

            sleep_req <= 3'd0;
            wake_req <= 3'd0;
            fu_start <= 3'd0;

            // accept new request & wake FU
            if (fifo_pop) begin
                wake_req <= head_onehot;
            end

            // begin execution of FU
            if (ex_start) begin
                fu_start <= req_onehot;
            end

            // turn off FU and accept responses
            if (resp_start) begin
                resp_valid <= 1'b1;
                sleep_req <= req_onehot;
            end
        end
    end

    // don't reset req or resp state variables, reduce need for async ff reset & minimize reset network
    always @(posedge clk) begin
        if (fifo_pop) begin
            req_unit <= fifo_head[138:137];
            req_opcode <= fifo_head[136:134];

            req_a <= fifo_head[133:70];
            req_b <= fifo_head[69:6];
                
            req_addr <= fifo_head[5:2];
            req_cin <= fifo_head[1];
            req_write <= fifo_head[0];
        end

        if (resp_start) begin
            resp_unit <= req_unit;

            // ALU is 00, adder is 01, rf is 10
            if (req_unit == 2'd0) begin
                resp_data <= {49'b0, ALU_result};
            end else if (req_unit == 2'd1) begin
                resp_data <= {adder_cout, adder_result};
            end else begin
                resp_data <= (req_write) ? 65'd0 : {49'b0, rf_result};
            end
        end
    end

endmodule
