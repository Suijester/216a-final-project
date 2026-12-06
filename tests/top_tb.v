`timescale 1ps/1ps

module top_tb();

reg clk, reset_n, req_valid, req_cin, req_write;
wire req_ready;
reg [1:0] req_unit;
reg [2:0] req_opcode;
reg [63:0] req_a, req_b;
reg [3:0] req_addr;
wire resp_valid;
wire [64:0] resp_data;
wire [1:0] resp_unit;

localparam ALU = 2'b00;
localparam ADD = 2'b01;
localparam REG = 2'b10;

localparam HALF_CLK = 300;

integer seed, stall_cycles, timeout;
integer total_reqs_sent;
integer total_resps_rcvd;

// Scoreboard FIFO
localparam SB_DEPTH = 1024;
reg [64:0] exp_data_mem [0:SB_DEPTH - 1];
reg [1:0] exp_unit_mem [0:SB_DEPTH - 1];
reg [$clog2(SB_DEPTH)-1:0] rd_ptr, wr_ptr;

//model of the 16 * 16 rf
reg [15:0] shadow_reg [0:15];

Project_Top uut(
    .clk(clk),
    .reset_n(reset_n),
    .req_valid(req_valid),
    .req_ready(req_ready),
    .req_unit(req_unit),
    .req_opcode(req_opcode),
    .req_a(req_a),
    .req_b(req_b),
    .req_addr(req_addr),
    .req_cin(req_cin),
    .req_write(req_write),
    .resp_valid(resp_valid),
    .resp_data(resp_data),
    .resp_unit(resp_unit)
);

// Setup clk
initial clk = 1'b0;
always #HALF_CLK clk = ~clk;

initial begin
    seed = 14523;
    total_reqs_sent = 0;
    total_resps_rcvd = 0;
    stall_cycles = 0;

    reset_dut;

    if ($test$plusargs("POWER")) begin
        // Power evaluation
        $dumpfile("power.vcd");
        $dumpvars(0, uut);

        test_power;

        $display("Power evaluation complete");
    end else begin
        // Functional verification
        test_alu;
        test_adder;
        test_regfile;
        test_fifo;
        test_backpressure;
        test_wakeup;
        test_consecutive;
        test_reset;
        test_random;

        drain;

        $display("----------------------------------------");
        $display("FIFO Coverage Summary");
        $display("----------------------------------------");
        $display("Simultaneous push/pop:      %0d", simultaneous_count);
        $display("Simultaneous push/pop full: %0d", full_pop_push_count);
        $display("Read pointer wraparounds:   %0d", rd_wrap_count);
        $display("Write pointer wraparounds:  %0d", wr_wrap_count);
        $display("----------------------------------------");
        $display("Total requests accepted:    %0d", total_reqs_sent);
        $display("Total responses verified:   %0d", total_resps_rcvd);
        $display("----------------------------------------");
        $display("All tests passed! Total verified responses: %0d", total_resps_rcvd);
    end

    $finish;
end




//reference models
function [15:0] alu_expected;
    input [7:0] a, b;
    input [2:0] opcode;

    begin
        case (opcode)
            3'b000:  alu_expected = a + b;
            3'b001:  alu_expected = a - b;
            3'b010:  alu_expected = a * b;
            3'b011:  alu_expected = a & b;
            3'b100:  alu_expected = a ^ b;
            3'b110:  alu_expected = 4 * (a - b);
            default: alu_expected = 16'h0000;
        endcase
    end
endfunction

function [64:0] adder_expected;
    input [63:0] a,b;
    input cin;
    begin
        adder_expected =  {1'b0, a} + {1'b0, b} + {64'b0, cin};
    end
endfunction

//helper tasks
// Make sure all ALU requests finish before termination
task drain;
    integer t;
    begin
        t = 0;

        while (rd_ptr != wr_ptr) begin
            @(negedge clk);
            t = t + 1;

            if (t > 1000) begin
                $display("Fail: Response timeout (rd=%0d, wr=%0d)", rd_ptr, wr_ptr);
                $finish;
            end
        end
    end
endtask

task quiet;
    begin
        drain;
        repeat (20) @(negedge clk);
    
        if (fu_active !== 3'b000 ||
            fu_waking !== 3'b000) begin
            $display("Fail: FUs not asleep after drain");
            $finish;
        end

        if (fifo_occupancy != 0 ||
            outstanding != 0) begin
            $display("Fail: Pending transactions after drain");
            $finish;
        end
    end

endtask

task send_req;
    input [1:0] unit;
    input [2:0] opcode;
    input [63:0] a;
    input [63:0] b;
    input [3:0] addr;
    input cin;
    input wr_en;

    begin
        req_valid  = 1'b1;
        req_unit   = unit;
        req_opcode = opcode;
        req_a      = a;
        req_b      = b;
        req_addr   = addr;
        req_cin    = cin;
        req_write  = wr_en;
        timeout = 0;

        // Wait for acceptance on active clock edge
        @(posedge clk);
        while (!req_ready) begin
            stall_cycles = stall_cycles + 1;
            timeout = timeout + 1;
            if (timeout > 5000) begin
                $display("Fail: Backpressure deadlock");
                $finish;
            end
            @(posedge clk);
        end

        // Deassert valid on negedge after accepted
        @(negedge clk);
        req_valid = 1'b0;
    end
endtask

task reset_dut;
    begin 
        reset_n    = 1'b0;
        req_valid  = 1'b0;
        req_unit   = 2'b0;
        req_opcode = 3'b0;
        req_a      = 64'b0;
        req_b      = 64'b0;
        req_addr   = 4'b0;
        req_cin    = 1'b0;
        req_write  = 1'b0;

        #1;
        if (req_ready !== 1'b0 || resp_valid !== 1'b0 || fu_active !== 3'b000 || fu_waking !== 3'b000) begin
            $display("Fail: Asynchronous reset");
            $finish;
        end

        repeat (3) @(negedge clk); // Assert reset long enough
        if (req_ready !== 1'b0 || resp_valid !== 1'b0) begin
            $display("Fail: req_ready or resp_valid not zero during reset");
            $finish;
        end

        #1;
        reset_n = 1'b1;
        @(negedge clk);
    end
endtask

//test tasks
task test_alu;
    reg [7:0] a, b;
    integer k, op, c;

    begin
        $display("Test ALU");
        // Edge cases
        send_req(ALU, 3'b010, {56'h0, 8'hff}, {56'h0, 8'hff}, 4'd0, 1'b0, 1'b0); // expected 16'hFE01
        send_req(ALU, 3'b000, {56'h0, 8'hff}, {56'h0, 8'hff}, 4'd0, 1'b0, 1'b0); // expected 16'h01FE
        send_req(ALU, 3'b001, {56'h0, 8'h00}, {56'h0, 8'hff}, 4'd0, 1'b0, 1'b0); // expected 16'hFF01
        send_req(ALU, 3'b110, {56'h0, 8'h00}, {56'h0, 8'hff}, 4'd0, 1'b0, 1'b0); // expected 16'hFC04
        send_req(ALU, 3'b110, {56'h0, 8'hff}, {56'h0, 8'h00}, 4'd0, 1'b0, 1'b0); // expected 16'h03FC

        // Corner + random cases across all opcodes and carry-ins
        for (k = 0; k < 36; k = k + 1) begin
            case (k)
                0: begin a = 8'd0;   b = 8'd0;   end
                1: begin a = 8'd255; b = 8'd255; end
                2: begin a = 8'd0;   b = 8'd255; end
                3: begin a = 8'd255; b = 8'd0;   end
                default: begin
                    a = $random(seed);
                    b = $random(seed);
                end
            endcase

            for (op = 0; op < 8; op = op + 1) begin
                for (c = 0; c < 2; c = c + 1) begin
                    send_req(ALU, op[2:0], {56'haaaaaaaaaaaaaa, a}, {56'haaaaaaaaaaaaaa, b}, 4'd0, c[0], 1'b0);
                end
            end
        end

        quiet;
    end
endtask



task test_adder;
    integer k;
    reg [63:0] a,b;
    reg cin;
    begin
        $display("Test adder");
        // Edge cases
        send_req(ADD, 3'd0, 64'd0, 64'd0, 4'd0, 1'b1, 1'b0);
        send_req(ADD, 3'd0, 64'd0, 64'd0, 4'd0, 1'b0, 1'b0);
        send_req(ADD, 3'd0, 64'hffffffffffffffff, 64'd0, 4'd0, 1'b1, 1'b0);
        send_req(ADD, 3'd0, 64'hffffffffffffffff, 64'd1, 4'd0, 1'b0, 1'b0);
        send_req(ADD, 3'd0, 64'hffffffffffffffff, 64'hffffffffffffffff, 4'd0, 1'b1, 1'b0);

        for (k = 0; k < 20; k = k + 1) begin
            a = {$random(seed), $random(seed)};
            b = {$random(seed), $random(seed)};
            cin = $random(seed) & 1'b1;
            send_req(ADD, 3'd0, a, b, 4'b0, cin, 1'b0);
        end

        quiet;
    end
endtask

task test_regfile;
    integer addr;
    reg [15:0] wval;
    begin 
        $display("Test Regfile");

        //should read 0 after init before writing
        for (addr = 0; addr < 16; addr = addr + 1) begin
            send_req(REG, 3'd0, 64'd0, 64'd0, addr[3:0], 1'b0, 1'b0);
        end

        //write to all 16 reg
        for (addr = 0; addr < 16; addr = addr + 1) begin
            wval = 16'hA500 + addr[15:0];
            send_req(REG, 3'd0, {48'haaaaaaaaaaaa, wval}, 64'd0, addr[3:0], 1'b0, 1'b1);
        end

        //enter SLEEP, make sure values retained
        quiet;
        for (addr = 0; addr < 16; addr = addr + 1) begin
            send_req(REG, 3'd0, 64'd0, 64'd0, addr[3:0], 1'b0, 1'b0);
        end

        // Overwrite even addresses and read back immediately
        for (addr = 0; addr < 16; addr = addr + 2) begin
            wval = 16'h5A00 ^ addr[15:0];
            send_req(REG, 3'd0, {48'd0, wval}, 64'd0, addr[3:0], 1'b0, 1'b1);
            send_req(REG, 3'd0, 64'd0, 64'd0, addr[3:0], 1'b0, 1'b0);
        end
        quiet;

    end
endtask

task test_fifo;
    integer k;
    begin
        $display("Test FIFO");
        quiet;
        //send 8 back to back requests
        for (k = 0; k < 8; k = k + 1) begin
            send_req(ADD, 3'd0, {56'd0, k[7:0]}, 64'd100, 4'd0, 1'b0, 1'b0);
        end
        quiet;
    end
endtask

task test_backpressure;
    integer k;
    begin
        $display("Test backpressure");
        quiet;
        stall_cycles = 0;

        //keep req_valid continuously asserted for 6 req
        for (k = 0; k < 6; k = k + 1) begin
            send_req(ALU, 3'b000, {56'd0, k[7:0]}, 64'd1, 4'd0, 1'b0, 1'b0);
        end

        if (stall_cycles == 0) begin
            $display("Fail: req_ready never deasserted under 6-request burst");
            $finish;
        end

        quiet;
    end
endtask

task test_wakeup;
    begin
        $display("Test wakeup");
        quiet;

        send_req(ALU, 3'd0, 64'd3, 64'd4, 4'd0, 1'b0, 1'b0);
        quiet;

        send_req(ADD, 3'd0, 64'd0, 64'd1, 4'd0, 1'b0, 1'b0);
        quiet;

        send_req(REG, 3'd0, 64'd0, 64'd0, 4'd0, 1'b0, 1'b0);
        quiet;

        $display("Wakeup test passed");
    end
endtask

task test_consecutive;
    begin
        $display("Test consecutive");
        quiet;
        send_req(ALU, 3'b000, 64'd3, 64'd4, 4'd0, 1'b0, 1'b0);
        send_req(ALU, 3'b010, 64'd5, 64'd6, 4'd0, 1'b0, 1'b0);
        send_req(ALU, 3'b001, 64'd9, 64'd2, 4'd0, 1'b0, 1'b0);
        send_req(ADD, 3'b000, 64'd100, 64'd200, 4'd0, 1'b0, 1'b0);
        send_req(REG, 3'b000, 64'h1234, 64'd0,  4'd3, 1'b0, 1'b1);
        send_req(ALU, 3'b100, 64'hFF,   64'h0F,  4'd0, 1'b0, 1'b0);
        send_req(REG, 3'b000, 64'd0,    64'd0,  4'd3, 1'b0, 1'b0);
        quiet;
    end
endtask

task test_reset;
integer t;
    begin 
        t = 0;
        $display("Test reset");
        quiet;

        send_req(ALU, 3'b000, 64'd1, 64'd2, 4'd0, 1'b0, 1'b0);
        send_req(ADD, 3'b000, 64'd3, 64'd4, 4'd0, 1'b0, 1'b0);
        send_req(REG, 3'b000, 64'd5, 64'd6,  4'd4, 1'b0, 1'b1);

        //reset mid-wake-up
        while (fu_waking[ALU] != 1'b1) begin
            @(negedge clk); 
            t = t + 1;

            if (t > 200) begin
                $display("Fail: ALU never entered WAKING");
                $finish;
            end
        end
        
        #100;
        reset_dut;

        //make sure no delayed response emerge
        repeat (30) begin
            @(posedge clk);
            if (resp_valid) begin
                $display("Fail: Resp_valid should be low because of mid request reset");
                $finish;
            end
        end

        @(negedge clk);
        send_req(ADD, 3'b000, 64'd55, 64'd66, 4'd0, 1'b0, 1'b0);
        t = 0;
        while (executing[ADD] != 1'b1) begin
            @(negedge clk); //req is now executing
            t = t + 1;

            if (t>200) begin
                $display("Fail: ADD never entered execution");
                $finish;
            end
        end
        
        #100;
        reset_dut;

        //confirm normal operation + previous request not completed
        send_req(REG, 3'b000, 64'd0, 64'd0, 4'd4, 1'b0, 1'b0);
        quiet;
    end
endtask

task test_random;
    integer n;
    reg [1:0] u;
    reg [2:0] op;
    reg [63:0] a, b;
    reg [3:0] addr;
    reg cin, wr_en;
    begin
        $display("Test Random (300 requests)");

        for (n = 0; n < 300; n = n + 1) begin
            u = $unsigned($random(seed)) % 3;
            op    = $random(seed);
            a     = {$random(seed), $random(seed)};
            b     = {$random(seed), $random(seed)};
            addr  = $random(seed);
            cin   = $random(seed);
            wr_en = $random(seed);

            send_req(u, op, a, b, addr, cin, wr_en);
        end
        quiet;
    end
endtask

task test_power;
    integer n;
    integer power_seed;
    reg [2:0] op;
    reg [63:0] a, b;
    reg [3:0] addr;
    reg cin, wr_en;

    time start_time, end_time;
    integer elapsed_cycles;
    integer start_responses, completed_requests;

    begin
        $display("Power evaluation (300 requests)");

        power_seed = 14523;

        start_time = $time;
        start_responses = total_resps_rcvd;
        for (n = 0; n < 100; n = n + 1) begin
            // ALU: cycle through opcodes 0-7
            op = n % 8;
            a = {$random(power_seed), $random(power_seed)};
            b = {$random(power_seed), $random(power_seed)};

            send_req(ALU, op, a, b, 4'd0, 1'b0, 1'b0);

            // ADD: random operands and carry-in
            a = {$random(power_seed), $random(power_seed)};
            b = {$random(power_seed), $random(power_seed)};
            cin = $random(power_seed);

            send_req(ADD, 3'd0, a, b, 4'd0, cin, 1'b0);

            // REG: alternate writes and reads
            a = {$random(power_seed), $random(power_seed)};
            addr = $random(power_seed);
            wr_en = (n % 2 == 0);

            send_req(REG, 3'd0, a, 64'd0, addr, 1'b0, wr_en);
        end

        drain;
        end_time = $time;

        elapsed_cycles = (end_time - start_time) / (2 * HALF_CLK);
        completed_requests = total_resps_rcvd - start_responses;

        $display("Completed requests: %0d", completed_requests);
        $display("Elapsed cycles: %0d", elapsed_cycles);
        $display("Measurement duration: %0t ps", end_time - start_time);
    end
endtask

// scoreboard 
reg [64:0] next_exp_data;
integer i;


always @(*) begin
    case (req_unit)
        ALU: next_exp_data = {49'b0, alu_expected(req_a[7:0], req_b[7:0], req_opcode)};
        ADD: next_exp_data = adder_expected(req_a, req_b, req_cin);
        REG: begin
                if (req_write) begin
                    next_exp_data = 65'd0;
                end else begin
                    next_exp_data = {49'b0, shadow_reg[req_addr]};
                end
            end
        default: begin
            next_exp_data = 65'd0;
        end
    endcase  
end

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        rd_ptr <= 0;
        wr_ptr <= 0;
        for (i = 0 ; i < 16; i = i + 1) begin
            shadow_reg[i] <= 16'h0000;
        end
    end else begin
        if (req_valid && req_ready) begin
            if (req_unit !== ALU && req_unit !== ADD && req_unit !== REG) begin
                $display("Fail: Invalid req_unit %b", req_unit);
                $finish;
            end

            if (req_unit == REG && req_write) begin
                shadow_reg[req_addr] <= req_a[15:0];
            end

            if (wr_ptr + 1'b1 == rd_ptr) begin
                $display("Fail: Scoreboard FIFO overflow");
                $finish;
            end

            exp_unit_mem[wr_ptr] <= req_unit;
            exp_data_mem[wr_ptr] <= next_exp_data;
            wr_ptr <= wr_ptr + 1'b1;
            total_reqs_sent <= total_reqs_sent + 1;
        end

        if (resp_valid) begin
            if (rd_ptr == wr_ptr) begin
                $display("Fail: unexpected response at time %0t", $time);
                $finish;
            end
            if (resp_unit !== exp_unit_mem[rd_ptr]) begin
                $display("Fail: incorrect response unit (expected %b, received %b)",
                            exp_unit_mem[rd_ptr], resp_unit);
                $finish;
            end

            if (resp_data !== exp_data_mem[rd_ptr]) begin
                $display("Fail: incorrect result for unit %b", resp_unit);
                $display("Expected: %h", exp_data_mem[rd_ptr]);
                $display("Received: %h", resp_data);
                $finish;
            end

            rd_ptr <= rd_ptr + 1'b1;
            total_resps_rcvd <= total_resps_rcvd + 1;
        end
    end
end

//fifo checks
wire fifo_push;
wire fifo_pop;
wire fifo_full;
wire fifo_empty;

assign fifo_push  = uut.fifo_push;
assign fifo_pop   = uut.fifo_pop;
assign fifo_full  = uut.fifo_full;
assign fifo_empty = uut.fifo_empty;


integer fifo_occupancy, outstanding;
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        fifo_occupancy <= 0;
        outstanding <= 0;
    end else begin
        // Check FIFO occupancy
        if (fifo_occupancy > 3 || fifo_occupancy < 0) begin
            $display("Fail: Invalid FIFO occupancy");
            $finish;
        end

        // can't pop empty fifo
        if (fifo_empty && fifo_pop) begin
            $display("Fail: Pop from empty FIFO");
            $finish;
        end

        // can't push to full FIFO (unless also popping at the same time)
        if (fifo_full && fifo_push && !fifo_pop) begin
            $display("Fail: Push to full FIFO");
            $finish;
        end

        // must accept request if full but popping
        if (fifo_full && fifo_pop && req_valid) begin
            if (!req_ready || !fifo_push) begin
                $display("Fail: Full FIFO rejected request during pop");
                $finish;
            end
        end

        // check full and empty flags against reference
        if (fifo_full !== (fifo_occupancy == 3)) begin
            $display("Fail: Incorrect FIFO full flag");
            $finish;
        end

        if (fifo_empty !== (fifo_occupancy == 0)) begin
            $display("Fail: Incorrect FIFO empty flag");
            $finish;
        end

        // update reference FIFO occupancy
        case ({fifo_push, fifo_pop})
            2'b10: fifo_occupancy <= fifo_occupancy + 1;
            2'b01: fifo_occupancy <= fifo_occupancy - 1;
        endcase

        // check outstanding requests
        if (outstanding > 4 || outstanding < 0) begin
            $display("Fail: Invalid outstanding request count");
            $finish;
        end

        // update outstanding request count
        case ({(req_valid && req_ready), resp_valid})
            2'b10: outstanding <= outstanding + 1;
            2'b01: outstanding <= outstanding - 1;
        endcase

        if (fifo_push !== (req_valid && req_ready)) begin
            $display("Fail: FIFO push does not match handshake");
            $finish;
        end
    end
end

//fifo coverage
integer simultaneous_count;
integer full_pop_push_count;
integer rd_wrap_count;
integer wr_wrap_count;

initial begin
    simultaneous_count = 0;
    full_pop_push_count = 0;
    rd_wrap_count = 0;
    wr_wrap_count = 0;
end

always @(posedge clk) begin
    if (reset_n) begin

        if (fifo_push && fifo_pop)
            simultaneous_count = simultaneous_count + 1;

        if (fifo_full && fifo_push && fifo_pop)
            full_pop_push_count = full_pop_push_count + 1;

        if (fifo_pop && !fifo_empty &&
            uut.my_fifo.rd_ptr[1:0] == 2'd2)
            rd_wrap_count = rd_wrap_count + 1;

        if (fifo_push && (!fifo_full || fifo_pop) &&
            uut.my_fifo.wr_ptr[1:0] == 2'd2)
            wr_wrap_count = wr_wrap_count + 1;
    end
end

//power controller test
wire [2:0] fu_active;
wire [2:0] fu_waking;
wire [2:0] fu_start;
wire [2:0] fu_done;
wire [2:0] wake_req;
wire [2:0] sleep_req;

assign fu_active = uut.fu_active;
assign fu_waking = uut.my_power_controller.fu_waking;
assign fu_start  = uut.fu_start;
assign fu_done   = uut.fu_done;
assign wake_req  = uut.wake_req;
assign sleep_req = uut.sleep_req;

integer wake_cycles [0:2];
reg [2:0] check_active, check_sleep;
integer p, q;

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        for (p = 0; p < 3; p = p + 1)
            wake_cycles[p] <= 0;

        check_active <= 3'b000;
        check_sleep <= 3'b000;
    end else begin
        for (p = 0; p < 3; p = p + 1) begin
            if (wake_req[p])
                wake_cycles[p] <= 10;
            else if (wake_cycles[p] > 0)
                wake_cycles[p] <= wake_cycles[p] - 1;

            check_active[p] <= (wake_cycles[p] == 1);
        end

        check_sleep <= sleep_req;
    end
end

always @(negedge clk) begin
    if (reset_n) begin
        for (q = 0; q < 3; q = q + 1) begin
            if (fu_waking[q] !== (wake_cycles[q] > 0)) begin
                $display("Fail: Incorrect wake duration for FU %0d", q);
                $finish;
            end
        end

        if ((check_active & ~fu_active) !== 3'b000) begin
            $display("Fail: FU did not activate after 10 cycles");
            $finish;
        end

        if ((check_sleep & (fu_active | fu_waking)) !== 3'b000) begin
            $display("Fail: FU did not enter SLEEP");
            $finish;
        end
    end
end

reg [2:0] executing, wake_available, completed;
integer s;

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        executing <= 0;
        wake_available <= 0;
        completed <= 0;
    end else begin
        // Execution only while active
        if ((fu_start & ~fu_active) !== 3'b000) begin
            $display("Fail: Execution while inactive");
            $finish;
        end

        // Only one FU in service
        case (fu_active | fu_waking)
            3'b000, 3'b001, 3'b010, 3'b100: ;
            default: begin
                $display("Fail: Multiple FUs in service");
                $finish;
            end
        endcase

        for (s = 0; s < 3; s = s + 1) begin
            if (wake_req[s])
                wake_available[s] <= 1'b1;

            if (fu_start[s]) begin
                if (!wake_available[s] || executing[s]) begin
                    $display("Fail: Invalid start for FU %0d", s);
                    $finish;
                end

                wake_available[s] <= 1'b0;
                executing[s] <= 1'b1;
            end

            if (fu_done[s]) begin
                if (!executing[s]) begin
                    $display("Fail: Done without start");
                    $finish;
                end

                executing[s] <= 1'b0;
                completed[s] <= 1'b1;
            end

            if (sleep_req[s]) begin
                if (!completed[s] && !fu_done[s]) begin
                    $display("Fail: Sleep before completion");
                    $finish;
                end

                completed[s] <= 1'b0;
                wake_available[s] <= 1'b0;
            end
        end
    end
end

//resp_valid handshake test
reg prev_resp_valid;

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        prev_resp_valid <= 1'b0;
    end else begin
        if (resp_valid && prev_resp_valid) begin
            $display("Fail: resp_valid held high");
            $finish;
        end

        if ((req_ready !== 1'b0 &&
             req_ready !== 1'b1) ||
            (resp_valid !== 1'b0 &&
             resp_valid !== 1'b1)) begin
            $display("Fail: Unknown handshake signal");
            $finish;
        end

        prev_resp_valid <= resp_valid;
    end
end

endmodule