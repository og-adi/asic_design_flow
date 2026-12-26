// Day 7: Gate-Level Simulation (GLS) testbench for ../day3/tutorial_day3/top.v
// Note: Requires Verilog simulation models for BUF, INV, NAND2, and DFFRNQ
// (with `specify` blocks to honor SDF IOPATH delays and TIMINGCHECK rules).

`timescale 1ps/1ps

module tb_gls;
    reg  a, b, clk, reset;
    wire out;

    // Instantiate the gate-level netlist (active-low async reset: RN)
    top u_top (
        .a     (a),
        .b     (b),
        .clk   (clk),
        .reset (reset),
        .out   (out)
    );

    // Back-annotate SDF delays when compiled with -DUSE_SDF
    // Tip: Always inspect sdf.log to confirm zero unmatched instances/arcs.
`ifdef USE_SDF
    initial begin
        $display("Annotating top_gls.sdf (MAXIMUM corner)...");
        $sdf_annotate("top_gls.sdf", u_top, , "sdf.log", "MAXIMUM");
    end
`endif

    // 1000 ps clock period (1 GHz) matching Day 3-5 SDC files
    initial clk = 1'b0;
    always #500 clk = ~clk;

    // Waveform dump and live monitor (watch for unexpected X values!)
    initial begin
        $dumpfile("tb_gls.vcd");
        $dumpvars(0, tb_gls);
        $monitor("t=%0t ps | rst_n=%b a=%b b=%b | out=%b", $time, reset, a, b, out);
    end

    // Apply stimulus aligned away from clock edges to observe clean propagation
    initial begin
        reset = 1'b0;  // Assert active-low reset
        a     = 1'b0;
        b     = 1'b0;

        #1200;
        @(negedge clk);
        reset = 1'b1;  // Release reset safely away from posedge clk

        // Drive inputs for several clock cycles to flush F1 -> F2 -> F3 -> out
        @(negedge clk); b = 1'b1; a = 1'b1;
        @(negedge clk); b = 1'b0; a = 1'b1;
        @(negedge clk); b = 1'b1; a = 1'b0;
        @(negedge clk); b = 1'b1; a = 1'b1;

        repeat (4) @(posedge clk);
        #200;
        $display("GLS finished at t=%0t ps", $time);
        $finish;
    end
endmodule
