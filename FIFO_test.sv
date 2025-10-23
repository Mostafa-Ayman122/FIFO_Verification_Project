import FIFO_shared_pkg::*;
import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;

module FIFO_test(FIFO_if fifo_if);

FIFO_transaction fifo_trns_tb;

initial begin
    fifo_trns_tb = new();
    fifo_if.rst_n = 0;
    test_finished = 0;
    fifo_if.data_in = 0;
    fifo_if.wr_en = 0;
    fifo_if.rd_en = 0;
    ->trigger;
    @(negedge fifo_if.clk); 
    fifo_if.rst_n = 1;
    repeat(10000)begin
        assert(fifo_trns_tb.randomize());
        fifo_if.rst_n = fifo_trns_tb.rst_n;
        fifo_if.data_in = fifo_trns_tb.data_in;
        fifo_if.wr_en = fifo_trns_tb.wr_en;
        fifo_if.rd_en = fifo_trns_tb.rd_en;
        ->trigger;
        @(negedge fifo_if.clk);
    end
    test_finished = 1;
    ->trigger;
end
endmodule


