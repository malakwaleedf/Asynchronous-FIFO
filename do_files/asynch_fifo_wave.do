onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /asynch_fifo_tb/clk_read
add wave -noupdate /asynch_fifo_tb/clk_write
add wave -noupdate /asynch_fifo_tb/rst_read
add wave -noupdate /asynch_fifo_tb/rst_write
add wave -noupdate -color {Slate Blue} /asynch_fifo_tb/read_en
add wave -noupdate -color {Slate Blue} /asynch_fifo_tb/write_en
add wave -noupdate /asynch_fifo_tb/data_in
add wave -noupdate /asynch_fifo_tb/data_out
add wave -noupdate -color pink /asynch_fifo_tb/empty
add wave -noupdate -color pink /asynch_fifo_tb/full
add wave -noupdate /asynch_fifo_tb/total_tests
add wave -noupdate /asynch_fifo_tb/captured_data
add wave -noupdate /asynch_fifo_tb/i
add wave -noupdate /asynch_fifo_tb/dut/fifo_memory_inst/fifo_mem
add wave -noupdate -color {Slate Blue} /asynch_fifo_tb/dut/fifo_memory_inst/read_addr
add wave -noupdate -color {Slate Blue} /asynch_fifo_tb/dut/fifo_read_inst/read_ptr_grey_comb
add wave -noupdate -color {Slate Blue} /asynch_fifo_tb/dut/fifo_read_inst/read_ptr_grey
add wave -noupdate -color Pink /asynch_fifo_tb/dut/fifo_memory_inst/write_addr
add wave -noupdate -color Pink /asynch_fifo_tb/dut/fifo_write_inst/write_ptr_grey_comb
add wave -noupdate -color Pink /asynch_fifo_tb/dut/fifo_write_inst/write_ptr_grey
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1775 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 168
configure wave -valuecolwidth 80
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {1753 ns} {1845 ns}
