`timescale 1ns / 1ns
/*
    Testbench for fifo_write module
    Write clock frequency is 20MHz
*/
module fifo_write_tb;

// Parameters
parameter ADDR_WIDTH    = 5;
parameter POINTER_WIDTH = 6;
parameter CLK_PERIOD    = 50; // 20 MHz write clock

// DUT signals
reg                        clk_write;
reg                        rst_write;
reg                        write_en;
reg  [POINTER_WIDTH-1:0]   read_ptr_grey;
wire [ADDR_WIDTH-1:0]      write_addr;
wire [POINTER_WIDTH-1:0]   write_ptr_grey;
wire                       full;

// DUT instantiation
fifo_write #(
    .ADDR_WIDTH    (ADDR_WIDTH),
    .POINTER_WIDTH (POINTER_WIDTH)
) dut (
    .clk_write     (clk_write),
    .rst_write     (rst_write),
    .write_en      (write_en),
    .read_ptr_grey (read_ptr_grey),
    .write_addr    (write_addr),
    .write_ptr_grey(write_ptr_grey),
    .full          (full)
);

// Clock generation
always #(CLK_PERIOD / 2) clk_write = ~clk_write;

// Test counters
integer i;
integer correct_count;
integer error_count;
integer total_tests;

initial begin
    // Counters initialization
    correct_count = 0;
    error_count = 0;
    total_tests = 0;

    // Inputs initialization
    clk_write = 0;
    rst_write = 1;
    write_en = 0;
    read_ptr_grey = 0;

    // Testcase 1: Reset behavior
    total_tests = total_tests + 1;
    rst_write = 0;
    write_en = 1;
    read_ptr_grey = 6'h20; // at nonzero input
    #1;
    if (write_ptr_grey !== 6'h00 || write_addr !== 5'h00) begin
        $display("Testcase 1: FAIL");
        $display("  write_ptr_grey = 0x%0h, write_addr = 0x%0h (expected 0x00, 0x00)",
                 write_ptr_grey, write_addr);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 1: PASS");
        $display("  write_ptr_grey = 0x%0h, write_addr = 0x%0h",
                 write_ptr_grey, write_addr);
        correct_count = correct_count + 1;
    end
    rst_write = 1;

    // Testcase 2: Check full flag
    total_tests = total_tests + 1;
    write_en = 0;
    read_ptr_grey = 6'h30; // write ptr == {!read ptr[POINTER_WIDTH-1], read ptr[POINTER_WIDTH-2:0]}
    #1;
    if (full !== 1'b1) begin
        $display("Testcase 2: FAIL");
        $display("  full = %0b (expected 1)", full);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 2: PASS");
        $display("  full = %0b", full);
        correct_count = correct_count + 1;
    end

    // Testcase 3: Check when full flag is asserted no write occurs
    total_tests = total_tests + 1;
    write_en = 1;
    read_ptr_grey = 6'h30;
    @(posedge clk_write); #1;
    if (write_addr !== 5'h00 || write_ptr_grey !== 6'h00) begin
        $display("Testcase 3: FAIL");
        $display("  write_addr = 0x%0h, write_ptr_grey = 0x%0h (expected 0x00, 0x00)",
                 write_addr, write_ptr_grey);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 3: PASS");
        $display("  write_addr = 0x%0h, write_ptr_grey = 0x%0h",
                 write_addr, write_ptr_grey);
        correct_count = correct_count + 1;
    end

    // Testcase 4: Full flag = 0 when condition: write ptr == {!read ptr[POINTER_WIDTH-1], read ptr[POINTER_WIDTH-2:0]} is not met
    total_tests = total_tests + 1;
    write_en = 0;
    read_ptr_grey = 6'd1;
    #1;
    if (full !== 1'b0) begin
        $display("Testcase 4: FAIL");
        $display("  full = %0b (expected 0)", full);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 4: PASS");
        $display("  full = %0b", full);
        correct_count = correct_count + 1;
    end

    // Testcase 5: Single write increments write_addr by 1
    total_tests = total_tests + 1;
    write_en = 1;
    read_ptr_grey = 6'h1; // FIFO not full
    @(posedge clk_write); #1;
    if (write_addr !== 5'h01) begin
        $display("Testcase 5: FAIL");
        $display("  write_addr = 0x%0h (expected 0x01)", write_addr);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 5: PASS");
        $display("  write_addr = 0x%0h", write_addr);
        correct_count = correct_count + 1;
    end

    // Testcases 6-9: Sequential writes
    write_en = 0;
    rst_write = 0; @(posedge clk_write); rst_write = 1;
    @(negedge clk_write);
    read_ptr_grey = 6'h00; // FIFO not full
    write_en = 1;

    for (i = 1; i < 5; i = i + 1) begin
        total_tests = total_tests + 1;
        @(posedge clk_write); #1;
        if (write_addr !== i) begin
            $display("Testcase %0d: FAIL", i + 5);
            $display("  write_addr = 0x%0h (expected 0x%0h)", write_addr, i);
            error_count = error_count + 1;
        end
        else begin
            $display("Testcase %0d: PASS", i + 5);
            $display("  write_addr = 0x%0h", write_addr);
            correct_count = correct_count + 1;
        end
    end
    write_en = 0;

    // Testcase 10: write_ptr_grey matches expected grey encoding
    total_tests = total_tests + 1;
    // After 4 writes above, write_ptr_bin should be 4
    // 4 in binary is 100, in grey code is 110
    @(posedge clk_write); #1;
    if (write_ptr_grey !== 6'b000110) begin
        $display("Testcase 10: FAIL");
        $display("  write_ptr_grey = %0b (expected %0b)", write_ptr_grey, 6'b000110);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 10: PASS");
        $display("  write_ptr_grey = %0b", write_ptr_grey);
        correct_count = correct_count + 1;
    end

    // Testcase 11: No write occurs when write_en = 0
    total_tests = total_tests + 1;
    write_en = 0;
    @(posedge clk_write); #1;
    if (write_addr !== 5'd4) begin  // write_addr should remain at 4 after the 4 writes above
        $display("Testcase 11: FAIL");
        $display("  write_addr = 0x%0h (expected 0x%0h)", write_addr, 5'd4);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 11: PASS");
        $display("  write_addr = 0x%0h", write_addr);
        correct_count = correct_count + 1;
    end

    // Summary
    $display("Testbench summary:");
    $display("  Total tests: %0d", total_tests);
    $display("  Passed: %0d", correct_count);
    $display("  Failed: %0d", error_count);

    $stop;
end

endmodule