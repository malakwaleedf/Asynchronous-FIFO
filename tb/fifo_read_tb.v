`timescale 1ns / 1ns
/*
    Testbench for fifo_read module
    Read clock frequency is 100MHz
*/
module fifo_read_tb;

// Parameters
parameter ADDR_WIDTH    = 5;
parameter POINTER_WIDTH = 6;
parameter CLK_PERIOD    = 10; // 100 MHz read clock

// DUT signals
reg                        clk_read;
reg                        rst_read;
reg                        read_en;
reg  [POINTER_WIDTH-1:0]   write_ptr_grey;
wire [ADDR_WIDTH-1:0]      read_addr;
wire [POINTER_WIDTH-1:0]   read_ptr_grey;
wire                       empty;

// DUT instantiation
fifo_read #(
    .ADDR_WIDTH    (ADDR_WIDTH),
    .POINTER_WIDTH (POINTER_WIDTH)
) dut (
    .clk_read      (clk_read),
    .rst_read      (rst_read),
    .read_en       (read_en),
    .write_ptr_grey(write_ptr_grey),
    .read_addr     (read_addr),
    .read_ptr_grey (read_ptr_grey),
    .empty         (empty)
);

// Clock generation
always #(CLK_PERIOD / 2) clk_read = ~clk_read;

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
    clk_read = 0;
    rst_read = 1;
    read_en = 0;
    write_ptr_grey = 0;

    // Testcase 1: Reset behavior
    total_tests = total_tests + 1;
    rst_read = 0;
    read_en = 1;
    write_ptr_grey = 6'h0f; // at nonzero input
    #1;
    if (read_ptr_grey !== 6'h00 || read_addr !== 5'h00) begin
        $display("Testcase 1: FAIL");
        $display("  read_ptr_grey = 0x%0h, read_addr = 0x%0h (expected 0x00, 0x00)",
                 read_ptr_grey, read_addr);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 1: PASS");
        $display("  read_ptr_grey = 0x%0h, read_addr = 0x%0h",
                 read_ptr_grey, read_addr);
        correct_count = correct_count + 1;
    end
    rst_read = 1;

    // Testcase 2: Check empty flag
    total_tests = total_tests + 1;
    read_en = 0;
    write_ptr_grey = 6'h00; // read ptr == write ptr
    #1;
    if (empty !== 1'b1) begin
        $display("Testcase 2: FAIL");
        $display("  empty = %0b (expected 1)", empty);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 2: PASS");
        $display("  empty = %0b", empty);
        correct_count = correct_count + 1;
    end

    // Testcase 3: Check when empty flag is asserted no read occurs
    total_tests = total_tests + 1;
    read_en = 1;
    write_ptr_grey = 6'h00;
    @(posedge clk_read); #1;
    if (read_addr !== 5'h00 || read_ptr_grey !== 6'h00) begin
        $display("Testcase 3: FAIL");
        $display("  read_addr = 0x%0h, read_ptr_grey = 0x%0h",
                 read_addr, read_ptr_grey);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 3: PASS");
        $display("  read_addr = 0x%0h, read_ptr_grey = 0x%0h",
                 read_addr, read_ptr_grey);
        correct_count = correct_count + 1;
    end

    // Testcase 4: Empty flag = 0 when write pointer is not equal to read pointer
    total_tests = total_tests + 1;
    read_en = 0;
    write_ptr_grey = 6'd1;
    #1;
    if (empty !== 1'b0) begin
        $display("Testcase 4: FAIL");
        $display("  empty = %0b (expected 0)", empty);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 4: PASS");
        $display("  empty = %0b", empty);
        correct_count = correct_count + 1;
    end

    // Testcase 5: Single read increments read_addr by 1
    total_tests = total_tests + 1;
    read_en = 1;
    write_ptr_grey = 6'b000110; // 4 in binary, 4 entries in FIFO
    @(posedge clk_read); #1;
    if (read_addr !== 5'd1) begin
        $display("Testcase 5: FAIL");
        $display("  read_addr = 0x%0h (expected 0x01)", read_addr);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 5: PASS");
        $display("  read_addr = 0x%0h", read_addr);
        correct_count = correct_count + 1;
    end

    // Testcases 6-9: Sequential reads
    read_en = 0;
    rst_read = 0; @(posedge clk_read); rst_read = 1;
    @(negedge clk_read);
    write_ptr_grey = 6'b000111; // // 5 in binary, 5 entries in FIFO
    read_en = 1;

    for (i = 1; i < 5; i = i + 1) begin
        total_tests = total_tests + 1;
        @(posedge clk_read); #1;    
        if (read_addr !== i) begin
            $display("Testcase %0d: FAIL", i + 5);
            $display("  read_addr = 0x%0h (expected 0x%0h)", read_addr, i);
            error_count = error_count + 1;
        end
        else begin
            $display("Testcase %0d: PASS", i + 5);
            $display("  read_addr = 0x%0h", read_addr);
            correct_count = correct_count + 1;
        end
    end
    read_en = 0;

    // Testcase 10: read_ptr_grey matches expected grey encoding
    total_tests = total_tests + 1;
    // After 4 reads above, read_ptr_bin should be 4
    // 4 in binary is 100, in grey code is 110
    @(posedge clk_read); #1;
    if (read_ptr_grey !== 6'b000110) begin
        $display("Testcase 10: FAIL");
        $display("  read_ptr_grey = %b (expected %b)", read_ptr_grey, 6'b000110);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 10: PASS");
        $display("  read_ptr_grey = %b", read_ptr_grey);
        correct_count = correct_count + 1;
    end

    // Testcase 11: No read occurs when read_en = 0
    total_tests = total_tests + 1;
    read_en = 0;
    @(posedge clk_read); #1;
    if (read_addr !== 5'd4) begin  // read_addr should remain at 4 after the 4 reads above
        $display("Testcase 11: FAIL");
        $display("  read_addr = 0x%0h (expected 0x%0h)", read_addr, 5'd4);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 11: PASS");
        $display("  read_addr = 0x%0h", read_addr);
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