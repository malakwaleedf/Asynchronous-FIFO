`timescale 1ns / 1ns
/*
    Testbench for asynch_fifo module
    Write clock frequency is 20  MHz
    Read  clock frequency is 100 MHz
*/

module asynch_fifo_tb;

//  Parameters
parameter DATA_WIDTH    = 32;
parameter FIFO_DEPTH    = 32;
parameter ADDR_WIDTH    = 5;
parameter POINTER_WIDTH = 6;

parameter WR_CLK_PERIOD = 50; // 20 MHz
parameter RD_CLK_PERIOD = 10; // 100 MHz

//  DUT signals
reg                    clk_write;
reg                    rst_write;
reg                    write_en;
reg  [DATA_WIDTH-1:0]  data_in;

reg                    clk_read;
reg                    rst_read;
reg                    read_en;
wire [DATA_WIDTH-1:0]  data_out;

wire                   full;
wire                   empty;

//  DUT instantiation
asynch_fifo #(
    .DATA_WIDTH    (DATA_WIDTH),
    .FIFO_DEPTH    (FIFO_DEPTH),
    .ADDR_WIDTH    (ADDR_WIDTH),
    .POINTER_WIDTH (POINTER_WIDTH)
) dut (
    .clk_write (clk_write),
    .rst_write (rst_write),
    .write_en  (write_en),
    .data_in   (data_in),
    .clk_read  (clk_read),
    .rst_read  (rst_read),
    .read_en   (read_en),
    .data_out  (data_out),
    .full      (full),
    .empty     (empty)
);

//  Clock generation
always  #(WR_CLK_PERIOD / 2) clk_write = ~clk_write;
always  #(RD_CLK_PERIOD / 2) clk_read  = ~clk_read;

//  Helper tasks
// Write one word to FIFO
task write_word;
    input [DATA_WIDTH-1:0] write_data;
    begin
        @(negedge clk_write);
        write_en = 1;
        data_in = write_data;
        @(posedge clk_write); #1;
        write_en = 0;
    end
endtask

// Read one word from FIFO
task read_word;
    output [DATA_WIDTH-1:0] read_data;
    begin
        @(negedge clk_read);
        read_en = 1;
        @(posedge clk_read); #1; // allow read pointer to update
        read_data = data_out;
        read_en = 0;
    end
endtask

// Test counters
integer i;
integer correct_count;
integer error_count;
integer total_tests;
integer mismatch; // counter to count read data mismatches

reg [DATA_WIDTH-1:0] captured_data; // variable to hold read data for checking

initial begin
    // Counters initialization
    correct_count = 0;
    error_count = 0;
    total_tests = 0;
    mismatch = 0;

    // Inputs initialization
    clk_write = 0;
    clk_read = 0;
    rst_write = 0;
    rst_read = 0;
    write_en = 0;
    read_en = 0;
    data_in = 0;

    // Testcase 1: Reset behavior
    total_tests = total_tests + 1;
    rst_write = 0; 
    rst_read = 0;
    write_en = 1; 
    read_en = 1; 
    data_in = 32'h89_ab_cd_ef; // at nonzero input
    #1;
    if (empty !== 1'b1 || full !== 1'b0) begin
        $display("Testcase 1: FAIL");
        $display("  empty = %0b, full = %0b (expected 1, 0)", empty, full);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 1: PASS");
        $display("  empty = %0b, full = %0b", empty, full);
        correct_count = correct_count + 1;
    end
    write_en = 0; 
    read_en = 0;
    rst_write = 1; 
    rst_read = 1;

    // Testcase 2: Empty flag deasserts after one write
    total_tests = total_tests + 1;
    write_word(32'haa_aa_00_01);
    @(posedge clk_write); // allow write pointer to update
    @(posedge clk_read);
    @(posedge clk_read); #1; // allow synchronizer to transfer write pointer to read clock domain
    if (empty !== 1'b0) begin
        $display("Testcase 2: FAIL");
        $display("  empty = %0b (expected 0)", empty);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 2: PASS");
        $display("  empty = %0b", empty);
        correct_count = correct_count + 1;
    end

    // Testcase 3: Read and verify the data just written
    total_tests = total_tests + 1;
    read_word(captured_data);
    if (captured_data !== 32'haa_aa_00_01) begin
        $display("Testcase 3: FAIL");
        $display("  data_out = 0x%0h (expected 0xaaaa0001)", captured_data);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 3: PASS");
        $display("  data_out = 0x%0h", captured_data);
        correct_count = correct_count + 1;
    end

    // Testcase 4: Empty flag asserts after FIFO becomes empty again
    total_tests = total_tests + 1;
    if (empty !== 1'b1) begin
        $display("Testcase 4: FAIL");
        $display("  empty = %0b (expected 1)", empty);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 4: PASS");
        $display("  empty = %0b ", empty);
        correct_count = correct_count + 1;
    end

    // Testcase 5: After filling all FIFO slots, full flag is asserted
    total_tests = total_tests + 1;
    
    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin // fill FIFO completely
        write_word(i);
    end
    if (full !== 1'b1) begin
        $display("Testcase 5: FAIL");
        $display("  full = %0b (expected 1)", full);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 5: PASS");
        $display("  full = %0b", full);
        correct_count = correct_count + 1;
    end

    // Testcase 6-7: No write occurs when full flag is asserted (data should not be corrupted)
    // and after reading one slot from full FIFO, full flag is deasserted 
    total_tests = total_tests + 2;
    write_word(32'hab_ab_ab_ab); // attempt to write when full
    
    mismatch = 0;
    read_word(captured_data); // read one word
    if (captured_data !== 0) begin
        mismatch = mismatch + 1;
    end
    @(posedge clk_read); // allow read pointer to update
    @(posedge clk_write);
    @(posedge clk_write); #1; // allow synchronizer to transfer read pointer to write clock domain

    if (full !== 1'b0) begin // check full flag
        $display("Testcase 6: FAIL");
        $display("  full = %0b after (expected 0)", full);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 6: PASS");
        $display("  full = %0b", full);
        correct_count = correct_count + 1;
    end

    for (i = 1; i < FIFO_DEPTH; i = i + 1) begin // read remaining words to check for corruption
        read_word(captured_data);
        if (captured_data !== i) begin
            mismatch = mismatch + 1;
        end
    end
    if (mismatch !== 0) begin
        $display("Testcase 7: FAIL");
        $display("  %0d word(s) corrupted", mismatch);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 7: PASS");
        $display("  No data corruption when writing to full FIFO (all read %0d words are correct)", FIFO_DEPTH);
        correct_count = correct_count + 1;
    end

    // Testcase 8-9: Simultaneous write and read
    total_tests = total_tests + 2;
    write_word(32'h00_00_00_0c); // pre-load one word so FIFO is not empty
    @(posedge clk_write);
    @(posedge clk_read);
    @(posedge clk_read); #1;

    // simultaneous write and read
    @(negedge clk_read);
    read_en = 1;
    write_en = 1;
    data_in = 32'h00_00_00_d0;
    @(posedge clk_read); #1;
    captured_data = data_out;
    read_en = 0;
    @(posedge clk_write); #1;
    write_en = 0;

    if (captured_data !== 32'h00_00_00_0c) begin
        $display("Testcase 8: FAIL");
        $display("  data_out = 0x%0h (expected 0x0000000c)", captured_data);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 8: PASS");
        $display("  data_out = 0x%0h", captured_data);
        correct_count = correct_count + 1;
    end
    @(posedge clk_write); 
    @(posedge clk_read); 
    @(posedge clk_read); #1;

    read_word(captured_data);
    if (captured_data !== 32'h00_00_00_d0) begin
        $display("Testcase 9: FAIL");
        $display("  data_out = 0x%0h (expected 0x000000d0)", captured_data);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 9: PASS");
        $display("  data_out = 0x%0h", captured_data);
        correct_count = correct_count + 1;
    end

    // Testcase 10: Pointer wrap-around (FIFO refill) 
    total_tests = total_tests + 1;
    // write in all FIFO slots
    for (i = 0; i < FIFO_DEPTH; i = i + 1)
        write_word(32'hAA00_0000 + i);
    @(posedge clk_write); 
    @(posedge clk_read); 
    @(posedge clk_read); #1;

    // read from all FIFO slots
    for (i = 0; i < FIFO_DEPTH; i = i + 1)
        read_word(captured_data);
    @(posedge clk_read);
    @(posedge clk_write);
    @(posedge clk_write); #1; 

    // write in all FIFO slots again
    for (i = 0; i < FIFO_DEPTH; i = i + 1)
        write_word(32'hBB00_0000 + i);
    @(posedge clk_write); 
    @(posedge clk_read); 
    @(posedge clk_read); #1;

    // read from all FIFO slots again and check refill data is correct
    mismatch = 0;
    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
        read_word(captured_data);
        if (captured_data !== (32'hBB00_0000 + i))
            mismatch = mismatch + 1;
    end

    if (mismatch !== 0) begin
        $display("Testcase 10: FAIL");
        $display("  %0d word(s) corrupted", mismatch);
        error_count = error_count + 1;
    end else begin
        $display("Testcase 10: PASS");
        $display("  No data corruption after refilling (all read %0d words are correct)", FIFO_DEPTH);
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