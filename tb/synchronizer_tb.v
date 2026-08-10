`timescale 1ns / 1ns
/*
    Testbench for synchronizer module
*/
module synchronizer_tb;

// Parameters
parameter DATA_WIDTH = 8;
parameter CLK_PERIOD = 10; // 100 MHz destination clock

// DUT signals
reg                    clk_dest;
reg                    rst_dest;
reg  [DATA_WIDTH-1:0]  data_in;
wire [DATA_WIDTH-1:0]  data_out;

// DUT instantiation
synchronizer #(
    .DATA_WIDTH(DATA_WIDTH)
) dut (
    .clk_dest (clk_dest),
    .rst_dest  (rst_dest),
    .data_in   (data_in),
    .data_out  (data_out)
);

// Clock generation
always #(CLK_PERIOD / 2) clk_dest = ~clk_dest;

// Test counters
integer i;
integer correct_count;
integer error_count;
integer total_tests;

initial begin
    // Couters initialization
    correct_count = 0;
    error_count = 0;
    total_tests = 0;

    // Inputs initialization
    clk_dest = 0;
    rst_dest = 1; 
    data_in  = 0;

    // Testcase 1: Reset behavior
    total_tests = total_tests + 1;
    rst_dest = 0;
    data_in  = 8'hAB; // at nonzero input
    #1;
    if (data_out !== 8'h00) begin
        $display("Testcase 1: FAIL");
        $display("  data_out = 0x%0h (expected 0x00)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 1: PASS");
        $display("  data_out = 0x%0h (expected 0x00)", data_out);
        correct_count = correct_count + 1;
    end

    // Testcase 2: Correct operation check
    total_tests = total_tests + 1;
    rst_dest = 1;
    data_in  = 8'hab;
    @(posedge clk_dest); 
    @(posedge clk_dest); #1; // wait 2 clock cycles
    if (data_out !== 8'hab) begin
        $display("Testcase 2: FAIL");
        $display("  data_out = 0x%0h (expected 0x%0h)", data_out, 8'hab);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 2: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end

    // Testcase 3-7: Multiple data inputs
    for(i = 0; i < 5; i = i + 1) begin
        total_tests = total_tests + 1;
        data_in = i;
        @(posedge clk_dest);
        @(posedge clk_dest); #1;
        if (data_out !== i) begin
            $display("Testcase %0d: FAIL at input %0d", i + 3, i);
            $display("  data_out = 0x%0h (expected 0x%0h)", data_out, i);
            error_count = error_count + 1;
        end
        else begin
            $display("Testcase %0d: PASS at input %0d", i + 3, i);
            $display("  data_out = 0x%0h", data_out);
            correct_count = correct_count + 1;
        end
    end   

    // Testcase 8-9: Change data after 1 clock cycle
    total_tests = total_tests + 1;
    data_in = 8'h11;
    @(posedge clk_dest); 
    total_tests = total_tests + 1;
    data_in = 8'h22; // Change input data after 1 clock cycle
    @(posedge clk_dest); #1;

    // data_out should should be 0x11
    if (data_out !== 8'h11) begin
        $display("Testcase 8: FAIL");
        $display("  data_out = 0x%0h (expected 0x11)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 8: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    @(posedge clk_dest); #1;
    if (data_out !== 8'h22) begin
        $display("Testcase 9: FAIL");
        $display("  data_out = 0x%0h (expected 0x22)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 9: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end

    // Testcase 10: Test asynchronous reset assertion
    total_tests = total_tests + 1;
    data_in  = 8'hDE;
    @(posedge clk_dest); #1;
    rst_dest = 0; // Apply reset
    @(posedge clk_dest); 
    if (data_out !== 8'h00) begin
        $display("Testcase 10: FAIL");
        $display("  data_out = 0x%0h (expected 0x00)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 10: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    rst_dest = 1;

    // Summary
    $display("Testbench summary: ");
    $display("  Total tests: %0d", total_tests);
    $display("  Passed: %0d", correct_count);
    $display("  Failed: %0d", error_count);

    $stop;
end

endmodule