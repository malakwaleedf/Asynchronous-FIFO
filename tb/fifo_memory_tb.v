`timescale 1ns / 1ns
/*
    Testbench for fifo_memory module
*/
module fifo_memory_tb;

// Parameters
parameter DATA_WIDTH = 32;
parameter FIFO_DEPTH = 32;
parameter ADDR_WIDTH = 5;
parameter WRITE_CLK_PERIOD = 50; // 20 MHz write clock
parameter READ_CLK_PERIOD = 10; // 100 MHz read clock

// DUT signals
reg                      clk_write;
reg                      rst_write;
reg                      write_en;
reg  [ADDR_WIDTH-1:0]    write_addr;
reg  [DATA_WIDTH-1:0]    data_in;

reg                      clk_read; 
reg                      rst_read; 
reg                      read_en;  
reg  [ADDR_WIDTH-1:0]    read_addr;
wire [DATA_WIDTH-1:0]    data_out;

reg                      full;

// DUT instantiation
fifo_memory #(
    .DATA_WIDTH (DATA_WIDTH),
    .FIFO_DEPTH (FIFO_DEPTH),
    .ADDR_WIDTH (ADDR_WIDTH)
) dut (
    .clk_write  (clk_write),
    .rst_write  (rst_write),
    .write_en   (write_en),
    .write_addr (write_addr),
    .data_in    (data_in),

    .clk_read   (clk_read),
    .rst_read   (rst_read),
    .read_en    (read_en),
    .read_addr  (read_addr),
    .data_out   (data_out),

    .full       (full)
);

// Clock generation
always #(WRITE_CLK_PERIOD / 2) clk_write = ~clk_write;
always #(READ_CLK_PERIOD / 2) clk_read = ~clk_read;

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
    rst_write = 0;
    write_en = 0;
    data_in = 0;
    write_addr = 0;
    clk_read = 0;
    rst_read = 0;
    read_en = 0;
    read_addr = 0;
    full = 0;

    @(posedge clk_write);
    rst_write = 1;

    // Testcase 1: Reset behavior
    total_tests = total_tests + 1;
    rst_read = 0;
    read_en = 1;
    read_addr = 5'd0;
    #1;
    if (data_out !== 0) begin 
        $display("Testcase 1: FAIL");
        $display("  data_out = 0x%0h (expected 0x00000000)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 1: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    rst_read = 1;
    read_en = 0;

    // Testcase 2: No write occurs when write_en = 0
    total_tests = total_tests + 1;
    write_en = 0;
    full = 0;
    data_in = 32'haa_aa_aa_aa;
    write_addr = 5'd1;
    @(posedge clk_write);
    read_addr = 5'd1;
    #1;
    if (data_out === 32'haa_aa_aa_aa) begin
        $display("Testcase 2: FAIL");
        $display("  data_out = 0x%0h (expected 0x00000000)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 2: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end

    // Testcase 3: No write occurs when FIFO is full
    total_tests = total_tests + 1;
    write_en = 1;
    full = 1;
    data_in = 32'hbb_bb_bb_bb;
    write_addr = 5'd2;
    @(posedge clk_write);
    read_addr = 5'd2;
    #1;
    if (data_out === 32'hbb_bb_bb_bb) begin
        $display("Testcase 3: FAIL");
        $display("  data_out = 0x%0h (expected 0x00000000)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 3: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    full = 0;

    // Testcase 4: Single write then read
    total_tests = total_tests + 1;
    write_en = 1;
    full = 0;
    data_in = 32'h12_34_56_78;
    write_addr = 5'd0;
    @(posedge clk_write); 
    @(negedge clk_read); 
    read_addr = 5'd0; 
    read_en = 1;
    @(posedge clk_read); #1;
    if (data_out !== 32'h12_34_56_78) begin
        $display("Testcase 4: FAIL");
        $display("  data_out = 0x%0h (expected 0x12345678)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 4: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    write_en = 0;
    read_en = 0;

    // Testcases 5-8: Sequential writes to addresses 0-3, then read
    rst_write = 0; @(posedge clk_write); rst_write = 1; // reset to clear memory
    write_en = 1;
    full = 0;
    for (i = 0; i < 4; i = i + 1) begin
        data_in = 32'hb0_00_00_00 + i;
        write_addr = i;
        @(posedge clk_write);
    end
    write_en = 0;

    @(negedge clk_read);
    read_en = 1;
    for (i = 0; i < 4; i = i + 1) begin
        total_tests = total_tests + 1;
        read_addr = i;
        @(posedge clk_read); #1;
        if (data_out !== 32'hb0_00_00_00 + i) begin
            $display("Testcase %0d: FAIL", i + 5);
            $display("  data_out = 0x%0h at read_addr = %0d (expected 0x%0h)", data_out, i, 32'hb0_00_00_00 + i);
            error_count = error_count + 1;
        end
        else begin
            $display("Testcase %0d: PASS", i + 5);
            $display("  data_out = 0x%0h at read_addr = %0d", data_out, i);
            correct_count = correct_count + 1;
        end
    end

    // Testcase 9: Data overwrite
    total_tests = total_tests + 1;
    write_en = 1;
    full = 0;
    data_in = 32'hff_ff_ff_ff;
    write_addr = 5'd0; // Overwrite address 0 (previously 0xb0000000)
    @(posedge clk_write); 
    
    @(negedge clk_read); 
    read_en = 1;
    read_addr = 5'd0;
    @(posedge clk_read); #1;
    if (data_out !== 32'hff_ff_ff_ff) begin
        $display("Testcase 9: FAIL");
        $display("  data_out = 0x%0h (expected 0xffffffff)", data_out);
        error_count = error_count + 1;
    end
    else begin
        $display("Testcase 9: PASS");
        $display("  data_out = 0x%0h", data_out);
        correct_count = correct_count + 1;
    end
    write_en = 0;

    // Summary
    $display("Testbench summary:");
    $display("  Total tests: %0d", total_tests);
    $display("  Passed: %0d", correct_count);
    $display("  Failed: %0d", error_count);

    $stop;
end

endmodule