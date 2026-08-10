vlib work
vlog fifo_write.v tb/fifo_write_tb.v
vsim -voptargs=+acc work.fifo_write_tb
add wave *
run -all
#quit -sim