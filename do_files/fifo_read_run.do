vlib work
vlog fifo_read.v tb/fifo_read_tb.v
vsim -voptargs=+acc work.fifo_read_tb
add wave *
run -all
#quit -sim