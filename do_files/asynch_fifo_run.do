vlib work
vlog -f source_files.txt
vsim -voptargs=+acc work.asynch_fifo_tb
do do_files/asynch_fifo_wave.do
run -all
