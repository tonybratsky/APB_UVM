`timescale 1ns/1ps

module sync #(
    parameter real FREQ_MHz     = 100.0,
    parameter int  RESET_cycles = 32
)(
    output logic clk,
    output logic resetn
);

    localparam real CLOCK_half_period_NS = 500.0 / FREQ_MHz;

    // Clock generation
    initial begin
        clk = 1'b0;

        forever #(CLOCK_half_period_NS)
            clk = ~clk;
    end

    // Reset generation
    initial begin
        resetn = 1'b0;

        repeat (RESET_cycles) @(posedge clk);

        @(negedge clk);
        resetn = 1'b1;
    end

endmodule : sync