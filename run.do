vlib work
vlog +define+SIM -cover bcestf -f src_files.list  +cover -covercells
vsim -voptargs=+acc work.FIFO_top -cover
add wave *
add wave -position insertpoint sim:/FIFO_top/mon/fifo_if/*
add wave -position insertpoint  \
sim:/FIFO_top/DUT/count \
sim:/FIFO_top/DUT/max_fifo_addr \
sim:/FIFO_top/DUT/mem \
sim:/FIFO_top/DUT/rd_ptr \
sim:/FIFO_top/DUT/wr_ptr
coverage save FIFO_tb.ucdb -onexit
run 0
run -all