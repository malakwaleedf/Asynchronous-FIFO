vlib work
vlog fifo_memory.v tb/fifo_memory_tb.v
vsim -voptargs=+acc work.fifo_memory_tb
add wave *
run -all
#quit -sim