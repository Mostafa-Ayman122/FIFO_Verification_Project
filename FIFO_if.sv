interface FIFO_if(clk);
    import FIFO_shared_pkg::*;
    input bit clk;
    logic [FIFO_WIDTH-1:0] data_in;
    logic rst_n, wr_en, rd_en;
    logic [FIFO_WIDTH-1:0] data_out;
    logic wr_ack, overflow;
    logic full, empty, almostfull, almostempty, underflow;

    modport DUT (input data_in, clk, rst_n, wr_en, rd_en,
                output data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow);
    modport MON (input data_in, clk, rst_n, wr_en, rd_en,
                data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow);

endinterface

