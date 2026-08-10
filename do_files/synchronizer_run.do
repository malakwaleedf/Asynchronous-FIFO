vlib work
vlog synchronizer.v tb/synchronizer_tb.v
vsim -voptargs=+acc work.synchronizer_tb
add wave *
run -all
#quit -sim