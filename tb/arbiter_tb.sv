module arbiter_tb;
    timeunit 1ps;
    timeprecision 1ps;
    logic clk = 1'b0;
    logic rst;
    logic [3:0] req, enable, grant;
    time period_ps;
    int timeout_cycles, dump_fsdb;
    arbiter dut (.*);

    initial begin
        if (!$value$plusargs("CLOCK_PERIOD_PS=%d", period_ps)) period_ps = 64'd1000;
        if (period_ps < 4) $fatal(1, "Use a period of at least 4 ps");
        forever #(period_ps/2) clk = ~clk;
    end

    initial begin
        if (!$value$plusargs("SIM_TIMEOUT=%d", timeout_cycles)) timeout_cycles = 200;
        repeat (timeout_cycles) @(posedge clk);
        $fatal(1, "Simulation timeout");
    end

    initial begin
        if ($value$plusargs("DUMP_FSDB=%d", dump_fsdb) && dump_fsdb) begin
            $fsdbDumpfile("dump.fsdb");
            $fsdbDumpvars(0, arbiter_tb);
        end
    end

    bit initialized;
    logic [3:0] previous;
    task automatic step(bit reset, logic [3:0] requests, logic [3:0] expected, string label, logic [3:0] enables = 4'b1111);
        @(negedge clk);
        rst = reset;
        req = requests;
        enable = enables;
        #1;
        if (initialized && grant !== previous)
            $fatal(1, "%s: grant changed before the rising edge", label);
        @(posedge clk);
        #1;
        if (grant !== expected)
            $fatal(1, "%s: req=%b enable=%b expected grant=%b got=%b", label, req, enable, expected, grant);
        previous = expected;
        initialized = 1'b1;
    endtask

    initial begin
        step(1, 15, 0, "reset with requests");
        step(0, 15, 1, "first winner");
        step(0, 2, 2, "empty preferred pair");
        step(0, 0, 0, "idle");
        step(0, 15, 4, "resume");
        step(0, 15, 1, "left pair history");
        step(0, 15, 8, "right pair history");
        step(0, 15, 2, "left sibling");
        step(0, 8, 8, "empty preferred leaf");
        step(0, 8, 8, "repeat sole requester");
        step(0, 15, 1, "forced winner updates root");
        step(0, 15, 4, "forced winner updates pair");
        step(1, 8, 0, "midstream reset");
        step(0, 15, 1, "root and left reset");
        step(0, 15, 4, "right reset");
        step(1, 15, 0, "reset before masking");
        step(0, 15, 2, "preferred leaf disabled", 4'b1110);
        step(0, 15, 0, "all disabled", 4'b0000);
        step(0, 3, 0, "only disabled clients request", 4'b1100);
        step(0, 15, 4, "resume with preserved history");
        step(0, 15, 8, "preferred pair disabled", 4'b1100);
        step(0, 15, 1, "re-enabled pair retains history");
        $display("arbiter_tb PASS");
        $finish;
    end
endmodule
